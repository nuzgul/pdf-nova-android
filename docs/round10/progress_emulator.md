# Round 10 — emulator track (A3) progress

Device: emulator-5554 (Paperly_API35, x86_64, prod debug). Phone R5CX92TT0VB not touched (ANDROID_SERIAL=emulator-5554).
Evidence: `docs/round10/emulator/` (screens 540 px wide, logs trimmed). Raw runs: session scratchpad.

| # | item | status | result |
|---|---|---|---|
| 1 | camera-scan flow light + dark (`run_r8_coverage.sh NAME='^camera scan'`) | done | **PASS light + PASS dark** at 8234947: 0 failed checks, 0 steps not reached; saved `Scan …pdf` 48741 B (light) / 50143 B (dark), 1 page, no text layer |
| 2 | scanner posters dark (6) + light whiteOnBlack / colouredDocument / whiteOnWhite (`run_posters.sh`) | done | **8 of 8 PASS** (dark: whiteOnBlack, colouredDocument, penOnPage, whiteOnWhite, fingerOnEdge; light: whiteOnBlack, colouredDocument, whiteOnWhite); the sixth dark poster, light_desk_preview, is item 3. Table: `emulator/posters_metrics.txt` |
| 3 | light_desk_preview poster (#31) cleaned, rerun | done | clean poster (crop only): **FAIL at ZOOM 0.8** light + dark (the outline's top / right sides = the harness's ZOOM inset border); **PASS at ZOOM 1** light + dark (no inset; crop corner error 1.12 %, A4 1.415, desk left 0.54 %). Green overlay kept (baked in, no clean original). Table: `emulator/ldp_metrics.txt` |

## Log
- Posters: round 8's set `scratchpad(cf5f21df)/r8/posters` copied to this session's scratchpad (`P=`); `run_posters.sh`'s
  default `P` (r4/posters) is empty now.
- Scanner code (`lib/core/scanner`, `lib/features/scanner`, `lib/features/scan_review`, `scanner_device_test.dart`) is
  unchanged since 60bd9d1 (round 8's last poster run); shared layers (design system, ads, Settings) changed in round 9.
- light_desk_preview source: the only source is the owner's 388x806 screenshot (`test/fixtures/scanner/light_desk_preview.png`);
  round 8's poster = its camera area [0,120,388,655] x3.737. No clean original anywhere (repo, test_assets, old
  scratchpads: the CamScanner shot of the same desk survives only as a sidecar json). The green overlay is baked in.
  Clean poster = `docs/round10/emulator/make_light_desk_poster.py`: crop only (4,120,388,638): drops the preview's dark
  frame strip (columns 0-2, a straight vertical edge) and its rounded bottom corners (rows 641+); no pixel edited.
- Task 1 (14:19-14:34): emulator default camera (virtual scene, 1024x768). Light 01:12 and dark 01:15 `All tests passed!`.
  Screens `emulator/camscan_*_{light,dark}.jpg`, logs `camscan_{light,dark}_log.txt`. Seen, not counted: the dark run's
  review page has shifted colours (brown -> magenta, green -> cyan): its crop started in the scene's yellow wall, which
  the Document filter white-balances to as paper (processing has no theme input; the light crop held a white strip).
  The light review offered "Clip over the page" on the scene (not a document; the flow has no object check).
- `run_posters.sh` needs Git Bash path conversion (Windows python gets `/c/...` paths): run it WITHOUT `MSYS_NO_PATHCONV`.
- Task 2 dark (14:39-15:09, 8234947, `run_posters.sh` ZOOM 0.8, round 8's posters, `OBJECT_penOnPage=pen`,
  `OBJECT_fingerOnEdge=finger`): whiteOnBlack, colouredDocument, penOnPage, whiteOnWhite, fingerOnEdge all PASS
  (numbers in the table below). light_desk_preview's first light run (clean poster) never started: emu_scan's unlock gave
  up after the boot ("still locked"); a keyguard watcher now unlocks during the batch, the poster is queued again.
- Task 3, clean poster, dark, ZOOM 0.8: FAIL. Crop quad (0.282, 0.109) (0.948, 0.100) (0.854, 0.699) (0.192, 0.748) vs
  truth (0.258, 0.280) (0.680, 0.250) (0.881, 0.695) (0.187, 0.748): left and bottom sides right, but the top side is
  now the ZOOM 0.8 inset's top border (poster top at y 0.10) and the right side its right border (x 0.90); the outline
  takes in the keyboard / cables, the review offers "Clip over the page" (3 clips), the test stops at "nothing over this
  page". The screenshot's own frame strip is gone from the winner; the remaining border is the harness's ZOOM inset.
  Queued: the same poster light at ZOOM 0.8 (like-for-like with round 8), then ZOOM 1 light + dark (no inset at all:
  the poster covers the frame; nothing edited; the page's left / right corners then sit outside the visible preview).
- Task 2 light (15:36-15:57): whiteOnBlack, colouredDocument, whiteOnWhite PASS; numbers identical to dark (same crop quads,
  readability, page sizes) except auto-capture time (whiteOnBlack 11.4 s light / 14.0 s dark). Same values as round 8
  (device_round_3 D19 / D20). Looked at every review screen (`emulator/poster_*_review*_{dark,light}.jpg`): right theme,
  B&W Doc icon visible, no overflow; pen and finger gone after Remove. whiteOnWhite readability 1.7 % (photo 2.5 %): the
  poster's text is blurred (blur=5), the check is the page proportions (1.413).

| theme | poster | auto-capture | crop corner err % | readability (photo) | saved page | result |
|---|---|---|---|---|---|---|
| dark | whiteOnBlack | 14.0 s | 0.04 | 91.6 % (89.1 %) | 210x297 pt, 1.413 | PASS |
| dark | colouredDocument | no (conf 0.24) | 0.34 | 27.9 % (25.6 %) | 215x305 pt, 1.415 | PASS |
| dark | penOnPage | 8.7 s | 0.14 | 13.3 % (8.9 %), pen offered + removed | 204x288 pt, 1.413 | PASS |
| dark | whiteOnWhite | no (conf 0.66) | 0.16 | 1.7 % (2.5 %) | 230x325 pt, 1.413 | PASS |
| dark | fingerOnEdge | 9.4 s | 0.07 | 66.4 % (66.4 %), finger offered + removed | 201x284 pt, 1.415 | PASS |
| light | whiteOnBlack | 11.4 s | 0.04 | 91.6 % (89.1 %) | 210x297 pt, 1.413 | PASS |
| light | colouredDocument | no (conf 0.24) | 0.34 | 27.9 % (25.6 %) | 215x305 pt, 1.415 | PASS |
| light | whiteOnWhite | no (conf 0.66) | 0.16 | 1.7 % (2.5 %) | 230x325 pt, 1.413 | PASS |
- Task 3 runs (16:02-16:24): clean poster light ZOOM 0.8 = the dark result exactly (same quads, same 3 clips, FAIL).
  ZOOM 1 (`ZOOM=1 run_posters.sh`; the poster covers the 3:4 frame, 5.7 px cropped top and bottom, no inset, no smear):
  light and dark PASS, identical numbers: live leader conf 0.49 (not ready, no auto-capture: the known live miss,
  SCANNER_ARCHITECTURE), crop quad (0.201, 0.224) (0.733, 0.187) (0.962, 0.748) (0.123, 0.809) vs truth (0.198, 0.225)
  (0.725, 0.188) (0.976, 0.744) (0.108, 0.810): max corner error 1.12 % of the long edge, desk left 0.54 %, page cut
  2.03 %; QUALITY issues [] objects [] (bend true); no object offer; saved 291x411 pt, aspect 1.415 (A4 1.414), no text
  layer. Output page `emulator/ldp_out_page_zoom1.jpg`: the paper only, flattened; the baked overlay's lines show
  (cyan after the Document filter). Quads drawn on the photo: `ldp_photo_quads_zoom{0.8,1}.jpg` (blue truth, red
  crop, yellow = visible preview edges).
  Caveat (honest limit): at ZOOM 1 the page's left / right corners lie outside the emulator's visible preview
  (x 0.108 and 0.976 vs visible 0.127-0.873), so a person on this emulator would not see them; the detector works on
  the whole frame. At any ZOOM < 1 the inset's top border lies inside the frame and the page's right corner nearly
  touches the inset's right border (this scene runs to the screenshot's edges), so the poster cannot be shown with
  margins without the harness border. No detector change, no pixel edited. A real re-shoot (paper on a light desk,
  margins on every side, no app overlay) needs a phone camera (owner).
- Control (is the crop needed at ZOOM 1?): round 8's poster at ZOOM 1. Three tries failed before the scan ("no
  CameraPreview"; CameraX "No available camera", `dumpsys media.camera` 0 devices, camera.provider.ranchu
  `listQemuCameras failure`). Cause: the `-camera-back imagefile:` path length, not the poster: the same image in a
  short folder gives 1 camera device; `imagefile|<path>` of 175 chars works, 179 fails. Gotcha for run_posters.sh:
  keep OUT short (its emu_poster.png path goes to the emulator). Rerun with OUT=emu10/z1old.
- Control result (16:59-17:08): round 8's poster at ZOOM 1 FAILS: saved 279x361 pt, aspect 1.295 (`Expected < 0.06,
  Actual 0.119`); crop quad (0.209, 0.209) (0.738, 0.172) (0.945, 0.698) (0.140, 0.751) vs truth (0.206, 0.211)
  (0.728, 0.174) (0.976, 0.725) (0.117, 0.790): the bottom side follows the baked green overlay line, the live leader's
  left side is the screenshot's frame strip (x 0.006). `emulator/ldp_photo_quads_zoom1_round8poster.jpg`. So both
  artefacts mattered: the crop (screenshot frame) AND no harness inset (ZOOM 1) are needed for the pass; the overlay
  line can still win a side (it did on the uncropped poster), so the clean pass is not proof against the overlay.

## Result (A3)
1. Camera-scan flow: PASS light + dark (8234947).
2. Posters: 8 / 8 PASS (dark whiteOnBlack, colouredDocument, penOnPage, whiteOnWhite, fingerOnEdge; light
   whiteOnBlack, colouredDocument, whiteOnWhite); numbers = round 8's.
3. light_desk_preview: clean poster (crop only) FAILS at the standard ZOOM 0.8 (inset border wins two sides),
   PASSES at ZOOM 1 light + dark (corner error 1.12 %, A4 1.415). Round 8's poster fails at ZOOM 1 (control).
   No scanner regression seen; no app code changed. Left: a real light-desk photo without the overlay, with margins
   (phone camera, owner) to retire the screenshot poster; emulator left running with the round-8 poster as camera.
