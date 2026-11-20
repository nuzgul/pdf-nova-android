# Round 23 — production quality pass: report

Owner request: `OWNER_REQUEST.md`. Baseline and method: `BASELINE.md`. Progress / resume notes: `PROGRESS.md`.
Phone: Redmi Note 13 (`9dabaeae`, HyperOS / Android 15, 6 GB), portrait, profile build, semantics off unless stated.
"Before" = release commit c7830cd (1.0.0+14) in a separate checkout; "after" = this branch.

## 1. Before / after on the phone

| Target / metric | Before | After | Target | Met? |
|---|---|---|---|---|
| Cold start, median of 10 (`am start -W`, release QA APK) | 899 ms (814–1,017) | **800 / 762 / 940 ms** (three sessions; see §4) | < 700 ms | **no** — see §5 |
| Dropped frames scrolling 500 pages (115 flings to the end) | 133 / 174 / 182 / 184 of ~5,000 | **30 / 54 / 80** of ~5,300 | 0 | **no** (−70 %) |
| … build time p90 | 8.3–8.4 ms | 6.1–6.9 ms | | |
| … raster time p90 | 9.1–9.9 ms | 6.2–6.8 ms | | |
| Memory while scrolling 500 pages (`dumpsys meminfo` TOTAL PSS) | 543 MB | 555 MB | < 250 MB | **no** (unchanged) |
| Memory during OCR "make searchable" (`dumpsys` TOTAL PSS, peak of 8 s samples) | 686 MB | 679 MB | | same |
| Release app idle on the home screen (TOTAL PSS) | 200 MB | — | | |
| OCR "make searchable", 150-page file (16 scanned pages) | 196–201 s | **46 s** | | 4.3× faster |
| OCR of every page of the 150-page file | 1,831 s (30.5 min) | **297 s (4.9 min)** | | 6.2× faster |
| Open 150 pages / 500 pages in the viewer | 166–219 / 114–182 ms | 201 / 124–177 ms | | same |
| Save one exact text edit (150 pages) | 2.0–3.2 s | 2.2–3.0 s | | same |
| Save page numbers on all 150 pages | 7.9–8.4 s | 7.9–8.7 s | | same |
| APK (release QA arm64, obfuscated) | 89.5 MB | 89.5 MB | | same |
| Exact text edit fidelity (149 scenarios, 0 px outside the edit) | pass | pass (in the suite) | no regression | **yes** |

Runs: `logs/baseline_run3`, `baseline_run4`, `baseline_scroll5`, `mem_base` / `after_full`, `ab_no_rb`, `mem_after`,
`cold_start_*.txt` (logs are git-ignored; the numbers are copied here).

**Final phone run 2026-11-20** (Redmi, master 2e38f5b = round 23 + premium motion + code-review fixes, release gate's phone
steps): cold start median **796 ms** (768–1,129; target 700: not met); 500-page scroll **17 dropped** of 5,732 frames (build p90
3.6 ms, raster p90 5.4 ms; target 0: not met, −90 % vs the baseline's 133–184); open 150 pages 106 ms; one exact edit saved
0.97 s; page numbers on 150 pages 5.95 s; OCR "make searchable" 29.4 s (16 scanned pages); peak PSS in-process 660 MB
(target 250: not met). Exact text edit fidelity: in the suite, pass. Same day on the S24 FE: cold start median 246 ms.

## 2. Fuzz corpus (security)

`test/fuzz/fuzz_inputs_test.dart`: 216 generated cases (PDF 69, Word / Excel / PowerPoint 78, images 57, text 12):
truncations, byte flips, block cuts / duplications, smears, and hand-made hostile files (page-tree loops, absurd sizes
and counts, deflate / zip bombs, a zip lying about its sizes, billion laughs, XXE, path traversal, 20,000-deep tables,
dimension bombs, invalid UTF-8, NULs, 2 MB without a space…), each through the code the app runs when such a file is
opened or imported. Rule: a result or a clean refusal, within a time limit, without an uncaught error, stack overflow
or memory blow-up (> 300 MB), and the input file byte-for-byte unchanged.
**Before: 26 findings** (5 classes below; 9.5 min). **After: 216 / 216 pass in 1 min 28 s.**

| Finding (before) | Root cause, fixed once in shared code | Regression test |
|---|---|---|
| Page Numbers (any Syncfusion tool) hung > 25 s on a page tree that loops; stack overflow on a stream whose /Length points to itself | `sfJob`: every Syncfusion job in a killable isolate, 15 s open watchdog + 10 min cap, stack overflow → "damaged file"; `openSf` walks every page inside the watchdog (sf_ops, header/footer, certificate signing — signing also left the UI thread) | `input_bombs_test` |
| A 200 KB PDF stream inflating to 200 MB: +390 MB in PDFium at import | `checkPdfStreams` (streaming native zlib, counted not kept) before PDFium opens a file entering the library | `input_bombs_test` |
| A .docx declaring 1 KB that inflates to 600 MB: +1.1 GB | `ooxmlUnzip` inflates the read parts into capped buffers (64 MB / part, 192 MB total); other parts stay compressed; readers refuse un-inflated parts | `input_bombs_test` |
| JPEG / GIF claiming 65,000² pixels: 6–9 GB then a hang (the image package's own header read allocates) | `imageHeaderSize` reads the size from the bytes; `decodeImageChecked` for every Dart image decode (7 call sites) | `input_bombs_test` |
| Text → PDF: a paragraph longer than a page threw; 0.4 MB/page held until save (800 KB of short lines: +800 MB); a 2 MB run without spaces > 60 s | spanning pieces, layout in parts joined by PDFium, hard wrap of > 60-char runs (all 9 text exports share `textToPdf`) | `text_to_pdf_limits_test` |

## 3. QA (no data loss) and accessibility

- Offline during a Drive / Dropbox / OneDrive download: a connection that ended early returned the **truncated file
  as the document** → `saveStream` checks Content-Length (test in `cloud_network_test`).
- Killed mid-save / mid-import: saves were already atomic (temp + flush + rename + validate); the `.part` file a kill
  leaves was never deleted (up to 512 MB) → removed at the next start (`document_repository_test`).
- Disk full, revoked permissions, rotation, language switch: reviewed in code — ENOSPC maps to "storage full" and
  removes the partial file; the start-failure page covers an unusable database; the activity handles orientation /
  locale / font-scale changes itself (no restart mid-OCR); the original document is never overwritten (every tool
  saves a new file). Not driven by hand on the phone this round.
- Accessibility: Android's 48 dp minimum failed on the main tabs (theme selector 36 dp, list / grid toggles 44 dp) →
  fixed in `StitchSegmented`, `PdfNovaViewToggle`, the Tools switch; tap-target + label checks added for Home / Files /
  Tools / Settings in light and dark. Contrast on the colour tokens (`design_tokens_contrast_test`, 12 accents × 2
  themes): light `textTertiary` 3.9:1 → ≥ 4.77:1; the dark accent "strong" red used as text 2.6–4:1 → new `brandInk`
  (277 foreground uses; fills unchanged; light mode looks the same). TalkBack walk-through on the phone: not done.

## 4. Flaky tests and the gate

- The 3 load flakes (and 18 more files with the same pattern) waited a fixed number of short real-time rounds; under
  full-suite load real I/O needs longer → one shared `pumpUntil` (30 s real-time deadline) in `screen_harness.dart`.
  `conversion_ui_stall`: wall-clock gap measured on a loaded host → best of 3 runs (a code freeze is in every run).
  The first gate run then caught one more of the same kind (round 2 "Saved successfully": a fixed 25-round wait
  before expecting the result of a real save) → a deadline wait for the expected widget before every such
  expectation (35 sites in 10 files; the original settle rounds kept after it).
- **Gate result 2026-11-18 (host, `RUNS=3`): PASS** — analyze clean; full suite 3 runs in a row, each 1,406 passed /
  66 skipped (known quality goals) / **0 failed** (13–14 min each); fuzz corpus 4 / 4. (The first `RUNS=3` attempt had
  one load flake in run 2, fixed as above; that is why it was run again.)
- **Gate with `DEVICE=9dabaeae` (phone part): runs end to end and FAILS, as it must while the targets are unmet** —
  APK 89 MB (budget 95: pass); cold start median 940 ms (budget 700: fail; this late session the phone had run
  tests for ~10 h and the app had just been reinstalled: first launches 1.1–1.8 s); phone budgets: fail (that run also
  scrolled slower than every earlier one: 315 pages in 160 flings, 121 dropped frames — a hot phone; the comparable
  numbers are §1's). Two gate bugs found and fixed on the way: the suite's `RUNS` was read by the cold-start script
  (0 launches), and plain `flutter drive` could not confirm HyperOS's install dialog (now `tool/perf/drive.sh`).
- **Gate result 2026-11-20 (host, `RUNS=3`, quiet PC, merged master): PASS** — 3 × 1,435 passed / 66 skipped / 0 failed;
  wall-clock budgets (tag `perf`) run alone afterwards 7 / 7 (they were noise inside the parallel suite); fuzz pass.
- `tool/release_gate.sh`: analyze, full suite × RUNS (0 failures), `perf`-tagged timing budgets alone, fuzz corpus; with `DEVICE=<serial>` also a release
  APK (size budget), cold start (budget 700 ms) and the phone budgets (0 dropped frames, peak PSS < 250 MB) — it fails
  today on those three budgets, by design, until they are met. Helpers: `tool/perf/install_apk.sh` (HyperOS install
  dialog), `cold_start.sh`, `drive.sh`.

Memory note: the in-process figure used during the round (`/proc/self/smaps_rollup`) leaves GPU memory out and
disagreed with `dumpsys meminfo`; the table uses `dumpsys`. The native JPEG encoder first raised the OCR peak (Java heap
10 → 103 MB: each page's 35 MB copy collected late) → a collection right after each page (Java peak 57 MB) brought it
back to the baseline's level.

## 5. Targets not met — numbers and reasons

- **Cold start 800 ms (target 700).** Measured split (after): process start → Dart `main()` ≈ 385 ms (zygote, content
  providers of Firebase / ML Kit / Mobile Ads / androidx-startup, Flutter engine + AOT snapshot); `main()` → first
  frame ≈ 195 ms (settings + credits from the database, Firebase + App Check init); first frame → displayed ≈ 130 ms.
  Done: PDFium no longer awaited (−170 ms of main-isolate wait), the screens mount under the intro one frame later
  (first frame raster 215 → 130 ms). Next levers, each needing a decision: (1) Firebase / App Check init after the
  first frame — the auth state and the Pro entitlement read Firebase readiness once at start, so it needs a readiness
  gate first (else a Pro user could briefly be treated as Free); (2) the Mobile Ads SDK's init content provider runs
  before any app code — removing / deferring it is an **ads change: owner's OK required**; (3) settings mirrored in a
  file so the first frame doesn't wait for the database.
  **Tried 2026-11-19 (owner: "do whatever u think is best"): Firebase / App Check after the first frame** (account state
  rebuilt when Firebase becomes ready, the Pro check before consent / ads waiting for it). Measured on the Redmi, release
  QA build: 883 → 878 ms median (10–15 launches) — no gain: once Firebase is off the path the first frame waits on the
  database (settings + credits ≈ 195 ms, first frame ≈ 205 ms after `main()`), and Firebase itself then finishes later
  (≈ 480–590 ms) competing with the first frame. Reverted (no code kept). The Mobile Ads init provider was not removed:
  unsupported by Google, a revenue risk for a few tens of ms. What is left between 878 and 700 ms is mostly before Dart
  starts (≈ 385 ms) and the database open; Play vitals flags a cold start only above 5 s.
- **Dropped frames 30–80 (target 0).** What remained after the fixes is page images arriving (PDFium render → texture
  upload) during fast flings; 0 would need pdfrx changes (dependency) or pre-rendering further ahead (memory).
- **Memory ~555 MB while scrolling 500 pages (target 250 MB).** dumpsys split: Dart VM heap ~165 MB, native heap
  86–114 MB (PDFium document + page bitmaps), graphics 115–133 MB, code 84–107 MB. Even idle the release app is at
  200 MB PSS (323 MB RSS). 250 MB would need a different viewer architecture (pages not all kept by PDFium, smaller
  GPU caches); not a quality-pass change.

## 6. Not done / owner decisions

- The QA app on the Redmi was uninstalled once by `flutter drive` (signing-key switch) and reinstalled (current QA
  build): its local test data is gone. The phone's rotation lock is back to auto.

- Android vitals ≥ 99.9 % crash-free: needs the next release's users (today 0 crashes / 0 ANRs on ~3 devices).
- No Play upload, dependency upgrade, ads or billing change was made (owner rule).
- TalkBack walk-through and the hands-on abuse scenarios on the phone (disk full, permissions, airplane mode during a
  Drive download) — covered in code and tests, not by hand.
