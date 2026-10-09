# Round 10 — phone track (S24 FE, R5CX92TT0VB)

## A1 Page Numbers tap on the phone — TEST problem, app OK
Root cause (evidence): the two failed runs missed the tile, never the app logic.
- Run 1 (`docs/round9/qa/phone/flows.log` l.45-50): `tap(pn-pos-BL)` at (121.7, 847.9) dp → "would not hit test"; the hit
  result is a white MaterialIcons glyph in an Opacity = the arrow of the floating "More options below" pill.
  By hand on the release QA app (`docs/round10/phone/a1_pn_open_bl_under_pill.png`, uiautomator): "En bas à gauche"
  [262,2171][377,2276] px sits inside "Plus d'options plus bas" [232,2159][848,2285] px; its centre (319,2223) px /2.625
  = (121.5, 846.9) dp = the test's tap point. `ensureVisible` does not scroll a tile already (partly) in view.
- Run 2 (`flows_pn.log`, after the added `drag(ListView, -120)`): tap at (121.7, 543.9) dp hits `RenderImage` = the page
  preview: the drag (instant move → fling) carried the tile ~300 dp up, past the settings list's top edge (list viewport
  starts at ~624 dp on the phone), so it was clipped under the preview.
- App check by hand: slow swipe, tap BL → "Appliquer la numérotation" + "Tout voir" appear
  (`docs/round10/phone/a1_pn_bl_tapped_apply.png`). Dirty logic fine (`_change` sets `_touched`; BC is the default).
Fix: integration_test/round9_device_test.dart — `Scrollable.ensureVisible(element, alignment: .5)` (tile centred in the
settings list, clear of the pill and of the preview), drag removed. The same miss hid in step 2: the first fixed run passed
but logged "would not hit test" for `pn-pos-TR` (reopened file: the notice card pushes the grid onto the pill), so "moved
top right" was never really tapped (the check only counted numbers) → TR centred the same way + new checks "bottom left
chosen" / "top right chosen" (the position pill text). No app change, so no host test.
Proof: lock → `flutter test integration_test/round9_device_test.dart -d R5CX92TT0VB --flavor prod --no-uninstall --name
"Page Numbers"` 14:25–14:29 → `page numbers 1st: [[1], [2], [3]]`, `2nd: [[5], [6], [7]]`, 0 failed checks, All tests
passed, no hit-test warning (`docs/round10/phone/a1_pn_run.log`). Lock released.

## A2 performance — pending
## A4 release smoke — pending
