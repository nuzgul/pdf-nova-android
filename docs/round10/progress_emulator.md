# Round 10 — emulator track (A3) progress

Device: emulator-5554 (Paperly_API35, x86_64, prod debug). Phone R5CX92TT0VB not touched (ANDROID_SERIAL=emulator-5554).
Evidence: `docs/round10/emulator/` (screens 540 px wide, logs trimmed). Raw runs: session scratchpad.

| # | item | status | result |
|---|---|---|---|
| 1 | camera-scan flow light + dark (`run_r8_coverage.sh NAME='^camera scan'`) | done | **PASS light + PASS dark** at 8234947: 0 failed checks, 0 steps not reached; saved `Scan …pdf` 48741 B (light) / 50143 B (dark), 1 page, no text layer |
| 2 | scanner posters dark (6) + light whiteOnBlack / colouredDocument / whiteOnWhite (`run_posters.sh`) | done | **8 of 8 PASS** (dark: whiteOnBlack, colouredDocument, penOnPage, whiteOnWhite, fingerOnEdge; light: whiteOnBlack, colouredDocument, whiteOnWhite); the sixth dark poster, light_desk_preview, is item 3. Table: `emulator/posters_metrics.txt` |
| 3 | light_desk_preview poster (#31) cleaned, rerun | todo | |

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
