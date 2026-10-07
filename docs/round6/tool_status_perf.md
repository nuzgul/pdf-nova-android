# perf worker — status rows (round 6: items 6 UI in my area, 14, 15-23, temp audit 22, size audit 23)

Device = the x86_64 Android emulator (emulator-5554, API 35, software-rendered GPU); there is no physical phone yet.
"Host" = flutter test on Windows with the real PDFium library (build/native_assets/windows/pdfium.dll).

## UI verification (item 6) — request → how verified → result

| Earlier request | How verified (test file: test name) | Result |
|---|---|---|
| Edit & Markup first in Tools | test/widget/round3_test.dart: "Tools list: Edit & Markup is the first category, the others follow" | ✅ pass |
| Tools list style (one white card per tool, coloured icon, badge, description, (i)); grid option | round2_test: "Tools list: one white card per tool…"; phase4_test: "Tools: grid shows icon + name only…", "Tools grid for a Pro user: no PRO pills" | ✅ pass |
| Card shadows (one soft surface style on cards, chips, bars) | NEW r6_ui_verify_test: "one surface style: Home cards, chips and rows…", "one surface style on Files (category bar, quick folders, documents) and Tools (tool cards)" — every checked element sits on a surface with a hairline border and shadows alpha ≤ .12, blur ≤ 24 | ✅ pass |
| Background + geometric shapes + light animation | r5_ui_test: "animates a few shapes by transform only, at low frequency", "reduced motion: static, no timer", "jank … stops it for the session", "a slow device … counts as jank"; NEW perf_budget_test: "ambient background: only the moving shapes change while it animates" | ✅ pass (static layer was re-recorded 20×/s → fixed, 0) |
| Red (crimson) theme | r5_ui_test: "crimson is the default palette and theme primary", "white on every filled primary passes WCAG AA", "a saved accent is respected" | ✅ pass |
| Home CTA | NEW r6_ui_verify_test: "Home call to action: tool count, Explore Tools opens the Tools tab, Upgrade to Pro only for Free users" | ✅ pass |
| Horizontal arrows | round2_test: "Horizontal rows: a right arrow while more is to the right, a left arrow after scrolling, none at the ends"; carousel_test (6 tests incl. RTL); r5_ui_test: "the scroll arrows are primary controls: red disc, white chevron" | ✅ pass |
| Discovery auto-scroll | r5_ui_test: "steps a little after 4 s idle, pauses on a drag, resumes after 6 s, eases back at the end", "an arrow tap pauses it too", "off with reduced motion, and off unless the row opts in" | ✅ pass |
| Ask Your PDF carousel | screens_test: "Home: Ask your PDF offers nine AI actions in one horizontal row" (+ the row is an auto-scroll discovery row, above) | ✅ pass |
| "More options below" | round2_test: "shown while settings continue below the screen, gone once the user scrolls"; round3_test: "a tap scrolls to the hidden options and leaves a small arrow; learned per tool"; r5_ui_test: "is a red floating control that folds into an arrow disc (no bounce)" | ✅ pass |
| Per-tool pinch hint | round3_test: "pinch hint: taught once per tool; touching the page shrinks it to a faint icon that a tap removes" | ✅ pass |
| Settings rows + responsive titles | round2_test: "Settings rows: title and value on top, description across the card below…"; round3_test: "Settings titles: past two words a long title breaks after the second word, never word by word"; text_wrap_audit_test (6 languages, 320–412 dp, 100–160 %) | ✅ pass |
| Compact page navigator | round3_test: "page navigator: a compact "1 / 2" chip; an arrow is disabled at either end"; NEW large_pdf_viewer_test: chip → Go to page 120 of 150 | ✅ pass |
| Max PDF preview | round3_test: "editor: the page chip floats under the canvas and the page takes nearly the full width" | ✅ pass |
| Unsaved-change guard | round2_test: "Unsaved changes: Cancel stays, Discard leaves without saving, Save & Continue saves then leaves" | ✅ pass |
| Post-save Share / View popup | round2_test: "After a successful save: "Saved successfully" with Share and View file, anchored above Done" | ✅ pass |
| Search history | round2_test: "Search history: submitted searches are remembered locally, can be searched again, removed and cleared" | ✅ pass |
| Reading Mode + Original Page → Back to Reading Mode | round3_test: "Reading Mode → Original Page → back returns to the same reading view (page, scroll, preferences)" | ✅ pass |
| 100+ page PDFs | NEW large_pdf_viewer_test (host, 150 pages) + NEW integration_test/large_pdf_test.dart (emulator) | see rows below |

Run: the 8 existing files 60/60 green (a first run had 23 failures = another worker's concurrent flutter test held
the sqlite3/pdfium native assets; clean rerun green). New files green. Host regression set 147/147.

## Status rows

| Tool / feature | Status | Evidence (test file or device run) | Limits / reason |
|---|---|---|---|
| 100+ page PDF (item 14): open, scroll, thumbnails, navigator, search, Reading Mode, tool switching, export, cleanup | ✅ Production ready | emulator 2026-10-07: integration_test/large_pdf_test.dart 2/2 (150 pages, 3.8 MB: text, photos, scans) — viewer ready 0.5–1.8 s, RSS 276 → max 412 MB while scrolling, thumbnails lazy (12–15 built of 150), thumbnail tap → p75 0.4 s, Go to page 150 0.35–1.5 s, search finds the p140 needle in 9.7 s (all 150 pages 12.7 s), Reading Mode page turn 148 ms, Edit PDF / OCR / Annotate open in 0.4–0.55 s, page numbers on all 150 pages 7.2 s (5.1 MB), temp files 0 KB at the end; host: large_pdf_viewer_test | Emulator figures (x86_64, software GPU): a phone will differ. Search is sequential page text (no index). Export grows 3.8 → 5.1 MB (incremental update, see requests.md #5) |
| Rebuild storms / sync loops (items 15–19) | ✅ Improved | host tests (perf_budget_test, large_pdf_viewer_test, round3): page-position save 18,430 → 0 rebuilds; settings change 930 → 2; open document 1,758 → 1,158; viewer search 71,898 → 49,436 (rest is pdfrx per page); page change 3,570 → 2,070 (viewer + dock 0); ambient decor static layer 20/s → 0 re-records; Vault Sync no longer scheduled when a document is merely opened; headings scan in 16-page batches: page turn during the scan 849 → 54 ms | — |
| Thumbnails on Home / Files | ✅ Fixed (was broken) | thumbnail_cache_test: a row now shows its rendered thumbnail (before: whenComplete waited for itself and never completed; rows stayed on the placeholder) | — |
| Startup (item 15) | 🟡 Improved, not measured on a device | bootstrap: pdfrx init, settings, credits and Firebase init run side by side (was sequential) | No device cold-start number: the profile build used by flutter drive runs the test as main; cold-start needs a phone build (next round) |
| Scroll / animation frames (items 15–21) | 🟡 Measured on the emulator only | integration_test/perf_test.dart passed (2026-10-07): build p50 1–6 ms on Home / Files / Tools scroll, editor and scanner open; raster p50 65–180 ms and "jank 100 %" are the emulator's software GPU, not the app (same with animations off) | Needs a physical phone for real frame timing; top-bar blur removed (one sigma-20 blur per frame saved) |
| Temp files (item 22) | ✅ Production ready | temp_purge_audit_test + temporary_file_manager_test + document_repository_test 13/13; device: 0 KB temp after the 150-page run | share_plus, printing and thumbnail leaks fixed |
| App size (item 23) | 🟡 Audited, no real gain yet | 5 byte-identical night splash PNGs removed, but the release QA APK went only 91,063,705 → 91,056,525 bytes (−7 KB): the release build already stored identical resources once (res/ is 335 KB compressed, obfuscated names). No unused dependency, no x86 libs, no debug files in the APK; the big parts are native libs (libapp 18.6, translate 15.6, flutter 11.2, ML Kit OCR 10.6, Tesseract 7.5, PDFium 6.1 MB) | Font subsetting (−1 MB: Lato hf −500 KB, Inter −550 KB) needs the owner's OK (Inter would lose Cyrillic/Greek/Vietnamese) |
