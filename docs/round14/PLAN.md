# Round 14 — plan: automatic + manual switch to Google's scanner (2026-10-12)

Request: `docs/round14/OWNER_REQUEST.md`. Usage stop line: 90 % weekly (same as rounds 12–13; 78 % at start).

## Design
1. **Manual switch** (owner): a button right of the shutter in both capture rows (full-screen layout and the Stitch
   layout) opens Google's scanner. Replaces the QA-only top-bar button; ships in release builds. Only in modes Google
   can stand in for: document, receipt, business card, whiteboard, batch. Not in ID (front/back), double-sided (fronts
   then backs), book (spread split) or a retake (replaces one page).
2. **Automatic switch** (owner's choice a): the live analysis isolate already sees ~6–7 frames/s. A cheap scene check
   on the same downsampled frame says "the thing in front of the camera is not paper" (object / card / box / foil).
   When it holds for about a second and our tracker is not about to capture a page, the app hands over to Google's
   camera before the user presses the shutter: no second capture, zero extra time for documents.
   Strict: only when fairly sure (an empty desk while the user is still aiming must not switch).
   Single-page modes only (document, receipt, business card, whiteboard); not batch (would break the page rhythm).
3. **Back to ours**: closing Google's screen returns to our camera and stops the automatic switch until the scanner is
   reopened (no loop). Google unavailable (no Play services / module not downloadable): message once, ours stays,
   automatic switch off for the session.
4. Google's pages join the session as now (no detection of ours) → our review + AUTO processing.

## Order
1. Measure the trigger first (opt-in diag test): features of the live frame on the 10 real object photos
   (`test_assets/scanner_real/`, git-ignored) + synthetic objects (positives) vs the synthetic document benchmark,
   the real light-desk page, the owner's notebook, desk-only frames (negatives). Pick the strictest rule that still
   catches most objects; record the numbers in PROGRESS.md. If documents switch too often → owner's fallback (b).
2. `lib/core/scanner/scene_check.dart` (pure function on the downsampled planes) + unit test.
3. Scanner screen: run it in the live isolate, hysteresis over frames, hand-over, session flags; button right of
   the shutter (both layouts), l10n (6 locales via tool/l10n), remove the QA top-bar button.
4. analyze + scanner suites; QA APK only if the owner asks (round 13: "don't build the apk").
5. Docs: HANDOFF (scanner = ours + Google hand-over; Data safety note), TOOL_STATUS scanner row, HISTORY.
