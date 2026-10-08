# Round 9 — editor agent progress (Edit PDF, Annotate, Sign, Add Image, Whiteout, object controls)

Owner items: 1–6, 11–13, 16, 17, 32, 34, 35. Files: `lib/features/pdf_editor/*`, `lib/features/sign/*`.
Test file: `test/widget/round9_editor_tools_test.dart` (host PDFium, real 1- and 2-page PDFs).

## Done (code)
- Edit PDF (`editor_workspace.dart`): page in `DocumentCanvas` (side nav, counter, full-screen control); EditorPageBar
  and the "doc • Page x of y" subtitle removed; `dirty:` = a real change (`TextObjectEdit.changed` ignores an inspector
  closed unchanged; undo to the start → clean); full screen read below ToolScaffold (was read above it → never hid
  anything): tabs, hints, style panel hidden, object focus bar / selection bar kept, floating undo/redo pill
  (`focus-undo`); tool tabs 2 dp under the header; focus bar 60 → 52 dp; style panels' padding trimmed.
- Colour rows (#13): `colorSwatches(name:)`, check colour by luminance, 0 = "none"; `coverSwatches` and
  `fillSwatches(palette:, noneLabel:)` built on it (20 dp dots, 36 × 44 targets); Annotate's private row, the Sign ink
  row, Add Image's border row and Whiteout's surface row now use them (Whiteout eyedropper = one more small dot).
- Annotate (`annotate_layout.dart`): page first in `DocumentCanvas` (key `page-preview`), tool strip fixed under it,
  settings scroll in 30 % of the body; document bar (name + "Page x of y") and the ‹ › row + "Page n" chip removed;
  undo / redo / items in the header; pages-grid button in the action bar removed (side nav); `dirty:`; full screen =
  page + palm chip + undo pill; floating mark bar keeps "add note" (its quick colours moved to the card's colour row).
- Palm rejection (#17): default ON; takes effect once a stylus pointer touched the page (`_stylusSeen`), so finger-only
  phones still draw; floating chip `palmToggle` with `PalmStatusDot` (green, 1.0 → 1.08 → 1.0, 2.4 s easeInOut,
  RepaintBoundary, still with reduced motion / off). Nothing persisted (no setting existed).
- Sign: `SignLayout` lost `pageBar`; preview in `DocumentCanvas`; subtitle removed; `dirty:` = something placed,
  `canRun` = a signature; ink row = `colorSwatches`.
- Add Image: page fills the canvas (no 12 dp frame, no zoom row: floating zoom pill `img-zoom`); doc/page/size chip
  removed; `dirty:`; border row = `fillSwatches`.
- Whiteout: page fills the canvas; undo/redo moved from the action bar to the header (+ floating in full screen);
  doc name + "Page x of y" row removed (its view buttons joined the masking-style row); warning compacted to a title +
  Redact link (body in the info tooltip); `dirty:` + `canRun` = a visible mask.
- Object controls (#16): one resize corner — the pictures' / signatures' stretch handle is gone (crop reshapes).

## Tests
- `round9_editor_tools_test.dart`: 11 tests, all pass (5 tools × canvas/nav/full screen/dirty/object controls, 5 ×
  single page, palm dot pulse).
- Existing tests to update/verify: see "Next".

## Next
- Update old-navigator assertions: round3_test (editor page chip), edit_sign_layout_test (Sign navigator),
  sign_ux_test (`pageBar:`), round8_gaps_test (#11 colour targets 36 × 44, Annotate row), object_controls_test
  (no `stretch` on pictures). Re-run the list in the commit message.
- l10n: `annPalmSub` new wording (en + tool/l10n/*_r9editor.json), run l10n_check + gen-l10n.
