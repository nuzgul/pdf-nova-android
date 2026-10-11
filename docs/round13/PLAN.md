# Round 13 — plan and known facts (written 2026-10-11 at the end of the round-12 chat)

Request: `docs/round13/OWNER_REQUEST.md`. Owner's usage stop line: **90 % weekly** (owner, 2026-10-11; 76 % at writing).
Order (owner): diagnose OCR visual edit → move-only style → style inference → background reconstruction → tables/forms →
searchable layer update → export/reopen → scanner audit → remove proven-dead code → deps/assets → regression tests.

## What is already known about the OCR edit path (verify, then fix)
- Edit PDF → Edit Text → "Make text editable with OCR": lines become `RecognizedLine` (lib/core/pdf/pdfium_edit.dart:
  box, baseline, size, argb, paper colour, bold, serif, rtl, align, order) shown as `ExistingText` with `ocr != null`.
- Save: `PdfiumPage.applyRecognized` (pdfium_edit.dart) paints a **rectangle patch in the sampled paper colour** over the
  line box and writes the new words in the **standard face of its class** (Helvetica / Times, widened to Liberation /
  Noto Naskh; `RecognizedLine.family`). A **move** goes through the same path (delta → patch + redraw), so moving alone
  replaces the scanned pixels with app text = the owner's "moving changes the style" bug. Likely root causes:
  (1) any change redraws text instead of moving the original pixels; (2) a flat rectangle patch erases borders /
  rules / texture; (3) only serif/sans + bold from OCR, no visual font match, colour from a sample, size from box height.
- Preview: `page_edit_canvas.dart _existingOverlay` draws OCR lines as Flutter text (transparent box). The round-12
  PDFium preview (`renderTextEditPreview`) deliberately skips OCR lines — extend it once the export is right.
- OCR engines: on-device (ML Kit text recognition + Tesseract for Arabic, `lib/core/ocr/`); searchable layer:
  `addInvisibleText` / searchable_pdf.dart (assets/fonts/ArabicTextLayer.ttf).
- Ideas to evaluate (measure on a scanned form fixture: a French bank form with table borders, ruled lines, grey noise):
  move-only = cut the original line's pixels (glyph mask, not the whole box) and paste them at the new place over a
  reconstructed background (no re-typesetting); edit = glyph mask from the binarised line (exclude long straight
  horizontal / vertical runs = table borders), inpaint from the surrounding paper (row/column interpolation, keep line
  structures), render the new words in the closest bundled face (serif/sans/mono/condensed + weight + slant from stroke
  analysis) in the sampled ink colour, slight blur/noise to match the scan; update the invisible text layer (remove the
  old line's invisible words, add the new ones at the new box). Verify on the EXPORTED file (render crop, search).

## Scanner audit — read before deleting anything
- The production scanner is **PDF NOVA's own** (lib/features/scanner, lib/core/scanner: edge_detect, page_tracker,
  scan_processing, scan_profile, scan_objects; vendored third_party/camera_android_camerax). Google's ML Kit Document
  Scanner is only a **QA/debug button** added in round 12 (6530f6a) for the owner's side-by-side test; the owner has not
  decided to switch. **Owner decision (2026-10-11): keep ours as the production scanner; remove only code proven
  unused.** Google's pages still go through our review + processing (scan_processing, crop editor, profiles).
- So "the old scanner" is not dead code: deleting it removes scanning from production builds. Ask the owner first:
  keep ours (only remove truly dead code) / make Google the production capture with ours as fallback / Google only.
- Before any deletion: reference search + build + the scanner suites (scanner_benchmark, scanner_planar,
  scanner_geometry, scanner_live_replay, scan_* tests) + the emulator camera-scan flow.
