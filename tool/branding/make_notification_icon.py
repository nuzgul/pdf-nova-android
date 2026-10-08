"""PDF NOVA status-bar / notification small icon, traced from the red sheets mark (assets/branding/logo.png).
Usage (repo root): PYTHONUTF8=1 python tool/branding/make_notification_icon.py [preview.png]
Needs numpy, scipy and Pillow (no other tracing library).

Android draws a notification's small icon from its ALPHA only (the system tints it white / the notification
colour), so a full-colour PNG turns into a blob. This script builds the icon as a VectorDrawable instead:
- the mark's silhouette (alpha of logo.png), cut by transparent slots along the two wave edges of the ribbon (the
  strongest colour edges inside the mark: the largest connected edge component, kept off the rim), so the ribbon
  and the stacked sheets stay readable at 24 dp;
- the contour is traced here (marching squares on a blurred mask, then Douglas-Peucker), filled even-odd;
- 24 x 24 dp viewport, the mark 20 dp tall (standard 2 dp padding), alpha only (one flat colour).
Writes android/app/src/main/res/drawable/ic_stat_pdfnova.xml (minSdk 24: no PNG fallbacks needed) and, when a
path is given, a preview PNG of the icon at 24 dp (mdpi..xxxhdpi, dark and light status bar).
The large icon is not used: the notification body is a toolbar row (QuickActions.kt)."""
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

SRC = 'assets/branding/logo.png'
OUT = 'android/app/src/main/res/drawable/ic_stat_pdfnova.xml'
VIEWPORT = 24.0  # dp
MARK_HEIGHT = 20.0  # dp (2 dp padding top and bottom)
GAP_RADIUS = 11  # px at 512: edge line + 2 * radius = about 1.1 dp at 24 dp
KEEP_RIM = 24  # px: the gap stays this far inside the silhouette, so the sheets' tips and corners are not cut off


def disk(r):
    yy, xx = np.mgrid[-r:r + 1, -r:r + 1]
    return (xx * xx + yy * yy) <= r * r


def icon_mask():
    """Boolean mask (512 px): the mark's silhouette minus the gap along the ribbon's wave edges."""
    a = np.asarray(Image.open(SRC).convert('RGBA')).astype(float)
    sil = a[..., 3] > 127
    lum = ndi.gaussian_filter(a[..., :3] @ [.299, .587, .114], 1.5)
    grad = np.hypot(ndi.sobel(lum, axis=1), ndi.sobel(lum, axis=0)) / 8
    edges = (grad > 5) & ndi.binary_erosion(sil, iterations=6)
    edges = ndi.binary_closing(edges, structure=np.ones((5, 5)))
    lab, n = ndi.label(edges, structure=np.ones((3, 3)))
    waves = lab == 1 + int(np.argmax(ndi.sum(edges, lab, range(1, n + 1))))
    m = sil & ~(ndi.binary_dilation(waves, structure=disk(GAP_RADIUS)) & ndi.binary_erosion(sil, structure=disk(KEEP_RIM)))
    lab, n = ndi.label(m)  # drop slivers
    keep = [i + 1 for i, s in enumerate(ndi.sum(m, lab, range(1, n + 1))) if s >= 300]
    return np.isin(lab, keep)


def contours(field, level=.5):
    """Closed contours of field == level (marching squares), as lists of (x, y); field must be 0 on its border."""
    h, w = field.shape
    f = field
    b = f >= level
    # cell (i, j) has corners a=(i, j) b=(i, j+1) c=(i+1, j+1) d=(i+1, j); edge ids: ('h', i, j) joins (i, j)-(i, j+1),
    # ('v', i, j) joins (i, j)-(i+1, j); T/R/B/L below are the cell's four edges.
    def point(e):
        k, i, j = e
        if k == 'h':
            t = (level - f[i, j]) / (f[i, j + 1] - f[i, j])
            return (j + t, float(i))
        t = (level - f[i, j]) / (f[i + 1, j] - f[i, j])
        return (float(j), i + t)

    nxt = {}
    for i in range(h - 1):
        for j in range(w - 1):
            case = b[i, j] * 8 + b[i, j + 1] * 4 + b[i + 1, j + 1] * 2 + b[i + 1, j]
            if case in (0, 15):
                continue
            T, R, B, L = ('h', i, j), ('v', i, j + 1), ('h', i + 1, j), ('v', i, j)
            centre = (f[i, j] + f[i, j + 1] + f[i + 1, j + 1] + f[i + 1, j]) / 4 >= level
            pairs = {1: [(L, B)], 2: [(B, R)], 3: [(L, R)], 4: [(T, R)], 6: [(T, B)], 7: [(T, L)], 8: [(T, L)], 9: [(T, B)], 11: [(T, R)], 12: [(L, R)], 13: [(B, R)], 14: [(L, B)]}.get(case)
            if case == 5:
                pairs = [(T, L), (B, R)] if centre else [(T, R), (L, B)]
            elif case == 10:
                pairs = [(T, R), (L, B)] if centre else [(T, L), (B, R)]
            for p, q in pairs:
                nxt.setdefault(p, []).append(q)
                nxt.setdefault(q, []).append(p)
    seen, loops = set(), []
    for start in nxt:
        if start in seen:
            continue
        loop, cur = [], start
        while cur is not None:
            seen.add(cur)
            loop.append(point(cur))
            cur = next((n for n in nxt[cur] if n not in seen), None)  # each edge has two neighbours: the loop closes itself
        loops.append(loop)
    return loops


def rdp(pts, eps):
    """Douglas-Peucker on an open polyline."""
    if len(pts) < 3:
        return pts
    a, b = np.array(pts[0]), np.array(pts[-1])
    d = b - a
    norm = np.hypot(*d)
    arr = np.array(pts)
    dist = np.hypot(*(arr - a).T) if norm == 0 else np.abs(d[0] * (arr[:, 1] - a[1]) - d[1] * (arr[:, 0] - a[0])) / norm
    k = int(np.argmax(dist))
    if dist[k] <= eps:
        return [pts[0], pts[-1]]
    return rdp(pts[:k + 1], eps)[:-1] + rdp(pts[k:], eps)


def simplify(loop, eps):
    """Closed loop: split at the two farthest-apart points so both halves are open polylines."""
    arr = np.array(loop)
    i = int(np.argmax(np.hypot(*(arr - arr[0]).T)))
    return rdp(loop[:i + 1], eps)[:-1] + rdp(loop[i:] + [loop[0]], eps)[:-1]


def build(mask):
    pad = np.pad(ndi.gaussian_filter(mask.astype(float), 1.6), 2)
    ys, xs = np.nonzero(mask)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    k = MARK_HEIGHT / (y1 - y0)
    ox, oy = (VIEWPORT - (x1 - x0) * k) / 2, (VIEWPORT - (y1 - y0) * k) / 2
    loops = []
    for loop in contours(pad):
        if len(loop) < 8:
            continue
        pts = simplify([(x - 2, y - 2) for x, y in loop], 0.45)  # undo the padding, 0.45 px of 512 = 0.02 dp
        loops.append([((x - x0) * k + ox, (y - y0) * k + oy) for x, y in pts])
    return loops


def to_xml(loops):
    path = ' '.join('M' + ' L'.join(f'{x:.2f},{y:.2f}' for x, y in loop) + ' Z' for loop in loops)
    return f'''<?xml version="1.0" encoding="utf-8"?>
<!-- Notification / status-bar small icon of the PDF NOVA mark: alpha only (the system tints it), 24 dp with 2 dp padding.
     Generated by tool/branding/make_notification_icon.py from assets/branding/logo.png; do not edit by hand. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFFFF"
        android:fillType="evenOdd"
        android:pathData="{path}" />
</vector>
'''


def raster(loops, px):
    """The vector at px x px (even-odd, 8x supersampled), as an alpha image."""
    s = 8
    acc = np.zeros((px * s, px * s), bool)
    for loop in loops:
        im = Image.new('1', (px * s, px * s), 0)
        ImageDraw.Draw(im).polygon([(x / VIEWPORT * px * s, y / VIEWPORT * px * s) for x, y in loop], fill=1)
        acc ^= np.asarray(im, bool)
    return Image.fromarray((acc * 255).astype(np.uint8)).resize((px, px), Image.LANCZOS)


def preview(loops, out, old=None):
    """Icon at 24 dp on a dark and a light status bar for mdpi..xxxhdpi, shown 4x; [old] = {density px: PNG path} adds the
    previous icon above the new one."""
    names = {24: 'mdpi 24px', 36: 'hdpi 36px', 48: 'xhdpi 48px', 72: 'xxhdpi 72px', 96: 'xxxhdpi 96px'}
    cell, head, side = 4 * 96 + 20, 22, 150
    bars = [('dark bar', (28, 28, 30), (255, 255, 255)), ('light bar', (236, 236, 240), (60, 60, 67))]
    rows = ([('OLD', old)] if old else []) + [('NEW', None)]
    sheet = Image.new('RGB', (side + cell * len(names), head + cell * len(rows) * len(bars)), (128, 128, 128))
    draw = ImageDraw.Draw(sheet)
    for d, (px, name) in enumerate(names.items()):
        draw.text((side + d * cell + 6, 6), name + ' (24 dp, shown 4x)', fill=(255, 255, 255))
    for r, (kind, olds) in enumerate(rows):
        for b, (label, bg, fg) in enumerate(bars):
            y = head + (r * len(bars) + b) * cell
            draw.text((8, y + cell // 2), f'{kind} icon, {label}', fill=(255, 255, 255))
            for d, px in enumerate(names):
                alpha = Image.open(olds[px]).convert('RGBA').getchannel('A') if olds else raster(loops, px)
                tile = Image.new('RGB', (px, px), bg)
                tile.paste(Image.new('RGB', (px, px), fg), mask=alpha)
                panel = Image.new('RGB', (cell - 4, cell - 4), bg)
                panel.paste(tile.resize((px * 4, px * 4), Image.NEAREST), ((cell - 4 - px * 4) // 2, (cell - 4 - px * 4) // 2))
                sheet.paste(panel, (side + d * cell, y))
    sheet.save(out, optimize=True)


def main():
    loops = build(icon_mask())
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(to_xml(loops))
    print(f'{OUT}: {len(loops)} contours, {sum(len(l) for l in loops)} points')
    if len(sys.argv) > 1:
        preview(loops, sys.argv[1])


if __name__ == '__main__':
    main()
