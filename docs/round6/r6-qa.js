export const meta = {
  name: 'r6-qa',
  description: 'PDF NOVA round 6: completion, end-to-end tool QA and performance with at most 2 workers at a time',
  phases: [{ title: 'Workers', detail: 'tools, accounts, scan_ocr_ai, perf (pool of 2)' }],
}

const SP = 'C:/Users/NazGouL/AppData/Local/Temp/claude/F--claude/abd076c3-a40e-4874-8cde-340314780a22/scratchpad'

const COMMON = [
  'You are one of four senior engineers finishing round 6 (COMPLETION + QA + PERFORMANCE) of the Flutter Android app PDF NOVA.',
  'Project: F:/claude/paperly (Dart package pdf_nova, Android app id com.pdfnova.app, QA flavor com.pdfnova.app.qa). Do NOT run git.',
  'Tooling (Git Bash): export PATH="/f/dev/flutter/bin:/f/dev/android-sdk/platform-tools:$PATH". dart format page width is 200 (analysis_options).',
  'Read FIRST: docs/HANDOFF.md (state, standing rules, credentials), ' + SP + '/r6/SPEC.md (the owner brief for this round; item numbers below refer to it), then the docs of your area.',
  'Earlier specs for context: ' + SP + '/r5/SPEC.md and ' + SP + '/r4/SPEC.md.',
  '',
  'DEFINITION OF DONE (owner rule): a feature is complete only when its real behaviour is implemented AND tested end-to-end:',
  'open a real input file -> run the action -> change options -> save/export -> reopen the OUTPUT with an independent reader (PDFium via the existing test helpers, Syncfusion, package:archive for OOXML) -> verify the content.',
  'UI that only exists is not done. Never claim something works without that test. Never fake results, accounts, AI output or connected states.',
  'Only the x86_64 emulator (emulator-5554) exists; there is no physical phone yet - label device results "emulator".',
  'Follow every standing rule in docs/HANDOFF.md (no secrets in the APK, UNLOCK PDF stays inactive, Free limits unchanged, Cloud Processing ON <=> Offline Mode OFF, never delete user files, no permanent Pro bypass outside the QA flavor, test ad ids only).',
  'Do not redesign completed screens, do not remove features, do not invent features beyond the brief.',
  '',
  'COORDINATION (another worker runs at the same time):',
  '- Edit only the files you own (listed below). If you need a change elsewhere, put it in requests_for_orchestrator with the exact file, line and code.',
  '- Run only targeted tests (flutter test <files>). Never run the full suite, flutter clean, flutter pub upgrade or flutter build (the orchestrator does), unless your task says otherwise. No pubspec changes: request them.',
  '- Emulator emulator-5554 and anything that builds an APK (flutter test integration_test/..., flutter drive, flutter build) need the lock: mkdir ' + SP + '/r6/emulator.lock (if it exists, poll every 30 s for up to 40 min, then skip the device step and report it); always rmdir it when done, also on failure. Afterwards delete android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java if it mentions integration_test.',
  '- New UI strings: write a module like ' + SP + '/s_r5_ui.py (S = {locale: {key: text}} for en fr ar es de it; read ' + SP + '/add_strings.py for placeholders) to ' + SP + '/r6/s_<yourkey>_<n>.py, then: bash tool/l10n_add_locked.sh <that path>. Real translations for all six locales.',
  '- Keep a progress log at ' + SP + '/r6/<yourkey>_progress.md: a plan, then a checklist updated after every finished step (what changed, which test proves it). If the log already exists you are RESUMING: read it and continue from the first unchecked step, do not redo finished work.',
  '- Write your per-tool status rows to ' + SP + '/r6/tool_status_<yourkey>.md as a markdown table: | Tool / feature | Status | Evidence (test file or device run) | Limits / reason |. Status is exactly one of: "✅ Production ready" (only with a real end-to-end test), "🟡 Works with limitations", "🔴 Broken / unfinished", "☁ Needs backend/service". The orchestrator merges them into docs/TOOL_STATUS.md.',
  '- Before finishing: dart format and flutter analyze on the files you touched must be clean; the tests you added or touched must pass.',
  '- Stop emulators/processes you started (Firebase emulator java.exe, wrangler dev, EXCEL.EXE automation, dart probes) before you finish.',
  '',
  'FINAL ANSWER: only the JSON object required by the schema. Be factual: what you tested and how, what you fixed, what is limited and why, what you could not test.',
].join('\n')

const SCHEMA = {
  type: 'object',
  properties: {
    summary: { type: 'string' },
    completed: { type: 'array', items: { type: 'string' } },
    tested: { type: 'array', items: { type: 'object', properties: { what: { type: 'string' }, how: { type: 'string' }, result: { type: 'string' } }, required: ['what', 'how', 'result'] } },
    broken_found_and_fixed: { type: 'array', items: { type: 'string' } },
    limited: { type: 'array', items: { type: 'object', properties: { item: { type: 'string' }, reason: { type: 'string' } }, required: ['item', 'reason'] } },
    not_tested: { type: 'array', items: { type: 'string' } },
    measurements: { type: 'array', items: { type: 'string' } },
    credentials_or_backend_required: { type: 'array', items: { type: 'string' } },
    requests_for_orchestrator: { type: 'array', items: { type: 'string' } },
    files_changed: { type: 'array', items: { type: 'string' } },
  },
  required: ['summary', 'completed', 'tested', 'broken_found_and_fixed', 'limited', 'not_tested', 'requests_for_orchestrator', 'files_changed'],
}

const WORKERS = [
  {
    key: 'tools',
    task: [
      'YOUR KEY: tools. You own: lib/features/{tools,pdf_tools,pdf_editor,conversion,compression,watermark,sign,page_organizer,forms,templates,compare,security,protect,redact,header_footer} (whichever exist), lib/core/{pdf,conversion,fonts}, test/e2e/** (new), test/core/*pdf*, test/core/*office*, test/core/*conversion*, test/widget/*edit*, docs/{PDF_ENGINE,CONVERSION_ARCHITECTURE,FEATURE_MATRIX}.md.',
      'Items: 1 (for tools: hunt "Not configured / Not available / Coming soon / Needs backend / Placeholder / TODO / Unsupported" in your area and finish what is technically possible), 7, 8, 9, 12, 24 (tools).',
      '1. Enumerate every tool from lib/features/tools/tool_registry.dart (and the Edit PDF tool set). For each, write a real end-to-end test in test/e2e/ (headless Dart tests using the real engines the app uses; generate realistic input files in the test or use test_assets/): open -> act -> options -> save -> reopen output -> verify (page count/size/order, text present and extractable, images present, annotations/links present, encryption flags, metadata, file opens without error). Cover merge, split, extract, organize/rotate/delete/reorder, compress (smaller and still opens), watermark, page numbers, header/footer, sign (signature appears where placed), protect (password required to open; UNLOCK PDF must stay inactive), redact (text really removed from the content stream, not just covered), flatten, forms, images/text to PDF, PDF to JPG/PNG, and every other tool you find.',
      '2. Edit PDF retest (item 9): Edit Text, Add Text, Add Image, Highlight, Draw, Shapes, Line, Arrow, Link, Whiteout, Redaction, Annotations, Signatures, Select & Move, Multi-select, Undo, Redo, Delete, Resize, Move, Font controls, Colours, Save. Drive the editor model/controller (and widget tests where the UI matters) and verify the EXPORTED PDF. Existing-text style preservation: font family/size/colour/bold/italic of edited text in the output match the original or the documented substitute. Scanned page -> Edit Text OCR fallback path still works (reuse test/core/ocr_edit_test.dart style; the device OCR run belongs to the scan_ocr_ai worker).',
      '3. Conversions (item 12): PDF -> Word/Excel/PowerPoint/JPG/PNG and Word/Excel/PowerPoint -> PDF on the fixtures in test_assets/conversion (plus tool/conversion_qa when Office is available: Office COM render-back + compare.py; kill leaked EXCEL.EXE/WINWORD.EXE/POWERPNT.EXE you started). Verify layout, fonts, colours, images, tables, page size, editable content. Report numbers; never call high fidelity complete when visibly broken. Fix what is fixable.',
      '4. Item 24 for tools: no eternal spinners - long operations must show progress, be cancellable, time out with a meaningful error and clean their temp output; check the tool scaffold flow (configure -> progress -> success/error) for each tool type.',
      '5. Fix every broken tool you find (root cause, with a regression test). Write ' + SP + '/r6/tool_status_tools.md covering EVERY tool and every Edit PDF function.',
    ].join('\n'),
  },
  {
    key: 'accounts',
    task: [
      'YOUR KEY: accounts. You own: lib/core/{auth,cloud,vault,security,config,network,sync} (whichever exist), lib/features/{account,cloud,vault}, lib/features/files/cloud_storage_screen.dart, lib/features/premium/** only for Pro-status display, the Cloud Processing / Offline Mode / account / vault rows in lib/features/settings/settings_screen.dart, backend/**, test/core/*account*, *cloud*, *vault*, *auth*, *security*, test/widget/*account*, *cloud*, *vault*, integration_test/{account,cloud,vault}*, docs/{ACCOUNTS,CLOUD_STORAGE,CLOUD_SETUP,VAULT_SYNC,PRIVACY,AI_SETUP_REQUIRED}.md and a new docs/SECURITY.md.',
      'Items: 1 (account/cloud/vault placeholders), 2, 3, 4, 5, 24 (network paths), 25.',
      '1. Account system (item 2): create, sign in, sign out, reset password, manage profile, Pro status, manage connected clouds, DELETE ACCOUNT (Firebase user + server rows + local tokens, with re-auth and a clear confirmation; never delete local documents), session restore on restart (secure). Email/password, Google, Microsoft; Apple only if appropriate on Android (explain). Prove each flow end-to-end against the Firebase Auth emulator (PDFNOVA_FIREBASE_AUTH_EMULATOR; firebase-tools via npx and Java are available - see docs/ACCOUNTS.md and integration_test/account_device_test.dart) and the worker verifier with node tests. Real production needs the owner Firebase project: list the exact remaining values. No plaintext passwords anywhere (code, logs, prefs).',
      '2. Cloud drives (item 3): Google Drive, Dropbox, OneDrive + SharePoint: connect -> OAuth (PKCE, no client secret in the APK) -> browse -> import -> open -> save/export back -> refresh -> disconnect; secure token storage (flutter_secure_storage); real states Connect / Connecting... / Connected / Syncing... / Offline / Authentication expired / Connection failed / Configuration required. Test with the existing fakes plus HTTP-level fakes for token expiry (401 -> refresh -> retry), offline, rate limit (429 + Retry-After), partial upload failure. Save-to-cloud from the document menu was just wired (lib/features/files/document_actions.dart uses saveToCloudDrive); verify it.',
      '3. Vault Sync (item 4; PDF NOVA own sync, not cloud drives; read docs/VAULT_SYNC.md and lib/core/vault first): must use the signed-in account (Firebase ID token verified by the worker), encrypted storage with keys kept in Android Keystore/secure storage, version + conflict handling (keep both copies, never silently overwrite), upload/download progress, offline queue that survives restarts, retry with backoff. Never claim end-to-end encryption unless the server truly cannot decrypt. The backend lives in backend/worker (D1 pdfnova-vault; large blobs need R2 which needs the owner card - design for D1 chunked storage with a size cap, or document clearly). You MAY run npx wrangler deploy for the worker pdf-nova-api and ADDITIVE D1 migrations (npx wrangler d1 execute pdfnova-vault --remote --file ...) - never drop tables or delete data, never delete workers, never set or read secrets (secret list is fine). Test with node tests (backend/worker/test) and against wrangler dev / the deployed worker without real accounts where auth is required (expect 401) - and against the Firebase Auth emulator tokens where the worker can be configured for it locally.',
      '4. Item 5: Cloud Processing ON <=> Offline Mode OFF (never both, both directions), and signing in / connecting a drive / Vault Sync must NOT turn Cloud Processing on. Add a test.',
      '5. Item 25 security audit of the whole repo: hardcoded secrets/tokens/API keys (note PDFNOVA_DEV_AI_KEY: make sure such dev keys cannot reach a release/QA build - e.g. ignored unless kDebugMode - and say what you did), logs containing document text or tokens, insecure http://, Android permissions vs use, exported components, FileProvider paths, temp files with document content, token storage, backup rules (android:allowBackup / dataExtractionRules must not back up tokens). Fix issues in your files; request the rest. Write docs/SECURITY.md (findings, fixes, residual risks).',
      '6. Item 24 for network paths: timeouts, retry, cancel, meaningful errors, no eternal spinners.',
      'Write ' + SP + '/r6/tool_status_accounts.md (account features, each cloud drive, Vault Sync, security tools such as protect/unlock state if not covered by tools) and list every external credential precisely in credentials_or_backend_required.',
    ].join('\n'),
  },
  {
    key: 'scan_ocr_ai',
    task: [
      'YOUR KEY: scan_ocr_ai. You own: lib/core/{scanner,ocr,ai,search,tts,translate} (whichever exist), lib/features/{scanner,scan_review,ocr,ai,read_aloud,translate,study} (whichever exist), test/core/*scan*, *edge*, *ocr*, *ai*, *search*, test/fixtures/scanner/**, integration_test/{scanner,ocr,ai}*, tool/emu_scan.sh, docs/{SCANNER_ARCHITECTURE,SCANNER_FIX_AUDIT,OCR,AI_ARCHITECTURE,AI_CURRENT_STATE}.md.',
      'Items: 10, 11, 13, 18/19 (OCR cache reuse, AI reuse), 20 for the scanner, 24 for these features.',
      '1. Scanner retest (item 10): run test/core/scanner_benchmark_test.dart (+ PDFNOVA_EXTRA_SCENES if used in docs) and the live replay test; on the emulator (tool/emu_scan.sh imagefile mode, posters under ' + SP + '/r4/posters) cover dark desk, light desk, shadows, perspective, rotated, Arabic text page, handwriting, coloured document, multi-page batch. Report corners, perspective, crop, flat output, background removal, shadows, readability with numbers. Create the missing synthetic scenes (Arabic, handwriting, rotated, multi-page) if needed. Fix regressions; do not loosen gates to pass.',
      '2. OCR retest (item 11): English, French, Arabic, Spanish, German, Italian on real rendered pages: both outputs - OCR Text (exported text correct) and Searchable PDF (reopen the output: search finds words, text selection boxes sit on the words, copy returns the right text). Device/emulator runs for ML Kit/Tesseract paths (integration_test, under the emulator lock). Report accuracy per language and time per page.',
      '3. OCR cache reuse (item 18): one recognition per page reused across Searchable PDF, Edit Text OCR fallback, search and AI extraction (keyed by file hash + page + language + engine version; invalidated on edit). Prove reuse with a test (second use performs no recognition).',
      '4. AI tools (item 13) with real documents through the live backend https://pdf-nova-api.paperly-api-worker.workers.dev (Workers AI; PDFNOVA_API_BASE_URL): Ask PDF, Summarize, Translate, Tasks & Deadlines, Find Dates, Find Amounts, Key Risks, People & Organizations, Timeline, Key Terms, AI Study, Ask Across PDFs. Check answers are grounded in the document and carry correct page references; offline/AI-unavailable states are honest. Budget: at most about 60 live AI calls in total (free tier). AI reuse (item 19): extraction, chunks and indexes are computed once per document version and reused; progress is shown.',
      '5. Scanner/OCR/AI performance (items 20-21): low-res live analysis, full-res final, work off the UI thread, fewer image copies; measure before/after.',
      'Write ' + SP + '/r6/tool_status_scan_ocr_ai.md (scanner, each OCR language and output type, each AI tool, Read Aloud / Live Text / voices / MP3 export, Translate offline).',
    ].join('\n'),
  },
  {
    key: 'perf',
    task: [
      'YOUR KEY: perf. You own: lib/app/**, lib/main.dart, lib/core/{design_system,files,database,storage,cache,utilities,providers.dart,bootstrap*}, lib/features/{home,files (except cloud_storage_screen.dart and document_actions.dart cloud parts),viewer,reader,settings (except Cloud Processing/Offline/account/vault rows),premium}, integration_test/perf*.dart and integration_test/large_pdf*.dart, test/widget/* that cover these screens, docs/{TEMP_FILE_POLICY,STORAGE,DESIGN_SYSTEM,TEST_REPORT,ARCHITECTURE}.md. Other areas: requests only (their workers may still be running).',
      'Items: 6, 14, 15-23 (in your area), plus the size and temp audits.',
      '1. UI/UX verification (item 6): verify, with widget tests or emulator screenshots (adb exec-out screencap under the emulator lock), each earlier request in item 6 that lives in your area (Edit & Markup first in Tools, tools list style, card shadows, background + shapes + light animation, red theme, Home CTA, horizontal arrows, discovery auto-scroll, Ask Your PDF carousel, More options below, per-tool pinch hint, Settings rows + responsive titles, compact page navigator, max PDF preview, unsaved-change guard, post-save Share/View popup, search history, Reading Mode + Original Page -> Back to Reading Mode, 100+ page PDFs). Write a table request -> how verified -> result to ' + SP + '/r6/tool_status_perf.md (UI section). Fix what is broken.',
      '2. 100+ page PDF (item 14): generate a realistic 150-page PDF (text + images + some scanned-like pages) and test open speed, scrolling, thumbnails, page navigator, search, Edit PDF open, OCR scope selection, tool switching, memory, export. Ensure lazy rendering, virtualization, bounded caches, release of offscreen renders, background work, cleanup. Integration test on the emulator with timings (integration_test/large_pdf_test.dart) + headless tests.',
      '3. Profile then optimise (items 15-23): startup (time to first frame, eager work in bootstrap, eager font/asset loads), Home/Files/Tools scroll (rebuild storms, provider watch granularity, shadows/blur cost, image decode sizes), viewer (visible + nearby pages only, bounded cache, no full re-render on small changes), animations (transform/opacity only, reduced motion, disabled on frame drops). Use integration_test/perf_test.dart (emulator is software-rendered: compare before/after on the same device, report build/raster times honestly). Fix the bottlenecks you can prove.',
      '4. Temp cleanup (item 22): audit every temp/cache path the app writes (getTemporaryDirectory, cache dirs, render caches, OCR/AI caches, share temp copies) against docs/TEMP_FILE_POLICY.md; verify Auto-purge really deletes only temporary data and never documents, exports, signatures, templates or offline OCR data; add a test.',
      '5. App size audit (item 23): under the emulator lock run flutter build apk --release --flavor qa --target-platform android-arm64 --analyze-size (same dart-defines as in docs/HANDOFF.md) and inspect the size breakdown: duplicated assets, unused fonts/images, unused dependencies, debug files, native libs for other ABIs. Remove only what is truly unused (never offline OCR data or resources features need); list larger candidates as requests. Report before/after sizes. Delete GeneratedPluginRegistrant.java afterwards if it mentions integration_test.',
    ].join('\n'),
  },
]

const results = {}
const queue = WORKERS.slice()

async function runner() {
  while (queue.length) {
    const w = queue.shift()
    const prompt = COMMON + '\n\n' + w.task
    results[w.key] = await agent(prompt, { label: w.key, phase: 'Workers', schema: SCHEMA })
  }
}

phase('Workers')
await parallel([() => runner(), () => runner()])
return results
