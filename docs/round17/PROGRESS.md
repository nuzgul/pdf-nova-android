# Round 17 — progress (2026-10-12): an OCR edit changes only what the user changed

Request: `OWNER_REQUEST.md` (screenshots `owner_screenshot_before.jpg` / `_after.jpg`). Host-tested; NOT yet tried on
the phone (not connected over adb when the code was done) — the owner's definition of done needs that step.

## Root causes (the screenshot: "Aciclovir opalia" → "Aciclovir opaliaa")
1. **Whole line retyped.** `patchRecognized` treated any text change as "retype the line": every letter of the OCR
   line was inpainted and the full new text typeset in ONE style estimated from the whole line (Helvetica-Bold at the
   line's size, never italic: `italic: ov.italic ?? false`). The line mixed a big upright "Aciclovir" and a small
   italic "opalia", so both came out in one generic face and size, and the longer text ran past the box.
   `RecognizedLine` kept no words, so nothing finer was possible.
2. **Small text erased.** The small "Aciclovir" was its own OCR line whose box lay WHOLLY inside the big line's box
   (sharing its bottom/left edges). Round 16's neighbour protection (`inkAlpha` `others`) only keeps ink connected to
   a neighbour's ink OUTSIDE the edited box; a nested line has none, so its letters counted as the big line's own and
   were inpainted away. The style read (`_inkStats`) had the same hole.

## What changed
- `editable_ocr.dart`: `RecognizedLine.words` — each engine word read from its own pixels (size, weight, serif, ink,
  baseline) + `italic` for lines and words (the shear at which strokes stand most upright, ≥ ~7° and ≥ 6 % sharper).
  `_inkStats` drops a nested line's ink. Recognition per line → `_styled` (shared by lines and words).
- `scan_patch.dart`: `markNested` — clear-ink components lying inside a smaller OCR box nested in the edited box
  (≥ 70 % inside, ≤ half its area) are the nested line's (kept, with their soft edge); used by `inkAlpha` and
  `_inkStats`. `overLayer` (straight-alpha layer over layer).
- `pdfium_edit.dart`: `editSpan` (pure) — common prefix / suffix of old vs new text → the whole words to redraw;
  pure insertions after a word ("opalia"+"a") keep that word and draw only the added letters; before a word, shift it.
  `patchRecognized` (LTR, no style overrides, not wrap): the line's ink split by columns into kept / changed / after;
  only the changed words are inpainted; the new text is typeset in the look of the word it replaces when that word
  looks different from the line (`_ownLook`: size ±15 %, slant or weight, ≥ 3 letters), with its own width scale
  and sampled ink, blurred to the scan's softness; an added ending is placed a letter gap (0.06 em, row-wise closest
  approach, so slanted pairs too) after the word's REAL ink, not its loose OCR box; the words after the change move as
  their scanned pixels by the change in width. `ScanPatch.still`: an in-place edit saves the scan untouched except
  the changed words (no re-laid letters); the editor's paper + letters pieces still move everything live on a drag.
  Search layer box = the words' band (not the engine box reaching into the line above). Whole-line retype stays for
  Arabic, style overrides from the inspector, and wrap; it now honours the detected italic.
- `test/core/ocr_edit_fixture.dart`: `FakeOcrEngine` gives real-engine-like word boxes (`words:` or the ink runs of
  the line), no longer even splits (which would cut letters now that words are edited alone).

## Test evidence (exported, reopened file rendered by PDFium; `flutter analyze` clean)
New `test/core/ocr_visual_edit_round17_test.dart` — blue Helvetica-Bold 48 "Aciclovir" + BoldOblique 34 "opalia" on
grey packaging, small 11 pt "Aciclovir" nested in the big line's OCR box, "Dermic cream" below; blur, grain, JPEG.
- style: "opalia" read italic + bold + smaller (33.8 vs 47.4 pt), "Aciclovir" upright; ink = the scan's blue.
- THE BUG (append "a"): "Aciclovir", the small text, "Dermic cream" untouched to the pixel (mean |Δ| < 1.5, none > 24);
  "opalia"'s scanned ink unchanged; **0 pixels changed outside the added letter's area**; the new "a" blue, same
  x-height top (±3 px) and baseline (±2 px) as the scanned "a"; search finds "opaliaa"; editor preview = export.
- replace / delete one letter ("opalio", "opali"): only that word's area changes; read back bold italic at its size.
- longer first word ("Valaciclovir"): "opalia" found shifted as its scanned pixels (mean |Δ| < 6); small text kept.
- move without edit: nested small text untouched; editing the small nested line never touches the big one.
- "Dermic cream" → "creamm": "Dermic" untouched, "cream"'s ink unchanged, nothing changed beyond the added "m".
- Still passing: rounds 13/16 OCR suites, editable_ocr, ocr_cache, ocr_edit / edit_text_preview / inspector widgets,
  edit_text_round11, focused_edit, editor_multiselect. Crops checked by eye (OCR17_CROPS=<dir>).
- Full host suite: 1084 passed / 46 skipped / 21 failed = the 18 known scanner_planar goals + the flaky fps test + 2
  conversion_ui_stall timing tests (pass alone: load). No regression.

## Not done / limits
- Phone: not tested (no device on adb). Next: QA APK (HANDOFF command), owner's own packaging scan: OCR → edit
  "opalia" → "opaliaa" → Save as new PDF → reopen → compare crops; also the screenshot's "Dermic cream" line.
- Face matching is by class (Helvetica / Times families, bold, italic) + per-word width scale — no glyph-shape matcher
  over the 40-family library yet; a humanist / condensed packaging face gets Helvetica's letter shapes for the new
  letters only (the unchanged letters stay scanned).
- Tiny blurred text (11 pt at 200 DPI, blur 2) can read as serif → added words in Times.
- Not built: a confidence score, QA-only diagnostics overlay, finer selection than the engine's line, re-grouping
  of the engine's lines. `dart format .` not run (project rule: never reformat whole existing files).

## Second pass (owner: "Make sure works perfectly" / "Don't use that as only exp use other", 4 more screenshots)
The owner's other screenshots (bank form "AGENCE DE MOHAMEDVj", table "BÖUHAIRAye" / "Objet du virement", invoice
"…SOLUTIONbzjjz") all showed round-16 output: inpainted paper whiter than the photocopy's haze ("white box") and new
text crisp, dark and in a fixed-size Times. Fixed on top of the minimal diff:
- Real fixtures from the owner's screenshots (`test/fixtures/ocr17_owner_packaging.png`, `ocr17_owner_form.png`: crop,
  app outlines + box tint removed; OCR boxes where the app drew them).
- New letters calibrated on the scanned word they replace (or extend): those old words are typeset alike and set
  against the scan → width, heights zone by zone (x-height / ascenders / descenders; capitals by full height),
  baseline, softness, stroke weight (lighter by scaling coverage — eroding erased thin strokes); ink = the scanned
  word's own core colour; serif/sans from the line. The owner's "AL." was 41 px tall where the line estimate gave 29.
- Paper fill from the local tone incl. haze (`inpaint` clean pixels: paper range, not letters / kept, not touching
  the hole) — no white box. Rest of the line moves only for a real length change (pen advance; narrower < 0.3 em or
  wider < 0.1 em: stays).
- Editor = export for in-place edits: `TextEditPreview.still` drawn when the line is not moved.
- Evidence: `real_scans_before_after.png` (opaliaa on the photo; ALI., dix, votre on the form). Tests: round 17 file
  10 cases (synthetic + owner photo + owner form: nothing outside the change differs; search, preview = export);
  rounds 13/16, editable_ocr, editor widget/e2e suites: 65 passed. Round 16's test exported over its own scan file
  (fixed); editable_ocr's edit changed to a real length change ("thirty" → "30").
- Not done: phone (not connected); the invoice screenshot as a third fixture; glyph cloning (copying a scanned letter
  for an added letter that already appears in the word).
