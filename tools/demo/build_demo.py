"""Builds demo images, uploads them to Cloudinary (unsigned preset) and writes
assets/demo/demo.json, which the super-admin 'Add demo restaurants' button loads.
Run once:  python tools/demo/build_demo.py
"""
import json, os, subprocess, sys, colorsys, random, hashlib
from PIL import Image, ImageDraw, ImageFont, ImageFilter
sys.path.insert(0, os.path.dirname(__file__))
from data import RESTAURANTS

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
TMP = os.path.join(os.environ.get('DEMO_TMP', ROOT), 'build', 'demo_img')
os.makedirs(TMP, exist_ok=True)
CLOUD, PRESET = 'du2kfmufk', 'profile_pictures'
EMOJI = ImageFont.truetype(r'C:\Windows\Fonts\seguiemj.ttf', 109)
KW = [('burger','🍔'),('pizza','🍕'),('fries','🍟'),('nugget','🍗'),('wing','🍗'),('chicken','🍗'),('wrap','🌯'),('roll','🌯'),('shawarma','🌯'),
 ('sandwich','🥪'),('panini','🥪'),('onion','🧅'),('coleslaw','🥗'),('salad','🥗'),('garlic bread','🥖'),('mozzarella','🧀'),('water','💧'),('lemon','🍋'),
 ('tea','🍵'),('chai','🍵'),('coke','🥤'),('sprite','🥤'),('fanta','🥤'),('shake','🥤'),('kabab','🍢'),('tikka','🍢'),('boti','🍢'),('chops','🥩'),
 ('fish','🐟'),('biryani','🍛'),('pulao','🍛'),('rice','🍚'),('naan','🫓'),('roti','🫓'),('paratha','🫓'),('chapati','🫓'),('kulcha','🫓'),
 ('karahi','🍲'),('handi','🍲'),('nihari','🍲'),('haleem','🍲'),('korma','🍲'),('gosht','🍲'),('daal','🍲'),('paneer','🍲'),('kheer','🍮'),('jamun','🍡'),
 ('halwa','🍮'),('kulfi','🍨'),('falooda','🍧'),('lassi','🥛'),('rooh','🍹'),('coffee','☕'),('espresso','☕'),('americano','☕'),('latte','☕'),
 ('cappuccino','☕'),('mocha','☕'),('macchiato','☕'),('flat white','☕'),('brew','🧊'),('affogato','🍨'),('smoothie','🍓'),('berry','🫐'),('mango','🥭'),
 ('banana','🍌'),('cake','🍰'),('cheesecake','🍰'),('tiramisu','🍰'),('brownie','🍫'),('cinnamon','🥐'),('croissant','🥐'),('donut','🍩'),
 ('macaron','🍪'),('muffin','🧁'),('pancake','🥞'),('waffle','🧇'),('toast','🍞'),('omelette','🍳'),('eggs','🍳'),('granola','🥣'),('puri','🫓'),
 ('platter','🍽️'),('pasta','🍝'),('penne','🍝'),('mac','🧀'),('lasagna','🍝'),('soup','🍜'),('detox','🥬'),('peanut','🥜'),('cookies','🍪')]


def emoji_for(name, default):
    n = name.lower()
    for k, e in KW:
        if k in n:
            return e
    return default


def hexrgb(v):
    return ((v >> 16) & 255, (v >> 8) & 255, v & 255)


def shade(rgb, dh=0.0, l=1.0, s=1.0):
    h, li, sa = colorsys.rgb_to_hls(*[x / 255 for x in rgb])
    h = (h + dh) % 1
    li = max(0, min(1, li * l))
    sa = max(0, min(1, sa * s))
    return tuple(int(x * 255) for x in colorsys.hls_to_rgb(h, li, sa))


def gradient(w, h, c1, c2):
    img = Image.new('RGB', (w, h))
    px = img.load()
    for y in range(h):
        for x in range(w):
            t = (x / w * 0.4 + y / h * 0.6)
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    return img


def draw_emoji(base, ch, cx, cy, size, rot=0):
    layer = Image.new('RGBA', (160, 160), (0, 0, 0, 0))
    ImageDraw.Draw(layer).text((80, 80), ch, font=EMOJI, embedded_color=True, anchor='mm')
    layer = layer.crop(layer.getbbox() or (0, 0, 160, 160))
    r = size / max(layer.size)
    layer = layer.resize((max(1, int(layer.width * r)), max(1, int(layer.height * r))), Image.LANCZOS)
    if rot:
        layer = layer.rotate(rot, expand=True, resample=Image.BICUBIC)
    sh = Image.new('RGBA', base.size, (0, 0, 0, 0))
    sh.paste((0, 0, 0, 90), (int(cx - layer.width / 2), int(cy - layer.height / 2 + size * 0.05)), layer.split()[3])
    base.alpha_composite(sh.filter(ImageFilter.GaussianBlur(size * 0.04)))
    base.alpha_composite(layer, (int(cx - layer.width / 2), int(cy - layer.height / 2)))


def product_image(path, brand, ch, seed):
    rnd = random.Random(seed)
    W, H = 800, 600
    c1 = shade(brand, dh=rnd.uniform(-0.04, 0.04), l=1.15, s=0.9)
    c2 = shade(brand, dh=rnd.uniform(-0.06, 0.06), l=0.62)
    img = gradient(W, H, c1, c2).convert('RGBA')
    ov = Image.new('RGBA', img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for _ in range(14):
        r = rnd.randint(30, 110)
        x = rnd.randint(0, W)
        y = rnd.randint(0, H)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, rnd.randint(10, 28)))
    img.alpha_composite(ov)
    plate = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    pd = ImageDraw.Draw(plate)
    pd.ellipse([150, 70, 650, 570], fill=(255, 255, 255, 235))
    pd.ellipse([190, 110, 610, 530], fill=(250, 246, 240, 255))
    img.alpha_composite(plate.filter(ImageFilter.GaussianBlur(1.2)))
    draw_emoji(img, ch, 400, 300, 330, rot=rnd.choice([-8, -4, 0, 4, 8]))
    img.convert('RGB').save(path, quality=88, optimize=True)


def banner(path, brand, sec, chars, name):
    W, H = 1600, 640
    img = gradient(W, H, shade(brand, l=1.1), shade(brand, dh=0.03, l=0.55)).convert('RGBA')
    ov = Image.new('RGBA', img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    rnd = random.Random(name)
    for _ in range(26):
        r = rnd.randint(40, 190)
        x = rnd.randint(0, W)
        y = rnd.randint(0, H)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, rnd.randint(8, 24)))
    d.ellipse([W * 0.55, -H * 0.3, W * 1.15, H * 1.2], fill=sec + (70,))
    img.alpha_composite(ov)
    pos = [(1000, 330, 330, -8), (1290, 210, 210, 10), (1250, 470, 230, -6), (760, 470, 190, 8), (1480, 380, 160, 0)]
    for (x, y, s, rot), ch in zip(pos, chars * 2):
        draw_emoji(img, ch, x, y, s, rot)
    img.convert('RGB').save(path, quality=90, optimize=True)


def logo(path, brand, ch):
    S = 512
    img = gradient(S, S, shade(brand, l=1.15), shade(brand, dh=0.03, l=0.6)).convert('RGBA')
    draw_emoji(img, ch, S / 2, S / 2, 300)
    img.convert('RGB').save(path, quality=92, optimize=True)


def upload(path, public_id):
    out = subprocess.run(['curl', '-s', '-m', '60', f'https://api.cloudinary.com/v1_1/{CLOUD}/image/upload',
                          '--form-string', f'upload_preset={PRESET}', '--form-string', f'public_id={public_id}',
                          '-F', f'file=@{path}'], capture_output=True, text=True).stdout
    try:
        return json.loads(out)['secure_url']
    except Exception:
        raise SystemExit(f'upload failed for {public_id}: {out[:300]}')


def main():
    cache_file = os.path.join(TMP, 'urls.json')
    cache = json.load(open(cache_file)) if os.path.exists(cache_file) else {}

    def up(key, path):
        if key not in cache:
            cache[key] = upload(path, 'niwala_demo_' + key)
            json.dump(cache, open(cache_file, 'w'))
        return cache[key]

    out = []
    for r in RESTAURANTS:
        brand = hexrgb(r['primary'])
        sec = hexrgb(r['secondary'])
        k = r['key']
        lp, bp = os.path.join(TMP, k + '_logo.jpg'), os.path.join(TMP, k + '_banner.jpg')
        logo(lp, brand, r['emoji'])
        banner(bp, brand, sec, [emoji_for(c[2][0][0], c[1]) for c in r['cats']], k)
        rest = {x: r[x] for x in ('key', 'name', 'code', 'tagline', 'address', 'phone', 'primary', 'secondary',
                                  'delivery', 'free_above', 'discount', 'owner')}
        rest['logoUrl'] = up(k + '_logo', lp)
        rest['bannerUrl'] = up(k + '_banner', bp)
        rest['cats'] = []
        for ci, (cname, cemoji, items) in enumerate(r['cats']):
            cp = os.path.join(TMP, f'{k}_c{ci}.jpg')
            product_image(cp, shade(brand, dh=ci * 0.03), cemoji, f'{k}-cat{ci}')
            cat = dict(name=cname, imageUrl=up(f'{k}_c{ci}', cp), items=[])
            for ii, (iname, price) in enumerate(items):
                ip = os.path.join(TMP, f'{k}_c{ci}_i{ii}.jpg')
                product_image(ip, shade(brand, dh=(ci * 3 + ii) * 0.012 - 0.04), emoji_for(iname, cemoji), f'{k}{ci}{ii}')
                h = int(hashlib.md5(iname.encode()).hexdigest(), 16)
                cat['items'].append(dict(
                    name=iname, price=price,
                    description=f'{iname} - freshly prepared to order with quality ingredients.',
                    imageUrl=up(f'{k}_c{ci}_i{ii}', ip), prepTime=['10 min', '15 min', '20 min', '25 min'][h % 4],
                    featured=(ii < 2), oldPrice=(round(price * 1.2 / 10) * 10 if h % 5 == 0 else 0)))
            rest['cats'].append(cat)
        out.append(rest)
        print('done', r['name'])
    with open(os.path.join(ROOT, 'assets', 'demo', 'demo.json'), 'w', encoding='utf8') as f:
        json.dump(out, f, ensure_ascii=False, indent=1)


if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == 'preview':
        product_image(os.path.join(TMP, 'p.jpg'), hexrgb(0xFFE53935), '🍔', 1)
        banner(os.path.join(TMP, 'b.jpg'), hexrgb(0xFF1B7F5C), hexrgb(0xFFC8A24B), ['🍢', '🍲', '🍛', '🫓', '🍮'], 'x')
        print(TMP)
    else:
        main()
