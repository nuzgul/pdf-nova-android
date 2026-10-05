# PDF NOVA — audit & fixes tracker

Legend: `[ ]` Pending · `[~]` In progress · `[x]` Fixed (verified) · `[!]` Blocked (external credential/service)

Baseline (2026-09-25, before any change): `flutter analyze` clean · 61 unit/widget tests pass · git checkpoint
`7a30f51` · emulator engine suite 9/9 (last run 2026-09-24).
**After the pass:** analyze clean · **131** host tests · **12/12** engine tests on the emulator · release APK checked on the
emulator (`docs/TEST_REPORT.md`). Final phone build: `dist/PDF NOVA-1.0.0-test-arm64.apk` (Google test ad units).
Supporting docs: `docs/AI_CURRENT_STATE.md`, `docs/ADS_AUDIT.md`, `docs/FEATURE_MATRIX.md`.

Each entry: **Now** (current behavior) · **Cause** · **Fix** · **Files** · **Status** · **Tests**.

---
## AI

### 1–2 · Summary copies the document instead of summarising; no document-aware format
- **Now:** "Summarize" shows 7 verbatim sentences picked by TF-IDF.
- **Cause:** no AI provider exists; the only summary path is `DocIndex.keySentences()` (extractive).
- **Fix:** `DocumentAnalyzer` (local, offline): document-type classifier (invoice, receipt, contract, CV, letter,
  report, bank statement, spec, meeting notes, academic, legal, generic) + field extractors (parties, numbers,
  dates, amounts, totals, tax, currency, due date) with page provenance → structured `DocumentSummary` rendered as a
  typed card + a plain-language sentence built only from extracted fields ("Not specified" when absent). Cloud
  providers return the same `DocumentSummary` schema (JSON) when configured.
- **Done:** `DocumentAnalyzer` classifies 12 types (multilingual cue scoring, first pages weighted) and extracts type-specific fields from the raw page text (labels, dates, amounts, parties, law, term, balances; account numbers masked), each with the page it was found on. `DocumentSummary` renders as a typed card: type, Key facts ("Not specified" when absent), key points with page chips, and a note saying it was read on-device. With Cloud AI configured and consented, the model returns the same schema plus an overview and key points in its own words (`ai_prompts.dart`). On-device mode doesn't pretend to write prose: its key points are labelled "Key sentences" (quotes).
- **Files:** `lib/core/ai/ai_models.dart`, `document_analyzer.dart`, `ai_service.dart`, `ai_prompts.dart`, `lib/features/ai/ai_assistant_screen.dart`.
- **Status:** [x] on-device + cloud contract (mock-tested); [!] written summaries need a cloud key/backend · **Tests:** `document_analyzer_test.dart` (invoice, contract, CV, FR letter, meeting notes, bank statement, generic; field values + pages; masking; missing → null), `ai_provider_test.dart`

### 3 · Large documents: whole-document understanding
- **Now:** cloud path would send the first 24 passages only; local path indexes all pages.
- **Done:** `AiCorpus` keeps raw page text for every page plus page-aware passages (~700 chars, sentence boundaries). Cloud summaries over ~60k characters are split into parts (map), each part's key points keep their real pages, then a merge request (reduce) runs over those points, so the whole document is covered and citations stay valid. Tasks run per part and are deduplicated. The local analyzer reads all pages.
- **Status:** [x] · **Tests:** `ai_provider_test.dart` (12-page doc → several map calls + reduce; final ref points to page 12)

### 4 · Source references
- **Now:** passages carry pages; summary items don't.
- **Done:** every field, key point, task and answer citation carries a `SourceRef` that is built only from a chunk that was actually sent (`refFor`). Unknown ids are dropped and a quote is kept only if it occurs in the chunk. Page chips open the viewer at that page (multi-document: "name · Page n").
- **Status:** [x] · **Tests:** `ai_provider_test.dart`, `ai_response_test.dart`

### 5–6 · "Find action items" unclear and identical to summary
- **Now:** Home chip "Find action items" → same screen/card as summary (keyword sentence filter).
- **Done:** new tool **Tasks & Deadlines** (`/ai/tasks`, Tools tab, search keywords, Home chip, post-scan action). On-device `extractTasks`: obligation/request/deadline cues in 6 languages, legal boilerplate excluded, items under "Action items / Next steps / To do" headings, paragraph rebuilding for PDF line breaks; responsible party ("The Provider shall…", "Owner: X", "Sarah to…", @name), deadline (dates or relative: "within 30 days", "no later than…", "avant le…"), amount, page. Cloud returns the same `DocumentTask` schema. Dedicated view: Task / Responsible / Deadline / Amount / Source; empty state reads exactly "No explicit tasks or deadlines were found in this document."
- **Status:** [x] · **Tests:** `document_analyzer_test.dart` (contract obligations, meeting action items, French deadline, empty), `ai_provider_test.dart`

### 7 · AI audit
- **Status:** [x] `docs/AI_CURRENT_STATE.md` written (no provider/model was ever configured). · **Tests:** n/a

### 8 · AI settings wording
- **Now:** "AI engine — Not configured — on-device passage finder only".
- **Fix:** section "AI features": *Cloud AI* — Not configured / Configured (tap → what it means); *Local document search* — Available ✓; explanatory line. 6 languages.
- **Files:** `settings_screen.dart` (`aiStatusLabel`), ARBs.
- **Status:** [x] verified in the release APK on the emulator · **Tests:** analyzer + l10n check

### 9–10 · Provider abstraction; no keys in the APK
- **Now:** single `AiDocumentService` + `RemoteAiService` (backend only).
- **Done:** `AiProvider` (summarize, extractTasks, askDocument, translate, generateStudyMaterial, askAcrossDocuments) with `LocalAnalysisProvider` (offline) and `CloudAiProvider` over an `AiTransport`: `BackendTransport` (production: App → HTTPS → PDF NOVA backend → model), `DirectDevTransport` for Anthropic (Messages API, `claude-opus-5`, `fallbacks: "default"`, refusal handled) / OpenAI / Gemini (**debug builds only**: `DevAiConfig` is a compile-time constant that is empty in release, so a key can't end up in a release APK even if the define is passed), and `MockAiTransport` for tests. Keys never go in URLs (Gemini uses a header).
- **Status:** [x] · **Tests:** `ai_provider_test.dart` (no provider without credentials; malformed output rejected)

### 11 · Exact setup requirements
- **Done:** `docs/AI_SETUP_REQUIRED.md` (exact backend env names, app build flags, dev-only flags, recommendation: Anthropic `claude-opus-5` via the backend), `docs/CLOUD_SETUP.md` (endpoints, request/response schemas, status codes, env vars, key placement, limits, timeouts, privacy, hardening), reference backend in `backend/` (Node 23.6+, official Anthropic SDK with `fallbacks: "default"` + refusal handling + prompt caching; OpenAI/Gemini via HTTPS; Gotenberg for Office → PDF; token check; per-IP rate limit; no body logging; Docker/compose). `backend/prompts.json` is generated from the app and a test fails if it drifts.
- **Status:** [x] docs + backend HTTP layer smoke-tested (health, 401, 404, 400, 501, 502, 429); [!] model calls need a real key · **Tests:** `test/core/ai_prompts_sync_test.dart`

### 12 · Ask PDF genuine Q&A
- **Now:** passages only.
- **Done:** retrieval (BM25 top-8, falls back to the opening chunks) → provider answer with validated citations; conversation history (last 6 turns). Offline: "Found in the document" fact card for field questions (total, due date, invoice number, tax, parties, law, termination, term, sender, email, phone), then the best passages with highlights and page chips. Multi-document questions go to `askAcrossDocuments`.
- **Status:** [x] on-device; [!] generated answers need a cloud key/backend · **Tests:** `ai_provider_test.dart`, `document_analyzer_test.dart`

### 13–15, 46 · Translate, AI Study, Ask Across Documents, diagnostics
- **Now:** greyed out "Needs cloud service".
- **Done:** **Translate** (`TranslateScreen`): pasted text / one page / whole document → EN, FR, AR, ES, DE, IT; shows exactly "Cloud translation isn't configured yet." and disables sending when no cloud model; consent before any upload; long text split and reassembled; RTL output for Arabic; copy / share / save as PDF. **AI Study** (`StudyScreen`): notes, flashcards (tap to flip), quiz (scored, invalid answer keys dropped), Q&A, glossary, explain; scope = this page / page range / whole document; every item links to its page. **Ask Across Documents**: assistant with several documents: balanced retrieval (each document contributes), answers/passages labelled "document · page". All three tools are now clickable (no more greyed "Needs cloud service"). **Developer diagnostics** (`/dev/diagnostics`, debug/profile only; the route isn't registered in release): Service / Status / Requirement for cloud AI (backend and dev key), conversion, ad units, AdMob app id, UMP, billing, OCR engines, local AI, privacy URL. Configure / Learn more buttons appear only in non-release builds.
- **Status:** [x] UI + contract (mock-tested, widget-tested not-configured state); [!] generated output needs a key/backend · **Tests:** `ai_provider_test.dart`, `test/widget/ai_not_configured_test.dart`

---
## Conversion

### 16–18 · Office ↔ PDF disabled
- **Now:** both tools greyed out; only an HTTP client to a server that doesn't exist.
- **Cause:** no local converter; availability gated on the AI base URL.
- **Done:** `DocumentConversionProvider` with `capability(from, to) → Fidelity`. **On-device, no upload:** DOCX→PDF, XLSX→PDF, PPTX→PDF (basic layout: text, headings, bold/italic, bullets, tables, images, slides), PDF→DOCX (editable text only), PDF→XLSX (detected tables, one sheet per page), PDF→PPTX (one slide per page, as pictures). **PDF NOVA Cloud** (`RemoteDocumentConversionProvider`, after consent): DOC/XLS/PPT/ODT/ODS/ODP/RTF→PDF and high-fidelity DOCX/XLSX/PPTX→PDF via Gotenberg (LibreOffice). What each direction keeps is shown before converting. PDF→Office is *not* claimed as high fidelity: LibreOffice can't rebuild editable Office files from PDF (see `docs/CONVERSION_ARCHITECTURE.md`). Tools are always clickable; cloud-only directions without a backend say "This conversion requires PDF NOVA Cloud." (+ Configure / Learn more in debug builds). The Office tool badge changed from "Cloud" to "On-device". Also: release builds now forbid cleartext HTTP on every Android version (debug allows it for a local backend); Web-to-PDF upgrades `http://` to `https://`.
- **Files:** `lib/core/conversion/{conversion_provider,ooxml,office_render}.dart`, `web_office_screens.dart`, `tool_registry.dart`, `backend/`, manifests.
- **Status:** [x] on-device (host-tested; DOCX/XLSX validated with python-docx/openpyxl); [~] PPTX output to open in PowerPoint/Slides during device testing; [!] cloud directions need the backend · **Tests:** `test/core/ooxml_test.dart`

---
## Settings / search / top bar / temp files

### 19–20 · Settings rows wrap
- **Now:** "Data retention policy" + "No training on your files" tag share one row → wraps; "Default save location" value + "On-device" tag wraps.
- **Fix:** separate single-line rows: "Data retention policy ›" and "No training on your files ✓"; `PdfNovaSettingsTile` values are one line with ellipsis (max 38% width). "Default save location" now has a real choice: *PDF NOVA library* or *Library + Downloads* (MediaStore copy to `Download/PDF NOVA`, Android 10+, best effort after every successful save).
- **Files:** `settings_screen.dart`, `surfaces.dart`, `app_settings.dart`, `tool_scaffold.dart`, `platform_bridge.dart`, `MainActivity.kt`.
- **Status:** [x] verified in the release APK (one-line rows, ellipsis) · **Tests:** full suite green

### 21–22 · Auto-purge temporary files
- **Now:** at launch, if enabled, deletes **all** files in `cache/work` (no age rule); never on resume; ignores `cache/file_picker` copies and `cache/incoming`; no tests.
- **Fix:** `TemporaryFileManager`: managed roots only (`cache/work`, `cache/incoming`, `cache/file_picker`), strict `isWithin` checks, no symlink following, age ≥ 24 h at launch/resume (throttled), immediate cleanup after tasks, toggle governs the automatic sweep, manual "Clear" removes everything in managed roots. Never touches library, signatures, database. Picker-plugin copies are discarded right after import. Settings shows the real temp size. Policy: `docs/TEMP_FILE_POLICY.md`.
- **Files:** `temporary_file_manager.dart`, `document_repository.dart`, `bootstrap.dart`, `app.dart`, pick sites.
- **Status:** [x] · **Tests:** `test/core/temporary_file_manager_test.dart` (5: age sweep, protected files, manual clear, traversal refused, symlinks)

### 23–25, 75 · Unified search with tool keywords
- **Now:** tools matched by title/subtitle substring only; new DB stream on every keystroke; no accent folding.
- **Fix:** `foldText` (case/accent/Arabic-diacritic folding) + `searchTools` (localized title/subtitle + keywords in all 6 languages, ranked phrase→title→keyword). Unified search (Home, Files, Tools top bars): tools first and instant, files debounced 200 ms on one cached stream; Files tab search debounced; file matching is accent-insensitive (Dart filter instead of ASCII-only SQL LIKE); Tools tab uses the same ranking.
- **Files:** `lib/core/search/search_text.dart`, `lib/features/tools/tool_search.dart`, `search_screen.dart`, `tools_screen.dart`, `files_screen.dart`, `document_repository.dart`.
- **Status:** [x] · **Tests:** `test/core/search_test.dart` (merge/combine/shrink/scan/ocr/sign, cross-language, accents, ranking)

### 26–27 · Top bar: remove section names, add animated UPGRADE CTA
- **Now:** "PDF NOVA / Home".
- **Fix:** section names removed (kept as the screen-reader heading); `PdfNovaUpgradeCta` ✦ UPGRADE pill → `/premium`, 4–5 sparkles every 3–6 s, none with reduced motion or on offstage tabs, 48 dp target; Premium users see the PRO badge. `MainTopBar` wires all four tabs.
- **Files:** `upgrade_cta.dart`, `surfaces.dart`, `main_top_bar.dart`, 4 tab screens.
- **Status:** [x] verified in the release APK (sparkles captured in a screenshot) · **Tests:** `test/widget/top_bar_test.dart`

---
## Editor

### 28–29 · Preserve original text style; font fallback
- **Now:** replaced text keeps the original font only if it reuses existing glyphs; otherwise Inter Regular, colour kept, weight/italic lost.
- **Fix:** PDFium reads base font name, weight, italic angle, descriptor flags, fill colour and matrix of every text object (`textObjects()` → `SourceTextStyle`). Replacement keeps the original font untouched when the new text only reuses its glyphs; otherwise `fontTraits()` maps it to the closest face: Times / Courier standard fonts with real Bold/Italic/BoldItalic variants for serif/mono WinAnsi text, embedded Inter Regular/Bold (+ synthetic slant) for sans or non-WinAnsi text, Noto Naskh for Arabic. Same size, colour, matrix and **text render mode** (invisible OCR layers stay invisible). The canvas previews replaced text in the source family class, weight, slant, colour and effective size.
- **Limits (honest):** exact original typeface only when the subset font has the glyphs; character/word spacing and paragraph alignment aren't recoverable from a PDF text object, so the replacement keeps the original origin (left edge).
- **Files:** `pdfium_edit.dart` (`fontTraits`, `_pickFont`, `_textStyle`, `replaceText`), `edit_items.dart`, `page_edit_canvas.dart`.
- **Status:** [x] host + device (style read from a real PDF, replacement exported) · **Tests:** `test/core/editor_model_test.dart` (font traits), `integration_test/engine_test.dart`

### 30–33, 35–36 · Direct manipulation
- **Now:** only text/image become selected after insertion; move needs the "Move" tab; only a bottom-right resize handle; no rotation.
- **Fix:** text boxes, images, signatures, stamps, shapes and whiteouts are selected as soon as they're placed (ink and markup aren't, so the next stroke can start on the last one); tapping any object selects it in every tool; dragging a selected object moves it in any tool; 4 corner + 4 edge handles (corners keep aspect for images/signatures, scale the font for text) and a rotation handle (snaps to 45°) that work on rotated objects — the opposite handle stays fixed on screen; line/arrow get endpoint handles; all geometry in page points (`resizeFrame`, `rotationFor`, `itemContains`). Export writes rotation for text (affine text matrix), images (image matrix) and shapes (path points), valid on rotated pages too (one `viewToPage` affine replaces per-rotation special cases). Redundant "Move" tab removed from Edit and Annotate. Contextual bar: Rotate 90° (images), Duplicate, Bring forward, Send backward, Delete. Preview now renders in true z-order (previously text/images always drew above shapes regardless of export order).
- **Files:** `edit_items.dart`, `page_edit_canvas.dart`, `editor_workspace.dart`, `sign_screen.dart`, `pdfium_edit.dart`.
- **Status:** [x] geometry/history host-tested, rotated export device-tested; [~] handles not yet exercised by hand on a phone · **Tests:** `test/core/editor_model_test.dart` (anchored resize at 0/30/90/215°, aspect, min size, snapping, rotated hit tests, z-order, duplicate)

### 34 · More shapes with fill/stroke/opacity
- **Fix:** one "Shape" tool with a picker: rectangle, rounded rectangle, ellipse, triangle, line, arrow, check, cross; stroke colour, fill colour or "No fill" (closed shapes), width, opacity — for new shapes and for the selected one. Preview and export draw from the same outline (`shapeOutline`), exported as PDF path objects (round caps/joins, alpha via ExtGState). Note: shapes used to be Square/Circle/Ink *annotations*; they are now page content, so fill/opacity/rotation look identical in every viewer.
- **Status:** [x] host + device (all 8 kinds exported rotated, filled, semi-transparent) · **Tests:** `test/core/editor_model_test.dart` (outlines, fill/opacity), `integration_test/engine_test.dart` (all 8 kinds exported rotated + filled)

### 37 · Undo/redo covers every action
- **Now:** each drag frame is a separate undo step (history floods).
- **Fix:** `EditHistory.beginGesture / live / endGesture`: a drag, resize, rotate or slider scrub is one undo step, a no-op gesture records nothing. Edits to existing PDF text (move / replace / delete) are now `TextObjectEdit` entries in the same history (they previously bypassed undo). Duplicate, reorder, style changes, image rotation go through history too.
- **Status:** [x] · **Tests:** `test/core/editor_model_test.dart` (30-frame drag = 1 step, empty gesture, existing-text edits undo)

---
## Ads & monetization

### 38 · Ads not appearing
- **Status:** [x] audited — root causes in `docs/ADS_AUDIT.md`. · **Tests:** n/a

### 39–45 · New schedule, safe points, premium, logs, rewarded cooldown
- **Done:** `MonetizationCoordinator` is the only decision point.
  - **Session rule:** due after 30 s of *foreground* time, shown at the next safe transition, once per session.
  - **Count rule:** due after modification #3, 5, 7… (`count >= 3 && (count-3) % 2 == 0`), counted only after the document is saved and the DB committed.
  - **Safe transitions:** leaving a finished tool (Done or Back) and switching main tabs.
  - **Suppression:** Premium (anything due is dropped) or `interstitialEnabled=false`. A 90 s cooldown after a rewarded ad and a 30 s gap between interstitials delay a due ad rather than drop it.
  - **Loading:** only preloaded ads are shown, so a transition never waits on the network.
  - **SDK init** now also happens when onboarding completes in the first session, then interstitial + rewarded are preloaded.
  - **Logs:** debug-only `[ads]` logs for every decision.
  - The old one-per-install policy is deleted. Rules are documented in `docs/ADS.md`; the audit is closed in `docs/ADS_AUDIT.md`.
- **Files:** `lib/core/ads/{monetization_coordinator,ad_provider}.dart`, `app_config.dart`, `providers.dart`, `tool_scaffold.dart`, `shell.dart`, `app.dart`, `reward_unlock_sheet.dart`.
- **Status:** [x] verified on device in release with Google test units (session ad after 30 s, count ads after #3 and #5, rewarded +2 then no interstitial) · **Tests:** `test/core/monetization_coordinator_test.dart` (8), `test/widget/tool_monetization_test.dart` (3rd export → ad only after save + Done; failed run doesn't count; premium none)

---
## Scanner

### 48–53, 69–70 · Live detection, quad scoring, smoothing, auto/manual capture, performance, fallback
- **Now:** Otsu + largest bright region + extreme points; stability gate; no smoothing; manual capture + corner editor exist.
- **Fix:** edge-based detector: blur ×2 → Sobel → percentile edge threshold → Hough with orientation-constrained votes → strongest horizontal/vertical line families → pair×pair quads, plus the old bright-region quad as a candidate. Every quad is gated on convexity, area, side length, 45–135° corners and aspect, then scored on per-side evidence (gradient + consistent inside/outside contrast, weakest side weighted) and size. Mode options (receipt: elongated, small; ID/card: small). `QuadSmoother` (EMA, snap on jump, 2-frame hold). Analysis 150 ms throttle (~6.7 fps) on a ~320 px luma frame in an isolate; 15–19 ms per frame on host. Manual shutter always available; "Hold steady…" → "Capturing…" status. OpenCV evaluated and not adopted (see `docs/SCANNER_ARCHITECTURE.md`).
- **Status:** [x] detector/smoother (host tests); [~] live camera feel to confirm on device in Phase 10 · **Tests:** `edge_detect_test.dart`, `edge_detect_robust_test.dart` (low contrast + lighting gradient, thumb over edge + text lines, textured desk, receipt vs document options, noise-only frame, time budget, smoother)

### 54–58, 62–63, 68 · Perspective, crop, orientation, enhancement, shadows, whiteboard, full-resolution output
- **Now:** rectify + filters + background normalisation exist; rectify runs on the full-resolution original.
- **Fix:** output is always warped from the full-resolution original (unchanged, verified). Filters: Original / Auto / **Document** (new: white paper, shadows removed, coloured ink kept) / Color / Grayscale / B&W. Background normalisation now fades to a global correction where the background estimate is far darker than paper, so photos, dark boxes and large signatures aren't washed out. Whiteboard mode = Color + normalisation.
- **Status:** [x] · **Tests:** `scan_processing_test.dart` (every filter through the full pipeline; Document filter: shadow → white, ink dark, photo keeps tones)

### 59 · Book mode
- **Fix:** Book mode defaults to Document filter + cleanup (shadow near the spine). No page-curl dewarping, and no string claims it.
- **Status:** [x] · **Tests:** covered by the filter tests

### 60–61 · Gallery import through the same pipeline; batch
- **Now:** gallery import exists in the scanner; detection on stills exists.
- **Fix:** camera and gallery photos share one processor (`scan_processing.dart`: `detectOnStill` with the same detector and mode options + `processScan`). Gallery import is multi-select (`pickFiles` allows multiple) and each photo is detected, then cropped/enhanced in review. The picker's cached copy is discarded right away; the user's gallery original is never touched.
- **Status:** [x] · **Tests:** `scan_processing_test.dart` (still detection → full pipeline)

### 64–67, 71–73 · OCR after scan, receipt, ID, business card, AI actions, cleanup
- **Fix:** OCR after scan kept (verified invisible text layer = image + text + boxes, searchable). Receipt: elongated detection + receipt data shortcut. ID: front/back (existing). **Business card:** on-device OCR → `parseBusinessCard` (name, title, company, phones without fax, emails, websites, address; missing fields stay empty) → "Copy contact" puts a vCard on the clipboard; no contacts permission, nothing saved automatically. Post-scan panel with optional Summarize / Ask PDF (Tasks & Deadlines added in Phase 5); nothing runs without a tap. Camera captures are moved out of the camera cache immediately, session files are deleted at session end, and the 24 h sweep catches leftovers.
- **Status:** [x] logic; [~] on-device OCR of a real card in Phase 10 · **Tests:** `business_card_test.dart`

---
## Quality

### 74–79 · Performance, viewer cache, save safety, crash safety, progress wording
- **Performance:** host benchmarks with regression budgets, 200-page document: AI corpus/index 126 ms, structured summary 234 ms, tasks 9 ms, 50 searches 21 ms, tool search ~1 ms per keystroke. Live scan detection is 15–19 ms per frame (`SCANNER_ARCHITECTURE.md`). Search no longer creates a DB stream per keystroke (debounced, one stream).
- **Viewer cache:** audited, no change. pdfrx keeps a 100 MB in-memory render cache with one viewport of prefetch; first-page thumbnails are rendered once and cached on disk (keyed by path + size + mtime). Not retuned without device profiling.
- **Save safety:** temp file (flushed) → atomic rename → validation (a PDF must open) + DB insert. On any failure the file is removed again (previously an invalid output stayed in the library as an orphan). Empty outputs are rejected. The credit and ad counter move only after this succeeds.
- **Crash safety:** in release, uncaught async errors are logged by type only (never messages that could contain text or file names) and don't kill the app; a widget that fails to build shows a quiet icon instead of the grey error box.
- **Progress:** audited, all real. Page counters come from actual work, labels are otherwise indeterminate ("Converting…", "Translating…"), and there are no timer-driven percentages.
- **Status:** [x] · **Tests:** `test/core/performance_test.dart`, `document_repository_test.dart` (invalid PDF / empty output → failure, no orphan, no DB row)

### 80–81 · Meaningful errors; no silent/dead controls
- **Done:** "no text" failures now say *why*: OCR found nothing, the PDF has no text layer (run OCR first), or no tables were detected. The new cloud-not-configured failure has its own message. All former "Needs cloud service" dead tiles (Translate, Study, Ask Across, Office ↔ PDF) now open real screens with an honest state. No empty button handlers remain; the three remaining silent catches are background work followed by an honest UI state (entitlement start, consent refresh before a rewarded ad, camera stream restart after an already-reported error). Cloud Ask Across falls back to each document's opening passages instead of failing when no words match.
- **Status:** [x] · **Tests:** `search_test.dart` (every registered tool is live, titled and searchable), `ai_not_configured_test.dart`

### 82 · Feature matrix
- **Status:** [x] `docs/FEATURE_MATRIX.md`: baseline columns plus the "After fixes" column for every row, with how each was verified. · **Tests:** n/a

### 83–88 · Tests & acceptance scenarios
- **Status:** [x] 131 host tests, 12 on-device engine tests, release-APK UI checks for ads, AI, conversion, settings and search, local backend smoke test (`docs/TEST_REPORT.md`, including an explicit "not tested" list).

### 89–90 · Visual consistency, no regressions
- **Status:** [x] new screens reuse the Stitch design-system components (cards, chips, tags, sheets, flow header); release screenshots checked (Home, Settings, Tools, Translate, Tasks, Summary). Full host + device suites pass. One regression found on device (Office results typed as octet-stream / "TXT" / wrong viewer) was fixed. [~] dark-mode, RTL and tablet passes are still open.
