# Round 9 — agent "boxes" progress (Redact, Crop, Add Link / page boxes, Forms, OCR, Compare, pdf_tools page screens)

## Done (test evidence)
- Grayscale proof (RecolorScreen): `dirty:` = first explicit choice (mode tile incl. the preselected one, slider, toggle,
  fine-tune reset); page / zoom / compare divider / scope stay clean. `page_tools_layout_test.dart` "Grayscale proof" ✔.
- Resize pages: `_choose()` marks format, Custom family, size fields, orientation, scaling, zoom, anchor, auto-centre,
  mirror, margin; family tabs / scope / pages don't. Layout test "Resize pages" ✔.
- Crop: `dirty:` after the frame changes (drag, preset, snap, margins, reset). Size chip + zoom row moved from above the
  page to the first settings row (the page gets the canvas height); document card (name, pages, duplicate Auto-Snap icon)
  removed. Layout test "Crop" ✔.
- Letterhead: `dirty: _ready` (shared rule). Layout tests "Letterhead" (3) ✔.
- Add Link: `dirty: _changes > 0`; the "doc name • Page x of y • N links" bar under the page removed (side nav + counter
  on the canvas). Layout test "Add Link" ✔.
- Create form: page in `DocumentCanvas` (side nav, counter, full screen), EditorPageBar removed, slimmer margins and
  tabs/field-type paddings; `dirty:` with the first field. `forms_focus_test.dart` (side-nav key) ✔.
- Fill forms (no page preview): `dirty:` with the first filled field; the full-screen control sits on the document card
  and floats top-right in full screen. `forms_focus_test.dart` ✔.
- Redact (#14 / #15 / #1–6): top options toolbar = Text/Area | Search PII | Pages + Redact whole page + colour dot
  (`redact-color`, opens `colorSwatches` in a sheet; any colour, engine `redactPdf(color:)`); page in
  `PreviewFirstLayout`/`DocumentCanvas` (no "PAGE 1 OF 2" row, no mode/colour footer, no doc-name/"PERMANENT REMOVAL"
  header); `dirty: _marks.isNotEmpty`; confirm sheet "Apply redaction?" / exact owner message / [Cancel] [Apply Redaction];
  boxes preview in the chosen colour. Strings translated (tool/l10n/*_r9boxes.json). `redact_screen_test.dart` (3) ✔ —
  incl. draw → Apply → message → Cancel keeps → Apply Redaction → reopened output has no text.
- Box tools object controls (#16): `box_editor.dart` already uses the shared `ObjectControls` (X top-right, one resize
  corner bottom-right, no rotate for boxes, drag body to move, zoom-correct) — unchanged.

## Left
- OCR screen: page preview in a canvas (side nav / counter / full screen) replacing the 64 dp thumbnail + "Page x of y".
- Compare: side nav + counter + full screen on the paged viewer, remove the "‹ Page x of y ›" row and "Page N / M" header.
- Receipt screen page label check; tests for OCR / Compare / Create form canvas; after-change cases for the layout tools.

## Next step
OCR canvas, then Compare, then tests (test/widget/round9_box_tools_test.dart).
