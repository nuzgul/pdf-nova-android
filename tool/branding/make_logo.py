"""PDF NOVA logo assets from the approved artwork (tool/branding/pdfnova_source.webp: a 1047 px rounded tile on white).
Usage (repo root): PYTHONUTF8=1 python tool/branding/make_logo.py
Then: dart run flutter_launcher_icons && dart run flutter_native_splash:create

- logo.png: the tile cut out of the white page with its rounded corners (in-app mark, top bars, splash).
- icon_foreground.png / splash_android12.png: the tile at 76 % on transparent, so "PDF NOVA" stays inside the launcher
  mask (the visible window is the middle 2/3); icon_background.png is the tile's blue-violet so masked corners blend.
- icon_monochrome.png: the bright lettering and ring as a white silhouette (Android 13 themed icons)."""
import numpy as np
from PIL import Image, ImageDraw

SRC = 'tool/branding/pdfnova_source.webp'
OUT = 'assets/branding/'
EDGE = (35, 22, 165)  # mean colour just inside the tile's edge


def tile():
    src = Image.open(SRC).convert('RGB')
    a = np.asarray(src)
    ys, xs = np.nonzero(a.min(axis=2) < 235)
    size = min(xs.max() - xs.min(), ys.max() - ys.min()) - 3  # square, 2 px in: no white fringe
    t = src.crop((xs.min() + 2, ys.min() + 2, xs.min() + 2 + size, ys.min() + 2 + size)).convert('RGBA')
    radius = round(size * .225)
    big = Image.new('L', (size * 4, size * 4), 0)
    ImageDraw.Draw(big).rounded_rectangle([0, 0, size * 4 - 1, size * 4 - 1], radius=radius * 4, fill=255)
    t.putalpha(big.resize((size, size), Image.LANCZOS))
    return t


def centred(img, canvas, scale, fill=(0, 0, 0, 0)):
    out = Image.new('RGBA', (canvas, canvas), fill)
    s = round(canvas * scale)
    out.alpha_composite(img.resize((s, s), Image.LANCZOS), ((canvas - s) // 2, (canvas - s) // 2))
    return out


def main():
    t = tile()
    t.resize((512, 512), Image.LANCZOS).save(OUT + 'logo.png', optimize=True)
    centred(t, 1024, .9).save(OUT + 'icon.png', optimize=True)  # legacy launcher (API 24-25)
    fg = centred(t, 1024, .76)
    fg.save(OUT + 'icon_foreground.png', optimize=True)
    Image.new('RGBA', (1024, 1024), EDGE + (255,)).save(OUT + 'icon_background.png', optimize=True)
    rgb = np.asarray(fg).astype(np.float32)
    lum = rgb[..., 0] * .3 + rgb[..., 1] * .59 + rgb[..., 2] * .11
    mono = np.zeros((1024, 1024, 4), np.uint8)
    mono[..., :3] = 255
    mono[..., 3] = (np.clip((lum - 120) / 60, 0, 1) * rgb[..., 3]).astype(np.uint8)
    Image.fromarray(mono, 'RGBA').save(OUT + 'icon_monochrome.png', optimize=True)
    centred(t, 1024, .7).save(OUT + 'splash.png', optimize=True)
    centred(t, 1152, .76).save(OUT + 'splash_android12.png', optimize=True)
    centred(t, 512, .9, EDGE + (255,)).convert('RGB').save(OUT + 'icon_play.png', optimize=True)  # Play Console


if __name__ == '__main__':
    main()
