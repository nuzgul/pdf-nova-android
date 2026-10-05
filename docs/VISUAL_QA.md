# Visual QA

## Automated captures
`integration_test/ui_screens_test.dart` boots the real app (in-memory DB, generated sample PDFs), navigates to each
screen through the router and writes PNGs of the rendered frame to the app cache. It is used instead of scripted
screen taps, which proved unreliable on a slow debug emulator.

```bash
flutter test integration_test/ui_screens_test.dart -d emulator-5554 --no-uninstall \
  [--dart-define=QA_LOCALE=ar] [--dart-define=QA_DARK=true] [--dart-define=QA_ONLY=home,sign,ai_ask]
adb exec-out run-as com.pdfnova.app cat cache/qa/<name>.png > <name>.png
```
`--no-uninstall` keeps the app (and its cache) installed so the PNGs can be pulled. Screens: home, files, tools,
settings, editor, annotate, sign, redact, forms, read_aloud, compare, tables, ai_ask (+ ai_ask_result after a query).

Latest captures (Pixel-class 1080×2400 emulator, API 35) are in [`docs/qa/`](qa/).

| Light | Arabic (RTL) | Dark |
|---|---|---|
| ![](qa/editor.jpg) | ![](qa/home_ar.jpg) | ![](qa/home_dark.jpg) |
| ![](qa/sign.jpg) | ![](qa/sign_ar.jpg) | ![](qa/sign_dark.jpg) |
| ![](qa/ai_ask_result.jpg) | ![](qa/tools_ar.jpg) | ![](qa/ai_ask_dark.jpg) |

## Conversion fidelity (Office ⇄ PDF), host harness
Original → conversion → render back → compare, against the installed Office's own rendering (spec §23). Everything lives
in `tool/conversion_qa/` + `test_assets/conversion/` + `test/core/conversion_visual_test.dart`; CI never needs Office
because the test is skipped unless `OFFICE_QA_DIR` is set.

**Fixtures** (`test_assets/conversion/`, all < 300 KB; the `.ref.pdf` files are Office's own PDF export, the ground truth):
- `docx_text_styles` — Arial / Times New Roman / Calibri / Georgia at several sizes, bold/italic/colours, left/centred/
  right/justified, double line spacing, bullets + numbered list, an Arabic RTL paragraph, header + footer with PAGE field, 2 pages.
- `docx_table_image` — bordered, shaded table with a merged header row, a picture, an italic caption.
- `docx_columns` — full-width title, a 2-column continuous section, then a landscape section (2 pages, two page sizes).
- `xlsx_invoice` — merged title, dates / currency / percentages, fills, borders, column widths, a formula, a second sheet.
- `xlsx_grid` — 13 × 13 numeric grid, alternating fills, red/green percentages, landscape.
- `pptx_launch` — 16:9, coloured background, positioned Georgia title, bulleted Calibri body, picture, table, italic Times note.
- `pptx_agenda` — 4:3, a filled rounded shape with text, bullets, an Arabic text box, a tinted second slide with a picture.

Regenerate them with `python tool/conversion_qa/make_fixtures.py` (python-docx / openpyxl / PIL) and
`powershell -File tool/conversion_qa/make_pptx.ps1` (PowerPoint COM), then export each reference PDF:
`powershell -File tool/conversion_qa/office_render.ps1 -In test_assets/conversion/x.docx -Out test_assets/conversion/x.ref.pdf`.

**Run** (Windows with Word/Excel/PowerPoint 16, python 3 with Pillow + numpy, host PDFium under `build/native_assets/windows/`):
```bash
export PATH="/f/dev/flutter/bin:$PATH"
OFFICE_QA_DIR=build/office_qa flutter test test/core/conversion_visual_test.dart
```
For each fixture the test runs two cases with the app's `LocalOfficeConversionProvider`:
1. `<name>_to_pdf`: Office file → PDF on-device, compared with the Office reference PDF.
2. `<name>_roundtrip`: the reference PDF → DOCX/XLSX/PPTX on-device, rendered back to PDF by Office
   (`office_render.ps1`: read-only COM open, `DisplayAlerts` off, `Start-Job` + `Wait-Job -Timeout 120`, the Office process is
   killed on timeout), compared with the reference PDF.
Every page of both PDFs is rasterised at 110 dpi (`renderPageBgra`) and its words dumped with PDFium boxes + font sizes
(`ref-<n>.png/.json`, `out-<n>.png/.json`), then `tool/conversion_qa/compare.py <dir>` (PIL + numpy) computes per case:
page-count equality, page size ±1 pt, normalised cross-correlation of 50-dpi greyscale pages (1 = identical ink layout),
colour-histogram similarity (1 = same colours in the same amounts), word recall (reference words found in the output),
median centre offset of matched words in pt, font-size agreement (matched words within 10 %).

**Outputs**: `<OFFICE_QA_DIR>/report.md` (the metric table, also printed by the test), `report.json`, and
`<OFFICE_QA_DIR>/<case>/side-<n>.png` (reference left, converted right) for eyeballing what the numbers mean. The test only
asserts that the harness ran; thresholds are deliberately not enforced yet — the baseline of 2026-10-02 is in the round-4
report (`conv_baseline.md`) and a converter change is judged by rerunning and diffing `report.md`.
`compare.py` can be rerun alone on an existing directory (`python tool/conversion_qa/compare.py build/office_qa`).

## Findings fixed during QA (2026-09-24)
- Editor rendered a blank spinner forever: the text-object reader's closure captured the widget `State`, the send
  to the PDFium worker failed, and a retry loop kept reloading the document. Fixed (top-level closure, no retry,
  `PdfDocLoader` keeps one document ref).
- Tool screens that are route roots showed a black background while loading → loading/error states now have their
  own `Scaffold` (also fixed Split / Organize / Design / PDF→Image).
- Sign panel ListTiles painted under a coloured `Container` (ink invisible) → `Material` surface; 12 px overflow in
  the saved-signature "Add new" card.
- Forms: checkbox/radio ink inside `PdfNovaCard` → transparent `Material`.
- Table extraction dropped centred header rows → columns now come from the body rows.
- Read Aloud merged a heading with the next line and split after "Section 14." → heading-aware splitter.
- Hard-coded "AI Copilot"/"COPILOT" badges and the typed-signature placeholder were not localized.
- AI search highlights were white-on-yellow in dark mode → dark text on highlights.

## Release-build smoke test (R8, emulator, driven through uiautomator)
Release APKs can't run integration tests, so the release app was driven through its accessibility tree
(`uiautomator dump` sees Flutter semantics). Results on 2026-09-24:
- **Startup crash fixed**: R8 full mode broke WorkManager's reflective Room database creation
  ("Failed to create an instance of androidx.work.impl.WorkDatabase", pulled in by Google Mobile Ads). Fixed with
  `android.enableR8.fullMode=false` plus Room/WorkManager keep rules.
- **Web → PDF** in release: `example.com` → "Example Domain.pdf", 1 page, selectable text. ✔
- **Arabic OCR (Tesseract JNI after R8)**: image → PDF → OCR (Arabe) recognised "فاتورة ضريبية … التاريخ … أكتوبر …
  المجموع … دينار". ✔ Arabic-Indic digits were misread by the bundled *fast* model (`tessdata_fast`); switching to
  `tessdata_best/ara` improves digits at ~+10 MB.
- **French UI** in release (switched through the language picker). ✔
- **Image → PDF empty state**: the "Add images" button was clipped by a fixed-height box, so a user who cancelled the
  first picker couldn't add images. Fixed (Files had the same pattern) + regression test `test/widget/empty_state_test.dart`.
- **Untranslated tooltips** ("More options" on document rows/cards) fixed.
- **ABIs**: prebuilt AARs still shipped an incomplete `armeabi-v7a` folder (no Flutter engine) → now excluded, so Play
  won't offer the app to 32-bit-only phones that would crash.

## Manual checklist before release (real devices)
- [ ] Phone (≈360 dp) + tablet (≥ 840 dp: navigation rail) in portrait and landscape; rotation keeps state.
- [ ] Light, dark, system theme; night reading filter.
- [ ] One RTL locale (ar): tab order, chevrons, page bars, sheets, numerals.
- [ ] Font scale 1.3 / 2.0: no clipped buttons, sheets scroll.
- [ ] TalkBack: every icon button has a label, tool tabs announce selection, signature pad has a hint.
- [ ] Scanner on a real camera: edge detection, auto-capture, ID two-sided flow, low light.
- [ ] Open-with and Share-to PDF NOVA from Files, Gmail and Chrome.
- [ ] 10 / 100 / 500-page PDFs (`test_assets/`): viewer scroll, search, merge, compress progress + cancel.
- [ ] Rewarded ad with test units: earned, closed early, offline. Interstitial appears only after the first export's Done.
- [ ] Release APK: Arabic OCR and web → PDF work after R8.
