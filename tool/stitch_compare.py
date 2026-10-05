"""Side-by-side sheets: Stitch reference (left, scaled to dp) vs our snapshot (right).
Usage: PYTHONUTF8=1 python tool/stitch_compare.py <stitch.png> <snap.png> <out_prefix> [slice_height=900]"""
import sys

from PIL import Image

ref = Image.open(sys.argv[1]).convert('RGB')
snap = Image.open(sys.argv[2]).convert('RGB')
out = sys.argv[3]
h = int(sys.argv[4]) if len(sys.argv) > 4 else 900
w = snap.width
ref = ref.resize((w, round(ref.height * w / ref.width)))
n = max(ref.height, snap.height)
i = 0
for y in range(0, n, h):
    sheet = Image.new('RGB', (w * 2 + 12, h), (200, 200, 210))
    sheet.paste(ref.crop((0, y, w, y + h)), (0, 0))
    sheet.paste(snap.crop((0, y, w, y + h)), (w + 12, 0))
    sheet.save(f'{out}_{i}.png')
    i += 1
print(i, 'sheets', ref.size, snap.size)
