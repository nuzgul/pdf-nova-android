# Round 16 — progress (2026-10-12): OCR edits on scans keep the scan's look, in the editor and in the file

Request: `OWNER_REQUEST.md` (owner screenshot `owner_screenshot_ocr_edit.jpg`). Plan + acceptance: `PLAN.md`.
Host tests only (no phone, no PC GUI, no APK).

## Root causes found
1. **Editor (the screenshot).** `page_edit_canvas.dart` drew every changed OCR line as a flat `ColoredBox` in the
   line's paper colour over its OCR box plus the words in a Flutter font (`_replacementPreview`) — the "crisp black
   serif on a white box" — until the PDFium preview replaced it. The box also hid whatever else lay inside the OCR box
   (the lower half of "AMEN BANK"). It stayed for good on rotated pages (`renderTextEditPreview` returned null there)
   and for the whole of every drag (previews only render after a drag ends).
2. **Saved file on rotated pages.** `applyRecognized` kept the pre-round-13 flat patch for pages with `/Rotate`
   (`_applyRecognizedFlat`: paper rectangle + typeset words) — the file itself changed the format and style.
3. **Overlapping OCR boxes (the owner's "AMEN BANK" box reaches into the lines above and below).** `inkAlpha` took
   every dark pixel inside the box as the line's own: the neighbours' letter parts were inpainted away (edit) or moved
   along (move). The style estimate (`_inkStats`) read the same pixels, and the size had a floor of half the box
   height: with a box twice as tall as its letters "AMEN BANK" read as 43 pt regular (then 17 pt bold).
4. **Patch placement.** For some region sizes PDFium's device rectangle for the patch picture grew by one row of
   float noise, so the patch was stretched by a pixel: every edge in it softened and the untouched neighbours inside
   the region shifted. (Pixel-exact in the retype case, off in the move case — pure luck of the numbers.)
5. **Faint ghost.** Growing the paper back from the strokes' blurred fringe carried that fringe's tone inwards: a
   faint ghost of the removed words (≈ 1–2 lum), visible under contrast stretch.

## What changed
- `lib/core/pdf/scan_patch.dart`: `inkAlpha` takes `others` (neighbouring OCR boxes): ink connected to a neighbour's
  letters outside this box is the neighbour's (kept, like borders); inside the box only ink connected to clear ink
  counts (lone grain specks stay). `inpaint` fills each hole pixel with the mean of the clean paper around it
  (integral images, window ≈ 1 em; 5 × 5-paper pixels only) before the onion peel, halo ≈ 0.1 em but never over
  kept pixels. `paintGlyphs` → `glyphLayer` (the letters as a straight-alpha layer) + `blendLayer`.
- `lib/core/pdf/pdfium_edit.dart`: `patchRecognized` computes the pieces (`ScanPatch`: paper with the letters taken
  out, letters layer at the line's original place, snapped delta, target box) on the scan's own grid; works on
  rotated pages (view-sized scratch page, `addViewImage`, `_scanUnder` swaps the axes). `applyRecognized` composes
  them and draws the picture a fiftieth of a pixel inside the region (no float-noise stretch). `_applyRecognizedFlat`
  deleted. `RecognizedLine.neighbours` (boxes touching the line's band).
- `lib/core/ocr/editable_ocr.dart`: `_inkStats` masks a neighbour's connected ink; the size floor is the ink band
  itself, not half the box; `_aligned` fills `neighbours`.
- Editor: `renderTextEditPreview` returns the pieces for OCR lines (`TextEditPreview.letters`, premultiplied), also
  for unchanged (pre-rendered at the first touch, `PageEditCanvas.onDragExisting`) and deleted lines; previews are
  kept per line (`TextObjectEdit.previewId`). `PageEditCanvas` draws an OCR line as outline only until its pieces
  exist, then the paper where the line was and the letters shifted by the edit's current delta (a drag moves the
  scanned letters live; a stale text shows the last pieces, never a box); nothing is ever drawn over neighbours.

## Test evidence (all on the exported, reopened file and on the composed preview; `flutter analyze` clean)
- New `test/core/ocr_visual_edit_round16_test.dart` — fixture like the owner's form: bold Times capitals on tinted
  paper, blur radius 2, grain, JPEG 70, engine boxes overlapping like the screenshot, once upright and once lying on
  its side with `/Rotate 270`. `OCR16_CROPS=<dir>` writes crops (checked by eye: `agency_after.png` = the owner's line
  retyped "AGENCE DE TUNIS", `agency_preview.png` = the editor's pieces composed, `amen_moved_after.png`,
  `amen_retyped_after.png`, `amen_deleted_preview.png`, `sideways_moved_after.png`, `sideways_retyped_preview.png`;
  contrast-stretched `amen_moved_after` shows pure grain where the words were).
  - fixture: bold / serif / sizes read right with overlapping boxes; the patch is on the scan's grid, upright and turned.
  - E (owner's line): neighbours identical to the pixel (mean |Δ| < 1.5, no pixel > 24); new words in the scan's ink
    tone, same capital height, grain kept; read back from the pixels they are bold serif at the old size; editor
    preview = export (mean |Δ| < 4, < 1 % pixels differ).
  - F: "AMEN BANK" (box holding parts of both neighbours) retyped and moved: neighbours untouched; moved letters are
    the scanned pixels (mean |Δ| < 6); no ghost; deleted preview = paper alone, the title's letters inside the box stay.
  - G: the turned page: same checks + the search layer at the new place.
- `test/widget/edit_text_preview_test.dart` (new group): an OCR line shows no cover and no app-font text; with its
  pieces, two images, the letters offset by the delta; stale key keeps the pieces; deleted = paper alone.
- Passing: `ocr_visual_edit_round16_test`, `ocr_visual_edit_test` (round 13), `editable_ocr_test`, `ocr_cache_test`,
  `ocr_edit_test` (widget), `edit_text_preview_test`, `edit_existing_inspector_test`, `edit_text_round11/12` (e2e),
  `focused_edit_test`, `editor_multiselect_test`.

## Limits
- The live drag shows the scanned letters as soon as the pieces are rendered (pre-rendered at the first touch; a
  PDFium read of the file, ~0.1–0.5 s on a phone) — the very first frames of the first drag move the outline only.
- Letters of two lines that touch each other (no paper between them) are split by connectivity: whichever line's
  clear ink they connect to; a stroke bridging both goes with the box it is in.
- Not tried on the phone (owner: no PC GUI, no APK unless asked).
