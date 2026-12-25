// Panggung 3D versi web: langit, laut, peta, karakter, cahaya, dan percikan.
// Semua bentuk, gerakan, dan efek berasal dari data hasil alat/web/ambil.luau; di sini hanya cara menggambarnya.
import * as T from "three";
import HD from "./hd.js";
import { buatLedakan } from "./ledakan.js";
import { buatApi } from "./api.js";

// keadaan bersama: D = data dari kode game, papan = sedang di peta (bukan galeri)
export const G = { D: null, map: null, papan: true, time: 0, cv: document.getElementById("c") };
const R = new T.WebGLRenderer({ canvas: G.cv, antialias: false, powerPreference: "high-performance" });
R.shadowMap.enabled = true;
R.shadowMap.type = T.PCFSoftShadowMap;
const S = new T.Scene();
export const cam = new T.PerspectiveCamera(45, 1, 1, 900);

S.fog = new T.Fog(0x9a86a8, 130, 420);
const hemi = new T.HemisphereLight(0xe6dcff, 0x5a4a58, 2),
  fill = new T.DirectionalLight(0xffc890, 0);
fill.position.set(-70, 50, 30);
S.add(hemi, fill);
const sun = new T.DirectionalLight(0xffd9a8, 2.6);
sun.position.set(-30, 70, 45);
sun.target.position.set(28, 0, 0);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
Object.assign(sun.shadow.camera, { left: -60, right: 60, top: 50, bottom: -50, far: 220 });
sun.shadow.bias = -0.0012;
sun.shadow.normalBias = 1.5;
sun.shadow.autoUpdate = false;
S.add(sun, sun.target);
const HQ = HD(T, R, S, cam);
const std = (c, o = {}) => new T.MeshStandardMaterial({ color: c, roughness: 0.75, ...o });
// kumpulan balok: satu panggilan gambar per bentuk dan bahan
const cyl = new T.CylinderGeometry(0.5, 0.5, 1, 20).rotateZ(Math.PI / 2);
const GEO = { bola: new T.SphereGeometry(0.5, 20, 14), tabung: cyl, kotak: new T.BoxGeometry(1, 1, 1) };
const MAT = {
  polos: std(0xffffff, { roughness: 0.6 }),
  kayu: std(0xffffff, { roughness: 0.95 }),
  logam: std(0xffffff, { roughness: 0.38, metalness: 0.35 }),
  batu: std(0xffffff, { roughness: 0.92, flatShading: true }),
  neon: new T.MeshBasicMaterial({ color: 0xffffff }),
  kaca: std(0xffffff, { transparent: true, opacity: 0.26, roughness: 0.15, depthWrite: false }),
};
const pools = {},
  MAX = 2400;
const pool = (s, m) => {
  const k = s + m;
  if (!pools[k]) {
    const p = new T.InstancedMesh(GEO[s], MAT[m], m == "kaca" || m == "neon" ? 500 : MAX);
    p.setColorAt(0, new T.Color());
    p.frustumCulled = false;
    p.castShadow = m != "neon" && m != "kaca";
    p.receiveShadow = p.castShadow;
    p.count = 0;
    S.add(p);
    pools[k] = p;
  }
  return pools[k];
};
const glowTex = (() => {
  const c = document.createElement("canvas");
  c.width = c.height = 64;
  const g = c.getContext("2d"),
    r = g.createRadialGradient(32, 32, 0, 32, 32, 32);
  r.addColorStop(0, "rgba(255,190,90,.7)");
  r.addColorStop(1, "rgba(255,150,40,0)");
  g.fillStyle = r;
  g.fillRect(0, 0, 64, 64);
  return new T.CanvasTexture(c);
})();
const glows = [...Array(40)].map(() => {
  const s = new T.Sprite(
    new T.SpriteMaterial({ map: glowTex, blending: T.AdditiveBlending, depthWrite: false, opacity: 0.3, fog: false }),
  );
  s.visible = false;
  S.add(s);
  return s;
});
let glowN = 0;
export const V = (a) => new T.Vector3(...a),
  mat = (x, y, z, a = 0, b = 0, c = 0) => new T.Matrix4().makeRotationFromEuler(new T.Euler(a, b, c, "XYZ")).setPosition(x, y, z);
// mutu 'ringan' untuk papan yang ramai, 'detail' untuk galeri
export const rigs = { ringan: {}, detail: {} };
function prep(k, CH, mutu) {
  const src = G.D.rigs[k],
    r = { ...src },
    pv = {};
  r.parts = (Array.isArray(src.parts) ? src.parts : []).filter((p) => p.material == "neon" || p.material == "kaca" || p.color == "hitam" || p.color == "putih");
  r.J = src.joints.map((j) => {
    pv[j.name] = j.pivot;
    const p = j.parent ? pv[j.parent] : [0, 0, 0];
    return { ...j, o: j.pivot.map((v, i) => v - p[i]), off: mat(...j.pivot.map((v, i) => v - p[i])) };
  });
  r.P = r.parts.map((p) => ({
    ...p,
    sp: p.pos.map((v, i) => v - pv[p.joint][i]),
    rel: mat(...p.pos.map((v, i) => v - pv[p.joint][i]), ...p.rot),
    col: new T.Color().setRGB(...G.D.colors[p.color].map((v) => v / 255), T.SRGBColorSpace),
    pool: pool(p.shape, p.material || "polos"),
  }));
  r.P.push(
    ...CH.filter((m) => m.id.startsWith(k + "_")).map((m) => {
      const q = new T.InstancedMesh(m.geo, HQ.matOf(m), mutu == "detail" ? 6 : 160);
      q.frustumCulled = false;
      q.receiveShadow = true;
      // teritip, daun, tali, penghisap, dan bagian mungil lain menempel di badan, jadi bayangannya sudah diwakili badannya
      q.castShadow = ![5, 8, 14].includes(m.y) && Math.max(...m.sz) > 1 && !(k == "Gurita" && m.c[0] > 200);
      q.count = 0;
      S.add(q);
      pools["M" + mutu + m.id] = q;
      if (k == "Jangkar") { q.rusak = new T.InstancedBufferAttribute(new Float32Array(q.instanceMatrix.count), 1); m.geo.setAttribute("rs", q.rusak); }
      const jn = m.j || "badan";
      return {
        joint: jn,
        size: [1, 1, 1],
        rot: [0, 0, 0],
        sp: m.at.map((v, i) => v - pv[jn][i]),
        rel: mat(...m.at.map((v, i) => v - pv[jn][i])),
        pool: q,
        rusak: q.rusak,
        mesh: 1,
      };
    }),
  );
  r.Y = mat(0, 0, 0, 0, r.yaw, 0);
  rigs[mutu][k] = r;
}
export async function muatKarakter(mutu) {
  if (rigs[mutu].Ubur) return;
  const CH = await ambil(mutu == "detail" ? "hd-karakter.bin" : "hd-karakter-ringan.bin");
  for (const k in G.D.rigs) prep(k, CH, mutu);
}
const I = new T.Matrix4(),
  tmp = new T.Matrix4(),
  sc = new T.Matrix4();
function solve(r, base, pose) {
  const w = {},
    o = (n) => {
      const p = pose[n];
      return p ? mat(...p.slice(0, 6)) : I;
    },
    root = base.clone().multiply(r.Y).multiply(o("akar"));
  for (const j of r.J) {
    const h = j.parent ? w[j.parent].g : 1,
      q = j.scales ? (pose[j.name]?.[6] ?? j.rest ?? 1) : 1,
      m = (w[j.name] = (j.parent ? w[j.parent] : root)
        .clone()
        .multiply(h == 1 ? j.off : mat(...j.o.map((v) => v * h)))
        .multiply(o(j.name)));
    m.g = j.grow ? h * q : h;
    m.s = h * q;
  }
  return w;
}
const rel = (p, w) => {
  const g = w[p.joint].g;
  return g == 1 ? p.rel : mat(...p.sp.map((v) => v * g), ...p.rot);
};
export function draw(k, base, pose, mutu = "ringan", rusak = 0) {
  const r = rigs[mutu][k],
    w = solve(r, base, pose);
  for (const p of r.P) {
    const s = w[p.joint].s;
    if (k == "Tungku" && p.light) { glow(new T.Vector3().setFromMatrixPosition(w[p.joint]), Math.min(5.5, 4.6 * api.lentera(w[p.joint], s))); continue; }
    tmp.multiplyMatrices(w[p.joint], rel(p, w)).multiply(sc.makeScale(...p.size.map((v) => v * s)));
    const q = p.pool;
    if (k == "Jangkar" && p.joint == "retak") continue; // garis retak lama; di web retaknya digambar di permukaan batu
    if (q.count < q.instanceMatrix.count) {
      if (p.rusak) p.rusak.array[q.count] = rusak;
      q.setMatrixAt(q.count, tmp);
      p.mesh ? q.count++ : q.setColorAt(q.count++, p.col);
    }
    if (p.light) glow(new T.Vector3().setFromMatrixPosition(tmp), Math.min(5 * s * s, 9));
  }
}
// gerakan: sama seperti Anim.luau
function sample(k, c, t) {
  const q = G.D.clips[k][c],
    f = Math.min(t / q.length, 1) * q.n,
    i = Math.floor(f),
    u = f - i,
    o = {};
  for (const j in q.tracks) {
    const a = q.tracks[j][i],
      b = q.tracks[j][Math.min(i + 1, q.n)];
    o[j] = a.map((v, n) => v + (b[n] - v) * u);
  }
  return o;
}
const Z = [0, 0, 0, 0, 0, 0, 1];
export const newA = (k, c = "muncul") => ({
  k,
  base: "diam",
  clip: G.D.clips[k][c] ? c : "diam",
  t: G.D.clips[k][c] ? 0 : Math.random() * 6,
  from: null,
  fade: 0,
  last: {},
});
export function play(a, c) {
  if (!G.D.clips[a.k][c]) return;
  a.from = a.last;
  a.fade = 0.12;
  a.clip = c;
  a.t = 0;
}
export function setBase(a, b) {
  if (a.base != b && G.D.clips[a.k][b]) {
    a.base = b;
    if (G.D.clips[a.k][a.clip].loop) play(a, b);
  }
}
export function step(a, dt) {
  let q = G.D.clips[a.k][a.clip];
  a.t += dt;
  if (a.t >= q.length) {
    if (q.loop) a.t %= q.length;
    else if (a.clip == "mati") a.t = q.length;
    else play(a, a.base);
  }
  let p = sample(a.k, a.clip, a.t);
  if (a.from) {
    a.fade -= dt;
    if (a.fade <= 0) a.from = null;
    else {
      const u = a.fade / 0.12,
        m = {};
      for (const n of new Set([...Object.keys(a.from), ...Object.keys(p)])) {
        const x = a.from[n] || Z,
          y = p[n] || Z;
        m[n] = x.map((v, i) => v * u + y[i] * (1 - u));
      }
      p = m;
    }
  }
  return (a.last = p);
}
// dermaga
export const at = (l, x) => new T.Vector3((x - 1) * 8, 1, (l - 3) * 9);
const world = new T.Group();
S.add(world);
let mist = [];
const mistTex = (() => {
  const c = document.createElement("canvas");
  c.width = c.height = 128;
  const g = c.getContext("2d");
  for (let i = 0; i < 16; i++) {
    const x = 64 + Math.cos(i * 2.4) * (i * 2),
      y = 64 + Math.sin(i * 2.4) * (i * 1.6),
      r = g.createRadialGradient(x, y, 0, x, y, 32);
    r.addColorStop(0, "rgba(255,255,255,.22)");
    r.addColorStop(1, "rgba(255,255,255,0)");
    g.fillStyle = r;
    g.fillRect(0, 0, 128, 128);
  }
  return new T.CanvasTexture(c);
})();
const WM = {
    Metal: "logam",
    Wood: "kayu",
    WoodPlanks: "kayu",
    Slate: "batu",
    Sandstone: "pasir",
    Sand: "pasir",
    Neon: "neon",
    Brick: "kayu",
    Snow: "salju",
    Ice: "es",
    Marble: "pasir",
    Glass: "kristal",
    CorrodedMetal: "logam",
    Fabric: "kayu",
  },
  tower = new T.Group(),
  beam = new T.Group();
world.add(tower, beam);
let towerMats = [];
const planks = (() => {
  const c = document.createElement("canvas");
  c.width = c.height = 128;
  const g = c.getContext("2d");
  g.fillStyle = "#fff";
  g.fillRect(0, 0, 128, 128);
  for (let i = 0; i < 4; i++) {
    g.fillStyle = ["#f4ece4", "#e4d8cc", "#fff", "#ece0d4"][i];
    g.fillRect(0, i * 32, 128, 32);
    g.fillStyle = "#8a7060";
    g.fillRect(0, i * 32, 128, 2.5);
    g.fillStyle = "#d8c8b8";
    for (let k = 0; k < 5; k++) g.fillRect((k * 37 + i * 23) % 110, i * 32 + 6 + k * 5, 26, 1.4);
    g.fillStyle = "#6a5648";
    g.fillRect(6, i * 32 + 15, 3, 3);
    g.fillRect(119, i * 32 + 15, 3, 3);
  }
  const t = new T.CanvasTexture(c);
  t.colorSpace = T.SRGBColorSpace;
  t.anisotropy = 8;
  return t;
})();
const stone = (() => {
  const c = document.createElement("canvas");
  c.width = c.height = 128;
  const g = c.getContext("2d");
  g.fillStyle = "#fff";
  g.fillRect(0, 0, 128, 128);
  for (let i = 0; i < 260; i++) {
    g.fillStyle = i % 2 ? "rgba(110,90,80,.10)" : "rgba(255,255,255,.35)";
    const q = 2 + ((i * 7) % 11);
    g.beginPath();
    g.ellipse(Math.random() * 128, Math.random() * 128, q * 1.4, q * 0.8, i, 0, 7);
    g.fill();
  }
  g.strokeStyle = "rgba(90,70,64,.55)";
  g.lineWidth = 3;
  g.strokeRect(1, 1, 126, 126);
  g.lineWidth = 1;
  g.beginPath();
  g.moveTo(20, 0);
  g.lineTo(34, 22);
  g.lineTo(28, 40);
  g.moveTo(128, 86);
  g.lineTo(104, 94);
  g.lineTo(96, 112);
  g.stroke();
  const t = new T.CanvasTexture(c);
  t.colorSpace = T.SRGBColorSpace;
  t.anisotropy = 8;
  return t;
})();
const cv2 = (f) => {
    const c = document.createElement("canvas");
    c.width = c.height = 256;
    f(c.getContext("2d"));
    const t = new T.CanvasTexture(c);
    t.colorSpace = T.SRGBColorSpace;
    t.anisotropy = 8;
    return t;
  },
  rr = Math.random;
const TILE = {
  WoodPlanks: planks,
  Sandstone: stone,
  Slate: stone,
  Marble: cv2((g) => {
    g.fillStyle = "#fff";
    g.fillRect(0, 0, 256, 256);
    for (let i = 0; i < 60; i++) {
      g.fillStyle = `rgba(150,160,170,${rr() * 0.1})`;
      g.beginPath();
      g.ellipse(rr() * 256, rr() * 256, 40 * rr(), 18 * rr(), rr() * 3, 0, 7);
      g.fill();
    }
    g.strokeStyle = "rgba(110,112,90,.6)";
    g.lineWidth = 2.5;
    for (let i = 0; i < 2; i++) {
      let x = rr() * 80,
        y = i ? 0 : 256 * rr();
      g.beginPath();
      g.moveTo(x, y);
      while (x < 256) {
        x += 30 + rr() * 30;
        y += (rr() - 0.2) * 50;
        g.lineTo(x, y);
      }
      g.stroke();
    }
    g.strokeStyle = "rgba(120,130,130,.8)";
    g.lineWidth = 6;
    g.strokeRect(2, 2, 252, 252);
  }),
  Cobblestone: cv2((g) => {
    g.fillStyle = "#7fb0a8";
    g.fillRect(0, 0, 256, 256);
    for (let r = 6; r < 190; r += 17) {
      const n = Math.max(5, Math.round(r * 0.32));
      for (let i = 0; i < n; i++) {
        const a = (i / n) * 6.283,
          b = ((i + 0.88) / n) * 6.283;
        g.fillStyle = ["#fff", "#d8f0ec", "#b8e2dc", "#eefaf8"][(rr() * 4) | 0];
        g.beginPath();
        g.arc(128, 128, r + 14, a, b);
        g.arc(128, 128, r, b, a, true);
        g.fill();
      }
    }
    g.strokeStyle = "#6f9c96";
    g.lineWidth = 8;
    g.strokeRect(2, 2, 252, 252);
  }),
  Snow: cv2((g) => {
    g.fillStyle = "#fff";
    g.fillRect(0, 0, 256, 256);
    for (let i = 0; i < 500; i++) {
      g.fillStyle = i % 2 ? "rgba(160,184,226,.16)" : "rgba(255,255,255,.8)";
      g.beginPath();
      g.arc(rr() * 256, rr() * 256, 1 + rr() * 7, 0, 7);
      g.fill();
    }
    g.strokeStyle = "rgba(150,176,220,.6)";
    g.lineWidth = 8;
    g.strokeRect(0, 0, 256, 256);
  }),
  Ice: cv2((g) => {
    const r = g.createRadialGradient(128, 128, 10, 128, 128, 180);
    r.addColorStop(0, "#fff");
    r.addColorStop(1, "#a8d8f0");
    g.fillStyle = r;
    g.fillRect(0, 0, 256, 256);
    g.strokeStyle = "rgba(255,255,255,.75)";
    g.lineWidth = 2;
    for (let i = 0; i < 9; i++) {
      let x = 128,
        y = 128,
        a = i * 0.7 + rr() * 0.3;
      g.beginPath();
      g.moveTo(x, y);
      for (let k = 0; k < 5; k++) {
        a += (rr() - 0.5) * 0.7;
        x += Math.cos(a) * 32;
        y += Math.sin(a) * 32;
        g.lineTo(x, y);
      }
      g.stroke();
    }
    g.strokeStyle = "#fff";
    g.lineWidth = 9;
    g.strokeRect(0, 0, 256, 256);
  }),
};
const EX = { Teras: 1.2, Kapal: 1.25, Gua: 1.25, Kota: 0.74, Beku: 1.05, Dermaga: 1 };
const MOOD = {
  Teras: {
    sun: [0.965, 0.115, -0.235],
    sunL: [78, 46, -52],
    sunC: 0xffa866,
    sunI: 3,
    hemi: [0xcdbcf0, 0x6a5048, 1.7],
    fill: 1.15,
    fog: 0x8d7aa0,
    sea: 0x31517e,
  },
  Kapal: {
    sun: [0.9, 0.2, 0.3],
    sunL: [-50, 80, 30],
    sunC: 0xc4d4ff,
    sunI: 2.1,
    hemi: [0xb8c8ea, 0x54485a, 2.5],
    fill: 1.3,
    fog: 0x35466a,
    sea: 0x123c50,
    sky: 3,
    shine: 0.35,
  },
  Gua: {
    sun: [0.95, 0.3, -0.1],
    sunL: [50, 90, -20],
    sunC: 0xa9b4ff,
    sunI: 1.3,
    hemi: [0xa4b0ee, 0x2c5a66, 2.3],
    fill: 0.9,
    fog: 0x1c1f48,
    sea: 0x145a86,
    sky: 5,
    shine: 0.25,
  },
  Kota: {
    sun: [0.2, 0.95, -0.1],
    sunL: [-14, 90, 24],
    sunC: 0xfff4dc,
    sunI: 2,
    hemi: [0xc8f2ff, 0xc09a72, 1.8],
    fill: 0.5,
    fog: 0x167a9c,
    sea: 0xe0bf88,
    sky: 4,
    flat: 1,
    shine: 1,
  },
  Beku: {
    sun: [0.9, 0.3, 0.2],
    sunL: [-40, 80, 40],
    sunC: 0xc4d8ff,
    sunI: 1.7,
    hemi: [0xc4dcff, 0x6a88b0, 2.2],
    fill: 0.5,
    fog: 0x1a2c62,
    sea: 0x123c64,
    sky: 2,
    shine: 0.25,
  },
  Dermaga: {
    sun: [-0.55, 0.13, -0.83],
    sunL: [-58, 70, 45],
    sunC: 0xffd9a8,
    sunI: 2.6,
    hemi: [0xe6dcff, 0x5a4a58, 2],
    fill: 0,
    fog: 0x9a86a8,
    sea: 0x2c6f86,
  },
};
function buildWorld() {
  const map = G.map;
  for (const g of [world, tower, beam])
    for (const o of [...g.children])
      if (o.isMesh) {
        g.remove(o);
        o.material.dispose();
        o.dispose?.();
      }
  towerMats = [];
  const mp = G.D.maps[G.map],
    [tx, tz] = mp.tower,
    mo = MOOD[G.map],
    sets = {};
  sky.material.uniforms.sd.value.set(...mo.sun).normalize();
  sky.material.uniforms.cl.value = G.map == "Teras" ? 1 : 0;
  sky.material.uniforms.md.value = mo.sky || 0;
  sea.material.roughness = mo.flat ? 0.95 : 0.12;
  sea.material.clearcoat = mo.flat ? 0 : 0.6;
  sea.material.userData.k.value = mo.flat ? 0 : 1;
  sea.position.y = mo.flat ? 0.38 : -2.5;
  seaFlat = !!mo.flat;
  sun.position.set(28 + mo.sunL[0], mo.sunL[1], mo.sunL[2]);
  sun.color.set(mo.sunC);
  sun.intensity = mo.sunI;
  hemi.color.set(mo.hemi[0]);
  hemi.groundColor.set(mo.hemi[1]);
  hemi.intensity = mo.hemi[2];
  fill.color.set(G.map == "Teras" || G.map == "Dermaga" ? 0xffc890 : G.map == "Kota" ? 0xfff0d8 : 0x9ab4e8);
  S.fog.color.set(mo.fog);
  HQ.setEnv(sky);
  sea.material.color.set(mo.sea);
  mist.forEach((m) => S.remove(m));
  mist = (Array.isArray(mp.mist) ? mp.mist : []).flatMap(([x, y, z, s, mr, mg, mb], i) =>
    [0, 1].map((k) => {
      const m = new T.Sprite(
        new T.SpriteMaterial({
          map: mistTex,
          color: new T.Color(mr / 255, mg / 255, mb / 255),
          transparent: true,
          opacity: 0.17,
          depthWrite: false,
          rotation: i + k * 2,
        }),
      );
      m.position.set(x + (k - 0.5) * s * 0.8, y + k * 2, z + (k - 0.5) * s * 0.5);
      m.scale.set(s * 1.7, s * 0.62, 1);
      m.visible = true;
      m.bx = m.position.x;
      m.ph = i * 1.7 + k;
      S.add(m);
      return m;
    }),
  );
  for (const m of mp.hi) {
    const q = new T.Mesh(m.geo, HQ.matOf(m));
    q.position.set(...m.at);
    q.castShadow = m.y != 11 && m.sz[1] < 150;
    q.receiveShadow = true;
    if (m.g == "m") {
      q.material.transparent = true;
      towerMats.push(q.material);
    }
    (m.g == "m" ? tower : world).add(q);
  }
  for (const w of mp.parts) {
    const [x, y, z, a, b, c, sx, sy, sz, r, g, bl, m, sh, tr, gr] = w;
    const k = [sh, WM[m] || "polos", tr, gr, gr == "p" ? m : ""].join();
    (sets[k] = sets[k] || []).push(w);
  }
  for (const k in sets) {
    const [sh, m, tr, gr, w0] = k.split(","),
      L = sets[k],
      geo = sh == "Cylinder" ? GEO.tabung : sh == "Ball" ? GEO.bola : GEO.kotak;
    const mt =
      m == "neon"
        ? new T.MeshBasicMaterial()
        : std(
            0xffffff,
            m == "logam"
              ? { roughness: 0.38, metalness: 0.35 }
              : gr == "p"
                ? { map: TILE[w0] || stone, roughness: w0 == "Ice" ? 0.18 : 0.85 }
                : m == "salju"
                  ? { roughness: 1 }
                  : m == "es"
                    ? { roughness: 0.15, flatShading: true }
                    : m == "kristal"
                      ? {
                          roughness: 0.15,
                          flatShading: true,
                          onBeforeCompile: (x) => {
                            x.fragmentShader = x.fragmentShader.replace(
                              "#include <emissivemap_fragment>",
                              "#include <emissivemap_fragment>\ntotalEmissiveRadiance+=vColor*.28;",
                            );
                          },
                        }
                      : m == "batu"
                        ? { roughness: 0.9, flatShading: true }
                        : { roughness: 0.85 },
          );
    if (+tr || gr == "m") {
      mt.transparent = true;
      mt.opacity = 1 - tr;
      if (+tr) mt.depthWrite = false;
    }
    if (gr == "s") {
      mt.blending = T.AdditiveBlending;
      mt.opacity *= 0.5;
      mt.fog = false;
    }
    if (gr == "m") towerMats.push(mt);
    const q = new T.InstancedMesh(geo, mt, L.length);
    L.forEach((w, i) => {
      const M = mat(w[0] - (gr == "s" ? mp.hub[0] : 0), w[1], w[2] - (gr == "s" ? mp.hub[1] : 0), w[3], w[4], w[5]).scale(
        new T.Vector3(w[6], w[7], w[8]),
      );
      q.setMatrixAt(i, M);
      q.setColorAt(i, new T.Color().setRGB(w[9] / 255, w[10] / 255, w[11] / 255, T.SRGBColorSpace));
    });
    q.castShadow = m != "neon" && !+tr;
    q.receiveShadow = q.castShadow;
    q.frustumCulled = false;
    (gr == "m" ? tower : gr == "s" ? beam : world).add(q);
  }
  beam.position.set(mp.hub[0], 0, mp.hub[1]);
  pita.forEach((p) => S.remove(p));
  pita = (Array.isArray(mp.pita) ? mp.pita : []).map(([x, y, z, w, h, r, g, b, dn, cl], i) => {
    const o = new T.Mesh(
      PG,
      new T.ShaderMaterial({
        transparent: true,
        depthWrite: false,
        blending: T.AdditiveBlending,
        side: T.DoubleSide,
        uniforms: {
          c: { value: new T.Color().setRGB(r / 255, g / 255, b / 255, T.SRGBColorSpace) },
          o: { value: (1 - cl) * (dn ? 0.4 : 0.3) },
          d: { value: dn },
        },
        vertexShader: "varying vec2 u;void main(){u=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}",
        fragmentShader:
          "varying vec2 u;uniform vec3 c;uniform float o,d;void main(){float e=smoothstep(0.,.35,u.x)*smoothstep(1.,.65,u.x);float y=clamp(u.y,0.,1.),v=d>.5?pow(y,1.3):smoothstep(0.,.14,y)*pow(1.-y,1.3);gl_FragColor=vec4(c,o*e*v);}",
      }),
    );
    o.scale.set(w * 1.7, h, 1);
    o.position.set(x, y + h / 2, z);
    o.by = o.position.y;
    o.i = i;
    S.add(o);
    return o;
  });
  wx.visible = !!mp.cuaca;
  wx.kind = mp.cuaca;
  const W = WX[mp.cuaca];
  if (W) {
    wx.material.color.set(W.c);
    wx.material.opacity = W.o;
    wx.count = W.n;
    for (let i = 0; i < W.n; i++)
      wp[i] = [Math.random() * 190 - 65, Math.random() * W.h + W.y, Math.random() * 150 - 75, Math.random() * 6];
  }
}
const PG = new T.PlaneGeometry(1, 1);
let pita = [],
  seaFlat = false;
const WX = {
    salju: { c: 0xffffff, o: 0.9, n: 420, h: 62, y: -2, v: [1.6, -6, 1], s: [0.38, 0.38, 0.38] },
    hujan: { c: 0xa9c8f0, o: 0.32, n: 620, h: 62, y: -2, v: [-8, -95, 0], s: [0.09, 3.4, 0.09] },
    gelembung: { c: 0xd8fbff, o: 0.5, n: 90, h: 60, y: 0, v: [0, 5, 0], s: [0.7, 0.7, 0.7] },
  },
  wp = [];
const wx = new T.InstancedMesh(
  new T.SphereGeometry(0.5, 6, 5),
  new T.MeshBasicMaterial({ transparent: true, depthWrite: false }),
  620,
);
wx.frustumCulled = false;
wx.visible = false;
S.add(wx);
function weather(dt) {
  if (!wx.visible) return;
  const W = WX[wx.kind];
  for (let i = 0; i < W.n; i++) {
    const p = wp[i];
    p[0] += W.v[0] * dt + Math.sin(G.time + p[3]) * dt * 0.8;
    p[1] += W.v[1] * dt;
    p[2] += W.v[2] * dt;
    if (p[1] < W.y) {
      p[1] += W.h;
    } else if (p[1] > W.y + W.h) p[1] -= W.h;
    if (p[0] < -65) p[0] += 190;
    if (p[0] > 125) p[0] -= 190;
    if (p[2] > 75) p[2] -= 150;
    const nr = (p[0] - cam.position.x) ** 2 + (p[2] - cam.position.z) ** 2 < 260 ? 0 : 1;
    tmp.makeScale(...W.s.map((v) => v * nr)).setPosition(p[0], p[1], p[2]);
    wx.setMatrixAt(i, tmp);
  }
  wx.instanceMatrix.needsUpdate = true;
}
// petir: garis patah di langit dan kilat cahaya
let bolt = null,
  nextBolt = 3,
  flash = 0;
function storm(dt) {
  flash = Math.max(0, flash - dt * 2.2);
  if (bolt) {
    bolt.material.opacity = Math.min(1, flash * 1.5);
    if (flash <= 0) {
      S.remove(bolt);
      bolt = null;
    }
  }
  hemi.intensity =
    MOOD[G.map].hemi[2] * (G.map == "Teras" || G.map == "Dermaga" ? 0.75 : G.map == "Kota" ? 0.45 : 0.6) * (1 + flash * 1.3);
  if (!G.D.maps[G.map].storm || !G.papan) return;
  nextBolt -= dt;
  if (nextBolt > 0) return;
  nextBolt = 3 + Math.random() * 5;
  flash = 1;
  if (bolt) S.remove(bolt);
  const a = Math.random() < 0.6 ? Math.random() * 1.2 - 0.6 : Math.random() * 6.3,
    L = [];
  let x = 30 + Math.cos(a) * 300,
    y = 170,
    z = Math.sin(a) * 300;
  while (y > 0) {
    const n = [x + (Math.random() - 0.5) * 34, y - 14 - Math.random() * 16, z + (Math.random() - 0.5) * 34];
    L.push([x, y, z, ...n]);
    [x, y, z] = n;
  }
  bolt = new T.InstancedMesh(GEO.kotak, new T.MeshBasicMaterial({ color: 0xd4e4ff, transparent: true, fog: false }), L.length);
  L.forEach(([a, b, c, d, e, f], i) => {
    const u = V([a, b, c]),
      w = V([d, e, f]);
    bolt.setMatrixAt(
      i,
      new T.Matrix4()
        .lookAt(u, w, V([0, 1, 0]))
        .scale(V([2, 2, u.distanceTo(w) + 1]))
        .setPosition(u.add(w).multiplyScalar(0.5)),
    );
  });
  bolt.frustumCulled = false;
  S.add(bolt);
}
// peta diambil saat dibutuhkan; hanya satu peta yang disimpan di memori kartu grafis
// Unduhan yang macet 10 detik diputus lalu dicoba lagi (3 kali), dan bisa dibatalkan lewat `batal`.
export async function ambil(file, { batal, maju } = {}) {
  for (let coba = 1; ; coba++) {
    const putus = new AbortController(), ikut = () => putus.abort();
    batal?.addEventListener("abort", ikut);
    let jam;
    const denyut = () => { clearTimeout(jam); jam = setTimeout(ikut, 10000); };
    try {
      if (batal?.aborted) throw new Error("dibatalkan");
      denyut();
      const r = await fetch(new URL(file, import.meta.url), { signal: putus.signal, cache: coba > 1 ? "reload" : "default" }); // sefolder dengan main.js
      if (!r.ok) throw new Error(file + " " + r.status);
      const isi = [], baca = r.body.getReader();
      let n = 0;
      for (;;) {
        denyut();
        const { done, value } = await baca.read();
        if (done) break;
        isi.push(value);
        maju?.((n += value.length));
      }
      const b = await new Blob(isi).arrayBuffer();
      return file.endsWith(".json") ? JSON.parse(new TextDecoder().decode(b)) : await HQ.unpack(b);
    } catch (e) {
      if (batal?.aborted || coba == 3) throw e;
      console.warn("Unduhan diulang:", file, e);
      await new Promise((f) => setTimeout(f, 600 * coba));
    } finally {
      clearTimeout(jam);
      batal?.removeEventListener("abort", ikut);
    }
  }
}
// hanya satu map yang diunduh pada satu waktu; memilih map lain membatalkan unduhan sebelumnya
let unduhan = null;
export async function pilihPeta(id, maju) {
  unduhan?.abort();
  unduhan = null;
  if (G.map == id) return true;
  const ini = (unduhan = new AbortController()), M = G.D.maps[id], nama = id.toLowerCase();
  let isi, hi;
  try {
    [isi, hi] = await Promise.all([
      ambil("map-" + nama + ".json", { batal: ini.signal }),
      ambil("hd-" + nama + ".bin", { batal: ini.signal, maju: (n) => maju?.(Math.min(99, Math.round((n / G.D.ukuran[id]) * 100))) }),
    ]);
  } catch (e) {
    if (ini.signal.aborted) return false;
    throw e;
  }
  if (ini.signal.aborted) { hi.forEach((m) => m.geo.dispose()); return false; }
  unduhan = null;
  for (const m of (G.map && G.D.maps[G.map].hi) || []) m.geo.dispose();
  if (G.map) G.D.maps[G.map].hi = null;
  Object.assign(M, isi, { hi });
  G.map = id;
  buildWorld();
  return true;
}
// langit senja di segala arah
const sky = new T.Mesh(
  new T.SphereGeometry(700, 32, 20),
  new T.ShaderMaterial({
    side: T.BackSide,
    depthWrite: false,
    fog: false,
    uniforms: { sd: { value: new T.Vector3(0, 0, 1) }, cl: { value: 1 }, md: { value: 0 }, tm: { value: 0 } },
    vertexShader: "varying vec3 p;void main(){p=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}",
    fragmentShader: `varying vec3 p;uniform vec3 sd;uniform float cl,md,tm;
float h2(vec2 a){return fract(sin(dot(a,vec2(127.1,311.7)))*43758.5);}float ns(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 a){return ns(a)*.5+ns(a*2.1)*.27+ns(a*4.3)*.15+ns(a*8.7)*.08;}
void main(){vec3 d=normalize(p);float h=clamp(d.y,0.,1.);
if(md>1.5){vec3 c;if(md<2.5){c=mix(vec3(.13,.22,.46),vec3(.02,.04,.15),pow(h,.45));vec2 g=d.xz/(abs(d.y)+.35)*70.;vec2 i=floor(g);float s=h2(i);c+=step(.965,s)*smoothstep(.4,.0,length(fract(g)-.5))*(.5+.5*sin(tm*2.+s*90.))*smoothstep(.02,.2,d.y);}
else if(md<3.5){vec2 q=d.xz/(h+.22)+tm*.012;float k=fb(q*1.3);c=mix(vec3(.24,.32,.46),vec3(.07,.10,.20),smoothstep(0.,.6,h));c=mix(c,vec3(.30,.37,.50),smoothstep(.42,.75,k)*.8);c*=.75+.5*fb(q*3.);}
else if(md<4.5){c=mix(vec3(.05,.42,.56),vec3(.10,.72,.82),smoothstep(-.05,.45,d.y));c=mix(c,vec3(.75,1.,.98),smoothstep(.55,1.,d.y));}
else{c=mix(vec3(.10,.17,.42),vec3(.02,.03,.12),pow(h,.5));vec2 q=d.xz/(h+.2);c+=vec3(.10,.12,.24)*smoothstep(.5,.8,fb(q*1.4));}
gl_FragColor=vec4(pow(c,vec3(2.2)),1.);return;}
float az=max(dot(normalize(vec3(d.x,0.,d.z)),normalize(vec3(sd.x,0.,sd.z))),0.);
vec3 lo=mix(vec3(.50,.42,.60),vec3(1.,.55,.30),pow(az,4.));vec3 c=mix(lo,mix(vec3(.42,.32,.54),vec3(.62,.36,.48),pow(az,3.)),smoothstep(0.,.2,h));c=mix(c,vec3(.19,.18,.38),smoothstep(.12,.75,h));
vec2 q=d.xz/(d.y+.16);float k=smoothstep(.46,.72,fb(q*1.1+3.))*smoothstep(.02,.12,h)*cl;vec3 cc=mix(vec3(.30,.25,.42),vec3(.98,.50,.40),pow(az,6.)*(1.-smoothstep(.1,.4,h)));c=mix(c,cc,k*.75);
float s=dot(d,sd);c+=vec3(1.,.55,.2)*.4*pow(max(s,0.),40.);c=mix(c,vec3(1.,.88,.56),smoothstep(.9972,.9980,s));c=pow(c,vec3(2.2));c+=vec3(3.,1.9,.8)*smoothstep(.9972,.9980,s);gl_FragColor=vec4(c,1.);}`,
  }),
);
sky.renderOrder = 2; // laut lalu langit digambar paling akhir, jadi bagian yang tertutup map tidak ikut dihitung
S.add(sky);
const post = (d, d2, h, x, y, z, m) => {
  const o = new T.Mesh(new T.CylinderGeometry(d2 / 2, d / 2, h, 48), m);
  o.position.set(x, y, z);
  o.castShadow = o.receiveShadow = true;
  return o;
};
const sea = new T.Mesh(new T.PlaneGeometry(1300, 1300).rotateX(-Math.PI / 2), HQ.sea(0x2c6f86));
sea.position.y = -2.5;
sea.renderOrder = 1;
S.add(sea);
const stage = post(17, 18, 1, 0, 0.5, 0, std(0x8a6248, { map: planks, roughness: 0.7 }));
S.add(stage);
// efek
const FXN = 1000,
  mk = (g) => {
    const m = new T.InstancedMesh(
      g,
      new T.ShaderMaterial({
        transparent: true,
        depthWrite: false,
        vertexShader:
          "attribute float al;varying float a;varying vec3 c;void main(){a=al;c=instanceColor;gl_Position=projectionMatrix*modelViewMatrix*instanceMatrix*vec4(position,1.);}",
        fragmentShader: "varying float a;varying vec3 c;void main(){gl_FragColor=vec4(c,a);\n#include <colorspace_fragment>\n}",
      }),
      FXN,
    );
    m.setColorAt(0, new T.Color());
    m.al = new T.InstancedBufferAttribute(new Float32Array(FXN), 1);
    m.geometry.setAttribute("al", m.al);
    m.frustumCulled = false;
    m.count = 0;
    S.add(m);
    return m;
  };
const fxBall = mk(new T.SphereGeometry(0.5, 12, 8)),
  fxRing = mk(cyl.clone());
let sweeps = [],
  live = [],
  shots = [],
  late = [];
const RGB = (c) => new T.Color().setRGB(c[0] / 255, c[1] / 255, c[2] / 255, T.SRGBColorSpace);
export function sparks(n, p, wait = 0) {
  if (wait) {
    late.push({ f: () => sparks(n, p), t: wait });
    p = p.clone();
    return;
  }
  const besar = G.D.fx.LEDAKAN[n];
  if (n == "moncong") boom.tembak(p, mutu > 1 ? 0.6 : 1);
  if (n == "kena") boom.hantam(p, mutu > 1 ? 0.6 : 1);
  if (besar) boom.meledak(besar, p, mutu > 1 ? 0.6 : 1);
  const l = G.D.fx[n];
  for (const g of l[(Math.random() * l.length) | 0])
    if (live.length < 900) live.push({ g, p: p.clone(), t: 0, c: g.C || (g.C = RGB(g.color)) });
}
// batu Penyu melambung tinggi dan jatuh tepat setelah `lama` detik
let lontaran = [];
const BATUAN = RGB([128, 122, 134]);
export function lontar(a, b, lama) { lontaran.push({ a: a.clone(), b: b.clone(), t: 0, lama, r: Math.random() * 6 }); }
// besi yang dicabut magnet: serpihan pelat terbang dari musuh ke ujung magnet
export function cabut(a, b) { for (let i = 0; i < 7; i++) lontaran.push({ a: a.clone().add(V([ac(-1.4, 1.4), ac(-0.8, 1.2), ac(-1.4, 1.4)])), b: b.clone().add(V([ac(-0.4, 0.4), ac(-0.3, 0.3), ac(-0.4, 0.4)])), t: -i * 0.035, lama: 0.42, r: Math.random() * 6, besi: 1 }); }
const PELAT = [[132, 82, 62], [96, 74, 68], [178, 48, 44]].map(RGB);
function langkahLontar(dt) {
  lontaran = lontaran.filter((s, i) => {
    s.t += dt;
    if (s.t < 0) return true;
    const k = Math.min(s.t / s.lama, 1), p = s.a.clone().lerp(s.b, s.besi ? k * k : k);
    if (!s.besi) p.y += 4 * k * (1 - k) * 9;
    const q = s.besi ? pool("kotak", "logam") : pool("kerikil", "batu"), z = s.besi ? 0.7 * (1 - k * 0.4) : 2.1;
    if (q.count < q.instanceMatrix.count) { q.setMatrixAt(q.count, tmp.makeRotationFromEuler(sudut.set(s.r + s.t * 9, s.t * 6, 0)).scale(new T.Vector3(z, s.besi ? z * 0.25 : z, z)).setPosition(p)); q.setColorAt(q.count++, s.besi ? PELAT[i % 3] : BATUAN); }
    if (k < 1) return true;
    if (!s.besi) { boom.debuBatu(p, 2.2, 1); pecahan(p, 9, 0.6, 0.8, 9); }
    return false;
  });
}
// api menjalar di sepanjang jalur
export function bakar(jalur, dariX) { for (let i = 0; i <= 18; i++) late.push({ t: i * 0.04, f: () => boom.semburApi(at(jalur, 1).add(V([i * 4.2, 1, 0]))) }); }
export function shoot(a, b, es = false) {
  const far = a.distanceTo(b);
  shots.push({ a: a.clone(), b: b.clone(), far, t: 0, d: Math.min(0.55, Math.max(0.08, far / (es ? 60 : 95))), tr: 0, es });
}
function put(m, p, s, c, al, flat) {
  if (m.count >= FXN) return;
  tmp
    .makeRotationZ(flat ? Math.PI / 2 : 0)
    .scale(m == fxRing ? new T.Vector3(0.15, s, s) : new T.Vector3(s, s, s))
    .setPosition(p);
  m.setMatrixAt(m.count, tmp);
  m.setColorAt(m.count, c);
  m.al.array[m.count++] = al;
}
const boom = buatLedakan(S, cam), api = buatApi(S, pools);
// Bara keluar dari lentera di titik p; `tuju` memberi titik angka Bara di layar
export const bara = (p, tuju) => { boom.percik(p, mutu > 1 ? 8 : 18, 1.2); api.keluar(p, tuju, (o, n) => boom.percik(o, n, 0.35)); };
// titik di depan kamera yang tampak di posisi layar (x, y)
export function titikLayar(x, y, jarak = 14) { const r = jari(x, y); return { titik: r.at(jarak, new T.Vector3()), besar: 0.32 }; }
export const getar = () => boom.getar(); // guncangan kamera, 0 = diam
// Serpihan batu sungguhan: terpental, memantul di lantai, diam sebentar, lalu hilang.
let kerikil = [];
GEO.kerikil = (() => {
  const g = new T.IcosahedronGeometry(0.5, 1), p = g.attributes.position;
  for (let i = 0; i < p.count; i++) {
    const x = p.getX(i), y = p.getY(i), z = p.getZ(i), r = 0.72 + 0.42 * Math.abs(Math.sin(Math.round(x * 50) * 1.3 + Math.round(y * 50) * 2.1 + Math.round(z * 50) * 0.7));
    p.setXYZ(i, x * r, y * r * 0.72, z * r);
  }
  return g;
})();
const WARNA_BATU = [[127, 118, 132], [104, 96, 112], [146, 134, 140], [88, 80, 96]].map(RGB), sudut = new T.Euler();
const ac = (a, b) => a + Math.random() * (b - a);
function pecahan(p, n, besar, lebar, laju) {
  for (let i = 0; i < n && kerikil.length < 260; i++) {
    const a = ac(0, 6.28), v = laju * ac(0.35, 1);
    kerikil.push({ p: new T.Vector3(p.x + ac(-lebar, lebar), p.y + ac(-lebar, lebar), p.z + ac(-lebar, lebar)), v: new T.Vector3(Math.cos(a) * v + laju * 0.25, ac(0.3, 1.2) * laju, Math.sin(a) * v), r: [ac(0, 6), ac(0, 6), ac(0, 6)], w: ac(-14, 14), z: besar * ac(0.4, 1) ** 1.5, t: 0, umur: ac(1.6, 2.8), c: WARNA_BATU[(Math.random() * 4) | 0] });
  }
}
function langkahKerikil(dt) {
  const q = pool("kerikil", "batu");
  kerikil = kerikil.filter((k) => {
    k.t += dt;
    const lantai = 1.02 + k.z * 0.3;
    k.v.y -= 38 * dt;
    k.p.addScaledVector(k.v, dt);
    if (k.p.y < lantai) { k.p.y = lantai; const pantul = Math.abs(k.v.y) > 3; k.v.y = pantul ? -k.v.y * 0.36 : 0; const g = pantul ? 0.62 : Math.exp(-9 * dt); k.v.x *= g; k.v.z *= g; k.w *= g; }
    k.r[0] += k.w * dt; k.r[2] += k.w * 0.7 * dt;
    const z = k.z * Math.min(1, (k.umur - k.t) / 0.35);
    if (z <= 0) return false;
    if (q.count < q.instanceMatrix.count) { q.setMatrixAt(q.count, tmp.makeRotationFromEuler(sudut.set(...k.r)).scale(new T.Vector3(z, z, z)).setPosition(k.p)); q.setColorAt(q.count++, k.c); }
    return true;
  });
}
export function gigit(p, kuat = 1) { boom.debuBatu(p, kuat); pecahan(p, Math.round(7 * kuat), 0.42 + 0.1 * kuat, 0.35, 8 + kuat * 1.5); }
export function runtuh(p) { const q = p.clone(); q.y += 2.6; boom.debuBatu(q, 3.4, 1.7); pecahan(q, 34, 1.25, 1.6, 8); }
// Sambaran listrik: garis patah yang bergetar melewati titik-titik `jalan`, dengan cabang kecil dan percikan di tiap sasaran.
let petir = [];
const INTI = RGB([255, 246, 190]).multiplyScalar(2.6), TEPI = RGB([255, 196, 60]).multiplyScalar(1.7), arahB = new T.Vector3(), putar = new T.Quaternion(), sumbuX = new T.Vector3(1, 0, 0);
export function sambar(jalan) {
  petir.push({ jalan, t: 0 });
  jalan.slice(1).forEach((p, i) => late.push({ t: i * 0.05, f: () => boom.percik(p, mutu > 1 ? 6 : 12, 1.7) }));
}
function ruas(a, b, tebal, c) {
  const q = pool("kotak", "neon");
  if (q.count >= q.instanceMatrix.count) return;
  arahB.subVectors(b, a);
  const l = arahB.length();
  if (l < 1e-3) return;
  tmp.compose(new T.Vector3().addVectors(a, b).multiplyScalar(0.5), putar.setFromUnitVectors(sumbuX, arahB.multiplyScalar(1 / l)), new T.Vector3(l + tebal * 0.4, tebal, tebal));
  q.setMatrixAt(q.count, tmp);
  q.setColorAt(q.count++, c);
}
function langkahPetir(dt) {
  petir = petir.filter((s) => {
    s.t += dt;
    const k = 1 - s.t / 0.34;
    if (k <= 0) return false;
    if (!reda && Math.random() < 0.12) return true; // berkedip
    for (let i = 1; i < s.jalan.length; i++) {
      if (s.t < (i - 1) * 0.05) break;
      const a = s.jalan[i - 1], b = s.jalan[i], n = Math.max(4, Math.round(a.distanceTo(b) / 1.5));
      let lama = a;
      for (let j = 1; j <= n; j++) {
        const u = j / n, g = j == n ? 0 : 0.75, p = new T.Vector3().lerpVectors(a, b, u);
        p.x += ac(-g, g); p.y += ac(-g, g) + (i > 1 ? 2.2 * Math.sin(u * Math.PI) : 0); p.z += ac(-g, g);
        ruas(lama, p, 0.2 * k + 0.04, TEPI); ruas(lama, p, 0.12 * k + 0.05, INTI);
        if (j < n && Math.random() < 0.3) ruas(p, new T.Vector3(p.x + ac(-1.4, 1.4), p.y + ac(-1.2, 1.4), p.z + ac(-1.4, 1.4)), 0.1 * k + 0.03, TEPI);
        lama = p;
      }
      glow(b, 6 * k);
    }
    return true;
  });
}
const reda = matchMedia("(prefers-reduced-motion:reduce)").matches;
const BESI = RGB([58, 54, 56]);
function peluru(p) {
  const q = pool("bola", "logam");
  if (q.count >= q.instanceMatrix.count) return;
  q.setMatrixAt(q.count, tmp.makeScale(1.15, 1.15, 1.15).setPosition(p));
  q.setColorAt(q.count++, BESI);
}
const ES = RGB([196, 232, 255]).multiplyScalar(1.15);
function bolaEs(p) {
  const q = pool("bola", "neon");
  if (q.count >= q.instanceMatrix.count) return;
  q.setMatrixAt(q.count, tmp.makeScale(1.05, 1.05, 1.05).setPosition(p));
  q.setColorAt(q.count++, ES);
}
export const semburApi = (p) => boom.semburApi(p);
export const embusBeku = (p) => boom.beku(p, 5, 0.9);
export function stepFx(dt) {
  boom.langkah(dt);
  langkahKerikil(dt);
  langkahPetir(dt);
  langkahLontar(dt);
  api.langkah(dt, glow);
  sweeps = sweeps.filter((w) => {
    w.x += 72 * dt;
    while (w.last < w.x) {
      w.last += G.D.fx.SWEEP;
      boom.sapuan(V([w.last, 1, w.z]), w.ke++);
    }
    return w.x < w.end;
  });
  fxBall.count = fxRing.count = 0;
  late = late.filter((l) => (l.t -= dt) > 0 || (l.f(), 0));
  shots = shots.filter((s) => {
    s.t += dt;
    const k = Math.min(s.t / s.d, 1),
      p = s.a.clone().lerp(s.b, k);
    p.y += 4 * k * (1 - k) * Math.min(s.far * 0.05, 2.2);
    // ekor asap tipis di belakang peluru besi
    while (s.tr < k * s.far) {
      const u = s.tr / s.far,
        o = s.a.clone().lerp(s.b, u);
      o.y += 4 * u * (1 - u) * Math.min(s.far * 0.05, 2.2);
      s.tr += mutu > 1 ? 3 : 1.5;
      s.es ? boom.beku(o) : boom.ekor(o);
    }
    s.es ? bolaEs(p) : peluru(p);
    if (k >= 1) {
      sparks(s.es ? "beku" : "kena", s.b);
      if (s.es) boom.beku(s.b, 9, 1.5);
      return 0;
    }
    return 1;
  });
  live = live.filter((l) => {
    l.t += dt;
    const g = l.g,
      s = l.t - g.delay,
      k = s / g.life;
    if (k < 0) return 1;
    if (k >= 1) return 0;
    const z = g.from + (g.to - g.from) * (g.to > g.from ? 1 - (1 - k) ** 2 : k * k),
      p = new T.Vector3(l.p.x + g.vel[0] * s, l.p.y + g.vel[1] * s - (g.gravity * s * s) / 2, l.p.z + g.vel[2] * s);
    put(g.shape == "bola" ? fxBall : fxRing, p, z, l.c, 1 - (g.fade ? g.fade + (1 - g.fade) * k : 0), g.shape == "gelang");
    return 1;
  });
  for (const m of [fxBall, fxRing]) {
    m.instanceMatrix.needsUpdate = true;
    m.instanceColor.needsUpdate = true;
    m.al.needsUpdate = true;
  }
}
export function glow(p, s) {
  if (glowN < glows.length) {
    const g = glows[glowN++];
    g.visible = true;
    g.position.copy(p);
    g.scale.setScalar(s);
  }
}
// lingkaran cahaya hangat Ikan Sungut di lantai
const sinar = [...Array(12)].map(() => {
  const m = new T.Mesh(new T.PlaneGeometry(30, 32).rotateX(-Math.PI / 2), new T.MeshBasicMaterial({ map: glowTex, color: 0xffc46a, blending: T.AdditiveBlending, transparent: true, depthWrite: false, opacity: 0.4, fog: false }));
  m.visible = false; S.add(m);
  return m;
});
export function terangi(titik) {
  sinar.forEach((m, i) => { m.visible = !!titik[i]; if (titik[i]) { m.position.set(titik[i].x, 1.25, titik[i].z); m.material.opacity = 0.42 + 0.05 * Math.sin(G.time * 3 + i); } });
}
export const nanti = (t, f) => late.push({ t, f });
export const sapu = (z, x, end) => sweeps.push({ z, x, last: x + 2, end, ke: 0 });
// apakah titik (x, z) sedang dilewati sapuan Terompet Kabut
export const tersapu = (x, z) => sweeps.some((w) => Math.abs(w.z - z) < 2 && x < w.x + 12);
export const embus = (p) => boom.embus(p);
export const clearFx = () => {
  sweeps = [];
  live = [];
  shots = [];
  late = [];
  boom.bersih();
  kerikil = [];
  petir = [];
  lontaran = [];
  api.bersih();
};

// tanda petak: menyala saat memilih kartu, dan satu bingkai untuk petak yang disorot
const MAX_PETAK = 60,
  tanda = new T.InstancedMesh(
    new T.PlaneGeometry(7.2, 8.2).rotateX(-Math.PI / 2),
    new T.MeshBasicMaterial({ color: 0xffd27a, transparent: true, opacity: 0.2, depthWrite: false }),
    MAX_PETAK,
  );
tanda.frustumCulled = false;
tanda.count = 0;
S.add(tanda);
const sorot = new T.Mesh(
  new T.RingGeometry(3.3, 3.9, 40).rotateX(-Math.PI / 2),
  new T.MeshBasicMaterial({ color: 0xfff3dc, transparent: true, opacity: 0.9, depthWrite: false }),
);
sorot.visible = false;
S.add(sorot);
export function tandai(petak) {
  tanda.count = petak.length;
  petak.forEach(([l, c], i) => {
    const p = at(l, c);
    tanda.setMatrixAt(i, mat(p.x, 1.14, p.z));
  });
  tanda.instanceMatrix.needsUpdate = true;
}
// petak yang terjangkau tembakan dari (l, c)
const jangkau = new T.InstancedMesh(tanda.geometry, new T.MeshBasicMaterial({ color: 0x7fe0ff, transparent: true, opacity: 0.3, depthWrite: false }), 12);
jangkau.frustumCulled = false;
jangkau.count = 0;
S.add(jangkau);
export function sorotPetak(l, c, sejauh = 0, sekitar = false) {
  jangkau.count = 0;
  if (l && sejauh) for (let x = c + 1; x <= Math.min(9, c + sejauh); x++) { const p = at(l, x); jangkau.setMatrixAt(jangkau.count++, mat(p.x, 1.16, p.z)); }
  if (l && sekitar) for (let a = l - 1; a <= l + 1; a++) for (let x = c - 1; x <= c + 1; x++) if ((a != l || x != c) && a >= 1 && a <= 5 && x >= 1 && x <= 9) { const p = at(a, x); jangkau.setMatrixAt(jangkau.count++, mat(p.x, 1.16, p.z)); }
  jangkau.instanceMatrix.needsUpdate = true;
  sorot.visible = !!l;
  if (l) {
    const p = at(l, c);
    sorot.position.set(p.x, 1.2, p.z);
  }
}
// lingkaran emas di kaki penjaga level 2 dan 3, sama seperti di Roblox
const EMAS = RGB([255, 176, 74]);
export function cincin(p, level) {
  for (let i = 2; i <= level; i++) {
    const q = pool("tabung", "neon");
    if (q.count >= 500) return;
    const d = 5.4 + (i - 2) * 1.2;
    tmp
      .makeRotationZ(Math.PI / 2)
      .scale(new T.Vector3(0.25, d, d))
      .setPosition(p.x, p.y + 0.32 - i * 0.1, p.z);
    q.setMatrixAt(q.count, tmp);
    q.setColorAt(q.count++, EMAS);
  }
}

// ukuran dan mutu: menyesuaikan kekuatan perangkat. r = ketajaman, s = bayangan diperbarui tiap s bingkai, h = penghalusan tepi.
// Pilihan otomatis berhenti di HEMAT - 1: gambar tetap tajam dan bayangan tetap ada. HEMAT hanya bila dipilih pemain.
const MUTU = [
  { r: 1.75, s: 1, h: 4 },
  { r: 1.3, s: 2, h: 4 },
  { r: 1, s: 3, h: 4 },
  { r: 1, s: 6, h: 2 },
  { r: 0.65, s: 12, h: 2 },
];
const HEMAT = MUTU.length - 1;
let caraMutu = "otomatis", lancar = 0, batas = 0; // batas = tingkat terbaik yang masih dicoba
let mutu = 0,
  kotak = [1, 1],
  hitung = 0,
  lambat = 0,
  contoh = 0;
export function ukuran(w, h) {
  kotak = [w, h];
  R.setPixelRatio(Math.min(devicePixelRatio, MUTU[mutu].r));
  R.setSize(w, h, false);
  const v = R.getDrawingBufferSize(new T.Vector2());
  HQ.size(v.x, v.y);
  G.cv.style.height = h + "px";
  cam.aspect = w / h;
  cam.updateProjectionMatrix();
}
export function ukurMutu(dt) {
  if (dt > 3 || document.hidden) {
    contoh = lambat = lancar = 0;
    return;
  }
  if (caraMutu != "otomatis") return;
  contoh++;
  lambat += dt;
  if (lambat < 2.5) return;
  const fps = contoh / lambat;
  contoh = lambat = 0;
  lancar = fps > 50 ? lancar + 1 : 0;
  if (fps < 32 && mutu < HEMAT - 1) {
    pakaiMutu(mutu + 1);
    batas = mutu; // tingkat di atasnya terbukti berat, jadi tidak dicoba lagi sampai pertandingan berikutnya
  } else if (lancar >= 3 && mutu > batas) pakaiMutu(mutu - 1);
}
function pakaiMutu(n) {
  mutu = n; lancar = 0;
  HQ.halus(MUTU[n].h);
  sun.castShadow = n != HEMAT;
  sun.shadow.needsUpdate = true;
  ukuran(...kotak);
}
export function aturMutu(cara) {
  caraMutu = cara; batas = contoh = lambat = 0;
  pakaiMutu(cara == "hemat" ? HEMAT : 0);
}
// perlambatan sesaat (memuat map, program lain) tidak boleh menurunkan gambar untuk seterusnya
export function segarkanMutu() {
  contoh = lambat = lancar = 0;
  if (caraMutu == "otomatis" && batas > 0) batas--;
}
export const mutuKini = () => mutu;

export function mulaiBingkai(dt) {
  G.time += dt;
  beam.rotation.y = G.time * 0.35;
  sky.material.uniforms.tm.value = G.time;
  sea.material.userData.t.value = G.time;
  HQ.waktu.value = G.time;
  weather(dt);
  storm(dt);
  wx.visible = G.papan && !!G.D.maps[G.map].cuaca;
  world.visible = G.papan;
  stage.visible = !G.papan;
  fill.intensity = G.papan ? MOOD[G.map].fill : 2.4;
  for (const o of pita) {
    o.visible = G.papan;
    o.position.y = o.by + Math.sin(G.time * 0.5 + o.i * 0.6) * (o.scale.y > 90 && o.by > 90 ? 7 : 0);
    o.rotation.y = Math.atan2(cam.position.x - o.position.x, cam.position.z - o.position.z);
  }
  for (const m of mist) {
    m.visible = G.papan;
    m.position.x = m.bx + Math.sin(G.time * 0.12 + m.ph) * 6;
  }
  tanda.material.opacity = 0.16 + 0.08 * Math.sin(G.time * 4);
  for (const k in pools) pools[k].count = 0;
  glows.forEach((g) => (g.visible = false));
  glowN = 0;
}
function kirimPool() {
  for (const k in pools) {
    const p = pools[k];
    // hanya isi yang terpakai yang dikirim ke kartu grafis; yang kosong tidak digambar sama sekali
    if (!(p.visible = p.count > 0)) continue;
    for (const a of [p.instanceMatrix, p.rusak, p.instanceColor]) if (a) {
      a.clearUpdateRanges();
      a.addUpdateRange(0, p.count * a.itemSize);
      a.needsUpdate = true;
    }
  }
}
export function selesaiBingkai(k, jarak, fokus) {
  kirimPool();
  sky.position.copy(cam.position);
  const map = G.map;
  const far = map == "Kota" ? 260 : map == "Teras" || map == "Dermaga" ? 430 : map == "Kapal" ? 520 : 900;
  S.fog.near = jarak + (map == "Kota" ? 20 : 60);
  S.fog.far = jarak + far;
  const nr = G.papan && map == "Gua" ? Math.max(1, jarak - 96) : 1;
  if (Math.abs(cam.near - nr) > 0.5) {
    cam.near = nr;
    cam.updateProjectionMatrix();
  }
  // mercusuar tembus pandang bila menghalangi kamera
  const [tx, tz] = G.D.maps[map].tower,
    dx = fokus.x - cam.position.x,
    dz = fokus.z - cam.position.z,
    q = Math.min(1, Math.max(0, ((tx - cam.position.x) * dx + (tz - cam.position.z) * dz) / (dx * dx + dz * dz || 1))),
    hx = cam.position.x + dx * q - tx,
    hz = cam.position.z + dz * q - tz,
    hide = hx * hx + hz * hz < 81;
  for (const m of towerMats) m.opacity += ((hide ? 0.06 : 1) - m.opacity) * k;
  if (hitung++ % MUTU[mutu].s == 0) sun.shadow.needsUpdate = true;
  boom.isiUdara(HQ.gel);
  if (!G.tanpaGambar) HQ.render(EX[map] || 1);
}

// gambar kartu: karakter dipotret sekali saat game dimuat
export function potret(kinds, warna) {
  const z = 176,
    c = new T.PerspectiveCamera(30, 1, 0.1, 100),
    simpan = S.children.map((o) => [o, o.visible]),
    fog = S.fog;
  for (const [o] of simpan) if (!o.isLight) o.visible = false;
  S.fog = null;
  S.background = new T.Color(warna);
  for (const k in pools) pools[k].visible = true;
  sun.shadow.needsUpdate = true;
  const hasil = {};
  R.setPixelRatio(1);
  R.setSize(z, z, false);
  R.toneMapping = T.ACESFilmicToneMapping;
  fill.intensity = 1.6;
  for (const k of kinds) {
    for (const n in pools) pools[n].count = 0;
    const a = newA(k, "diam");
    a.t = 0;
    if (k == "Landak") a.base = a.clip = "siap";
    draw(k, mat(0, 0, 0), sample(k, a.clip, 0));
    kirimPool();
    const t = k == "Jangkar" ? 3.4 : k == "KembangApi" ? 3.3 : k == "Landak" ? 2 : { Setrum: 3.9, Cumi: 4.2, KudaLaut: 4.4, Kerang: 2.9, Sungut: 4.1, Duri: 1.2, Penyu: 3.8, Obor: 4.4, Magnet: 4, Teritip: 3.8, Mutiara: 2.2 }[k] || 3,
      d = k == "Landak" ? 14 : { Setrum: 20, Cumi: 20, KudaLaut: 21, Kerang: 18, Sungut: 21, Duri: 15, Penyu: 21, Obor: 22, Magnet: 21, Teritip: 20, Mutiara: 21 }[k] || 17;
    c.position.set(d * 0.62, t + d * 0.3, d * 0.74);
    c.lookAt(0, t, 0);
    sun.shadow.needsUpdate = true;
    R.setRenderTarget(null);
    R.render(S, c);
    hasil[k] = G.cv.toDataURL("image/jpeg", 0.88);
  }
  R.toneMapping = T.NoToneMapping;
  S.background = null;
  S.fog = fog;
  for (const [o, v] of simpan) o.visible = v;
  ukuran(...kotak);
  return hasil;
}
export const layar = (p) => {
  const v = p.clone().project(cam);
  return { x: ((v.x + 1) / 2) * kotak[0], y: ((1 - v.y) / 2) * kotak[1], z: v.z };
};
export const jari = (x, y) => {
  const r = new T.Raycaster();
  r.setFromCamera(new T.Vector2((x / kotak[0]) * 2 - 1, 1 - (y / kotak[1]) * 2), cam);
  return r.ray;
};
export const Vek = T.Vector3;

export const letak = (x, y, z) => new T.Matrix4().makeTranslation(x, y, z);
// letak sambil berputar di sekitar tengah badannya (musuh yang terhempas)
export const letakPutar = (p, rx, ry, rz, tengah = 3) => new T.Matrix4().makeRotationFromEuler(new T.Euler(rx, ry, rz)).setPosition(p.x, p.y + tengah, p.z).multiply(letak(0, -tengah, 0));
// lingkaran cahaya yang mengembang: gema Genderang dan mercusuar yang terserang
export function gema(p, besar, warna) {
  live.push({ g: { shape: "gelang", from: 4, to: besar, life: 0.45, delay: 0, vel: [0, 0, 0], gravity: 0, fade: 0.35 }, p: p.clone(), t: 0, c: RGB(warna) });
}
