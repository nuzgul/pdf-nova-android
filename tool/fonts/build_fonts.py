#!/usr/bin/env python3
"""Builds the bundled font registry assets/fonts/nova/ (fonts, manifest.json, LICENSES.txt).

Reproducible: `python tool/fonts/build_fonts.py` from the repo root (needs Python 3.12, fontTools >= 4.66, curl).
Downloads are cached in build/fonts_src/ (delete it to refetch). Pin changes: edit SOURCES below.

Pipeline per face: download -> (variable fonts only) instance Regular 400 / Bold 700 / Italic / BoldItalic with
fontTools.varLib.instancer -> subset to the Latin set below with fontTools.subset (keeps cmap/name/OS/2/post/hhea/hmtx,
kern/liga/calt/... layout features, drops hinting) -> assets/fonts/nova/<Family>-<Style>.ttf.
Fonts already shipped in assets/fonts/hf/ (Regular/Bold Latin subsets) are listed in the manifest but not rebuilt.

Why these families: Liberation Sans/Serif/Mono share advance widths with Arial/Helvetica, Times New Roman and Courier New;
Carlito with Calibri; Caladea with Cambria; Gelasio with Georgia. Text re-set in them keeps its line breaks and bounding box.
"""
from __future__ import annotations

import io
import json
import subprocess
import sys
import tarfile
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/fonts/nova'
HF = ROOT / 'assets/fonts/hf'
CACHE = ROOT / 'build/fonts_src'
GF = 'https://raw.githubusercontent.com/google/fonts/main/ofl'
LIBERATION_TGZ = 'https://github.com/liberationfonts/liberation-fonts/files/7261482/liberation-fonts-ttf-2.1.5.tar.gz'

# Latin subset: Basic Latin, Latin-1, Latin Ext-A, spacing modifiers (ˆ ˇ ˘ ˙ ˚ ˛ ˜ ˝), General Punctuation,
# Currency Symbols (€ …), ™ № Ω, minus, bullets • ◦ ▪, fi/fl. × ÷ © ® are in Latin-1.
UNICODES = ('U+0020-007E,U+00A0-00FF,U+0100-017F,U+02C6-02C7,U+02D8-02DD,U+2000-206F,U+20A0-20CF,'
            'U+2116,U+2122,U+2126,U+2212,U+25AA,U+25E6,U+FB01-FB02')

STYLES = {'Regular': (400, False), 'Bold': (700, False), 'Italic': (400, True), 'BoldItalic': (700, True)}

# family -> (aliases (metric-compatible names seen in PDF BaseFont / Office font names), serif, mono, licence tag)
FAMILIES = {
    'Liberation Sans': (['Arial', 'ArialMT', 'Helvetica', 'Helvetica Neue', 'HelveticaNeue', 'Arimo', 'Liberation Sans'], False, False, 'OFL'),
    'Liberation Serif': (['Times New Roman', 'TimesNewRoman', 'TimesNewRomanPSMT', 'Times', 'Times-Roman', 'Tinos', 'Liberation Serif'], True, False, 'OFL'),
    'Liberation Mono': (['Courier New', 'CourierNew', 'CourierNewPSMT', 'Courier', 'Cousine', 'Liberation Mono'], False, True, 'OFL'),
    'Carlito': (['Calibri', 'Carlito'], False, False, 'OFL'),
    'Caladea': (['Cambria', 'Caladea'], True, False, 'OFL'),
    'Gelasio': (['Georgia', 'Gelasio'], True, False, 'OFL'),
    'Roboto': (['Roboto'], False, False, 'OFL'),
    'Open Sans': (['Open Sans', 'OpenSans'], False, False, 'OFL'),
    'Montserrat': (['Montserrat'], False, False, 'OFL'),
    'Lato': (['Lato'], False, False, 'OFL'),
    'Inter': (['Inter'], False, False, 'OFL'),
}

# (family, style) -> source. 'static': URL of a static TTF; 'vf': (URL of the variable font, axis location).
# Liberation files come from the tarball (handled separately).
SOURCES: dict[tuple[str, str], tuple] = {}
for fam, repo in (('Carlito', 'carlito/main'), ('Caladea', 'caladea/master')):
    for st in STYLES:
        SOURCES[(fam, st)] = ('static', f'https://raw.githubusercontent.com/googlefonts/{repo}/fonts/ttf/{fam}-{st}.ttf')
for st in ('Italic', 'BoldItalic'):
    w = STYLES[st][0]
    SOURCES[('Gelasio', st)] = ('vf', f'{GF}/gelasio/Gelasio-Italic[wght].ttf', {'wght': w})
    SOURCES[('Roboto', st)] = ('vf', f'{GF}/roboto/Roboto-Italic[wdth,wght].ttf', {'wght': w, 'wdth': 100})
    SOURCES[('Open Sans', st)] = ('vf', f'{GF}/opensans/OpenSans-Italic[wdth,wght].ttf', {'wght': w, 'wdth': 100})
    SOURCES[('Montserrat', st)] = ('vf', f'{GF}/montserrat/Montserrat-Italic[wght].ttf', {'wght': w})
    # Inter: the google/fonts copy is the official rsms release (Inter 4.x); the GitHub release zip is ~100 MB.
    SOURCES[('Inter', st)] = ('vf', f'{GF}/inter/Inter-Italic[opsz,wght].ttf', {'wght': w, 'opsz': 14})

# Faces already shipped as Latin subsets for header/footer: listed in the manifest, never rebuilt.
HF_FACES = {(f, s): HF / f'{f.replace(" ", "")}-{s}.ttf' for f in ('Gelasio', 'Roboto', 'Open Sans', 'Montserrat', 'Lato') for s in ('Regular', 'Bold')}
# Lato's italics too ship unmodified from google/fonts (OFL with Reserved Font Name "Lato": a subset may not keep the name).
HF_FACES.update({('Lato', s): HF / f'Lato-{s}.ttf' for s in ('Italic', 'BoldItalic')})

LICENCE_URLS = {
    'Liberation': 'https://raw.githubusercontent.com/liberationfonts/liberation-fonts/main/LICENSE',
    'Carlito': 'https://raw.githubusercontent.com/googlefonts/carlito/main/OFL.txt',
    'Caladea': 'https://raw.githubusercontent.com/googlefonts/caladea/master/OFL.txt',
    'Gelasio': f'{GF}/gelasio/OFL.txt',
    'Roboto': f'{GF}/roboto/OFL.txt',
    'Open Sans': f'{GF}/opensans/OFL.txt',
    'Montserrat': f'{GF}/montserrat/OFL.txt',
    'Lato': f'{GF}/lato/OFL.txt',
    'Inter': f'{GF}/inter/OFL.txt',
}


def fetch(url: str, name: str | None = None) -> Path:
    CACHE.mkdir(parents=True, exist_ok=True)
    dst = CACHE / (name or url.rsplit('/', 1)[1])
    if not dst.exists():
        print('  fetch', url)
        subprocess.run(['curl', '-gfsSL', '-o', str(dst), url], check=True)
    return dst


def liberation_face(fam: str, st: str) -> Path:
    tgz = fetch(LIBERATION_TGZ)
    name = f'{fam.replace(" ", "")}-{st}.ttf'
    dst = CACHE / name
    if not dst.exists():
        with tarfile.open(tgz) as tf:
            member = next(m for m in tf.getmembers() if m.name.endswith('/' + name))
            dst.write_bytes(tf.extractfile(member).read())
    return dst


def set_names(font: TTFont, fam: str, st: str) -> None:
    """Deterministic name table (instancer output otherwise keeps the VF's names)."""
    sub = {'Regular': 'Regular', 'Bold': 'Bold', 'Italic': 'Italic', 'BoldItalic': 'Bold Italic'}[st]
    ps = f'{fam.replace(" ", "")}-{st}'
    full = fam if st == 'Regular' else f'{fam} {sub}'
    name = font['name']
    for rec in list(name.names):
        if rec.nameID in (1, 2, 3, 4, 6, 16, 17) and rec.platformID not in (1, 3):
            name.names.remove(rec)
    for pid, eid, lid in ((3, 1, 0x409), (1, 0, 0)):
        name.setName(fam, 1, pid, eid, lid)
        name.setName(sub, 2, pid, eid, lid)
        name.setName(f'{ps};nova', 3, pid, eid, lid)
        name.setName(full, 4, pid, eid, lid)
        name.setName(ps, 6, pid, eid, lid)
        name.removeNames(nameID=16, platformID=pid)
        name.removeNames(nameID=17, platformID=pid)


def build_face(fam: str, st: str, src: Path, instance: dict | None, out: Path) -> None:
    font = TTFont(src, recalcTimestamp=False)  # reproducible output (head.modified kept from the source)
    if instance is not None:
        font = instancer.instantiateVariableFont(font, instance, updateFontNames=False)
        set_names(font, fam, st)
        w, it = STYLES[st]
        font['OS/2'].usWeightClass = w
        font['OS/2'].fsSelection = (font['OS/2'].fsSelection & ~0x261) | (0x20 if w == 700 else 0) | (0x1 if it else 0) | (0x40 if st == 'Regular' else 0)
        font['head'].macStyle = (0x1 if w == 700 else 0) | (0x2 if it else 0)
        if it and font['post'].italicAngle == 0:  # post has no variation data; keep a plausible slant for consumers that read it
            font['post'].italicAngle = -10.0
    opts = subset.Options()
    opts.hinting = False
    opts.name_IDs = ['*']
    opts.name_legacy = True
    opts.name_languages = ['*']
    opts.notdef_outline = True
    opts.glyph_names = False
    opts.layout_features = ['kern', 'liga', 'clig', 'calt', 'ccmp', 'locl', 'mark', 'mkmk', 'rlig', 'frac', 'ordn']
    s = subset.Subsetter(opts)
    s.populate(unicodes=subset.parse_unicodes(UNICODES))
    s.subset(font)
    out.parent.mkdir(parents=True, exist_ok=True)
    font.save(out)


def describe(fam: str, st: str, path: Path) -> dict:
    t = TTFont(path)
    os2, head, hhea = t['OS/2'], t['head'], t['hhea']
    aliases, serif, mono, _ = FAMILIES[fam]
    w, it = STYLES[st]
    return {
        'family': fam, 'style': st, 'aliases': aliases, 'psName': t['name'].getDebugName(6),
        'weight': w, 'italic': it, 'mono': mono or bool(t['post'].isFixedPitch), 'serif': serif,
        'unitsPerEm': head.unitsPerEm, 'ascender': hhea.ascent, 'descender': hhea.descent,
        'capHeight': getattr(os2, 'sCapHeight', 0), 'xHeight': getattr(os2, 'sxHeight', 0), 'avgCharWidth': os2.xAvgCharWidth,
        'usWeightClass': os2.usWeightClass, 'usWidthClass': os2.usWidthClass, 'glyphCount': len(t.getGlyphOrder()),
        'asset': path.relative_to(ROOT).as_posix(), 'bytes': path.stat().st_size,
    }


def write_licenses() -> None:
    parts = ['Fonts bundled with PDF NOVA for the PDF editor and Office->PDF rendering (assets/fonts/nova/).',
             'All faces are subset to Latin characters; variable sources are instanced to Regular/Bold/Italic/Bold Italic.',
             'Built by tool/fonts/build_fonts.py. Each family is licensed under the SIL Open Font License 1.1 (text per family below).',
             '']
    attribution = {
        'Liberation': 'Liberation Sans, Liberation Serif, Liberation Mono 2.1.5 - Copyright (c) 2012 Red Hat, Inc. (https://github.com/liberationfonts/liberation-fonts)',
        'Carlito': 'Carlito - Copyright (c) 2010-2013 tyPoland Lukasz Dziedzic; Google Fonts build (https://github.com/googlefonts/carlito)',
        'Caladea': 'Caladea - Copyright (c) 2011-2012 Carrois Type Design; Google Fonts build (https://github.com/googlefonts/caladea)',
        'Gelasio': 'Gelasio - Copyright 2016 The Gelasio Project Authors (https://github.com/SorkinType/Gelasio)',
        'Roboto': 'Roboto - Copyright 2011 The Roboto Project Authors (https://github.com/googlefonts/roboto-3-classic)',
        'Open Sans': 'Open Sans - Copyright 2020 The Open Sans Project Authors (https://github.com/googlefonts/opensans)',
        'Montserrat': 'Montserrat - Copyright 2011 The Montserrat Project Authors (https://github.com/JulietaUla/Montserrat)',
        'Lato': 'Lato - Copyright (c) 2010-2014 by tyPoland Lukasz Dziedzic (team@latofonts.com)',
        'Inter': 'Inter - Copyright 2020 The Inter Project Authors (https://github.com/rsms/inter)',
    }
    for key, url in LICENCE_URLS.items():
        text = fetch(url, f'LICENSE-{key.replace(" ", "")}.txt').read_text(encoding='utf-8', errors='replace')
        parts += ['=' * 70, key, '=' * 70, attribution[key], '', text.strip(), '']
    (OUT / 'LICENSES.txt').write_text('\n'.join(parts), encoding='utf-8')


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    faces: list[tuple[str, str, Path]] = []
    for fam in ('Liberation Sans', 'Liberation Serif', 'Liberation Mono'):
        for st in STYLES:
            out = OUT / f'{fam.replace(" ", "")}-{st}.ttf'
            print(fam, st)
            build_face(fam, st, liberation_face(fam, st), None, out)
            faces.append((fam, st, out))
    for (fam, st), src in SOURCES.items():
        out = OUT / f'{fam.replace(" ", "")}-{st}.ttf'
        print(fam, st)
        if src[0] == 'static':
            build_face(fam, st, fetch(src[1]), None, out)
        else:
            build_face(fam, st, fetch(src[1]), src[2], out)
        faces.append((fam, st, out))
    for (fam, st), path in HF_FACES.items():
        faces.append((fam, st, path))
    manifest = {'fonts': sorted((describe(f, s, p) for f, s, p in faces), key=lambda d: (d['family'], d['weight'], d['italic']))}
    (OUT / 'manifest.json').write_text(json.dumps(manifest, indent=1, ensure_ascii=False) + '\n', encoding='utf-8')
    write_licenses()
    new = sum(p.stat().st_size for p in OUT.iterdir())
    print(f'{len(manifest["fonts"])} faces in manifest; assets/fonts/nova = {new / 1024:.0f} KB')
    return 0 if new <= 3 * 1024 * 1024 else 1


if __name__ == '__main__':
    sys.exit(main())
