"""Memahat bentuk.json menjadi mesh: python3 bikin.py bentuk.json <folder keluaran> [nama...]
Hasil: <nama>.glb (dipakai Roblox dan web) dan src/shared/MeshData.luau (daftar pasang)."""
import ctypes as C, json, math, os, struct, subprocess, sys
import numpy as np, pyfqmr
HERE = os.path.dirname(os.path.abspath(__file__))
SO = '/tmp/pahat.so'
if not os.path.exists(SO) or os.path.getmtime(SO) < os.path.getmtime(HERE + '/pahat.c'):
    subprocess.check_call(['gcc', '-O3', '-march=native', '-ffast-math', '-fopenmp', '-shared', '-fPIC', '-o', SO, HERE + '/pahat.c', '-lm'])
L = C.CDLL(SO)
P = np.dtype([('p', 'f4', 3), ('r', 'f4', 9), ('h', 'f4', 3), ('shape', 'i4'), ('style', 'i4'), ('seed', 'f4'), ('round', 'f4'), ('blend', 'f4')])
HALUS, KAYU, PAPAN, BATU, LOGAM, DAUN, SALJU, MARMER, TALI, CANGKANG, KARANG, PASIR, BATA, KAIN, TERITIP, ES, TIKAR, SPIRAL, DAGING, JELI, HANTU, KARAT, SISIK, DURI, KERANG_ATAS, KERANG_BAWAH = range(26)
SHAPE = {'kotak': 0, 'bola': 1, 'tabung': 2}
rng = np.random.default_rng(5)

def euler(a, b, c):
    ca, sa, cb, sb, cc, sc = math.cos(a), math.sin(a), math.cos(b), math.sin(b), math.cos(c), math.sin(c)
    X = np.array([[1, 0, 0], [0, ca, -sa], [0, sa, ca]]); Y = np.array([[cb, 0, sb], [0, 1, 0], [-sb, 0, cb]]); Z = np.array([[cc, -sc, 0], [sc, cc, 0], [0, 0, 1]])
    return X @ Y @ Z

def pack(list_, cell=0):
    a = np.zeros(len(list_), P)
    for i, q in enumerate(list_):
        h = [max(s / 2, cell * .8) for s in q['s']]
        a[i] = (q['p'], np.asarray(q['r'], 'f4').ravel(), h, SHAPE[q['b']], q['y'], q.get('seed', 0), q.get('o', .12), q.get('k', .1))
    return a

def sel(v, f):
    """Jarak ke batas sel acak (Worley F2 - F1): 0 di sela sisik, besar di tengahnya."""
    p = np.asarray(v) * f; c = np.floor(p); d = []
    for o in np.ndindex(3, 3, 3):
        q = c + np.array(o) - 1
        h = np.sin(q @ np.array([[127.1, 269.5, 113.5], [311.7, 183.3, 271.9], [74.7, 246.1, 124.6]])) * 43758.5453
        d.append(np.linalg.norm(q + .15 + .7 * (h - np.floor(h)) - p, axis=1))
    d = np.sort(np.array(d), axis=0)
    return d[1] - d[0]
def noise(v, f, s=0):
    x = v * f
    return (np.sin(x[:, 0] * 1.7 + 1.3 * np.sin(x[:, 1] * 1.1 + s) + s) + np.sin(x[:, 1] * 2.1 + 1.1 * np.sin(x[:, 2] * 1.3) + 2 * s) + np.sin(x[:, 2] * 1.9 + 1.2 * np.sin(x[:, 0] * .9 + s))) / 3

def sculpt(prims, scene, cell, ratio, reach, most=19000, paint=None):
    a = pack(prims, cell); b = pack(scene)
    V, F, nf = C.POINTER(C.c_float)(), C.POINTER(C.c_int)(), C.c_int()
    nv = L.sculpt(a.ctypes.data_as(C.c_void_p), len(a), C.c_float(cell), C.byref(V), C.byref(F), C.byref(nf))
    if nv < 4 or nf.value < 4: return None
    v = np.ctypeslib.as_array(V, (nv, 3)).copy(); f = np.ctypeslib.as_array(F, (nf.value, 3)).copy(); L.bebas(V); L.bebas(F)
    want = int(min(most, max(len(f) * ratio, 40)))
    for hard in (4, 6, 8, 10):
        if len(f) <= want * 1.04: break
        s = pyfqmr.Simplify(); s.setMesh(v, f); s.simplify_mesh(target_count=want, aggressiveness=hard, preserve_border=False, verbose=False); v, f, _ = s.getMesh()
        v = np.ascontiguousarray(v, 'f4'); f = np.ascontiguousarray(f, 'i4')
    used, inv = np.unique(f, return_inverse=True); v = v[used].copy(); f = inv.reshape(-1, 3).astype('i4')
    n = np.zeros_like(v); ao = np.zeros(len(v), 'f4'); who = np.zeros(len(v), 'i4')
    pt = lambda x: x.ctypes.data_as(C.c_void_p)
    L.shade(pt(a), len(a), pt(b), len(b), C.c_float(max(cell * .7, .02)), C.c_float(reach), pt(v), len(v), pt(n), pt(ao), pt(who))
    # buang normal yang berlawanan dengan sisi segitiga
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); vn = np.zeros_like(v)
    for k in range(3): np.add.at(vn, f[:, k], fn)
    ln = np.linalg.norm(vn, axis=1, keepdims=True) + 1e-9; vn /= ln
    bad = ~((n * vn).sum(1) >= .35); n[bad] = vn[bad]
    n[np.linalg.norm(n, axis=1) < .5] = (0, 1, 0)
    return v, f, n, ao, who

# titik warna: warna asal x bayangan celah x corak bahan
def tint(v, n, ao, who, prims, top=None):
    base = np.array([q['c'] for q in prims], 'f4')[who] / 255; y = np.array([q['y'] for q in prims])[who]; seed = np.array([q.get('seed', 0) for q in prims], 'f4')[who]
    g = np.ones(len(v), 'f4')
    wood = (y == KAYU) | (y == PAPAN); rock = (y == BATU) | (y == MARMER) | (y == BATA); leaf = y == DAUN; soft = (y == DAGING) | (y == KARANG)
    g += wood * (.10 * noise(v, 1.1) + .12 * noise(v, 3.3, 2)) + rock * (.14 * noise(v, .7, 1) + .08 * noise(v, 3.1, 4)) + leaf * (.16 * noise(v, .9, 3)) + soft * (.07 * noise(v, 1.7, 5)) + (y == LOGAM) * (.08 * noise(v, 1.3, 7))
    g *= 1 + .10 * (seed - .5) * (wood | rock | leaf)
    c = base * g[:, None]
    if top is not None: # lapisan salju atau lumut di sisi yang menghadap ke atas
        k = np.clip((n[:, 1] - top[1] + .25 * noise(v, 1.3, 9)) * 4, 0, 1) * (rock | (wood & (top[2] > 0)))
        c = c * (1 - k[:, None]) + np.array(top[0], 'f4') / 255 * (.9 + .1 * noise(v, 2, 3))[:, None] * k[:, None]
    a = .30 + .70 * ao
    return np.clip(c * np.stack([a, a ** 1.06, a ** 1.0 * .97 + .03], 1), 0, 1)

def finish(name, mesh, color, extra):
    v, f, n = mesh
    B = np.clip(np.percentile(color, 96, axis=0), .04, 1); rel = np.clip(color / B, 0, 1)
    lo, hi = v.min(0), v.max(0)
    return dict(extra, id=name, v=v, f=f, n=n, rel=rel, base=B, lo=lo, hi=hi)

def crystal(parts):
    vs, fs, ns, cs = [], [], [], []; k = 0
    for i in range(0, len(parts), 3):
        q = max(parts[i:i + 3], key=lambda t: t['s'][1]); R = np.asarray(q['r'], 'f4').reshape(3, 3); w, h = q['s'][0], q['s'][1]; c = np.array(q['c']) / 255
        o = np.array(q['p']) - R @ [0, h / 2, 0]; rot = rng.uniform(0, 1); rad = [w * .58 * rng.uniform(.82, 1.12) for _ in range(6)]
        ring = lambda y, s: [np.array([math.cos(rot + a * math.pi / 3) * rad[a] * s, y, math.sin(rot + a * math.pi / 3) * rad[a] * s]) for a in range(6)]
        rows = [ring(-.02 * h, .84), ring(h * .1, .97), ring(h * .72 + w * .1, 1), ring(h * .78 + w * .16, .93)]; tip = np.array([w * rng.uniform(-.12, .12), h * 1.02 + w * .55, w * rng.uniform(-.12, .12)])
        tris = []
        for r in range(3):
            for a in range(6):
                b = (a + 1) % 6; A, B_, D, E = rows[r][a], rows[r][b], rows[r + 1][a], rows[r + 1][b]; tris += [(A, D, E), (A, E, B_)]
        for a in range(6): tris.append((rows[3][a], tip, rows[3][(a + 1) % 6]))
        for t in tris:
            p = np.array([o + R @ x for x in t]); nn = np.cross(p[1] - p[0], p[2] - p[0]); nn /= np.linalg.norm(nn) + 1e-9
            if nn @ (p.mean(0) - o - R @ [0, h * .5, 0]) < 0: p = p[[0, 2, 1]]; t = (t[0], t[2], t[1]); nn = -nn
            hh = np.array([x[1] / h for x in t]); vs.append(p); ns.append(np.repeat(nn[None], 3, 0)); fs.append([k, k + 1, k + 2]); k += 3
            cs.append(np.clip(c[None] * (.45 + .62 * np.clip(hh, 0, 1))[:, None] + .16 * np.clip(hh - .55, 0, 1)[:, None], 0, 1))
    return (np.concatenate(vs).astype('f4'), np.array(fs, 'i4'), np.concatenate(ns).astype('f4')), np.concatenate(cs)

def glb(path, meshes, extra):
    """satu node + satu mesh per bagian; nama node dipakai game untuk mencocokkan"""
    buf = bytearray(); views, acc, ms, nodes = [], [], [], []
    def add(a, target, comp, typ, **kw):
        while len(buf) % 4: buf.append(0)
        views.append({'buffer': 0, 'byteOffset': len(buf), 'byteLength': a.nbytes, 'target': target}); buf.extend(a.tobytes())
        acc.append(dict({'bufferView': len(views) - 1, 'componentType': comp, 'count': len(a) if a.ndim > 1 else a.size, 'type': typ}, **kw)); return len(acc) - 1
    for m in meshes + extra:
        v = m['v'].astype('<f4'); a = {'POSITION': add(v, 34962, 5126, 'VEC3', min=[float(x) for x in v.min(0)], max=[float(x) for x in v.max(0)]), 'NORMAL': add(m['n'].astype('<f4'), 34962, 5126, 'VEC3')}
        # glTF menyimpan warna titik secara linear
        s = m['rel']; lin = np.where(s <= .04045, s / 12.92, ((s + .055) / 1.055) ** 2.4)
        a['COLOR_0'] = add(np.concatenate([np.round(lin * 65535), np.full((len(lin), 1), 65535)], 1).astype('<u2'), 34962, 5123, 'VEC4', normalized=True)
        big = len(v) > 65535
        i = add(m['f'].ravel().astype('<u4' if big else '<u2'), 34963, 5125 if big else 5123, 'SCALAR')
        ms.append({'name': m['id'], 'primitives': [{'attributes': a, 'indices': i}]}); nodes.append({'name': m['id'], 'mesh': len(ms) - 1})
    while len(buf) % 4: buf.append(0)
    js = json.dumps({'asset': {'version': '2.0', 'generator': 'pahat'}, 'scene': 0, 'scenes': [{'nodes': list(range(len(nodes)))}], 'nodes': nodes, 'meshes': ms, 'accessors': acc, 'bufferViews': views, 'buffers': [{'byteLength': len(buf)}]}, separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4)
    open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(buf)) + struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(buf), 0x004E4942) + buf)

def marker(name, at):
    s = .5; c = np.array([[x, y, z] for x in (-s, s) for y in (-s, s) for z in (-s, s)], 'f4'); q = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    vs, fs, ns = [], [], []
    for a in q:
        p = c[list(a)]; n = np.cross(p[1] - p[0], p[2] - p[0]); n /= np.linalg.norm(n); k = len(vs) * 4; vs.append(p); ns.append(np.repeat(n[None], 4, 0)); fs += [[k, k + 1, k + 2], [k, k + 2, k + 3]]
    v = np.concatenate(vs) + np.array(at, 'f4'); return {'id': name, 'v': v, 'f': np.array(fs), 'n': np.concatenate(ns), 'rel': np.ones((len(v), 3))}

LEAF = lambda q: q['b'] == 'bola' and sorted(q['s'])[0] < .62 * sorted(q['s'])[1]
near = lambda a, b, d=26: sum((x - y) ** 2 for x, y in zip(a, b)) < d * d

def ramp(t, stops):
    xs = [s[0] for s in stops]; return np.stack([np.interp(t, xs, [s[1][k] / 255 for s in stops]) for k in range(3)], 1)

# kulit bening: gradasi dari dalam, bukan warna rata
def bening(c, joint, v, ao):
    a = ((.34 + .66 * ao) if c.startswith('hantu') else (.55 + .45 * ao))[:, None]
    if c == 'hantu': return np.clip(ramp(v[:, 1] + .25 * noise(v, 1.1, 2), [(0, (90, 236, 214)), (2.2, (52, 196, 164)), (5, (58, 190, 156)), (7, (84, 210, 176))]) * a, 0, 1)
    if c == 'hantuMuda': return np.clip(np.array([158, 244, 214]) / 255 * a, 0, 1)
    if joint.startswith('tentakel'): # ujung tentakel menyala kuning
        out = np.hypot(v[:, 0], v[:, 2]); return np.clip(ramp(v[:, 1] - .25 * np.clip(out - 1.6, 0, 2), [(1.2, (255, 214, 50)), (1.7, (255, 196, 46)), (2.25, (226, 150, 190)), (2.7, (166, 132, 246)), (3.6, (104, 84, 226))]) * a, 0, 1)
    if joint == 'badan': return np.clip(ramp(v[:, 1], [(2.4, (108, 92, 232)), (4.4, (84, 60, 200))]) * a, 0, 1)
    col = ramp(v[:, 1] + .16 * noise(v, 1.6, 3), [(4.1, (120, 214, 255)), (4.8, (92, 176, 255)), (5.4, (120, 92, 236)), (6.4, (160, 74, 226)), (8.2, (190, 96, 240))])
    # inti listrik di dalam kubah, tampak menembus kulit di atas dahi, dengan urat petir di sekelilingnya
    d = v - np.array([0, 5.6, 0]); d /= np.linalg.norm(d, axis=1, keepdims=True) + 1e-6; pusat = np.array([.60, .80, 0]); pusat /= np.linalg.norm(pusat)
    s = np.arccos(np.clip(d @ pusat, -1, 1)); u = d[:, 2]; w = d @ np.array([-.80, .60, 0]); th = np.arctan2(u, w)
    inti = np.clip((.40 - s) / .07, 0, 1); halo = np.exp(-np.clip(s - .36, 0, 9) / .13) * .75
    urat = np.zeros(len(v))
    for i in range(9):
        arah = i * 2 * math.pi / 9 + .3 + .30 * np.sin(s * 17 + i * 2.1) + .16 * np.sin(s * 39 + i); beda = np.abs((th - arah + math.pi) % (2 * math.pi) - math.pi) * np.sin(np.clip(s, .01, 1.5))
        urat = np.maximum(urat, .35 * np.clip(1 - beda / .09, 0, 1) * (s > .3) * np.clip((.78 + .16 * math.sin(i * 5) - s) / .15, 0, 1))
    k = np.maximum(np.maximum(inti, halo), urat)[:, None]; api = ramp(s, [(0, (255, 236, 120)), (.3, (255, 196, 40)), (.42, (255, 150, 60)), (1, (255, 214, 90))])
    return np.clip((col * (1 - k) + api * k) * a, 0, 1)

# besi tua: cat merah yang mengelupas, karat jingga di tepi kelupasan, dan besi cokelat di baliknya
def berkarat(c, v, n, ao):
    besi = ramp(noise(v, 1.7, 3), [(-.7, (74, 58, 54)), (0, (106, 82, 72)), (.7, (134, 104, 88))])
    cat = np.array([178, 44, 44]) / 255 * (1 + .12 * noise(v, 2.9, 6))[:, None]
    m = noise(v, 1.25, 11) + .45 * noise(v, 3.6, 4); batas = {'karatMerah': -.12, 'karat': .52, 'karatTua': .6}[c]
    k = np.clip((m - batas) / .10, 0, 1)[:, None]; tepi = np.exp(-((m - batas) / .13) ** 2)[:, None]
    bintik = np.clip(noise(v, 5.5, 9) * 3 - 1.3, 0, 1)[:, None]
    col = besi * (1 - k) + cat * k; jingga = np.array([190, 100, 50]) / 255; col = col * (1 - .6 * tepi) + jingga * .6 * tepi; col = col * (1 - .5 * bintik) + jingga * .5 * bintik
    return np.clip(col * (.26 + .74 * ao)[:, None], 0, 1)

# punggung toska ke biru ke ungu di ekor, perut krem
def kulit_belut(joint, v, ao, jalur):
    a = (.4 + .6 * ao)[:, None]
    if not joint.startswith('ruas'): return np.clip(ramp(v[:, 1] + .2 * noise(v, 1.5, 2), [(1.3, (120, 214, 200)), (1.9, (30, 186, 190)), (3.4, (22, 134, 186))]) * a, 0, 1)
    P_ = np.array(jalur, 'f4'); d2 = ((v[:, None] - P_[None]) ** 2).sum(2); i = d2.argmin(1); T = np.gradient(P_, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True)
    up = np.stack([T[:, 1], -T[:, 0], 0 * T[:, 0]], 1); d = v - P_[i]; d -= (d * T[i]).sum(1, keepdims=True) * T[i]; d /= np.linalg.norm(d, axis=1, keepdims=True) + 1e-6
    h = (d * up[i]).sum(1); u = i / (len(P_) - 1)
    atas = ramp(u, [(0, (24, 158, 190)), (.3, (26, 122, 200)), (.6, (44, 78, 196)), (.85, (92, 58, 190)), (1, (140, 84, 190))]) * (1 + .14 * h + .10 * noise(v, 2.2, 3))[:, None]
    k = np.clip((-.42 - h) / .16, 0, 1)[:, None] * (1 - np.clip((u - .8) / .15, 0, 1))[:, None]; krem = np.array([242, 226, 176]) / 255 * (1 - .10 * (np.sin(u * 150) > .55))[:, None]
    return np.clip((atas * (1 - k) + krem * k) * a, 0, 1)

# cangkang kerang: garis tumbuh melingkar dari engsel, bibir krem, bagian dalam ungu ke toska
def kulit_kerang(joint, v, n, ao):
    d = v - np.array([-2.1, 1.8, 0]); r = np.linalg.norm(d, axis=1); atas = joint == 'atas'
    luar = ramp(r + .3 * noise(v, 1.2, 3), [(.5, (150, 108, 88)), (2.2, (206, 160, 136)), (3.6, (222, 180, 160)), (4.4, (252, 226, 176))]) * (1 - .10 * (np.sin(r * 11 + noise(v, 1.5, 2)) > .45))[:, None] * (1 + .08 * noise(v, 3, 5))[:, None]
    dalam = ramp(r, [(.8, (92, 30, 120)), (3, (142, 72, 190)), (4.2, (220, 170, 200))] if atas else [(.8, (120, 40, 140)), (2.8, (132, 84, 206)), (4, (72, 190, 220))])
    k = np.clip(((-n[:, 1] if atas else n[:, 1]) - .15) * 3, 0, 1)[:, None] * np.clip((4.75 - r) * 2.5, 0, 1)[:, None]
    return np.clip((luar * (1 - k) + dalam * k) * (.32 + .68 * ao)[:, None], 0, 1)

# kuda laut: punggung berwarna, perut krem berlapis pelat
def kulit_kuda(c, v, n, ao):
    jingga = c == 'kudaJingga'
    dasar = ramp(v[:, 1] + .4 * noise(v, 1.4, 2), [(1.4, (250, 150, 60)), (3, (232, 84, 50)), (6, (240, 104, 70))] if jingga else [(1.4, (70, 206, 184)), (3, (18, 150, 146)), (6.4, (28, 176, 164))])
    k = (np.clip((n[:, 0] - .42) * 6, 0, 1) * (v[:, 1] > 2.7) * (v[:, 1] < (5.25 if jingga else 5.7)))[:, None]; krem = np.array([250, 226, 182]) / 255
    alur = (1 - .26 * (np.sin(v[:, 1] * 13) > .72) * (v[:, 1] < 5.5))[:, None]
    return np.clip((dasar * (1 - k) + krem * k) * alur * (.36 + .64 * ao)[:, None], 0, 1)

# kulit gurita: ungu tua berbercak, sisi bawah kemerahan
def kulit_gurita(v, n, ao):
    col = ramp(noise(v, 1.0, 5) + .5 * noise(v, 3.0, 2), [(-.9, (58, 38, 88)), (0, (88, 56, 116)), (.9, (124, 80, 138))])
    k = np.clip(-n[:, 1] * 1.2 - .1, 0, 1)[:, None]; col = col * (1 - .75 * k) + np.array([168, 88, 122]) / 255 * .75 * k
    return np.clip(col * (.30 + .70 * ao)[:, None], 0, 1)

BARU = ('Hantu', 'Setrum', 'Kepiting', 'Belut', 'Gurita', 'Kerang', 'KudaLaut', 'Cumi', 'Sungut', 'Duri', 'Penyu', 'Obor', 'Magnet', 'Teritip', 'Mutiara') # dipahat paling akhir dengan benih sendiri supaya karakter lama tidak ikut berubah
def rig(kind, r, colors):
    piv = {j['name']: np.array(j['pivot']) for j in r['joints']}; scene = []; groups = {}
    for i, q in enumerate(r['parts']):
        c, mat = q['color'], q.get('material')
        p = {'p': q['pos'], 'r': euler(*q['rot']), 's': q['size'], 'b': q['shape'], 'c': colors[c], 'seed': float(rng.random()), 'y': DAGING, 'k': .25, 'o': .14}
        if c.startswith('karat') : p.update(y=KARAT, k=.03 if q['shape'] != 'bola' else .1, o=.1)
        elif c in ('sirip', 'mataKuning'): p.update(y=JELI, k=.12)
        elif c == 'besiTua': p.update(y=SPIRAL, k=0)
        elif c in ('tempurung', 'tempurungTepi'): p.update(y=BATU, k=.06, o=.2)
        elif c == 'pelampung': p.update(y=HALUS, k=.1)
        elif c == 'teritipUngu': p.update(y=HALUS, k=.1)
        elif c == 'mulutUngu': p.update(y=HALUS, k=.02)
        elif c == 'kerangMutiara': p.update(y=HALUS, k=.1)
        elif c == 'kayuMerah': p.update(y=KAYU, k=.04, o=.08)
        elif c == 'janggut': p.update(y=KAYU, k=.14)
        elif c in ('lobster', 'lobsterMuda'): p.update(k=.08)
        elif c in ('siripSungut', 'anemon'): p.update(y=JELI, k=.12)
        elif c == 'karangDuri': p.update(y=KARANG, k=.4)
        elif c == 'duriGading': p.update(y=DURI, k=.12)
        elif c == 'sponsJingga': p.update(y=TERITIP, k=.05)
        elif c == 'sungut': p.update(k=.3)
        elif c in ('siripJingga', 'siripToska', 'mantel', 'mutiara', 'lensa', 'lidah'): p.update(y=JELI, k=.2)
        elif c in ('kudaJingga', 'kudaToska'): p.update(y=SISIK, k=.28)
        elif c == 'kulitKerang': p.update(y=HALUS, k=.2)
        elif c in ('cumi', 'tudung'): p.update(y=JELI, k=.4)
        elif c in ('es', 'kristal'): p.update(y=ES if c == 'es' else JELI, k=.02, o=.05)
        elif c == 'salju': p.update(y=SALJU, k=.3)
        elif c == 'syal': p.update(y=KAIN, k=.06, o=.2)
        elif c == 'kerikil': p.update(y=MARMER, k=.05)
        elif c in ('belut', 'perutBelut'): p.update(y=SISIK, k=.35)
        elif c in ('gurita',): p.update(k=.5)
        elif mat == 'logam': p.update(y=LOGAM, k=.05, o=.1)
        elif mat == 'kayu' or c.startswith('kayu'): p.update(y=KAYU, k=.05 if min(q['size']) < .5 else .14, o=.2)
        elif c.startswith('batu'): p.update(y=BATU, k=.45, o=.3)
        elif c in ('jeli', 'jeliMuda'): p.update(y=JELI, k=.55)
        elif c in ('hantu', 'hantuMuda'): p.update(y=HANTU, k=.1 if q['joint'].startswith('tangan') else .45 if q['joint'].startswith('ekor') else .16)
        elif c in ('jas', 'jasTua', 'topi'): p.update(y=KAIN, k=.3)
        elif c.startswith('karang'): p.update(y=KARANG, k=.22)
        elif c == 'pasir': p.update(y=PASIR, k=.6)
        elif c == 'tali': p.update(y=TALI, k=.08)
        elif c == 'teritip': p.update(y=TERITIP, k=.05)
        elif c in ('kelp', 'kelpTua', 'kelpMuda', 'lumut', 'bara') and LEAF(p): p.update(y=DAUN, k=.03)
        elif c == 'lumut': p.update(y=KARANG, k=.3)
        elif c == 'retak': p.update(y=HALUS, k=.05)
        elif kind == 'Meriam' and q['joint'] == 'cangkang': p.update(y=SPIRAL, k=0)
        scene.append(p)
        if mat in ('neon', 'kaca') or c in ('hitam', 'putih'): continue
        groups.setdefault((q['joint'], mat or '', 'cangkang' if p['y'] == SPIRAL and kind == 'Meriam' else c), []).append(p)
    if kind == 'Kerang': # rusuk-rusuk dasar diganti dua lembar cangkang bergelombang
        scene = [q for q in scene if q['c'] != colors['kulitKerang']]
        for (joint, mat, c) in list(groups):
            if c != 'kulitKerang': continue
            q = {'p': [0, 3.6 if joint == 'atas' else 1.6, 0], 'r': np.eye(3), 's': [5.2, 4.4 if joint == 'atas' else 2.6, 9], 'b': 'kotak', 'c': colors[c], 'seed': .4, 'y': KERANG_ATAS if joint == 'atas' else KERANG_BAWAH, 'k': 0}
            groups[(joint, mat, c)] = [q]; scene.append(q)
    out = []
    for n, ((joint, mat, c), ps) in enumerate(groups.items()):
        if c == 'cangkang': ps = [{'p': [-1.5, 2.75, 0], 'r': np.eye(3), 's': [4.5, 4.3, 4.5], 'b': 'bola', 'c': [255, 255, 255], 'seed': .3, 'y': SPIRAL, 'k': 0}]
        m = sculpt(ps, scene, .12 if c == 'pasir' else .06 if kind in ('Hantu', 'Setrum', 'Belut', 'KudaLaut') and (joint in ('kepala', 'kepala1', 'kepala2', 'kubah', 'alis', 'rahang') or joint.startswith('tangan')) else .085, .5 if ps[0]['y'] == DAUN else .30, 1.1, 16000 if c in ('jeli', 'jas') and joint in ('kubah', 'badan') else 14000 if kind == 'Kerang' and joint == 'atas' else 5000 if kind == 'KudaLaut' else 14000 if kind == 'Kepiting' and joint == 'badan' or kind == 'Gurita' and joint == 'kepala' else 3200 if kind == 'Gurita' else 9000)
        if m is None: continue
        v, f, nn, ao, who = m; col = tint(v, nn, ao, who, ps)
        if c == 'cangkang':
            x, y = (v[:, 0] + 1.5) / 2.25, (v[:, 1] - 2.75) / 2.15; rr = np.hypot(x, y) + 1e-4; t = np.log(rr / .05) / .42 - (np.arctan2(y, x) + math.pi) / (2 * math.pi)
            side = np.clip((np.abs(v[:, 2]) / 2.25 - .16) * 5, 0, 1); s = .5 + .5 * np.sin(2 * math.pi * (t * side + (1 - side) * v[:, 2] * .62)); s = np.clip((s - .5) * 5 + .5, 0, 1)[:, None]
            shell = np.array([250, 226, 196]) / 255 * (1 - s) + np.array([232, 132, 88]) / 255 * s
            col = shell * (.35 + .65 * ao[:, None]) * (1 + .06 * noise(v, 2.2, 1))[:, None]
        if c in ('jeli', 'hantu', 'hantuMuda'): col = bening(c, joint, v, ao)
        if c in ('jas', 'topi'): # kain lapuk: bercak pudar dan noda garam
            col *= (1 - .22 * np.clip(noise(v, 2.3, 4) * 3 - .5, 0, 1))[:, None]; col += (np.array([.10, .10, .09]) * np.clip(noise(v, 3.7, 8) * 3 - 1.2, 0, 1)[:, None])
        if c.startswith('karat'): col = berkarat(c, v, nn, ao)
        if c == 'belut': col = kulit_belut(joint, v, ao, [q['pos'] for q in r['parts'] if q['color'] == 'belut' and q['joint'].startswith('ruas')])
        if c == 'kulitKerang': col = kulit_kerang(joint, v, nn, ao)
        if c.startswith('kuda'): col = kulit_kuda(c, v, nn, ao)
        if c in ('siripJingga', 'siripToska'): col = np.clip(ramp(np.clip((v[:, 0] + 1.6) / 1.6, 0, 1), [(0, (255, 214, 92)), (1, (244, 112, 50))] if c == 'siripJingga' else [(0, (186, 246, 212)), (1, (44, 180, 168))]) * (.5 + .5 * ao)[:, None], 0, 1)
        if c in ('cumi', 'tudung'): # embun beku menumpuk di sisi atas
            k = np.clip((nn[:, 1] - (.62 if c == 'cumi' else .45) + .5 * noise(v, 2.6, 4)) * 2.2, 0, 1)[:, None] * (.55 if c == 'cumi' else .8); dasar = np.array(colors[c]) / 255 * (1 + .10 * noise(v, 1.3, 6))[:, None]
            col = np.clip((dasar * (1 - k) + np.array([.90, .95, 1.]) * k) * (.40 + .60 * ao)[:, None], 0, 1)
        if c == 'syal':
            strip = (np.sin(np.arctan2(v[:, 2], v[:, 0]) * 8 + (v[:, 1] < 2.35) * v[:, 1] * 9) > 0)[:, None]
            col = np.where(strip, np.array([[196, 40, 56]]), np.array([[244, 222, 208]])) / 255 * (.4 + .6 * ao)[:, None]
        if c == 'sungut': # punggung nila gelap, wajah ungu, rahang krem
            d = ramp(v[:, 0] + .35 * noise(v, 1.5, 2), [(-1.6, (40, 36, 84)), (.1, (70, 50, 118)), (1.4, (132, 84, 160))]); k = np.clip((2.75 - v[:, 1] + .2 * noise(v, 2, 7)) * 1.6, 0, 1)[:, None] * np.clip((v[:, 0] + .6) * 1.1, 0, 1)[:, None]
            col = np.clip((d * (1 - k) + np.array([222, 176, 128]) / 255 * k) * (.36 + .64 * ao)[:, None] * (1 + .10 * noise(v, 4, 3))[:, None], 0, 1)
        if c == 'siripSungut': col = np.clip(ramp(np.linalg.norm((v - np.array([-.3, 3.3, 0])) * np.array([.9, 1, 1]), axis=1), [(1.7, (92, 56, 136)), (2.7, (168, 96, 160)), (3.6, (255, 172, 92))]) * (.5 + .5 * ao)[:, None], 0, 1)
        if c == 'duriGading': col = np.clip(ramp(v[:, 1] + .5 * np.hypot(v[:, 0], v[:, 2]) * .3, [(1.0, (206, 48, 80)), (1.7, (236, 150, 124)), (2.2, (252, 230, 196))]) * (.4 + .6 * ao)[:, None], 0, 1)
        if c == 'karangDuri': col = np.clip(np.array([[206, 46, 92]]) / 255 * (1 + .28 * noise(v, 1.6, 4))[:, None] * (.30 + .70 * ao)[:, None] + np.array([[.10, .05, 0]]) * np.clip(np.hypot(v[:, 0], v[:, 2]) - 2.4, 0, 1)[:, None], 0, 1)
        if c == 'besiTua': col = np.clip(ramp(noise(v, 1.8, 3), [(-.7, (66, 60, 66)), (.2, (98, 90, 94)), (.8, (150, 96, 62))]) * (.24 + .76 * ao)[:, None], 0, 1)
        if c == 'pelampung': # belang merah dan krem, cat mengelupas, dasar berkarat
            y = v[:, 1]; krem = (np.clip((y - 1.95) * 12, 0, 1) * np.clip((2.85 - y) * 12, 0, 1))[:, None]
            d = np.array([[206, 46, 44]]) * (1 - krem) + np.array([[240, 216, 178]]) * krem
            m = noise(v, 2.1, 11) + .5 * noise(v, 5.2, 4); k = np.clip((m - .72) * 7, 0, 1)[:, None] * .75; b_ = np.clip((1.05 - y) * 5, 0, 1)[:, None]
            d = d * (1 - k) + np.array([[176, 104, 60]]) * k; d = d * (1 - b_) + ramp(noise(v, 2, 3), [(-.7, (84, 54, 44)), (.7, (150, 92, 58))]) * 255 * b_
            col = np.clip(d / 255 * (.36 + .64 * ao)[:, None], 0, 1)
        if c == 'teritipUngu': # krem di pangkal, lila ke arah bibir, bergaris tegak
            col = np.clip(ramp(v[:, 1] - piv[joint][1] + .18 * noise(v, 5, 2), [(-.9, (226, 204, 170)), (0, (226, 206, 186)), (.55, (178, 140, 214)), (1.05, (206, 172, 224)), (1.5, (246, 226, 196))]) * (.34 + .66 * ao)[:, None], 0, 1)
        if c == 'kerangMutiara': # kilau pelangi: krem, merah muda, lila, lalu toska
            r_ = np.linalg.norm(v - piv[joint], axis=1); d = ramp(r_ + .28 * noise(v, 1.7, 3), [(.3, (250, 216, 186)), (1.1, (248, 200, 196)), (1.6, (238, 160, 214)), (2.05, (150, 224, 230)), (2.4, (206, 164, 240)), (2.9, (250, 206, 200)), (3.2, (252, 224, 196))])
            col = np.clip(d * (.30 + .70 * ao)[:, None], 0, 1)
        if c == 'penyu': # sisik hijau zaitun dengan sela krem
            k = np.clip((sel(v, 1.75) - .10) * 9, 0, 1)[:, None] * np.clip((nn[:, 1] + .75) * 1.6, .25, 1)[:, None]
            col = np.clip((np.array([[222, 194, 122]]) * (1 - k) + np.array([[92, 116, 62]]) * k) / 255 * (.36 + .64 * ao)[:, None], 0, 1)
        if c == 'tempurung': # lempeng besar dengan alur gelap
            g = np.clip((sel(v * [1, .6, 1], .62) - .03) * 9, 0, 1)[:, None]
            col = np.clip(ramp(noise(v, 1.1, 2), [(-.8, (104, 80, 78)), (0, (140, 108, 94)), (.8, (172, 136, 100))]) * (.28 + .72 * ao)[:, None] * (.35 + .65 * g), 0, 1)
        if c in ('lobster', 'lobsterMuda'): # sela pelat menyala seperti bara
            d = ramp(noise(v, 1.5, 4), [(-.8, (112, 18, 40)), (0, (170, 30, 40)), (.8, (206, 48, 40))]) if c == 'lobster' else ramp(-v[:, 0] if joint == 'ekor' else noise(v, 1.4, 2), [(3.2, (196, 44, 36)), (4.4, (255, 176, 48))] if joint == 'ekor' else [(-.8, (224, 84, 44)), (.8, (250, 150, 84))])
            k = np.clip((.30 - ao) * 5, 0, 1)[:, None]; col = np.clip(d * (.62 + .38 * ao)[:, None] * (1 - k) + np.array([[1., .52, .10]]) * k * .95, 0, 1)
        if c == 'siput':
            b_ = np.clip((noise(v, 3.4, 6) - .52) * 9, 0, 1)[:, None] * .5; col = np.clip((np.array([[196, 150, 222]]) * (1 - b_) + np.array([[118, 78, 160]]) * b_) / 255 * (.42 + .58 * ao)[:, None], 0, 1)
        if c == 'gurita': col = kulit_gurita(v, nn, ao)
        if c == 'sirip': col = np.clip(ramp(noise(v, 2.4, 5), [(-.6, (255, 150, 20)), (.1, (255, 196, 36)), (.7, (255, 232, 110))]) * (.5 + .5 * ao)[:, None], 0, 1)
        if c in ('toska',): # buntal: punggung berbintik
            col *= (1 - .28 * np.clip(noise(v, 2.6, 2) * 3 - .6, 0, 1))[:, None]
        if c in ('oranye', 'merah'): col *= (1 + .16 * np.clip(noise(v, 4.5, 3) * 3 - 1, 0, 1))[:, None]
        out.append(finish(f'{kind}_{n}', (v, f, nn), np.clip(col, 0, 1), {'mat': mat, 'tr': 0, 'grp': '', 'joint': joint, 'sty': ps[0]['y']}))
    return out

MAT = {'Wood': KAYU, 'WoodPlanks': PAPAN, 'Slate': BATU, 'Metal': LOGAM, 'CorrodedMetal': LOGAM, 'Sandstone': PASIR, 'Sand': PASIR, 'Brick': BATA, 'Snow': SALJU, 'Ice': ES, 'Marble': MARMER, 'Fabric': KAIN, 'Glass': KAYU, 'Cobblestone': TIKAR}
TOP = {'Beku': ((240, 246, 255), .62, 1), 'Teras': ((92, 122, 58), .98, 0), 'Gua': ((70, 104, 84), .99, 0), 'Dermaga': ((92, 122, 58), .99, 0), 'Kota': ((214, 196, 150), .82, 0)}
ROUND = {KAYU: .16, PAPAN: .08, BATU: .5, LOGAM: .07, BATA: .1, SALJU: .35, ES: .12, MARMER: .16, KAIN: .1, PASIR: .8}

def style(q, here):
    y = MAT.get(q['m'], DAGING); s = sorted(q['s']); c = q['c']; q['seed'] = float(rng.random()); q['k'] = .12
    if q['m'] == 'SmoothPlastic':
        green = c[1] > c[0] + 14 and c[1] > c[2]
        if near(c, (190, 148, 84), 12) and q['b'] == 'tabung': y = TALI
        elif near(c, (232, 222, 200), 8): y = TERITIP
        elif q['g'] == 'm': y = BATA if q['s'][1] > 3 else LOGAM
        elif LEAF(q) and (green or near(c, (240, 120, 60))): y = DAUN if s[2] > 2.2 * s[1] else CANGKANG
        elif c[0] > c[1] and s[2] < 9 and here in ('Kota', 'Beku', 'Gua') and not near(c, (190, 62, 52), 20) and not near(c, (242, 230, 206), 20) and not near(c, (196, 112, 74), 30): y = KARANG
    if y == KARANG: q['k'] = .35
    if q['g'] == 'p': y = {'Slate': MARMER, 'Sandstone': MARMER}.get(q['m'], y); q['s'] = [x * k for x, k in zip(q['s'], (.985, 1.02, .985))]
    if y == PAPAN and s[0] > 1.7 and q['g'] != 'p' and s[2] < 5: y = KAYU
    if y in (BATU, SALJU, PASIR): q['k'] = .5
    if y == BATU and s[2] > 40 and q['p'][1] < 5: y = MARMER; q['k'] = .3
    if y == PASIR and s[2] > 40: q['k'] = 4
    q['y'] = y; q['o'] = .2 if q['g'] == 'p' else ROUND.get(y, .14)

def world(name, parts):
    glass = [q for q in parts if q['m'] == 'Glass' and .1 < q['t'] < .15]; parts = [q for q in parts if not (q['m'] == 'Glass' and .1 < q['t'] < .15)]
    for q in parts: style(q, name)
    groups = {}
    def reach(p): return max(abs(p[0] - 32) - 42, abs(p[2]) - 26, p[1] - 24, 0)
    for q in parts:
        d = reach(q['p']) - max(q['s']) * .25; lod = 0 if d < 14 else 1 if d < 38 else 2 if d < 80 else 3; g = (34, 44, 70, 110)[lod]
        big = max(q['s']) > 60
        key = [q['g'], q['m'], q['y'], lod] + ([-9, -9] if q['g'] or big else [math.floor(q['p'][0] / g), math.floor(q['p'][2] / g)])
        for c in groups:
            if list(c[:6]) == key and near(c[6], q['c'], 22 if q['g'] == 'p' else 46): groups[c].append(q); break
        else: groups[tuple(key) + (tuple(q['c']),)] = [q]
    out = []; k = 0
    for key, ps in groups.items():
        cell = (.2, .3, .6, 1.3)[key[3]]
        thin = min(sorted(q['s'])[1] for q in ps)
        if key[3] < 2 and thin < .8: cell = max(min(cell, thin * .42), .11)
        if key[0] == 'p': cell = .17
        ext = np.ptp(np.array([q['p'] for q in ps]), axis=0) + max(max(q['s']) for q in ps)
        while np.prod(ext / cell) > 3.2e7: cell *= 1.15
        lo = np.min([q['p'] for q in ps], 0) - 30; hi = np.max([q['p'] for q in ps], 0) + 30
        scene = [q for q in parts if all(lo[i] < q['p'][i] < hi[i] for i in range(3)) or max(q['s']) > 40]
        ratio = {BATU: .16, KAYU: .16, PAPAN: .16, SALJU: .10, PASIR: .05, LOGAM: .14, ES: .16, MARMER: .10, KARANG: .22, DAUN: .20, BATA: .22}.get(key[2], .16)
        if key[0] == 'p': ratio = .055
        if name == 'Gua' and key[3] > 0: ratio *= .55
        m = sculpt(ps, scene, cell, ratio, (2.2, 3, 5, 8)[key[3]])
        if m is None: continue
        v, f, n, ao, who = m; col = tint(v, n, ao, who, ps, None if key[0] == 'p' or key[2] == PASIR else TOP.get(name))
        out.append(finish(f'{name}_{k}', (v, f, n), col, {'mat': key[1], 'tr': 0, 'grp': key[0], 'sty': key[2]})); k += 1
    seen = {}; glass = [q for i in range(0, len(glass) - 2, 3) for q in glass[i:i + 3]]
    for i in range(0, len(glass) - 2, 3): seen.setdefault((tuple(glass[i]['c']), glass[i]['p'][0] // 90, glass[i]['p'][2] // 90), []).extend(glass[i:i + 3])
    for ps in seen.values():
        m, col = crystal(ps); out.append(finish(f'{name}_{k}', m, col, {'mat': 'Glass', 'tr': .1, 'grp': '', 'sty': 99})); k += 1
    return out

def main():
    src = json.load(open(sys.argv[1])); dst = sys.argv[2]; only = sys.argv[3:]; os.makedirs(dst, exist_ok=True)
    lua_path = dst + '/pasang.json'; data = json.load(open(lua_path)) if os.path.exists(lua_path) else {}
    def save(name, ms, marks):
        glb(f'{dst}/{name}.glb', ms, [marker('KAL_O', (0, 0, 0)), marker('KAL_X', (marks, 0, 0)), marker('KAL_Y', (0, marks, 0)), marker('KAL_Z', (0, 0, marks))])
        data[name] = [[m['id'], m.get('joint', ''), m['mat'], m['tr'], m['grp']] + [round(float(x) * 255) for x in m['base']] + [round(float(x), 3) for x in (m['lo'] + m['hi']) / 2] + [m['sty']] for m in ms]
        print(name, len(ms), 'mesh', sum(len(m['f']) for m in ms), 'segitiga, terbesar', max(len(m['f']) for m in ms), f"{os.path.getsize(f'{dst}/{name}.glb') / 1e6:.1f} MB glb", flush=True)
    if not only or 'karakter' in only:
        ms = []
        for kind in sorted(set(src['rigs']) - set(BARU)): r = rig(kind, src['rigs'][kind], src['colors']); print(' ', kind, len(r), sum(len(m['f']) for m in r)); ms += r
        for kind in sorted(src['statis']):
            ps = src['statis'][kind]; g = {}
            for q in ps: style(q, ''); g.setdefault((q['m'], tuple(q['c'])), []).append(q)
            for n, ((mat, _), l) in enumerate(g.items()):
                v, f, nn, ao, who = sculpt(l, ps, .1, .28, 1.2, 6000); ms.append(finish(f'{kind}_{n}', (v, f, nn), tint(v, nn, ao, who, l), {'mat': mat, 'tr': 0, 'grp': '', 'joint': '', 'sty': l[0]['y']}))
        global rng
        for kind in BARU:
            rng = np.random.default_rng(len(kind)); r = rig(kind, src['rigs'][kind], src['colors']); print(' ', kind, len(r), sum(len(m['f']) for m in r)); ms += r
        save('karakter', ms, 20)
    for name in src['maps']:
        if not only or name in only: save(name, world(name, src['maps'][name]), 200)
    json.dump(data, open(lua_path, 'w'), separators=(',', ':'))
    num = lambda x: f'{x:.3f}'.rstrip('0').rstrip('.')
    with open(HERE + '/../../src/shared/MeshData.luau', 'w') as o:
        o.write('-- Daftar pasang mesh, dibuat oleh alat/pahat/bikin.py; jangan diubah manual.\nreturn {\n')
        for name in data: o.write(f'{name} = [[\n' + '\n'.join('|'.join([m[0], m[1], m[2], num(m[3]), m[4], ','.join(map(str, m[5:8])), ','.join(map(num, m[8:11])), str(m[11])]) for m in data[name]) + '\n]],\n')
        o.write('}\n')
main()
