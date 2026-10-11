# Round 12 — progress (owner request: docs/history/owner-requests.md "2026-10-11 round 12"; stop line 90 % weekly)

Order (owner): 1 diagnose Edit Text style loss → 2 fix → 3 verify "scrolling → scrollingh" on the export → 4 scanner
top toolbar → 5–8 background / tint palettes → 9 UI test → 10–12 Facebook + Microsoft sign-in, end to end.

## Done (committed)
- **Edit Text (39fb430).** Root cause: the export already kept the typography (test/e2e/edit_text_round12_test.dart:
  Helvetica and an embedded Inter subset, edited line = the unchanged line below in family / size / weight / colour,
  same baseline, new words once). The EDITOR PREVIEW hid the line and redrew it as Flutter text in a guessed family
  (Helvetica → Liberation Sans, else the bundled twin / Inter) with Flutter's rasteriser and line box. Fix: the preview
  is PDFium's rendering of the edit from the same code as Save (`renderTextEditPreview`, `_applyExistingEdits`,
  `PdfiumPage.renderView`); test: preview pixels = exported pixels (< 1 % differ). Off under widget tests (fake time);
  rotated pages / OCR lines keep the old approximate preview.
- **Scanner top row (5d44aee).** Cause: the round-11 QA "Google" button pushed the fixed row past the width. Close
  pinned; the other controls in `PdfNovaHScroll` (edge fade + arrows).
- **Colours (e44e4e1).** One scrolling row each (28 px swatches, 44 dp targets) + "More colours" picker (custom colour
  persisted, background lightness 0.84–0.98); blush ("Rose poudré") default via key `lightBackground2`; 5 backgrounds +
  6 generated tints (white text ≥ 4.5:1 checked); crimson labelled "PDF NOVA Red"; no charcoal / near-black backgrounds
  (light theme only). Tests: test/widget/r12_colors_test.dart, phase4_test.
- **Facebook (41b19f4).** Parked round-9 branch merged + completed: SDK login → Firebase credential; Gradle decodes
  `PDFNOVA_FACEBOOK_APP_ID` / `_CLIENT_TOKEN` dart-defines into the manifest. Tests: account_facebook_test (4).
- **Microsoft:** already implemented (Firebase `signInWithProvider(MicrosoftAuthProvider)`, flag
  `PDFNOVA_MICROSOFT_SIGNIN`); needs the owner's Entra app (see report).
- Test runs: editor + round12 + colours + settings 90/90; account tests 20/20 (incl. email verification on resume).

## Next
- 9: emulator UI check (x86_64 QA build): scanner row at a narrow width, colour rows, sign-in buttons.
- QA APK (arm64) for the phone; final report (owner's 11 points); HANDOFF principal update; owner-requests full text.
