// Menjalankan aturan game (Config.luau + Sim.luau, sama persis dengan Roblox) di browser lewat mesin Luau asli.
import { LuauState } from "luau-web";
import naskah from "aturan"; // disusun oleh alat/web/bangun.mjs

export async function nyalakan() {
  const state = await LuauState.createAsync({});
  const mesin = (await state.loadstring(naskah, "aturan", true)())[0];
  // panggilan diantre supaya tidak pernah ada dua yang berjalan bersamaan
  let antre = Promise.resolve();
  const panggil = (nama, ...isi) => {
    const hasil = antre.then(async () => (await mesin[nama](...isi))?.[0]);
    antre = hasil.catch(() => {});
    return hasil;
  };
  const baca = async (...a) => JSON.parse(await panggil(...a));
  return {
    mulai: (benih, map) => panggil("mulai", benih, map),
    langkah: (dt) => panggil("langkah", dt),
    keadaan: () => baca("keadaan"),
    aksi: (apa, jalur, petak, jenis = "") => baca("aksi", apa, jalur, petak, jenis),
    info: (jalur, petak) => baca("info", jalur, petak),
    daftar: () => baca("daftar"),
  };
}
