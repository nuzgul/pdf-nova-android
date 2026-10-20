# Round 19 — progress (2026-10-15)

Request: `docs/round19/OWNER_REQUEST.md` (5 screenshots: rotated OCR "610" → "6100", viewer CTA, Restore Purchases for
guests, Settings order, intro not full screen; plus legal links in the app language).

## Done (host-tested)
- **Intro full screen.** Root cause: the 720×1280 (9:16) video was letterboxed (`AspectRatio` in `Center` = contain) on a
  flat colour that is not the video's edge colour → bands above/below on 19.5:9 / 20:9 phones. Now `FittedBox(cover)` with
  clip, centred; transparent status/navigation bars while it plays (`AnnotatedRegion`, removed with the intro; the app
  already draws edge to edge — targetSdk 36, cutout `shortEdges`). Logo safe zone x 80…640 of 720 stays whole up to
  20:9 (`PdfNovaVideoIntro.introLogoSafe`). Length unchanged (2.75 s + 280 ms fade, muted). Tests
  `test/widget/video_intro_test.dart`: 16:9, 18:9, 19.5:9, 20:9, S24 FE 1080×2340 cover the screen, no stretch, logo whole.
  Ceiling: screens taller than 20:9 crop the logo's outer edge slightly.
- **Viewer main action = Edit PDF** (`edit_text` tool, opens the same document on the page being read: new `page`
  query → `EditorWorkspace.initialPage`). Annotate moved to the viewer's More sheet (still in Tools too). Short CTA label
  `viewerEditPdf` (EN "Edit PDF", FR "Modifier", AR "تعديل", ES "Editar", DE "Bearbeiten", IT "Modifica") so the dock fits.
- **Restore Purchases only when signed in** (inside the `AuthSignedIn` rows; reacts to `authServiceProvider`).
- **Settings:** Night reading filter moved under Keep screen awake (Documents & Viewer).
- **Legal links in the app language:** `lib/core/utilities/legal_links.dart` (`LegalPage`, `legalUrl`, `openLegalPage`),
  source of truth `Localizations.localeOf(context)` (the app's resolved locale, not the device's). Site routes verified
  live: `/privacy`, `/terms` (EN), `/{fr,ar,es,de,it}/{privacy,terms}` → 200 with matching `lang` (`dir="rtl"` for ar);
  `/en/...` 308 → unprefixed; unknown prefix 404 → unknown codes open English. All 5 call sites (Settings, About/Privacy,
  Premium) use it.
- **OCR "610" → "6100" (white on blue, reading up the page, sticker after it).** Repro `test/core/ocr_lumia_sideways_test.dart`
  (turns = 3, inverted). Root causes: (1) digits were sized as lowercase (x-height) → "610" read 69 pt not bold
  (`_styled` in editable_ocr.dart: digits now count as capitals → 47.6 pt, bold); (2) the stroke-weight match skipped
  digit-only references; (3) new letters past the line's band were drawn on whatever was there — a white 0 on the
  white sticker vanished → `groundUnder` (scan_patch.dart) carries the line's ground on under new letters only where
  they would not read, as a straight band, never over the line's own letters. Result: new 0 correlates 1.00 with the
  scanned 0, "610" untouched, reopened line "6100" still turns = 3. Orientation/transform model unchanged (turns, angle,
  upright frame from round 18 already cover it; preview and save draw the same pieces).

## Tests
- `flutter analyze`: clean. OCR/edit suites (13 files, 77 tests) pass; round19 widget tests pass; full suite: see HANDOFF.

## Phone test 2026-10-19 (Xiaomi Redmi Note 13, 23124RA7EO, HyperOS / Android 15, adb `9dabaeae`)
QA APK built from 2af577c, installed by hand (HyperOS refuses `adb install`; taps need a SIM + Mi account for
"USB debugging (Security settings)"). French system language, font scale 1.1, 3-button navigation. Evidence `phone/`.
- PASS intro: cold start fills the screen edge to edge, no bars, no stretch, final logo whole. Finding: for ~0.3 s while
  the logo zooms in, the video's own logo is wider than the 20:9 crop → "NOVA" clipped (`1_intro_logo_clipped_mid_zoom.png`;
  source frame t≈1.4 s of `intro_light.mp4` already exceeds `introLogoSafe`). Only fix = thin bars again (owner's call).
- PASS viewer: main action Edit PDF / Modifier; Annotate in the ⋮ sheet (code). Finding: at font scale 1.1 in French
  the bar labels truncate ("Dem…", "Part…").
- PASS Restore Purchases: signed out = no row; signed in (Google) = row shown, spinner, then "No previous purchase was
  found for this Google account." (`3_restore_signed_in.png`).
- PASS legal links: fr → /fr/privacy, ar → /ar/privacy (RTL); legal BODY text now translated on the live site.
  Findings: (1) app in English on a French phone opens /terms, but the website 307-redirects by Accept-Language to
  /fr/terms (web side: honour an explicit English URL); (2) site header logo image broken on /fr/privacy (Chrome);
  (3) bottom buttons drawn under the 3-button navigation bar (nav bar 2270–2400 px): in-app Privacy page "Politique de
  confidentialité" button (centre tap hits Home) and the OCR sheet "Recognize text" button — bottom inset not applied.
- PASS OCR 610 → 6100 on a synthetic Lumia box (white bold on blue, reading up, white sticker after): detected Bold
  #FEFEFE 67.7 pt; the new 0 matches the scanned 0, not lost on the sticker, "Lumia 610" untouched; saved PDF reads
  "Lumia 6100", reopen restores OCR without re-running, line still sideways, search "6100" = 1 match. Minor: the
  line's outline box isn't re-fitted to the longer text in the editor preview. The owner's real photo is on the S24 FE.

## Phone-test fixes 2026-10-19 (host-tested; re-checked on the Xiaomi, see below)
- Bottom inset (3-button nav): `showPdfNovaSheet` wraps every sheet in `SafeArea(top: false)` (`useSafeArea` only
  covers the top) — fixes the OCR "Recognize text" sheet and every other PDF NOVA sheet; Help / About / Privacy lists add
  the bottom inset to their padding. Other full-screen lists with an explicit padding may still end under the bar
  (tool screens use ToolScaffold's bottom bar, which already handles it). Test `test/widget/nav_bar_inset_test.dart`.
- Viewer dock: labels shrink before they truncate (`PdfNovaFitText`, min 70 %), tighter dock padding, and a short dock
  key `viewerDockAi` (IA / KI / اسأل; the full "Ask AI" stays the accessibility label). Test in `round19_test.dart`:
  6 locales at 393 dp, font scale 1.1. German "Signieren" fits only at the 70 % floor.
- OCR outline: `TextEditPreview.target` / `upright` (from `ScanPatch`) — a changed line's outline fits the new words;
  checked in `ocr_lumia_sideways_test.dart` ("6100" box grows upward past "610").

Re-check on the Xiaomi 2026-10-19 (QA APK from 0f82ee0, `adb install -r` worked this time; app set to French, font
scale 1.1, 3-button nav; app language put back to English after). Evidence `phone/7_fix_*.png`.
- PASS Privacy page (fr): the full-policy button ends at 2226 px, above the nav bar (2270).
- PASS OCR sheet: "Reconnaître le texte" ends at 2204 px.
- PASS viewer dock (fr): Pages · Modifier · Signer · IA · Partager, all whole (Partager slightly smaller).
- PASS outline after "Lumia 6100" → "Lumia 61000": grows over the new 0. Found on the phone: on a reopened line the
  re-typeset word boxes were narrower than the scan (outline lost the "L") → the outline now grows the scanned box
  instead of replacing it (0f82ee0). Pre-existing: that reopened line's box stops just short of the "L" foot.

## Open / next
- Intro: DECIDED 2026-10-19 (owner) — keep full screen; the ~0.3 s mid-zoom clip of "NOVA" is accepted, no bars.
- The owner's real Lumia photo on the S24 FE (optional).
- Web: DONE 2026-10-19 — English /privacy, /terms, /delete-account no longer redirect to the browser language (web
  `src/proxy.ts`, commit 7c1bccc, live in 7e09669; fr browser → 200 English). The /fr header logo did not reproduce
  (assets 200, logo renders on live /fr/privacy at phone and desktop widths): no change; re-check on the next phone test.
