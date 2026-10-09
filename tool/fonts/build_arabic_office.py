#!/usr/bin/env python3
"""Builds assets/fonts/NotoSansArabic-ExtraCondensed.ttf, the Arabic face of Office -> PDF (officeArabicAsset).

Noto Sans Arabic (SIL OFL 1.1, no Reserved Font Name) from google/fonts, variable font instanced at wdth 62.5 (upstream's
"ExtraCondensed" style) / wght 400: its Arabic lines are as wide as Arial's (Word's default Arabic face), measured with HarfBuzz and
in the converted PDFs (docs/round10/progress_arabic.md). Not subset: the app shapes Arabic itself and needs the U+FB50-FEFC forms.
Usage (repo root, fontTools >= 4.66): python tool/fonts/build_arabic_office.py
"""
import urllib.request
from io import BytesIO
from pathlib import Path

from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

URL = 'https://raw.githubusercontent.com/google/fonts/main/ofl/notosansarabic/NotoSansArabic%5Bwdth%2Cwght%5D.ttf'
OUT = Path(__file__).resolve().parents[2] / 'assets/fonts/NotoSansArabic-ExtraCondensed.ttf'

vf = TTFont(BytesIO(urllib.request.urlopen(URL).read()))
instantiateVariableFont(vf, {'wght': 400, 'wdth': 62.5}, inplace=True, updateFontNames=True)
vf.save(OUT)
print(OUT, OUT.stat().st_size, 'bytes')
