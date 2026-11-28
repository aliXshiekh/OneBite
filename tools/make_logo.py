"""Generates the Niwala logo assets (run: python tools/make_logo.py)."""
from PIL import Image, ImageDraw, ImageFilter
import math, os
S = 2048
import sys
ONEBITE = '--onebite' in sys.argv
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'brand')

def gradient(size, c1, c2):
    img = Image.new('RGB', (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = (x * 0.35 + y * 0.65) / size
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    return img

def mark(size, color=(255, 255, 255)):
    if ONEBITE:  # old brand: a round bite-taken disc
        im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        d.ellipse([size * 0.22, size * 0.22, size * 0.78, size * 0.78], fill=color + (255,))
        d.ellipse([size * 0.58, size * 0.16, size * 0.86, size * 0.44], fill=(0, 0, 0, 0))
        m = Image.new('L', (size, size), 255)
        ImageDraw.Draw(m).ellipse([size * 0.58, size * 0.16, size * 0.86, size * 0.44], fill=0)
        im.putalpha(Image.composite(im.split()[3], Image.new('L', (size, size), 0), m))
        return im
    return mark_niwala(size, color)


def mark_niwala(size, color=(255, 255, 255)):
    """Bowl with three steam curls, on transparent background."""
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx = size / 2
    # bowl: half disc
    bw = size * 0.30
    top = size * 0.50
    d.pieslice([cx - bw, top - bw * 0.75, cx + bw, top + bw * 0.75 + bw * 0.0], 0, 180, fill=color + (255,))
    # rim
    d.rounded_rectangle([cx - bw * 1.08, top - size * 0.028, cx + bw * 1.08, top + size * 0.028],
                        radius=size * 0.028, fill=color + (255,))
    # base
    d.rounded_rectangle([cx - bw * 0.34, top + bw * 0.74, cx + bw * 0.34, top + bw * 0.74 + size * 0.04],
                        radius=size * 0.02, fill=color + (255,))
    # steam
    for k, dx in enumerate((-0.13, 0.0, 0.13)):
        x0 = cx + dx * size
        h = size * (0.16 if k != 1 else 0.22)
        pts = []
        for i in range(60):
            t = i / 59
            y = top - size * 0.07 - t * h
            x = x0 + math.sin(t * math.pi * 2 + k) * size * 0.022
            pts.append((x, y))
        r0 = size * 0.017
        for p in pts:
            d.ellipse([p[0] - r0, p[1] - r0, p[0] + r0, p[1] + r0], fill=color + (255,))
        for p in (pts[0], pts[-1]):
            r = size * 0.017
            d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=color + (255,))
    return im

def rounded(img, radius):
    m = Image.new('L', img.size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, *img.size], radius=radius, fill=255)
    out = Image.new('RGBA', img.size, (0, 0, 0, 0))
    out.paste(img, (0, 0), m)
    return out

bg = gradient(S, (20, 184, 166), (15, 90, 100)) if ONEBITE else gradient(S, (255, 138, 61), (214, 40, 70))
m = mark(S)
# soft shadow under the mark
sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
sh.paste((120, 10, 30, 110), (0, 0), m.split()[3])
sh = sh.filter(ImageFilter.GaussianBlur(S * 0.012))
icon = bg.convert('RGBA')
icon.alpha_composite(sh, (0, int(S * 0.012)))
icon.alpha_composite(m)
icon.convert('RGB').resize((1024, 1024), Image.LANCZOS).save(os.path.join(OUT, 'icon.png'))            # store icon (square)
rounded(icon, int(S * 0.225)).resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, 'logo.png'))    # in-app logo
# adaptive foreground: mark at 62% so it survives circular masks
fg = Image.new('RGBA', (S, S), (0, 0, 0, 0))
small = mark(S).resize((int(S * 0.62), int(S * 0.62)), Image.LANCZOS)
fg.alpha_composite(small, (int(S * 0.19), int(S * 0.19)))
fg.resize((1024, 1024), Image.LANCZOS).save(os.path.join(OUT, 'icon_fg.png'))
mark(S).resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, 'mark_white.png'))
print('ok')
