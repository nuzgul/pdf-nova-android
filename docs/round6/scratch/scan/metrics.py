"""Scanner device retest metrics from r6/scan/dev/<poster>/: live gate, auto-capture, crop corner error against the
poster truth (mapped into the upright camera frame by tool/emu_scan.sh), background left in the crop, output paper
whiteness / uniformity, ink contrast, readability (OCR word recall logged by the device test)."""
import json
import os
import re
import sys

import numpy as np
from PIL import Image, ImageDraw

DEV = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'dev')
PT = re.compile(r'\((-?[\d.]+), (-?[\d.]+)\)')


def quad(line):
    pts = [(float(a), float(b)) for a, b in PT.findall(line)]
    return pts[:4] if len(pts) >= 4 else None


def mask(q, w=720, h=960):
    im = Image.new('L', (w, h), 0)
    ImageDraw.Draw(im).polygon([(x * w, y * h) for x, y in q], fill=1)
    return np.asarray(im, dtype=bool)


def output_metrics(path):
    g = np.asarray(Image.open(path).convert('L'), dtype=np.float32)
    h, w = g.shape
    m = int(min(h, w) * .03)  # the outermost 3 % (cut edge) is not judged
    g = g[m:h - m, m:w - m]
    h, w = g.shape
    cells = []
    cs = max(16, w // 24)
    for y in range(0, h - cs + 1, cs):
        for x in range(0, w - cs + 1, cs):
            c = g[y:y + cs, x:x + cs]
            cells.append(np.percentile(c, 90))  # the paper level of the cell (ink is the dark minority)
    cells = np.array(cells)
    paper = float(np.median(cells))
    p5 = float(np.percentile(cells, 5))
    ink = float(np.percentile(g, 1.5))
    return round(paper), round(p5), round(paper - ink)


def row(name):
    d = os.path.join(DEV, name)
    log = open(os.path.join(d, 'test.log'), encoding='utf-8', errors='replace').read() if os.path.exists(os.path.join(d, 'test.log')) else ''
    r = {'poster': name}
    truth = None
    tp = os.path.join(d, 'emu_poster_truth.json')
    if os.path.exists(tp):
        truth = json.load(open(tp))['truth']
    confs = [float(m.group(1)) for m in re.finditer(r'conf (\d\.\d+) stable', log)]
    r['live_conf_max'] = max(confs) if confs else None
    m = re.search(r'AUTO-CAPTURE fired ≈ ([\d.]+) s', log)
    r['auto'] = f'{m.group(1)} s' if m else ('no' if 'NO AUTO-CAPTURE' in log else '?')
    m = re.search(r'crop quad (Quad.*?) autoDetected', log)
    crop = quad(m.group(1)) if m else None
    if crop and truth:
        # % of the long edge of the upright 960x1280 photo
        err = max(np.hypot((cx - tx) * 960, (cy - ty) * 1280) for (cx, cy), (tx, ty) in zip(crop, truth)) / 1280 * 100
        r['crop_err_pct'] = round(err, 2)
        cm, tm = mask(crop), mask(truth)
        r['bg_pct'] = round(100 * (cm & ~tm).sum() / max(1, cm.sum()), 2)
        r['cut_pct'] = round(100 * (tm & ~cm).sum() / max(1, tm.sum()), 2)
    m = re.search(r'processed page (\d+)\D(\d+) in (\d+) ms', log)
    if m:
        r['out'] = f'{m.group(1)}x{m.group(2)}'
        r['aspect_err_pct'] = round(100 * abs(int(m.group(2)) / int(m.group(1)) / 2 ** .5 - 1), 1)  # A4 page: perspective undone
        r['process_ms'] = int(m.group(3))
    out = os.path.join(d, 'scan_out.jpg')
    if os.path.exists(out) and os.path.getsize(out) > 1000:
        r['paper'], r['paper_p5'], r['ink_contrast'] = output_metrics(out)
    m = re.search(r'READABILITY (\w+): ([\d.]+) % of (\d+) words', log)
    if m:
        r['readability'] = f'{m.group(2)} % of {m.group(3)} words'
    m = re.search(r'the unprocessed photo: ([\d.]+) %', log)
    if m:
        r['photo_readability'] = f'{m.group(1)} %'
    r['result'] = 'pass' if 'All tests passed' in log else ('FAIL' if log else 'not run')
    return r


if __name__ == '__main__':
    names = sys.argv[1:] or sorted(os.listdir(DEV))
    rows = [row(n) for n in names if os.path.isdir(os.path.join(DEV, n))]
    keys = ['poster', 'live_conf_max', 'auto', 'crop_err_pct', 'bg_pct', 'cut_pct', 'out', 'aspect_err_pct', 'process_ms', 'paper', 'paper_p5', 'ink_contrast', 'readability', 'photo_readability', 'result']
    print('| ' + ' | '.join(keys) + ' |')
    print('|' + '---|' * len(keys))
    for r in rows:
        print('| ' + ' | '.join(str(r.get(k, '-')) for k in keys) + ' |')
