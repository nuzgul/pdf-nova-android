# Round 14 — progress (automatic + manual switch to Google's scanner)

Request: `OWNER_REQUEST.md`; plan: `PLAN.md`. Weekly usage 78 % at start (stop line 90 %).

## What was built (2026-10-12)
- `lib/core/scanner/scene_check.dart`: per live frame, on the analysis isolate's downsampled luma + two chroma planes,
  for the leading outline (the one the screen tracks, confidence ≥ minScore):
  - `surfaceShares`: paper share (≥ 60 % of the frame's white = its brightest 5 %, near-neutral once the light's tint is
    removed) and coloured share, on a 16 × 16 grid inside the outline;
  - `isObjectSurface`: AUTO's object rule (`classifyScan`): paper < 0.4 or coloured ≥ 0.25;
  - `isAimedAt`: the outline's centre within 20 % of the visible view's centre (both axes);
  - `isAimedObject` = both. Cost: one histogram + one pass over the 426 × 320 frame + 256 samples.
- Scanner screen: `LiveFrame.object`; the streak counts frames where the leader is an aimed object AND held still (its
  corners move < 6 % from the previous frame; a phone still moving over the desk restarts it). 5 frames (≈ 0.75 s) →
  `_scanWithGoogle(auto: true)` before the shutter. Our auto-capture waits while a streak builds. The status pill
  says "Object detected · opening Google's scanner" from the 2nd frame. Once per scanner visit: closing Google's
  screen returns to our camera, which never switches by itself again in that visit. Failure (no Play services): silent
  when automatic, a message when the user tapped the button.
- Modes: manual button in document, batch, receipt, business card, whiteboard; automatic in the single-page ones
  (not batch). Never in ID (front / back), double-sided, book, or a retake.
- Button right of the shutter (owner): full-screen layout = the right slot (where "Review (n)" stood; the thumbnail on
  the left still opens review); Stitch layout (batch, receipt) = next to the shutter, before AUTO, scaled down on very
  narrow phones. Icon + "Google" caption; tooltip / screen reader "Switch to Google's scanner". The QA-only top-bar
  button is gone; Google's scanner now ships in release builds.
- l10n: `scanUseGoogle`, `scanSwitchingToGoogle`, `scanGoogleUnavailable` (en + `tool/l10n/<loc>_r14scan.json`).

## Measurements (live path: 1280 × 960 YUV → 426 × 320, `test/core/scanner_switch_test.dart`)
Negatives (must not switch): 16 document scenes (13 synthetic benchmark pages, light-desk page, owner notebook
screenshot, synthetic notebook on dark wood) → 0; 10 bare desks (white / wood / dark wood / dark / grey, with and
without the mouse pad + keyboard clutter) → 0. Positives: synthetic coloured objects 8 / 9 (smallRedCarton: no live
outline at all); owner photos (test_assets/scanner_real, git-ignored) 5 / 10:

    photo                         leader paper / coloured   centre dx, dy   switch
    nokia_box_front_hand_a        0.05 / 0.06                -0.01, -0.02   yes
    nokia_box_front_hand_b        0.16 / 0.24                 0.03,  0.00   yes
    red_card_back_hand            0.45 / 0.48                -0.12,  0.05   yes
    red_card_front_hand           0.00 / 0.95                -0.13,  0.09   yes
    red_card_on_white_table       0.56 / 0.29                -0.06,  0.06   yes
    ibucare_blister_hand          0.02 / 0.01                 0.18,  0.33   no (the live leader is a wrong, off-centre quad)
    nokia_box_back_hand           0.52 / 0.11                 0.11,  0.08   no (leader = the white SFR sticker)
    aciclovir_box_hand_desk       0.60 / 0.05                -0.06, -0.13   no (white box; leader = white desk + hand)
    aciclovir_box_on_white_table  0.70 / 0.02                -0.03,  0.10   no (white box on a white table)
    ibucare_blister_on_white_table 0.91 / 0.00               -0.10, -0.09   no (leader = the white table)
Misses are white objects / white tables: colour cannot tell them from paper → the manual button.

Iterations: v1 (object surface only) caught 6 / 10 owner photos but 4 / 5 cluttered bare desks switched (the black
mouse pad leads at conf 0.9, off-centre 0.22–0.25) → centre gate 15 % → the emulator poster of red_card_back_hand
shows the card 15 % above centre (cover crop of a real framing) → 20 % + the held-still rule.

## Emulator (QA release, x86_64, Paperly_API35, camera = red_card_back_hand via tool/emu_scan.sh)
- Full-screen layout: the "Google" button sits right of the shutter; the card is outlined live.
- The automatic switch FIRED ~1–2 s after the scanner opened (logcat: our app started ML Kit's
  `GmsDocumentScanningDelegateActivity`). Play services on this emulator cannot download the scanner module ("No
  successful Zapp module downloads"), so Google's screen failed; the app came back to our camera (silent, auto off for
  the visit). The manual button then opened Play services' own "Something went wrong · Try again later · Cancel".
- Fix from that: the automatic switch must never open Play services' download / error screen by itself →
  MainActivity `googleScannerReady` (ModuleInstall.areModulesAvailable on GmsDocumentScanning; when not ready it asks
  Play services to install the module in the background, no UI); the screen asks once per visit and switches by itself
  only when ready. The button still opens Google's flow (download UI on first use is fine when the user asked).
- Re-checked with that build (03:32): scanner opened on the same card → no Google launch (0 starts of
  `GmsDocumentScanningDelegateActivity`), Play services logged the background request for mlkit.docscan.* (download
  fails on this emulator, no UI), the live outline and "Hold steady…" as normal; batch layout: gallery · shutter ·
  Google · AUTO.
- Not testable here: Google's screen itself and its pages coming back to our review (the module is missing on this
  emulator); the owner's phone has it (used the QA button in round 12/13).

## Checks
- `flutter analyze` clean; `scanner_switch_test` 4 / 4; `scan_perf_test` + `scanner_live_replay_test` 31 / 31.
