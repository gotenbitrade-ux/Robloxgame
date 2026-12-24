// Menyusun Config + Sim + jembatan web menjadi satu naskah Luau yang dijalankan di browser.
import fs from "node:fs";
const read = (p) => fs.readFileSync(new URL("../../" + p, import.meta.url), "utf8");
export const rules = () =>
  `local modul: any = {}\nmodul.Config = (function()\n${read("src/shared/Config.luau")}\nend)()\n` +
  `modul.Sim = (function()\n${read("src/shared/Sim.luau").replace(/^export type/gm, "type")}\nend)()\n` +
  read("web/mesin.luau");
