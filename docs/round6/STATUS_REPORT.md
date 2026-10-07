# Round 6 — what it contained, what was done, what failed or was skipped (2026-10-07)

Compiled from the four workers' progress logs and status files, then checked against the repo by an independent
reviewer, which found 24 contradictions and 19 missed items (listed below and corrected here). Evidence per tool:
`docs/TOOL_STATUS.md`. 17-point summary: `REPORT.md`.

## What round 6 was (spec: `SPEC.md`, 27 items)
Finish every earlier request, then QA and performance: the account system, cloud drives (Google Drive, Dropbox,
OneDrive/SharePoint), Vault Sync, a full end-to-end tool audit, Edit PDF retest, scanner/OCR/conversion/AI retests,
100+ page PDFs, profiling and optimisation, temp files, app size, no silent failures, a security audit, format/analyze/test,
and QA on a physical phone. Four workers did the work: tools, accounts, scan_ocr_ai and perf.

## Done
| Area | Done (with tests) |
|---|---|
| Tools | Every tool tested end to end on the host (real file → action → save → reopen → verify): organize 10, optimize 10, design 9, security 8, create/convert 26, forms/links 6, editor 8 tests. Emulator: engine_test 13/13, tools_device 4/4. Multi-select in the editor added. Tool runs can always be cancelled, and a stuck run stops with a message (4 tests). |
| Tools: 14 bugs fixed | Merge/split/organize copied shared fonts per page (639 KB → 43 KB); Compress Light came out bigger; Text→PDF stopped at 20 pages; watermark/page numbers sideways on rotated pages; wrong password = endless retry in tools; AES-256 used deprecated revision 5; extracted images lost transparency; Flatten left pen strokes; re-editing PDF NOVA output lost font names; PDF→Word page size after landscape pages; Remove metadata kept the old author in the file; XLSX→PDF column widths; and others in `tools_progress.md`. |
| Accounts | Create account, sign in/out, wrong password, reset password, edit name, change password, session restore after restart, delete account (server rows + Firebase user) — all passed on the emulator against the Firebase Auth emulator + a local Worker (device run 4). Cloud-drive states, Dropbox full UI flow (fake server), Drive/OneDrive/SharePoint clients (fake servers), Vault Sync bound to the account, Cloud Processing ⇔ Offline Mode rule. 8 bugs fixed. |
| Scanner / OCR / AI | Host: scanner benchmark 12/12 (10 scenes + real photo) + new A4 gate, 4-page batch test. Emulator: white-on-black scene and 4-page batch (3 defects fixed), OCR in 6 languages: word recall 94–100 %, search/copy/select work in the searchable PDF. OCR results and AI document index reused. AI: all 9 live tests passed against the deployed Worker with page references. 11 bugs fixed. |
| Performance | 17 fixes: rebuild storms (18,430 → 0, 930 → 2, 71,898 → 49,436), headings scan blocking page turns (849 → 54 ms), background shapes redrawn 20×/s → 0, Reading Mode hidden renders, top-bar blur, scanner UI-thread work 4.4 → 0.5 ms, thumbnails stuck on the placeholder, 3 temp-file leaks. 150-page PDF test on the emulator passes. |
| Final checks | `flutter analyze` clean; full `flutter test` 700 passed / 24 skipped / 0 failed before the 10-07 patches, and 701 passed / 24 skipped / 1 failed after them (cloud_flow_test could not delete its temp folder on Windows while a thumbnail render held a file: cleanup made best-effort, test green again); QA APK with Firebase built. |

## Failed (found and still open, or failed runs)
- **Live Worker runs old code.** `wrangler deploy` of the round-6 Worker was refused (needs the owner's OK). The remote D1 already has the new account tables, but the live code is the old device-token vault. The account server routes (Pro status, delete-account server part, account-bound Vault Sync) don't work until deployed.
- **App size:** no real reduction. The duplicate splash images were already stored once in the release APK (−7 KB). Font trimming: see "Point 4" below.
- **Fixed today (were open):** the viewer's password sheet still retried a wrong password forever (endless spinner on Android) → fixed with a regression test; the dev AI key could survive in profile builds → now debug-only; the 5 px overflow of the file thumbnail in the document menu → fixed.
- **Still open, small:** pdfrx reads PDF permission bits wrongly (not used by the app, not reported upstream). Ink annotations made by other apps stay annotations after Flatten (still visible, nothing lost). Tasks & Deadlines once returned 3 near-duplicate tasks from one sentence (not rechecked).
- **Failed runs later fixed or superseded:** accounts device runs 2–3 (dispose bug / VM flake → run 4 passed); perf device script runs 1–2 (emulator lock timeout); the first 150-page device run failed on the test itself (fixed, then passed); the first item-6 widget run hit 23 native-asset contention failures (clean rerun 60/60).

## Skipped / not done
- **Physical phone QA (item 26):** nothing has run on a real phone; every number is host or x86_64 emulator.
- **Real providers:** nothing ran against real Google / Microsoft / Dropbox / Play servers. Firebase now exists (2026-10-07) but sign-in has not been tried on a device yet.
- **Microsoft sign-in, Apple sign-in** (Apple deliberately not offered on Android).
- **Scanner on the emulator:** only 2 of the scenes (the rest host-only). The OCR/scanner device runs predate the late fixes of 10-03 (those are host-tested only).
- **Performance on device:** no "before" run, no cold-start number, no `--analyze-size` build, no screenshot diff for the removed top-bar blur. The bottom dock's blur was not profiled.
- **Tools not re-run:** Web → PDF (needs internet), scanner camera modes (ID, receipt, book, duplex, high-speed), Insert pages from the scanner, PDF/A with a veraPDF validator, the JPG/PNG export options gray/ZIP. Read Aloud, Reader and offline Translate have no round-6 evidence row.
- **AI Study:** 3 of 15 modes exercised live. The OCR inside AI document loading has no stall watchdog of its own.
- **Requests not applied:** full rewrite on page-design exports (a 150-page export grows 3.8 → 5.1 MB); Android backup `device_*` excludes; no Cloudflare rate limit / Firebase App Check yet.
- `dart format .` on the whole repo: deliberately not done (project rule: it reflows existing files); touched files only.

## Point 4 (font trimming) — not applied, on purpose
- **Inter Regular/Bold:** can't be trimmed. Besides being the UI font, they are embedded in exported PDFs (Add Text, watermark, page numbers, headers/footers, templates) as the fallback for Greek, Cyrillic and Vietnamese. Trimming would silently drop that text from exports.
- **Inter Medium/SemiBold** (UI only): a safe trim saves only ~90 KB in the APK.
- **Lato (header/footer):** −0.5 MB possible, but Lato's licence (OFL with Reserved Font Name "Lato") forbids shipping a modified (trimmed) file under the name Lato. It would have to be renamed, which is why it was kept unmodified. Also found: the bundled `assets/fonts/nova/Lato-Italic/BoldItalic` are already trimmed and still named Lato, a licence issue to fix before Play (rename them or ship the unmodified files).
- **Estimate:** the earlier "~1 MB" estimate was wrong on both counts.

## Corrections to earlier statements
- `docs/TOOL_STATUS.md` has 120 data rows (65 ✅, 19 🟡, 17 ☁, 19 UI "pass", none 🔴), not 125.
- **APK size:** 91,056,525 bytes = 91.06 MB = 86.8 MiB (same file, two units).
- **Wrong password fixed:** that is now true everywhere (the viewer sheet was still affected until today).
- **Scanner logs:** all are gated to debug builds (a "3 un-gated logs" note was wrong).
- **OCR cache location:** `ocr_service.dart` (`OcrPageCache`), not `ocr_cache.dart`.
- **Vault limit:** 5 GB is the whole D1 free plan, shared by all users, not a per-user limit.
- **Missing evidence files:** some raw evidence (Office visual QA report, OCR JSON runs, device screenshots) lived only in the old session scratchpad and is not in the repo.
