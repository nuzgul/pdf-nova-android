"""PDF NOVA logo assets from the approved artwork (tool/branding/pdfnova_logo_light.webp / _dark.webp: 2000x667 wordmarks
on transparent; the dark one has white "PDF" lettering, the mark and "NOVA" are identical).
Usage (repo root): PYTHONUTF8=1 python tool/branding/make_logo.py
Then: dart run flutter_launcher_icons && dart run flutter_native_splash:create

- logo_light.png / logo_dark.png: the full wordmark, trimmed (About, onboarding, app lock).
- logo.png: the red sheets mark cut from the left of the wordmark, on a transparent square (top bars, cards).
- icon*.png: the mark on white for the launcher (adaptive foreground at 60 % so it stays inside the mask).
- splash_android12.png: fully transparent, so Android 12+ shows a plain intro-coloured screen before the intro video."""
import numpy as np
from PIL import Image, ImageDraw

SRC = 'tool/branding/pdfnova_logo_%s.webp'
OUT = 'assets/branding/'


def trim(img):
    return img.crop(img.getbbox())


def mark():
    src = Image.open(SRC % 'light').convert('RGBA')
    alpha = np.asarray(src)[..., 3]
    cols = alpha.max(axis=0) > 16
    start = int(np.argmax(cols))
    gap = start + int(np.argmax(~cols[start:]))  # first empty column after the mark = gap before "P"
    return trim(src.crop((0, 0, gap, src.height)))


def centred(img, canvas, scale, fill=(0, 0, 0, 0)):
    out = Image.new('RGBA', (canvas, canvas), fill)
    k = canvas * scale / max(img.size)
    s = img.resize((round(img.width * k), round(img.height * k)), Image.LANCZOS)
    out.alpha_composite(s, ((canvas - s.width) // 2, (canvas - s.height) // 2))
    return out


def main():
    for mode in ('light', 'dark'):
        w = trim(Image.open(SRC % mode).convert('RGBA'))
        w.resize((1200, round(w.height * 1200 / w.width)), Image.LANCZOS).save(OUT + f'logo_{mode}.png', optimize=True)
    m = mark()
    centred(m, 512, .94).save(OUT + 'logo.png', optimize=True)
    white = (255, 255, 255, 255)
    rounded = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    ImageDraw.Draw(rounded).rounded_rectangle([40, 40, 983, 983], radius=200, fill=white)
    rounded.alpha_composite(centred(m, 1024, .62))
    rounded.save(OUT + 'icon.png', optimize=True)  # legacy launcher (API 24-25)
    fg = centred(m, 1024, .6)
    fg.save(OUT + 'icon_foreground.png', optimize=True)
    Image.new('RGBA', (1024, 1024), white).save(OUT + 'icon_background.png', optimize=True)
    mono = np.zeros((1024, 1024, 4), np.uint8)
    mono[..., :3] = 255
    mono[..., 3] = np.asarray(fg)[..., 3]
    Image.fromarray(mono, 'RGBA').save(OUT + 'icon_monochrome.png', optimize=True)
    Image.new('RGBA', (1152, 1152), (0, 0, 0, 0)).save(OUT + 'splash_android12.png', optimize=True)
    centred(m, 512, .7, white).convert('RGB').save(OUT + 'icon_play.png', optimize=True)  # Play Console


if __name__ == '__main__':
    main()
