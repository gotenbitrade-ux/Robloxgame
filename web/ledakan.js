// Ledakan: kilat, bola api yang mendingin menjadi asap hitam, debu di lantai, bunga api, puing berasap, dan bekas hangus.
// Ukuran, jumlah, dan warnanya dari Efek.LEDAKAN (dipakai juga oleh Roblox); di sini hanya cara menggambarnya.
import * as T from "three";

const MAKS = 560;
const acak = (a, b) => a + Math.random() * (b - a);

// tekstur asap: derau berlapis yang tersambung di tepinya
let simpan = null;
export function derau() {
  if (simpan) return simpan;
  const z = 256, c = document.createElement("canvas");
  c.width = c.height = z;
  const g = c.getContext("2d"), d = g.createImageData(z, z);
  const h = (x, y, p, s) => { const v = Math.sin((((x % p) + p) % p) * 127.1 + (((y % p) + p) % p) * 311.7 + s * 74.7) * 43758.5453; return v - Math.floor(v); };
  const n = (x, y, p, s) => {
    const i = Math.floor(x), j = Math.floor(y); let u = x - i, v = y - j;
    u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v);
    return (h(i, j, p, s) * (1 - u) + h(i + 1, j, p, s) * u) * (1 - v) + (h(i, j + 1, p, s) * (1 - u) + h(i + 1, j + 1, p, s) * u) * v;
  };
  for (let y = 0; y < z; y++) for (let x = 0; x < z; x++) {
    let a = 0.5, r = 0, p = 5;
    // gumpalan bulat (seperti kol) di lapisan besar, halus di lapisan kecil
    for (let k = 0; k < 5; k++) { const q = n((x / z) * p, (y / z) * p, p, k); r += a * (k < 3 ? 1 - Math.abs(q * 2 - 1) : q); a *= 0.5; p *= 2; }
    const i = (y * z + x) * 4;
    d.data[i] = d.data[i + 1] = d.data[i + 2] = Math.min(255, r * 255); d.data[i + 3] = 255;
  }
  g.putImageData(d, 0, 0);
  const t = new T.CanvasTexture(c);
  t.wrapS = t.wrapT = T.RepeatWrapping;
  return (simpan = t);
}

export function buatLedakan(S, cam) {
  const geo = new T.InstancedBufferGeometry(), kotak = new T.PlaneGeometry(2, 2);
  geo.index = kotak.index; geo.setAttribute("position", kotak.attributes.position);
  const atr = (n, w) => { const a = new T.InstancedBufferAttribute(new Float32Array(MAKS * w), w); a.setUsage(T.DynamicDrawUsage); geo.setAttribute(n, a); return a; };
  const aP = atr("iP", 3), aA = atr("iA", 4), aB = atr("iB", 4), aC = atr("iC", 3), aV = atr("iV", 3);
  geo.instanceCount = 0;
  const awan = new T.Mesh(geo, new T.ShaderMaterial({
    uniforms: { n: { value: derau() }, lantai: { value: 1 } },
    transparent: true, depthWrite: false, blending: T.CustomBlending, blendEquation: T.AddEquation, blendSrc: T.OneFactor, blendDst: T.OneMinusSrcAlphaFactor,
    // iA: ukuran, putaran, umur 0..1, benih | iB: jenis (0 gumpalan, 1 bunga api, 2 kilat), panas, pekat, panjang goresan
    vertexShader: `attribute vec3 iP,iC,iV;attribute vec4 iA,iB;varying vec2 u;varying vec4 a,b;varying vec3 c;varying float y;
void main(){u=position.xy;a=iA;b=iB;c=iC;vec4 v=viewMatrix*vec4(iP,1.);vec2 q=position.xy;
if(iB.x>.5&&iB.x<1.5){vec3 w=(viewMatrix*vec4(iV,0.)).xyz;float l=length(w.xy);vec2 d=l>.01?w.xy/l:vec2(0.,1.);q=d*q.y*(iA.x+l*iB.w)+vec2(-d.y,d.x)*q.x*iA.x;}
else{float s=sin(iA.y),k=cos(iA.y);q=mat2(k,s,-s,k)*q*iA.x;}
v.xy+=q;y=iP.y+q.y*.8;gl_Position=projectionMatrix*v;}`,
    fragmentShader: `uniform sampler2D n;uniform float lantai;varying vec2 u;varying vec4 a,b;varying vec3 c;varying float y;
vec3 api(float t){vec3 m=mix(vec3(.16,.012,.0),vec3(1.5,.20,.015),smoothstep(.12,.42,t));m=mix(m,vec3(2.7,.80,.09),smoothstep(.40,.80,t));return mix(m,vec3(3.6,2.3,.95),smoothstep(.85,1.35,t));}
void main(){float r=length(u);if(r>1.)discard;
if(b.x>1.5){float g=pow(1.-r,2.2);gl_FragColor=vec4(vec3(3.4,2.5,1.5)*g*b.z,0.);return;}
if(b.x>.5){float g=(1.-abs(u.x))*smoothstep(1.,.2,abs(u.y));if(b.y<0.){gl_FragColor=vec4(c*1.5*g*b.z,g*b.z*.55);return;}gl_FragColor=vec4(api(b.y)*2.2*g*b.z,0.);return;}
float k=a.z;vec2 o=vec2(a.w*7.13,a.w*3.71);
float p=texture2D(n,u*.21+o+vec2(0.,-k*.10)).r,q=texture2D(n,u*.52-o+vec2(k*.07,-k*.16)).r,f=p*.62+q*.38;
float d=1.-r*r*.95+(f-.62)*1.5;float e=mix(.12,.78,k*k*k);float w=smoothstep(e,e+.42,d)*smoothstep(1.,.72,r);
float m=smoothstep(lantai,lantai+1.3,y);w*=m;if(w<.004)discard;
float t=b.y*(1.25-r*.55)+(f-.62)*1.1*step(.01,b.y);float bara=smoothstep(.10,.34,t);
float atas=texture2D(n,u*.21+o+vec2(.0,-k*.10)+vec2(.012,.03)).r;float sinar=clamp(.62+u.y*.30+(p-atas)*2.6,.18,1.25);
vec3 s=c*sinar;s+=vec3(.9,.22,.03)*max(0.,b.y)*.35;
float al=w*b.z;gl_FragColor=vec4(mix(s,api(t),bara)*al,al*mix(1.,.93,bara));}`,
  }));
  awan.frustumCulled = false; awan.renderOrder = 5;
  S.add(awan);

  // gelombang kejut dan bekas hangus menempel di lantai
  const datar = new T.PlaneGeometry(2, 2).rotateX(-Math.PI / 2), noda = [], N = awan.material.uniforms.n;
  for (let i = 0; i < 10; i++) {
    const kejut = i < 4;
    const m = new T.Mesh(datar, new T.ShaderMaterial({
      transparent: true, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -4, polygonOffsetUnits: -4, uniforms: { n: N, o: { value: 0 }, s: { value: 0 }, h: { value: 0 } },
      blending: kejut ? T.AdditiveBlending : T.NormalBlending,
      vertexShader: "varying vec2 u;void main(){u=position.xz;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}",
      fragmentShader: kejut
        ? "varying vec2 u;uniform float o;void main(){float r=length(u);float g=smoothstep(.72,.95,r)*smoothstep(1.,.96,r);gl_FragColor=vec4(vec3(1.5,1.2,.9)*g*o,g*o);}"
        : "varying vec2 u;uniform sampler2D n;uniform float o,s,h;void main(){float r=length(u),f=texture2D(n,u*.33+s).r,q=texture2D(n,u*.9-s).r;float g=smoothstep(.98,.35,r+(f-.6)*.7);vec3 c=vec3(.018,.014,.012)+vec3(2.2,.35,.03)*h*smoothstep(.62,.85,q)*smoothstep(.75,.2,r);gl_FragColor=vec4(c,g*o*.9);}",
    }));
    m.visible = false; m.renderOrder = kejut ? 4 : 1; S.add(m);
    noda.push({ m, kejut, sisa: 0, lama: 1, besar: 1 });
  }
  const ambilNoda = (kejut) => noda.filter((x) => x.kejut == kejut).sort((a, b) => a.sisa - b.sisa)[0];

  const lampu = new T.PointLight(0xff9a48, 0, 70, 1.6);
  S.add(lampu);
  const ABU = new T.Color(0.1, 0.1, 0.1);
  let isi = [], puing = [], terang = 0, getar = 0;
  const sr = (c) => new T.Color().setRGB(c[0] / 255, c[1] / 255, c[2] / 255, T.SRGBColorSpace);
  // satu gumpalan: diam sebentar di udara karena hambatan (seret), lalu terangkat panas (naik)
  const tambah = (o) => { if (isi.length < MAKS) isi.push({ t: -(o.tunda || 0), r: acak(0, 6.28), pr: acak(-0.5, 0.5), b: Math.random(), jenis: 0, panas: 0, pekat: 1, seret: 5, naik: 0, jatuh: 0, ...o }); };

  function meledak(R, p, hemat = 1, lantaiY = 1) {
    const b = R.besar, asap = sr(R.asap), debu = sr(R.debu), dasar = p.clone(); dasar.y = lantaiY;
    const banyak = (n) => Math.max(2, Math.round(n * hemat));
    tambah({ jenis: 2, p: p.clone(), v: new T.Vector3(), dari: b * 0.8, ke: b * 1.5, umur: 0.1, c: asap, pekat: 1 });
    // inti api
    for (let i = 0, n = banyak(R.api); i < n; i++) {
      const a = acak(0, 6.28), e = Math.acos(acak(-0.15, 1)), v = b * acak(0.6, 3.1);
      tambah({ p: p.clone().add(new T.Vector3(acak(-0.4, 0.4), acak(-0.6, 0.4), acak(-0.4, 0.4))), v: new T.Vector3(Math.cos(a) * Math.sin(e) * v, Math.cos(e) * v * 0.75, Math.sin(a) * Math.sin(e) * v), dari: b * 0.16, ke: b * acak(0.34, 0.56), umur: acak(0.9, 1.7), panas: acak(1.0, 1.45), seret: 6.5, naik: b * acak(0.12, 0.34), c: asap, pekat: 0.95, tunda: acak(0, 0.05) });
    }
    // asap yang membubung sesudahnya
    for (let i = 0, n = banyak(R.asapBanyak); i < n; i++) {
      const a = acak(0, 6.28), v = b * acak(0.4, 1.7);
      tambah({ p: p.clone().add(new T.Vector3(Math.cos(a) * b * 0.12, acak(0, b * 0.25), Math.sin(a) * b * 0.12)), v: new T.Vector3(Math.cos(a) * v, b * acak(0.4, 1.7), Math.sin(a) * v), dari: b * 0.2, ke: b * acak(0.45, 0.72), umur: acak(1.7, 3), panas: 0.5, seret: 3.4, naik: b * acak(0.16, 0.4), c: asap, pekat: 0.85, tunda: acak(0.08, 0.28) });
    }
    // debu menyapu lantai
    for (let i = 0, n = banyak(R.debuBanyak); i < n; i++) {
      const a = ((i + Math.random()) / n) * 6.28, v = b * acak(4.2, 6.2);
      tambah({ p: dasar.clone().add(new T.Vector3(Math.cos(a) * b * 0.2, b * 0.1, Math.sin(a) * b * 0.2)), v: new T.Vector3(Math.cos(a) * v, b * 0.25, Math.sin(a) * v), dari: b * 0.12, ke: b * acak(0.3, 0.48), umur: acak(0.7, 1.3), seret: 5.2, naik: b * 0.06, c: debu, pekat: 0.7, tunda: 0.02 });
    }
    // bunga api
    for (let i = 0, n = banyak(R.percik); i < n; i++) {
      const a = acak(0, 6.28), v = b * acak(3, 8);
      tambah({ jenis: 1, p: p.clone(), v: new T.Vector3(Math.cos(a) * v, b * acak(1.5, 6.5), Math.sin(a) * v), dari: acak(0.16, 0.3), ke: 0.08, umur: acak(0.5, 1.2), panas: acak(1, 1.4), seret: 1.5, jatuh: 30, c: asap, panjang: 0.045 });
    }
    // puing berekor asap
    for (let i = 0; i < R.puing; i++) {
      const a = ((i + Math.random()) / R.puing) * 6.28, v = b * acak(1.5, 3);
      puing.push({ p: p.clone(), v: new T.Vector3(Math.cos(a) * v, b * acak(2.4, 4), Math.sin(a) * v), t: 0, ekor: 0, c: asap, b });
    }
    const k = ambilNoda(true), h = ambilNoda(false);
    tekan(p, new T.Vector3(), b * 0.2, b * 1.9, 0.38, 0.16);
    Object.assign(k, { sisa: 0.32, lama: 0.32, besar: b * 1.55 }); k.m.position.copy(dasar).setY(lantaiY + 0.22);
    Object.assign(h, { sisa: R.hangus, lama: R.hangus, besar: b * 0.8 }); h.m.position.copy(dasar).setY(lantaiY + 0.12); h.m.material.uniforms.s.value = Math.random() * 9;
    lampu.position.copy(p).y += b * 0.35; terang = Math.max(terang, b);
    getar = Math.max(getar, b / 14);
  }

  // Gelombang tekanan: cincin udara yang membengkokkan gambar di belakangnya (lihat HQ.gel)
  let udara = [];
  const tekan = (p, v, dari, ke, umur, kuat, tunda = 0) => { if (udara.length < 24) udara.push({ p: p.clone(), v, dari, ke, umur, kuat, t: -tunda }); };
  const kanan = new T.Vector3(), pusat = new T.Vector3(), tepi = new T.Vector3();
  function isiUdara(gel) {
    kanan.setFromMatrixColumn(cam.matrixWorld, 1);
    const hidup = udara.filter((g) => g.t >= 0).slice(-gel.length);
    gel.forEach((w, i) => {
      const g = hidup[i];
      if (!g) return w.set(0, 0, 0, 0);
      const k = g.t / g.umur, r = g.dari + (g.ke - g.dari) * (1 - (1 - k) ** 2);
      pusat.copy(g.p).project(cam);
      if (pusat.z > 1) return w.set(0, 0, 0, 0);
      tepi.copy(g.p).addScaledVector(kanan, r).project(cam);
      const besar = Math.hypot(tepi.x - pusat.x, tepi.y - pusat.y) / 2;
      w.set((pusat.x + 1) / 2, (pusat.y + 1) / 2, besar, g.kuat * besar * (1 - k) ** 1.4);
    });
  }

  // Terompet Kabut: kabut bertekanan menyembur dari corong ke +x selama sekitar 0,65 detik, bersama titik-titik air.
  const KABUT = new T.Color(0.66, 0.73, 0.80), AIR = new T.Color(0.75, 0.86, 0.95), semburan = [];
  function embus(p) {
    semburan.push({ p: p.clone(), t: 0, utang: 0 });
    for (let i = 0; i < 4; i++) tekan(p, new T.Vector3(46, 0, 0), 1.4, 8.5, 0.5, 0.12, 0.12 + i * 0.13);
    // kabut menyusut masuk ke corong sesaat sebelum meledak keluar
    for (let i = 0; i < 9; i++) { const a = acak(0, 6.28); tambah({ p: p.clone().add(new T.Vector3(acak(1.5, 3.5), Math.cos(a) * 2.6, Math.sin(a) * 2.6)), v: new T.Vector3(-13, -Math.cos(a) * 14, -Math.sin(a) * 14), dari: 0.7, ke: 0.35, umur: 0.2, seret: 1.5, c: KABUT, pekat: 0.3 }); }
  }
  function langkahSembur(dt) {
    for (let i = semburan.length - 1; i >= 0; i--) {
      const g = semburan[i]; g.t += dt;
      if (g.t > 0.82) { semburan.splice(i, 1); continue; }
      if (g.t < 0.14) continue;
      const kuat = 1 - Math.max(0, g.t - 0.5) / 0.32;
      getar = Math.max(getar, 0.13 * kuat);
      for (g.utang += dt * 120 * hemat(1) * (0.35 + 0.65 * kuat); g.utang > 1; g.utang--) {
        const a = acak(0, 6.28), s = Math.sqrt(Math.random()), c = Math.cos(a) * s, d = Math.sin(a) * s;
        // inti semburan cepat dan sempit, tepinya mengembang dan bergulung
        tambah({ p: g.p.clone().add(new T.Vector3(acak(-1.4, 1.6), c * 1.25, d * 1.25)), v: new T.Vector3((78 - 34 * s) * (0.45 + 0.55 * kuat) * acak(0.8, 1.15), c * 13, d * 13), dari: 1.15, ke: acak(2.4, 4.2), umur: acak(0.55, 1.35), seret: 3.6, naik: acak(0, 0.35), c: KABUT, pekat: 0.42, sigap: 60 });
        if (Math.random() < 0.3) tambah({ p: g.p.clone().add(new T.Vector3(acak(-1.2, 0.2), c * 0.9, d * 0.9)), v: new T.Vector3(acak(14, 30), c * 5, d * 5), dari: 0.9, ke: acak(1.6, 2.4), umur: acak(0.16, 0.3), seret: 2, c: KABUT, pekat: 0.5 * kuat, sigap: 60 });
        if (Math.random() < 0.55) tambah({ jenis: 1, panas: -1, p: g.p.clone().add(new T.Vector3(0.5, c, d)), v: new T.Vector3(acak(50, 95) * (0.4 + 0.6 * kuat), c * 16 + 3, d * 16), dari: acak(0.04, 0.09), ke: 0.03, umur: acak(0.25, 0.6), seret: 2, jatuh: 28, c: AIR, pekat: 1, panjang: 0.02 });
      }
    }
  }
  // satu potong dinding kabut yang menyapu jalur di titik p (lantai); dipanggil berurutan sepanjang jalur
  function sapuan(p, ke) {
    const f = hemat(1), n = (x) => Math.max(1, Math.round(x * f));
    for (let i = 0, m = n(5); i < m; i++) { const z = acak(-1, 1), y = acak(0.6, 6.4); tambah({ p: new T.Vector3(p.x + acak(-1.6, 1.2), y, p.z + z * 3.4), v: new T.Vector3(acak(26, 62), acak(-2, 9), z * acak(1, 9)), dari: 1.2, ke: acak(2.4, 4), umur: acak(0.5, 1.15), seret: 3.2, naik: acak(0, 0.4), c: KABUT, pekat: 0.4 }); }
    // gulungan rendah yang tertinggal di lantai
    for (let i = 0, m = n(2); i < m; i++) { const z = acak(-1, 1); tambah({ p: new T.Vector3(p.x + acak(-1.5, 1.5), acak(1.6, 2.4), p.z + z * 3.6), v: new T.Vector3(acak(8, 20), 0, z * 5), dari: 1.2, ke: acak(2.6, 3.8), umur: acak(1.6, 3), seret: 2.6, naik: 0.05, c: KABUT, pekat: 0.24 }); }
    // air dan debu terangkat dari lantai
    for (let i = 0, m = n(5); i < m; i++) { const z = acak(-1, 1); tambah({ jenis: 1, panas: -1, p: new T.Vector3(p.x, acak(1.1, 3), p.z + z * 3.6), v: new T.Vector3(acak(30, 75), acak(4, 22), z * 9), dari: acak(0.05, 0.1), ke: 0.03, umur: acak(0.3, 0.75), seret: 1.6, jatuh: 40, c: Math.random() < 0.3 ? DEBU : AIR, panjang: 0.022 }); }
    if (ke % 4 == 0) tekan(new T.Vector3(p.x + 3, 4.4, p.z), new T.Vector3(52, 0, 0), 2.6, 7, 0.32, 0.09);
    getar = Math.max(getar, 0.08);
  }

  // Tembakan meriam ke arah +x: kilat dan semburan api di moncong, asap mesiu yang tertinggal, dan bunga api.
  // Bila banyak kepiting menembak bersamaan, jumlah gumpalannya dikurangi.
  const MESIU = new T.Color(0.50, 0.47, 0.44), DEBU = new T.Color(0.36, 0.29, 0.22);
  const hemat = (h) => h * (isi.length > 300 ? 0.45 : isi.length > 180 ? 0.7 : 1);
  function tembak(p, h = 1) {
    const f = hemat(h), n = (x) => Math.max(1, Math.round(x * f)), geser = (x) => p.clone().add(new T.Vector3(x, 0, 0));
    tambah({ jenis: 2, p: geser(0.6), v: new T.Vector3(4, 0, 0), dari: 2, ke: 4.2, umur: 0.09, c: MESIU, pekat: 0.75 });
    for (let i = 0, m = n(12); i < m; i++) { // lidah api memanjang ke depan
      const k = i / m, a = acak(0, 6.28), s = 0.2 + k * 1.5;
      tambah({ p: geser(-0.35 + k * 0.5), v: new T.Vector3(3 + k * 46, Math.cos(a) * s * 3, Math.sin(a) * s * 3), dari: 0.45, ke: 0.8 + k * 0.65, umur: acak(0.16, 0.3), panas: acak(1.15, 1.6), seret: 13, naik: 0.1, c: MESIU, pekat: 0.95 });
    }
    for (let i = 0, m = n(8); i < m; i++) { // asap mesiu
      const a = acak(0, 6.28), s = acak(0.5, 3.4);
      tambah({ p: geser(acak(-0.3, 0.6)), v: new T.Vector3(acak(2, 25), Math.cos(a) * s, Math.sin(a) * s), dari: 0.4, ke: acak(1.1, 2), umur: acak(0.6, 1.25), panas: 0.3, seret: 6.5, naik: acak(0.12, 0.38), c: MESIU, pekat: 0.5, tunda: acak(0, 0.07) });
    }
    for (let i = 0, m = n(9); i < m; i++) { // gelang asap di bibir moncong
      const a = (i / m) * 6.28 + 0.4;
      tambah({ p: geser(-0.1), v: new T.Vector3(-1, Math.cos(a) * 7, Math.sin(a) * 7), dari: 0.25, ke: 0.8, umur: acak(0.22, 0.42), seret: 8, naik: 0.05, c: MESIU, pekat: 0.26 });
    }
    for (let i = 0, m = n(12); i < m; i++) {
      const a = acak(0, 6.28), s = acak(0.5, 6);
      tambah({ jenis: 1, p: geser(0.4), v: new T.Vector3(acak(18, 48), Math.cos(a) * s + 2, Math.sin(a) * s), dari: acak(0.05, 0.1), ke: 0.02, umur: acak(0.18, 0.5), panas: acak(0.9, 1.4), seret: 3, jatuh: 26, c: MESIU, panjang: 0.022 });
    }
  }
  // semburan api setinggi badan di satu petak; dipanggil berurutan sepanjang jalur oleh Lobster Obor
  const semburApi = (p) => {
    for (let i = 0, m = Math.max(3, Math.round(9 * hemat(1))); i < m; i++) {
      tambah({ p: p.clone().add(new T.Vector3(acak(-2.6, 2.6), acak(0, 1.4), acak(-2.2, 2.2))), v: new T.Vector3(acak(4, 16), acak(3, 11), acak(-3, 3)), dari: 0.9, ke: acak(2, 3.3), umur: acak(0.45, 0.95), panas: acak(1, 1.5), seret: 3, naik: 2, c: MESIU, pekat: 0.8 });
    }
    percik(p, 7, 1.6);
    lampu.position.copy(p).y += 3; terang = Math.max(terang, 6); getar = Math.max(getar, 0.16);
  };
  // kabut beku: jejak tembakan Cumi Beku dan ledakan salju kecil di sasarannya
  const SALJU = new T.Color(0.72, 0.86, 1);
  const beku = (p, n = 1, kuat = 1) => {
    for (let i = 0; i < Math.max(1, Math.round(n * hemat(1))); i++) {
      const a = acak(0, 6.28), v = n > 1 ? acak(2, 8) * kuat : 0.4;
      tambah({ p: p.clone(), v: new T.Vector3(Math.cos(a) * v * 0.5, acak(0, 0.8) * v, Math.sin(a) * v), dari: 0.35, ke: acak(0.9, 1.5) * kuat, umur: acak(0.35, 0.8), seret: 4, naik: 0.15, c: SALJU, pekat: 0.42 });
    }
  };
  const ekor = (p) => tambah({ p: p.clone(), v: new T.Vector3(acak(2, 6), acak(-0.5, 0.8), acak(-0.5, 0.5)), dari: 0.28, ke: acak(0.6, 0.95), umur: acak(0.35, 0.65), panas: 0.24, seret: 4, naik: 0.2, c: MESIU, pekat: 0.2 });
  // peluru menghantam: percikan api, semburan debu balik arah, dan serpihan
  function hantam(p, h = 1) {
    const f = hemat(h), n = (x) => Math.max(1, Math.round(x * f));
    tambah({ jenis: 2, p: p.clone(), v: new T.Vector3(), dari: 1.4, ke: 3.2, umur: 0.08, c: MESIU, pekat: 0.7 });
    for (let i = 0, m = n(5); i < m; i++) { const a = acak(0, 6.28), s = acak(2, 9); tambah({ p: p.clone(), v: new T.Vector3(-acak(0, 6), Math.cos(a) * s, Math.sin(a) * s), dari: 0.35, ke: acak(1, 1.6), umur: acak(0.2, 0.36), panas: acak(1, 1.4), seret: 9, naik: 0.2, c: MESIU, pekat: 0.9 }); }
    for (let i = 0, m = n(8); i < m; i++) { const a = acak(0, 6.28), s = acak(3, 11); tambah({ p: p.clone(), v: new T.Vector3(-acak(1, 10), Math.cos(a) * s + 3, Math.sin(a) * s), dari: 0.35, ke: acak(1.1, 2), umur: acak(0.45, 0.95), panas: 0.18, seret: 6, naik: 0.25, c: i % 2 ? DEBU : MESIU, pekat: 0.55, tunda: acak(0, 0.04) }); }
    for (let i = 0, m = n(14); i < m; i++) { const a = acak(0, 6.28), s = acak(4, 16); tambah({ jenis: 1, p: p.clone(), v: new T.Vector3(-acak(2, 18), Math.abs(Math.cos(a) * s) + 3, Math.sin(a) * s), dari: acak(0.06, 0.12), ke: 0.02, umur: acak(0.25, 0.65), panas: acak(0.9, 1.4), seret: 1.6, jatuh: 40, c: MESIU, panjang: 0.026 }); }
    getar = Math.max(getar, 0.05);
  }
  // batu digigit (kuat 1), retak besar (2), atau runtuh (4): debu batu, serbuk, dan sedikit percik gigi beradu batu
  const BATU = new T.Color(0.40, 0.355, 0.37);
  function debuBatu(p, kuat = 1, lebar = 0.4) {
    const f = hemat(1), n = (x) => Math.max(1, Math.round(x * f * kuat)), dekat = () => p.clone().add(new T.Vector3(acak(-lebar, lebar), acak(-lebar, lebar), acak(-lebar, lebar)));
    for (let i = 0, m = n(7); i < m; i++) { const a = acak(0, 6.28), s = acak(1.5, 7); tambah({ p: dekat(), v: new T.Vector3(Math.cos(a) * s + 2, acak(0, 5), Math.sin(a) * s), dari: 0.3, ke: acak(0.9, 1.6) * (1 + kuat * 0.12), umur: acak(0.5, 1.1) * (1 + kuat * 0.08), seret: 5.5, naik: acak(-0.05, 0.12), c: BATU, pekat: 0.6, tunda: acak(0, 0.05) }); }
    if (kuat < 3) for (let i = 0, m = n(5); i < m; i++) { const a = acak(0, 6.28), s = acak(3, 12); tambah({ jenis: 1, p: p.clone(), v: new T.Vector3(acak(2, 9), Math.abs(Math.cos(a) * s), Math.sin(a) * s), dari: acak(0.04, 0.08), ke: 0.02, umur: acak(0.12, 0.3), panas: acak(0.8, 1.2), seret: 2, jatuh: 40, c: BATU, panjang: 0.02 }); }
    if (kuat > 1) getar = Math.max(getar, 0.07 * kuat);
  }
  // bunga api kecil yang melayang naik dari bara
  function percik(p, n = 14, kuat = 1) {
    for (let i = 0; i < n; i++) {
      const a = acak(0, 6.28), v = acak(0.6, 3.4) * kuat;
      tambah({ jenis: 1, p: p.clone().add(new T.Vector3(acak(-0.4, 0.4), acak(-0.2, 0.3), acak(-0.4, 0.4))), v: new T.Vector3(Math.cos(a) * v, acak(2, 8) * kuat, Math.sin(a) * v), dari: acak(0.05, 0.11), ke: 0.02, umur: acak(0.5, 1.3), panas: acak(0.8, 1.3), seret: 1.8, naik: 2.2, c: ABU, panjang: 0.03 });
    }
  }
  const mata = new T.Vector3();
  function langkah(dt) {
    langkahSembur(dt);
    udara = udara.filter((g) => { g.t += dt; if (g.t > 0) g.p.addScaledVector(g.v, dt); return g.t < g.umur; });
    terang *= Math.exp(-7 * dt); lampu.intensity = terang > 0.05 ? terang * 170 * acak(0.85, 1.1) : 0;
    getar *= Math.exp(-6.5 * dt);
    puing = puing.filter((g) => {
      g.t += dt; g.v.y -= 34 * dt; g.p.addScaledVector(g.v, dt); g.ekor -= dt;
      if (g.ekor <= 0 && g.t < 0.7) { g.ekor = 0.035; tambah({ p: g.p.clone(), v: g.v.clone().multiplyScalar(0.08), dari: 0.25, ke: g.b * 0.09, umur: acak(0.4, 0.75), panas: Math.max(0, 0.85 - g.t * 2.2), seret: 3, naik: 1, c: g.c, pekat: 0.6 * (1 - g.t) }); }
      return g.p.y > 0.6 && g.t < 1.4;
    });
    isi = isi.filter((o) => {
      o.t += dt; if (o.t < 0) return true; if (o.t >= o.umur) return false;
      const s = Math.exp(-o.seret * dt); o.v.x *= s; o.v.z *= s; o.v.y = o.v.y * s + (o.naik * o.seret * (1 - s)) - o.jatuh * dt;
      o.p.addScaledVector(o.v, dt); o.r += o.pr * dt; return true;
    });
    for (const x of noda) {
      x.sisa -= dt; x.m.visible = x.sisa > 0; if (!x.m.visible) continue;
      const k = 1 - x.sisa / x.lama, q = x.m.material.uniforms;
      if (x.kejut) { x.m.scale.setScalar(x.besar * (0.15 + 0.85 * (1 - (1 - k) ** 3))); q.o.value = (1 - k) ** 1.5 * 0.9; }
      else { x.m.scale.setScalar(x.besar); q.o.value = Math.min(1, k * 40) * Math.min(1, x.sisa / 1.6); q.h.value = Math.max(0, 1 - (x.lama - x.sisa) / 1.6); }
    }
    // gambar dari yang terjauh supaya asap menutup dengan benar
    mata.copy(cam.position);
    const urut = isi.filter((o) => o.t >= 0); for (const o of urut) o.j = o.p.distanceToSquared(mata) + (o.jenis ? -4 : 0); urut.sort((a, b) => b.j - a.j);
    urut.forEach((o, i) => {
      const k = o.t / o.umur, z = o.dari + (o.ke - o.dari) * (1 - (1 - k) ** (o.jenis ? 2 : 3.2));
      const panas = o.jenis == 1 ? (o.panas < 0 ? -1 : o.panas * (1 - k * 0.75)) : o.panas * (1 - k) ** 3.1;
      const pekat = o.jenis == 2 ? (1 - k) ** 2 : o.jenis == 1 ? (1 - k * k) * (o.panas < 0 ? 0.8 : 1) : o.pekat * Math.min(1, k * (o.sigap || 14)) * (1 - k * k * 0.7);
      aP.setXYZ(i, o.p.x, o.p.y, o.p.z); aA.setXYZW(i, z, o.r, k, o.b); aB.setXYZW(i, o.jenis, panas, pekat, o.panjang || 0); aC.setXYZ(i, o.c.r, o.c.g, o.c.b); aV.setXYZ(i, o.v.x, o.v.y, o.v.z);
    });
    geo.instanceCount = urut.length; awan.visible = urut.length > 0;
    for (const a of [aP, aA, aB, aC, aV]) a.needsUpdate = true;
  }
  const bersih = () => { isi = []; udara = []; semburan.length = 0; puing = []; terang = getar = 0; for (const x of noda) { x.sisa = 0; x.m.visible = false; } };
  return { meledak, embus, sapuan, isiUdara, debuBatu, tembak, ekor, beku, semburApi, hantam, percik, langkah, bersih, getar: () => getar };
}
