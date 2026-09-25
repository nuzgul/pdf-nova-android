"""Paperly logo assets from the approved artwork (tool/branding/logo_source.webp), in Paperly's colours.
Usage (repo root): PYTHONUTF8=1 python tool/branding/make_logo.py
Then: dart run flutter_launcher_icons && dart run flutter_native_splash:create

1. The folded-paper "P" is cut out of its tile: the purple ribbon by colour strength, the white pages inside it by
   filling the areas the ribbon encloses.
2. Its purples are moved onto Paperly's range: deep areas → indigo #4F46E5 (hue 243°), highlights → violet
   #8B5CF6 (hue 258°), keeping the original light and shade.
3. A clean tile is drawn in the brand tint (#F4F2FF → #E2DFFF) and every launcher/splash/in-app asset is written."""
import colorsys

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

SRC = 'tool/branding/logo_source.webp'
OUT = 'assets/branding/'
TILE_A, TILE_B = (246, 244, 255), (226, 223, 255)  # tile gradient, top-left → bottom-right
TILE_EDGE = (208, 203, 250)
HUE_DEEP, HUE_LIGHT = 243 / 360, 258 / 360


def cut_out_p():
    src = np.asarray(Image.open(SRC).convert('RGB')).astype(np.float32)
    chroma = src.max(axis=2) - src.min(axis=2)
    # The P's edges are sharp, but the curl's rim catches light (colour strength ~40-60) and the drop shadow is
    # about as strong (25-50) - so compare each pixel with its *local* background instead of one threshold:
    # the minimum colour strength nearby once the ribbon is masked out (plain tile ~15, shadow ~40).
    strong = chroma > 75
    masked = np.where(ndimage.binary_dilation(strong, iterations=3), 255, chroma)
    background = ndimage.uniform_filter(ndimage.minimum_filter(masked, size=31), 15)
    fg = strong | (chroma > background + 18)
    sil = ndimage.binary_fill_holes(ndimage.binary_opening(ndimage.binary_closing(fg, iterations=3), iterations=2))
    labels, n = ndimage.label(sil)  # keep the P only (the tile's faint outline is a separate thin ring)
    sil = labels == (1 + int(np.argmax(ndimage.sum(sil, labels, range(1, n + 1)))))
    alpha = np.clip((ndimage.gaussian_filter(sil.astype(np.float32), .8) - .5) * 1.6 + .5, 0, 1)
    alpha[ndimage.binary_erosion(sil, iterations=2)] = 1
    # Edge pixels take the colour of the nearest inner pixel, so no light fringe shows on dark backgrounds.
    core = ndimage.binary_erosion(sil, iterations=2)
    _, (iy, ix) = ndimage.distance_transform_edt(~core, return_indices=True)
    edge = (alpha > 0) & ~core
    src[edge] = src[iy[edge], ix[edge]]
    # recolour: hue by brightness (deep → indigo, light → violet), saturation and value kept
    out = src.copy()
    h, w, _ = src.shape
    flat = src.reshape(-1, 3) / 255
    a = alpha.reshape(-1)
    res = flat.copy()
    for i in np.nonzero((a > 0) & (chroma.reshape(-1) > 30))[0]:
        r, g, b = flat[i]
        hh, s, v = colorsys.rgb_to_hsv(r, g, b)
        t = min(1.0, max(0.0, (v - .55) / .45))
        res[i] = colorsys.hsv_to_rgb(HUE_DEEP + (HUE_LIGHT - HUE_DEEP) * t, min(1.0, s * 1.02), v)
    out = (res.reshape(h, w, 3) * 255).clip(0, 255).astype(np.uint8)
    rgba = np.dstack([out, (alpha * 255).astype(np.uint8)])
    im = Image.fromarray(rgba, 'RGBA')
    return im.crop(im.getbbox())


def tile(size, radius_ratio=.235, full_bleed=False):
    y, x = np.mgrid[0:size, 0:size]
    t = ((x + y) / (2 * size))[..., None]
    rgb = (np.array(TILE_A) * (1 - t) + np.array(TILE_B) * t).astype(np.uint8)
    im = Image.fromarray(rgb, 'RGB').convert('RGBA')
    if full_bleed:
        return im
    m = Image.new('L', (size, size), 0)
    from PIL import ImageDraw
    d = ImageDraw.Draw(m)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=size * radius_ratio, fill=255)
    im.putalpha(m)
    edge = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(edge).rounded_rectangle([1, 1, size - 2, size - 2], radius=size * radius_ratio, outline=TILE_EDGE + (255,), width=max(1, size // 256))
    im.alpha_composite(edge)
    return im


def place(canvas, p, share, shadow=True):
    """Centres the P at [share] of the canvas height, with a soft brand-coloured shadow."""
    size = canvas.size[0]
    ph = int(size * share)
    pw = int(p.size[0] * ph / p.size[1])
    pr = p.resize((pw, ph), Image.LANCZOS)
    x, y = (size - pw) // 2, (size - ph) // 2
    if shadow:
        sh = Image.new('RGBA', canvas.size, (0, 0, 0, 0))
        tint = Image.new('RGBA', pr.size, (79, 70, 229, 0))
        tint.putalpha(pr.getchannel('A').point(lambda v: int(v * .28)))
        sh.alpha_composite(tint, (x + size // 60, y + size // 40))
        canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(size / 45)))
    canvas.alpha_composite(pr, (x, y))
    return canvas


def logo(size, share=.62):
    return place(tile(size), P, share)


if __name__ == '__main__':
    P = cut_out_p()
    # In-app: PaperlyBrandMark draws the tile in code and lays this on top (P + shadow on a tile-sized canvas),
    # so the opening animation can move the P on its own.
    place(Image.new('RGBA', (768, 768), (0, 0, 0, 0)), P, .62).save(OUT + 'logo_layer.png')
    logo(1024).save(OUT + 'icon.png')  # legacy launcher icon
    place(Image.new('RGBA', (1024, 1024), (0, 0, 0, 0)), P, .44).save(OUT + 'icon_foreground.png')  # adaptive (safe zone)
    tile(1024, full_bleed=True).convert('RGB').save(OUT + 'icon_background.png')
    place(tile(512, full_bleed=True), P, .62).convert('RGB').save(OUT + 'icon_play.png')  # Play listing, 512×512
    canvas = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    canvas.alpha_composite(logo(512), (256, 256))
    canvas.save(OUT + 'splash.png')  # pre-Android-12 splash
    place(Image.new('RGBA', (1152, 1152), (0, 0, 0, 0)), P, .4).save(OUT + 'splash_android12.png')  # inside the 2/3 circle
    print('P', P.size, '→', OUT)
