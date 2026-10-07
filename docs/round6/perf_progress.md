# perf worker — round 6 progress (items 6 in my area, 14, 15-23 in my area, temp audit 22, size audit 23)

## Plan
1. [x] Read area code (bootstrap/app/shell/router, home, files, viewer, settings, design_system decor/surfaces/carousel, files/temp mgr)
2. [x] Item 6 UI verification: map each request -> existing test / new widget test / emulator screenshot; fix broken
3. [x] Item 22 temp audit: every temp/cache writer vs TEMP_FILE_POLICY; Auto-purge test (never documents/exports/signatures/templates/OCR data)
4. [x] Item 14 headless large-PDF tests (150 pages: text+images+scanned-like): viewer virtualization/bounded cache, thumbnails, search, navigator
5. [x] Item 15-21 profile (host): startup eager work, provider watch granularity, rebuild storms, decode sizes; fix proven bottlenecks
6. [x] Emulator (lock): perf_test before; large_pdf_test (timings); screenshots for item 6 rows needing device
7. [x] Emulator (lock): perf_test after fixes
8. [~] Item 23 size audit: build --analyze-size (lock), inspect, remove truly unused, before/after
9. [x] Docs: TEMP_FILE_POLICY, TEST_REPORT, ARCHITECTURE (perf notes), tool_status_perf.md (UI table + rows)
10. [x] dart format + analyze on touched files; tests green; stop processes; GeneratedPluginRegistrant check

## Log
- 18:40 Item 6 existing widget tests: r5_ui, round2, round3, screens, carousel, phase4, top_bar, files_controls = 60/60 green
  (first run had 23 failures = sqlite3 native-asset contention with another worker's flutter test; rerun clean).
  Missing coverage found: Home CTA, card surfaces/shadows -> new tests pending.
- Baseline snapshot of lib saved: r6/perf/orig/lib_baseline.tar (for before/after device runs).
- FIX 1 (proved, test/widget/perf_budget_test.dart): viewer page-turn position save notified every library stream:
  10 saves -> 18,430 element rebuilds on Home+Files (+ library-size disk walk, folder counts, Vault Sync schedule).
  document_repository.saveLastPage now a silent customUpdate -> 0 rebuilds.
- FIX 2: ambient decor static shapes re-recorded on every motion tick (20/s) -> own RepaintBoundary -> 0/s (picture layer identity test).
- FIX 3: Home: Recent header/list in Consumers; libraryUsage re-measured only on (count,total size) change. Opening a document:
  1,758 -> 1,158 element rebuilds (rest = Files list which must reorder).
- FIX 4: PdfNovaApp watched all settings: a learned hint / night reading / reading paper rebuilt the whole app (930 / 103) -> 2 / 2
  (settings select of accent, themeMode, lightBackground, locale). Full-app host test in perf_budget_test.
- FIX 5 viewer search: setState per searched page rebuilt the whole viewer screen 150x on a 150-page doc (71,898 element rebuilds
  per search) -> search bar ListenableBuilder only (49,436, rest = pdfrx's own per-page invalidate); assertion _ActionDock/PdfViewer < 10.
- FIX 6 viewer reading mode: FutureBuilder(future: widget.text()) re-read the page text on every rebuild (chrome tap, slider drag) -> cached per page.
- Large PDF fixture integration_test/large_pdf_fixture.dart (150 p, 3.8 MB: text, photos every 6th, scans every 9th, needle p140).
  Host test test/widget/large_pdf_viewer_test.dart green: viewer ready ~0.4-0.7 s, thumbnails built 9/150 (lazy), scrolled-off
  released (<=40), thumbnail -> page 140, Go to page 120, search finds p140 only.
- FOUND (request, not my file): detectHeadings (pdf_tools.dart) scans all pages in ONE pdfiumRead -> holds the single PDFium worker
  1.1-2.6 s host; a page turned meanwhile waited 0.8-1.2 s (alone 2-4 ms). Request: batches of 16 pages.
- FIX 7 bootstrap: pdfrx init, settings load, credits init, Firebase init now run side by side (record .wait), not in sequence.
- FIX 8 top bar: removed the BackdropFilter blur of PdfNovaTopBar (tabs never scroll under it: it blurred a flat/gradient
  background = same pixels, one full-width sigma-20 blur per frame on every main tab). ClipRect + shadow kept. Device screenshot diff pending.
- ITEM 22 temp audit (done): writers = repo.workDir (work/**: scanner, OCR renders, cloud_dl, conversions, MP3, signatures one-off),
  cache/incoming (MainActivity), cache/file_picker, camera CAP*.jpg, ThumbnailCache cache/thumbs, OCR cache (memory LRU 400, no files),
  AI corpus cache (memory), tessdata/certificates/vault/study_sets/autofill/signatures in app support (never temp).
  LEAKS FOUND+FIXED: share_plus keeps the last shared files in cache/share_plus until the next share -> managed dir (24 h);
  printing plugin web->PDF temp `printing<digits>pdf` left on failure -> cache-root pattern; thumbnails grew one PNG per
  document VERSION forever -> one per document (old version + legacy names removed on render).
  Test test/core/temp_purge_audit_test.dart (2 green) + temporary_file_manager_test + document_repository_test = 13/13.
- Item 6 new tests test/widget/r6_ui_verify_test.dart (3 green): Home CTA (count, Explore Tools -> Tools, Upgrade only Free -> Premium),
  one surface style (soft shadow alpha<=.12 blur<=24 + hairline) on Home / Files / Tools elements.
- Device script r6/perf/device.sh (started in background ~19:40, waits for the lock): A baseline (swap.sh before) startup trace x4 +
  am start -W x5 + perf_test; B mine: same + large_pdf_test; C size build --analyze-size. Outputs r6/perf/dev/.
  !! While phase A runs, the 7 swapped files (swap.sh FILES) hold BASELINE code; my versions are in r6/perf/mine/ (cleanup restores them).
  Do NOT edit those 7 files until the script has passed phase A.
- Size pre-audit (dist QA APK 91.7 MB): lib/arm64 71.8 MB stored (libapp 18.6, translate_jni 15.6, flutter 11.2, mlkit ocr 10.6,
  pdfium 6.1, tesseract+leptonica 7.5, sqlite 1.7); flutter_assets 5.7 MB zip (tessdata 2.6 keep; hf Lato full 2x641 KB;
  Inter full 4x410 KB); res 3.9 MB with 1.2 MB of byte-identical drawable-night-*/android12splash.png duplicates.
  No unused dependency (every pubspec package imported); ML Kit other scripts are compileOnly; no x86 libs in the APK.
- 19:43 Host regression set (19 files: my new tests + every widget/core test touching changed files) = 147/147 green.
- Docs updated: TEMP_FILE_POLICY (share_plus, printing, thumbnails, audit section), DESIGN_SYSTEM (perf rules, decor layer,
  top bar blur), ARCHITECTURE (performance rules). TEST_REPORT + tool_status_perf.md after device numbers.
- Requests drafted: pdf_tools.dart detectHeadings batching; vault_library.dart schedule only on sync-relevant changes;
  delete 5 byte-identical res/drawable-night-*/android12splash.png (1.31 MB); subset hf Lato (and optionally Inter).
- 20:15 device script run 1: LOCK TIMEOUT after 40 min (scan_ocr_ai holds the lock since 18:05). Run 2 started 20:16 (device_run2.log).
- BUG FOUND + FIXED (document_thumbnail.dart ThumbnailCache.get): `.whenComplete(() => _inflight.remove(key))` returned the
  future itself to whenComplete -> it waited for itself and NEVER completed. DocumentThumbnail's `.then(setState)` never ran:
  a Home/Files row stayed on the placeholder until the row was rebuilt from scratch (peek hit). Fix: block body.
  test/widget/thumbnail_cache_test.dart (2 green): row shows the rendered thumbnail (FAILS on baseline code: Image not found),
  thumbnail disk cache bounded (old version + legacy names evicted, other docs kept). Also confirms one thumbnail per document.
- 20:35 stopped device run 2 (still waiting for the lock) to refactor the viewer safely; restarted afterwards (run 3).
- FIX 9 viewer page changes: _page is a ValueNotifier; only chip/progress/scrubber/thumb rail/reading view listen. Host
  (large_pdf_viewer_test, 24 drags = 12 page changes): 3,570 -> 2,070 element rebuilds; PdfViewer 12 -> 0, dock 12 -> 0
  (asserted 0). round3 reading-mode tests green.
- 20:50 Request 1 validated with a temporary host test (same code as the request): batched detectHeadings gives the identical
  headings list (74) and a page turn during the scan waits 66 ms instead of 849 ms (scan 1.95 s vs 1.16 s). Text in r6/perf/requests.md.
- FIX 10 viewer reading mode: the PdfViewer under the opaque reading view is Offstage (not painted -> no hidden page renders on
  the single PDFium worker at each reading-mode page turn). Host turn latency: within noise (renders are cheap on the host:
  98-107 vs 97-105 ms); kept as the spec's "no invisible page renders"; device effect not separately measured.
  round3 + large viewer tests green.
- Host regression set 149/149 green after FIX 9 + thumbnail fix (20:39).
- Host export test on 150 pages (large_pdf_viewer_test): page numbers on every page incl. scans, text kept, 3.1 s, 3.8 -> 5.1 MB
  (incremental update, 2 %%EOF: observation for the tools owner in requests.md).
- 2026-10-07 (new chat, Claude main session): requests 1-3 applied (detectHeadings batches: host wait 54 ms during the scan;
  vault sync scheduling; 5 night splash duplicates deleted). Emulator: perf_test passed (build p50 1-6 ms; raster = software GPU);
  large_pdf_test failed once on the TEST (OCR scope card below the fold of a lazy ListView) -> scrolls to it now -> 2/2 green.
  No "before" device run (baseline swap skipped; host before/after numbers above). Step 8: no --analyze-size build; QA APK size compared instead.
  Request 4 (font subsetting) left for the owner; request 5 (incremental export growth) noted in TOOL_STATUS.
