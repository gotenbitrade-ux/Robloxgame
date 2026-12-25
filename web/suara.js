// Semua suara dibuat langsung di perangkat (Web Audio), tanpa berkas rekaman yang harus diunduh.
let ctx, induk, efek, latar, derau, ombak, nyala = true, layar = "muat", tegang = false;
const akhir = {}; // kapan tiap suara terakhir berbunyi, supaya ramai-ramai tidak memekakkan
const JEDA = { tembak: 0.07, mati: 0.06, gigit: 0.28, bara: 0.12, gema: 0.15, sambar: 0.08, beku: 0.1, tusuk: 0.12, semprot: 0.08, lontar: 0.12, hantu: 0.8, kena: 0.25, hancur: 0.1, ketuk: 0.04 };

function siapkan() {
  const AC = window.AudioContext || window.webkitAudioContext;
  if (!AC) return false;
  ctx = new AC();
  induk = ctx.createGain(); induk.gain.value = nyala ? 0.8 : 0;
  const rata = ctx.createDynamicsCompressor(); // ledakan beruntun tidak pecah
  rata.threshold.value = -16; rata.ratio.value = 5;
  induk.connect(rata).connect(ctx.destination);
  efek = ctx.createGain(); efek.connect(induk);
  latar = ctx.createGain(); latar.gain.value = 0; latar.connect(induk);
  derau = ctx.createBuffer(1, ctx.sampleRate * 2, ctx.sampleRate);
  const d = derau.getChannelData(0);
  for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
  // debur ombak: derau rendah yang mengembang dan surut
  const s = ctx.createBufferSource(), f = ctx.createBiquadFilter(), ayun = ctx.createOscillator(), dalam = ctx.createGain();
  s.buffer = derau; s.loop = true; f.type = "lowpass"; f.frequency.value = 420;
  ombak = ctx.createGain(); ombak.gain.value = 0.1;
  ayun.frequency.value = 0.11; dalam.gain.value = 0.055;
  ayun.connect(dalam).connect(ombak.gain);
  s.connect(f).connect(ombak).connect(latar);
  s.start(); ayun.start();
  return true;
}

/* ---------- bahan dasar ---------- */
function amplop(t, lama, keras, naik = 0.004) {
  const g = ctx.createGain();
  g.gain.setValueAtTime(0.0001, t);
  g.gain.exponentialRampToValueAtTime(keras, t + naik);
  g.gain.exponentialRampToValueAtTime(0.0001, t + lama);
  return g;
}
function nada(ke, t, bentuk, f0, f1, lama, keras, naik) {
  const o = ctx.createOscillator();
  o.type = bentuk;
  o.frequency.setValueAtTime(f0, t);
  if (f1 != f0) o.frequency.exponentialRampToValueAtTime(f1, t + lama);
  o.connect(amplop(t, lama, keras, naik)).connect(ke);
  o.start(t); o.stop(t + lama + 0.03);
}
function desis(ke, t, jenis, f0, f1, lama, keras, naik, q = 0.8) {
  const s = ctx.createBufferSource(), f = ctx.createBiquadFilter();
  s.buffer = derau; s.loop = true;
  f.type = jenis; f.Q.value = q;
  f.frequency.setValueAtTime(f0, t);
  f.frequency.exponentialRampToValueAtTime(f1, t + lama);
  s.connect(f);
  f.connect(amplop(t, lama, keras, naik)).connect(ke);
  s.start(t, Math.random()); s.stop(t + lama + 0.03);
}
const acak = (a, b) => a + Math.random() * (b - a);

/* ---------- daftar suara; o = keluaran, t = waktu mulai ---------- */
const SUARA = {
  ketuk: (o, t) => nada(o, t, "sine", 660, 880, 0.07, 0.16),
  salah: (o, t) => { nada(o, t, "triangle", 220, 170, 0.13, 0.22); nada(o, t + 0.11, "triangle", 170, 130, 0.16, 0.22); },
  pasang: (o, t) => { nada(o, t, "sine", 190, 80, 0.16, 0.5); desis(o, t, "bandpass", 1800, 600, 0.09, 0.22); },
  naik: (o, t) => [523, 659, 784].forEach((f, i) => nada(o, t + i * 0.08, "triangle", f, f, 0.26, 0.24)),
  bongkar: (o, t) => { desis(o, t, "bandpass", 900, 300, 0.2, 0.3); nada(o, t + 0.08, "sine", 880, 990, 0.14, 0.12); },
  bara: (o, t) => { nada(o, t, "sine", 988, 988, 0.13, 0.09); nada(o, t + 0.07, "sine", 1319, 1319, 0.24, 0.09); },
  tembak: (o, t) => { const k = acak(0.9, 1.12); nada(o, t, "sine", 170 * k, 48, 0.2, 0.42); desis(o, t, "lowpass", 2600 * k, 300, 0.16, 0.3); },
  sambar: (o, t) => { for (let i = 0; i < 5; i++) desis(o, t + i * acak(0.02, 0.05), "highpass", acak(1800, 4200), 1500, 0.06, 0.34, 0.002, 1.4); nada(o, t, "sawtooth", acak(900, 1200), 110, 0.16, 0.13); nada(o, t, "sine", 190, 60, 0.2, 0.3); },
  beku: (o, t) => { desis(o, t, "bandpass", 2600, 900, 0.22, 0.3, 0.01, 1.2); [1568, 2093].forEach((f, i) => nada(o, t + 0.05 + i * 0.05, "sine", f, f, 0.2, 0.06)); },
  lahap: (o, t) => { nada(o, t, "sine", 300, 70, 0.16, 0.6); desis(o, t + 0.1, "bandpass", 900, 300, 0.14, 0.6, 0.004, 1.5); nada(o, t + 0.1, "square", 110, 55, 0.1, 0.12); },
  semprot: (o, t) => { for (let i = 0; i < 4; i++) { const d = i * 0.025, k = acak(1.1, 1.6); nada(o, t + d, "sine", 230 * k, 80, 0.12, 0.2); desis(o, t + d, "lowpass", 3200, 500, 0.1, 0.13); } },
  lontar: (o, t) => { nada(o, t, "sine", 150, 70, 0.14, 0.4); desis(o, t, "bandpass", 500, 1600, 0.3, 0.2, 0.05); nada(o, t + 0.85, "sine", 120, 40, 0.3, 0.6); desis(o, t + 0.85, "lowpass", 1600, 200, 0.3, 0.45); },
  bakar: (o, t) => { desis(o, t, "lowpass", 700, 3200, 0.5, 0.6, 0.08); desis(o, t + 0.35, "lowpass", 2600, 180, 0.9, 0.55, 0.05); nada(o, t, "sine", 90, 34, 0.9, 0.5, 0.05); },
  cabut: (o, t) => { nada(o, t, "sawtooth", 90, 340, 0.4, 0.13, 0.05); [0.42, 0.47, 0.53].forEach((d, i) => { nada(o, t + d, "square", 1900 - i * 330, 1500 - i * 300, 0.09, 0.08); desis(o, t + d, "highpass", 3000, 2500, 0.05, 0.16); }); },
  tusuk: (o, t) => { desis(o, t, "bandpass", 3200, 1200, 0.07, 0.3, 0.002, 2); nada(o, t, "triangle", 720, 380, 0.07, 0.12); },
  hantu: (o, t) => { nada(o, t, "sine", 330, 247, 1.1, 0.13, 0.25); nada(o, t + 0.05, "triangle", 338, 251, 1.1, 0.07, 0.3); desis(o, t, "bandpass", 700, 420, 1.1, 0.12, 0.35, 5); },
  bintang: (o, t) => { nada(o, t, "sine", 1175, 1175, 0.35, 0.2); nada(o, t + 0.06, "sine", 1760, 1760, 0.5, 0.16); },
  gema: (o, t) => { nada(o, t, "sine", 120, 62, 0.42, 0.55); nada(o, t, "triangle", 240, 124, 0.12, 0.16); },
  ledak: (o, t) => { nada(o, t, "sine", 110, 28, 0.85, 0.85); desis(o, t, "lowpass", 3200, 120, 0.95, 0.75); },
  ranjau: (o, t) => { nada(o, t, "sine", 150, 36, 0.45, 0.7); desis(o, t, "lowpass", 2400, 200, 0.5, 0.55); },
  gigit: (o, t) => desis(o, t, "bandpass", acak(700, 1100), 400, 0.09, 0.9, 0.004, 2),
  hancur: (o, t) => { for (let i = 0; i < 4; i++) desis(o, t + i * 0.05, "bandpass", acak(500, 1300), 260, 0.16, 0.32, 0.004, 1.6); nada(o, t, "sine", 130, 50, 0.3, 0.35); },
  mati: (o, t) => { const k = acak(0.85, 1.2); nada(o, t, "sine", 420 * k, 130, 0.17, 0.16); desis(o, t, "bandpass", 1400, 420, 0.22, 0.17); },
  bos: (o, t) => { for (const f of [62, 66, 93]) nada(o, t, "sawtooth", f, f * 0.72, 1.7, 0.16, 0.25); desis(o, t, "lowpass", 500, 90, 1.7, 0.4, 0.3); },
  kena: (o, t) => { nada(o, t, "sine", 95, 40, 0.5, 0.8); [784, 587].forEach((f, i) => nada(o, t + 0.05 + i * 0.16, "triangle", f, f, 0.3, 0.22)); },
  tiup: (o, t) => { for (const [f, k] of [[87, 0.24], [87.7, 0.2], [174.6, 0.1]]) nada(o, t, "sawtooth", f, f * 0.97, 1.9, k, 0.12); desis(o, t, "bandpass", 300, 1500, 1.7, 0.32, 0.25); },
  gelombang: (o, t) => [294, 392].forEach((f, i) => { nada(o, t + i * 0.24, "triangle", f, f, 0.6, 0.24, 0.02); nada(o, t + i * 0.24, "sine", f / 2, f / 2, 0.6, 0.2, 0.02); }),
  menang: (o, t) => [392, 494, 587, 784, 988].forEach((f, i) => { nada(o, t + i * 0.15, "triangle", f, f, i == 4 ? 1.5 : 0.4, 0.26, 0.01); nada(o, t + i * 0.15, "sine", f / 2, f / 2, i == 4 ? 1.5 : 0.4, 0.18, 0.01); }),
  kalah: (o, t) => [392, 349, 311, 233].forEach((f, i) => nada(o, t + i * 0.3, "triangle", f, f * 0.98, i == 3 ? 1.5 : 0.5, 0.26, 0.02)),
};
export const NAMA = Object.keys(SUARA);

// sisi: -1 kiri sampai 1 kanan
export function bunyi(nama, sisi = 0) {
  if (!nyala || !ctx || ctx.state != "running" || !SUARA[nama]) return;
  const t = ctx.currentTime;
  if (t - (akhir[nama] ?? -9) < (JEDA[nama] || 0)) return;
  akhir[nama] = t;
  let o = efek;
  if (sisi && ctx.createStereoPanner) { o = ctx.createStereoPanner(); o.pan.value = Math.max(-0.7, Math.min(0.7, sisi)); o.connect(efek); }
  SUARA[nama](o, t + 0.005);
}

/* ---------- musik: petikan pelan bernada pentatonik; gelombang menambah genderang ---------- */
const DASAR = [146.8, 116.5, 130.8, 110]; // satu nada bawah untuk tiap birama
const PETIK = [293.7, 349.2, 392, 440, 523.3, 587.3];
let ketukan = 0, waktu = 0;
function musik() {
  if (!ctx || ctx.state != "running") return;
  const langkah = tegang ? 0.27 : 0.36;
  if (waktu < ctx.currentTime) waktu = ctx.currentTime + 0.05;
  while (waktu < ctx.currentTime + 0.4) {
    const n = ketukan++ % 32, b = DASAR[n >> 3];
    if (layar == "menu" || layar == "main" || layar == "galeri") {
      if (n % 8 == 0) nada(latar, waktu, "triangle", b, b, langkah * 7, 0.13, 0.05);
      if (n % 2 == 0 ? Math.random() < 0.7 : Math.random() < 0.25) { const f = PETIK[(Math.random() * PETIK.length) | 0]; nada(latar, waktu, "sine", f, f, 0.7, 0.07, 0.006); }
      if (tegang && n % 4 == 0) nada(latar, waktu, "sine", 98, 46, 0.2, 0.26);
      if (tegang && n % 4 == 3) desis(latar, waktu, "highpass", 5000, 6000, 0.05, 0.05);
    }
    waktu += langkah;
  }
}

/* ---------- dipanggil dari main.js ---------- */
function terapkanVolume() {
  if (!ctx) return;
  const t = ctx.currentTime, diam = layar == "jeda" || layar == "panduan" || layar == "muat";
  induk.gain.setTargetAtTime(nyala ? 0.8 : 0, t, 0.03);
  latar.gain.setTargetAtTime(diam ? 0.15 : 0.7, t, 0.25);
}
// browser baru mengizinkan suara setelah layar disentuh
export function bangunkan() {
  if (!nyala || document.hidden) return;
  if (!ctx) { if (!siapkan()) return; setInterval(musik, 120); terapkanVolume(); }
  if (ctx.state != "running") ctx.resume().catch(() => {});
}
export function atur(hidup) { nyala = hidup; if (hidup) bangunkan(); terapkanVolume(); }
export function suasana(l, gelombang) { layar = l; tegang = gelombang; terapkanVolume(); }
document.addEventListener("visibilitychange", () => { if (document.hidden) ctx?.suspend().catch(() => {}); else bangunkan(); });
// untuk uji: merender satu suara tanpa pengeras suara
export async function rekam(nama, lama = 2.2) {
  const simpan = [ctx, derau], off = new OfflineAudioContext(1, 44100 * lama, 44100);
  ctx = off;
  derau = off.createBuffer(1, 88200, 44100);
  const d = derau.getChannelData(0);
  for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
  SUARA[nama](off.destination, 0.005);
  [ctx, derau] = simpan;
  return (await off.startRendering()).getChannelData(0);
}
