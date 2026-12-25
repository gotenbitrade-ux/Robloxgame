import { MeshoptDecoder } from "meshoptimizer";
// Penggambar mutu tinggi: bahan berserat, pantulan langit, air, dan pasca-proses.
export default (T, R, S, cam) => {
  const N2 = (() => {
    const h = (x, y, p, s) => {
      x = ((x % p) + p) % p;
      y = ((y % p) + p) % p;
      const v = Math.sin(x * 127.1 + y * 311.7 + s * 74.7) * 43758.5453;
      return v - Math.floor(v);
    };
    const n = (x, y, p, s) => {
      const i = Math.floor(x),
        j = Math.floor(y);
      let u = x - i,
        v = y - j;
      u = u * u * (3 - 2 * u);
      v = v * v * (3 - 2 * v);
      return (
        (h(i, j, p, s) * (1 - u) + h(i + 1, j, p, s) * u) * (1 - v) +
        (h(i, j + 1, p, s) * (1 - u) + h(i + 1, j + 1, p, s) * u) * v
      );
    };
    return (x, y, px, py, s, o = 4) => {
      let a = 0.5,
        r = 0,
        t = 0;
      for (let k = 0; k < o; k++) {
        const p = Math.max(px, py);
        r += a * n(x * px, y * py, p, s + k);
        t += a;
        px *= 2;
        py *= 2;
        a *= 0.55;
      }
      return r / t;
    };
  })();
  const vor = (x, y, p, s) => {
    let a = 9,
      b = 9;
    x *= p;
    y *= p;
    const i = Math.floor(x),
      j = Math.floor(y);
    for (let u = -1; u < 2; u++)
      for (let v = -1; v < 2; v++) {
        const q = (((i + u) % p) + p) % p,
          w = (((j + v) % p) + p) % p,
          h = (k) => {
            const r = Math.sin(q * 127.1 + w * 311.7 + k * s) * 43758.5453;
            return r - Math.floor(r);
          },
          e = Math.hypot(i + u + h(1.7) - x, j + v + h(5.3) - y);
        if (e < a) {
          b = a;
          a = e;
        } else if (e < b) b = e;
      }
    return [a, b];
  };
  const tex = (f) => {
    const z = 256,
      c = document.createElement("canvas");
    c.width = c.height = z;
    const g = c.getContext("2d"),
      d = g.createImageData(z, z);
    for (let y = 0; y < z; y++)
      for (let x = 0; x < z; x++) {
        const v = Math.max(0, Math.min(1, f(x / z, y / z))) * 255,
          i = (y * z + x) * 4;
        d.data[i] = d.data[i + 1] = d.data[i + 2] = v;
        d.data[i + 3] = 255;
      }
    g.putImageData(d, 0, 0);
    const t = new T.CanvasTexture(c);
    t.wrapS = t.wrapT = T.RepeatWrapping;
    t.anisotropy = 8;
    return t;
  };
  const GR = {
    kayu: tex((x, y) => 0.15 + 0.85 * N2(x, y, 3, 40, 1, 4)),
    batu: tex((x, y) => {
      const [a, b] = vor(x, y, 9, 3.1);
      return 0.2 * Math.min(1, (b - a) * 3) + 0.8 * N2(x, y, 7, 7, 5, 5);
    }),
    kulit: tex((x, y) => {
      const [a] = vor(x, y, 26, 2.3);
      return 0.72 - 0.42 * a + 0.3 * N2(x, y, 8, 8, 9, 3);
    }),
    logam: tex((x, y) => 0.6 * N2(x, y, 6, 6, 2, 5) + 0.4 * N2(x, y, 3, 64, 7, 2)),
    halus: tex((x, y) => N2(x, y, 24, 24, 4, 4)),
    retak: tex((x, y) => {
      const e = (N2(x, y, 6, 6, 3, 3) - 0.5) * 0.05,
        [a, b] = vor(x + e, y + e, 6, 4.7);
      return 0.62 + 0.2 * N2(x, y, 9, 9, 2, 4) - 0.62 * Math.max(0, 1 - (b - a) / 0.07);
    }),
  };
  // tekstur, kerapatan, kedalaman, sifat permukaan
  const TK = {
    kayu: ["kayu", 0.16, 0.1, { roughness: 0.62 }],
    batu: ["batu", 0.13, 0.16, { roughness: 0.86 }],
    kulit: ["kulit", 0.3, 0.03, { roughness: 0.4 }],
    daun: ["kulit", 0.42, 0.02, { roughness: 0.45 }],
    logam: ["logam", 0.22, 0.01, { roughness: 0.3, metalness: 0.72 }],
    salju: ["halus", 0.35, 0.05, { roughness: 0.75 }],
    es: ["retak", 0.075, 0.012, { roughness: 0.1 }],
    marmer: ["retak", 0.05, 0.02, { roughness: 0.36 }],
    pasir: ["halus", 0.3, 0.07, { roughness: 0.93 }],
    kain: ["kayu", 0.5, 0.03, { roughness: 0.88, side: T.DoubleSide }],
    tali: ["kayu", 0.6, 0.03, { roughness: 0.9 }],
    mosaik: ["halus", 0.3, 0.02, { roughness: 0.2 }],
    karat: ["batu", 0.2, 0.07, { roughness: 0.62, metalness: 0.25 }],
    sisik: ["kulit", 0.5, 0.03, { roughness: 0.2 }],
    jeli: ["halus", 0.12, 0.003, { roughness: 0.14 }],
  };
  const STY = [
    "kulit",
    "kayu",
    "kayu",
    "batu",
    "logam",
    "daun",
    "salju",
    "marmer",
    "tali",
    "kulit",
    "kulit",
    "pasir",
    "marmer",
    "kain",
    "kulit",
    "es",
    "mosaik",
    "marmer",
    "kulit",
    "jeli",
    "jeli",
    "karat",
    "sisik",
    "marmer",
    "sisik",
    "sisik",
  ];
  // Batu yang bisa digigit dan retak. rs = kerusakan tiap batu (0 utuh .. 1 hancur), at = letak bagian ini di badan.
  // Gigitan: titik-titik mesh di dalam bola didorong ke permukaannya sehingga batunya benar-benar cekung.
  const GIGIT = [[1.8, 5.6, -1.8, 1.3], [2.1, 1.9, -2.1, 1.25], [1.7, 5.55, 1.7, 0.95], [0.3, 3.6, -2.25, 0.95], [1.9, 3.1, -1.75, 0.9], [2.45, 0.8, 0.95, 0.95], [-0.4, 5.7, -2.1, 1.15], [2.0, 1.7, 2.1, 1.2]];
  const bisaRetak = (x, at) => {
    x.uniforms.at = { value: new T.Vector3(...at) };
    x.vertexShader = x.vertexShader
      .replace("#include <common>", "#include <common>\nattribute float rs;uniform vec3 at;varying float vR,vB;varying vec3 rP;")
      .replace(
        "#include <beginnormal_vertex>",
        `#include <beginnormal_vertex>
vec3 bP=position+at;rP=bP;vR=rs;vB=0.;
${GIGIT.map(([a, b, c, r], i) => `{vec3 d=bP-vec3(${a.toFixed(2)},${b.toFixed(2)},${c.toFixed(2)});float l=length(d),g=${r.toFixed(2)}*smoothstep(${(0.03 + i * 0.115).toFixed(3)},${(0.11 + i * 0.115).toFixed(3)},rs);g*=1.+.07*sin(bP.y*7.+${i}.)+.05*sin(bP.z*9.+bP.x*5.);if(l<g){d/=max(l,.001);bP+=d*(g-l);objectNormal=-d;vB=1.;}}`).join("\n")}`,
      )
      .replace("#include <begin_vertex>", "#include <begin_vertex>\ntransformed=bP-at;");
    x.fragmentShader = x.fragmentShader
      .replace(
        "#include <common>",
        `#include <common>
varying float vR,vB;varying vec3 rP;
vec3 h3(vec3 p){p=vec3(dot(p,vec3(127.1,311.7,74.7)),dot(p,vec3(269.5,183.3,246.1)),dot(p,vec3(113.5,271.9,124.6)));return fract(sin(p)*43758.5453);}
// jarak ke batas sel Voronoi = garis retak; z = angka acak tetap untuk tiap garis
vec2 celah(vec3 p){vec3 i=floor(p),f=fract(p);float a=9.,b=9.;vec3 ca=vec3(0.),cb=ca;for(int x=-1;x<2;x++)for(int y=-1;y<2;y++)for(int z=-1;z<2;z++){vec3 g=vec3(x,y,z),o=h3(i+g);float d=length(g+o-f);if(d<a){b=a;cb=ca;a=d;ca=i+g;}else if(d<b){b=d;cb=i+g;}}return vec2(b-a,fract(sin(dot(ca+cb,vec3(12.9,78.2,37.7)))*4375.5));}`,
      )
      .replace(
        "#include <roughnessmap_fragment>",
        `float retak=0.;
if(vR>.015){vec3 q=rP+.10*vec3(sin(rP.y*6.1+rP.z*3.),sin(rP.z*5.3+rP.x*4.),sin(rP.x*6.7+rP.y*3.7))+.035*sin(rP.yzx*23.);
float dekat=smoothstep(3.6,.4,length(rP-vec3(2.1,3.,-1.2)))*.30;
vec2 c=celah(q*.62);float ada=smoothstep(.0,.22,vR*1.25+dekat*smoothstep(0.,.2,vR)-c.y*.98);float w=(.018+.075*vR)*ada;retak=ada*(1.-smoothstep(w*.35,w+.012,c.x));
float tepi=ada*(1.-smoothstep(w,w+.10,c.x))*(1.-retak);
if(vR>.3){vec2 s=celah(q*1.55+4.);float a2=smoothstep(.0,.25,(vR-.3)*1.15-s.y*.8);float w2=(.03+.05*vR)*a2;retak=max(retak,.85*a2*(1.-smoothstep(w2*.3,w2+.02,s.x)));}
float gigi=.5+.5*sin(rP.y*11.+3.*sin(rP.z*4.)+rP.x*4.);
diffuseColor.rgb=mix(diffuseColor.rgb,vec3(.40,.345,.35)*(.62+.62*GH),vB*.72);
diffuseColor.rgb*=1.-.22*vB*gigi;diffuseColor.rgb*=1.+.32*tepi;diffuseColor.rgb=mix(diffuseColor.rgb,vec3(.012,.010,.014),retak*.94);
GH+=-1.6*retak-.55*vB*gigi;}
#include <roughnessmap_fragment>
roughnessFactor=max(roughnessFactor,vB*.9);`,
      );
  };
  // inti listrik di dalam kubah ubur-ubur: urat petir tipis yang merambat dan berkedip
  const waktu = { value: 0 };
  const berpetir = (x, at) => {
    x.uniforms.at = { value: new T.Vector3(...at) };
    x.uniforms.wt = waktu;
    x.fragmentShader = x.fragmentShader
      .replace("#include <common>", "#include <common>\nuniform vec3 at;uniform float wt;")
      .replace(
        "#include <emissivemap_fragment>",
        `#include <emissivemap_fragment>
{vec3 d=normalize(gP+at-vec3(0.,5.6,0.));float s=acos(clamp(dot(d,vec3(.6,.8,0.)),-1.,1.)),th=atan(d.z,dot(d,vec3(-.8,.6,0.))),urat=0.;
for(int i=0;i<9;i++){float n=float(i),g=floor(wt*7.+n*.37),a=n*.698+.3+.26*sin(s*15.+n*2.1+g*1.7)+.13*sin(s*37.+n+g*2.9)+.05*sin(s*83.+g);
float b=abs(mod(th-a+3.14159,6.28318)-3.14159)*sin(clamp(s,.01,1.5)),j=.72+.2*sin(n*5.+g*2.3);urat=max(urat,(smoothstep(.022,.004,b)+.35*smoothstep(.07,.0,b))*step(.33,s)*smoothstep(j,j-.2,s));}
totalEmissiveRadiance+=vec3(1.,.66,.14)*urat*1.5+vec3(1.,.8,.3)*.35*smoothstep(.4,.0,s)*(.8+.2*sin(wt*9.));}`,
      );
  };
  const skin = (k, col, glow = 0, o = {}, at = null) => {
    const [g, f, b, p] = TK[k],
      m = new T.MeshStandardMaterial({ color: col, vertexColors: true, ...p, ...o });
    m.customProgramCacheKey = () => k + glow + (at ? (k == "jeli" ? "petir" : "retak") : "");
    m.onBeforeCompile = (x) => {
      x.uniforms.gt = { value: GR[g] };
      x.vertexShader = x.vertexShader
        .replace("#include <common>", "#include <common>\nvarying vec3 gP,gN;")
        .replace("#include <begin_vertex>", "#include <begin_vertex>\ngP=position;gN=normal;");
      let q = x.fragmentShader
        .replace(
          "#include <common>",
          `#include <common>
varying vec3 gP,gN;uniform sampler2D gt;float gh(){vec3 w=pow(abs(normalize(gN))+1e-3,vec3(4.));w/=w.x+w.y+w.z;vec3 p=gP*${f.toFixed(3)};return texture2D(gt,p.xy).r*w.z+texture2D(gt,p.zy).r*w.x+texture2D(gt,p.xz).r*w.y;}`,
        )
        .replace(
          "#include <color_fragment>",
          `#include <color_fragment>\nfloat GH=gh();diffuseColor.rgb*=${k == "es" ? ".78+.35*GH;diffuseColor.rgb+=vec3(.5,.62,.66)*smoothstep(.4,.1,GH)*.55" : k == "marmer" ? ".84+.22*GH" : k == "logam" ? ".86+.28*GH" : k == "mosaik" || k == "salju" || k == "jeli" ? ".9+.2*GH" : ".72+.56*GH"};`,
        )
        .replace(
          "#include <roughnessmap_fragment>",
          "#include <roughnessmap_fragment>\nroughnessFactor=clamp(roughnessFactor+(.5-GH)*.35,.04,1.);",
        )
        .replace(
          "#include <normal_fragment_maps>",
          `#include <normal_fragment_maps>
{vec3 sx=dFdx(-vViewPosition),sy=dFdy(-vViewPosition),r1=cross(sy,normal),r2=cross(normal,sx);float dt=dot(sx,r1);if(abs(dt)>1e-12)normal=normalize(abs(dt)*normal-${(b * 2.2).toFixed(3)}*sign(dt)*(dFdx(GH)*r1+dFdy(GH)*r2));}`,
        );
      // kulit bening: tepinya bercahaya seperti ditembus sinar, dan bagian kuning menyala sendiri
      if (k == "jeli")
        q = q.replace(
          "#include <emissivemap_fragment>",
          `#include <emissivemap_fragment>
float tepi=1.-abs(dot(normalize(vViewPosition),normal));totalEmissiveRadiance+=diffuseColor.rgb*(${glow.toFixed(2)}+.6*tepi*tepi)+vec3(1.,.86,.98)*.10*tepi*tepi*tepi+vec3(1.,.50,.04)*.6*smoothstep(.10,.60,diffuseColor.r-diffuseColor.b);`,
        );
      else if (glow)
        q = q.replace(
          "#include <emissivemap_fragment>",
          `#include <emissivemap_fragment>\ntotalEmissiveRadiance+=diffuseColor.rgb*${glow.toFixed(2)};`,
        );
      x.fragmentShader = q;
      if (at) (k == "jeli" ? berpetir : bisaRetak)(x, at);
    };
    return m;
  };
  // membuka berkas mesh .bin buatan alat/web/bangun.mjs
  const unpack = async (buf) => {
    await MeshoptDecoder.ready;
    const len = new DataView(buf).getUint32(0, true),
      head = JSON.parse(new TextDecoder().decode(new Uint8Array(buf, 4, len))),
      raw = new Uint8Array(await new Response(new Blob([new Uint8Array(buf, 4 + len)]).stream().pipeThrough(new DecompressionStream("deflate"))).arrayBuffer());
    const lin = new Float32Array(256).map((_, i) => Math.pow(i / 255, 2.2));
    let o = 0;
    return head.map((h) => {
      const n = h.n, take = (size) => raw.subarray(o, (o += size)), dec = (stride, size) => {
        const t = new Uint8Array(n * stride);
        MeshoptDecoder.decodeVertexBuffer(t, n, stride, take(size));
        return t.buffer;
      };
      const p = new Uint16Array(dec(8, h.b[0])), nm = new Int8Array(dec(4, h.b[1])), c = new Uint8Array(dec(4, h.b[2])), ix = new Uint32Array(h.f * 3);
      MeshoptDecoder.decodeIndexBuffer(new Uint8Array(ix.buffer), h.f * 3, 4, take(h.b[3]));
      const v = new Float32Array(n * 3), nor = new Int8Array(n * 3), col = new Float32Array(n * 3), g = new T.BufferGeometry();
      for (let i = 0; i < n; i++) for (let a = 0; a < 3; a++) {
        v[i * 3 + a] = (p[i * 4 + a] / 65535 - 0.5) * h.sz[a];
        nor[i * 3 + a] = nm[i * 4 + a];
        col[i * 3 + a] = lin[c[i * 4 + a]];
      }
      g.setAttribute("position", new T.BufferAttribute(v, 3));
      g.setAttribute("normal", new T.BufferAttribute(nor, 3, true));
      g.setAttribute("color", new T.BufferAttribute(col, 3));
      g.setIndex(new T.BufferAttribute(n > 65535 ? ix : new Uint16Array(ix), 1));
      return { ...h, geo: g, at: h.lo.map((x, a) => x + h.sz[a] / 2) };
    });
  };
  const matOf = (h) => {
    const col = new T.Color().setRGB(...h.c.map((v) => v / 255), T.SRGBColorSpace);
    if (h.y == 99) {
      const m = new T.MeshPhysicalMaterial({
        color: col,
        vertexColors: true,
        roughness: 0.08,
        metalness: 0,
        clearcoat: 1,
        clearcoatRoughness: 0.05,
        transparent: true,
        opacity: 0.93,
      });
      m.customProgramCacheKey = () => "krs";
      m.onBeforeCompile = (x) => {
        x.fragmentShader = x.fragmentShader.replace(
          "#include <emissivemap_fragment>",
          "#include <emissivemap_fragment>\ntotalEmissiveRadiance+=diffuseColor.rgb*(.55+.9*pow(1.-abs(dot(normalize(vViewPosition),normal)),2.));",
        );
      };
      return m;
    }
    if (h.m == "Glass" || h.m == "kaca") return skin("kulit", col, 0.55, { roughness: 0.15 });
    if (h.y == 19 || h.y == 20) return skin("jeli", col, h.y == 20 ? 0.14 : 0.12, {}, h.id.startsWith("Setrum_") && h.j == "kubah" ? h.at : null);
    return skin(h.y == 7 && h.m == "Slate" && h.g != "p" ? "batu" : STY[h.y] || "kulit", col, h.y == 15 ? 0.1 : 0, {}, h.id.startsWith("Jangkar_") && h.y == 3 && h.j != "kelopak" ? h.at : null);
  };
  // pantulan dari langit
  const pm = new T.PMREMGenerator(R);
  let env = null;
  const setEnv = (sky) => {
    const s = new T.Scene(),
      c = sky.clone();
    c.position.set(0, 0, 0);
    s.add(c);
    const e = pm.fromScene(s, 0.02, 1, 2000);
    if (env) env.dispose();
    env = e;
    S.environment = e.texture;
  };
  // air: riak bergerak dan pantulan
  const sea = (col) => {
    const m = new T.MeshPhysicalMaterial({
      color: col,
      roughness: 0.12,
      metalness: 0.05,
      clearcoat: 0.6,
      clearcoatRoughness: 0.08,
    });
    m.userData.t = { value: 0 };
    m.userData.k = { value: 1 };
    m.onBeforeCompile = (x) => {
      x.uniforms.wt = m.userData.t;
      x.uniforms.wk = m.userData.k;
      x.vertexShader = x.vertexShader
        .replace("#include <common>", "#include <common>\nvarying vec3 wP;")
        .replace("#include <begin_vertex>", "#include <begin_vertex>\nwP=(modelMatrix*vec4(position,1.)).xyz;");
      x.fragmentShader = x.fragmentShader
        .replace(
          "#include <common>",
          `#include <common>
varying vec3 wP;uniform float wt,wk;float wh(vec2 a){return fract(sin(dot(a,vec2(127.1,311.7)))*43758.5);}float wn(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);return mix(mix(wh(i),wh(i+vec2(1,0)),f.x),mix(wh(i+vec2(0,1)),wh(i+vec2(1,1)),f.x),f.y);}
float wv(vec2 p){float t=wt;return wn(p*.10+vec2(t*.22,t*.1))*1.5+wn(p*.27-vec2(t*.3,-t*.2))*.62+wn(p*.7+vec2(-t*.5,t*.45))*.22+wn(p*1.7+vec2(t*.7,t*.5))*.08;}`,
        )
        .replace(
          "#include <color_fragment>",
          "#include <color_fragment>\nfloat WH=wk>.5?wv(wP.xz):0.;if(wk>.5){diffuseColor.rgb*=.55+.42*WH;diffuseColor.rgb+=vec3(.55,.65,.7)*smoothstep(1.78,2.05,WH)*.35;}else{diffuseColor.rgb*=.86+.2*wn(wP.xz*.5)+.1*wn(wP.xz*3.);}",
        )
        .replace(
          "#include <normal_fragment_maps>",
          "#include <normal_fragment_maps>\nif(wk>.5){vec2 e=vec2(.12,0.);float a=wv(wP.xz);vec3 wN=normalize(vec3(a-wv(wP.xz+e),.12*1.15,a-wv(wP.xz+e.yx)));float fd=exp(-length(vViewPosition)*.0035);normal=normalize(mix(vec3(0.,1.,0.),wN,.25+.75*fd));normal=normalize((viewMatrix*vec4(normal,0.)).xyz);}",
        )
        .replace("#include <clearcoat_normal_fragment_begin>", "vec3 clearcoatNormal=normal;");
    };
    return m;
  };
  // pasca-proses: pendar cahaya, nada film, dan sudut gelap
  const qs = new T.Scene(),
    qc = new T.OrthographicCamera(-1, 1, 1, -1, 0, 1),
    qm = new T.Mesh(new T.PlaneGeometry(2, 2));
  qs.add(qm);
  const VS = "varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}";
  const mk = (f, u) =>
    new T.ShaderMaterial({
      vertexShader: VS,
      fragmentShader: "varying vec2 u;" + f,
      uniforms: u,
      depthTest: false,
      depthWrite: false,
    });
  const o = { type: T.HalfFloatType, minFilter: T.LinearFilter, magFilter: T.LinearFilter };
  const main = new T.WebGLRenderTarget(4, 4, { ...o, samples: 4 }),
    bl = [0, 1, 2].map(() => [
      new T.WebGLRenderTarget(4, 4, { ...o, depthBuffer: false }),
      new T.WebGLRenderTarget(4, 4, { ...o, depthBuffer: false }),
    ]);
  const br = mk(
      "uniform sampler2D t;void main(){vec3 c=texture2D(t,u).rgb;if(!(c.r+c.g+c.b<1e4))c=vec3(0.);c=min(c,vec3(12.));float l=max(c.r,max(c.g,c.b));gl_FragColor=vec4(c*smoothstep(.85,1.7,l),1.);}",
      { t: { value: null } },
    ),
    blur = mk(
      "uniform sampler2D t;uniform vec2 d;void main(){vec4 s=texture2D(t,u)*.227;s+=(texture2D(t,u+d*1.385)+texture2D(t,u-d*1.385))*.316;s+=(texture2D(t,u+d*3.231)+texture2D(t,u-d*3.231))*.0703;gl_FragColor=s;}",
      { t: { value: null }, d: { value: new T.Vector2() } },
    );
  const fin = mk(
    `uniform sampler2D t,a,b,c;uniform float ex,asp;uniform vec4 gel[6];vec3 aces(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}void main(){vec2 g=vec2(0.);
// gelombang tekanan udara membengkokkan gambar di belakangnya: gel = pusat layar, jari-jari, kuat
for(int i=0;i<6;i++){vec4 w=gel[i];if(w.w!=0.){vec2 d=(u-w.xy)*vec2(asp,1.);float l=length(d),q=(l-w.z)/max(w.z*.22,.004);g+=d/max(l,1e-4)*w.w*q*exp(-q*q);}}
vec2 o=clamp(u-g/vec2(asp,1.),0.001,.999);vec3 x=texture2D(t,o).rgb;if(!(x.r+x.g+x.b<1e4))x=vec3(.2);x+=(texture2D(a,u).rgb*.5+texture2D(b,u).rgb*.45+texture2D(c,u).rgb*.4)*.55;x=aces(x*ex);float l=dot(x,vec3(.3,.59,.11));x=mix(vec3(l),x,1.12);vec2 v=u-.5;x*=1.-dot(v,v)*.45;gl_FragColor=vec4(mix(x*12.92,1.055*pow(x,vec3(1./2.4))-.055,step(.0031308,x)),1.);}`,
    {
      t: { value: main.texture },
      a: { value: bl[0][0].texture },
      b: { value: bl[1][0].texture },
      c: { value: bl[2][0].texture },
      ex: { value: 1 },
      asp: { value: 1 },
      gel: { value: [...Array(6)].map(() => new T.Vector4()) },
    },
  );
  const pass = (m, t) => {
    qm.material = m;
    R.setRenderTarget(t);
    R.render(qs, qc);
  };
  const size = (w, h) => {
    main.setSize(w, h);
    fin.uniforms.asp.value = w / h;
    bl.forEach((p, i) => p.forEach((r) => r.setSize(Math.max(2, w >> (i + 2)), Math.max(2, h >> (i + 2)))));
  };
  // jumlah contoh penghalus tepi; sasaran gambar dibuat ulang bila berubah
  const halus = (n) => { if (main.samples != n) { main.samples = n; main.dispose(); } };
  const render = (ex) => {
    R.setRenderTarget(main);
    R.render(S, cam);
    br.uniforms.t.value = main.texture;
    let src = null;
    bl.forEach((p, i) => {
      if (!i) pass(br, p[0]);
      else {
        blur.uniforms.t.value = src;
        blur.uniforms.d.value.set(0, 0);
        pass(blur, p[0]);
      }
      const w = p[0].width,
        h = p[0].height;
      for (let k = 0; k < 2; k++) {
        blur.uniforms.t.value = p[0].texture;
        blur.uniforms.d.value.set(1 / w, 0);
        pass(blur, p[1]);
        blur.uniforms.t.value = p[1].texture;
        blur.uniforms.d.value.set(0, 1 / h);
        pass(blur, p[0]);
      }
      src = p[0].texture;
    });
    fin.uniforms.ex.value = ex;
    pass(fin, null);
  };
  return { skin, unpack, matOf, setEnv, sea, size, halus, render, waktu, gel: fin.uniforms.gel.value };
};
