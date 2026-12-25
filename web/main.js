// Permainan versi web: menghubungkan aturan (mesin.js), panggung 3D (gambar.js), dan tombol di layar.
import "./huruf.css";
import * as P from "./gambar.js";
import * as S from "./suara.js";
import { nyalakan } from "./mesin.js";

const { G, at, V } = P;
const $ = (id) => document.getElementById(id);
const teks = $("teks"), pena = teks.getContext("2d");
const KOTAK = 0.1; // detik per langkah aturan, sama dengan server Roblox

/* ---------- simpanan di perangkat ini ---------- */
const simpanan = (() => {
  try { return JSON.parse(localStorage.getItem("mercusuar")) || {}; } catch { return {}; }
})();
const MENANG = 99;
simpanan.rekor ||= {}; // gelombang terjauh per map; MENANG = pernah menang
if (!simpanan.v) {
  // rekor dari masa 10 gelombang: kemenangan dipertahankan, angka gelombang lama tidak sebanding lagi
  for (const k in simpanan.rekor) { if (simpanan.rekor[k] > 10) simpanan.rekor[k] = MENANG; else delete simpanan.rekor[k]; }
  simpanan.v = 2;
}
simpanan.bintang ||= {}; // bintang terbaik per map
for (const k in simpanan.rekor) if (simpanan.rekor[k] == MENANG) simpanan.bintang[k] ||= 1; // menang sebelum ada bintang
const simpan = () => { try { localStorage.setItem("mercusuar", JSON.stringify(simpanan)); } catch {} };

/* ---------- keadaan ---------- */
let foto = {}; // gambar kartu
let mesin, daftar, papan = null; // papan = keadaan terakhir dari aturan
let layar = "muat"; // muat | menu | main | jeda | akhir | galeri | panduan
let laju = 1, sisa = 0, sibuk = false, ronde = 0;
let kartu = null, dipilih = null, info = null;
let penjaga = new Map(), musuh = new Map(), pergi = [], terompet = [], angka = [];
const reda = matchMedia("(prefers-reduced-motion:reduce)").matches;

/* ---------- pesan ---------- */
let pesanAkhir = 0, seruAkhir = 0;
function pesan(isi, buruk = false, lama = 2.6) {
  $("pesan").textContent = isi;
  $("pesan").className = buruk ? "buruk" : "";
  pesanAkhir = performance.now() + lama * 1000;
}
function seru(isi) {
  $("seru").textContent = isi;
  $("seru").hidden = false;
  seruAkhir = performance.now() + 1900;
}

/* ---------- kamera ---------- */
const SUDUT = { utama: "Papan", penjaga: "Hadap laut", putar: "Putar 360°", depan: "Depan musuh", belakang: "Belakang musuh" };
const kam = { nama: "utama", yaw: 0, pitch: 40, zoom: 1, fokus: V([28, 0, 0]), putar: false };
const lihat = { yaw: -30, pitch: 36, jarak: 130, fokus: V([28, 0, 0]), fov: 45 };
let L = 1, T = 1, terdepan = null;
const tegak = () => L / T < 1.05;
function pandangan(nama) {
  if (nama != "utama") return G.D.cam[nama];
  // layar tegak: dari belakang mercusuar supaya petak tetap besar untuk jari
  return tegak() ? { yaw: -90, pitch: 55, focus: [30, 0, 0], tegak: true } : { yaw: 0, pitch: 56, focus: [28, 0, 2] };
}
function pilihSudut(nama) {
  const v = pandangan(nama);
  kam.putar = nama == "putar" && !(kam.putar && kam.nama == nama);
  kam.nama = nama;
  kam.pitch = v.pitch;
  kam.zoom = 1;
  kam.fokus.set(...v.focus);
  if (nama != "putar") kam.yaw += ((((v.yaw - kam.yaw + 180) % 360) + 360) % 360) - 180;
  gambarSudut();
}
function gambarSudut() {
  $("sudut").innerHTML = Object.entries(SUDUT).map(([k, n]) => `<button id="s-${k}" data-k="${k}" aria-pressed="${k == "putar" ? kam.putar : k == kam.nama}">${n}</button>`).join("");
}
function aturKamera(dt) {
  const { cam } = P, v = G.papan ? pandangan(kam.nama) : {}, aspek = L / T, tan = Math.tan(Math.PI / 8);
  if (kam.putar) kam.yaw += 14 * dt;
  if (G.papan && v.follow && terdepan) kam.fokus.copy(terdepan).add(V([0, 3, 0]));
  let jarak;
  if (!G.papan) jarak = Math.max(9 / tan, 7 / (tan * aspek)) * ({ Gurita: 1.5, Hantu: 1.25, Cumi: 1.25, KudaLaut: 1.25, Sungut: 1.2, Penyu: 1.2, Obor: 1.3, Magnet: 1.25, Belut: 1.3, Kepiting: 1.1, Setrum: 1.2 }[galeri.k] || 1);
  else if (v.tegak) jarak = Math.max(31 / (tan * aspek), 58 / tan / 1.6) + 3;
  else if (v.distance) jarak = v.distance * Math.max(1, (v.wide || 0.9) / aspek);
  else jarak = Math.max(56 / tan / 1.75, 47 / (tan * aspek));
  jarak *= kam.zoom;
  const k = 1 - Math.exp(-6 * dt), fov = (G.papan && v.fov) || 45;
  lihat.fov += (fov - lihat.fov) * k;
  if (Math.abs(cam.fov - lihat.fov) > 0.01) { cam.fov = lihat.fov; cam.updateProjectionMatrix(); }
  lihat.yaw += (kam.yaw - lihat.yaw) * k;
  lihat.pitch += (kam.pitch - lihat.pitch) * k;
  lihat.jarak += (jarak - lihat.jarak) * k;
  lihat.fokus.lerp(kam.fokus, 1 - Math.exp(-3.5 * dt));
  const y = (lihat.yaw * Math.PI) / 180, p = (lihat.pitch * Math.PI) / 180;
  cam.position.set(Math.sin(y) * Math.cos(p), Math.sin(p), Math.cos(y) * Math.cos(p)).multiplyScalar(lihat.jarak).add(lihat.fokus);
  cam.lookAt(lihat.fokus);
  const g = reda ? 0 : P.getar();
  if (g > 0.01) { const w = performance.now() / 1000; cam.position.add(V([Math.sin(w * 71) * g, Math.sin(w * 83 + 1) * g, Math.sin(w * 67 + 2) * g])); cam.rotateZ(Math.sin(w * 59) * g * 0.012); }
  cam.updateMatrixWorld();
  P.selesaiBingkai(k, lihat.jarak, lihat.fokus);
}
function pas() {
  L = innerWidth;
  const bar = layar == "galeri" ? $("galeri") : layar == "menu" || layar == "muat" || (layar == "panduan" && asalPanduan == "menu") ? null : $("kartu");
  T = Math.max(innerHeight - (bar?.offsetHeight || 0), 120);
  P.ukuran(L, T);
  const r = Math.min(devicePixelRatio, 2);
  teks.width = L * r; teks.height = T * r; teks.style.height = T + "px";
  pena.setTransform(r, 0, 0, r, 0, 0);
}
let tegakLama = null;
addEventListener("resize", () => {
  pas();
  if (kam.nama == "utama" && tegakLama !== tegak()) pilihSudut("utama");
  tegakLama = tegak();
});

/* ---------- menyamakan panggung dengan aturan ---------- */
const kunci = (jalur, petak) => jalur * 100 + petak;
const isiPetak = (jalur, petak) => [...penjaga.values()].find((u) => u.k != "Mutiara" && u.petak == kunci(jalur, petak));
const kubahDi = (jalur, petak) => [...penjaga.values()].find((u) => u.k == "Mutiara" && u.petak == kunci(jalur, petak));
// Kubah Mutiara menempati petak yang sama dengan penjaga lain; aturan sebenarnya ada di Sim.place
function bolehPasang(k, jalur, petak) {
  const isi = isiPetak(jalur, petak), kubah = kubahDi(jalur, petak);
  return k == "Mutiara" ? isi?.k != "Duri" && !(kubah?.hp >= 100) : !isi && !(k == "Duri" && kubah);
}
const tempatTerompet = (jalur) => { const h = G.D.maps[G.map].horn; return V([h[0], h[1], at(jalur, 1).z]); };
const titik = (p, x, y, z) => p.clone().add(V([x, y, z]));

function sesuaikan(u, hp, siap, sakit) {
  const c = G.D.clips[u.k], a = u.a;
  if (u.k == "Landak" && siap && a.base != "siap") { a.base = "siap"; P.play(a, "bangun"); }
  else if (c.kunyah) P.setBase(a, siap ? "kunyah" : "diam");
  else if (c.lelah) {
    P.setBase(a, hp <= 50 ? "lelah" : "diam");
    if (sakit && c[a.clip].loop) P.play(a, hp <= 50 ? "kenaLelah" : "kena");
  }
}
function terapkan(s) {
  papan = s;
  hilang.clear(); tersapu.clear();
  const ditelan = new Map(s.events.filter((e) => e.t == "lahap" && e.utuh).map((e) => [e.id, e]));
  const ada = new Set(), meledak = new Set(), mati = new Set();
  for (const e of s.events) { if (e.t == "ranjau") meledak.add(e.id); if (e.t == "mati") mati.add(e.id); }
  for (const [id, k, jalur, petak, level, hp, siap] of s.units) {
    ada.add(id);
    let u = penjaga.get(id);
    if (!u) S.bunyi("pasang", sisi(petak));
    if (!u) penjaga.set(id, (u = { k, a: P.newA(k), pos: at(jalur, petak), petak: kunci(jalur, petak), hp, level, gigit: -9, rusak: 0 }));
    if (level > u.level) { u.level = level; P.play(u.a, "aksi"); P.sparks("bara", titik(u.pos, 0, 4, 0)); S.bunyi("naik", sisi(petak)); }
    const sakit = hp < u.hp && G.time - u.gigit > 0.5;
    sesuaikan(u, hp, siap, sakit);
    if (sakit) {
      u.gigit = G.time;
      S.bunyi("gigit", sisi(petak));
      // tiap gigitan mengambil sepotong batu; lewat separuh nyawa batunya retak besar
      if (k == "Jangkar") P.gigit(titik(u.pos, 1.9, 2 + Math.random() * 2.6, Math.random() * 1.6 - 0.8), hp <= 50 && u.hp > 50 ? 2.4 : 1);
    }
    u.hp = hp;
  }
  for (const [id, u] of penjaga) if (!ada.has(id)) {
    penjaga.delete(id);
    if (u.k == "Jangkar") hilang.set(u.petak, u);
    if (meledak.has(id)) { P.play(u.a, "aksi"); pergi.push({ k: u.k, a: u.a, pos: u.pos, sisa: 0.28 }); }
  }
  s.horns.forEach((siap, i) => P.setBase(terompet[i], siap ? "diam" : "habis"));
  ada.clear();
  for (const [id, k, jalur, x, hp, , gigit] of s.enemies) {
    ada.add(id);
    const tuju = at(jalur, x);
    let e = musuh.get(id);
    if (!e && k == "Gurita") S.bunyi("bos", 0.4);
    if (!e && k == "Hantu") S.bunyi("hantu", 0.4);
    if (!e) musuh.set(id, (e = { k, a: P.newA(k), pos: tuju.clone(), hp, kaget: 0 }));
    if (hp < e.hp) e.kaget = 1;
    e.tuju = tuju; e.hp = hp;
    P.setBase(e.a, gigit ? "serang" : "diam");
  }
  for (const [id, e] of musuh) if (!ada.has(id)) {
    musuh.delete(id);
    const mulut = ditelan.get(id);
    if (mulut) { // tersedot ke dalam mulut Kerang
      const d = at(mulut.lane, mulut.x).sub(e.pos);
      pergi.push({ k: e.k, a: e.a, pos: e.pos.clone(), sisa: 0.2, v: V([d.x * 4.6, 9, d.z * 4.6]), r: [0, 0, 0], w: [0, 0, 5] });
      continue;
    }
    // kena Terompet Kabut: badannya terhempas ke laut bersama kabut
    if (mati.has(id) && (P.tersapu(e.pos.x, e.pos.z) || s.events.some((q) => q.t == "tiup" && Math.abs(at(q.lane, 1).z - e.pos.z) < 2))) {
      tersapu.add(id);
      pergi.push({ k: e.k, a: e.a, pos: e.pos.clone(), sisa: 1.5, v: V([46 + Math.random() * 16, 15 + Math.random() * 8, (Math.random() - 0.5) * 12]), r: [0, 0, 0], w: [(Math.random() - 0.5) * 7, (Math.random() - 0.5) * 6, -5 - Math.random() * 5] });
    } else if (mati.has(id) && G.D.clips[e.k].mati) { P.play(e.a, "mati"); pergi.push({ k: e.k, a: e.a, pos: e.pos, sisa: 1 }); }
  }
  s.events.forEach(kejadian);
  tampilkan();
}
const hilang = new Map(); // Batu Kantuk yang baru saja lenyap, supaya runtuh sebagai batu
const tersapu = new Set(); // musuh yang mati karena Terompet Kabut
const titikBara = () => { const k = $("bara").getBoundingClientRect(); return P.titikLayar(k.left, k.top + k.height / 2); };
const sisi = (x) => (x - 5) / 8; // letak suara kiri-kanan mengikuti petak
function kejadian(e) {
  S.bunyi(e.t, e.lane ? sisi(e.x) : 0);
  const p = e.lane ? titik(at(e.lane, e.x), 0, 2.4, 0) : V([0, 0, 0]), u = e.lane && isiPetak(e.lane, e.x);
  switch (e.t) {
    case "beku":
    case "tembak": {
      const es = e.t == "beku", dua = e.n == 2; // tembakan kedua Kuda Laut keluar dari kembarannya yang toska
      if (u && !dua) P.play(u.a, "aksi");
      const m = u ? u.pos.clone().add(V(P.rigs.ringan[u.k].muzzle)) : titik(p, 3, 0, 0);
      if (dua) { m.y += 0.45; m.z -= 2.6; }
      es ? P.embusBeku(m) : P.sparks("moncong", m);
      const sasaran = titik(at(e.lane, e.to), -2.7, 3, 0); // bagian depan badan musuh, supaya hantamannya terlihat
      sasaran.x = Math.max(sasaran.x, m.x + 1);
      P.shoot(m, sasaran, es);
      break;
    }
    case "semprot": {
      if (u) P.play(u.a, "aksi");
      const pusat = u ? u.pos.clone().add(V(P.rigs.ringan.Teritip.muzzle)) : titik(p, 2, 3, 0);
      for (const [l, x] of e.path) {
        const m = titik(pusat, 0, 0, (l - e.lane) * 1.1), q = titik(at(l, x), -2.7, 3, 0);
        if (l == e.lane) P.sparks("moncong", m);
        P.shoot(m, q);
      }
      break;
    }
    case "lontar": {
      if (u) P.play(u.a, "aksi");
      const awal = u ? u.pos.clone().add(V(P.rigs.ringan.Penyu.muzzle)) : titik(p, 0, 6, 0);
      P.nanti(0.08, () => P.lontar(awal, titik(at(e.lane, e.to), 0, 1.2, 0), 0.77));
      break;
    }
    case "bakar": P.bakar(e.lane, e.x); break;
    case "cabut": {
      if (u) P.play(u.a, "aksi");
      const q = at(e.dari, e.to);
      P.cabut(titik(q, 0, 3.4, 0), u ? u.pos.clone().add(V(P.rigs.ringan.Magnet.muzzle)) : titik(p, 0, 5, 0));
      P.sparks("moncong", titik(q, 0, 3.4, 0));
      break;
    }
    case "tusuk":
      if (u) P.play(u.a, "aksi");
      P.sparks("serpih", titik(p, 0, -0.6, 0));
      break;
    case "lahap": {
      if (u) P.play(u.a, "aksi");
      if (!e.utuh) P.sparks("hancur", titik(at(e.lane, e.to), 0, 3, 0));
      break;
    }
    case "sambar": {
      if (u) P.play(u.a, "aksi");
      const awal = u ? u.pos.clone().add(V(P.rigs.ringan.Setrum.muzzle)) : titik(p, 2, 2, 0);
      P.sambar([awal, ...e.path.map(([l, x]) => titik(at(l, x), -0.6, 3.6, 0))]);
      break;
    }
    case "gema": P.gema(p, 24, [120, 200, 214]); break;
    case "ledak": P.sparks("ledak", p); break;
    case "bara":
      if (u) P.play(u.a, "aksi");
      P.nanti(0.4, () => P.bara(titik(p, 0, 3.4, 0), titikBara));
      P.nanti(0.4, () => angka.push({ p: titik(p, 0, 4, 0), isi: "+" + e.n, t: 0 }));
      break;
    case "mati":
      if (!tersapu.has(e.id)) P.sparks("mati", p, G.D.clips[e.kind].mati ? 0.5 : 0.01);
      if (e.kind == "Gurita") P.gema(p, 26, [158, 140, 226]);
      break;
    case "ranjau": P.sparks("ranjau", p, 0.26); break;
    case "tiup":
      P.play(terompet[e.lane - 1], "aksi");
      P.embus(tempatTerompet(e.lane).add(V(P.rigs.ringan.Terompet.muzzle)));
      P.sapu(p.z, -6, 77);
      pesan(`Terompet Kabut menyelamatkan jalur ${e.lane}!`);
      break;
    case "hancur": hilang.has(kunci(e.lane, e.x)) ? P.runtuh(at(e.lane, e.x)) : P.sparks("hancur", p); break;
    case "kena": P.gema(V([-9, 6, p.z]), 22, [242, 230, 206]); pesan("Mercusuar diserang!", true); break;
    case "gelombang": S.suasana(layar, true); seru(e.n == papan.waves ? "Gelombang terakhir!" : "Gelombang " + e.n); break;
    case "menang": selesai(true); break;
    case "kalah": selesai(false); break;
  }
}

const terbuka = (d) => !d.unlock || simpanan.bintang[d.unlock] > 0;
const jarak = (k) => { const d = daftar.penjaga.find((d) => d.kind == k); return [d?.range || 0, !!d?.light]; };
const bintang = (n) => "★★★".slice(0, n) + "☆☆☆".slice(n);

/* ---------- tombol dan angka di layar ---------- */
let baraLama = -1;
function tampilkan() {
  const s = papan;
  $("gelombang").textContent = s.phase == "prep" ? `Gelombang ${s.wave + 1} dalam ${s.timer} dtk` : `Gelombang ${s.wave} dari ${s.waves}`;
  $("intiTeks").textContent = "Mercusuar " + s.core;
  $("inti").firstChild.style.width = (s.core / s.coreMax) * 100 + "%";
  if (s.bara != baraLama) {
    baraLama = s.bara;
    $("bara").textContent = s.bara;
    for (const b of $("kartu").children) b.classList.toggle("kurang", s.bara < +b.dataset.harga);
  }
  if (kartu) tandaiPetak();
  if (dipilih) perbaruiPilihan();
  // petunjuk untuk pertandingan pertama
  if (!simpanan.paham) bimbing(s);
  if (s.phase != faseLama) { faseLama = s.phase; S.suasana(layar, s.phase == "wave"); }
}
let faseLama = "", lamaNaik = 0;
function bimbing(s) {
  const punya = (k) => s.units.some((u) => u[1] == k);
  const perlu = !punya("Tungku") ? "Tungku" : !punya("Meriam") ? "Meriam" : null;
  for (const b of $("kartu").children) b.classList.toggle("tunjuk", b.dataset.k == perlu && kartu != perlu && s.bara >= +b.dataset.harga);
  let isi;
  if (perlu) {
    const nama = perlu == "Tungku" ? "Lentera" : "Kepiting Meriam";
    if (kartu == perlu) isi = perlu == "Tungku" ? "Ketuk petak di dekat mercusuar" : "Ketuk petak di depan Lentera";
    else if (s.bara < daftar.penjaga.find((d) => d.kind == perlu).cost) isi = `Tunggu Bara cukup untuk ${nama}`;
    else isi = perlu == "Tungku" ? "Pilih kartu Lentera untuk menghasilkan Bara" : "Bagus! Sekarang pilih Kepiting Meriam";
  } else {
    // tahap terakhir cukup tampil sebentar; naik level tidak wajib
    if (s.units.some((u) => u[4] > 1) || (lamaNaik += KOTAK) > 9) { simpanan.paham = 1; simpan(); return; }
    isi = "Ketuk penjaga untuk menaikkan levelnya. Jaga kelima jalur!";
  }
  if (performance.now() > pesanAkhir) pesan(isi, false, 0.6);
}
function tandaiPetak() {
  const kosong = [];
  if (kartu) for (let l = 1; l <= 5; l++) for (let c = 1; c <= 9; c++) if (bolehPasang(kartu, l, c)) kosong.push([l, c]);
  P.tandai(kosong);
}
function kunciKartu() {
  for (const d of daftar.penjaga) {
    const b = $("k-" + d.kind), buka = terbuka(d);
    b.classList.toggle("kunci", !buka);
    b.setAttribute("aria-label", buka ? `${d.name}, ${d.cost} Bara` : `${d.name}, terkunci`);
    b.lastElementChild.textContent = buka ? d.cost : "Terkunci";
  }
}
function tolakKunci(k) {
  const d = daftar.penjaga.find((x) => x.kind == k);
  if (!d || terbuka(d)) return false;
  pesan(`Menangkan ${G.D.maps[d.unlock].name} untuk membuka ${d.name}`, true);
  S.bunyi("salah");
  return true;
}
function pilihKartu(k) {
  if (kartu != k && tolakKunci(k)) return;
  kartu = kartu == k ? null : k;
  tutupPilihan();
  for (const b of $("kartu").children) b.setAttribute("aria-pressed", b.dataset.k == kartu);
  tandaiPetak();
  const d = daftar.penjaga.find((x) => x.kind == kartu);
  if (d) { pesan(d.info); S.bunyi("ketuk"); }
}
function tutupPilihan() { dipilih = info = null; $("pilihan").hidden = true; P.sorotPetak(0); }
async function perbaruiPilihan() {
  const d = dipilih, i = await mesin.info(...d);
  if (dipilih != d) return;
  if (!i) return tutupPilihan();
  info = i;
  $("pilNama").textContent = i.name + (i.once ? "" : ", level " + i.level);
  $("naik").hidden = i.once;
  $("naik").textContent = i.level >= i.max ? "Level penuh" : `Naikkan (${i.up})`;
  $("naik").disabled = i.level >= i.max || papan.bara < i.up;
  $("bongkar").textContent = `Bongkar (+${i.sell})`;
  $("pilihan").hidden = false;
}
async function lakukan(apa, jalur, petak, jenis) {
  if (layar != "main") return;
  const r = await mesin.aksi(apa, jalur, petak, jenis);
  if (!r.ok) { pesan(r.pesan, true); S.bunyi("salah"); } else if (apa == "bongkar") S.bunyi("bongkar", sisi(petak));
  terapkan(await mesin.keadaan());
  return r.ok;
}
function petakDi(x, y) {
  const sinar = P.jari(x, y);
  // badan penjaga lebih dulu, baru lantai
  let dekat = null, jauh = 1e9;
  for (const u of penjaga.values()) {
    const c = titik(u.pos, 0, 2.6, 0), d = sinar.distanceToPoint(c), z = sinar.origin.distanceTo(c);
    if (d < 2.6 && z < jauh) { jauh = z; dekat = [Math.floor(u.petak / 100), u.petak % 100]; }
  }
  const k = (1 - sinar.origin.y) / sinar.direction.y;
  let lantai = null;
  if (k > 0) {
    const p = sinar.at(k, V([0, 0, 0])), l = Math.round(p.z / 9) + 3, c = Math.round(p.x / 8) + 1;
    if (l >= 1 && l <= 5 && c >= 1 && c <= 9) lantai = [l, c];
  }
  return { badan: dekat, lantai };
}
function ketuk(x, y) {
  if (layar != "main") return;
  const { badan, lantai } = petakDi(x, y);
  const kosong = lantai && !isiPetak(...lantai) && !kubahDi(...lantai);
  const tuju = kartu == "Mutiara" && badan ? badan : lantai; // kubah boleh ditaruh dengan mengetuk badan penjaganya
  if (kartu && tuju && bolehPasang(kartu, ...tuju)) { P.sorotPetak(0); return void lakukan("pasang", ...tuju, kartu); }
  const isi = badan || (lantai && !kosong ? lantai : null);
  if (isi) { if (kartu) pilihKartu(kartu); dipilih = isi; P.sorotPetak(...isi, ...jarak((isiPetak(...isi) || kubahDi(...isi))?.k)); return void perbaruiPilihan(); }
  if (dipilih) return tutupPilihan();
  if (kosong && !kartu) pesan("Pilih kartu penjaga dulu");
}

/* ---------- menggambar tiap bingkai ---------- */
function batang(p, tinggi, hp, warna) {
  const s = P.layar(titik(p, 0, tinggi, 0));
  if (s.z > 1) return;
  const w = Math.max(20, Math.min(64, (T * 3.6) / lihat.jarak)), h = Math.max(4, w / 9);
  pena.fillStyle = "#101730"; pena.fillRect(s.x - w / 2 - 1, s.y - 1, w + 2, h + 2);
  pena.fillStyle = warna; pena.fillRect(s.x - w / 2, s.y, (w * hp) / 100, h);
}
const letak = (p) => P.letak(p.x, p.y, p.z);
function bingkai(dt, asli) {
  P.mulaiBingkai(dt);
  pena.clearRect(0, 0, L, T);
  terdepan = null;
  if (G.papan) {
    if (layar != "menu") {
      for (const u of penjaga.values()) { u.rusak += ((100 - u.hp) / 100 - u.rusak) * (1 - Math.exp(-14 * dt)); P.draw(u.k, letak(u.pos), P.step(u.a, dt), "ringan", u.rusak); if (u.level > 1) P.cincin(u.pos, u.level); }
      for (const e of musuh.values()) {
        e.pos.lerp(e.tuju, 1 - Math.exp(-9 * dt));
        e.kaget = Math.max(e.kaget - dt * 6, 0);
        if (!terdepan || e.pos.x < terdepan.x) terdepan = e.pos;
        P.draw(e.k, P.letak(e.pos.x + e.kaget * 0.5, e.pos.y, e.pos.z), P.step(e.a, dt));
      }
      pergi = pergi.filter((d) => {
        if (!d.v) return true;
        d.sisa -= dt; d.v.y -= 30 * dt; d.v.x *= Math.exp(-0.5 * dt);
        d.pos.addScaledVector(d.v, dt);
        for (let i = 0; i < 3; i++) d.r[i] += d.w[i] * dt;
        if (d.sisa <= 0 || d.pos.y < -6) return false;
        P.draw(d.k, P.letakPutar(d.pos, ...d.r), P.step(d.a, dt));
        return true;
      });
      pergi = pergi.filter((d) => { if (d.v) return true; d.sisa -= dt; if (d.sisa > 0) P.draw(d.k, letak(d.pos), P.step(d.a, dt)); return d.sisa > 0; });
    }
    terompet.forEach((h, i) => P.draw("Terompet", letak(tempatTerompet(i + 1)), P.step(h, dt)));
  } else galeriBingkai(dt);
  P.terangi(G.papan && layar != "menu" ? [...penjaga.values()].filter((u) => u.k == "Sungut").map((u) => u.pos) : []);
  P.stepFx(dt);
  aturKamera(asli);
  if (G.papan && layar != "menu") {
    for (const u of penjaga.values()) if (u.hp < 100) u.k == "Mutiara" ? batang(u.pos, 8.6, u.hp, "#f0a8dc") : batang(u.pos, 7, u.hp, "#7ace8c");
    for (const e of musuh.values()) if (e.hp < 100) batang(e.pos, G.D.rigs[e.k].height || 6, e.hp, "#ff7a62");
    pena.textAlign = "center"; pena.lineJoin = "round"; pena.lineWidth = 5; pena.strokeStyle = "#40230a";
    angka = angka.filter((n) => {
      n.t += dt;
      const s = P.layar(titik(n.p, 0, n.t * 5, 0));
      pena.globalAlpha = Math.min(1, (1.1 - n.t) * 3);
      pena.font = `${Math.max(18, Math.min(40, (T * 3) / lihat.jarak))}px "Lilita One"`;
      pena.strokeText(n.isi, s.x, s.y); pena.fillStyle = "#ffd27a"; pena.fillText(n.isi, s.x, s.y);
      return n.t < 1.05;
    });
    pena.globalAlpha = 1;
    if (dipilih && !$("pilihan").hidden) {
      const s = P.layar(titik(at(...dipilih), 0, 7.5, 0)), q = $("pilihan").style, t = $("pilihan").offsetHeight;
      q.left = Math.max(120, Math.min(L - 120, s.x)) + "px";
      q.top = Math.max(t + (L <= 560 ? 112 : 62), Math.min(T - 8, s.y)) + "px";
    }
  }
}
async function maju(dt) {
  sisa = Math.min(sisa + dt * laju, 1);
  if (sibuk || sisa < KOTAK) return;
  sibuk = true;
  const r = ronde;
  try {
    while (sisa >= KOTAK && layar == "main" && r == ronde) {
      sisa -= KOTAK;
      await mesin.langkah(KOTAK);
      const s = await mesin.keadaan();
      if (r == ronde) terapkan(s);
    }
  } catch (e) { gagal(e); } finally { sibuk = false; }
}
let lalu;
function putaran(n) {
  const lewat = (n - (lalu ?? n)) / 1000, asli = Math.min(lewat, 0.1);
  if (lalu && layar == "main") P.ukurMutu(lewat); // hanya diukur saat bermain, bukan saat memuat
  lalu = n;
  if (n > pesanAkhir) $("pesan").textContent = "";
  if (n > seruAkhir) $("seru").hidden = true;
  const diam = layar == "jeda" || (layar == "panduan" && asalPanduan == "jeda");
  if (layar == "main") maju(Math.min(lewat, 0.4)); // perangkat lambat tetap bermain dengan kecepatan yang benar
  bingkai(diam ? 0 : asli * (layar == "main" ? laju : 1), asli);
  requestAnimationFrame(putaran);
}

/* ---------- pindah layar ---------- */
function ke(nama) {
  layar = nama;
  $("main").hidden = !["main", "jeda", "akhir"].includes(nama) && !(nama == "panduan" && asalPanduan == "jeda");
  for (const id of ["menu", "jeda", "akhir", "galeri", "muat", "panduan"]) $(id).hidden = id != nama;
  $("sudut").hidden = true; $("kamera").setAttribute("aria-expanded", "false");
  G.papan = nama != "galeri";
  if (nama != "main") { $("pesan").textContent = ""; $("seru").hidden = true; }
  S.suasana(nama, nama == "main" && papan?.phase == "wave");
  pas();
}
let asalPanduan = "menu";
function bukaPanduan() { asalPanduan = layar; ke("panduan"); $("panduan").scrollTop = 0; $("panTutup").focus({ preventScroll: true }); }
function gambarSuara() {
  const hidup = !simpanan.bisu;
  for (const b of document.querySelectorAll(".bunyi")) { b.setAttribute("aria-pressed", hidup); if (!b.classList.contains("ikon")) b.textContent = hidup ? "Suara: nyala" : "Suara: mati"; }
}
function bersihkan() {
  penjaga.clear(); musuh.clear(); pergi = []; angka = []; sisa = 0;
  terompet = [1, 2, 3, 4, 5].map(() => P.newA("Terompet", "diam"));
  if (kartu) pilihKartu(kartu);
  tutupPilihan(); P.clearFx();
}
async function mulai() {
  ronde++;
  bersihkan();
  await mesin.mulai((Math.random() * 1e9) | 0, G.map);
  P.segarkanMutu();
  baraLama = -1; faseLama = ""; lamaNaik = 0; papan = null;
  ke("main");
  tegakLama = tegak();
  pilihSudut("utama");
  terapkan(await mesin.keadaan());
}
function keMenu() {
  ronde++;
  bersihkan();
  ke("menu");
  kam.nama = "putar"; kam.putar = !reda; kam.pitch = 22; kam.zoom = 1; kam.fokus.set(28, 4, 0);
  gambarMenu();
}
function gambarMenu() {
  const r = simpanan.rekor[G.map] || 0;
  const semua = G.D.order.reduce((n, k) => n + (simpanan.bintang[k] || 0), 0);
  $("rekor").textContent = r == MENANG ? `Bintang terkumpul: ${semua} dari ${G.D.order.length * 3}` : r ? `Rekor di map ini: gelombang ${r}` : `Jaga lampunya selama ${daftar.gelombang} gelombang`;
  $("peta").innerHTML = G.D.order.map((k) => `<button id="p-${k}" data-k="${k}" aria-pressed="${k == G.map}">${G.D.maps[k].name}<small aria-label="${simpanan.bintang[k] || 0} dari 3 bintang">${bintang(simpanan.bintang[k] || 0)}</small></button>`).join("");
}
async function gantiPeta(id) {
  const nama = G.D.maps[id].name, tulis = (isi) => { $("rekor").textContent = isi; };
  $("mulai").disabled = true;
  for (const b of $("peta").children) b.setAttribute("aria-pressed", b.dataset.k == id);
  tulis(`Memuat ${nama}…`);
  try {
    if (!(await P.pilihPeta(id, (n) => tulis(`Memuat ${nama}… ${n}%`)))) return false; // pemain sudah memilih map lain
    simpanan.map = id; simpan();
    gambarMenu();
    $("mulai").disabled = false;
    return true;
  } catch (e) {
    console.error(e);
    gambarMenu();
    tulis(`${nama} gagal dimuat. Periksa internet, lalu ketuk lagi.`);
    $("mulai").disabled = false;
    return false;
  }
}
const petaBerikut = () => { const o = G.D.order; return o[(o.indexOf(G.map) + 1) % o.length]; };
function selesai(menang) {
  const n = menang ? MENANG : papan.wave;
  const baru = n > (simpanan.rekor[G.map] || 0);
  if (baru) simpanan.rekor[G.map] = n;
  const dapat = papan.bintang, hadiah = menang ? daftar.penjaga.filter((d) => d.unlock == G.map && !terbuka(d)) : [];
  if (dapat > (simpanan.bintang[G.map] || 0)) simpanan.bintang[G.map] = dapat;
  simpan(); kunciKartu();
  const r = ronde;
  if (kartu) pilihKartu(kartu);
  tutupPilihan();
  seru(menang ? "Fajar tiba!" : "Lampu padam…");
  layar = "usai"; // aturan berhenti, efek terakhir tetap terlihat
  setTimeout(() => {
    if (r != ronde) return;
    $("akhirJudul").textContent = menang ? "Mercusuar selamat!" : "Lampu mercusuar padam";
    $("akhirBintang").hidden = !menang;
    if (menang) {
      $("akhirBintang").setAttribute("aria-label", `${dapat} dari 3 bintang`);
      $("akhirBintang").innerHTML = [1, 2, 3].map((i) => `<i class="${i <= dapat ? "dapat" : ""}" style="animation-delay:${i * 0.28}s">★</i>`).join("");
      for (let i = 1; i <= dapat; i++) setTimeout(() => r == ronde && S.bunyi("bintang"), i * 280);
    }
    $("akhirHadiah").hidden = !hadiah.length;
    $("akhirHadiah").innerHTML = hadiah.map((d) => `<img src="${foto[d.kind]}" alt=""><span>Penjaga baru: <b>${d.name}</b><br>${d.info}</span>`).join("");
    $("akhirIsi").textContent = menang ? (dapat == 3 ? "Sempurna! Mercusuar tidak tersentuh." : dapat == 2 ? `Untuk 3 bintang, pakai paling banyak ${daftar.terompet} Terompet Kabut.` : "Untuk 2 bintang, jangan biarkan mercusuar terluka.") : `Kamu bertahan sampai gelombang ${papan.wave}.${baru ? " Rekor baru!" : ""}`;
    $("akhirUtama").textContent = menang ? "Map berikutnya: " + G.D.maps[petaBerikut()].name : "Coba lagi";
    $("akhirUtama").dataset.menang = menang ? 1 : "";
    $("akhirUlang").hidden = !menang;
    ke("akhir");
  }, 1800);
}

/* ---------- galeri karakter ---------- */
const GERAK = { diam: "Diam", aksi: "Aksi", muncul: "Muncul", serang: "Menyerang", mati: "Roboh", bangun: "Bangun", siap: "Siap", kunyah: "Mengunyah", lelah: "Retak", habis: "Terpakai" };
const NAMA_AKSI = { Tungku: "Hasilkan Bara", Meriam: "Tembak", Landak: "Meledak", KembangApi: "Meledak", Jangkar: "Digigit", Terompet: "Tiup", Setrum: "Sambar", Cumi: "Hembus", KudaLaut: "Tembak", Kerang: "Telan", Sungut: "Melambai", Duri: "Tusuk", Penyu: "Lontar", Obor: "Mengamuk", Magnet: "Tarik", Teritip: "Tembak", Mutiara: "Menutup" };
const galeri = { rusak: 0, tuju: 0, k: "Tungku", a: null, hilang: null, tunggu: 0 };
function namaKarakter(k) { return [...daftar.penjaga, ...daftar.musuh].find((x) => x.kind == k)?.name || "Terompet Kabut"; }
function pilihKarakter(k) {
  galeri.rusak = galeri.tuju = 0;
  galeri.k = k; galeri.a = P.newA(k); galeri.hilang = null; galeri.tunggu = 0;
  P.clearFx();
  kam.nama = "galeri"; kam.putar = !reda; kam.zoom = 1; kam.pitch = 16; kam.yaw = k == "Meriam" || k == "Terompet" ? 32 : musuhKah(k) ? -46 : 12;
  kam.fokus.set(0, k == "Gurita" ? 6.5 : ["Hantu", "Setrum", "Cumi", "KudaLaut", "Sungut", "Obor", "Magnet"].includes(k) ? 5 : 4, 0);
  gambarGaleri();
}
const musuhKah = (k) => daftar.musuh.some((m) => m.kind == k);
function gambarGaleri() {
  const semua = [...daftar.penjaga.map((x) => x.kind), "Terompet", "Ubur", "Kepiting", "Belut", "Hantu", "Gurita"], k = galeri.k;
  $("galInfo").textContent = namaKarakter(k) + ": " + (daftar.penjaga.find((x) => x.kind == k)?.info || (k == "Terompet" ? "Menyapu satu jalur, sekali pakai" : "Musuh dari laut")) + ". Geser untuk memutar.";
  $("siapa").innerHTML = semua.map((x) => `<button id="g-${x}" data-k="${x}" aria-pressed="${x == k}">${namaKarakter(x)}</button>`).join("");
  const c = Object.keys(GERAK).filter((g) => G.D.clips[k][g]);
  $("gerak").hidden = c.length < 2;
  $("gerak").innerHTML = c.map((g) => `<button id="a-${g}" data-g="${g}" aria-pressed="${!!G.D.clips[k][g].loop && galeri.a.base == g}">${g == "aksi" ? NAMA_AKSI[k] || GERAK[g] : g == "diam" && (k == "Ubur" || k == "Kepiting" || k == "Gurita") ? "Berjalan" : g == "diam" && k == "Belut" ? "Berenang" : g == "diam" && k == "Hantu" ? "Melayang" : g == "diam" && k == "Landak" ? "Terkubur" : GERAK[g]}</button>`).join("");
  if (layar == "galeri" && innerHeight - $("galeri").offsetHeight != T) pas();
}
function gerakkan(g) {
  const k = galeri.k;
  if (galeri.hilang != null) { galeri.a = P.newA(k); galeri.hilang = null; }
  const a = galeri.a, m = P.rigs.ringan[k].muzzle;
  if (G.D.clips[k][g].loop) { a.base = g; P.play(a, g); }
  else {
    if (g == "bangun") a.base = "siap";
    if (g == "muncul") a.base = "diam";
    P.play(a, k == "Jangkar" && g == "aksi" && a.base == "lelah" ? "kenaLelah" : g);
  }
  if (g == "aksi") {
    S.bunyi({ Meriam: "tembak", Tungku: "bara", Landak: "ranjau", KembangApi: "ledak", Terompet: "tiup", Jangkar: "gigit", Genderang: "gema", Setrum: "sambar", Cumi: "beku", KudaLaut: "tembak", Kerang: "lahap", Duri: "tusuk", Penyu: "lontar", Magnet: "cabut", Teritip: "semprot", Mutiara: "pasang" }[k]);
    if (k == "Meriam") { const s = V(m).add(V([0, 1, 0])); P.shoot(s, titik(s, 15, -3, 0)); P.sparks("moncong", s); }
    else if (k == "Teritip") for (let i = -2; i <= 2; i++) { const s = V(m).add(V([0, 1, i * 1.1])); if (!i) P.sparks("moncong", s); P.shoot(s, titik(s, 14, -3, i * 6)); }
    else if (k == "Penyu") P.nanti(0.08, () => { const s = V(m).add(V([0, 1, 0])); P.lontar(s, titik(s, 10, -7.5, 0), 0.77); });
    else if (k == "Magnet") { const s = V(m).add(V([0, 1, 0])); P.cabut(titik(s, 9, -5, 0), s); }
    else if (k == "Obor") { P.nanti(0.8, () => { S.bunyi("bakar"); for (let i = 0; i < 4; i++) P.nanti(i * 0.06, () => P.semburApi(V([4 + i * 3.5, 1, 0]))); }); galeri.hilang = 0.88; }
    else if (k == "Cumi") { const s = V(m).add(V([0, 1, 0])); P.embusBeku(s); P.shoot(s, titik(s, 14, -3, 0), true); }
    else if (k == "KudaLaut") for (const i of [0, 1]) P.nanti(i * 0.22, () => { const s = V(m).add(V([0, 1 + i * 0.45, -2.6 * i])); P.sparks("moncong", s); P.shoot(s, titik(s, 14, -3, 0)); });
    else if (k == "Setrum") { const s = V(m).add(V([0, 1, 0])); P.sambar([s, titik(s, 7, -1, 2), titik(s, 10, -2, -4)]); }
    else if (k == "Tungku") P.nanti(0.4, () => P.bara(V([0, 5.6, 0])));
    else if (k == "Landak") { P.sparks("ranjau", V([0, 3, 0]), 0.27); galeri.hilang = 0.28; }
    else if (k == "KembangApi") { P.sparks("ledak", V([0, 3.5, 0]), 0.88); galeri.hilang = 0.88; }
    else if (k == "Terompet") { const s = V(m).add(V([0, 1, 0])); P.embus(s); P.nanti(0.2, () => P.sapu(0, s.x + 4, 40)); a.base = "habis"; }
    else if (k == "Jangkar") { const besar = galeri.tuju < 0.5 && galeri.tuju + 0.13 >= 0.5; galeri.tuju = Math.min(0.95, galeri.tuju + 0.13); if (galeri.tuju >= 0.5) a.base = "lelah"; P.gigit(V([1.9, 2.6 + Math.random() * 2.4, 0.4]), besar ? 2.4 : 1); }
  }
  if (k == "Jangkar" && g == "lelah" && galeri.tuju < 0.6) { galeri.tuju = 0.6; P.gigit(V([1.6, 3.6, 0.6]), 2.4); }
  if (k == "Jangkar" && (g == "diam" || g == "muncul")) galeri.tuju = galeri.rusak = 0;
  if (g == "mati") { P.sparks("mati", V([0, 3, 0]), 0.5); galeri.hilang = 1; }
  gambarGaleri();
}
function galeriBingkai(dt) {
  if (galeri.hilang != null && (galeri.hilang -= dt) <= 0) {
    if ((galeri.tunggu += dt) > 1.1) { galeri.a = P.newA(galeri.k); galeri.hilang = null; galeri.tunggu = 0; gambarGaleri(); }
    return;
  }
  galeri.rusak += (galeri.tuju - galeri.rusak) * (1 - Math.exp(-14 * dt));
  P.draw(galeri.k, P.letak(0, 1, 0), P.step(galeri.a, dt), P.rigs.detail[galeri.k] ? "detail" : "ringan", galeri.rusak);
}

/* ---------- jari, tetikus, papan ketik ---------- */
const jari = new Map();
let celah = 0, geser = false;
const zoom = (k) => (kam.zoom = Math.min(G.papan ? G.D.maps[G.map].zoom : 1.6, Math.max(0.35, kam.zoom * k)));
G.cv.addEventListener("pointerdown", (e) => {
  if (!jari.size) geser = false;
  jari.set(e.pointerId, { x: e.clientX, y: e.clientY, ax: e.clientX, ay: e.clientY });
  if (jari.size > 1) geser = true;
  celah = 0;
  try { G.cv.setPointerCapture(e.pointerId); } catch {}
});
G.cv.addEventListener("pointermove", (e) => {
  const p = jari.get(e.pointerId);
  if (!p) {
    // tetikus tanpa menekan: sorot petak yang akan dipakai
    if (e.pointerType == "mouse" && kartu && layar == "main") { const q = petakDi(e.clientX, e.clientY).lantai; q && bolehPasang(kartu, ...q) ? P.sorotPetak(...q, ...jarak(kartu)) : P.sorotPetak(0); }
    return;
  }
  const dx = e.clientX - p.x, dy = e.clientY - p.y;
  p.x = e.clientX; p.y = e.clientY;
  if (jari.size > 1) {
    const [a, b] = [...jari.values()], g = Math.hypot(a.x - b.x, a.y - b.y);
    if (celah) zoom(celah / g);
    celah = g;
    return;
  }
  if (!geser && Math.hypot(p.x - p.ax, p.y - p.ay) < 10) return;
  geser = true;
  if (kam.putar) { kam.putar = false; gambarSudut(); }
  kam.yaw -= dx * 0.35;
  kam.pitch = Math.min(85, Math.max(8, kam.pitch + dy * 0.25));
});
const lepas = (e) => {
  const p = jari.get(e.pointerId);
  jari.delete(e.pointerId);
  celah = 0;
  if (p && !geser && e.type == "pointerup") ketuk(p.x, p.y);
};
G.cv.addEventListener("pointerup", lepas);
G.cv.addEventListener("pointercancel", lepas);
G.cv.addEventListener("wheel", (e) => { e.preventDefault(); zoom(1 + Math.sign(e.deltaY) * 0.1); }, { passive: false });
addEventListener("contextmenu", (e) => e.preventDefault());

// kartu: ketuk untuk memilih, atau seret langsung ke petak
let seret = null;
$("kartu").addEventListener("pointerdown", (e) => {
  const b = e.target.closest("button");
  if (b) { seret = { k: b.dataset.k, x: e.clientX, y: e.clientY, jalan: false }; b.setPointerCapture(e.pointerId); }
});
$("kartu").addEventListener("wheel", (e) => { $("kartu").scrollLeft += e.deltaY; }, { passive: true }); // roda tetikus menggeser deretan kartu
$("kartu").addEventListener("pointermove", (e) => {
  if (!seret) return;
  if (!seret.jalan && Math.hypot(e.clientX - seret.x, e.clientY - seret.y) > 14 && (e.pointerType == "mouse" || Math.abs(e.clientY - seret.y) > Math.abs(e.clientX - seret.x))) { seret.jalan = true; if (kartu != seret.k) pilihKartu(seret.k); }
  if (seret.jalan) { const q = e.clientY < T ? petakDi(e.clientX, e.clientY).lantai : null; q && bolehPasang(seret.k, ...q) ? P.sorotPetak(...q, ...jarak(seret.k)) : P.sorotPetak(0); }
});
const lepasKartu = (e) => {
  const s = seret;
  seret = null;
  if (!s?.jalan) return;
  s.klik = true; abaikanKlik = performance.now();
  P.sorotPetak(0);
  const q = e.type == "pointerup" && e.clientY < T ? petakDi(e.clientX, e.clientY).lantai : null;
  if (q && kartu == s.k && bolehPasang(s.k, ...q)) lakukan("pasang", ...q, s.k);
  if (kartu) pilihKartu(kartu);
};
let abaikanKlik = -1e9;
$("kartu").addEventListener("pointerup", lepasKartu);
$("kartu").addEventListener("pointercancel", lepasKartu);
$("kartu").addEventListener("click", (e) => {
  const b = e.target.closest("button");
  if (b && performance.now() - abaikanKlik > 300) pilihKartu(b.dataset.k);
});

const tekan = (id, f) => $(id).addEventListener("click", f);
tekan("mulai", () => mulai().catch(gagal));
tekan("peta", (e) => { const k = e.target.closest("button")?.dataset.k; if (k) gantiPeta(k); });
tekan("henti", () => ke("jeda"));
tekan("lanjut", () => ke("main"));
tekan("kePanduan", bukaPanduan);
tekan("jedaPanduan", bukaPanduan);
tekan("panTutup", () => ke(asalPanduan));
for (const b of document.querySelectorAll(".bunyi")) b.addEventListener("click", () => { simpanan.bisu = simpanan.bisu ? 0 : 1; simpan(); S.atur(!simpanan.bisu); gambarSuara(); });
for (const j of ["pointerdown", "pointerup", "keydown"]) addEventListener(j, () => S.bangunkan(), true);
document.addEventListener("click", (e) => { const b = e.target.closest?.("button"); if (b && !b.closest("#kartu,#pilihan,#gerak")) S.bunyi("ketuk"); });
S.atur(!simpanan.bisu); gambarSuara();
const GRAFIS = { otomatis: "Otomatis", tinggi: "Tinggi", hemat: "Hemat" };
function gambarGrafis() { for (const b of document.querySelectorAll(".grafis")) b.textContent = "Grafis: " + GRAFIS[simpanan.grafis]; }
if (!GRAFIS[simpanan.grafis]) simpanan.grafis = "otomatis";
for (const b of document.querySelectorAll(".grafis")) b.addEventListener("click", () => { const k = Object.keys(GRAFIS); simpanan.grafis = k[(k.indexOf(simpanan.grafis) + 1) % 3]; simpan(); P.aturMutu(simpanan.grafis); gambarGrafis(); });
gambarGrafis();
tekan("ulang", () => mulai().catch(gagal));
tekan("keMenu", keMenu);
tekan("akhirMenu", keMenu);
tekan("akhirUlang", () => mulai().catch(gagal));
tekan("akhirUtama", async () => {
  if (!$("akhirUtama").dataset.menang) return mulai().catch(gagal);
  const tuju = petaBerikut();
  keMenu();
  if (await gantiPeta(tuju)) mulai().catch(gagal);
});
tekan("cepat", () => { laju = laju == 1 ? 2 : 1; $("cepat").textContent = laju + "×"; $("cepat").setAttribute("aria-pressed", laju == 2); });
tekan("kamera", () => { const s = $("sudut"); s.hidden = !s.hidden; $("kamera").setAttribute("aria-expanded", !s.hidden); gambarSudut(); });
tekan("sudut", (e) => { const k = e.target.closest("button")?.dataset.k; if (k) { pilihSudut(k); $("sudut").hidden = true; $("kamera").setAttribute("aria-expanded", "false"); $("kamera").focus({ preventScroll: true }); } });
tekan("naik", () => dipilih && lakukan("naik", ...dipilih));
tekan("bongkar", () => { if (dipilih) { lakukan("bongkar", ...dipilih); tutupPilihan(); } });
tekan("keGaleri", () => { ke("galeri"); pilihKarakter(galeri.k); pas(); P.muatKarakter("detail").catch(console.error); });
tekan("galTutup", keMenu);
tekan("siapa", (e) => { const k = e.target.closest("button")?.dataset.k; if (k) { pilihKarakter(k); $("g-" + k).scrollIntoView({ block: "nearest", inline: "center" }); } });
tekan("gerak", (e) => { const g = e.target.closest("button")?.dataset.g; if (g) gerakkan(g); });
addEventListener("keydown", (e) => {
  if (e.key == "Escape") { if (kartu) pilihKartu(kartu); else if (dipilih) tutupPilihan(); else if (layar == "main") ke("jeda"); else if (layar == "jeda") ke("main"); else if (layar == "panduan") ke(asalPanduan); }
  if (layar == "main" && /^[0-9]$/.test(e.key) && daftar.penjaga[(+e.key + 9) % 10]) pilihKartu(daftar.penjaga[(+e.key + 9) % 10].kind);
});
document.addEventListener("visibilitychange", () => { if (document.hidden && layar == "main") ke("jeda"); });

/* ---------- memuat ---------- */
function gagal(e) {
  console.error(e);
  ke("muat");
  $("muatTeks").textContent = "Game gagal dijalankan di browser ini. Muat ulang halaman, atau coba Chrome atau Safari terbaru.";
}
const kemajuan = (n, isi) => { $("muatBar").style.width = n + "%"; if (isi) $("muatTeks").textContent = isi; };
try {
  kemajuan(12);
  const [data, m] = await Promise.all([P.ambil("data.json"), nyalakan()]);
  G.D = data; mesin = m; daftar = await m.daftar();
  kemajuan(35, "Memanggil para penjaga…");
  await P.muatKarakter("ringan");
  kemajuan(60, "Membangun map…");
  const awal = data.order.includes(simpanan.map) ? simpanan.map : data.order[0];
  await P.pilihPeta(awal, (n) => kemajuan(60 + n / 4, `Memuat ${data.maps[awal].name}… ${n}%`));
  kemajuan(85, "Menyalakan mercusuar…");
  terompet = [1, 2, 3, 4, 5].map(() => P.newA("Terompet", "diam"));
  pas();
  P.aturMutu(simpanan.grafis);
  foto = P.potret(daftar.penjaga.map((x) => x.kind), "#4a5f96");
  $("kartu").innerHTML = daftar.penjaga.map((d) => `<button id="k-${d.kind}" data-k="${d.kind}" data-harga="${d.cost}" aria-pressed="false" aria-label="${d.name}, ${d.cost} Bara"><img src="${foto[d.kind]}" alt="" draggable="false"><span>${d.name}</span><b>${d.cost}</b></button>`).join("");
  kunciKartu();
  $("panIsi").innerHTML = daftar.penjaga.map((d) => `<li><img src="${foto[d.kind]}" alt=""><div><b>${d.name}</b> <i>${d.cost} Bara</i><br>${d.info}</div></li>`).join("");
  keMenu();
  // untuk uji otomatis: alat/web/uji.mjs menjalankan bingkai sendiri
  window.__uji = { S, G, P, mesin, bingkai, terapkan, keadaan: () => papan, layar: () => layar, kam, lihat, petak: (l, c) => P.layar(at(l, c)), mulai, gantiPeta, langkah: async (n) => { for (let i = 0; i < n && layar == "main"; i++) { await mesin.langkah(KOTAK); terapkan(await mesin.keadaan()); } } };
  if (!window.__diam) requestAnimationFrame(putaran);
} catch (e) {
  gagal(e);
}
