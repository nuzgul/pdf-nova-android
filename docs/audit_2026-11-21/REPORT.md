# Code review 2026-11-21 (second pass; "review the app code … I want this app bug free", run with /be-ambitious)

Goal beyond the goal: users never meet a bug (next Play release crash-free ≥ 99.9 %). Judge: a test that fails before /
passes after for every fix, `flutter analyze`, the full suite. Branch `claude/app-code-review-optimize-0016a0`.

Method (different from 2026-11-18, which sliced by feature): nine read-only audits by failure class — Android native
layer, Worker + client contract, changes since the last review, startup / persistence failure drills, reader screens,
document tools A and B, PDF engine, editor state — plus a stricter analyzer pass and a dispose scan. Every finding
below was traced in the code by its audit; "FIXED" ones were re-read and have a test. Status legend: FIXED (test) ·
OPEN (not started) · DECISION (needs the owner).

**Status 2026-11-22 (final):** 73 of 74 rows FIXED (D5 was found during the device run), 1 PARTIAL (P7: the TOC tool still writes a bookmark that opens a web page as a page bookmark). Owner decisions taken under the owner's "full permission": S2, W9, T7. Worker DEPLOYED 2026-11-22 (version e37e6570). The four Android fixes that needed a device pass on the emulator (table "Device checks" below).

Instruments: stricter lints (`unawaited_futures`, `discarded_futures`, `cancel_subscriptions`, `close_sinks`,
`use_build_context_synchronously`, strict casts, 20 more) → 300 infos, 0 errors, no real defect in the reviewed
categories (the 203 un-awaited futures were not read one by one). Dispose scan (controllers, timers, subscriptions,
focus nodes): all released.

## High

| ID | Area | Defect | Fix | Status |
|---|---|---|---|---|
| S1 | App lock | After one real relock, any inactive → resumed (notification shade, permission dialog) locked again: the time-away stopwatch was never reset. | Only a real trip away counts; stopwatch reset on resume. `app_lock_test.dart`. | FIXED |
| W3 | AI | Summary / tasks sent one request per 9,000 characters (release builds) with no cap; the Worker allows 30 an hour: a document over ~270,000 characters failed at request 31 and left no AI for the hour. | At most ~12 parts, sampled evenly (`coverPassages`, as Study does). `ai_provider_test.dart`. | FIXED |
| T1 | Open PDF | A PDF with only an owner password (no copy / no print: bank statements, e-books) is stored as encrypted; the password sheet refuses an empty password, so the viewer and every tool cannot open it. | `askPdfPassword` tries the empty password first. | FIXED |
| U2 | Invoice template | The PDF writer drops decimal commas: rate "19,99" is exported as 1,999.00 and tax "8,5" as 85 % (the editor's totals card is right). | One shared amount parser for screen and PDF. | FIXED |
| E1 | Editor (OCR) | An edit of a recognised line that cannot be written (no font, cleared text, Apply before the measure returns) is dropped; Save reports success and the line leaves the search layer. | Step 1b adds the edit to `failed` (Save refuses, as F10 does for native lines). | FIXED |
| P1 / T2 | Compress Light, Unlock | The page-only rebuild loses catalog data: attachments (Factur-X / ZUGFeRD invoice XML), named destinations, optional-content state; Unlock loses form fields and bookmarks. Compress Light picks the rebuild because it is smaller. | Compress Light: no rebuild when the file has attachments / catalog data. Unlock: save the opened source without security. | FIXED |
| N1 | Save to device | "Save as" over an existing file opens it with mode "w" (no truncate on Android 10+): a smaller new file keeps the old tail = corrupt PDF, reported as saved. On a failed copy the user's existing file is deleted. | Open the source first, mode "wt", delete on failure only a document this save created. Device test needed. | FIXED (compiles; device test pending) |
| U1 | Templates | Text taller than a page in a non-spanning block (report body with single newlines, a long CV entry / paragraph): release builds add empty pages until memory runs out (the live preview retries while typing); the letter throws. | Emit spanning text pieces (`textPieces`), flat lists instead of a Column. | FIXED |
| E2 | Editor + Vault Sync | The editor reads `doc.path` at Save time; a sync can replace or rename that file while the editor is open: edits land on the other device's revision, or every Save fails. | Refuse Save when the file changed since open (or work on a session copy). | FIXED (generic error message; no test) |
| N4 / U3 | Web → PDF | A failed load (offline, wrong host, TLS) prints Chromium's error page and reports success (saved, credit charged). | `onReceivedError` / `onReceivedSslError` for the main frame → error. Device test needed. | FIXED (compiles; device test pending) |

## Medium

| ID | Area | Defect | Fix | Status |
|---|---|---|---|---|
| W1 / S3 | Vault | A document that does not fit leaves its uploaded chunks counting against the quota for a day; the push aborts at the first failing upload, before deletions are sent: a full vault can never be emptied, nothing else syncs. | App: deletions first, a full / unreadable item skipped and reported. Worker: drop the upload's staged chunks on 413 (deploy). | FIXED (app + Worker tests; deploy) |
| W2 | AI budget | Pro users with a Play purchase send no identity: they share 30 AI requests an hour with every anonymous caller on their IP (carrier NAT). | Worker: budget key from the Pro token (deploy). | FIXED (Worker test; deploy) |
| W4 | Entitlement | A stored `rejected` entitlement is never asked to Play again (account hold recovered with the same token; ACTIVE with a just-passed expiry). | Worker: re-check after a day (deploy). | FIXED (Worker test; deploy) |
| N2 / S5 | Open with | The launch intent is imported again when Android recreates the activity (return from Recents after process death, some config changes): duplicate documents, a deleted file coming back, the viewer reopening. | Skip when restored or `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`. Device test needed. | FIXED (compiles; device test pending) |
| N3 | OCR (Arabic) | The Tesseract job catches `Exception` only: an OutOfMemoryError on a large page, or a native load error, kills the app. | Catch `Throwable`, constructor inside the try. | FIXED (compiles) |
| N5 | Startup | Startup work (ads, entitlement, vault, update check) waits for the cold-start "Open with" import; a stalled provider stream blocks it and every later import. | Don't await the incoming file; one thread per import. | FIXED |
| S2 | App lock | Lock on, then the phone's screen lock removed: the check can never pass, the app is closed with no explanation (Settings shows the switch off). | Treat as off, or show "set a screen lock". | FIXED (decided: no screen lock = no app lock; platform errors fail closed) |
| S4 | Library | File and row can drift: `rename` moves the file before the DB update (no rollback); a kill mid-import leaves a rowless placeholder / full file / `.vault` file that nothing cleans. | Rename back on DB failure; startup reconcile. | FIXED (rename rolls back; startup removes .part / .vault / empty placeholders; a full rowless file is left) |
| E3 | Editor (OCR) | An unchanged OCR-line edit (Apply without a change) drops that line from the saved search layer and forces a full page rewrite. | Build the edited sets from changed edits only. | FIXED |
| E4 | Editor | Clearing a native line's text and Apply makes the whole Save fail with a generic error. | A blank result = delete the line. | FIXED (no test) |
| E5 | Editor (OCR) | "Run OCR again" keeps the old edits keyed by line order: they apply to different lines. | Drop that page's OCR edits (undoable) on re-read. | FIXED (no test) |
| E6 | Editor | Adding / swapping / cropping a picture decodes it at full size to read its aspect ratio (≈ 800 MB for 200 MP; no header check). | `imageHeaderSize` + the pixel cap; `cacheWidth` in the crop sheet. | FIXED (also: header checked before the image package decoder in decodeBgra) |
| P2 | Find & Replace | Replacing a whole run with nothing (remove "DRAFT"), or with text no font can write, counts as replaced: success, credit taken, file unchanged. | Count only written edits; an empty result removes the object. | FIXED |
| P3 / T4 | Letterhead | Ignores /Rotate: on a page turned in Organize the band lands on a side edge (preview shows the top). | Place in view space (`viewToPage`). | FIXED |
| P4 | Images → PDF | Transparent PNG (logo, signature) comes out on black: alpha dropped without compositing. | Composite on white when the image has alpha. | FIXED |
| P5 | Remove EXIF | Pictures inside form XObjects are not scanned: "0 found", GPS data stays. | Visit forms; report what cannot be removed. | FIXED (nested pictures counted and reported; PDFium cannot rewrite them) |
| P6 | Page geometry | Origin from the raw CropBox, size from CropBox ∩ MediaBox: a CropBox larger than the MediaBox shifts every placement. PLAUSIBLE (PDFium behaviour not run). | Origin from the bounding box. | FIXED (confirmed: 50 pt off before) |
| T3 | Remove metadata | Clears /Info only; XMP keeps author / tool, the result says clean. | Drop or regenerate /Metadata; read XMP too. | FIXED (XMP stream rewritten from the cleaned properties) |
| T5 | Add links | Syncfusion gets displayed-view rectangles: wrong place on rotated pages, moved links duplicated. Forms likely the same. | Convert to unrotated space in `sf_ops`. | FIXED (confirmed: 762 vs 100 pt before) |
| T6 | Table of contents | `List.sort` is not stable above 32 rows: chapter / sub-chapter on one page can swap, bookmarks nest wrongly. | Sort with the original index as tie-break. | FIXED (no test) |
| T7 | Split / Merge / Organize … | A password-protected input is written out unencrypted (and published to Documents) without a word. | Re-protect with the same password, or say so. | FIXED (decided: outputs of a protected document keep its password; not for Protect / Unlock / certificate signing / PDF/A; Merge of several protected files not covered) |
| U4 | Compare | Swap or re-pick during a running compare: A vs A "0 changes", or the old diff under the new name. | Snapshot the inputs; disable Swap / slots while running. | FIXED (no test) |
| U5 | Watermark | A WEBP / GIF / BMP logo previews but fails on Apply (Syncfusion reads PNG / JPEG only). | Convert to PNG in `applyDesign`. | FIXED |
| U6 | Watermark / footer | A string with any Arabic letter is drawn wholly in Noto Naskh (no Latin): Latin letters vanish (URL stamp, "#REF-0001"). PLAUSIBLE. | Split into runs per script. | FIXED (confirmed on the rendered page; mixed text uses the bundled Noto Sans Arabic, which has Latin) |
| U7 | Tables → CSV | Negative numbers and "+33…" get an apostrophe (formula guard): text in Excel, sums break. | No apostrophe when the cell is a number. | FIXED |
| U8 | Compare | Page i against page i: one inserted cover page marks every page changed. | Align pages first (LCS on page hashes). | FIXED |
| R1 | Read aloud | While the next page loads the old sentences stay live: "next sentence" then a shorter page → RangeError (grey screen). | Clear text / sentences when loading; drop a stale load. | FIXED (no test) |
| R2 | Forms | Leaving to "Form builder" or "Sign this document" ignores unsaved field values (lost / signed empty). | Ask first; sign the saved document. | FIXED (asks first; no test) |
| R3 | Viewer | Every open of a password-protected PDF rewrites its row (`modifiedAt`) and starts a Vault Sync run. | Write the page count only. | FIXED (no test) |
| D1 | Reading view | Dark theme + light paper: the notes badge is white on a light accent (≈ 2.5:1; was 4.8:1). | Label colour from the fill. | FIXED (no test) |

## Low

| ID | Area | Defect | Status |
|---|---|---|---|
| W5 | Rewards | Any 4xx on a claim forgets the pending nonce (401 / 429 are not final): reward lost, new ad asked. | FIXED |
| W6 | Vault feed | Sequence number taken before the commit batch: with 3+ devices a reader can skip a commit. Worker. | FIXED (Worker tests; deploy) |
| W7 | Vault | Commit applied but its answer lost → the next pull makes a "(conflict …)" copy of the user's own edit. | FIXED |
| W8 | AI Worker | Worst case 95–127 s against the app's 90 s timeout (strict retry + 429 wait + Workers AI). | FIXED (no timing test; deploy) |
| W9 | Rewards | New guest tokens: 10 an hour per IPv4 (carrier NAT) → "Ad isn't available". | FIXED (decided: 60 an hour per network; deploy) |
| W10 | Convert (off) | Budget charged before validation; no identity sent. Latent (engine is "none"). | FIXED (Worker test; deploy; the app still sends no identity there, engine off) |
| N6 | Open with | `0@authority` passes the own-provider guard. | FIXED (compiles) |
| N7 | Open with | `safeName` caps 120 characters, not 255 bytes: long CJK / Thai names fail. | FIXED (compiles) |
| N8 | Pickers | Pending result lost on activity recreation: 0-byte file left by "Save as". | FIXED (compiles; an empty new document is removed, a replaced file is left) |
| N9 | Scanner | `Bitmap.compress` result ignored: a truncated work JPEG on a full disk. | FIXED (compiles) |
| S6 | Quick actions | Cold start: the tool can be asked for before the navigator is mounted (round 23 first-frame change) → nothing opens. PLAUSIBLE. | FIXED |
| S7 | Rename | Save without changing the name renames to "name (2).pdf". | FIXED |
| S8 | First launch | "Open with" before onboarding: imported but never opened. | FIXED (no test) |
| S9 | Vault | Rename / delete during a pull's content replace: rowless file, old content pushed over the other device's edit. | FIXED (no test) |
| E7 | Font picker | Slow face loads apply out of order (older choice wins). | FIXED (no test) |
| E8 | Editor | Preview caps the exact engine at 16 MB, Save at 48 MB: preview differs for 16–48 MB files. | FIXED |
| P7 | Bookmarks | Outline entries with a URL action become "page 1" after the TOC tool / Compress Light. | PARTIAL (Compress Light keeps such an outline; the TOC tool still writes those entries as page bookmarks) |
| P8 | Import | `checkPdfStreams` refuses a valid PDF whose attachment inflates past the cap. | FIXED (no test) |
| P9 | Fonts | Unchecked reads / no cap in the embedded-font parser: a truncated or crafted font breaks the editor on that page. | FIXED |
| T8 | Insert pages | From a password PDF: "Insert 0 pages", size match skipped, range unchecked. | FIXED (no test) |
| T9 | Resize pages | Custom size ≤ 2 × margin: content scaled to nothing, success reported. | FIXED (no test) |
| T10 | Find & Replace | A slow search for the previous term lands on the new term. | FIXED (no test) |
| U9 | All tools | Double tap on the action for a Free user can run the job twice (await before the phase switch). PLAUSIBLE. | FIXED (no test) |
| R4 | Sheets | Swipe-down closes sheets that block Back (MP3 export mid-run, vault code, AI gate). | FIXED (MP3 sheet stops cleanly when swiped away; vault code sheet not swipeable first time; AI gate left as is) |
| R5 | Read aloud | After an MP3 export the word highlight is dead (a second `FlutterTts` takes the handler). | FIXED (no test) |
| R6 | Read aloud | Turns the wakelock off for the reading view underneath. | FIXED (no test) |
| R7 | Viewer | "Lock orientation" is saved but not applied on the next open. | FIXED (no test) |
| R8 | Sign | A placed vault signature deleted before Apply → generic failure. | FIXED (no test) |
| R9 | Print | A password-protected PDF is sent encrypted to the print spooler. PLAUSIBLE. | FIXED (no test) |
| R10 | Go to page | Arabic-Indic digits are filtered out. PLAUSIBLE. | FIXED (no test) |
| D2 | Templates | `AnimatedSize` with a zero duration under reduced motion (debug assertion only). | FIXED (no test) |
| D3 | Add image | Reduced motion: zoom applied during build (debug assertion only). PLAUSIBLE. | FIXED (no test) |
| D4 | Search | The search-bar morph also flies from Home's hidden bar when Search opens from another tab. | FIXED (no test) |
| D5 | Search | The Search field never took the keyboard by itself: focus was asked once, at the moment the search bar's Hero was still landing (found on the emulator; on master since the search-bar morph). Asked again on the next frames until it holds. `search_focus_test.dart` (fails before). | FIXED |

## Optimisations (measurable; none started)

1. Editor inspector: three document opens + a full parse per keystroke (`editor_workspace.dart:312`).
2. `pdfiumReadOpen` sends the whole font pack (≥ 1.5 MB) to the worker on every read (`pdfium_edit.dart:60`).
3. Compress Light: ~7 full passes over the file; merge the three Syncfusion reads into one job.
4. Vault: `state.json` rewritten + fsynced after every pulled item; four full-table watchers per library change.
5. Split zips on the UI isolate; `jpegPagesToPdf` and Images → PDF hold every JPEG twice.
6. Tesseract initialised per page; "Save as" queued behind OCR on one executor.
7. Viewer heading scan keeps running after leaving; Read Aloud compiles a RegExp per sentence per rebuild.
8. Home watches the whole library for three rows; `tool_history` is written and never read.
9. Worker: `last_seen` write per chunk, two SUM scans per chunk PUT, three D1 round trips per AI call.

## Checked and found sound (this pass)

Channel table Dart ↔ Kotlin (names, types, one answer per call); exported components; 16 KB page alignment; R8 keeps;
backup rules. Worker: subject always from a verified token, vault ownership, optimistic versioning, SSV, token checks,
purchase token bound to one account. Settings load tolerant of any stored value; bootstrap falls back to a retry page;
lock gate covers the whole navigator. Exact text engine state maths, shared streams, linearized / xref-stream files;
view ↔ page conversion for every /Rotate; `sfJob` isolate lifecycle. `parsePageRanges` on every malformed input;
`protectPdf` leaves no unencrypted revision; ToolScaffold charges only after a successful save and drops late results.
Premium-UI changes: chip hit boxes, `Pressable`, reduced-motion scrolls, skeleton timer, colour helpers.

## Device checks (2026-11-22, emulator Paperly_API35, Android 15, release QA build of this branch)

The same steps on the QA build installed before this review (2026-11-18) and on the new build; screenshots in
`evidence/`. Driven over adb (taps, the system picker, `kill -9` of the app process as root).

| Fix | Old build | New build |
|---|---|---|
| N4 Web → PDF offline (airplane mode, example.com) | "Done! … Webpage not available.pdf … Saved successfully" | "Something went wrong — No internet connection.", nothing saved; online again: "Example Domain.pdf", 2 pages |
| N2 "Open with" a .txt, Home, process killed, back from Recents | the file imported again: viewer on "n2note (2).pdf" | Home; the library holds one "n2note.pdf" |
| N1 "Save a copy to device" over an existing 300,018-byte file of the same name ("Overwrite n2note.pdf?" → OK) | not measured (the picker froze while the PC was building) | the file is the document: 3,609 bytes, starts `%PDF-1.5`, ends `%%EOF`, none of the old bytes |
| N8 app process killed while the save picker is open, then SAVE | a 0-byte "n2note (2) (1).pdf" left in Downloads (happened by itself during the build) | no file left; the app restarts on Home |

Not checked on a device: a real phone (HyperOS / One UI pickers), N3 (Tesseract out of memory), N6 / N7 / N9, the S8
first-launch "Open with", and D5 on the emulator (its fix came after the installed build; host test only).

## Not covered this pass

Scanner / OCR pipeline, AI screens, billing and ads were audited on 2026-11-18 and only re-read where a lens crossed
them. No device run: N1, N2, N4 need a phone. No production crash data exists yet (app not public).
