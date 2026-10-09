# Round 11 scan: turns the owner's live-scanner screenshot (docs/round11/owner_scanner_notebook.jpg) into a host
# fixture: the camera area below the status pill, with the app's drawn overlay undone: inside the outline the
# scanner painted its cyan 0x22D3EE at alpha 0.12 (scanner_screen.dart _QuadPainter, not locked), which is inverted
# exactly; the stroke, the corner dots and the floating assistant bubble are masked and inpainted by diffusion.
# Usage: python docs/round11/scan/clean_owner_screenshot.py <out.png>
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

src = np.asarray(Image.open('docs/round11/owner_scanner_notebook.jpg').convert('RGB')).astype(np.float32)
y0, y1 = 300, 1720  # below the "hold still" pill, above the preview's rounded bottom corners
im = src[y0:y1].copy()
r, g, b = im[..., 0], im[..., 1], im[..., 2]
cyan = (b > 170) & (g > 150) & (r < 150) & (b - r > 70)
white_dot = (r > 225) & (g > 225) & (b > 225)
mask = cyan | ndimage.binary_dilation(cyan, iterations=2) & white_dot
# corner dots: filled white discs ringed by cyan; grow the cyan mask into adjacent bright pixels
for _ in range(6):
    mask |= ndimage.binary_dilation(mask) & (white_dot | ((b > 150) & (g > 140) & (b - r > 40)))
# Inside the drawn outline: in = (out - 0.12 * C) / 0.88. The outline leaves the screen on the left; close it along
# column 0 between its two exits, then fill.
rows = np.nonzero(cyan[:, :4].any(axis=1))[0]
closed = cyan.copy()
if rows.size:
    closed[rows.min():rows.max() + 1, 0] = True
inside = ndimage.binary_fill_holes(ndimage.binary_dilation(closed, iterations=2)) & ~ndimage.binary_dilation(closed, iterations=2)
c = np.array([0x22, 0xD3, 0xEE], np.float32)
im[inside] = (im[inside] - .12 * c) / .88
bubble = np.zeros_like(mask)
bubble[590 - y0:670 - y0, 1005:1080] = True
mask = ndimage.binary_dilation(mask, iterations=7) | bubble
# corner dots: 16-logical-px discs (42 screenshot px) centred on the outline's corners: mask a 50-px disc round any
# blob of near-white pixels the stroke mask touches
yy, xx = np.mgrid[-50:51, -50:51]
disc = (xx * xx + yy * yy) <= 50 * 50
lab, n = ndimage.label(white_dot & ndimage.binary_dilation(cyan, iterations=12))
for i in range(1, n + 1):
    ys, xs = np.nonzero(lab == i)
    if ys.size < 200:
        continue
    cy, cx = int(ys.mean()), int(xs.mean())
    sub = mask[max(0, cy - 50):cy + 51, max(0, cx - 50):cx + 51]
    d = disc[50 - (cy - max(0, cy - 50)):50 - (cy - max(0, cy - 50)) + sub.shape[0], 50 - (cx - max(0, cx - 50)):50 - (cx - max(0, cx - 50)) + sub.shape[1]]
    sub |= d
out = im.copy()
known = ~mask
out[mask] = 0
for it in range(400):  # diffusion inpainting: masked pixels take the mean of their neighbours
    s = ndimage.uniform_filter(out * known[..., None], size=(3, 3, 1))
    k = ndimage.uniform_filter(known.astype(np.float32), size=3)
    fill = mask & (k > 0)
    out[fill] = s[fill] / k[fill][:, None]
    known = known | fill
Image.fromarray(out.clip(0, 255).astype(np.uint8)).save(sys.argv[1])
print('masked px', int(mask.sum()), 'inside px', int(inside.sum()), 'size', out.shape)
