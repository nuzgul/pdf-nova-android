# Round 16 — plan: OCR edits on scanned pages must keep the scan's format and style ("make it perfect")

Request + owner screenshot: `OWNER_REQUEST.md`, `owner_screenshot_ocr_edit.jpg`. Owner allowed a Fable agent. No phone,
no computer use on the owner's PC (owner, 2026-10-12): host tests + the Android emulator only. Weekly usage stop line
90 % (81 % at start). No APK for the owner unless asked.

## What is known (2026-10-12)
- Round 13 (`docs/round13/PROGRESS.md`, commit f59fee0) made the EXPORT write OCR-line edits into the scan's own pixels
  (`lib/core/pdf/scan_patch.dart`, `PdfiumPage.applyRecognized` in `lib/core/pdf/pdfium_edit.dart`): letters out
  (ink mask, rules kept), paper grown back, moves paste the scanned letters, edits typeset in the inferred style with
  sampled ink + scan softness; tests `test/core/ocr_visual_edit_test.dart` on a synthetic 200-dpi bank form.
- The owner's phone screenshot shows the EDITOR still changing the look: the selected OCR line "AGENCE DE MOHAMEDVj"
  is crisp black serif on a flat white box, unlike the blurry scan; the box also hides the lower half of the
  neighbouring "AMEN BANK" line. Code: `lib/features/pdf_editor/page_edit_canvas.dart` ≈ lines 725–760 (an opaque
  `ColoredBox` in the OCR line's paper colour over `e.ocr!.box`) and ≈ 937–966 (`_replacementPreview`: the text in a
  Flutter font while the PDFium preview is not shown). PDFium preview of an edit: `renderTextEditPreview`
  (`lib/features/pdf_editor/edit_items.dart` ≈ 1055) used by `editor_workspace.dart` ≈ 93.
- Owner's words: "keep changing text format and style on file" — check the editor (select, type, move, after the
  preview) AND the saved file; both must look like the scan.

## Goal (acceptance)
1. Selecting an OCR line never changes how it looks (outline only; the scan's pixels stay; no box over neighbours).
2. While typing and after: the line shows exactly what Save will write (scan_patch rendering: same font class, size,
   weight, ink colour, blur/softness, background grain) — never a flat box + app font, not even for a frame longer than
   a debounce while the preview renders (keep the scan visible until the patched preview is ready).
3. Moving a line moves the scan's own pixels in the editor too.
4. Export / reopen: identical to the editor's preview; neighbours, rules, borders untouched; search layer correct.
5. Overlapping OCR boxes (like "ORDRE DE VIREMENT" / "AMEN BANK" / "AGENCE ...") handled: editing one never damages
   the pixels of another line.
6. Tests on the exported, reopened file AND on the editor's preview path, with a fixture as close as possible to the
   owner's form (heavy blur, JPEG, tinted paper, bold serif caps, overlapping line boxes).
