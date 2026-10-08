# Round 9 — editor agent progress (Edit PDF, Annotate, Sign, Add Image, Whiteout, object controls)

Owner items: 1–6, 11–13, 16, 17, 32, 34, 35. Files: `lib/features/pdf_editor/*`, `lib/features/sign/*`
(+ one shared-layer change: `PreviewFirstLayout` in `lib/features/tools/workspace_ui.dart`, see below).
Test file: `test/widget/round9_editor_tools_test.dart` (host PDFium, real 1- and 2-page PDFs).

## Done
- Edit PDF (`editor_workspace.dart`): page in `DocumentCanvas` (side nav, counter, full-screen control); EditorPageBar
  and the "doc • Page x of y" subtitle removed; `dirty:` = a real change (`TextObjectEdit.changed` ignores an inspector
  closed unchanged; undo to the start → clean); full screen read below ToolScaffold (it was read above it → never hid
  anything): tabs, hints, style panel hidden, object focus bar / selection bar kept, floating undo/redo pill
  (`focus-undo`); tool tabs 2 dp under the header; focus bar 60 → 52 dp; style panels' padding trimmed.
- Colour rows (#13): `colorSwatches(name:)`, check colour by luminance, 0 = "none", near-black dots keep an edge in dark
  theme; `coverSwatches` and `fillSwatches(palette:, noneLabel:)` built on it (20 dp dots, 36 × 44 targets);
  Annotate's private row, the Sign ink row, Add Image's border row and Whiteout's surface row use them (Whiteout
  eyedropper = one more small dot).
- Annotate (`annotate_layout.dart`): page first in `DocumentCanvas` (key `page-preview`), tool strip fixed under it,
  settings scroll in 30 % of the body (flex, no LayoutBuilder: perf); document bar (name + "Page x of y") and the ‹ ›
  row + "Page n" chip removed; undo / redo / items in the header; pages-grid button in the action bar removed (side
  nav); `dirty:`; full screen = page + palm chip + undo pill; the floating mark bar keeps "add note" (its quick colours
  moved to the card's shared colour row, which now also recolours a selected note).
- Palm rejection (#17): default ON; takes effect once a stylus pointer touched the page (`_stylusSeen`), so finger-only
  phones still draw; floating chip `palmToggle` (48 dp target) with `PalmStatusDot` (green, 1.0 → 1.08 → 1.0, 2.4 s
  easeInOut, RepaintBoundary, still with reduced motion / off). Nothing persisted (no setting existed). `annPalmSub`
  reworded (en + `tool/l10n/*_r9editor.json`).
- Sign: `SignLayout` lost `pageBar`; preview in `DocumentCanvas`; subtitle removed; `dirty:` = something placed,
  `canRun` = a signature; ink row = `colorSwatches`.
- Add Image: page fills the canvas (no 12 dp frame, no zoom row: floating zoom pill `img-zoom`); doc/page/size chip
  removed; `dirty:`; border row = `fillSwatches`.
- Whiteout: page fills the canvas (Builder + GlobalKey instead of a LayoutBuilder); undo/redo moved from the action bar
  to the header (+ floating in full screen); doc name + "Page x of y" row removed (view buttons + Vector/Scan tag joined
  the masking-style row); warning compacted to a title + Redact link (body in the info tooltip); `dirty:` +
  `canRun` = a visible mask.
- Object controls (#16): one resize corner — the pictures' / signatures' stretch handle is gone (crop reshapes).
- Pinch hint (#11/#12): fixed a bug — selecting an object replaced the hint's Stack slot, so the corner hand vanished
  at the first selection; the hint layer is keyed now. Test checks it fits the canvas and sits below the corner control.
- Perf (#36): Annotate pen stroke repainted the whole screen (248 render objects outside the page per point) because a
  LayoutBuilder above the canvas re-laid out the body on every canvas rebuild; now 0 outside. Same fix in the shared
  `PreviewFirstLayout` (flex shares instead of LayoutBuilder; same proportions) and in Whiteout's canvas.

## Tests (all green on host, 2026-10-08)
- `round9_editor_tools_test.dart`: 11 tests (5 tools × canvas/nav/full screen/dirty/object controls; 5 × single page;
  palm dot pulse).
- Updated for the new layout: round3_test (side nav, fitted page in Whiteout), edit_sign_layout_test, sign_ux_test,
  object_controls_test (no stretch), ocr_edit_test (side nav), round8_gaps_test #11 (20 dp / 36 × 44).
- Green: page_tools_layout_test, a11y_audit_test (all 18 tools), perf_round8_test, text_wrap_audit (my 5 tools),
  compact_toolbars, focused_edit, editor_multiselect, edit_text_preview, edit_existing_inspector, sign_screen.

## Left / next
- Device check on the emulator (orchestrator): Annotate layout share (70 / 30) and the palm chip with a real stylus
  (the emulator has none: stylus path is host-tested only).
