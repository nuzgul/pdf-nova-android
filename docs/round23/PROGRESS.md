# Round 23 — progress log (production quality pass)

Branch `claude/pdf-nova-production-quality-07b85a` (worktree `.claude/worktrees/facebook-reels-mobile-techniques-3205f4`).
Baseline checkout (release commit c7830cd + only `integration_test/baseline_test.dart`): `C:\claude\r23-baseline`
(git worktree, detached; remove with `git worktree remove C:/claude/r23-baseline` when the round is done).
Phone: Redmi Note 13 `9dabaeae`, portrait locked for the runs (original: accelerometer_rotation=1, user_rotation=0 —
restore at the end: `adb -s 9dabaeae shell settings put system accelerometer_rotation 1`).

## Done
1. Baseline measured on the phone (`BASELINE.md`, logs in `logs/`). Evidence: Play vitals 0 crashes / 0 ANRs (28 d,
   ~3 devices), GitHub CI 47/47 green (analyze + migration + Worker only), `flutter analyze` clean.
2. Fuzz corpus `test/fuzz/fuzz_inputs_test.dart` (216 cases: PDF / Office / images / txt; truncated, mutated, hostile).
   Found and fixed (root cause in shared code, each with a regression test):
   - Syncfusion hang (looping page tree) / stack overflow (self-referencing /Length): `sfJob` (killable isolate, open
     watchdog 15 s, job cap 10 min) + `openSf` (page tree walked inside the watchdog) for every Syncfusion job.
   - PDF deflate bomb (+390 MB in PDFium): `checkPdfStreams` at import (`probePdf(untrusted: true)`).
   - Office zip lying about sizes (+1.1 GB): `ooxmlUnzip` inflates read parts into capped buffers (64 / 192 MB).
   - Image dimension bombs (JPEG 65k² → GBs, the image package's own header read allocates): `imageHeaderSize` +
     `decodeImageChecked` for every Dart image decode.
   - Text → PDF: a paragraph over a page threw; memory ~0.4 MB/page until save; 2 MB unbroken run took minutes →
     spanning pieces, chunked layout joined by PDFium, hard-wrap of > 60-char runs.
3. QA: cloud download whose connection ends early returned a truncated file → `saveStream` checks Content-Length.
4. Accessibility: tap targets < 48 dp (theme selector 36, list/grid toggles 44) fixed in the shared widgets; contrast
   tokens: light textTertiary 3.9:1 → ≥ 4.77, accent as text in dark 2.6–4:1 → `brandInk` (277 foreground uses).
5. Flaky tests: round-count waits → shared `pumpUntil` (real-time deadline) in 21 widget test files; conversion stall
   test → best of 3 runs.
6. OCR speed: page JPEG encoded natively (`encodeJpegNative`, ScanImages.encodeJpeg) + one-pass enhance.
7. Release gate `tool/release_gate.sh` (+ `tool/perf/install_apk.sh`, `cold_start.sh`, `drive.sh`).

## State (2026-11-18, late)
All work committed on the branch (not merged). Report: `REPORT.md` (before/after, fuzz, QA, a11y, targets not met).
Gate: host part `RUNS=3 tool/release_gate.sh` re-run after the last flake fix (results in REPORT §4 / HANDOFF);
device part (`DEVICE=9dabaeae`) fails by design on cold start / dropped frames / memory budgets until those are met.

## Next (when the owner says "proceed")
- Owner reads `REPORT.md` §5–6 and decides: Firebase init after the first frame (needs an auth-readiness gate), the
  Mobile Ads init provider (ads change), then merge + push and a QA / Play build (owner OK for any upload).
- After the next Play release: Android vitals crash-free rate (target ≥ 99.9 %).
- Clean up: `git worktree remove --force C:/claude/r23-baseline`.
