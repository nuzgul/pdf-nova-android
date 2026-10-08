# Round 9 — agent "boxes" progress (Redact, Crop, Add Link / page boxes, Forms, OCR, Compare, pdf_tools page screens)

## Done (test evidence)
- Grayscale proof (RecolorScreen): `dirty:` = first explicit choice (mode tile incl. the preselected one, slider, toggle,
  fine-tune reset); page / zoom / compare divider / scope stay clean. `page_tools_layout_test` "Grayscale proof" ✔,
  `round9_box_tools_test` "Grayscale proof: tapping the preselected mode…" ✔.
- Resize pages: `_choose()` marks format, Custom family, size fields, orientation, scaling, zoom, anchor, auto-centre,
  mirror, margin; family tabs / scope / pages don't. Layout test ✔, r9 "Resize pages: tapping a format…" ✔.
- Crop: `dirty:` after the frame changes (drag, preset, snap, margins, reset). Size chip + zoom row moved from above the
  page to the first settings row (the page gets the canvas height); document card (name, pages, duplicate Auto-Snap icon)
  removed. Crop frame keeps its corner / edge handles (it is a frame, not an object). Layout test ✔, r9 "Crop: a preset…" ✔.
- Letterhead: `dirty: _ready` (shared rule); colour row = shared `colorSwatches`. Layout tests "Letterhead" (3) ✔.
- Add Link: `dirty: _changes > 0`; the "doc name • Page x of y • N links • Pages" bar removed (side nav + counter on the
  canvas). Layout test ✔, r9 "Add Link: a new link area brings Save…" ✔ (drag on page → dialog → Add).
- Create form: page in `DocumentCanvas` (side nav, counter, full screen), EditorPageBar removed, slimmer margins and
  tab / field-type paddings (#32); `dirty:` with the first field. `forms_focus_test` ✔, r9 "Create form: the page canvas…" ✔.
- Fill forms (no page preview, a field list): `dirty:` with the first filled field; the full-screen control sits on the
  document card and floats top-right in full screen. `forms_focus_test` ✔, r9 "Fill forms: no Save until…" ✔.
- Redact (#14 / #15 / #1–6): top options toolbar = Text/Area | Search PII | Pages + Redact whole page + colour dot
  (`redact-color`, opens `colorSwatches` in a sheet; any colour, engine `redactPdf(color:)`); page in
  `PreviewFirstLayout`/`DocumentCanvas` (no "PAGE 1 OF 2" row, no Mode/colour footer, no doc-name/"PERMANENT REMOVAL"
  header); `dirty: _marks.isNotEmpty`; confirm sheet "Apply redaction?" / owner's exact message / [Cancel]
  [Apply Redaction]; boxes preview in the chosen colour. Strings in tool/l10n/*_r9boxes.json. `redact_screen_test` (3) ✔ —
  draw → Apply → message → Cancel keeps (nothing saved) → Apply Redaction → reopened output page has no text.
- OCR: the page is the preview (`PreviewFirstLayout`, share .5): side nav picks the page "Test page N" reads, counter,
  full screen; thumbnail + "name • Page x of y" card replaced by two status pills. Run stays visible (process on the
  opened file, no required choice). r9 "OCR …two pages…" + "one page: 1 / 1" ✔.
- Compare: the diff viewer is a `DocumentCanvas` (new `expand: false` for text in a scrolling list): counter + full
  screen in the title strip corner, side nav centred on the text; "Page N / M" title and "‹ Page x of y ›" row removed;
  zoom moved next to "Next change"; full screen = viewer alone (header, slots, filters, bottom bar hidden), text scrolls
  inside. Export stays visible once a result exists (it exports the comparison; no document change). r9 "Compare…" (2) ✔.
- Object controls (#16): `box_editor.dart` uses the shared `ObjectControls` for redaction / link / form boxes (X top-right,
  one resize corner bottom-right, no rotate for boxes, drag body to move, zoom-correct) — unchanged, verified by reading.
- Shared layer (minimal): `DocumentCanvas(expand:)`; side-nav Aligns wrapped in `Positioned.fill` (same layout when
  expanded). Layout test (all 11 tools) ✔ after the change.

- Audits: `a11y_audit_test` for Redact, Letterhead, Grayscale, Resize, Crop, Add Link, Create form, Fill forms ✔ after
  the shared `DocumentFullscreenControl` target went 44 → 48 dp (it failed every page tool) and the Redact colour dot
  48 dp; `text_wrap_audit_test` "Create form" ✔ after dropping its file-name header subtitle (3 px overflow at 130–160 %
  text with the 52 dp header). Same full run: r5_ui (Compare) ✔, object_controls (redaction / link / form boxes) ✔.
  Still failing there, not mine: text_wrap "Whiteout" (editor agent's area).

## Not changed (why)
- Receipt extraction: a data-extraction screen with a page picker in its header, no page preview / navigation row.
- Find & Replace hit preview, Remove blank pages, Insert pages, TOC, Extract images: page lists / labels, not navigation.

## Next step
Orchestrator: dart format the changed files (compare_screen.dart body indentation), full suite, emulator pass.
