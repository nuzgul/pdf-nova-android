# Test report: audit and fix pass (2026-09-25)

| Suite | Where | Result |
|---|---|---|
| `flutter analyze` | host | clean (0 issues) |
| Unit + widget tests (`flutter test`) | host | **131 passed** |
| Engine integration tests (`integration_test/engine_test.dart`) | Android emulator (API 35, x86_64), real PDFium / ML Kit / Tesseract | **12 passed** |
| Release APK UI checks | same emulator, minified release build with Google's official test ad units | see below |
| Backend HTTP layer | Node 24, local | health, 401, 404, 400, 501, 502, 429 as designed |
| OOXML output | python-docx / openpyxl | DOCX and XLSX open with no warnings |

## Host tests by area

| Area | Files |
|---|---|
| Temp files | `temporary_file_manager_test.dart`: 24 h sweep, protected paths (library, signatures, unrelated cache, look-alike names), manual clear, traversal refused, symlinks not followed |
| Search | `search_test.dart`: keywords (combine→Merge, shrink→Compress, scan, ocr, sign), cross-language, accent and Arabic folding, ranking, every tool live/titled/searchable |
| Top bar | `test/widget/top_bar_test.dart`: brand + UPGRADE, section kept as a screen-reader heading, 48 dp target, sparkle burst, reduced motion leaves nothing animating |
| Editor | `editor_model_test.dart`: anchored resize at 0/30/90/215°, aspect lock, min size, 45° snapping, rotated hit tests, shape outlines + fill/opacity, 30-frame drag = 1 undo step, empty gesture, z-order, duplicate, existing-text edits in history, font-trait detection, view→page affine for all four page rotations |
| Scanner | `edge_detect_test.dart`, `edge_detect_robust_test.dart`: low contrast + lighting gradient, thumb over the edge + printed text, textured desk, receipt vs document options, noise-only frame, time budget, smoother. `scan_processing_test.dart`: all filters, Document filter (shadow→white, ink dark, photo kept). `business_card_test.dart` |
| AI | `document_analyzer_test.dart` (12 types, field values + pages, masking, "Not specified", tasks incl. meeting items / French deadline / boilerplate excluded / empty), `ai_provider_test.dart` (mock transport: single request, map→reduce with real pages, deduped tasks, validated citations, multi-doc balance, translation split, quiz validation, malformed output, local fallbacks, no provider without credentials), `ai_response_test.dart`, `ai_prompts_sync_test.dart`, `test/widget/ai_not_configured_test.dart` |
| Conversion | `ooxml_test.dart`: hand-built DOCX (headings, runs, bullets, table, image, page break, Arabic) → blocks → PDF; DOCX/XLSX round trips; XLSX reader edge cases; PPTX package integrity + read-back; non-Office input fails cleanly |
| Ads | `monetization_coordinator_test.dart` (8 rules), `test/widget/tool_monetization_test.dart` (credits after success only, reward flows, 3rd export → ad only after save + Done, failed run not counted, premium none), `credit_repository_test.dart` |
| Robustness | `document_repository_test.dart` (invalid/empty output → no orphan, no DB row; Office MIME types), `performance_test.dart` (200-page budgets) |

## On-device engine tests (emulator)

These are the pre-existing 9 plus 3 new. The new ones cover:
- **editor export**: reads source font style from a real PDF, and writes rotated text, a rotated image, and all 8 shape kinds rotated with fill and opacity;
- **conversion**: DOCX → PDF keeps text, and PDF → XLSX/DOCX/PPTX produce readable files from a real table PDF;
- **AI on real extracted text**: invoice type, number, total and due date, plus tasks with deadlines.

## Release APK checks on the emulator

| Check | Result |
|---|---|
| First run: onboarding → UMP consent + Mobile Ads init in the same session (audit root cause 3) | ✅ logcat shows UMP + SDK after Skip |
| Top bar: "Paperly" + ✦ UPGRADE (sparkles seen), no section name; "Paperly, Home" semantics | ✅ |
| Home: "Tasks & Deadlines" chip | ✅ |
| Settings: "Default save location · Paperly library ›" one row; AI FEATURES: Cloud AI · Not configured ›, Local document search · Available ✓, explanation, "Data retention policy ›", "No training on your files"; temp size readout; no developer diagnostics in release | ✅ |
| Tools search "shrink" → Compress PDF only | ✅ |
| Interstitial, session rule: none at a tab switch after ~15 s; Google test interstitial at the first tab switch after 30 s; none again that session | ✅ |
| Interstitial, count rule: Text → PDF ×3, none after Done #1/#2, test interstitial after Done #3, never before the save finished; #5 (PDF → DOCX) showed one on Back | ✅ |
| Rewarded: 0 credits → offer → Google rewarded test ad → "+2 operations unlocked" only after completion → export continues → no interstitial right after | ✅ |
| Translate: "Cloud translation isn't configured yet.", 6 languages, button disabled, no Configure buttons in release | ✅ |
| PDF → DOCX on device: fidelity note shown, "Notes.docx" saved to the library | ✅ |
| Tasks & Deadlines on a document without tasks: exact empty message, "On-device" tag | ✅ |
| Summary card: type, pages, key facts with page chip, "Not specified", honest note | ✅ |
| Bug found and fixed during this run: DOCX results were typed octet-stream, labelled "TXT", and would have opened in the image viewer. Office MIME types were added, the placeholder shows the real extension, and Office results open through the share sheet. Covered by `document_repository_test.dart` | ✅ fixed |

## Not tested (and why)

- **Live camera scanning.** The emulator's virtual camera isn't a real document scene. The detector is covered by synthetic frames and still images; the live feel (overlay smoothness, auto-capture timing) needs a phone.
- **Editor gestures by hand** (drag/resize/rotate handles on screen). The geometry and history are unit-tested and export is device-tested; the handles still need a manual pass on a phone.
- **Business-card OCR of a real card**, **PPTX output opened in PowerPoint / Google Slides**, **dark mode and RTL (Arabic) layout passes**, **tablet layout**.
- **Cloud AI and cloud conversion end to end.** No provider key or backend exists in this environment. The HTTP layer, schemas and validation are tested with a mock transport and a local backend smoke test.
- **Play Billing** (needs Play Console products).
- The final arm64 APK (`dist/Paperly-1.0.0-test-arm64.apk`) can't be installed on the x86_64 emulator. The same code was verified as the arm64+x64 build; the only later change (Office MIME/labels/open) is unit-tested.

# UX and feature-quality pass (2026-09-26)

| Suite | Result |
|---|---|
| `flutter analyze` | clean |
| Host unit + widget tests | **210 passed** (new: tool info/popular order/search, storage routing + save location, box editor incl. phone-scale resize, link edit/highlight, sign pad gesture + layout transitions, header/footer model + export, scanner border cleanup, PDF layout + Word/PowerPoint writers, AI Study coverage/merge/assess/saved sets/views, splash wordmark) |
| Device conversion (emulator, real PDFium) | PDF → DOCX 1.4 s, PDF → PPTX 3.1 s for a 2-page report (title, justified text, table, chart, header, "Page X of Y") |
| Word 16 (COM) | converted DOCX opens without repair: 2 pages, 1 table (4 rows), 1 picture, title Inter 22 pt bold centred, header text, footer with PAGE/NUMPAGES fields; text edited in place; edited file saved (python-docx) and reopened in Word with the edit |
| PowerPoint 16 (COM) | converted PPTX: 2 A4 slides, page picture + editable text boxes with source fonts/sizes/bold |
| Live backend | `study` (compare TCP/UDP) and `study_assess` answer correctly; `/v1/convert/capabilities` empty until Adobe keys are set |

Release APK checks on the emulator (x86_64 release build): splash intro with wordmark; tool cards two lines + info buttons (own TalkBack nodes) + info sheet; Popular Tools order; Header & Footer 3 zones with live preview, applied and saved to `Documents/Paperly/PDF` (file listed with adb, success message "Saved to Documents/Paperly/PDF"); Sign PDF large pad, vertical strokes don't scroll, Place → placing layout with handles, drag moves, Delete → back to the pad; Redact preview box draw/select/Delete/"Apply 1 redaction". Found and fixed during this run: resize handles on boxes that are small on screen picked the wrong handle (box collapsed); grid card badge overlapped the info icon; grid descriptions cut at two lines.

Not verified on a device this time: Add Link text selection by hand, AI Study screen end to end in the app, live camera scanning, Android 7–9 folder picker.
