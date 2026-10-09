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

## A2 real-phone performance (release QA app, Free, French, dark, Power saving ON) — done
- `dumpsys gfxinfo com.pdfnova.app.qa` counts **0 frames**: Flutter draws into its own SurfaceView, not through HWUI, so
  gfxinfo can't see it. Measured instead with `dumpsys SurfaceFlinger --latency '<id> SurfaceView[com.pdfnova.app.qa/…](BLAST)#n'`
  sampled every 0.4 s (128-frame ring, deduped by present time); jank = gap > 1.5× the median, gaps > 250 ms = idle.
  Panel 120 Hz (8.3 ms). Raw: `docs/round10/phone/a2_frames.txt`.
  | screen (adb input) | frames | janky | p50 / p90 / p95 / p99 ms | max ms |
  |---|---|---|---|---|
  | Home scroll ×10 (to the bottom dock and back) | 1966 | 0.4 % | 8.3 / 8.4 / 8.5 / 9.1 | 33 |
  | Viewer, 20-page PDF, 10 flings | 857 | 3.1 % | 8.3 / 8.5 / 8.7 / 16.9 | 33 |
  | Edit PDF: page next ×4, swipes, tool switch | 1115 | 0.5 % | 8.3 / 8.4 / 8.5 / 9.0 | 42 |
  | Edit PDF: drawing a shape (2 × 1.5 s drags) | 385 | **11.5 %** | 8.3 / 16.6 / 16.7 / 16.8 | **134** |
  | Sign: pages, tabs Coffre/Dessiner/Saisir/Image | 645 | 1.1 % | 8.3 / 8.4 / 8.6 / 16.6 | 142 (tab open) |
  | Sign: drawing on the pad | 463 | 0 % | 8.3 / 8.4 / 8.5 / 8.9 | 11 |
  | Read Aloud: open | 654 | 1.5 % | 8.3 / 8.5 / 8.6 / 16.7 | 150 (route open) |
  | Read Aloud: scroll ×6 | 829 | 0.4 % | 8.3 / 8.5 / 8.6 / 9.3 | 25 |
  Findings: (1) Home **idle** keeps drawing at ~120 fps (862 frames in ~7 s, nothing touched): the Premium pill's
  stars twinkle "all the time" by design (lib/core/design_system/upgrade_cta.dart `_twinkle.repeat()`), a constant GPU /
  battery cost on the main screen — owner decision (e.g. twinkle a few cycles then rest). Read Aloud idle also draws
  (243 frames / ~6 s); the viewer idle draws 0. (2) Edit PDF shape drawing runs at ~60 fps (p90 16.6 ms) with one 134 ms
  hitch, while the Sign pad stays at 120 fps — the place to profile next. (3) Route opens hitch once (140–150 ms).
- Cold start `am force-stop` + `am start -W` ×3: TotalTime **634 / 392 / 301 ms** (COLD each; first after another app ran).
- Scanner preview: **not run** — the QA app has no CAMERA permission and the scanner asks for it on open; granting it
  would change the phone's permission state.
- Recents snapshot behind the app lock: **not run** — App lock ("Verrouillage biométrique") is OFF in the app and turning
  it on asks for the device credential/biometrics (settings_screen.dart: `authenticate` before enabling).

## A4 release smoke (installed QA release) — done, all pass
- Redact on PDFNOVA_QA_Text.pdf: drag over the first lines → "Appliquer 1 caviardage" + "Utilise 1 opération gratuite •
  3 restantes" → confirm sheet "Appliquer le caviardage ?" → "Caviardage appliqué", saved
  `Documents/PDF NOVA/PDF/PDFNOVA_QA_Text redacted.pdf` (pulled: no extractable text, page flattened to an image, black bar
  over lines 1-2, "Second line of text." still visible: `a4_redact_saved_page_top.png`). Screens a4_redact_*.png.
- Convert PDF → Word (PDF en Office): "Convertir en Word (.docx)" → "Terminé !", `Documents/PDF NOVA/Word/PDFNOVA_QA_Text.docx`
  (2.8 KB; pulled: the three lines are there, merged into one paragraph). a4_convert_result.png.
- Dark theme: Home (a4_dark_home.png), Redact / Convert tools (a4_dark_tool_*.png) look right. Notes: the native test ad
  card stays white in dark; the SDK's "AdMob native ad validator" popup (test mode only) can float over a tool screen
  (seen over Redact) — test-ad artefact, not in production.
- "Terminé" on a result returns to the tool's document picker (by design?), not Home.
- An interstitial test ad opens after leaving a tool (Free): closed with BACK, never tapped.

## Phone state left
QA app on Home, Free plan 1 free operation left (2 used by A4). Files I added: /sdcard/Download/PDFNOVA_QA_Numbers.pdf,
PDFNOVA_QA_Text.pdf, PDFNOVA_QA_Long.pdf; outputs in Documents/PDF NOVA/PDF and /Word (not deleted). The debug app
(com.pdfnova.app) was reinstalled by the integration test run (--no-uninstall). Once, after BACK from the viewer, Edit PDF
showed an unsaved text box "7uui" on the 20-page test file that my adb input did not type (the owner may have used the
phone meanwhile) — discarded.
