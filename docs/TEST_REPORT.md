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
| Top bar: "PDF NOVA" + ✦ UPGRADE (sparkles seen), no section name; "PDF NOVA, Home" semantics | ✅ |
| Home: "Tasks & Deadlines" chip | ✅ |
| Settings: "Default save location · PDF NOVA library ›" one row; AI FEATURES: Cloud AI · Not configured ›, Local document search · Available ✓, explanation, "Data retention policy ›", "No training on your files"; temp size readout; no developer diagnostics in release | ✅ |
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
- The final arm64 APK (`dist/PDF NOVA-1.0.0-test-arm64.apk`) can't be installed on the x86_64 emulator. The same code was verified as the arm64+x64 build; the only later change (Office MIME/labels/open) is unit-tested.

# UX and feature-quality pass (2026-09-26)

| Suite | Result |
|---|---|
| `flutter analyze` | clean |
| Host unit + widget tests | **210 passed** (new: tool info/popular order/search, storage routing + save location, box editor incl. phone-scale resize, link edit/highlight, sign pad gesture + layout transitions, header/footer model + export, scanner border cleanup, PDF layout + Word/PowerPoint writers, AI Study coverage/merge/assess/saved sets/views, splash wordmark) |
| Device conversion (emulator, real PDFium) | PDF → DOCX 1.4 s, PDF → PPTX 3.1 s for a 2-page report (title, justified text, table, chart, header, "Page X of Y") |
| Word 16 (COM) | converted DOCX opens without repair: 2 pages, 1 table (4 rows), 1 picture, title Inter 22 pt bold centred, header text, footer with PAGE/NUMPAGES fields; text edited in place; edited file saved (python-docx) and reopened in Word with the edit |
| PowerPoint 16 (COM) | converted PPTX: 2 A4 slides, page picture + editable text boxes with source fonts/sizes/bold |
| Live backend | `study` (compare TCP/UDP) and `study_assess` answer correctly; `/v1/convert/capabilities` empty until Adobe keys are set |

Release APK checks on the emulator (x86_64 release build): splash intro with wordmark; tool cards two lines + info buttons (own TalkBack nodes) + info sheet; Popular Tools order; Header & Footer 3 zones with live preview, applied and saved to `Documents/PDF NOVA/PDF` (file listed with adb, success message "Saved to Documents/PDF NOVA/PDF"); Sign PDF large pad, vertical strokes don't scroll, Place → placing layout with handles, drag moves, Delete → back to the pad; Redact preview box draw/select/Delete/"Apply 1 redaction". Found and fixed during this run: resize handles on boxes that are small on screen picked the wrong handle (box collapsed); grid card badge overlapped the info icon; grid descriptions cut at two lines.

Not verified on a device this time: Add Link text selection by hand, AI Study screen end to end in the app, live camera scanning, Android 7–9 folder picker.

# Release readiness and conversion-fidelity pass (2026-09-26, evening)

| Suite | Result |
|---|---|
| `dart format .` | done at the project's 200-column width (`formatter: page_width: 200` in analysis_options.yaml) |
| `flutter analyze` | clean |
| Host unit + widget tests | **223 passed**. New: `pdf_to_office_fidelity_test.dart` (side-by-side blocks, shapes behind text, borderless tables on the PDF's columns, right-aligned amounts, tab stops, European amounts in Excel, and end to end through the host PDFium library: coloured band, amounts table, layout grid, transparent signature), `insights_test.dart` (prompt/schema, one request per short document, whole-document coverage + merge, invented pages dropped, empty results), `show_in_folder_test.dart` (button only when the file is in the visible folder; opens that folder), header/footer: every font in regular and bold exported and read back with its font name, Popular Tools without Compress/Split |
| PDF → Word acceptance (Word 16 via COM, read-only) | the Kachouri invoice (from the screenshots) converted by the app's converter: green area, grey box, rules, header grid (address beside invoice details), items table, totals, bank lines and stamp at their places, fonts/sizes/colours; Word opens it without repair (1 page, shapes, tables in text boxes). A generated text report (heading band, justified paragraphs, shaded table, "Page X of Y" footer): 2 pages as in the PDF, paragraphs reflow, amounts right-aligned |
| PDF → Word on the device (emulator) | the signed invoice converted on the phone → `Documents/PDF NOVA/Word/FACTURE_test signed.docx`, rendered in Word: same layout as on the PC, the drawn signature transparent (no black box) |
| Live backend | `insights` people / timeline / terms answer with chunk (page) references; timeline dates quoted as written after a prompt fix; `/v1/convert/capabilities` still empty (no converter configured) |
| Release APK | `dist/PDF NOVA-1.0.0-release-arm64.apk` signed with the upload key (`CN=PDF NOVA Upload Key`, APK Signature Scheme v2), targetSdk 36, not debuggable, arm64-v8a only, no FOREGROUND_SERVICE |

Emulator checks (x86_64 release build, same signing): splash wordmark; Home Quick Actions exactly Scan, Open PDF,
Sign, Edit PDF, Extract Pages, all five on screen; Popular Tools without Compress/Split; Sign PDF → "Saved to
Documents/PDF NOVA/Signed" → file present in `/sdcard/Documents/PDF NOVA/Signed` (488 KB) → **Show in folder** opens the
system Files app at Documents › PDF NOVA › Signed; Header & Footer: tapping Text scrolls to "Enter footer text",
focuses it and opens the keyboard; the font picker shows each font in its own face; Montserrat Bold in the preview
and in the exported PDF (`Documents/PDF NOVA/PDF`, font read back from the file); Document Insights: all 8 actions
shown with PDF NOVA AI on; People & organizations, Document timeline and Key terms & clauses return items with
"Page N" links on the invoice. Found and fixed: an empty insight result showed an error; the fifth quick action was
cut off at 412 dp; the Bold chip stretched full width; floating tables pushed nearby text in Word (now text boxes).

Known limits seen: the text the AI reads comes from the page's text layer, which merges columns on some layouts
(the invoice's postcode "1145" next to a date line; the model then called it a time). Curved vector drawings
(charts, logos drawn as paths) are not redrawn in Word.

## Refinement pass (2026-09-27): OCR in 6 languages, accent, biometric lock, panel ad, Sign, responsive text

Host (`flutter test`):
- `test/core/ocr_pipeline_test.dart`: visual order for Arabic, ligatures, Automatic's decision and merge, duplicate
  words skipped, a text layer with words from all six languages read back exactly on PDFium, verification failing
  when one script is missing.
- `test/core/signature_image_test.dart`: transparent PNG stays transparent (no black box), white paper removed,
  margins trimmed.
- `test/core/monetization_coordinator_test.dart` (panel group): due after 3 min of use, background excluded, waits
  through critical moments, not after a full-screen ad, 1-minute back-off when no ad loads, never for Premium.
- `test/widget/screens_test.dart`: Home order and cleanup, nine AI shortcuts, combined search (tools, quick and
  user folders, scans, documents), quick folders with counts and View all, a quick folder filters without copying,
  accent change recolours and persists, biometric switch disabled with a reason when unavailable, turning it on
  requires a passing check.
- `test/widget/app_lock_test.dart`: locked at launch, covered before the recents snapshot, relocks after the grace
  period only, no prompt loop after a cancel, off = never asks.
- `test/widget/carousel_test.dart`: arrows show/fade at each end, first-view peek and settle, no peek with reduced
  motion, two rows scroll together, RTL.
- `test/widget/hf_preview_test.dart`: whole page by default, header band at full width, footer band, animated, back.
- `test/widget/sign_ux_test.dart`: no reserved pad space, Draw grows the panel smoothly, placing contracts it,
  short screens scroll the panel; strokes never scroll the page.
- `test/widget/text_wrap_audit_test.dart`: Home, Files, Tools, Settings, Premium in en/fr/ar/es/de/it at 320 dp
  (100 %, 130 %), 360 dp (100 %, 130 %, 160 %) and 412 dp with PDF NOVA's real fonts: no word broken across lines,
  no overflow.

Emulator (Pixel-class x86_64, API 35):
- `integration_test/ocr_languages_test.dart`: 8/8. Each language selected and in Automatic, bilingual page, stamped
  scan.
- Release QA APK (upload-key signed): Home (2×2 actions, search placeholder, AI row with arrow), Files (quick
  folders, View all), Settings accent Emerald applied to the whole interface and kept after a restart, biometric
  lock turned on through the real system prompt (screen-lock PIN), asked again on launch, unlocked with the PIN;
  Sign PDF vault → Draw → placed signature with handles; a transparent PNG imported with its transparency; Header &
  Footer zoom (whole page → top band → bottom band); Document Insights in two rows; 320 dp / 130 % and 480 dp.
- Panel ad: requested ~3 min after launch, and retried every ~65 s after failures (not every 5 s). **Not seen
  rendered**: this emulator's Google Play services are too old and Google rejects native test ads there ("Click
  actions were not properly specified"). Check the panel on a real phone.

# Round 6 — performance, large documents, temp files, app size (2026-10-03, perf worker)

All numbers below are measured, before → after, on the same machine. "Host" = `flutter test` on Windows with the real
PDFium library; "emulator" = the x86_64 Android emulator (software-rendered GPU, so raster times are pessimistic and
only comparable with each other). No physical phone was available.

## Host budgets (`test/widget/perf_budget_test.dart`, `large_pdf_viewer_test.dart`, `thumbnail_cache_test.dart`)

| What | Before | After |
|---|---|---|
| 10 viewer page-position saves (page turns) → element rebuilds on Home + Files | 18,430 (+ library-size disk walk, folder counts, Vault Sync scheduled) | 0 |
| Opening a document → element rebuilds on Home + Files | 1,758 | 1,158 (the Files list itself must reorder) |
| A learned hint / night reading (settings that aren't theme) → rebuilds | 930 / 103 (whole app) | 2 / 2 |
| 1 s of ambient background motion → re-recordings of the static background picture | 20 | 0 |
| Search across 150 pages → element rebuilds | 71,898 (whole viewer screen rebuilt per searched page) | ~47,000–49,500 (pdfrx's own per-page repaint; viewer widget and dock < 10) |
| 12 page changes while scrolling a 150-page PDF → rebuilds | 3,570 (PdfViewer and dock rebuilt each time) | 2,070 (PdfViewer 0, dock 0) |
| Home / Files row thumbnail after rendering | never shown until the row was recreated (the cache future waited for itself) | shown as soon as rendered |
| Thumbnail disk cache | one PNG per document *version*, never removed | one PNG per document |

150-page fixture (`integration_test/large_pdf_fixture.dart`: 3.8 MB, text pages with chapters and tables, a photo every
6th page, a scanned page every 9th, a word only on page 140), host viewer: ready in 0.4–0.75 s; thumbnail sheet builds
9 of 150 cells and never more than 40 while scrolling the whole grid; thumbnail → page 140; Go to page 120; search finds
the single match on page 140. Measured limit: the Reading Mode headings scan holds pdfrx's single PDFium worker for the
whole document (1.1–4.9 s on the host), so a page turned meanwhile waits 0.8–4.6 s (2–4 ms otherwise) — request filed
to scan in batches of 16 pages.

## Temp files (`test/core/temp_purge_audit_test.dart`)

Auto-purge (24 h) and Settings → Clear on a folder where the library and every other kind of user data sit next to the
temp folders: only temporary files go; documents (files + rows), exports, signatures, study sets, the autofill profile,
certificates, the vault, offline OCR data, thumbnails and other plugins' caches stay. Leaks fixed: share_plus copies of
the last shared files, failed web → PDF temp files, one thumbnail per document version.

# Round 8 #68 — performance pass (2026-10-08)

Host only (`flutter test`, Windows, real PDFium; debug-mode rebuild / paint counters, JIT timings), 412 × 900 phone.
Before = the same test on the code before this step. Every area of the spec was profiled; only what a measurement
showed was changed, and every output is the same (exports reopened by the tests below).

## Per-event budgets (`test/widget/perf_round8_test.dart`, new; fails on the old code)

| Event | Before (rebuilds / paints, outside the page or view) | After |
|---|---|---|
| Edit PDF: one move of a dragged text box | 601 (561) / 264 (194) — the whole editor per move | 40 (0) / 70 (0) |
| Annotate: one pen point | 23 (0) / 89 (88) | 23 (0) / 27 (0) |
| Sign: one point on the pad | 78 (77) / 498 (493) — relayout of the screen | 0 / 1 |
| Read Aloud: one spoken word, page view | 707 (698) / 385 (363) | 2 (0) / 23 (0) |
| Read Aloud: one spoken word, live text | 763 (697) / 403 (372) | 2 (0) / 121 (80: the sentence column is laid out again) |

The shared page canvas (Edit PDF, Annotate, Add Image, Whiteout, Sign placement) redraws itself on its own layer and
tells the tool once, when the drag ends; the pad's painter repaints from its controller; Read Aloud's word is a
listenable only the highlight follows.

## UI-isolate freezes and wall time (`test/core/conversion_ui_stall_test.dart`, new; a 4 ms timer on the converting isolate)

| 150 pages | Longest freeze before → after | Wall before → after |
|---|---|---|
| PDF → Word (text report) | 273 ms → 18–24 ms | 4.0 s → 1.5–1.8 s |
| PDF → Excel (text report) | 195 ms → 7–12 ms | 3.6 s → 1.2–1.3 s |
| PDF → Word (handbook fixture: photos, scanned pages) | 587–658 ms (building the .docx) → 30–44 ms | 12.0–12.5 s → 9.8–10.3 s |
| Reading Mode headings scan (`large_pdf_viewer_test`) | page turn meanwhile 46–50 ms → 50–59 ms | 1.7 s → 1.0 s |

Causes: the OOXML package was built on the UI isolate, the layout of all pages ran in one go, and every 8-page PDFium
read (16 for headings) reopened the file (~70 ms for 150 pages, more than the read itself). Now: package in an
isolate, a pause for the UI between pages, one open per document.

## Profiled, already within budget

Startup (PDFium, settings, credits and Firebase in parallel; database on its own isolate; tabs built on first visit),
idle Home / Files / Tools (2 s: 0 rebuilds, 0 repaints), `perf_budget_test` (page-position saves 0 rebuilds, opening
a document 1,201, night reading / learned hint 2), Tools search (10 searches 27 ms), the 150-page viewer (ready 337 ms,
9 of 150 thumbnails built, PdfViewer / dock rebuilt 0 times on page changes), scanner (#33 stage profile), OCR (one
reading per page + language in a session cache, rendering / encoding in isolates).
Test harness fix: `pumpScreen` rebuilt its MaterialApp on every settings change, so a learned hint animated the theme
of the whole tree in tests; it now watches the accent only, like the app.
Not measured: device frame timings (the emulator renders in software; no phone).
