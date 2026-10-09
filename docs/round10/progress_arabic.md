# Round 10 - Arabic font for Office -> PDF (agent "arabic")

Owner decision 2026-10-09: a free OFL Arabic font may be downloaded to improve DOCX/PPTX -> PDF Arabic (Word sets Arabic in Arial's own
Arabic glyphs; the app used Noto Naskh Arabic, ~9 % wider).

## 1. Measurement (HarfBuzz advance width, total / Arial; Arial = C:\Windows\Fonts\arial.ttf, read for measuring only)
Method check: Arial shaped by HarfBuzz at 24 pt gives 212.71 pt for the PPTX fixture title; Word's own PDF has 212.74 pt.
Texts: the two Arabic fixture strings (docx_text_styles sentence, pptx_agenda title) and a 40-string corpus from tool/l10n/ar_*.json
(Arabic words only; with and without diacritics).

| font (all OFL, google/fonts) | docx sentence | pptx title | UI corpus | note |
|---|---|---|---|---|
| Arial | 1.000 | 1.000 | 1.000 | reference |
| Noto Naskh Arabic (current) | 1.093 | 1.079 | 1.089 | |
| Noto Sans Arabic wdth 100 | 1.192 | 1.193 | 1.213 | |
| Noto Sans Arabic wdth 87.5 (SemiCondensed) | 1.121 | 1.124 | 1.141 | |
| Noto Sans Arabic wdth 75 (Condensed) | 1.057 | 1.061 | 1.076 | |
| Noto Sans Arabic wdth 62.5 (ExtraCondensed) | 0.999 | 1.005 | 1.018 | named instance of the variable font |
| Vazirmatn | 1.207 | 1.215 | 1.211 | |
| IBM Plex Sans Arabic | 1.130 | 1.138 | 1.133 | Reserved Font Name "Plex" |
| Tajawal / Almarai / Cairo | 1.23 / 1.23 / 1.25 | 1.26 / 1.26 / 1.25 | 1.25 / 1.23 / 1.24 | |
| Rubik / Alexandria / Changa / Readex Pro / Noto Kufi / Zain | 1.25 - 1.41 | | | too wide |
| Mada | 1.071 | 1.066 | 1.069 | no U+FE70-FEFC presentation forms -> unusable with the app's shaper |
| Amiri | 1.030 | 1.001 | 1.011 | calligraphic Naskh, line pitch 1.76 em; U+FE73 missing |
| Markazi Text / Harmattan | 0.97 / 0.93 | | 0.96 / 0.96 | no presentation forms -> unusable |

The app shapes Arabic itself (package:pdf `arabic.convert` -> U+FB50-FDFF / U+FE70-FEFF code points via the font's cmap), so the face
must carry those code points: Noto Sans Arabic has all 315 code points the shaper can emit; Mada, Markazi, Harmattan do not.
No candidate is narrower than Naskh *and* a sans of Arial's style *and* shaper-compatible except Noto Sans Arabic; only its width axis
brings it to Arial's width (wdth 62.5 = the upstream "ExtraCondensed" style).

## 2. Choice
Noto Sans Arabic (OFL, no Reserved Font Name -> may be instanced), variable font at wdth 62.5 / wght 400 = upstream's "ExtraCondensed"
style, `assets/fonts/NotoSansArabic-ExtraCondensed.ttf` (194 KB, not subset; `tool/fonts/build_arabic_office.py` rebuilds it).
Regular only: the renderer sets every Arabic run in one face (`officeArabicAsset`, no bold variant is used, so no Bold file).
Noto Naskh stays for the editor replacement text, the OCR layer, templates, certificate screens.
Line pitch: Noto Sans Arabic's hhea pitch is 2.11 em (Naskh 1.70, Arial 1.15), so Arabic pieces now take the document font's pitch
(`OfficeFontSet.lineMetrics`): Word takes the pitch of the run's own font. Without it Arabic lines would have been taller than before.

## 3. Proof (office_to_pdf_test with OFFICE2PDF_OUT, then Word's own .ref.pdf vs ours; pdfplumber widths, compare.py NCC at 50 dpi)
| | Word ref | before (Naskh) | wdth 75 | wdth 62.5 (shipped) |
|---|---|---|---|---|
| docx Arabic line width (pt) | 307.6 | 337.0 (+9.6 %) | 329.2 (+7.0 %) | 312.6 (+1.6 %) |
| pptx title width (pt) | 212.7 | 229.5 (+7.9 %) | 226.4 (+6.4 %) | 214.6 (+0.9 %) |
| docx NCC p1 / p2 | | 0.8725 / 0.6964 | 0.8777 / 0.6964 | 0.8804 / 0.6964 |
| pptx NCC s1 / s2 | | 0.9437 / 0.9586 | 0.9424 / 0.9586 | 0.9454 / 0.9586 |
| docx Arabic baseline y (pt) | 524.7 | 526.2 | | 524.9 |
Visual: glyphs of Noto Sans Arabic are taller/heavier than Arial's Arabic (same width, larger x-height); reads cleanly.
Tests: office_to_pdf_test 18/18 with both variants; two new width assertions (docx 307.6 +-10, pptx 212.7 +-6; the Naskh widths measured above, 337.0 and 229.5, are outside them). Final run: office_to_pdf + bundled_fonts + ooxml tests 30/30, flutter analyze clean on the changed files.
