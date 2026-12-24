// Membangun versi web ke dist/web dari kode yang sama dengan Roblox:
//   src/shared (aturan, karakter, gerakan, efek, kamera, peta) + mesh/*.glb + web/
// Jalankan: cd alat/web && npm ci && npm run build   (butuh `lune` di PATH atau LUNE=/jalur/ke/lune)
import { build } from "esbuild";
import { execFileSync } from "node:child_process";
import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import zlib from "node:zlib";
import { MeshoptEncoder, MeshoptSimplifier } from "meshoptimizer";
import { rules } from "./aturan.mjs";

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, "../..");
const out = path.join(root, "dist/web");
const read = (p) => fs.readFileSync(path.join(root, p), "utf8");
fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });

// 1. bentuk, gerakan, efek, dan peta
execFileSync(process.env.LUNE || "lune", ["run", "alat/web/ambil.luau", out], { cwd: root, stdio: "inherit" });

// 2. aturan permainan: lihat aturan.mjs

// 3. mesh detail: GLB (untuk Roblox) -> berkas ringkas untuk web
await Promise.all([MeshoptSimplifier.ready, MeshoptEncoder.ready]);
MeshoptSimplifier.useExperimentalFeatures = true;
const entries = {};
for (const [, name, body] of read("src/shared/MeshData.luau").matchAll(/^(\w+) = \[\[\n([\s\S]*?)\]\]/gm)) {
  entries[name] = body.trim().split("\n").map((line) => {
    const [id, joint, material, clear, group, color, , style] = line.split("|");
    return { id, c: color.split(",").map(Number), m: material, t: +clear, g: group, j: joint, y: +style };
  });
}
const TYPE = { 5121: Uint8Array, 5123: Uint16Array, 5125: Uint32Array, 5126: Float32Array };
const WIDTH = { SCALAR: 1, VEC3: 3, VEC4: 4 };
function glb(file) {
  const b = fs.readFileSync(file);
  const length = b.readUInt32LE(12);
  const json = JSON.parse(b.subarray(20, 20 + length));
  const bin = b.subarray(28 + length);
  const get = (i) => {
    const a = json.accessors[i], start = bin.byteOffset + (json.bufferViews[a.bufferView].byteOffset || 0);
    const T = TYPE[a.componentType], n = a.count * WIDTH[a.type];
    return new T(bin.buffer.slice(start, start + n * T.BYTES_PER_ELEMENT));
  };
  return new Map(json.nodes.map((node) => {
    const p = json.meshes[node.mesh].primitives[0];
    return [node.name, { v: get(p.attributes.POSITION), n: get(p.attributes.NORMAL), c: get(p.attributes.COLOR_0), i: get(p.indices) }];
  }));
}
// ratio < 1: segitiga dikurangi, untuk ramai-ramai di papan
function pack(name, file, ratio = 1) {
  const meshes = glb(path.join(root, "mesh", name + ".glb"));
  const head = [], chunks = [];
  for (const e of entries[name]) {
    const s = meshes.get(e.id);
    if (!s) throw new Error(`Mesh ${e.id} tidak ada di ${name}.glb; pahat ulang (lihat README)`);
    let index = new Uint32Array(s.i), old = s.v.length / 3;
    if (ratio < 1 && index.length > 900) {
      const goal = Math.max(300, Math.floor((index.length * ratio) / 3)) * 3;
      index = MeshoptSimplifier.simplifyWithAttributes(index, s.v, 3, s.n, 3, [0.4, 0.4, 0.4], null, goal, 0.03)[0];
    }
    // urutkan ulang supaya mudah dimampatkan dan cepat digambar
    const [map, n] = MeshoptEncoder.reorderMesh(index, true, true);
    const keep = new Uint32Array(n);
    for (let k = 0; k < old; k++) if (map[k] !== 0xffffffff) keep[map[k]] = k;
    const lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9];
    for (const k of keep) for (let a = 0; a < 3; a++) (lo[a] = Math.min(lo[a], s.v[k * 3 + a])), (hi[a] = Math.max(hi[a], s.v[k * 3 + a]));
    const sz = hi.map((x, a) => Math.max(x - lo[a], 1e-6));
    const pos = new Uint16Array(n * 4), nor = new Int8Array(n * 4), col = new Uint8Array(n * 4);
    keep.forEach((k, i) => {
      for (let a = 0; a < 3; a++) {
        pos[i * 4 + a] = Math.round(((s.v[k * 3 + a] - lo[a]) / sz[a]) * 65535);
        nor[i * 4 + a] = Math.round(s.n[k * 3 + a] * 127);
        col[i * 4 + a] = Math.round(Math.pow(s.c[k * 4 + a] / 65535, 1 / 2.2) * 255);
      }
    });
    const bytes = (a) => new Uint8Array(a.buffer, a.byteOffset, a.byteLength);
    const parts = [MeshoptEncoder.encodeVertexBuffer(bytes(pos), n, 8), MeshoptEncoder.encodeVertexBuffer(bytes(nor), n, 4),
      MeshoptEncoder.encodeVertexBuffer(bytes(col), n, 4), MeshoptEncoder.encodeIndexBuffer(bytes(index), index.length, 4)];
    chunks.push(...parts);
    const r = (x) => +x.toFixed(4);
    head.push({ ...e, n, f: index.length / 3, lo: lo.map(r), sz: sz.map(r), b: parts.map((p) => p.length) });
  }
  // isi berkas: panjang daftar (4 bita), daftar bagian (JSON), lalu bentuk yang dimampatkan
  const list = Buffer.from(JSON.stringify(head)), length = Buffer.alloc(4);
  length.writeUInt32LE(list.length);
  const data = Buffer.concat([length, list, zlib.deflateSync(Buffer.concat(chunks), { level: 9 })]);
  fs.writeFileSync(path.join(out, file), data);
  console.log(file, head.reduce((a, h) => a + h.f, 0), "segitiga", (data.length / 1e6).toFixed(2), "MB");
}
for (const name of Object.keys(entries)) pack(name, `hd-${name.toLowerCase()}.bin`);
pack("karakter", "hd-karakter-ringan.bin", 0.22);
// ukuran berkas map, untuk menampilkan persen unduhan
const data = JSON.parse(fs.readFileSync(path.join(out, "data.json"), "utf8"));
data.ukuran = Object.fromEntries(data.order.map((id) => [id, fs.statSync(path.join(out, `hd-${id.toLowerCase()}.bin`)).size]));
fs.writeFileSync(path.join(out, "data.json"), JSON.stringify(data));

// 4. halaman dan kode
await build({
  entryPoints: [path.join(root, "web/main.js")],
  outfile: path.join(out, "main.js"),
  bundle: true, format: "esm", minify: true, target: "es2022", legalComments: "eof", logLevel: "warning",
  nodePaths: [path.join(here, "node_modules")],
  loader: { ".woff2": "dataurl" },
  banner: { js: "/* Memakai three.js, luau-web, dan Luau (lisensi MIT); huruf Lilita One dan Nunito (SIL OFL). */" },
  external: ["module", "fs", "path", "url", "node:*"],
  plugins: [{
    name: "mercusuar",
    setup(b) {
      b.onResolve({ filter: /^aturan$/ }, () => ({ path: "aturan", namespace: "aturan" }));
      b.onLoad({ filter: /.*/, namespace: "aturan" }, () => ({ contents: rules(), loader: "text" }));
      // satu mesin untuk semua browser, supaya yang diuji sama dengan yang dimainkan
      b.onResolve({ filter: /Luau\.Web\.JSPI\.js$/ }, (a) => ({ path: path.join(a.resolveDir, "lib/Luau.Web.Asyncify.js") }));
    },
  }],
});
// Huruf ikut di dalam halaman. Berkas lain masuk folder bernama versi, jadi setiap terbitan utuh dan aman disimpan lama oleh browser.
const css = fs.readFileSync(path.join(out, "main.css"), "utf8");
fs.rmSync(path.join(out, "main.css"));
const files = fs.readdirSync(out).sort();
const hash = crypto.createHash("sha256");
for (const f of files) hash.update(f).update(fs.readFileSync(path.join(out, f)));
const versi = hash.digest("hex").slice(0, 10);
fs.mkdirSync(path.join(out, versi));
for (const f of files) fs.renameSync(path.join(out, f), path.join(out, versi, f));
fs.writeFileSync(path.join(out, "index.html"), read("web/index.html")
  .replace("<style>", () => `<style>\n${css.trim()}`)
  .replace('src="main.js"', `src="${versi}/main.js"`));
let total = 0;
for (const f of files) total += fs.statSync(path.join(out, versi, f)).size;
console.log("dist/web siap, versi", versi + ":", (total / 1e6).toFixed(1), "MB");
