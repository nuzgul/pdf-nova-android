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
