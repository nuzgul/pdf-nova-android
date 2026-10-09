#!/usr/bin/env python3
"""Builds the Add Text font library: assets/fonts/library_manifest.json, assets/fonts/library/previews/*.ttf and
assets/fonts/library/LICENSES.txt (round 11, owner items 10-16).

Reproducible: `PYTHONUTF8=1 python tool/fonts/build_library.py` from the repo root (Python 3.12, fontTools >= 4.66, curl).
Downloads are cached in build/fonts_src/library/ (delete it to refetch). `--pin` moves GF_COMMIT to google/fonts main.

Sources, per face (weights 300-800, upright + italic, only the styles the family really has):
  1. a face the APK already ships (assets/fonts, assets/fonts/hf, assets/fonts/nova) -> "asset" (no download);
  2. a static TTF in the google/fonts GitHub repo, pinned to GF_COMMIT -> raw.githubusercontent.com URL;
  3. otherwise (variable-font-only families) Google's own static instance of that weight from the Google Fonts CSS2
     API (fonts.gstatic.com URLs are versioned and immutable). Nothing is instanced or emboldened here or in the app:
     a weight without a real face is simply not listed.
Every downloadable face is pinned by URL + SHA-256 + size; the app refuses bytes that do not match.

Checks per face: static (no fvar), OS/2 weight and italic flag as listed, Basic Latin (Latin families) or every Arabic
presentation form the app's shaper emits (lib/core/pdf/arabic_shape.dart, U+FE70-FEFF) for Arabic families, and
renamed PostScript names (novaPsName in lib/core/pdf/pdf_fonts.dart) distinct across the library.

Previews: one tiny subset per family (the sample text only, renamed "NovaPreview<n>" so no Reserved Font Name is kept
on a modified font), loaded by the picker on demand. Licences: OFL-1.1 / Apache-2.0 / UFL-1.0 per family.
"""
from __future__ import annotations

import hashlib
import io
import json
import re
import subprocess
import sys
import urllib.parse
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[2]
CACHE = ROOT / 'build/fonts_src/library'
OUT_MANIFEST = ROOT / 'assets/fonts/library_manifest.json'
OUT_DIR = ROOT / 'assets/fonts/library'
GF_COMMIT = '51303ca9e8ac9dcea7b12d307ba568fd0e6fcfca'  # google/fonts main, 2026-10-09
RAW = 'https://raw.githubusercontent.com/google/fonts'
METADATA_URL = 'https://fonts.google.com/metadata/fonts'

WEIGHTS = (300, 400, 500, 600, 700, 800)
STYLE = {300: 'Light', 400: 'Regular', 500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'}
SAMPLE_LATIN = 'The quick brown fox'
SAMPLE_ARABIC = 'نص تجريبي'

# Faces the APK already ships (Latin subsets made by build_fonts.py, or full files) -> reused, never downloaded.
A, HF, NV = 'assets/fonts', 'assets/fonts/hf', 'assets/fonts/nova'
BUNDLED: dict[str, dict[tuple[int, bool], str]] = {
    'Inter': {(400, False): f'{A}/Inter-Regular.ttf', (500, False): f'{A}/Inter-Medium.ttf', (600, False): f'{A}/Inter-SemiBold.ttf',
              (700, False): f'{A}/Inter-Bold.ttf', (400, True): f'{NV}/Inter-Italic.ttf', (700, True): f'{NV}/Inter-BoldItalic.ttf'},
    'Noto Naskh Arabic': {(400, False): f'{A}/NotoNaskhArabic-Regular.ttf'},
    'Arimo': {(400, False): f'{HF}/Arimo-Regular.ttf', (700, False): f'{HF}/Arimo-Bold.ttf'},
}
for fam, hf_upright, nv_italic in (('Roboto', True, True), ('Open Sans', True, True), ('Montserrat', True, True), ('Gelasio', True, True)):
    base = fam.replace(' ', '')
    BUNDLED[fam] = {(400, False): f'{HF}/{base}-Regular.ttf', (700, False): f'{HF}/{base}-Bold.ttf',
                    (400, True): f'{NV}/{base}-Italic.ttf', (700, True): f'{NV}/{base}-BoldItalic.ttf'}
BUNDLED['Lato'] = {(w, i): f'{HF}/Lato-{s}.ttf' for (w, i), s in {(400, False): 'Regular', (700, False): 'Bold', (400, True): 'Italic', (700, True): 'BoldItalic'}.items()}
for fam in ('Liberation Sans', 'Liberation Serif', 'Liberation Mono', 'Carlito', 'Caladea'):
    base = fam.replace(' ', '')
    BUNDLED[fam] = {(w, i): f'{NV}/{base}-{s}.ttf' for (w, i), s in {(400, False): 'Regular', (700, False): 'Bold', (400, True): 'Italic', (700, True): 'BoldItalic'}.items()}

# family, category, metric-compatible with (same advance widths), similar to (look only: NOT metric-compatible).
CATALOG: list[tuple[str, str, list[str], list[str]]] = [
    # Sans serif (owner item 11)
    ('Inter', 'sans', [], []),
    ('Roboto', 'sans', [], []),
    ('Open Sans', 'sans', [], ['Verdana', 'Tahoma']),
    ('Lato', 'sans', [], []),
    ('Montserrat', 'sans', [], []),
    ('Poppins', 'sans', [], []),
    ('Nunito', 'sans', [], []),
    ('Source Sans 3', 'sans', [], []),
    ('Work Sans', 'sans', [], []),
    ('Noto Sans', 'sans', [], ['Tahoma', 'Segoe UI']),
    ('Ubuntu', 'sans', [], ['Trebuchet MS']),
    ('Raleway', 'sans', [], []),
    # Document-compatible (same widths as the Office / PostScript core fonts)
    ('Liberation Sans', 'sans', ['Arial', 'Helvetica'], []),
    ('Arimo', 'sans', ['Arial', 'Helvetica'], []),
    ('Carlito', 'sans', ['Calibri'], []),
    # Serif
    ('Liberation Serif', 'serif', ['Times New Roman', 'Times'], []),
    ('Tinos', 'serif', ['Times New Roman', 'Times'], []),
    ('Gelasio', 'serif', ['Georgia'], []),
    ('Caladea', 'serif', ['Cambria'], []),
    ('Noto Serif', 'serif', [], []),
    ('Source Serif 4', 'serif', [], []),
    ('Merriweather', 'serif', [], []),
    ('Lora', 'serif', [], []),
    ('Libre Baskerville', 'serif', [], []),
    # Monospace
    ('Liberation Mono', 'mono', ['Courier New', 'Courier'], []),
    ('Cousine', 'mono', ['Courier New', 'Courier'], []),
    ('Roboto Mono', 'mono', [], []),
    ('Source Code Pro', 'mono', [], []),
    ('Noto Sans Mono', 'mono', [], []),
    # Arabic (kept only when every presentation form the shaper emits is in the cmap)
    ('Noto Naskh Arabic', 'arabic', [], []),
    ('Noto Sans Arabic', 'arabic', [], []),
    ('Noto Kufi Arabic', 'arabic', [], []),
    ('Amiri', 'arabic', [], []),
    ('Cairo', 'arabic', [], []),
    ('Tajawal', 'arabic', [], []),
    # Display / handwriting
    ('Playfair Display', 'display', [], []),
    ('Caveat', 'handwriting', [], []),
    ('Dancing Script', 'handwriting', [], []),
    ('Pacifico', 'handwriting', [], []),
    ('Great Vibes', 'handwriting', [], []),
]

NOT_ON_GOOGLE_FONTS = {
    'Liberation Sans': ('OFL-1.1', 'Copyright (c) 2012 Red Hat, Inc.', 'https://github.com/liberationfonts/liberation-fonts'),
    'Liberation Serif': ('OFL-1.1', 'Copyright (c) 2012 Red Hat, Inc.', 'https://github.com/liberationfonts/liberation-fonts'),
    'Liberation Mono': ('OFL-1.1', 'Copyright (c) 2012 Red Hat, Inc.', 'https://github.com/liberationfonts/liberation-fonts'),
}
LICENCE_DIRS = {'ofl': 'OFL-1.1', 'apache': 'Apache-2.0', 'ufl': 'UFL-1.0'}
LICENCE_TEXT_FILES = {'OFL-1.1': 'ofl/lato/OFL.txt', 'Apache-2.0': 'apache/tinos/LICENSE.txt', 'UFL-1.0': 'ufl/ubuntu/UFL.txt'}


def curl(url: str, dst: Path | None = None, head: bool = False, ua: str | None = None) -> bytes | int:
    args = ['curl', '-gsSL', '--retry', '3']
    if ua:
        args += ['-A', ua]
    if head:
        r = subprocess.run(args + ['-o', 'NUL' if sys.platform == 'win32' else '/dev/null', '-w', '%{http_code}', '-I', url], capture_output=True, text=True)
        return int(r.stdout.strip() or 0)
    r = subprocess.run(args + ['-f', url], capture_output=True)
    if r.returncode:
        raise RuntimeError(f'curl {url}: {r.stderr.decode(errors="replace")}')
    if dst:
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_bytes(r.stdout)
    return r.stdout


def cached(url: str, suffix: str = '.ttf') -> bytes:
    dst = CACHE / (hashlib.sha1(url.encode()).hexdigest() + suffix)
    if not dst.exists():
        print('  fetch', url)
        curl(url, dst)
    return dst.read_bytes()


def slug(family: str) -> str:
    return family.lower().replace(' ', '')


def nova_ps_name(ps: str) -> str:  # lib/core/pdf/pdf_fonts.dart novaPsName
    if ps.startswith('Nv'):
        return ps
    n = 'Nv' + ps.replace('-', '')
    return n[:len(ps)] if len(n) > len(ps) else n


def presentation_forms() -> set[int]:
    src = (ROOT / 'lib/core/pdf/arabic_shape.dart').read_text(encoding='utf-8')
    return {int(h, 16) for h in re.findall(r'0x(FE[7-9A-F][0-9A-F])', src)}


def inspect(data: bytes) -> TTFont:
    return TTFont(io.BytesIO(data), lazy=False)


def check_face(family: str, cat: str, w: int, italic: bool, font: TTFont, forms: set[int]) -> list[str]:
    problems = []
    if 'fvar' in font:
        problems.append('variable font')
    os2 = font['OS/2']
    if os2.usWeightClass != w:
        problems.append(f'usWeightClass {os2.usWeightClass} != {w}')
    is_italic = bool(os2.fsSelection & 1) or bool(font['head'].macStyle & 2)
    if is_italic != italic:
        problems.append(f'italic flag {is_italic} != {italic}')
    cmap = font.getBestCmap() or {}
    if cat == 'arabic':
        missing = sorted(forms - set(cmap))
        if missing:
            problems.append(f'{len(missing)} presentation forms missing (e.g. {", ".join(hex(m) for m in missing[:4])})')
    elif any(ord(ch) not in cmap for ch in 'ABCXYZabcxyz0123456789'):
        problems.append('Basic Latin incomplete')
    if os2.fsType & 0x0002 and not os2.fsType & 0x000C:
        problems.append('restricted-licence embedding')
    return problems


def css2_urls(family: str, styles: list[tuple[int, bool]]) -> dict[tuple[int, bool], str]:
    has_italic = any(i for _, i in styles)
    if has_italic:
        spec = 'ital,wght@' + ';'.join(f'{int(i)},{w}' for w, i in sorted(styles, key=lambda s: (s[1], s[0])))
    else:
        spec = 'wght@' + ';'.join(str(w) for w, _ in sorted(styles))
    url = f'https://fonts.googleapis.com/css2?family={urllib.parse.quote_plus(family)}:{spec}'
    css = curl(url, ua='curl/8.0').decode()
    out = {}
    for block in css.split('@font-face')[1:]:
        st = re.search(r'font-style:\s*(\w+)', block).group(1)
        wt = int(re.search(r'font-weight:\s*(\d+)', block).group(1))
        src = re.search(r'url\((https://fonts\.gstatic\.com/[^)]+\.ttf)\)', block)
        if not src:
            raise RuntimeError(f'{family}: no TTF in CSS2 answer')
        out[(wt, st == 'italic')] = src.group(1)
    return out


def metadata_pb(licence_dir: str, family: str) -> str:
    return cached(f'{RAW}/{GF_COMMIT}/{licence_dir}/{slug(family)}/METADATA.pb', '.pb').decode('utf-8')


def make_preview(data: bytes, family: str, index: int, arabic: bool) -> bytes:
    font = inspect(data)
    opts = subset.Options()
    opts.hinting = False
    opts.desubroutinize = True
    opts.name_IDs = [1, 2, 3, 4, 6]
    opts.notdef_outline = True
    opts.layout_features = ['*']
    s = subset.Subsetter(opts)
    s.populate(text=(SAMPLE_ARABIC if arabic else SAMPLE_LATIN) + ' ')
    s.subset(font)
    name = f'NovaPreview{index}'
    for rec in font['name'].names:
        if rec.nameID in (1, 3, 4, 6):
            rec.string = name
    for t in ('DSIG', 'STAT', 'meta'):
        if t in font:
            del font[t]
    buf = io.BytesIO()
    font.save(buf)
    return buf.getvalue()


def main() -> None:
    if '--pin' in sys.argv:
        sha = json.loads(curl('https://api.github.com/repos/google/fonts/commits/main'))['sha']
        print('google/fonts main =', sha, '-> edit GF_COMMIT')
        return
    forms = presentation_forms()
    meta = {f['family']: f for f in json.loads(cached(METADATA_URL, '.json'))['familyMetadataList']}
    families, licences, ps_seen = [], [], {}
    previews = OUT_DIR / 'previews'
    previews.mkdir(parents=True, exist_ok=True)
    for old in previews.glob('*.ttf'):
        old.unlink()
    for index, (family, cat, compatible, similar) in enumerate(CATALOG):
        print(family)
        bundled = BUNDLED.get(family, {})
        if family in NOT_ON_GOOGLE_FONTS:
            licence, copyright_, source = NOT_ON_GOOGLE_FONTS[family]
            styles = sorted(bundled)
        else:
            gf = meta[family]
            styles = sorted({(w, k.endswith('i')) for k in gf['fonts'] for w in [int(k.rstrip('i'))] if w in WEIGHTS})
            licence_dir = next(d for d in LICENCE_DIRS if curl(f'{RAW}/{GF_COMMIT}/{d}/{slug(family)}/METADATA.pb', head=True) == 200)
            licence = LICENCE_DIRS[licence_dir]
            pb = metadata_pb(licence_dir, family)
            copyright_ = re.search(r'copyright:\s*"((?:[^"\\]|\\.)*)"', pb).group(1).replace('\\"', '"').replace("\\'", "'")
            source = f'https://github.com/google/fonts/tree/{GF_COMMIT[:12]}/{licence_dir}/{slug(family)}'
        need = [s for s in styles if s not in bundled]
        gstatic = {}
        faces, regular = [], None
        for (w, italic) in styles:
            entry: dict = {'w': w, 'i': italic}
            if (w, italic) in bundled:
                asset = bundled[(w, italic)]
                data = (ROOT / asset).read_bytes()
                entry['asset'] = asset
            else:
                style = STYLE[w] + 'Italic' if italic else STYLE[w]
                if style == 'RegularItalic':
                    style = 'Italic'
                raw = f'{RAW}/{GF_COMMIT}/{licence_dir}/{slug(family)}/{family.replace(" ", "")}-{style}.ttf'
                url = raw if curl(raw, head=True) == 200 else None
                if url is None:
                    if not gstatic:
                        gstatic = css2_urls(family, need)
                    url = gstatic[(w, italic)]
                data = cached(url)
                entry['url'] = url
            font = inspect(data)
            problems = check_face(family, cat, w, italic, font, forms)
            # Subsets the app already ships (Latin only) are fine for Latin text; downloaded faces must pass every check.
            if problems and not (('asset' in entry) and problems == ['Basic Latin incomplete']):
                print(f'  SKIP {w}{"i" if italic else ""}: {"; ".join(problems)}')
                continue
            ps = font['name'].getDebugName(6) or f'{family.replace(" ", "")}-{STYLE[w]}'
            nova = nova_ps_name(ps)
            if nova in ps_seen and ps_seen[nova] != (family, w, italic):
                raise SystemExit(f'renamed PostScript name collision: {nova} ({family} {w} {italic} vs {ps_seen[nova]})')
            ps_seen[nova] = (family, w, italic)
            entry.update({'ps': ps, 'bytes': len(data), 'sha256': hashlib.sha256(data).hexdigest(), 'glyphs': len(font.getGlyphOrder())})
            faces.append(entry)
            if regular is None or abs(w - 400) + (100 if italic else 0) < abs(regular[0] - 400) + (100 if regular[1] else 0):
                regular = (w, italic, data)
        if not faces:
            print(f'  DROPPED {family}: no usable face')
            continue
        preview_path = f'assets/fonts/library/previews/{slug(family)}.ttf'
        (ROOT / preview_path).write_bytes(make_preview(regular[2], family, index, cat == 'arabic'))
        families.append({
            'name': family, 'category': cat, 'licence': licence, 'copyright': copyright_, 'source': source,
            'compatible': compatible, 'similar': similar, 'preview': preview_path, 'faces': faces,
        })
        licences.append((family, licence, copyright_, source))
        print(f'  {len(faces)} faces ({sum(1 for f in faces if "asset" in f)} bundled)')

    manifest = {'version': 1, 'googleFontsCommit': GF_COMMIT, 'families': families}
    text = json.dumps(manifest, ensure_ascii=False, indent=1)
    # One face per line keeps the file short and diffs readable.
    text = re.sub(r'\{\n\s+("w": [^}]*?)\n\s+\}', lambda m: '{' + re.sub(r'\n\s+', ' ', m.group(1)) + '}', text)
    OUT_MANIFEST.write_text(text + '\n', encoding='utf-8', newline='\n')

    parts = ['Fonts of the PDF NOVA font library (Add Text). Faces marked bundled ship in the app; the others are downloaded on',
             'first use from the pinned google/fonts repository or Google Fonts (fonts.gstatic.com), unmodified, and verified by',
             'SHA-256. The picker previews use tiny renamed subsets ("NovaPreview<n>") of the same fonts. Built by',
             'tool/fonts/build_library.py.', '']
    for family, licence, copyright_, source in licences:
        parts.append(f'{family} - {licence} - {copyright_} ({source})')
    for licence, path in LICENCE_TEXT_FILES.items():
        if any(l == licence for _, l, _, _ in licences):
            text = cached(f'{RAW}/{GF_COMMIT}/{path}', '.txt').decode('utf-8', errors='replace')
            if licence == 'OFL-1.1':  # the licence text without the sample family's copyright header
                text = text[text.index('This Font Software is licensed'):]
            parts += ['', '=' * 70, licence, '=' * 70, text.strip()]
    (OUT_DIR / 'LICENSES.txt').write_text('\n'.join(parts) + '\n', encoding='utf-8', newline='\n')

    faces = [f for fam in families for f in fam['faces']]
    print(f'{len(families)} families, {len(faces)} faces: {sum(1 for f in faces if "asset" in f)} bundled, '
          f'{sum(1 for f in faces if "url" in f)} downloadable ({sum(f["bytes"] for f in faces if "url" in f) / 1e6:.1f} MB), '
          f'previews {sum(p.stat().st_size for p in previews.glob("*.ttf")) / 1e3:.0f} KB')


if __name__ == '__main__':
    main()
