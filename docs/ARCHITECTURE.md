# Architecture

Feature-oriented layers. UI never talks to PDFium, Drift or the ad SDK directly; it goes through `lib/core`.

```
lib/
  app/            bootstrap (DB, settings, credits, pdfrx init), PdfNovaApp, GoRouter, shell (tabs / rail)
  core/
    design_system/ tokens (light/dark), theme, buttons, surfaces, feedback (sheets, states, progress)
    database/      Drift schema v2 + migrations
    files/         DocumentRepository: private library, streaming import with SHA-1 dedupe, atomic saves
    pdf/           pdf_ops (pdfrx), pdfium_edit (direct PDFium on pdfrx's worker), sf_ops (Syncfusion),
                   image_pdf, redaction, text_diff, table_extract, page_ranges
    ocr/           ML Kit + Tesseract engines, searchable PDF builder + verifier, receipt parser
    scanner/       pure-Dart edge detection and scan processing (run in isolates)
    tts/           sentence splitter for Read Aloud
    ai/            DocIndex (BM25, chunking, key sentences), AiDocumentService + RemoteAiService
    conversion/    web → PDF (platform channel), cloud Office conversion provider
    credits/       CreditRepository (transactional ledger, idempotent reward tokens)
    ads/           AdProvider (AdMob / Test), ConsentService (UMP), InterstitialPolicy (pure)
    billing/       EntitlementService (Play Billing, cached entitlement)
    settings/ config/ errors/ analytics/ services/ utilities/
  features/       one folder per screen/flow (home, files, tools, viewer, scanner, scan_review, ocr, pdf_editor,
                  sign, forms, redaction, merge, split, page_organizer, compression, protection, watermark,
                  conversion, compare, tables, read_aloud, ai, premium, settings, onboarding)
  l10n/           app_<locale>.arb (en template) → generated AppLocalizations
```

## State and navigation
- **Riverpod 3**: repositories are plain `Provider`s over the database; reactive UI uses `StreamProvider`s
  backed by Drift `watch()` queries (library, credits, premium, saved signatures). Settings are a `Notifier`.
- **GoRouter**: a `StatefulShellRoute.indexedStack` holds the four tabs; every tool is a root-navigator route
  (`_flow`) so tab state survives underneath and tools get the full screen. Tools take `?doc=<id>`.
- `ToolRegistry` is the single list of tools (id, category, icon, route, availability). `implementedTools` gates
  what is enabled; anything else renders as "Coming soon" / "Needs the PDF NOVA cloud service" — never a fake flow.
  `test/widget/tool_routes_test.dart` fails if an enabled tool points at a missing route.

## The tool pipeline (`ToolScaffold`)
Every exporting tool uses one shell:

1. **Configure** – the tool's own UI (kept mounted in an `IndexedStack`, so errors/ads never lose input).
2. **Gate** – if not Pro and credits = 0 → reward-unlock sheet (see [ADS.md](ADS.md)).
3. **Run** – `run(ToolProgress)` reports real `page i of n` progress and supports cooperative cancel.
4. **Save** – outputs are written atomically (`.part` then rename) into the private library.
5. **Consume** – exactly one credit, only after the save succeeded.
6. **Success** – real results (sizes, files), share / save-to-device / open, then **Done** → interstitial policy.

Unsaved edits (editor, sign, redact, forms) set `unsavedChanges`, so Back asks before discarding.

## Threading rules
- PDFium is single-threaded and lives on pdfrx's worker isolate. Direct edits (`pdfiumEdit`, `pdfiumRead`) are
  shipped to that worker with `PdfrxEntryFunctions.instance.compute`. **Closures sent there must be created in
  top-level functions** – a closure built inside a `State` method captures `this` and cannot be sent.
- Syncfusion, `pdf`, `image` work and scanner math run in `Isolate.run`.
- Raster loops (compress, redact, OCR) process one page at a time and drop each bitmap before the next.

## Performance rules (round 6, measured in `test/widget/perf_budget_test.dart`, `large_pdf_viewer_test.dart`)
- Library streams (Drift `watch()`) re-run on every write to `documents`: writes nothing displays must not notify.
  The viewer's reading position (`saveLastPage`, every page turn) is a silent `customUpdate` — before, 10 page turns
  rebuilt Home + Files 18,430 elements, re-walked the library size and scheduled Vault Sync.
- Watch the narrowest thing: `PdfNovaApp` selects accent / theme mode / background / locale (a learned hint rebuilt
  the whole app); Home's Recent header and list are their own `Consumer`s; the library size is re-measured only when
  the document count or total size changes.
- Listener-driven UI stays local: the viewer's search bar listens to `PdfTextSearcher` itself (one notification per
  searched page used to rebuild the whole viewer screen — 150× for a 150-page document).
- Futures are created once per input, never in `build` (Reading Mode page text is cached per page).
- PDF pages: pdfrx renders visible pages + one viewport of cache (100 MB image cap); thumbnail grids are lazy builders
  of `PdfPageView(maximumDpi: 48)` that release off-screen pages; the disk thumbnail cache keeps one PNG per document.
- PDFium is single-threaded (one pdfrx worker): long whole-document scans must run in page batches so a page render
  or text request can get in between (open request for `detectHeadings`).
- Start-up: PDFium init, settings, credits and Firebase load side by side before `runApp`; consent, ads, entitlement,
  Vault Sync and the storage migration start after the first frame.

## Errors
Everything user-facing maps to `PdfNovaFailure(FailureKind)` → `failureMessage()` (localized). `detail` carries
developer info (exception type, HTTP status) and never document content.

## Data
Drift tables: Documents, Folders, Bookmarks, SavedSignatures, Settings, ToolHistory, CreditState, RewardGrants,
PremiumState, AiHistory. Files live in the app's private documents dir (`library/`); temporary work files in the
cache `work/` dir and are purged on launch. Backups are disabled (`allowBackup=false` + data-extraction rules).
