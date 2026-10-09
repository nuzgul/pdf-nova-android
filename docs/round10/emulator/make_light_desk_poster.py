"""Clean emulator poster for light_desk_preview (round 10, A3 #3), made from the repo fixture.

The round-8 poster was the fixture's camera area [0,120,388,655] upscaled x3.737. It kept two things that are not the
scene: the preview's dark frame strip on the left edge (columns 0-2) and the preview's rounded bottom corners (rows
641+). Both are straight / curved edges the detector can take for page sides. This script only CROPS them away
(no pixel inside or outside the paper is edited). The old app's green outline overlay is baked into the owner's
screenshot, the only source of this scene (no clean original exists in the repo, test_assets or the old
scratchpads), so it stays.

usage: python make_light_desk_poster.py <out_dir>   -> <out_dir>/light_desk_preview.jpg + .json (run_posters.sh P=)
"""
import json
import os
import sys

from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..')
FIX = os.path.join(ROOT, 'test', 'fixtures', 'scanner')
BOX = (4, 120, 388, 638)  # screenshot px: right of the frame strip, above the rounded corners
SCALE = 1450 / 388  # round 8's upscale


def main(out):
    side = json.load(open(os.path.join(FIX, 'light_desk_preview.json')))
    im = Image.open(os.path.join(FIX, 'light_desk_preview.png')).convert('RGB').crop(BOX)
    w, h = im.size
    big = im.resize((round(w * SCALE), round(h * SCALE)), Image.LANCZOS)
    os.makedirs(out, exist_ok=True)
    big.save(os.path.join(out, 'light_desk_preview.jpg'), quality=95)
    # truthCrop is in px of the sidecar's crop [0,120,...]; same top, 4 px further left
    dx = BOX[0] - side['crop'][0]
    dy = BOX[1] - side['crop'][1]
    truth = [[(x - dx) / w, (y - dy) / h] for x, y in side['truthCrop']]
    assert all(0 < u < 1 and 0 < v < 1 for u, v in truth), truth
    json.dump({'name': 'light_desk_preview', 'width': big.size[0], 'height': big.size[1], 'truth': truth,
               'source': 'test/fixtures/scanner/light_desk_preview.png cropped %s, x%.3f' % (BOX, SCALE)},
              open(os.path.join(out, 'light_desk_preview.json'), 'w'), indent=1)
    print(big.size, ' '.join('(%.4f, %.4f)' % tuple(p) for p in truth))


if __name__ == '__main__':
    main(sys.argv[1])
