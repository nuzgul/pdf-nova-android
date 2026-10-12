# Owner request, 2026-10-12 — full end-to-end QA + bug-fix pass on the real phone (full text)

I have connected my REAL Android phone to the computer.

I want a COMPLETE END-TO-END QA + BUG-FIX PASS of the EXISTING PDF NOVA app directly on my connected phone.

This is NOT a quick smoke test.

TEST EVERY LITTLE THING.

Use the real connected Android device through ADB / Flutter tooling.

IMPORTANT EXECUTION RULE:

TEST → FIND BUG → INVESTIGATE ROOT CAUSE → FIX BUG → REBUILD → INSTALL UPDATED BUILD → RETEST THE SAME CASE → ONLY AFTER IT PASSES, MOVE TO THE NEXT TEST.

Do NOT collect 30 bugs and fix them at the end.

Fix each meaningful bug before progressing so later tests are performed against the corrected app.

Do not redesign unrelated functionality.

## 0. FIRST — PREPARE REAL DEVICE QA
Before testing:
1. Detect the connected Android phone: adb devices
2. Verify: device model, Android version, screen resolution, available storage, app package, current installed PDF NOVA version/build
3. Build latest app.
4. Install/update it on the connected phone.
5. Keep ADB/logcat available during the entire QA pass.
6. Clear old crash logs before major test groups.
7. Do NOT erase user/device data unnecessarily.
If a clean-install test is required: perform it deliberately later as a separate test.

## 1. TEST THE REAL APP — NOT ONLY AUTOMATED TESTS
Do NOT consider flutter analyze / flutter test sufficient. Interact with the actual application on the phone.
Use: taps, swipes, scrolling, long press, keyboard, back gesture, rotation if supported, app background/resume,
external file picker, share intents, notifications, camera, network changes.
Inspect screenshots and logcat when something looks wrong.

## 2. FIX-BEFORE-NEXT RULE
STRICT RULE: When ANY reproducible bug is found: STOP THE CURRENT TEST FLOW. Then:
1. reproduce it 2. inspect logs/code 3. identify root cause 4. implement proper fix 5. run format/analyze/tests as
appropriate 6. rebuild APK 7. reinstall/update on phone 8. repeat exact failing steps 9. verify bug is actually gone
10. check for obvious regression 11. continue testing.
Do NOT mark something fixed because code compiles. Verify it ON THE PHONE.

## 3. TEST BOTH THEMES
Test: Light, Dark, System. At minimum verify all principal screens in Light + Dark.
Check: contrast, text visibility, icons, cards, dialogs, bottom sheets, status/navigation bars, PDF canvas, toolbars,
color controls, disabled states.

## 4. STARTUP / INTRO
Test: cold launch, warm launch, resume, repeated launch, intro video duration ≈ 2.5–2.75 sec, correct light/dark intro,
no audio, no black/white flash, no logo clipping, smooth transition to app.
Verify PDF NOVA top logo is correctly sized and sharp.

## 5. HOME
Test every item on Home. Check: buttons, cards, quick actions, Recent documents, tool navigation, ads area for Free,
Pro state, logo, profile, scroll, back navigation. Tap EVERY visible actionable component.

## 6. TOOLS SCREEN
Test: list view, grid view, categories, search, filters if present, Pro badges, descriptions, info icons, scrolling,
every tool opens correct screen. Do NOT need to fully process every tool from this screen yet; verify routing first.

## 7. FILES
Test: empty state, existing files, categories, All Files, Scans, Converted, Signed, other current folders.
Recent: exactly latest 5 initially, Show More, +10 each request as designed.
Test: open, rename, delete, share, move where supported, sort/filter, metadata, file picker, add document.
Ensure there is no duplicate/useless Add Document button behind navigation.

## 8. PDF VIEWER
Use: 1-page PDF, multi-page PDF, large PDF, text PDF, scanned PDF.
Test: open, vertical/horizontal navigation, zoom, pinch zoom, double tap, page rendering, thumbnails, search,
selection, bookmarks, TOC, share, print if available, rotation, reopening same file, progress restoration.

## 9. GLOBAL PDF TOOL CANVAS RULES
For EVERY page-based tool verify: PDF uses maximum practical area; no useless page-number row below document;
navigation appears on page sides as designed; left/right navigation works; unavailable direction lower opacity;
single-page UI is clean; fullscreen icon appears at top-right of document; fullscreen/document-focus works; page remains
readable; pinch hint stays bounded to canvas; hint disappears/transforms correctly after interaction; Save/Apply button
NOT visible initially; Save/Apply appears ONLY after real change. Test these rules across multiple tools.

## 10. EDIT PDF — EXTREMELY IMPORTANT
Test actual text PDFs.
A. ADD TEXT — add text, move, resize where applicable, rotate, delete, undo/redo.
B. FONT LIBRARY — search, multiple Sans fonts, Serif fonts, Arabic fonts, weights, italic, colors, custom/import font
if supported. Export and reopen. Verify selected font is actually used.
C. EXISTING TEXT EDIT — This is CRITICAL. Find original existing PDF text. Change ONLY one character. Example:
Original "Long document for scrolling" → "Long document for scrollingh". Verify it preserves as closely as possible:
original font family, font size, weight, color, spacing, baseline, position. EXPORT. Close. Reopen exported PDF.
Verify again. Do not accept: Inter/default-font replacement, duplicate original text, ghosting, overlay, changed typography.

## 11. OCR + EDIT SCANNED PDF
Open a NON-EDITABLE scanned PDF. Run OCR. Then test: search, selection, Read Aloud, edit recognized text.
CRITICAL: Move OCR text without changing content. Moving should NOT change its appearance. Then edit one word.
Verify: closest original visual style, background reconstruction, no giant white rectangle, table lines remain,
neighboring text remains, no duplicate old text. Export and reopen. Search for NEW text. Old replaced text should not
remain searchable.

## 12. ANNOTATE PDF
Test: pen, highlighter, shapes, lines, arrows, colors, thickness, erase, select/move, delete, undo/redo.
Palm Rejection: must default ON. Green status dot: verify subtle continuous animation. Save button: must remain hidden
until first actual annotation.

## 13. REDACT PDF
Test: text/area selection, add redaction, move, resize, delete, redaction color, whole-page redaction, search PII if
implemented. Before any redaction: NO Apply button. After one: Apply appears smoothly. Apply real redaction.
Export/reopen. Verify redacted text: cannot be selected, cannot be copied, cannot be searched, cannot be extracted.
Do NOT accept merely drawing a black rectangle.

## 14. WHITEOUT
Test: add region, move, resize, delete, page navigation, export, reopen. Verify behavior matches intended
non-redaction Whiteout semantics.

## 15. SIGN PDF
Test: Saved signature, Draw, Type, Import image, Save to Vault, Add Date, move, resize, rotate if supported, delete.
Check: PDF page large enough, page navigation compact, one-line certificate disclaimer, no giant permanent settings
taking page space, save button appears only after actual change. Export/reopen.

## 16. SHARED OBJECT CONTROLS
Across text/image/signature/shape/redaction/etc verify: freely move object, one clear delete/X control, resize handle,
rotation handle where applicable, controls track object correctly during zoom. No broken position conversion when zoomed.

## 17. PAGE NUMBERS
Test: open → no Apply button, add numbering, position, format, starting value, page range, font, size, color. Apply.
Reopen same PDF in Page Numbers. If numbering was previously created by PDF NOVA: verify it can recognize/edit it
rather than blindly adding duplicate numbers.

## 18. HEADER & FOOTER
Open the tool. IMPORTANT: opening alone must NOT modify the document. Verify: isDirty == false and no Apply button.
Test Header/Footer: Left, Center, Right, text, date, page number, total pages, filename, image/logo, signature if
supported. Check tabs immediately below document as intended. Export/reopen.

## 19. WATERMARK
Test: text, image, opacity, rotation, size, position, page range, live preview, Apply only after change.

## 20. ADD IMAGE
Test: select from gallery/files, place, move, resize, rotate, delete, export, reopen.

## 21. ADD LINK
Test: URL, internal-page link if supported, link region, move, resize, delete. Export/reopen and tap actual link.

## 22. CROP
Test: precision crop, individual pages, multiple pages, reset, export/reopen.

## 23. ORGANIZE / MERGE
Test: select multiple PDFs, reorder, merge, preview, export. Verify page order.

## 24. SPLIT
Test: selected pages, ranges, every page if supported. Verify outputs are correct.

## 25. INSERT / REMOVE / DUPLICATE / ROTATE PAGES
Test each operation separately and in combination. Export/reopen and confirm real PDF structure.

## 26. REMOVE BLANK PAGES
Test with: truly blank page, nearly blank page, faint scanned page. Make sure legitimate pages are not removed incorrectly.

## 27. COMPRESS
Test: low, medium, high quality if available. Compare: output size, readability, image quality. Verify app does not
claim compression if output is larger without explanation.

## 28. REPAIR PDF
Use available test files. Verify: success/failure messages, no crash, repaired output opens. Do not fake repair.

## 29. PDF → OFFICE
Test: PDF → Word, PDF → Excel, PDF → PowerPoint. Verify: picker, progress, error handling, exported file really opens,
no fake output.

## 30. OFFICE → PDF
Test: Word → PDF, Excel → PDF, PowerPoint → PDF, separate Excel → PDF tool if implemented. Verify real conversion.

## 31. PDF → IMAGES
Test: PNG, JPEG, one page, multiple pages, resolution/quality options. Verify generated images.

## 32. IMAGE → PDF
Test: one image, multiple images, ordering, orientation, quality.

## 33. SCANNER — USE MY DESKTOP IMAGES
IMPORTANT: Use the images already available on my computer Desktop as scanner/image-processing test references.
Search Desktop for suitable image files. Do NOT move/delete originals. Use copies/temp files if needed.
Use Desktop images covering where possible: white document, colored document, medicine box, lotion/product box,
cookie/carton box, rectangular colored planar surface, table/desk background, difficult edge contrast.
If useful, push those image files to the connected phone with ADB into a temporary test folder or use the
application's gallery-import scan flow.

## 34. GOOGLE SCANNER
KEEP GOOGLE SCANNER. Test real camera too. Verify top scanner controls: accessible, horizontally scroll when necessary,
none are permanently half-visible/unreachable. Test: Auto scan, manual capture, flash, multi-page, gallery import,
retake, crop, rotate, filters, Done.

## 35. SCANNER — WHITE PAPER
Real camera test: white paper / dark background, white paper / light background, shadows, angled camera.
Verify: corner detection, perspective correction, no background, no black triangles, output flat.

## 36. SCANNER — COLORED PLANAR OBJECT
Use Desktop images AND real camera where practical. Test: medicine carton, lotion/product package, cookie/cardboard
box, colored card/label. These are FLAT / PLANAR surfaces. Verify: corners detected, manual corner correction works,
homography uses corrected corners, object background is removed/cropped appropriately, colors do NOT wash out.
Compare source vs processed. Check: saturation, contrast, highlights, hue, clipping.

## 37. SCANNER OBJECT/FINGER/PEN CLEANUP
If current feature supports foreign-object detection: test: finger over paper, pen over paper. Verify: detection,
user confirmation where appropriate, cleanup/inpainting, handwriting/signature is NOT silently removed.

## 38. SCAN FILTERS
Test: Original, Auto, Document, Color, Object if present, B&W, Grayscale. Verify text sharpening is useful but not
over-sharpened. Searchable OCR after scan: must default OFF if that is current requirement.

## 39. SCANNER PERFORMANCE
Measure approximately: camera opening time, capture, corner detection, processing, multi-page transition, final PDF
creation. Look for: freeze, ANR, memory spike, repeated decoding. Fix meaningful performance problems before continuing.

## 40. OCR
Test languages: English, French, Arabic, Spanish, German, Italian. Use appropriate test documents where available.
Verify: recognized text, searchable PDF, selectable hidden text layer, no major alignment issue.

## 41. READ ALOUD
Text-layer PDF: play, pause, page, speed/voice if available.
Scanned PDF: click OCR Text, OCR happens, remain inside Read Aloud, OCR result immediately becomes readable, user does
NOT need to save/reopen just to read. Test Live Text View.

## 42. MP3 EXPORT
If implemented: generate audio, progress, completion, play actual MP3.

## 43. SEARCHABLE PDF
Test: scan/image PDF → OCR → searchable PDF → reopen → select/search actual recognized text.

## 44. SUMMARIZE / AI TOOLS
Test all implemented AI tools. At minimum: Summarize, Key Points, Tasks/Deadlines, Translate, extraction tools,
Ask Across PDFs, AI Study, Ask PDF. Respect Free/Pro/ad rules. Verify: loading, errors, citations/page references where
supported, long documents, retry. Do NOT expose document contents in logs.

## 45. FREE AI AD FLOW
For a FREE user: AI tools allowed through ads: verify: Ad 1/2 → successful verified reward; Ad 2/2 → successful
verified reward → AI action unlocked. AI Study and Ask PDF: verify Pro-only if that is still current product rule.

## 46. ADMOB / FREE MONETIZATION
Test real implementation safely. DO NOT click real production ads yourself if doing so could create invalid traffic.
Use QA/test-device configuration for interactive QA where necessary. Verify: persistent ad region Home, Tools, Files;
15-sec active usage logic; safe transitions; 3 successful document operations; only SUCCESS consumes credit;
4th operation gated; rewarded reset to 3; Pro sees zero ads. Test SSV/backend state where environment allows.

## 47. PREMIUM / PRO
Test: paywall, monthly/yearly/lifetime currently configured, Restore purchase, entitlement persistence, app restart,
no ads for Pro, Premium animation is subtle. Do not perform real purchase unless a safe test billing setup exists.

## 48. LOGIN / REGISTER
EMAIL: create account, login, logout, wrong password, password reset if present, verify email, return to app,
Verified status updates WITHOUT logout/login.
GOOGLE: sign in, cancel, profile refresh. FACEBOOK: sign in if configured, cancel, callback.
MICROSOFT: sign in if configured, cancel, callback. Yahoo: verify Yahoo email works through normal Email registration.
If Facebook/Microsoft are blocked by missing provider credentials: report exactly what remains; do not fake passing result.

## 49. ACCOUNT MANAGEMENT
Test: Profile, plan, connected providers, Restore purchase, logout, delete account if implemented, verification state,
login persistence.

## 50. CLOUD DRIVES
Test separately: GOOGLE DRIVE, DROPBOX, ONEDRIVE. For each: connect → authorize → return to PDF NOVA → browse folders →
import file → open/edit → export back → verify file exists → refresh → disconnect → reconnect.
Test: OAuth cancel, revoked access, token expiration behavior where possible, network error.
If Dropbox/OneDrive require missing external configuration: report exact values/settings still required.
Do not mark them working based only on button navigation.

## 51. SETTINGS — TEST EVERY ROW
Open EVERY Settings option. Current practical order should be checked. Verify: Account & Plan first, Appearance,
Documents/Viewer, Scan/OCR, Storage, Cloud, Processing/AI, Security/Privacy, Notifications, Support, About.
Test every toggle/dropdown/button. Descriptions: maximum 2 visible lines. Long explanations via info icon.

## 52. APPEARANCE
Test: themes, background color, Rose P... default if no saved preference, horizontal color row, Tint colors,
More Colors, persistence after restart.

## 53. STORAGE
Test: save location, actual folders, permission flow, Documents folder, PDFs, Scans, Converted, Images, Signed, etc.
Verify exports actually appear where UI claims.

## 54. SECURITY
Test: biometric lock, app restart, lock/unlock, secure storage behavior, sensitive screens if applicable.
Inspect logs for accidental: tokens, passwords, PDF contents, OAuth secrets.

## 55. QUICK ACTION NOTIFICATION
Quick Action notification: ON by default after notification permission. Verify: sharp PDF NOVA icon, Scan, Edit PDF,
Sign PDF, Ask AI, X dismiss. Tap every action. Verify correct deep-link destination. Test disable/re-enable from Settings.

## 56. ANDROID SYSTEM BEHAVIOR
Test: Android Back, gesture back, app background/resume, screen lock/resume, permission denial, permission retry,
notification permission denial, keyboard behavior, orientation if supported, low-memory recreation where practical.

## 57. NETWORK TESTS
Test app under: normal Wi-Fi/mobile internet, temporarily offline, reconnect. Cloud/AI/ads must: fail gracefully,
not spin forever, allow Retry, preserve local work.

## 58. FAILURE/CANCEL PATHS
For every major tool, test at least: user cancels picker, invalid file, unsupported file, processing failure, back
during operation where safe, operation cancelled. App must not crash or incorrectly consume Free credits.

## 59. COMPLETION FLOW
For EVERY tool that ends in a completion/result screen: finish operation → result screen → tap Done.
Expected: return to SAME TOOL with fresh session. Not: Home or Tools unless that specific workflow intentionally
differs. Verify broadly.

## 60. PERFORMANCE / LARGE FILE
Test at least one larger PDF if available. Prefer: 100+ pages if test material exists. Check: opening, page
scrolling, thumbnails, search, editing, memory, export. Look for: ANR, OOM, severe lag, repeated full-file decoding.
Fix severe issues before continuing.

## 61. CLEAN CODE AUDIT WHILE TESTING
If you encounter: obsolete scanner code, dead feature flags, duplicate services, unused assets, abandoned
dependencies, TODOs pointing to already-replaced implementation — verify they are truly unused before removing.
Do NOT perform risky broad refactoring during QA unless it fixes real dead code/problem.

## 62. SCREENSHOT EVIDENCE
Capture useful screenshots during QA for: bugs before fix, bug after fix, important workflows, scanner results, OCR
editing, PDF text preservation. Do not generate hundreds of useless screenshots. Keep evidence organized.

## 63. BUG LOG
Maintain a structured temporary QA log. For each bug: ID, Area, Steps, Expected, Actual, Severity, Root cause, Fix,
Retest result, Commit/files affected. Example: QA-001 Edit PDF — Existing font lost after adding one character —
Severity: Critical … Retest: PASS.

## 64. SEVERITY
BLOCKER: app cannot complete fundamental workflow / data-loss / crash. CRITICAL: core feature functionally wrong or
unsafe. HIGH: important workflow broken. MEDIUM: noticeable usability/functionality bug. LOW: minor visual issue.
Fix Blocker/Critical/High immediately. Fix Medium immediately if practical and not risky. Low visual issues may be
batched only when they do not affect subsequent testing.

## 65. DO NOT HIDE LIMITATIONS
If some feature cannot be truly tested because of: missing Facebook credential, missing Dropbox App Key, unavailable
backend, payment sandbox setup, external service issue — state BLOCKED, not PASS. List exact prerequisite.

## 66. AUTOMATED REGRESSION AFTER FIXES
After meaningful fixes run: dart format . / flutter analyze / flutter test. Do not necessarily rebuild after a
documentation-only change. After code affecting runtime: rebuild/reinstall and verify on device.

## 67. FINAL CLEAN BUILD
At end: 1. flutter clean if appropriate 2. dependencies resolve 3. dart format . 4. flutter analyze 5. flutter test
6. build final QA APK 7. install final QA APK on phone 8. rerun critical smoke suite.
Critical final smoke suite: startup, open PDF, Edit existing text, OCR scanned PDF, scanner, Sign, Annotate, Redact,
conversion, Files, account, cloud, settings, notification, Free/Pro monetization.

## 68. HANDOFF DOCUMENTATION RULE
Do NOT spam HANDOFF.md with every tiny QA fix. Only add PRINCIPAL information: major feature fix, architecture change,
important unresolved blocker, external configuration required, major regression found/fixed, final QA status.
Minor spacing/color/icon corrections should not fill the handoff.

## 69. DO NOT STOP EARLY
Do NOT stop after "all automated tests pass" or "main flows look good." Continue through the entire practical test
matrix. Test EVERY reachable user-facing feature.

## 70. FINAL REPORT — I WANT A FULL REPORT
At the end create docs/FULL_DEVICE_QA_REPORT.md — a comprehensive report containing:
# PDF NOVA Full Android Device QA
## Test Environment (device, Android version, screen resolution, build number, date, APK tested)
## Executive Summary (total test cases, Passed, Fixed & Passed, Failed, Blocked, Not applicable)
## Bugs Found and Fixed (for EVERY bug: ID, feature, severity, symptoms, root cause, fix, retest result)
## Feature Test Matrix (every major feature with PASS / FIXED → PASS / FAIL / BLOCKED / N/A)
## Scanner Test Results (paper, colored planar objects, Desktop reference images, edge detection, manual crop, color
preservation, performance)
## PDF Editing Results (Add Text, existing text, font preservation, OCR editing, export/reopen)
## Authentication Results
## Cloud Drive Results
## Ad/Pro Results
## Security Results
## Performance Results
## Remaining Blockers
## External Configuration Still Required
## Final Release Readiness — give final assessment READY / READY WITH MINOR ISSUES / NOT READY and explain why.

## 71. RESPONSE TO ME AFTER COMPLETION
Do NOT send me updates for every tiny test. Work through the QA yourself. Only interrupt me if: physical manual action
is absolutely required; Google/Microsoft/Facebook asks for owner authentication/2FA; purchase confirmation requires me;
device shows a system dialog you genuinely cannot proceed through. Otherwise continue automatically.
When finished, give me: 1. concise summary 2. number of bugs found 3. number fixed 4. remaining blockers
5. release-readiness verdict 6. path to FULL_DEVICE_QA_REPORT.md 7. final APK path 8. final AAB path if built.
Then provide the COMPLETE detailed report file.

BEGIN NOW. First detect the connected phone and inspect the latest build.

---
Later message (same day, during the first build): "finish build then stop , i have to charge the phone , i will say proceed"
