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

## Open / next
- Phone (S24 FE) not on USB during this round: build the QA APK and check on the phone — intro edge to edge from a cold
  start, viewer Edit PDF, Restore Purchases signed out/in, legal pages ar/fr/en, and the owner's Lumia box 610 → 6100.
- Website: the localized legal routes exist, but their legal BODY text is still English on the live site (site chrome
  is translated). Translated legal pages = web branch `legal-pages-i18n` (web lead to merge/deploy).
