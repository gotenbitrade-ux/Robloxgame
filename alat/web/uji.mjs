// Uji: aturan versi web benar-benar memakai angka dan aturan Roblox, dan berjalan di mesin Luau untuk browser.
import assert from "node:assert/strict";
import { LuauState } from "luau-web";
import { rules } from "./aturan.mjs";

const state = await LuauState.createAsync({});
const mesin = (await state.loadstring(rules(), "aturan", true)())[0];
const minta = async (nama, ...isi) => JSON.parse((await mesin[nama](...isi))[0]);
const { penjaga, musuh } = await minta("daftar");
assert.equal(penjaga.length, 15);
assert.equal(musuh.length, 5);
const harga = Object.fromEntries(penjaga.map((d) => [d.kind, d.cost]));

// bot: lentera di dua kolom belakang, meriam, lalu batu; naik level bila kaya
async function main(benih, bermain) {
  await mesin.mulai(benih);
  const jenis = new Set();
  let s = await minta("keadaan");
  assert.equal(s.phase, "prep");
  for (let i = 0; i < 20000 && s.phase != "win" && s.phase != "lose"; i++) {
    await mesin.langkah(0.1);
    s = await minta("keadaan");
    for (const e of s.events) jenis.add(e.t);
    if (!bermain || i % 5) continue;
    const ada = new Map(s.units.map((u) => [u[2] * 100 + u[3], u]));
    const rencana = [];
    for (const l of [3, 2, 4, 1, 5]) rencana.push(["Tungku", l, 1]);
    for (const c of [3, 4, 2, 5]) for (const l of [3, 2, 4, 1, 5]) rencana.push(["Meriam", l, c]);
    for (const l of [3, 2, 4, 1, 5]) rencana.push(["Jangkar", l, 7]);
    const p = rencana.find(([, l, c]) => !ada.has(l * 100 + c));
    if (p && s.bara >= harga[p[0]]) assert.ok((await minta("aksi", "pasang", p[1], p[2], p[0])).ok);
    else if (!p) for (const u of s.units) if (u[1] == "Meriam" && u[4] < 3 && (await minta("aksi", "naik", u[2], u[3], "")).ok) break;
  }
  return { hasil: s.phase, gelombang: s.wave, jenis };
}
const diam = await main(1, false);
assert.equal(diam.hasil, "lose");
assert.ok(diam.jenis.has("tiup") && diam.jenis.has("kena"));
let menang = 0;
for (let b = 1; b <= 4; b++) { const r = await main(b, true); console.log(`bot ${b}: ${r.hasil}, gelombang ${r.gelombang}`); menang += r.hasil == "win"; }
assert.ok(menang > 0, "bot sederhana seharusnya bisa menang");

// peta yang lebih jauh musuhnya lebih tebal
const tahan = async (map) => {
  await mesin.mulai(3, map);
  await minta("aksi", "pasang", 1, 3, "Meriam");
  let kena = 0;
  for (let i = 0; i < 900; i++) { await mesin.langkah(0.1); const s = await minta("keadaan"); kena += s.events.filter((e) => e.t == "tembak").length; if (s.events.some((e) => e.t == "mati" && e.lane == 1)) break; }
  return kena;
};
const [mudah, sulit] = [await tahan("Teras"), await tahan("Dermaga")];
assert.ok(sulit > mudah, `Dermaga seharusnya lebih sulit (${sulit} vs ${mudah} tembakan)`);

// penolakan yang sama seperti di server Roblox
await mesin.mulai(9);
assert.equal((await minta("aksi", "pasang", 1, 1, "Tungku")).ok, true);
assert.equal((await minta("aksi", "pasang", 1, 1, "Tungku")).ok, false);
assert.equal((await minta("aksi", "pasang", 9, 1, "Tungku")).ok, false);
assert.equal((await minta("aksi", "pasang", 1, 2, "Ngawur")).ok, false);
assert.equal((await minta("info", 1, 1)).level, 1);
assert.equal((await minta("aksi", "bongkar", 1, 1, "")).ok, true);
assert.equal(await minta("info", 1, 1), null);
console.log("OK");
