"""Crisp splash image from the 1024px icon: rounded square on a transparent canvas."""
from PIL import Image, ImageDraw
src = Image.open('assets/brand/icon.png').convert('RGB').resize((768, 768), Image.LANCZOS)
S = 4
mask = Image.new('L', (768 * S, 768 * S), 0)
ImageDraw.Draw(mask).rounded_rectangle((0, 0, 768 * S - 1, 768 * S - 1), radius=170 * S, fill=255)
mask = mask.resize((768, 768), Image.LANCZOS)
out = Image.new('RGBA', (1152, 1152), (0, 0, 0, 0))
out.paste(src, (192, 192), mask)
out.save('assets/brand/splash.png')
