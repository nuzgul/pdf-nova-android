# Round 8 — final report (2026-10-08)

Code at `60bd9d1` (scanner-fix merge); docs up to the commit that adds this file. Nothing pushed or deployed.
Evidence: `docs/round8/qa/` (LEDGER.md, COVERAGE.md, device_round_*.md, evidence/, screens/), `docs/TOOL_STATUS.md`.
An independent checker reviewed the QA claims against this evidence; its corrections are applied below.

## Totals
- 70 owner items: every one has a row in `docs/round8/qa/COVERAGE.md` (test name or the reason it cannot be tested here).
- PC tests: 147 test files pass at the current code (each confirmed at a commit with no relevant change since); 3 env-gated.
  `flutter analyze`: no issues (rerun by the checker).
- Emulator: 16 flows + My designs pass in light and dark (D16/D17/D18). Loop: round 1 found 16 problems, round 2 found 8
  (1 regression), round 3 found 0 regressions; 14 fixed (list below).
- APK: `dist/PDF-NOVA-1.0.0-qa-arm64.apk` (91,330,657 B, QA flavor, Google test ad ids). The release build was smoke-tested on
  the emulator as its x86_64 twin (Edit PDF, Sign, Scan, light; 0 crashes). The arm64 file itself needs a real phone.

## The 19 points
1. **Canvas / full screen / navigator** — done (#1–3, #8–10). Host + device.
2. **Edit PDF style + duplicate text** — done (#38–40, #42, #43). Style kept (Georgia/Gelasio/Noto Naskh), old text gone after
   reopen, Arabic and OCR lines. #41: lines and phrases are one box; paragraphs are not grouped (by design).
3. **Scanner** — mostly done. Fixed: finger offer on a softly shaded finger, page proportions, colour, sharpening, sliders,
   compact review, OCR off by default. **Failed: #31** the light-desk test photo — the outline still includes the desk. Cause:
   that emulator photo has an inset frame and an old green overlay; the clean copy of the photo passes on the PC. Next: re-shoot it.
   Owed: dark rerun of the scanner photos and the camera flow after the last scanner fix (no time left in the 3 h).
4. **Sign** — done (#44–47); dark pad ink now visible (fixed).
5. **Read Aloud OCR** — done (#34), 100 % of the words on device.
6. **Redact** — done (#56–61); true removal (no text, no trace in the bytes); dark button contrast fixed.
7. **Header/Footer, Page Numbers, Letterhead** — done (#48–51); 150-page numbering on device.
8. **PDF ↔ Office + Excel → PDF** — done (#52–54): PDF→Word 100 %, Word→PDF 97 %, Excel→PDF 96.4 % of the words.
   Known limit: a formula saved without its value (the test invoice's total, made by a script, not by Excel) prints empty.
   Real Excel files save the value. #55 visual comparison needs Microsoft Office on the PC (not run).
9. **Files / Settings** — done (#13–16, #20): bigger logo, one add action, Recent 5 + Show more, Settings one-line rows.
10. **Cloud** — app side done and tested with fakes (#17). Real connect needs your developer apps (see 19).
11. **Account** — app side done (#18). Real sign-in needs your Microsoft/Facebook apps; QA does not sign in.
12. **Ads / counters / AI gate** — code done and PC-tested (#64–66). Emulator: **not tested, your decision** (needs a real phone).
13. **Pro** — done (#19): one verified gate, server check. Real purchase needs Play Console products (see 19).
14. **Templates / import** — done (#62 +1 free +3 Pro per category, #63 My designs on device).
15. **Security** — done (#67) on PC + device open-with. The recent-apps snapshot behind the phone's PIN needs a real phone.
16. **Performance** — done (#68): editor/sign/Read Aloud/conversion stalls removed; 150 pages ready in 1.4 s on emulator.
    Frame timings need a real phone.
17. **Tests** — see Totals. Selector `tool/affected_tests.py` reruns only what a change touches.
18. **APK** — `dist/PDF-NOVA-1.0.0-qa-arm64.apk`.
19. **Your side (blocked on you)** — Microsoft Entra / Facebook / Dropbox developer apps + Google Drive consent screen
    (`docs/round7/OWNER_SETUP.md`); Google 2-step verification; Play Console products + `PLAY_SERVICE_ACCOUNT_JSON` /
    `PLAY_PACKAGE_NAME`; AdMob server-side verification and production ad ids; `GROQ_API_KEY`; Kaspersky exclusions;
    Lato licence and Arabic fonts decision.

## Fixed in this QA loop
Settings one-line rows · colour dots + More colours (Edit PDF, Annotate) · "Preview all" label cut · open-with landed on an
error page · My designs check · scanner page proportions · finger offer · object controls X off screen when zoomed
(regression) · Sign ink invisible in dark · Redact button contrast in dark · landscape page cut in the viewer · ad slot
retry after consent · interstitial counting in the test · test runner name filter.

## Failed
- #31 light-desk scanner photo (see point 3).

## Partial / not tested (with reason)
- #4 no negative test that Save stays hidden after a failed change.
- #29 finger offer: light passes on device, dark not rerun (time).
- #26/#27 scanner photos on device: last pass before the final scanner fix; PC part current.
- #12, #22–25, #32 scan review: PC current; device after the final scanner fix only in the light release smoke.
- #55 Office visual comparison (needs Microsoft Office). #64–66 ads on device (your decision). #67/#68 real-phone parts.
- Release smoke: Redact, Convert and dark theme not smoked (3 h limit). 15 older device suites from rounds 2–6 not rerun in round 8.

## Left to do (next session, in order)
1. Emulator: camera-scan flow light + dark and all scanner photos at the current code; re-shoot the light-desk photo.
2. Release smoke of Redact, Convert, dark theme; install the arm64 APK on a real phone (also covers ads, frame timings, PIN snapshot).
3. Compare tool's "replaced" pill is low-contrast in dark (about 2.5:1).
4. Your items in point 19.
