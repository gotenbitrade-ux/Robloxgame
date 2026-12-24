// Bara dan nyala api: bongkahan bara yang berkerak gelap dengan retakan menyala, dan lidah api yang bergerak.
// Dipakai di dalam Lentera dan saat Lentera menghasilkan Bara.
import * as T from "three";
import { derau } from "./ledakan.js";

const AKHIR = "\n#include <tonemapping_fragment>\n#include <colorspace_fragment>\n";
// letak bongkahan di dasar lentera: x, y, z, besar, putaran
const TUMPUKAN = [[0, 0.02, 0, 0.62, 0], [0.62, -0.1, 0.2, 0.44, 1], [-0.5, -0.1, 0.42, 0.46, 2], [-0.36, -0.1, -0.56, 0.45, 3], [0.36, -0.12, -0.58, 0.4, 4], [0.24, -0.12, 0.68, 0.38, 5], [-0.78, -0.14, -0.08, 0.36, 6], [0.12, 0.34, -0.12, 0.38, 7]];

export function buatApi(S, daftar) {
  const waktu = { value: 0 }, n = { value: derau() };
  // bongkahan: bola yang dipahat kasar
  const batu = new T.IcosahedronGeometry(1, 3), p = batu.attributes.position, v = new T.Vector3();
  const pahat = [...Array(9)].map((_, i) => ({ a: new T.Vector3(Math.sin(i * 2.4) * Math.cos(i * 1.7), Math.sin(i * 1.7), Math.cos(i * 2.4) * Math.cos(i * 1.7)).normalize(), d: 0.72 + ((i * 37) % 10) / 45 }));
  for (let i = 0; i < p.count; i++) {
    v.fromBufferAttribute(p, i).normalize();
    let r = 1;
    for (const b of pahat) { const q = v.dot(b.a); if (q > 0.01) r = Math.min(r, b.d / q); }
    v.multiplyScalar(r); p.setXYZ(i, v.x, v.y, v.z);
  }
  batu.computeVertexNormals();
  const arang = new T.InstancedMesh(batu, new T.ShaderMaterial({
    uniforms: { n, t: waktu },
    // instanceColor: r = benih, g = panas (0 padam .. 1 menyala)
    vertexShader: "varying vec3 q,m;varying vec2 b;void main(){q=position;b=instanceColor.rg;m=normalize(mat3(modelMatrix)*mat3(instanceMatrix)*normal);gl_Position=projectionMatrix*modelViewMatrix*instanceMatrix*vec4(position,1.);}",
    fragmentShader: `uniform sampler2D n;uniform float t;varying vec3 q,m;varying vec2 b;
float f(vec3 p){vec3 w=pow(abs(normalize(q)),vec3(4.));w/=w.x+w.y+w.z;return texture2D(n,p.xy).r*w.z+texture2D(n,p.zy).r*w.x+texture2D(n,p.xz).r*w.y;}
void main(){float a=f(q*.17+b.x*3.1),c=f(q*.45-b.x*1.7);
float napas=.78+.22*sin(t*2.1+b.x*40.+a*9.)+.10*sin(t*7.3+b.x*17.);
float r=smoothstep(.80-.15*b.y,1.03-.11*b.y,a*.62+c*.42+.05*napas),g=r*napas*b.y;
float sinar=.35+.65*max(0.,dot(normalize(m),normalize(vec3(-.3,.9,.4))));
vec3 abu=mix(vec3(.030,.022,.020),vec3(.11,.085,.075),smoothstep(.62,.35,c)*smoothstep(-.1,.8,m.y))*sinar;
vec3 api=mix(vec3(.42,.02,.002),vec3(1.7,.27,.015),smoothstep(.08,.55,g));api=mix(api,vec3(2.6,1.05,.18),smoothstep(.6,1.,g));
vec3 k=mix(abu,api,smoothstep(.04,.38,g))+vec3(.26,.022,.002)*b.y*(.4+.6*napas)*(.35+.65*max(0.,-m.y+.4));
gl_FragColor=vec4(k,1.);${AKHIR}}`,
  }), 700);
  // lidah api: selembar gambar yang selalu menghadap kamera
  const nyala = new T.InstancedMesh(new T.PlaneGeometry(2, 1).translate(0, 0.5, 0), new T.ShaderMaterial({
    uniforms: { n, t: waktu }, transparent: true, depthWrite: false, blending: T.CustomBlending, blendEquation: T.AddEquation, blendSrc: T.OneFactor, blendDst: T.OneMinusSrcAlphaFactor,
    vertexShader: `varying vec2 u;varying vec3 b;void main(){u=vec2(position.x,position.y);b=instanceColor;vec4 c=modelViewMatrix*instanceMatrix*vec4(0.,0.,0.,1.);
float w=length(instanceMatrix[0].xyz),h=length(instanceMatrix[1].xyz);vec3 atas=normalize(mix((viewMatrix*vec4(0.,1.,0.,0.)).xyz,vec3(0.,1.,0.),.4)),sisi=normalize(vec3(atas.y,-atas.x,0.));
c.xyz+=sisi*position.x*w+atas*position.y*h;gl_Position=projectionMatrix*c;}`,
    fragmentShader: `uniform sampler2D n;uniform float t;varying vec2 u;varying vec3 b;
void main(){float y=u.y,s=b.r*7.;float a=texture2D(n,vec2(u.x*.16+s,y*.22-t*.52+s)).r,c=texture2D(n,vec2(u.x*.36-s,y*.50-t*.95)).r;
float x=u.x+(a-.62)*1.9*y+(c-.62)*.7*y*y;
float w=.80*pow(max(0.,1.-y),.72)*smoothstep(-.10,.24,y)+.02;
float d=1.-abs(x)/w;d+=(c-.60)*(.5+1.7*y)+(a-.62)*.8*y;
float p=smoothstep(.02,.34,d)*smoothstep(1.,.78,y)*smoothstep(0.,.06,y)*smoothstep(1.,.85,abs(u.x));if(p<.004)discard;
float h=clamp(d*1.15-y*.55,0.,1.4);
vec3 k=mix(vec3(.95,.08,.005),vec3(1.9,.42,.03),smoothstep(.02,.40,h));k=mix(k,vec3(2.5,1.15,.22),smoothstep(.38,.85,h));k=mix(k,vec3(2.9,2.1,.95),smoothstep(.9,1.3,h));
k=mix(k,vec3(.25,.35,1.4),smoothstep(.16,.0,y)*.55);
p*=b.g;gl_FragColor=vec4(k,1.);${AKHIR}gl_FragColor=vec4(gl_FragColor.rgb*p,p*.72);}`,
  }), 160);
  for (const [k, m] of [["arang", arang], ["nyala", nyala]]) { m.setColorAt(0, new T.Color()); m.frustumCulled = false; m.count = 0; m.name = k; S.add(m); daftar[k] = m; }
  nyala.renderOrder = 3;

  const M = new T.Matrix4(), W = new T.Color(), Q = new T.Quaternion(), E = new T.Euler(), A = new T.Vector3(), B = new T.Vector3();
  const pasang = (m, benih, panas) => { if (m.count >= m.instanceMatrix.count) return; m.setMatrixAt(m.count, M); m.setColorAt(m.count++, W.setRGB(benih, panas, 0)); };
  // bongkah(posisi, besar, putaran, benih, panas) dan lidah(posisi, lebar, tinggi, benih, terang)
  const bongkah = (o, z, rx, ry, benih, panas) => { M.compose(o, Q.setFromEuler(E.set(rx, ry, rx * 0.7)), B.set(z, z * 0.82, z)); pasang(arang, benih, panas); };
  const lidah = (o, l, t, benih, terang) => { M.makeScale(l, t, l).setPosition(o); pasang(nyala, benih, terang); };

  // isi lentera; w = letak sendi cahaya, s = besarnya (mengembang saat menghasilkan Bara)
  function lentera(w, s) {
    A.setFromMatrixPosition(w);
    const b = Math.abs(Math.sin(A.x * 1.37 + A.z * 0.73)), panas = Math.min(1.7, 1.2 + (s - 1) * 1.1), o = new T.Vector3();
    for (const [x, y, z, q, i] of TUMPUKAN) bongkah(o.set(x, y - 0.72, z).applyMatrix4(w), q, i * 1.9, i * 2.7 + b * 6, (b + i * 0.137) % 1, panas);
    const k = 0.94 + 0.08 * Math.sin(waktu.value * 9 + b * 30) + 0.05 * Math.sin(waktu.value * 17.3 + b * 11);
    lidah(o.set(-0.05, -0.66, 0).applyMatrix4(w), 0.92 * s, 2.02 * k * Math.min(s, 1.25), b, 1);
    lidah(o.set(0.46, -0.66, 0.22).applyMatrix4(w), 0.5 * s, 1.2 / k, (b + 0.37) % 1, 0.9);
    lidah(o.set(-0.46, -0.66, -0.26).applyMatrix4(w), 0.48 * s, 1.05 * k, (b + 0.71) % 1, 0.9);
    return k * s;
  }

  // Bara yang dihasilkan: melompat keluar, melayang, lalu terbang ke `tuju()` (angka Bara di layar) atau memudar
  let terbang = [];
  const keluar = (p, tuju, percik) => terbang.push({ p: p.clone(), t: 0, b: Math.random(), tuju, percik, asal: null });
  function langkah(dt, sinar) {
    waktu.value += dt;
    terbang = terbang.filter((g) => {
      g.t += dt;
      const naik = Math.min(g.t / 0.42, 1), o = g.p.clone(); let z = 0.78;
      o.y += 3.4 * (1 - (1 - naik) ** 2.4) + Math.sin(g.t * 5) * 0.12 * naik;
      z *= Math.min(1, 0.4 + naik);
      if (g.t > 0.95) {
        const k = Math.min((g.t - 0.95) / 0.5, 1), a = g.tuju?.();
        if (a) { o.lerp(a.titik, k * k * (3 - 2 * k)); z *= 1 + (a.besar - 1) * k * k; } else { o.y += k * 1.2; z *= 1 - k; }
        if (k >= 1) { g.tiba?.(); return false; }
      }
      bongkah(o, z, g.t * 3 + g.b * 6, g.t * 2.2, g.b, 1.75);
      lidah(A.copy(o).setY(o.y + z * 0.1), z * 1.5, z * 3.1, g.b, 1);
      sinar(o, z * 9);
      if ((g.ekor = (g.ekor || 0) - dt) <= 0) { g.ekor = 0.05; g.percik?.(o, 1); }
      return true;
    });
  }
  return { lentera, keluar, langkah, bersih: () => { terbang = []; } };
}
