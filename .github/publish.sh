#!/usr/bin/env bash
# Mengirim game.rbxl ke Roblox lewat Open Cloud, lalu menunggu hasilnya.
set -euo pipefail
if [[ -z "${ROBLOX_API_KEY:-}" || -z "${ROBLOX_PLACE_ID:-}" ]]; then
  echo "::warning::ROBLOX_API_KEY atau ROBLOX_PLACE_ID belum diisi, publish dilewati."
  exit 0
fi
if ! [[ "$ROBLOX_PLACE_ID" =~ ^[0-9]+$ ]]; then
  echo "::error::ROBLOX_PLACE_ID harus angka saja."; exit 1
fi
api=https://apis.roblox.com/assets/v1
call() { # mencetak isi jawaban; gagal bila status bukan 2xx
  local body code
  body=$(mktemp)
  code=$(curl -sS -o "$body" -w '%{http_code}' -H "x-api-key: $ROBLOX_API_KEY" "$@")
  if [[ "$code" != 2* ]]; then
    echo "::error::Roblox menjawab $code: $(head -c 400 "$body")" >&2; return 1
  fi
  cat "$body"
}
reply=$(call -X PATCH "$api/assets/$ROBLOX_PLACE_ID" \
  -F "request={\"assetId\": $ROBLOX_PLACE_ID, \"assetType\": \"Place\", \"published\": true}" \
  -F "fileContent=@game.rbxl;type=application/octet-stream")
operation=$(jq -r '.path // empty' <<<"$reply")
[[ -n "$operation" ]] || { echo "::error::Jawaban tidak dikenal: $reply"; exit 1; }
for _ in $(seq 40); do
  if [[ $(jq -r '.done // false' <<<"$reply") == true ]]; then
    if jq -e '.error' <<<"$reply" >/dev/null; then
      echo "::error::Publish gagal: $(jq -c '.error' <<<"$reply")"; exit 1
    fi
    echo "Berhasil dipublikasikan, versi $(jq -r '.response.revisionId // "?"' <<<"$reply")"; exit 0
  fi
  sleep 3
  reply=$(call "$api/$operation")
done
echo "::error::Roblox belum selesai memproses setelah 2 menit."; exit 1
