"""Paperly logo assets from one geometry (120x120 design units, same as lib/core/design_system/brand_mark.dart).
Usage (repo root): PYTHONUTF8=1 python tool/branding/make_logo.py
Then: dart run flutter_launcher_icons && dart run flutter_native_splash:create"""
import math
from PIL import Image, ImageChops, ImageDraw, ImageFilter

TILE_A, TILE_B = (79, 70, 229), (139, 92, 246)  # #4F46E5 -> #8B5CF6, diagonal
FOLD = (199, 210, 254)  # #C7D2FE
P_A, P_B = (79, 70, 229), (124, 58, 237)  # #4F46E5 -> #7C3AED, vertical
PAGE = dict(x0=32, y0=21, x1=88, y1=97, r=9, fold=19)
P = dict(w=10.5, stem=48, top=41, bottom=83, bowl_r=11, bowl_x=58)
SPARKS = [(100, 26, 10, 255), (108, 44, 5, 230)]
S = 6  # supersampling


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(W, a, b, diagonal):
    g = Image.new('RGB', (W, W))
    px = g.load()
    for y in range(W):
        for x in range(0, W):
            t = (x + y) / (2 * W) if diagonal else y / W
            px[x, y] = lerp(a, b, t)
    return g.convert('RGBA')


def draw_mark(W, scale, off, tile, full_bleed=False):
    """Mark on a WxW RGBA canvas; design unit u maps to off + u * scale."""
    im = Image.new('RGBA', (W, W), (0, 0, 0, 0))

    def T(x, y):
        return (off[0] + x * scale, off[1] + y * scale)

    if tile or full_bleed:
        g = gradient(W, TILE_A, TILE_B, True)
        m = Image.new('L', (W, W), 0)
        if full_bleed:
            m.paste(255, (0, 0, W, W))
        else:
            ImageDraw.Draw(m).rounded_rectangle([T(0, 0), T(120, 120)], radius=30 * scale, fill=255)
        im.paste(g, (0, 0), m)
    p = PAGE
    sh = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([T(p['x0'] + 1, p['y0'] + 4), T(p['x1'], p['y1'] + 4)], radius=p['r'] * scale, fill=(30, 20, 90, 70))
    im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(3 * scale)))
    page = Image.new('L', (W, W), 0)
    pd = ImageDraw.Draw(page)
    pd.rounded_rectangle([T(p['x0'], p['y0']), T(p['x1'], p['y1'])], radius=p['r'] * scale, fill=255)
    f = p['fold']
    pd.polygon([T(p['x1'] - f, p['y0'] - 1), T(p['x1'] + 1, p['y0'] - 1), T(p['x1'] + 1, p['y0'] + f)], fill=0)
    im.paste((255, 255, 255, 255), (0, 0), page)
    d = ImageDraw.Draw(im)
    fx, fy = p['x1'] - f, p['y0']
    d.polygon([T(fx, fy), T(fx, fy + f - 5), T(fx + 5, fy + f), T(p['x1'], fy + f)], fill=FOLD + (255,))
    d.pieslice([T(fx, fy + f - 10), T(fx + 10, fy + f)], 90, 180, fill=FOLD + (255,))
    # "P": stroked stem + bowl, round caps.
    q = P
    w, sx, top, bot, br, bx = q['w'], q['stem'], q['top'], q['bottom'], q['bowl_r'], q['bowl_x']
    pm = Image.new('L', (W, W), 0)
    md = ImageDraw.Draw(pm)
    md.ellipse([T(bx - br - w / 2, top - w / 2), T(bx + br + w / 2, top + 2 * br + w / 2)], fill=255)
    md.ellipse([T(bx - br + w / 2, top + w / 2), T(bx + br - w / 2, top + 2 * br - w / 2)], fill=0)
    md.rectangle([T(0, 0), T(bx, 120)], fill=0)  # keep the right half of the ring only
    md.rectangle([T(sx, top - w / 2), T(bx, top + w / 2)], fill=255)
    md.rectangle([T(sx, top + 2 * br - w / 2), T(bx, top + 2 * br + w / 2)], fill=255)
    md.rectangle([T(sx - w / 2, top), T(sx + w / 2, bot)], fill=255)
    for y in (top, bot):
        md.ellipse([T(sx - w / 2, y - w / 2), T(sx + w / 2, y + w / 2)], fill=255)
    im.paste(gradient(W, P_A, P_B, False), (0, 0), pm)
    for cx, cy, r, a in SPARKS:
        pts = []
        for k in range(8):
            ang = -math.pi / 2 + k * math.pi / 4
            rr = r if k % 2 == 0 else r * .28
            pts.append(T(cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
        d.polygon(pts, fill=(255, 255, 255, a))
    return im


def asset(px, content=1.0, tile=True, full_bleed=False, bg=None):
    """[content] = share of the canvas the 120-unit box takes, centred."""
    W = px * S
    scale = W * content / 120
    off = ((W - 120 * scale) / 2,) * 2
    im = draw_mark(W, scale, off, tile, full_bleed)
    if bg is not None:
        base = Image.new('RGBA', (W, W), bg)
        base.alpha_composite(im)
        im = base
    return im.resize((px, px), Image.LANCZOS)


if __name__ == '__main__':
    out = 'assets/branding/'
    asset(1024).save(out + 'icon.png')  # legacy launcher icon (rounded tile)
    asset(1024, content=.62, tile=False).save(out + 'icon_foreground.png')  # adaptive foreground (safe zone)
    gradient(1024, TILE_A, TILE_B, True).convert('RGB').save(out + 'icon_background.png')  # adaptive background
    asset(512, full_bleed=True).convert('RGB').save(out + 'icon_play.png')  # Play Store listing icon, 512x512
    asset(1024, content=.5).save(out + 'splash.png')  # pre-Android-12 splash (tile)
    asset(1152, content=.5, tile=False).save(out + 'splash_android12.png')  # Android 12+ splash (inside the circle)
    print('written to', out)
