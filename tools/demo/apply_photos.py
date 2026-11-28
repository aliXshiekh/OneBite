"""Swap generated product art for real food photos (TheMealDB / TheCocktailDB test images).
  python tools/demo/apply_photos.py sheet    -> contact sheet to eyeball the matches
  python tools/demo/apply_photos.py apply    -> uploads photos to Cloudinary and rewrites assets/demo/demo.json
"""
import json, os, sys, subprocess, urllib.request, hashlib
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(__file__))
from photo_map import M, PER_RESTAURANT
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
TMP = os.environ.get('DEMO_TMP', os.path.join(ROOT, 'build', 'demo_img'))
os.makedirs(TMP, exist_ok=True)
pool = json.load(open(os.path.join(os.path.dirname(__file__), 'cache', 'pool.json'), encoding='utf8'))
URL = {**pool['meals'], **pool['drinks']}
KEYS = ['burgerlab', 'desidera', 'sweetspot']
CLOUD, PRESET = 'du2kfmufk', 'profile_pictures'


def src_for(rkey, name):
    k = PER_RESTAURANT.get(rkey, {}).get(name) or M.get(name)
    return k


def fetch(key):
    p = os.path.join(TMP, 'ph_' + hashlib.md5(key.encode()).hexdigest()[:12] + '.jpg')
    if not os.path.exists(p):
        req = urllib.request.Request(URL[key], headers={'User-Agent': 'Mozilla/5.0'})
        open(p, 'wb').write(urllib.request.urlopen(req, timeout=40).read())
    return p


def upload(path, pid):
    out = subprocess.run(['curl', '-s', '-m', '90', f'https://api.cloudinary.com/v1_1/{CLOUD}/image/upload',
                          '--form-string', f'upload_preset={PRESET}', '--form-string', f'public_id={pid}',
                          '-F', f'file=@{path}'], capture_output=True, text=True).stdout
    return json.loads(out)['secure_url']


def main(mode):
    demo = json.load(open(os.path.join(ROOT, 'assets', 'demo', 'demo.json'), encoding='utf8'))
    missing, used = [], {}
    for ri, r in enumerate(demo):
        for ci, c in enumerate(r['cats']):
            for ii, it in enumerate(c['items']):
                k = src_for(KEYS[ri], it['name'])
                if not k: missing.append(it['name']); continue
                assert k in URL, f'unknown pool key {k!r} for {it["name"]}'
                used.setdefault(k, []).append(it['name'])
    print('mapped', sum(len(v) for v in used.values()), 'missing', missing)
    if mode == 'sheet':
        keys = sorted(used); cols = 8; W = 200
        sheet = Image.new('RGB', (cols * W, ((len(keys) + cols - 1) // cols) * (W + 30)), 'white')
        d = ImageDraw.Draw(sheet)
        for n, k in enumerate(keys):
            try:
                im = Image.open(fetch(k)).convert('RGB').resize((W - 6, W - 6))
            except Exception as e:
                print('fail', k, e); continue
            x, y = (n % cols) * W, (n // cols) * (W + 30)
            sheet.paste(im, (x + 3, y)); d.text((x + 4, y + W - 4), (used[k][0] + ' <- ' + k)[:34], fill='black')
        out = os.path.join(TMP, 'sheet.jpg'); sheet.save(out, quality=80); print(out, len(keys))
        return
    cache_file = os.path.join(TMP, 'photo_urls.json')
    cache = json.load(open(cache_file)) if os.path.exists(cache_file) else {}
    for ri, r in enumerate(demo):
        for ci, c in enumerate(r['cats']):
            for ii, it in enumerate(c['items']):
                k = src_for(KEYS[ri], it['name'])
                if not k: continue
                pid = f'niwala_photo_{KEYS[ri]}_c{ci}_i{ii}'
                if pid not in cache:
                    p = fetch(k)
                    im = Image.open(p).convert('RGB'); im.save(p, quality=90)
                    cache[pid] = upload(p, pid); json.dump(cache, open(cache_file, 'w'))
                it['imageUrl'] = cache[pid]
            # category cover = first item's photo when available
        first = [it for it in c['items'] if 'niwala_photo' in it['imageUrl']]
        for c in r['cats']:
            ph = [it['imageUrl'] for it in c['items'] if 'niwala_photo' in it['imageUrl']]
            if ph: c['imageUrl'] = ph[0]
    json.dump(demo, open(os.path.join(ROOT, 'assets', 'demo', 'demo.json'), 'w', encoding='utf8'), ensure_ascii=False, indent=1)
    print('demo.json updated')


main(sys.argv[1])
