#!/usr/bin/env bash
# Menaruh dist/web ke branch web-rilis; Worker "mercusuar" di Cloudflare menyajikannya dalam beberapa menit.
# Tiga versi terakhir disimpan supaya pemain yang sedang membuka halaman lama tidak terputus.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
versi=$(basename "$(dirname "$(ls dist/web/*/main.js)")")
asal=$(git rev-parse --short HEAD)
kerja=$(mktemp -d)
if git fetch -q --depth 1 origin web-rilis 2>/dev/null; then
  git worktree add -q --detach "$kerja/rilis" FETCH_HEAD
else
  git worktree add -q --detach "$kerja/rilis" HEAD
  git -C "$kerja/rilis" checkout -q --orphan web-rilis-baru
  git -C "$kerja/rilis" rm -rfq .
fi
cp -r dist/web/. "$kerja/rilis/"
cd "$kerja/rilis"
{ echo "$versi"; grep -vx "$versi" versi.txt 2>/dev/null || true; } | head -3 > "$kerja/versi" && cp "$kerja/versi" versi.txt
for d in */; do grep -qx "${d%/}" versi.txt || git rm -rfq --ignore-unmatch "$d"; done
git add -A
if git diff --cached --quiet; then echo "Web sudah memakai versi $versi"; exit 0; fi
git -c user.name="${GIT_NAMA:-github-actions[bot]}" -c user.email="${GIT_EMAIL:-41898282+github-actions[bot]@users.noreply.github.com}" commit -qm "Web versi $versi dari $asal"
git push -q origin HEAD:refs/heads/web-rilis
echo "Web versi $versi terbit"
