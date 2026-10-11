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

## UI check on the emulator (x86_64 QA release, 2026-10-11)
- Scanner top row: 411 dp everything fits; 320 dp (density 540): close pinned, the row scrolls (arrows + fade), the
  QA Google button and the grid are reached by arrow / swipe and the grid toggles. Every control tappable.
- Settings → Appearance (320 dp): tint row one line, "PDF NOVA Red" selected; Light theme → "Background · Blush", rose
  canvas applied, one-line row. Fixed on the way: the chosen swatch is jumped into view inside its row (34623c6).
- Sign in: Google / Facebook / Microsoft, OR, Continue with Email; Facebook without ids → "Configuration required",
  no Facebook SDK start / crash at launch (logcat clean).
- Gradle fix 71e6307 (Base64 import) found by the x86_64 build. QA APK arm64: dist/PDF-NOVA-1.0.0-qa-arm64.apk.

## Next
- Owner: phone test (Edit Text preview + export, scanner row in French, colours); create the Facebook / Microsoft apps
  (HANDOFF "What the owner must provide" 1 / 1b), then a build with their ids → first real provider sign-ins.
