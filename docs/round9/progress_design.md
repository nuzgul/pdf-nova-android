# Round 9 — agent "design" progress (Watermark, Stamps, Page Numbers, Header & Footer)

Owner items: 1–13, 16, 24, 32–35, 38 for these four tools; #7 (existing page numbers), #8/#9/#10 (Header & Footer).

## Done
- C6 numbering metadata (core, commit b499a47): `applyDesign` draws page numbers inside the optional-content layer
  `PDF NOVA page numbers` (marked content) and stores the tool settings (JSON) in the document information
  (`PdfNovaPageNumbers`, Syncfusion internal dictionary; no public setter). `lib/core/pdf/page_numbering.dart`:
  `scanNumbering` (stored settings + layer on the first 12 pages, PDFium marks), `stripNumbering` (removes every
  object of the layer, regenerates only those pages, keeps text spacing via `PdfiumEditor.withPage`), `looksNumbered`
  (foreign numbers hint, #8). Test: `test/core/page_numbering_test.dart`. `test/e2e/design_e2e_test.dart` green
  (rotated / cropped pages through the layer graphics).
- Screens (A1–A3, B4–B5, C7–C8):
  - Watermark / Stamps open with nothing on the page (no CONFIDENTIAL / APPROVED pre-placed); a preset, typed text,
    a logo or a stamp tile places it. The placed object has ObjectControls: delete X, resize corner, rotate stem,
    drag; the watermark can now be dragged too (`DesignSpec.at` honoured for non-tiled watermarks).
  - `ToolScaffold(dirty:)`: settings differ from how the tool opened, or (fresh document) the user tapped a choice,
    even the preselected one. Page turns, filter chips, zoom: not changes.
  - File-name rows, "Page x of y", the stamp hint and pick-page row, the watermark full-screen button, the H&F caption,
    document card and "Live render" pill are gone; the tool's tabs/settings come first under the page.
  - Header & Footer: opens with every zone an empty text field (the old default pre-filled the footer with file
    name / Page X of Y / date → Apply on open, #10). `dirty: !spec.isEmpty`. Zones: compact [Left][Center][Right]
    segmented + one row (field + content dropdown) for the chosen zone (#9).
  - Page Numbers: detection on open (spinner while scanning), existing numbering shown as a selected card, settings
    preloaded (position, format, pattern, font, size, colour, opacity, start, margin, scope, range), the preview is a
    work copy without the old numbers; Apply strips + redraws (replace, never stack). Foreign numbers → notice.
  - l10n: 3 keys (`designExistingNumbers`, `designExistingNumbersSub`, `designForeignNumbers`), translations in
    `tool/l10n/*_r9design.json`.
- Tests: `test/widget/round9_design_tools_test.dart`; updated `hf_preview_test.dart` (side nav, section tabs),
  `object_controls_test.dart` (Stamps: tile first, delete X now present), `round8_gaps_test.dart` #70 (place the
  numbers first, then the bar with Preview all).

## Status (all committed: b499a47, 2cff5e0, 357fe4c)
- Tests green: `test/widget/round9_design_tools_test.dart` (5), `test/core/page_numbering_test.dart` (3),
  `test/core/design_marks_test.dart`, `test/e2e/design_e2e_test.dart`, `page_tools_layout_test.dart` (the 4 tools),
  `hf_preview_test.dart`, `object_controls_test.dart` (Stamps), `round8_gaps_test.dart` (#49, #70), a11y / text-wrap
  audits for the 4 screens.
- Known limits: the header's top-right zone on the page sits under the canvas corner controls (counter + full screen,
  shared layer) — it is picked with the Right tab instead; foreign-number detection is a heuristic over the first 5
  pages (notice only); numbering beyond page 12 without stored settings is found at Apply (full scan), not on open;
  re-numbering regenerates the numbered pages' content through PDFium (spacing kept by `withPage`).
- Not done: no emulator pass (orchestrator), no "remove numbering" action (not requested).
