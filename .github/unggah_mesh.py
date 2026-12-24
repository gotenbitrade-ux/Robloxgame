"""Mengunggah mesh/*.glb yang berubah ke Roblox lewat Open Cloud dan mencatat nomornya di src/shared/MeshId.luau.
Tidak pernah menggagalkan publish: bila ada masalah, game memakai bentuk dasar atau mesh lama."""
import glob, hashlib, json, os, re, subprocess, sys, time

KEY, PLACE = os.environ.get('ROBLOX_API_KEY', ''), os.environ.get('ROBLOX_PLACE_ID', '')
LOG, OUT = 'mesh/unggahan.json', 'src/shared/MeshId.luau'
warn = lambda t: print('::warning::' + t)

def call(*args, key=True):
    head = ['-H', 'x-api-key: ' + KEY] if key else []
    r = subprocess.run(['curl', '-sS', '--max-time', '180', '-w', '\n%{http_code}', *head, *args], capture_output=True, text=True)
    body, _, code = r.stdout.rpartition('\n')
    if not code.startswith('2'):
        raise RuntimeError(f'Roblox menjawab {code or "tidak ada"}: {body[:300] or r.stderr[:200]}')
    return json.loads(body)

def creator():
    if os.environ.get('ROBLOX_USER_ID'):
        return {'userId': os.environ['ROBLOX_USER_ID']}
    uni = call(f'https://apis.roblox.com/universes/v1/places/{PLACE}/universe', key=False)['universeId']
    c = call(f'https://games.roblox.com/v1/games?universeIds={uni}', key=False)['data'][0]['creator']
    return {'groupId' if c['type'] == 'Group' else 'userId': str(c['id'])}

def upload(path, name, who):
    req = {'assetType': 'Model', 'displayName': f'Mercusuar mesh {name}', 'description': 'Mesh game Mercusuar Terakhir', 'creationContext': {'creator': who}}
    op = call('-X', 'POST', 'https://apis.roblox.com/assets/v1/assets', '-F', 'request=' + json.dumps(req), '-F', f'fileContent=@{path};type=model/gltf-binary')
    for _ in range(80):
        if op.get('done'):
            if op.get('error') or not op.get('response'): raise RuntimeError(json.dumps(op)[:300])
            return int(op['response']['assetId'])
        time.sleep(3); op = call('https://apis.roblox.com/assets/v1/' + op['path'])
    raise RuntimeError('belum selesai diproses setelah 4 menit')

def main():
    done = json.load(open(LOG)) if os.path.exists(LOG) else {}
    files = {os.path.basename(p)[:-4]: p for p in sorted(glob.glob('mesh/*.glb'))}
    want = {n: hashlib.sha256(open(p, 'rb').read()).hexdigest() for n, p in files.items()}
    todo = [n for n in files if done.get(n, {}).get('sha') != want[n]]
    if todo and not (KEY and PLACE.isdigit()):
        warn('Mesh belum diunggah: ROBLOX_API_KEY atau ROBLOX_PLACE_ID belum diisi.'); todo = []
    if todo:
        try:
            who = creator()
            for n in todo:
                done[n] = {'sha': want[n], 'id': upload(files[n], n, who)}
                print('terunggah', n, done[n]['id'], flush=True)
        except Exception as e:
            warn(f'Unggah mesh berhenti: {e}. Pastikan API key punya izin Assets (Read dan Write). Game tetap terbit dengan bentuk dasar.')
    # hanya nomor yang cocok dengan berkas sekarang yang boleh dipakai
    ids = {n: done[n]['id'] for n in files if done.get(n, {}).get('sha') == want[n]}
    json.dump(done, open(LOG, 'w'), indent=1, sort_keys=True)
    text = open(OUT).read().split('return')[0] + 'return {\n' + ''.join(f'\t{n} = {i},\n' for n, i in sorted(ids.items())) + '} :: { [string]: number }\n'
    open(OUT, 'w').write(text); print('mesh siap:', ', '.join(ids) or 'belum ada')
main()
