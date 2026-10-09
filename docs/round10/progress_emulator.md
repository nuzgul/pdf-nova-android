# Round 10 — emulator track (A3) progress

Device: emulator-5554 (Paperly_API35, x86_64, prod debug). Phone R5CX92TT0VB not touched (ANDROID_SERIAL=emulator-5554).
Evidence: `docs/round10/emulator/` (screens 540 px wide, logs trimmed). Raw runs: session scratchpad.

| # | item | status | result |
|---|---|---|---|
| 1 | camera-scan flow light + dark (`run_r8_coverage.sh NAME='^camera scan'`) | done | **PASS light + PASS dark** at 8234947: 0 failed checks, 0 steps not reached; saved `Scan …pdf` 48741 B (light) / 50143 B (dark), 1 page, no text layer |
| 2 | scanner posters dark (6) + light whiteOnBlack / colouredDocument / whiteOnWhite (`run_posters.sh`) | running | |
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
