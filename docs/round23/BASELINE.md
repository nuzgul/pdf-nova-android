# Round 23 — baseline (before any change)

Measured 2026-11-18 on the **Redmi Note 13** (23124RA7EO, HyperOS / Android 15, 6 GB; adb `9dabaeae`), portrait,
nothing else polling the phone. Code: the release commit **c7830cd** (1.0.0+14, on Play internal + alpha) in a separate
checkout `C:\claude\r23-baseline`, plus only the new measuring test `integration_test/baseline_test.dart`.
Profile build (`flutter drive --profile --flavor qa`), fixtures built by `integration_test/large_pdf_fixture.dart`
(text pages, a photo every 6th page, a scanned page without text every 9th; the 500-page file is the same recipe).

## Numbers

| What | Baseline | Target | How |
|---|---|---|---|
| Cold start (Android "Displayed" = time to first frame) | **899 ms** median (814–1,017) | < 700 ms | release QA APK, `tool/perf/cold_start.sh` (10 force-stopped launches, median of `am start -W` TotalTime) |
| Scroll 500 pages: dropped frames | **664 of 4,746 frames (14.0 %)** | 0 | 115 flings to the last page; a frame is dropped when its build or raster time exceeds the display's frame budget (16.7 ms at the 60 Hz Flutter reports) |
| … build time p90 / max | 14.8 / 37.5 ms | | |
| … raster time p90 / max | 11.6 / 33.2 ms | | |
| Memory while scrolling 500 pages (RSS) | 542 MB | | |
| Peak memory over the whole run (kernel VmHWM) | **827 MB** | < 250 MB | `/proc/self/status` VmHWM (the reset is refused on HyperOS, so it covers the test's own start-up too; RSS sampled every frame: 755 MB) |
| Memory at the start of the measured steps (RSS) | 435 MB | | after the app and the test fixtures are loaded |
| Open 500 pages in the viewer (page count + first page) | 147 ms | | |
| Open 150 pages in the viewer | 219 ms | | |
| Save: one exact text edit in a 150-page file, saved into the library | 1,988 ms | | `applyEditsReport` + `saveBytes` |
| Save: rewrite every page (page numbers) of 150 pages, saved | 8,353 ms | | `applyDesign` + `saveBytes` |
| OCR "make searchable" of the 150-page file (16 scanned pages read + text layer) | 195.6 s (12.2 s a page) | | `ocrPdf` + `searchableLayer`, ML Kit Latin |
| OCR of every page of the 150-page file | **1,830.6 s = 30.5 min** (12.2 s a page) | | `ocrPdf(skipPagesWithText: false)` |
| APK size (release QA, arm64, obfuscated) | **89.5 MB** (93,844,353 B) | | `flutter build apk --release --flavor qa --target-platform android-arm64 --obfuscate …` (Play AAB 1.0.0+14: 77.2 MB) |
| Exact text edit fidelity (host) | 149 scenarios, 0 px outside the edit | no regression | `test/e2e/exact_edit_fidelity_test.dart` |

Raw lines (`docs/round23/logs/baseline_run2.log`, git-ignored):
```
BASELINE scroll500 open_ms=147 refresh_hz=60 flings=115 reached=500 frames=4746 dropped=664 dropped_60hz=664 build_p90=14.8 build_max=37.5 raster_p90=11.6 raster_max=33.2 rss_mb=542
BASELINE file150 open_ms=219 save_exact_edit_ms=1988 exact=true save_rewrite_all_pages_ms=8353 ocr_searchable_ms=195577 ocr_scanned_pages=16 ocr_all_pages_ms=1830579 ocr_all_pages=150
BASELINE memory rss_start_mb=435 peak_sampled_mb=755 vm_hwm_mb=827 hwm_reset=false rss_end_mb=589
```
A first run the same day (`baseline_run1.log`, branch code) was discarded: an install helper was polling the phone
during the scroll (528 dropped frames, but the run is not clean).

## Correction: screen-reader semantics (found during the round)

`testWidgets` switches Flutter's accessibility semantics **on** by default, so the run above measured the viewer as a
TalkBack user gets it (pdfrx then builds a widget per text line on every scroll frame). A phone without a screen
reader runs with semantics off. The baseline was measured again that way (same c7830cd checkout, `semanticsEnabled:
false`, every page's OCR skipped to save 30 min) and **these are the numbers the "after" is compared with**:

| Run (c7830cd, semantics off) | Dropped / frames | build p90 | raster p90 | Peak PSS (in-process*) |
|---|---|---|---|---|
| baseline_run3 (full but every-page OCR) | 174 / 5,010 | 8.4 ms | 9.9 ms | 638 MB (overall) |
| baseline_run4 (same) | 133 / 5,066 | 8.4 ms | 9.1 ms | 591 MB (overall; scroll 399) |
| baseline_scroll5 (scroll only) | 184 / 5,017 | 8.3 ms | 9.2 ms | 441 MB (scroll) |
| mem_base (scroll only, `dumpsys meminfo` at the end) | 182 / 4,986 | 8.3 ms | 9.5 ms | 440 MB (scroll); **dumpsys TOTAL PSS 543 MB** |

* `/proc/self/smaps_rollup` Pss sampled once a second; it leaves out GPU memory (EGL / GL mtrack, ~115–130 MB here),
which `dumpsys meminfo` counts. Release app idle on the home screen (dumpsys): PSS 200 MB, RSS 323 MB (182 MB of it
shared code). Other steps (run3 / run4): open 150 pages 201 / 166 ms, one exact edit saved 3.2 / 2.3 s, page numbers on
150 pages 8.0 / 7.9 s, OCR "make searchable" 201 / 196 s.

## Cold start breakdown (baseline, `PDFNOVA_STARTUP_TRACE`, logcat epoch times)

Process start → Dart `main()` ≈ **385 ms** (zygote fork, content providers: Firebase, ML Kit, Mobile Ads, androidx
startup; Flutter engine + AOT snapshot) · `main()` → first frame built ≈ **235 ms** (the start-up futures, of which
PDFium's `pdfrxFlutterInitialize` was the longest at ~175 ms; then the whole home screen built under the intro) ·
first frame → "Displayed" ≈ **215 ms** (raster of that frame + first presentation).

## Evidence (raw, not guesses)

- **Android vitals** (Play Console, hanoonlabs, read in Chrome 2026-11-18): *Plantages et ANR*, last 28 days, all
  types: **0 crashes, 0 ANRs, no issue listed**. Only ~3 active devices (internal + closed test), so a crash-free rate
  is not yet meaningful; the ≥ 99.9 % judge needs the next release's real users.
- **GitHub CI** (`nuzgul/pdf-nova-android` Actions, read in Chrome): **47 / 47 runs green** (#1 → #47, 2026-10-26 →
  2026-11-13). CI runs only `flutter analyze`, the drift migration test and the Worker tests — not the host suite (11
  test files need git-ignored assets / signing fixtures).
- **`flutter analyze`**: no issues (2026-11-18, before any change).
- **The 3 known flaky tests** (`conversion_ui_stall`, round 2 "Vault Sync screen", round 8 gaps "#46 Sign"): all pass
  alone and fail only under full-suite load. Root cause found in the code: each waited a fixed number of short
  real-time rounds (e.g. 100 × 10 ms for the vault, 40 × 30 ms for the Sign note) — or, for the stall test, measured a
  wall-clock gap — so a busy machine ran out of rounds before the real I/O (PDFium, files, isolates) finished. The same
  pattern was copied into 21 widget test files.
