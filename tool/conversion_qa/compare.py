"""Compares the rendered pages of a reference PDF with a converted one and writes a Markdown report + side-by-side PNGs.

Input layout (written by test/core/conversion_visual_test.dart): <qa_dir>/<case>/meta.json, ref-<n>.png, out-<n>.png
(110 dpi RGB), ref-<n>.json, out-<n>.json (word boxes in pt, top-left origin: {"width","height","words":[{"t","x","y","w","h","s"}]}).
Usage: python tool/conversion_qa/compare.py <qa_dir> [--out report.md]

Metrics per case: page count equality, page size within 1 pt, per-page normalised cross-correlation of 50-dpi greyscale
(1 = identical ink layout), colour-histogram similarity (1 - L1/2 of 8x8x8 RGB histograms), word recall (reference words
whose text appears in the output), median centre offset in pt of the matched words, and font-size agreement (matched
words whose size is within 10 %). Only PIL and numpy are needed."""
import json
import os
import re
import sys
from statistics import median

import numpy as np
from PIL import Image, ImageDraw

RENDER_DPI = 110
NCC_DPI = 50


def grey50(im):
    s = NCC_DPI / RENDER_DPI
    g = im.convert('L').resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.BILINEAR)
    return np.asarray(g, dtype=np.float32)


def ncc(a, b):
    """Normalised cross-correlation of two greyscale arrays; the smaller is padded with white to the larger size."""
    h, w = max(a.shape[0], b.shape[0]), max(a.shape[1], b.shape[1])
    pa, pb = np.full((h, w), 255, np.float32), np.full((h, w), 255, np.float32)
    pa[:a.shape[0], :a.shape[1]] = a
    pb[:b.shape[0], :b.shape[1]] = b
    pa, pb = pa - pa.mean(), pb - pb.mean()
    d = np.sqrt((pa * pa).sum() * (pb * pb).sum())
    return float((pa * pb).sum() / d) if d > 0 else (1.0 if np.allclose(a, b) else 0.0)


def hist_sim(a, b):
    def h(im):
        q = (np.asarray(im.convert('RGB'), dtype=np.uint16) >> 5).reshape(-1, 3)
        idx = q[:, 0] * 64 + q[:, 1] * 8 + q[:, 2]
        return np.bincount(idx, minlength=512).astype(np.float64) / idx.size
    return float(1 - np.abs(h(a) - h(b)).sum() / 2)


def norm(t):
    return re.sub(r'[\W_]+', '', t, flags=re.UNICODE).lower()


def words_metric(ref, out):
    """Greedy nearest-match of reference words to output words with the same normalised text."""
    rw = [w for w in ref['words'] if norm(w['t'])]
    ow = [w for w in out['words'] if norm(w['t'])]
    by_text = {}
    for i, w in enumerate(ow):
        by_text.setdefault(norm(w['t']), []).append(i)
    used, offsets, size_ok = set(), [], 0
    for w in rw:
        cands = [i for i in by_text.get(norm(w['t']), []) if i not in used]
        if not cands:
            continue
        cx, cy = w['x'] + w['w'] / 2, w['y'] + w['h'] / 2
        best = min(cands, key=lambda i: (ow[i]['x'] + ow[i]['w'] / 2 - cx) ** 2 + (ow[i]['y'] + ow[i]['h'] / 2 - cy) ** 2)
        used.add(best)
        o = ow[best]
        offsets.append(((o['x'] + o['w'] / 2 - cx) ** 2 + (o['y'] + o['h'] / 2 - cy) ** 2) ** .5)
        if w['s'] > 0 and abs(o['s'] - w['s']) <= .1 * w['s']:
            size_ok += 1
    n = len(rw)
    return (len(offsets) / n if n else 1.0, median(offsets) if offsets else None, size_ok / len(offsets) if offsets else None, n)


def side_by_side(ref_im, out_im, path, label):
    h = max(ref_im.height, out_im.height) + 24
    im = Image.new('RGB', (ref_im.width + out_im.width + 12, h), (200, 200, 200))
    im.paste(ref_im, (0, 24))
    im.paste(out_im, (ref_im.width + 12, 24))
    d = ImageDraw.Draw(im)
    d.text((4, 4), 'reference (Office)  ' + label, fill=(0, 0, 0))
    d.text((ref_im.width + 16, 4), 'converted', fill=(0, 0, 0))
    im.save(path, optimize=True)


def compare_case(case_dir):
    meta = json.load(open(os.path.join(case_dir, 'meta.json'), encoding='utf-8'))
    if meta.get('error'):
        return {'case': os.path.basename(case_dir), 'error': meta['error'], 'direction': meta.get('direction', '')}
    rs, os_ = meta['ref_sizes'], meta['out_sizes']
    n = min(len(rs), len(os_))
    bad = next(((a, b) for a, b in zip(rs, os_) if abs(a[0] - b[0]) > 1 or abs(a[1] - b[1]) > 1), None)
    sizes_ok = len(rs) == len(os_) and bad is None
    pages, pngs = [], []
    for i in range(1, n + 1):
        ref_im = Image.open(os.path.join(case_dir, f'ref-{i}.png')).convert('RGB')
        out_im = Image.open(os.path.join(case_dir, f'out-{i}.png')).convert('RGB')
        rj = json.load(open(os.path.join(case_dir, f'ref-{i}.json'), encoding='utf-8'))
        oj = json.load(open(os.path.join(case_dir, f'out-{i}.json'), encoding='utf-8'))
        recall, off, sz, nw = words_metric(rj, oj)
        pages.append({'page': i, 'ncc': ncc(grey50(ref_im), grey50(out_im)), 'hist': hist_sim(ref_im, out_im), 'recall': recall, 'offset': off, 'size_ok': sz, 'words': nw})
        png = os.path.join(case_dir, f'side-{i}.png')
        side_by_side(ref_im, out_im, png, f'{os.path.basename(case_dir)} p{i}')
        pngs.append(png)
    return {'case': os.path.basename(case_dir), 'direction': meta.get('direction', ''), 'ref_pages': len(rs), 'out_pages': len(os_), 'sizes_ok': sizes_ok,
            'size_mismatch': None if bad is None else f'{round(bad[0][0])}x{round(bad[0][1])}->{round(bad[1][0])}x{round(bad[1][1])}', 'pages': pages, 'pngs': pngs}


def fmt(v, pct=False):
    if v is None:
        return '-'
    return f'{v * 100:.0f} %' if pct else f'{v:.2f}'


def report(results):
    lines = ['| case | direction | pages ref/out | size ±1 pt | NCC (50 dpi) | colour hist | word recall | median offset pt | size agree | side-by-side |', '|---|---|---|---|---|---|---|---|---|---|']
    for r in results:
        if r.get('error'):
            lines.append(f"| {r['case']} | {r['direction']} | – | – | – | – | – | – | – | FAILED: {r['error']} |")
            continue
        p = r['pages']
        avg = lambda k: (sum(x[k] for x in p if x[k] is not None) / len([x for x in p if x[k] is not None])) if any(x[k] is not None for x in p) else None
        offs = [x['offset'] for x in p if x['offset'] is not None]
        size = 'ok' if r['sizes_ok'] else ('NO ' + (r['size_mismatch'] or 'page count'))
        lines.append(f"| {r['case']} | {r['direction']} | {r['ref_pages']}/{r['out_pages']} | {size} | {fmt(avg('ncc'))} | {fmt(avg('hist'))} | {fmt(avg('recall'), True)} | "
                     f"{fmt(median(offs)) if offs else '-'} | {fmt(avg('size_ok'), True)} | {', '.join(os.path.relpath(x, start=os.getcwd()).replace(os.sep, '/') for x in r['pngs'])} |")
    return '\n'.join(lines)


def main(argv):
    qa = argv[1]
    out = argv[argv.index('--out') + 1] if '--out' in argv else os.path.join(qa, 'report.md')
    cases = sorted(d for d in os.listdir(qa) if os.path.isfile(os.path.join(qa, d, 'meta.json')))
    results = [compare_case(os.path.join(qa, c)) for c in cases]
    md = report(results)
    with open(out, 'w', encoding='utf-8') as f:
        f.write(md + '\n')
    with open(os.path.join(qa, 'report.json'), 'w', encoding='utf-8') as f:
        json.dump(results, f, indent=1, ensure_ascii=False)
    print(md)


if __name__ == '__main__':
    main(sys.argv)
