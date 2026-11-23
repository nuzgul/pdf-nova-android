"""PDF NOVA logo assets from the approved artwork (tool/branding/pdfnova_logo_light.webp / _dark.webp: 2000x667 wordmarks
on transparent; the dark one has white "PDF" lettering, the mark and "NOVA" are identical).
Usage (repo root): PYTHONUTF8=1 python tool/branding/make_logo.py
Then: dart run flutter_launcher_icons && dart run flutter_native_splash:create

- logo_light.png / logo_dark.png: the full wordmark, trimmed (About, onboarding, app lock).
- logo.png: the red sheets mark cut from the left of the wordmark, on a transparent square (top bars, cards).
- icon*.png: the mark on a dark navy tile (the app's dark canvas colours, a soft crimson glow, a drop shadow under the
  mark; owner 2026-11-23: "icon so small and white bg"). The adaptive foreground is sized by its farthest opaque pixel,
  not its box: that pixel sits on the 34 dp radius (Android's safe zone is 33 dp of the 108 dp canvas, the circle mask
  36 dp), so the mark is as large as possible yet never clipped by a circle / squircle / rounded-square mask. pubspec sets
  adaptive_icon_foreground_inset: 0 (flutter_launcher_icons otherwise shrinks it by another 16 %).
- splash_android12.png: fully transparent, so Android 12+ shows a plain intro-coloured screen before the intro video."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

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


def fit_circle(img, canvas, radius):
    """img centred on its smallest enclosing circle (approx.), scaled so that circle has [radius] (fraction of canvas)."""
    a = np.asarray(img)[..., 3]
    ys, xs = np.nonzero(a[::4, ::4] > 64)
    pts = np.stack([xs * 4 + 2, ys * 4 + 2], 1).astype(np.float64)
    best = None
    cx0, cy0 = (pts.min(0) + pts.max(0)) / 2
    span = max(img.size) * .15
    for dx in np.linspace(-span, span, 31):
        for dy in np.linspace(-span, span, 31):
            r = np.sqrt(((pts - (cx0 + dx, cy0 + dy)) ** 2).sum(1)).max()
            if best is None or r < best[0]:
                best = (r, cx0 + dx, cy0 + dy)
    r, cx, cy = best
    k = canvas * radius / r
    s = img.resize((round(img.width * k), round(img.height * k)), Image.LANCZOS)
    out = Image.new('RGBA', (canvas, canvas), (0, 0, 0, 0))
    out.alpha_composite(s, (round(canvas / 2 - cx * k), round(canvas / 2 - cy * k)))
    return out


def tile(n):
    """Navy gradient (#2A344C top-left to #0B0F19 bottom-right) with a crimson glow behind the mark."""
    y = np.linspace(0, 1, n)[:, None]
    x = np.linspace(0, 1, n)[None, :]
    t = np.clip(.65 * y + .35 * x, 0, 1)[..., None]
    rgb = np.array((0x2A, 0x34, 0x4C)) * (1 - t) + np.array((0x0B, 0x0F, 0x19)) * t
    g = (np.clip(1 - np.sqrt((x - .5) ** 2 + (y - .52) ** 2) / .5, 0, 1) ** 2 * .35)[..., None]
    rgb = rgb * (1 - g) + np.array((0xC6, 0x28, 0x39)) * g
    return Image.fromarray(np.dstack([rgb, np.full((n, n, 1), 255)]).astype(np.uint8), 'RGBA')


def shadowed(fg):
    """[fg] over its own soft drop shadow (lifts the red mark off the dark tile)."""
    n = fg.width
    sh = Image.new('RGBA', fg.size, (0, 0, 0, 0))
    sh.putalpha(Image.fromarray((np.asarray(fg)[..., 3] * .55).astype(np.uint8)))
    out = Image.new('RGBA', fg.size, (0, 0, 0, 0))
    out.alpha_composite(sh.filter(ImageFilter.GaussianBlur(n * .02)), (0, round(n * .018)))
    out.alpha_composite(fg)
    return out


def main():
    for mode in ('light', 'dark'):
        w = trim(Image.open(SRC % mode).convert('RGBA'))
        w.resize((1200, round(w.height * 1200 / w.width)), Image.LANCZOS).save(OUT + f'logo_{mode}.png', optimize=True)
    m = mark()
    centred(m, 512, .94).save(OUT + 'logo.png', optimize=True)
    mask = Image.new('L', (1024, 1024), 0)
    ImageDraw.Draw(mask).rounded_rectangle([40, 40, 983, 983], radius=200, fill=255)
    legacy = tile(1024)
    legacy.alpha_composite(shadowed(fit_circle(m, 1024, .46)))
    rounded = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    rounded.paste(legacy, (0, 0), mask)
    rounded.save(OUT + 'icon.png', optimize=True)  # legacy launcher (API 24-25)
    fg = fit_circle(m, 1024, 34 / 108)
    shadowed(fg).save(OUT + 'icon_foreground.png', optimize=True)
    tile(1024).save(OUT + 'icon_background.png', optimize=True)
    mono = np.zeros((1024, 1024, 4), np.uint8)
    mono[..., :3] = 255
    mono[..., 3] = np.asarray(fg)[..., 3]
    Image.fromarray(mono, 'RGBA').save(OUT + 'icon_monochrome.png', optimize=True)
    Image.new('RGBA', (1152, 1152), (0, 0, 0, 0)).save(OUT + 'splash_android12.png', optimize=True)
    play = tile(512)
    play.alpha_composite(shadowed(centred(m, 512, .86)))
    play.convert('RGB').save(OUT + 'icon_play.png', optimize=True)  # Play Console (Google rounds the corners)


if __name__ == '__main__':
    main()
