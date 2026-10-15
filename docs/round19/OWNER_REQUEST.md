# Round 19 — owner request (2026-10-15, full text; 5 screenshots attached in chat)

Continue modifying the EXISTING PDF NOVA Flutter Android app.

Use the attached screenshots as concrete references.

SCREENSHOT 1: Edit PDF / OCR text orientation bug — "610" is vertically/rotated oriented; I added another "0" but it does
not follow the original orientation and is effectively not visible/correctly rendered.

SCREENSHOT 2: PDF Viewer — the main red action currently defaults to "Annotate". I want "Edit PDF" to be the
primary/default action.

SCREENSHOT 3: Settings / Account & Plan — "Restore Purchases" is shown while user is not signed in. Hide it for guests.

SCREENSHOT 4: Settings — move "Night reading filter" below "Keep screen awake while reading".

SCREENSHOT 5: Startup/loading video — it does not cover the full phone screen; there are empty/gray areas at top and bottom.

Do NOT redesign unrelated screens. Preserve all existing functionality. Fix the underlying behavior, not just
screenshots/UI.

## P0 — STARTUP / LOADING SCREEN MUST BE TRUE FULLSCREEN
Current problem shown in screenshot 5: The intro/loading animation/video does NOT fill the physical screen. There are
visible empty/gray bands at the top and bottom. Fix this globally for supported Android screen sizes.
The loading screen must cover: full display width; full display height; status-bar region; navigation-bar / gesture
region; phones with different aspect ratios; notches / cutouts.
There must be NO visible: gray bar, black bar, white bar, app-background strip around the intro.

1. EDGE-TO-EDGE SPLASH — Implement proper Android edge-to-edge startup rendering. The intro container must occupy the
full physical display. Do not constrain it to SafeArea, Scaffold content bounds or normal app body bounds. During intro:
system bars should visually blend/be transparent where Android allows. After intro: restore the normal PDF NOVA
system-bar behavior.

2. VIDEO / INTRO SCALING — Use responsive cover behavior equivalent to BoxFit.cover but preserve the central PDF NOVA
logo/content. Do NOT stretch/distort aspect ratio. If cropping is necessary: crop outer decorative content, never the
main logo. The result should work on: 16:9, 18:9, 19.5:9, 20:9, tall Samsung devices. Test on the connected phone.
Keep the previously requested intro duration: approximately 2.5–2.75 seconds. No audio.

## P0 — OCR TEXT ORIENTATION STILL BROKEN
Screenshot 1 proves this is NOT fixed. The original OCR text "610" is vertically/rotated oriented. I added "0" but the
newly added character does NOT correctly inherit the original text orientation/transform and is not properly visible.
This must be fixed at the editing-engine level.

3. PRESERVE FULL OCR TEXT TRANSFORM — For EVERY OCR text object persist: page rotation, object rotation, baseline angle,
polygon orientation, text direction, transform matrix, width scale, writing direction, local coordinate system. Do NOT
represent OCR geometry as only x, y, width, height because this loses orientation.

4. EDITED CHARACTERS MUST INHERIT SAME TRANSFORM — If original text is "610" with an approximately 90° orientation and
user changes it to "6100", the entire final text "6100" must follow the EXACT same: direction, rotation, baseline, scale,
visual font, color, spacing. The added 0 must look as if it originally belonged to the printed "610".

5. FIX RENDERING ORDER / CLIPPING — Also investigate why the added character can become invisible. Check: clipping
rectangle, text object's transformed bounds, painter canvas save/restore, transform order, replacement mask size,
overflow clipping, page viewport clipping, export renderer, replacement background mask. The new character must not be
rendered outside an old fixed OCR bounding box and then clipped. When edited text becomes longer: recalculate
transformed bounds correctly.

6. ROTATED BOUNDING BOX — Do not calculate expansion in unrotated screen coordinates. Use object-local coordinates: text
layout → object transform → page transform → viewer transform. For rotated text, expansion after adding a character must
occur along the original text baseline/direction. Example: horizontal object: grow horizontally. 90° rotated object:
grow vertically in page coordinates according to its actual baseline.

7. PREVIEW AND EXPORT MUST MATCH — Use the same geometry/transform model for: Edit PDF preview, saved/exported PDF.
Test: OCR object "610" → add "0" → preview → Save as new PDF → close → reopen. PASS only if: 6100 is visible and all four
digits have the same orientation/style.

8. DO NOT REGRESS OCR VISUAL STYLE — Preserve all previous requirements: OCR editing must retain as closely as possible:
original visual font, size, weight, color, spacing, scan softness, background, surrounding graphics. Adding one
character must NOT rebuild the region using generic Inter/Roboto/etc.

## P1 — PDF VIEWER PRIMARY ACTION
Screenshot 2: When a PDF is opened from Files, the prominent central red action currently says "Annotate". Change the
DEFAULT primary action to "Edit PDF". So the bottom action layout should prioritize: Pages, Edit PDF, Sign, Ask AI,
Share — or the closest layout matching the existing architecture.

9. EDIT PDF PRIMARY CTA — The large central/red action becomes "Edit PDF" with the appropriate Edit icon. Tap Edit PDF →
open current document directly inside the Edit PDF tool. Preserve: current file, current page where practical, OCR state,
existing document session. Do NOT ask the user to select the same file again.

10. ANNOTATE STILL ACCESSIBLE — Do NOT remove Annotate. Make it accessible through: Edit PDF toolbar, More actions, tools
menu, or another logical secondary action. The request is only to change the DEFAULT primary Viewer CTA.

## P1 — RESTORE PURCHASES VISIBILITY
Screenshot 3: User is currently signed out, yet "Restore Purchases" is visible. I do NOT want this. Rule: AUTHENTICATED
USER → show Restore Purchases; GUEST / SIGNED OUT → hide Restore Purchases completely. Do not leave an empty
separator/space.

11. REACTIVE AUTH STATE — This must update immediately. Sign in → Restore Purchases appears. Sign out → Restore Purchases
disappears. No restart required. Use the real auth/session state. Do NOT fake it with a local UI boolean.

12. PRESERVE PURCHASE ENTITLEMENT ARCHITECTURE — Do not break: current Pro entitlement, purchase verification, restore
implementation, billing. Only control visibility according to authenticated state as requested.

## P1 — SETTINGS ORDER
Screenshot 4: Move "Night reading filter" to immediately BELOW "Keep screen awake while reading" inside DOCUMENTS &
VIEWER. The practical sequence should become approximately: Default Page Format, Default viewer mode, Keep screen awake
while reading, Night reading filter, PDF compression default, Smart categories. Do not change values/preferences. This is
only a Settings information-architecture change.

## P1 — LEGAL WEB PAGES MUST FOLLOW APP LANGUAGE
This applies to ALL external legal/help pages launched from PDF NOVA, including where applicable: Privacy Policy, Terms
of Use, Terms & Conditions, Legal Notice, Cookie Policy, Data Retention Policy, Account deletion information,
Subscription/payment terms, Help pages if localized. The website already supports 6 languages. When user taps a legal
link: APP LANGUAGE → SAME WEBSITE LANGUAGE.

13. LANGUAGE MAPPING — Use the application's REAL currently selected locale. App English → English; French → French;
Arabic → Arabic; Spanish → Spanish; German → German; Italian → Italian. Use the actual 6 languages already implemented.

14. DO NOT USE DEVICE LANGUAGE IF APP LANGUAGE DIFFERS — If Android phone language = French but PDF NOVA language =
Arabic then Privacy Policy must open in ARABIC. The source of truth is PDF NOVA selected app locale, NOT device locale,
browser locale, Google account locale.

15. CENTRALIZED LOCALIZED WEB URL BUILDER — Do NOT hardcode a different URL inside every Settings row. Create a reusable
mechanism similar to LocalizedWebUrlService / LegalUrlResolver: localizedUrl(LegalPage.privacyPolicy, appLocale). Map the
application's locale to the website's actual localization structure. First inspect the existing website URLs. They might
use /fr/..., /en/..., /ar/... or query parameters. DO NOT GUESS. Use the website's REAL route structure.

16. FALLBACK BEHAVIOR — If a requested localized page genuinely does not exist: fallback gracefully to the site's default
language. But first verify whether the localized route exists. Never open a 404.

17. ARABIC — For Arabic web pages: ensure the URL resolves to the real Arabic version. The web page itself should
correctly handle dir="rtl" but do not attempt to recreate the legal page inside Flutter if the requirement is to open
the website.

18. ALL EXTERNAL LINKS AUDIT — Search the project for: url_launcher, launchUrl, privacy, terms, legal, policy, help,
support. Ensure every appropriate localized PDF NOVA webpage uses the centralized locale-aware resolver. Do not fix only
Privacy Policy and leave Terms permanently in English.

19. TEST EXACT LANGUAGE FLOW — For all 6 languages: Change PDF NOVA language → open Privacy Policy → verify page language;
then Terms → verify page language. At minimum test actual URL, status and visible locale.

## P2 — UI REGRESSION CHECK
After these fixes test: Light mode, Dark mode, English, French, Arabic, at least one additional language. Check no:
overflow, clipped Settings text, missing separators, broken viewer toolbar, startup flash.

20. REAL DEVICE TEST — Use the connected Android device if available. Specifically verify:
A. STARTUP: Launch from fully closed state. Intro fills 100% of physical screen.
B. OCR ROTATION: Edit 610 → 6100. All digits visible and aligned.
C. VIEWER: Open PDF from Files. Primary red CTA = Edit PDF.
D. ACCOUNT: Signed out: Restore Purchases absent. Sign in: Restore Purchases present.
E. SETTINGS: Night reading below Keep screen awake.
F. LOCALIZED LEGAL PAGE: Set Arabic → Privacy opens Arabic. Set French → Terms opens French. Set English → Privacy opens
English.

21. AUTOMATED TESTS — Add/update tests for: full-screen intro layout/state, OCR rotated text bounds, transformed text
extension, viewer primary action, Restore Purchases auth visibility, Settings ordering, locale → website locale URL
mapping, legal-page fallback. Run: dart format . / flutter analyze / flutter test

22. HANDOFF RULE — Do NOT add every tiny visual adjustment into HANDOFF.md. Record only principal changes, for example:
"Fixed rotated OCR-text editing and localized external legal links." Keep documentation concise.

STRICT DEFINITION OF DONE — STARTUP is NOT fixed if any visible band remains above/below the intro on the test phone. OCR
is NOT fixed if 610 → 6100 causes the added 0 to disappear or ignore the original orientation. VIEWER is NOT fixed if
opening a file still makes Annotate the main CTA. PURCHASE UI is NOT fixed if Restore Purchases remains visible to
guests. SETTINGS is NOT fixed if Night Reading remains above Keep Screen Awake. LOCALIZATION is NOT fixed if an
Arabic/French/etc. app opens the English legal page.

FINAL REPORT — Keep the report concise. Report only: 1. Startup fullscreen root cause + fix; 2. Screen-size/device test
result; 3. Rotated OCR 610 → 6100 result; 4. OCR clipping/transform root cause; 5. Viewer default Edit PDF action status;
6. Restore Purchases auth visibility status; 7. Settings reorder status; 8. Legal-link localization architecture;
9. Languages tested; 10. flutter analyze/test result; 11. Real-device result; 12. Remaining blocker, if any. Do NOT say
fixed unless each corresponding acceptance test passes.
