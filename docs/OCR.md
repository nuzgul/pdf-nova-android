# OCR and searchable PDFs

Everything runs on the device; nothing is uploaded.

## Languages and engines

| Setting | Engine | Notes |
|---|---|---|
| English, French, Spanish, German, Italian | Google ML Kit, Latin-script model | One model reads all five (ML Kit has no per-language switch). Choosing any of them gives the same recognition; the choice is recorded as the page language. |
| Arabic | Tesseract 4 (`ara+eng`, tessdata_fast) | ML Kit has no Arabic model. Reads Arabic and English on the same page. |
| Automatic | ML Kit, plus Tesseract when needed | When ML Kit's result looks like another script (under 40 characters, or ≥ 20 % of its lines with confidence < 0.55), Tesseract reads the page too. Tesseract's Arabic lines replace whatever ML Kit guessed at the same place; ML Kit's confident Latin lines elsewhere stay. Bilingual Arabic/French pages keep both scripts. |

The same seven choices are offered in the OCR / Searchable PDF tool, in Scan → Export and in Settings → OCR language.

## Pipeline

page image (scan, or a PDF page rendered at 300 DPI, long edge ≤ 4000 px)
→ OCR (lines, words, boxes) → invisible text layer (PDFium, text render mode *invisible*, each word stretched over
its box) → **verification**: the new PDF is reopened and its text layer, the same one search, selection and copy
use, must contain the recognised words → only then is the file saved.

## Root causes fixed (2026-09-27)

1. **Arabic text layer not searchable.** Two faults stacked:
   - PDF readers (PDFium, Acrobat) store right-to-left text in visual order and reverse it when extracting. Words
     written in reading order came back reversed. Fixed: `visualOrder()` writes runs swapped and Arabic letters
     reversed (vowel marks kept with their letter, digits left to right).
   - With the full Noto Naskh font, PDFium dropped letters whose glyph the font shares with a presentation form
     (م, و). Fixed: `assets/fonts/ArabicTextLayer.ttf`, a 37 KB cut of Noto Naskh (OFL) in which every glyph maps
     to exactly one character, used only for the invisible layer.

   The old check accepted a page when 60 % of its words were found, so on mixed Arabic/Latin pages the missing
   Arabic slipped through. Verification now checks Arabic and Latin words separately, 90 % each.
2. **Tesseract failed on normal-size Arabic text.** The bundled model reads text lines of about 13–24 px well and
   breaks down above ~25 px. Ordinary text on a 300 DPI scan is ~30 px, larger for headings. Fixed in
   `MainActivity`: the page's median text-line height is measured (row profile), the page is read downscaled (in
   halving steps) to three line heights (13, 18, 24 px), and the reading with the highest confidence-weighted
   length is kept. Boxes are scaled back.
3. **"Already searchable" for scans with a stamp.** A scan with 21+ characters of text (a scanner app's stamp,
   a page number) used to be skipped as already searchable. Now only pages with ≥ 200 characters of text are
   skipped; others are recognised and only words not already in the text layer are added.
4. **Scan → Export no longer fails silently.** If OCR finds no text, or the layer can't be verified, the scan is
   still saved (it's the user's scan) and the result screen says plainly that it is not searchable, with a
   Searchable PDF shortcut. The Searchable PDF tool itself saves nothing unless verification passes.
5. Typographic ligatures (ﬁ, ﬂ…) are written as plain letters so typed searches match.

## Evidence

- `integration_test/ocr_languages_test.dart` (emulator, real ML Kit / Tesseract / PDFium): one page of text per
  language rendered as an image-only scan, read with the language selected **and** with Automatic, text layer
  written, verified, then five words per language searched (case-insensitive, like the viewer) in the exported
  PDF and checked selectable. Also a bilingual Arabic + French page, and a scan with a small existing stamp.
  8/8 pass (2026-09-27).
- `test/core/ocr_pipeline_test.dart` (host PDFium): visual order, ligatures, Automatic's decision and merge,
  duplicate-word removal, a text layer with words from all six languages read back exactly, and verification
  failing when one script is missing.

## Editable OCR (Edit PDF → Edit Text), 2026-10-03

Two separate features share the OCR engines:

| | Searchable PDF (OCR tool) | Editable OCR (Edit Text) |
|---|---|---|
| Purpose | find / select / copy the words of a scan | change the words of a scan |
| Output | an invisible text layer on every recognised page | nothing, until a recognised line is edited and saved |
| Saved PDF | original page + invisible words | original page + a paper-coloured patch and the new visible text **for edited lines only** |
| Code | `ocrPdf`, `applyTextLayer`, `verifySearchable` (`lib/core/ocr/searchable_pdf.dart`) | `recognizeForEdit`, `recognizedLines` (`lib/core/ocr/editable_ocr.dart`), `PdfiumPage.applyRecognized` (`lib/core/pdf/pdfium_edit.dart`) |

### Flow

1. **Edit Text** reads the page's text objects. Invisible text (the layer a Searchable PDF adds) does not count: the
   reader sees a scan. With no visible text object on the page, and only in Edit Text (never Add Text or the other
   tabs, never while the page is being read), the editor shows **No editable text detected** and **Make text editable
   with OCR** over the page.
2. A sheet asks for the **language** (Automatic, English, French, Arabic, Spanish, German, Italian; preselected with
   the language this document was last recognised in during the session, else Settings → OCR language, Automatic by
   default; the app stores no per-document language) and, for documents of 2+ pages, the **pages**: Current page,
   Selected pages (`1-3, 5`) or Whole document.
3. **Recognition** (`recognizeForEdit`): pages that already carry visible text are skipped; each other page is
   rendered at 300 DPI (long edge ≤ 4000 px), read by the shared `OcrService` (ML Kit Latin, Tesseract `ara+eng`,
   Automatic merge, exactly as the OCR tool), and the lines turned into `RecognizedLine`s on a background isolate.
   A dialog shows `Recognizing text · Page 4 / 37` with **Cancel**: Cancel answers at once, the page being read is
   dropped, and the editor stays exactly as it was.
4. **Session cache** (`EditableOcrCache`, `editableOcrCacheProvider`): results are kept per document file (path, size,
   modification time), page, DPI and language, so a page is never recognised twice in one session (re-running on a
   wider scope, reopening the document).
5. The editor returns to Edit Text with every recognised line outlined like existing text. Tapping a line opens the
   usual inspector: **Detected** shows the style estimated from the scan (face it will be written in, weight, size,
   ink colour) and the line *Recognized with OCR · style estimated from the scan*; the size / bold / italic / colour
   overrides, Fit size · Expand · Wrap and Delete work as for real text. Lines can be dragged to move them. Undo /
   redo cover these edits like any other.
6. **Save** (`applyEdits` → `PdfiumPage.applyRecognized`): for each edited line only, invisible OCR words under it are
   removed, its box is covered with a rectangle of the paper colour sampled around it, and the new text is written in
   the estimated style, anchored on the line's alignment. Untouched lines write nothing. The scan image is never
   modified. Leaving without saving (or undoing everything) leaves the file byte-identical: recognition itself writes
   nothing.

### Layout and style estimation (`recognizedLines`)

- **Unit of editing = the line.** Words are grouped into lines by the engine; lines are grouped into paragraphs
  (same size, line pitch ≤ 1 line, overlapping) only to find the alignment. A paragraph is never one object: re-wrapped
  in a substitute face it would reflow differently from the scan.
- **Box, reading order** as the engine reports them (ML Kit and Tesseract read columns in order).
- **Baseline and size**: the densest band of ink rows inside the line box is the x-height (cap height for a line in
  capitals); its bottom is the baseline; the size is the one at which the face used has that x-height (Helvetica .523,
  Times .450 per em). Arabic, without x-height, is sized from the box height (1.0 em of Noto Naskh).
- **Weight**: median stem thickness ≥ 0.12 em → bold (Latin only; Arabic lines stay regular).
- **Serif / sans**: stroke contrast (stems vs horizontal strokes, anti-aliased coverage summed across each stroke)
  ≥ 1.6 → serif (Times measures 1.85–2.0, Helvetica 1.25–1.35 at 150–300 DPI) (written in Times), else sans
  (Helvetica). Text outside WinAnsi falls back to the bundled metric-compatible Liberation faces, Arabic to Noto Naskh
  (shaped, visual order), through the same face chain as Edit Text on real text.
- **Colours**: ink = median of the core ink pixels in the box; paper = median of the brightest half of a ring around
  the box (tinted / grey scans get a matching patch, not white).
- **Alignment**: the paragraph's aligned edge (left, right, centre; Arabic and justified right-to-left text right).
  A replacement keeps that edge. The line's own words, in the chosen face, set a horizontal scale (0.8–1.25) so the
  rewritten line is as wide as the scanned one.

Host tests with a fake engine (true boxes from the source PDF): sizes within 12 % (22 / 12 / 12 / 14 / 18 pt →
21.7 / 11.0 / 11.9 / 13.9 / 18.0), bold and serif right, ink within ±40 per channel, tinted paper within ±6.

### Limits

- The patch is a flat colour: on textured, noisy or photographed paper it can show. Boxes are axis-aligned: skewed
  scans patch a slightly larger area.
- The face is a guess between Helvetica-class and Times-class (plus Noto Naskh); script, condensed or decorative
  faces are not matched. Italic is not detected (the inspector can set it).
- Arabic: bold is not detected; PDFium reads the yeh of shaped Arabic back as Farsi yeh (ی), so text extracted from
  an edited Arabic line shows ی for ي/ى (it renders correctly; verification treats them as one letter).
- Recognition quality is the engine's: ML Kit has one Latin model for the five Latin languages, Tesseract `ara+eng`
  (tessdata_fast) for Arabic.
- Results are cached for the app session only; nothing is stored with the document.

Evidence: `test/core/editable_ocr_test.dart`, `test/widget/ocr_edit_test.dart` (host PDFium, fake engine),
`integration_test/ocr_edit_device_test.dart` (emulator, real ML Kit / Tesseract / PDFium).

## One recognition per page (round 6)

`OcrService` (one instance for the app, `ocrServiceProvider`) keeps an `OcrPageCache`: every PDF page it reads is kept
for the session, keyed by the **SHA-1 of the file's bytes** (computed once per path, size and modification time, in an
isolate), the page, the language and `ocrEngineVersion`. The reading is stored in the pixels of the image that was
read, with the factor to page points and the DPI, so any consumer can use it at its own scale:

| Consumer | Uses the cache through | Reuses a reading when |
|---|---|---|
| OCR tool: Searchable PDF, OCR Text, Test page | `ocrPdf(enhance: <the tool's switch>)` | same language, read at ≥ the requested DPI, same contrast clean-up setting |
| Edit Text → Make text editable with OCR | `recognizeForEdit` (boxes rescaled to its rendering; the style is still estimated from fresh pixels) | same language, ≥ DPI, either clean-up setting |
| AI tools, Read Aloud, PDF → Word/Excel/PPT/TXT on scans | `scanOcrProvider` → `ocrPdf(enhance: null)` | same language, ≥ DPI, either clean-up setting |
| Search in AI tools / Ask PDF passages | the AI corpus built from those texts (`CorpusCache`) | same document version |

An edited or replaced file has another hash, so it is read again; nothing stale is reused. The cache is an LRU of 400
pages in memory, for the session only. Proof: `test/core/ocr_cache_test.dart` (counting engine: Searchable PDF reads
the page once; OCR Text, Edit Text at another DPI, AI extraction and search read nothing; French, 400 DPI and an edited
file are read again) and, on the emulator with ML Kit / Tesseract, `integration_test/ocr_accuracy_test.dart` (AI text
extraction of each scan right after its Searchable PDF: cache hit, no recognition).
