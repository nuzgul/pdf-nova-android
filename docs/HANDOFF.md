# PDF NOVA — handoff (current state; principal changes only)

Updated: 2026-11-21. Code on GitHub since 2026-10-22: PRIVATE repo `nuzgul/pdf-nova-android` (remote `origin`,
branch `master`; push after each merge). Rule (CLAUDE.md "Docs"): this file keeps architecture, features, status, blockers, exact external
configuration and test/build status — no micro UI changes. History: `docs/HISTORY.md` (timeline), round folders
`docs/roundN/` (requests, specs, logs, reports), every owner request `docs/history/owner-requests.md`, engineering
gotchas `docs/history/engineering-notes.md`, the full previous handoff `docs/history/handoff_until_2026-10-11.md`.

**App icon redesign 2026-11-23 (owner: "dont like icon so small and white bg , redesign it but keep the icon , upload to google , u have full permission").** Same red sheets mark, now on a dark navy tile (#2A344C → #0B0F19, the app's dark canvas) with a soft crimson glow and a drop shadow; mark much larger (Play icon 86 % of the tile, was 70 %; adaptive foreground reaches the 34 dp radius, was 33.5). Source: `tool/branding/make_logo.py` (`tile`, `shadowed`); launcher icons regenerated with `dart run flutter_launcher_icons`. **Store icon uploaded and committed** on all 7 listings with the new `tool/play/upload_icon.py` (dry run without `--commit`; retries the first token call, whose TLS handshake now and then dies with an SSL EOF). The launcher icon on phones changes only with the next Play build (1.0.0 (15) still has the white one).

**1.0.0 (15) UPLOADED 2026-11-22 (owner: "update the play console app with latest changes from this session and last 2 others"): internal + alpha (closed) = versionCode 15** (read back with `console_snapshot.py`; alpha goes through Google's review; production empty). Contents vs 14: round 23 (OCR speed, hostile files, accessibility), premium motion / UI, both code reviews (2026-11-18: 32 fixes; 2026-11-21: 73 of 74), round 24 (pictures in Edit Text, splice save, exact moves). Built from master b74ebb6 + version bump; AAB `dist/PDF-NOVA-1.0.0-15-prod.aab` (main checkout, 77.4 MB, arm64), symbols `dist/symbols/15/`, notes `docs/play/release_notes/1.0.0-15.json` (7 store languages), upload cert SHA-1 56:50:E2…55:BF and versionCode 15 checked. Before it: release gate PASS (`RUNS=1 tool/release_gate.sh`): analyze clean, suite 1,496 passed / 68 skipped / 0 failed, perf budgets 7/7, fuzz corpus pass. The Worker it talks to is the one deployed the same day (e37e6570). **Not yet seen from Play on a phone**: when Play delivers it (~1.5–2 h), check on the S24 FE — Search opens with the keyboard, a PDF with only copy / print restrictions opens without a password, "Save a copy to device" over an existing file, Edit Text → tap a picture (move / replace).

**Round 24 — splice save (2026-11-22; merged to master and pushed 2026-11-22; report
`docs/round24/REPORT.md`, request `OWNER_REQUEST.md`).** Owner's second "ultimate PDF editing engine" prompt. Diagnosis:
every edit other than a plain retype (delete, move, restyle, Fit / Wrap, a glyph the font lacks, a change across word
objects, new text / pictures / shapes / white-out, scan-line edits) made PDFium regenerate the whole page, losing
kerning, Tc / Tw, clips and CMYK colours on every other line (3,809 px changed outside the edit @144 dpi on the test
invoice); annotations regenerated the page too. Fix: PDFium runs in splice mode (draws only the new / changed objects),
`lib/core/pdf/exact_splice.dart` takes the edited objects' operators out of the page's own content stream and appends
the new drawing as an incremental update (resources reused when identical), PDFium checks the result, any doubt falls
back to the old save (`spliceEnabled`). Annotations no longer regenerate. New: pictures already in the PDF can be moved,
resized, replaced and deleted from Edit Text (`ImageObjectEdit`; image data kept as is when moved). Measured on the
exported file: every scenario (incl. real Word / Excel / PowerPoint exports) 0 px changed outside the edit at 144 and
300 dpi. Follow-up (same day): a line that is only MOVED is exact (its own operators drawn at the new place, kerning
kept, pixel-identical). Limits: new text / substitute faces still embedded whole (~220 KB Inter); a restyled line is
redrawn by PDFium (its own kerning not kept). Tests / build: see "Builds and test status".

**Second code review 2026-11-21/22 (owner: "/be-ambitious review the app code … I want this app bug free", then "u do whatever u recommand, u have full permission"; branch `claude/app-code-review-optimize-0016a0`; report + backlog with a status per finding `docs/audit_2026-11-21/REPORT.md`).** Nine read-only audits by failure class (Android native layer, Worker + client contract, changes since 2026-11-18, startup / persistence failure drills, reader screens, document tools A and B, PDF engine, editor state) plus a stricter analyzer pass (300 infos, no defect): 73 findings (10 High). Fixed (owner 2026-11-22: "why not fix all?"): 72 of the 73 rows, 1 partial (P7, TOC tool and web-link bookmarks), each with a test that fails on the old code where a host test is possible — app lock relocking on every notification-shade pull and locking out a phone without a screen lock (platform errors now fail closed, vault code screen too); AI summary / tasks over the 30-per-hour budget on long documents; owner-password-only PDFs unopenable; invoice decimal comma (19,99 → 1999); OCR-line edits dropped or removed from the search layer; Compress Light dropping attachments / catalog data; template text taller than a page (endless pages in release); editor saving existing-text edits into a file Vault Sync replaced; Android "Save as" over an existing file (corrupt tail, original deleted on failure), Web → PDF printing the WebView error page, restored activity re-importing the launch intent, Tesseract Errors fatal, 255-byte names, `0@authority` guard, scan JPEG write; startup waiting on the incoming file; vault deletions before uploads and a too-big document skipped; reward claims kept on 401 / 429; Find & Replace counting unwritten runs; CSV numbers; transparent images; GIF / BMP / WEBP watermark logos; TOC sort stability; stale Read Aloud / Compare / search results; rename to the same name; badge contrast; reduced-motion AnimatedSize. Worker (78/78): "vault full" drops the refused upload's chunks, Pro-on-device AI budget key, rejected entitlements re-checked daily, 60 guest tokens per network per hour. Decisions taken under the owner's full permission: S2 (no screen lock = the app lock lets the user in), W9 (60). Kotlin compiled with Gradle; **device checks pending** for "Save as" replace, Web → PDF offline, Recents restore after process death. Decisions taken under the owner's full permission: S2, W9, T7 (outputs of a password-protected document keep its password, except Protect / Unlock / certificate signing / PDF/A). Worktree notes: `test_assets` is a junction to the main checkout and `android/gradlew*` + wrapper jar were copied in (all git-ignored; remove the junction before deleting the worktree); `flutter pub get` rewrites `lib/l10n/generated` line endings (`git checkout -- lib/l10n/generated` before committing).
Merged to master and pushed 2026-11-22 in two steps (25179aa, then the remaining fixes); final full suite 1,475 passed / 68 skipped / 0 failed; Worker 78/78. **Worker DEPLOYED 2026-11-22** (owner: "finish evrything urself, u have full permission"): version e37e6570, `npm test` 78/78 first; live `/healthz` 200, `/v1/convert/capabilities` 200, text/plain POST to `/v1/events` 415. It carries every Worker fix of this review (W1, W2, W4, W6, W8, W9, W10); no migration.
Device checks 2026-11-22 on the emulator (Paperly_API35, Android 15; release QA x86_64 build of this branch; old build of 2026-11-18 as the "before"): Web → PDF offline now errors instead of saving the error page (online still converts), no re-import after a kill + Recents, "Save a copy" over a larger existing file leaves exactly the document, no 0-byte file when the app dies while the picker is open — table and screenshots in the report. Found there and fixed: the Search field never took the keyboard by itself (D5, host test). The copies of `config/firebase_qa.json` and `android/key.properties` made for that build were removed from the worktree again.
**On "proceed":** nothing required is left from this review. Optional: the same four checks on a real phone (HyperOS / One UI system pickers differ from the emulator's), P7 (TOC tool and web-link bookmarks), the 9 optimisations listed in the report; full suite before the next Play build.

**Premium UI sessions (2026-11-20/21; all merged to master and pushed, last commit 452ac66; details
`docs/ui-premium/` — AUDIT.md, PLAN.md, PROGRESS.md, AUDIT-expensive-2026-11-20.md, renders and emulator evidence;
superseded entries `docs/history/handoff_premium_ui_2026-11-20.md`).** The global `premium-ui` skill applied to the app
(first real mobile use). The design was already strong, so only measured defects were fixed, each once in the design
system:
- Legibility over content: one `PdfNovaColors.barFill` (98 %, the owner's dock value) for every bar or pill that content
  scrolls under without blur — main dock, viewer dock and page scrubber, reading-view bar, editor pills (page text
  ghosted through 85-95 % glass; now ≤ 5 grey levels).
- Contrast: favourite star 3.19:1 (was 2.15:1); off switches get a 2 px outline edge (1.7 → 4.5:1); solid tags pick a
  readable label (dark AI Copilot badge 1.6 → 11.2:1); reading view uses the user's accent made readable on panels and
  paper (was fixed lavender; red fill no longer used as text); no interface text under 11 px.
- Touch: 48 dp hit boxes on filter chips and switches; the viewer's name + "x / n" block is the Go to page button.
- Feedback and motion: pressed layer = text colour 8 % (visible on dark); press returns to 100 % without overshoot
  (`pressSpring` critically damped, owner 2026-11-21); haptics only on switch flips and real successes (not every tap);
  under reduced motion every programmatic scroll and every movement animation is instant, fades kept (`PMotion.scroll`,
  `PMotion.of`, `PMotion.size`; completed 2026-11-21, merged to master and pushed, 52b2652); delayed list skeleton instead of a spinner flash;
  no red glow on selected chips; document rows show the date (meta on 2 lines).
"Make it expensive" (premium-ui 2.6.0): 20 checks, all pass now; before / after emulator screenshots and clips in
`docs/ui-premium/expensive/` (copy for the owner in `C:\claude\RANDOM\premium-ui-tests\pdfnova-mobile-expensive\`).
Tests: analyze clean; full suite on the expensive branch 1,449 passed / 68 skipped / 5 load-timeout failures that pass
alone (PC at 93-100 % CPU from other sessions); new tests `premium_ui_mobile_test`, `expensive_mode_test`.
Tools: `tool/ui/capture_expensive.sh` / `record_expensive.sh` (same taps and data for before / after on the emulator);
`r5_snap_test` renders the viewer. Gotchas (engineering notes): a worktree lacks the git-ignored `test_assets/` and
signing fixtures (link / copy, then remove the junction before deleting the worktree); `sed -i` rewrote CRLF files to LF.
Not shipped to Play (no release build).
**On "proceed":** (1) real-phone pass (Redmi `9dabaeae` or S24, QA flavor only): "Remove animations" on — switches, Organize rotate, editor zoom jump; haptics on a switch flip and on a
finished export, the press return, the viewer dock over pages, Settings switches, 11 px badges in tool screens; the QA APK
is `dist/PDF-NOVA-1.0.0-qa-arm64-expensive.apk` in the worktree `.claude/worktrees/lucid-euler-e45564` (on 2026-11-20 the
Redmi had no PDF NOVA app installed). (2) That worktree holds copies of git-ignored build files (config/, android
key.properties): delete it with `git worktree remove` once no longer needed. (3) Nothing else is pending from these sessions.

**Code review 2026-11-18 (owner: "/be-ambitious review the app code … I want this app bug free"; branch
`claude/be-ambitious-repo-setup-a26ebf`, merged to master 2026-11-19; report + backlog `docs/audit_2026-11-18/REPORT.md`).** Four
parallel read-only audits; 9 confirmed bugs fixed, each with a test: concurrent same-name imports could delete each
other's file (name now reserved atomically); Play acknowledgement failures were invisible (now checked + retried);
redaction boxes missed the text on pages over 8000 px (one render scale, boxes mapped to the rendered size); AI
assistant kept sending calls / setState after leaving; a failed cloud translation consumed the 2-ad unlock; truncated
Tesseract data broke OCR for good; a font-facts cache leak on the PDFium worker; page text race in the editor; the
certificate index could be wiped. Second pass ("Yes, fix top 3"): an edit no font can write is refused instead of
silently dropped (original never altered, Apply disabled); Extract Images encodes picture by picture (was ~3.5 GB on a
100-page scan); Vault sync quarantines an item it can't apply instead of stopping for good, and the Vault screen shows
how many are skipped (6 languages). Full suite after the second pass: analyze clean, 1358 passed / 66 skipped / 6 load
flakes (all 5 files pass alone). Third pass ("Yes, fix Medium", F13-F20): Compare diff off the UI isolate in bounded
memory; PDF→Image / Extract Images no longer hold + zip everything on the UI isolate; Find & Replace reports the real
count; redaction now finds and verifies annotation / form text (privacy); exact text saves no longer forced onto
PDFium by a viewed OCR page; Save to device streams through a new native `saveAs` (device test pending); a lost
reward-claim answer is replayed by the Worker (**Worker deploy needed**, no migration); scanner camera init race.
F21 (owner OK 2026-11-19): one interstitial per tool action (an OCR ad is never followed by a "Done" ad).
Fifth pass ("Yes, fix Low", F22-F29): Vault pull one write per item; Storage Clean keeps files touched in the last
hour; cloud downloads capped at 512 MiB; DB indexes added in `beforeOpen` (no schema bump); Remove Blank / organizer
robustness; retaken scan photos deleted; inserted photos decoded at target size; EXIF strip keeps transparency;
`renderView` pixel cap. Sixth pass (F30-F32): Free AI calls carry the rewards identity; one AI unlock covers one
action (10-min window); Worker AI calls time out. The review backlog is empty. Merged with master (round 23 +
premium motion; `decodeBgra` keeps round 23's dimension-bomb check) and fast-forwarded to master 2026-11-19, not
pushed. Full suite on the merge: analyze clean, Worker 76/76, app suite 2 OCR load flakes only (`ocr_cache_test`,
`ocr_visual_edit_round16_test`, both pass alone). **Worker DEPLOYED 2026-11-19** (owner OK): version 5cc6d3b0,
/healthz ok. QA APK from master (`dist/PDF-NOVA-1.0.0-qa-arm64-review.apk`, review worktree) on the Redmi Note 13:
**Save to device PASS** (system "Save as" → Downloads, 862 B = the library file, whole PDF); **EXIF-rotated photo
insert PASS** (stored 1200×800 + orientation 6 → embedded 800×1200 upright in the saved PDF, same as the preview). Not
shipped to Play. Device note: on HyperOS a fast `adb input tap` on some cards (Home "Modifier", a file row) did
nothing while list menus and tabs worked; open files through the row's ⋯ menu when driving the phone.
**When the owner says proceed:** push master when the owner asks; nothing else is pending from this review.

**Round 23 — production quality pass (2026-11-18; branch `claude/pdf-nova-production-quality-07b85a`, merged to master + pushed 2026-11-19;
request `docs/round23/OWNER_REQUEST.md`, numbers `docs/round23/BASELINE.md` + `REPORT.md`, resume `PROGRESS.md`).**
Measured on the Redmi Note 13 against the release commit c7830cd (separate checkout `C:\claude\r23-baseline`). Fuzz
corpus `test/fuzz/fuzz_inputs_test.dart` (216 hostile / damaged PDF, Office, image, text files): 26 findings → 0. Fixed
in shared code, each with a regression test: Syncfusion jobs in a killable isolate (`sfJob` / `openSf`: looping page
tree, self-referencing objects; signing off the UI thread), decompression bombs refused at import (`checkPdfStreams`,
capped `ooxmlUnzip`, `decodeImageChecked` / `imageHeaderSize` for every Dart image decode), text → PDF in spanning
parts joined by PDFium (long paragraphs threw; memory per page), truncated cloud downloads (Content-Length), `.part`
leftovers after a kill. Accessibility: 48 dp targets (theme selector, list/grid toggles), contrast tokens (light
`textTertiary` darker; `brandInk` = the accent as text, coral in dark). Speed: OCR page JPEG encoded natively
(`encodeJpegNative`) → OCR 6.2× faster (150 pages 30.5 → 4.9 min); viewer previews at screen resolution, no rebuild on
last-page saves, tighter shadow → dropped frames over 500 pages ~170 → 30–80; cold start 899 → 800 ms (PDFium not
awaited, screens mount under the intro). Not met (honest numbers + reasons in REPORT §5): cold start < 700, 0 dropped
frames, peak memory < 250 MB (~555 MB PSS scrolling 500 pages, 200 MB idle). The 3 load flakes fixed for real (shared
`pumpUntil` with a real-time deadline; best-of-3 stall test). Release gate: `tool/release_gate.sh` (analyze, suite ×
RUNS, fuzz; `DEVICE=` adds APK size, cold start, phone budgets; helpers in `tool/perf/`): host gate PASS 2026-11-18 —
suite 3 runs in a row 1,406 passed / 66 skipped / 0 failed, fuzz 216/216, analyze clean. Post-merge full suite on master (2026-11-19, machine shared with other sessions): 1,439 passed / 66 skipped / 2 failed
→ 5 more load-race tests fixed with deadline waits (tool_done_restart, tool_monetization incl. the review-prompt ad hold,
cloud_processing_mode); `edge_detect_robust` fps budget is wall-clock (101 vs 100 ms only while the CPU was ~75 % busy).
Phone budgets 2026-11-20 (Redmi, master): cold start 796 ms, 500-page scroll 17 dropped frames, save edit 0.97 s, OCR
searchable 29 s, peak PSS 660 MB (REPORT §1; S24 cold start 246 ms). `DEVICE_USER=0` for the S24 (Dual App / Secure Folder).
Release gate PASS 2026-11-20 on a quiet PC (`RUNS=3 tool/release_gate.sh`, master d93e4ec + this change): analyze clean,
suite 3 runs in a row 1,435 passed / 66 skipped / 0 failed, wall-clock budgets alone 7/7, fuzz corpus pass. Timing tests
(UI freeze during conversions, edge-detection fps, AI index / tool search, scanner frame) are tagged `perf`: the gate
runs them alone (`--concurrency=1`) — inside the parallel suite they failed even on an idle PC (304 vs 150 ms).
Cold start follow-up 2026-11-19: Firebase after the first frame measured 883 → 878 ms (no gain, reverted; REPORT §5).
Next: vitals crash-free ≥ 99.9 % after the next release; QA / Play build only on the owner's OK.

**Session summary — premium motion session (2026-11-18 → 2026-11-20, RANDOM workspace).** (1) Premium UI rules learned from two reels and applied (entry below). (2) Hidden bug fixed: go_router 18 made every pushed screen a 0 ms NoTransitionPage (it looks for `material_ui`'s MaterialApp); `_flow` builds MaterialPage, test `page_transitions_test.dart`. (3) Transition jank on the Redmi fixed: the dock's live blur cost ~15 ms raster per moving frame; Android dock now 98 % opaque (iOS keeps blur); back-to-Home 22.7 → ~7.3 ms; tool `integration_test/transitions_test.dart`. (4) Owner chose a 98 % dock fill (94 % let text scrolled under it ghost); checked on the Redmi: ghost 9 → 2 grey levels, invisible. Everything is on master and pushed (last commit b66f872); report `docs/premium_ui/REPORT.md`, phone evidence `docs/premium_ui/evidence/redmi/`. **Nothing required is left.** Optional: M2 pull-to-refresh (needs a signed-in cloud drive) and the Merge-list drag were never run on a phone (HyperOS ignores `input motionevent` drags; Organize drag passed); opening a screen still peaks at ~25 ms raster (p90) on its first frames. Re-measure transitions any time: `tool/perf/drive.sh 9dabaeae <log> integration_test/transitions_test.dart`. Redmi left with the 98 % QA build installed (`dist/PDF-NOVA-1.0.0-qa-arm64-dock-98.apk`, notifications declined), auto-rotate on, "Install via USB" on. Leftover worktree `.claude/worktrees/page-transition-fix` (branch `claude/transition-perf`, merged) can be deleted.

**Premium motion standards (2026-11-18; branch `claude/premium-motion-ui`, worktree
`.claude/worktrees/premium-motion-ui`, merged to master 2026-11-19 with round 23; report `docs/premium_ui/REPORT.md`).** The owner's new global rules
("Premium mobile UI standards" in `~/.claude/CLAUDE.md`, M1–M6 / N1–N3, learned from two reels — analysis in
`C:\claude\RANDOM\reports\premium-mobile-ui-reels\`) applied through the design system: press sink + spring
(`Pressable`, now also the Tools tiles), drawn success mark, 105 % drag lift on all reorderable lists, rolling selection
counts, 35 % pull resistance (cloud browser), 350 ms ease-out card expands, floating capsule dock with one sliding
indicator, Home search bar morphing into the search field. Reduced motion honoured. Tests: analyze clean;
`test/widget/premium_motion_test.dart` 8/8; widget suite 484 / 33 skipped / 3 load flakes (pass alone). QA APK
`dist/PDF-NOVA-1.0.0-qa-arm64-premium-motion.apk` (worktree). Emulator before/after done (evidence `docs/premium_ui/evidence/`). Redmi Note 13 check 2026-11-19 (report "Real phone", evidence `docs/premium_ui/evidence/redmi/`): N1, N2 (167–217 ms), M1, M3, M4 (Organize), M5, M6 and "Remove animations" PASS; M2 not run (needs a signed-in cloud drive). Merge-list drag was not exercised (HyperOS ignores `input motionevent` drags). The Animator 5x setting does not slow Flutter; slow motion was taken from 60 fps recordings. **Page transitions (fixed, merged to master 2026-11-19):** every pushed screen had no transition (go_router 18 looks for `material_ui`'s `MaterialApp`, so all `builder:` routes became `NoTransitionPage`, 0 ms); `_flow` now builds Flutter's `MaterialPage`; test `test/widget/page_transitions_test.dart`; on the Redmi the Help push animates over ~450 ms and the N3 search morph is visible. Transition frame rate fixed 2026-11-20 (branch `claude/transition-perf`): the dock's live blur cost ~15 ms of raster per moving frame; Android now uses a 98 % opaque dock (iOS keeps the blur); back-to-Home frames 22.7 -> ~7.3 ms raster, slow frames ~95 % -> ~10 %. Measuring tool: `integration_test/transitions_test.dart`.
**On "proceed":** premium motion and the page-transition fix are on master; they ship with the next Play build. Dock blur fix merged to master 2026-11-20 (owner: "Merge it"). Left: a new screen's first frames still reach ~25 ms (p90) when it opens.
**1.0.0 (14) UPLOADED 2026-11-13 (owner: "go ahead / do whatever u recommand"): internal + alpha (closed) = versionCode 14** (alpha in
Google review; production empty). Contents vs 13: round 22 exact text edits in Edit Text (entry below), Google Drive
`drive.file` scope by default, no back-to-back OCR ads and no full-screen ad in the first session. AAB
`dist/PDF-NOVA-1.0.0-14-prod.aab` (77.2 MB, arm64, upload cert 56:50:E2…55:BF, versionCode 14 checked), symbols
`dist/symbols/14/`, notes `docs/play/release_notes/1.0.0-14.json`. Before it: analyze clean; full suite 1356 passed /
66 skipped / 3 load flakes (conversion_ui_stall, round2 Vault Sync, round8_gaps #46 — all pass alone); GitHub CI
green on the round 22 push (run 46, read in Chrome). Round 22 was run on the Redmi Note 13 (device test + hands-on,
QA build). **Not yet seen from Play on a phone**: when Play delivers it (~1.5–2 h), check on the S24 FE — Edit Text
says "Exact edit: …" and saves; Drive sign-in asks for file access only; no interstitial in a first session (Free).

**Round 22 — exact native text edits (2026-11-13; branch `claude/pdf-nova-android-editing-93433b`, merged to master +
pushed 2026-11-13 on the owner's "Merge and push"; shipped in 1.0.0 (14); device test
PASS on the Redmi Note 13; request `docs/round22/OWNER_REQUEST.md`, report + numbers + pictures `docs/round22/REPORT.md`).** Owner's
generic "ultimate Android PDF editing engine" prompt: "when I edit one letter, only that letter should visually
change". Root cause found and measured: not the fonts but the save — `FPDFPage_GenerateContent` writes the whole
page's content again (TJ kerning, clips, CMYK, form state lost: one digit changed moved 3,809 pixels elsewhere on the
test invoice, 4,267 on a Word export). New: `lib/core/pdf/exact_text_edit.dart`, the app's own pure-Dart engine (no
new dependency): reads the PDF (xref tables / streams, object streams), finds the Tj / TJ / ' / " operator of the
line, re-encodes only the changed characters in the line's own font (only codes the document already draws, or a
non-embedded / complete font — else refused, nothing substituted), and appends the new content stream as an
incremental update (the replaced stream is blanked unless the file is signed). *locked* (same glyph count, widths
within 0.06 em: nothing else moves) or *flowed* (the rest of that line moves; right / centre alignment kept). Save
(`applyEditsReport` in `edit_items.dart`) runs it first for every plain retype, reads each result back through PDFium
(mismatch → the PDFium engine takes the edit), then applies everything else (moves, deletions, style, Fit / Wrap,
new content, OCR lines, Arabic, encrypted files) with the PDFium engine as before; `EditReport` says per edit how it
was written. The live preview of a retype is the exact engine's bytes drawn by PDFium; the inspector says "Exact
edit: …" before Apply; Edit Text warns on a digitally signed PDF (strings in 6 languages, `tool/l10n/*_r22.json`).
Kill switch for tests: `exactEditsEnabled`. Tests: `test/e2e/exact_edit_fidelity_test.dart` — 149 scenarios through
the editor's Save, original vs export rendered at 144 / 300 dpi, zero tolerance: 144 exact (99 locked, 45 flowed)
with 0 pixels changed outside the edit and 0 of 267 other pages changed; 5 on the PDFium engine on purpose (2
baselines, encrypted, 2 missing glyphs); results read by Syncfusion, poppler and pypdf. Save of one edit: 21 ms
median on the host, 313 ms on 500 pages; file grows ~1 KB. Regression: the 46 test files that touch the edit code, 500 passed / 3 skipped / 0 failed; `flutter analyze` clean. Three
older assertions updated (a retyped word-by-word line now keeps its word objects instead of becoming one object).
QA APK builds: `dist/PDF-NOVA-1.0.0-qa-arm64-r22.apk` (89.5 MB, in this worktree). **Device: PASS on the Redmi Note 13** (Android 15, 6 GB; profile build,
`integration_test/exact_edit_device_test.dart`): six invoice edits pixel-checked on the phone's own PDFium (0 px
outside the edited line), 23–24 ms per save once warm (213 ms the first), one digit on page 75 of 150 pages in
817 ms, peak RSS 330 MB. HyperOS asks for a tap at every USB install: with the owner's OK ("Yes, tap it") the
prompt's "Installer" button was tapped through adb. Through the app's own screens on the Redmi (release QA APK of this branch, driven
over adb): a letter added to a line of the Word sample → the sheet says "Modification exacte : …" → Save → the
saved file pulled from the phone has 0 pixels changed outside the edited line (144 / 300 dpi) and is the original
+ 3,189 bytes; the signed sample shows the signature warning bar (`docs/round22/evidence/phone_*.png`). Limits: `docs/round22/REPORT.md` §8–9 (a page that also
gets new content / a move in the same Save is still rewritten by PDFium; exact only up to 48 MB; no second renderer
on this PC).

**1.0.0 (13) UPLOADED 2026-11-05 (owner: "Yes, build 13"): internal + alpha (closed) = versionCode 13** (alpha in
Google review; production empty). Contents vs 12: the audit fixes below (JSON-only AI/event posts, txt cap, per-import
folders, paywall trial-charge line) + text → PDF bidi fix. AAB `dist/PDF-NOVA-1.0.0-13-prod.aab` (77 MB, arm64, upload
cert 56:50:E2…55:BF, versionCode 13 checked), symbols `dist/symbols/13/`, notes `docs/play/release_notes/1.0.0-13.json`.
Before it: analyze clean, full suite 1206 / 65 skipped / 1 load flake (round9 Sign test, 11/11 alone).
**After build 13 (shipped in build 14, 2026-11-13), owner's "do 3, 4 and 5, full permission":**
Google Drive now defaults to the `drive.file` scope (no restricted scope → no OAuth verification / CASA; the Drive
browser lists PDF NOVA's own files and offers "Other files" = the phone's picker, where Drive is listed;
`PDFNOVA_GOOGLE_DRIVE_SCOPE=readonly` restores whole-Drive browsing). Ads: an OCR within 30 s of another
interstitial shows none, and no interstitial in the user's first session (onboarding shown at this launch); panel /
rewarded unchanged (`docs/ADS.md`). Full suite 1208 / 65 / 0, analyze clean; not yet seen on a phone (QA is Pro: no
ads; Drive needs a Google sign-in). Play Console (after the owner allowed the site in Chrome): Data safety → App activity → "Other
user-generated content" added (collected, not shared, ephemeral, optional, App functionality) and SENT FOR REVIEW
2026-11-05. Trader status: DECLARED TRADER by the owner 2026-11-05 (Developer details shows "Professionnel"; phone validated by the owner). PDF NOVA App content → "trader status and terms at app level" filled, IN REVIEW (terms page https://pdf-nova.com/terms is live). Public on Play from 2027-03-01 for personal accounts: legal name, payment-profile address, developer email, phone.

**Production audit 2026-11-05 (owner's generic "Android production audit" prompt; branch
`claude/android-production-audit-release-6313df`, merged to master + pushed 2026-11-05; report `docs/PRODUCTION_AUDIT_AND_OPTIMIZATION.md`,
request `docs/audit_2026-11-05/OWNER_REQUEST.md`).** Delta audit since 2026-10-26 (security, cleanup, billing / ads /
Play policy): no Critical / High; codebase already clean. Fixed: Worker `APP_CHECK_APP_IDS` (only the Play app's
tokens count once App Check is enforced; QA debug token refused), `/v1/ai/*` + `/v1/events` JSON-only (no cross-site
text/plain posts), incoming `.txt` capped at 10 MiB, one cache folder per incoming file, paywall trial card says when
the first charge happens (6 languages). Tests: analyze clean; full suite 1201 / 65 skipped / 3 load flakes (pass
alone); Worker 75/75, npm audit 0; prod APK builds, 16 KB-aligned, upload-key signed. **Worker deployed 2026-11-05**
(owner OK; version e42c1366; live check: text/plain POST to `/v1/events` and `/v1/ai/*` → 415, JSON → 400 as before).
Play Console read in Chrome (hanoonlabs `/u/2/`): policy status "no issue", all App content declarations done, Data
safety App activity = only "App interactions" (so "Other user-generated content" really missing), no pre-launch report
(none generated), vitals "no data", 2 testers opted in; account banner: **declare trader status by February 2027**
(else apps removed).
Phone pass: S24 FE (owner 2026-11-05: "use S24 instead of honor"; QA APK 1.0.0-qa (12) from master, `--user 0`): Open with .txt → PDF PASS, .docx → PDF PASS, 11.5 MB .txt refused with "too large" PASS, two imports of one name kept apart ("(2)", "(3)") PASS, OCR edit of a scanned PDF (recognise → edit a line → save as new PDF) PASS. Not checkable on QA (always Pro, package not on Play): paywall trial line → widget test only, check on the next Play build. Found + FIXED (branch `claude/txt-bidi-fix`, checked on the S24): text → PDF flipped every line holding Arabic to RTL, so an Arabic word in a Latin line was drawn at the line start; the first strong letter now decides and Arabic runs are shaped in place (all text → PDF exports). Strategy: add no feature before launch. Owner decisions listed in the report §8 / §10 (Data
safety "Other user-generated content" for AI questions, OCR-interstitial cadence, Drive scope).

**Play Store graphics redesigned (2026-10-31; logo unchanged by owner request).** New screenshot campaign + feature
graphics for all six listing languages (EN/FR/ES/DE/IT: 8 screenshots, AR: 7) from REAL app captures taken on the
Paperly_API35 emulator (QA build, fictional sample PDFs now in all six languages via `tool/play/sample_docs.py`).
Generator rewritten: `python tool/play/make_graphics.py dist/play/raw dist/play-store-assets` (headless Chrome, 2x
render, CSS phones, callouts cropped from the same captures). Output (git-ignored, main checkout):
`dist/play-store-assets/{screenshots/<lang>,feature-graphic,previews,source,logo}`; old graphics + Xiaomi captures in
`dist/play/_superseded_2026-10-23/`. Design system, specs and capture states: `docs/play/SCREENSHOTS.md`. All 53 files
checked: 1080×1920 / 1024×500, 24-bit RGB, ≤ 1.2 MB. **UPLOADED + committed 2026-10-31** (owner OK) to all 7
listings with `tool/play/upload_graphics.py` (the `play-publisher` service account got "Manage store presence" on PDF
NOVA in Play Console, owner OK); read back: 8 screenshots (AR 7) + feature graphic each; Google reviews listing changes.
**Arabic Edit Text fixed 2026-10-31 (code; ships with the next release):** Chrome / Skia "Save as PDF" draws Arabic one
object per glyph in visual order, which the editor left as one box per letter (empty field / lone "ل", "2,520.00 د.إ"
missing its unit, ghosted overlay). `groupTextLines` now joins right-to-left glyph objects (fallback fonts, overlapping
lam-alef halves) and `logicalOrder` rebuilds reading order (simplified bidi, Arabic numbers); PDFium's mark-first /
alef-first glyph text is put back in order; the Arabic writer accepts Arabic punctuation next to digits and two numbers
a space apart (`_canon`, `visualOrder`). Host test `test/e2e/edit_text_arabic_glyphs_test.dart` (fixture: the Chrome-
printed Arabic sample invoice) + `ocr_pipeline_test`; emulator: the sheet shows the whole line. After that release:
retake `raw/ar/edit.png`, drop `SKIP` in `make_graphics.py`, regenerate + upload. Still open from capture: ES AI summary
titles the quarterly report "Contrato"; truncations: es "Todas las he…", de "Alle Werkze…", "PDF zusammenfas…", it "Tutti gli
stru…", "Scansione documento d'i…".

**OCR Edit Text cut at the scanned glyphs (2026-11-04, round 21; branch `claude/wonderful-murdock-08003d`, merged to
master 2026-11-04 on the owner's OK; ships with the next release, build 12, on the owner's OK).** Owner's USB-stick label photo: OCR read "X5TECH" as "XSTEE." and
"WIRELESS USB" as one word "WIRELESSJSB"; adding one letter redrew the whole OCR word from that text (misreads and all)
in a substitute face. Root cause: round 17's minimal edit was word-granular. Now `patchRecognized` reads the line's
glyphs from the scan (`inkGlyphs`: ink cores, soft edges grown to the nearest core), `glyphSplit` cuts the touched
word into sub-words at the glyph gaps around the change (exact when the glyph count matches the letters, else the gap
nearest the letter's share), so `editSpan` redraws only the changed letters; `clonePlan` writes new letters the line
already shows as COPIES of the scanned glyphs (a doubled letter copies its neighbour; same size, ink, slant, baseline,
spacing of the gap it goes into); other letters are still typeset in the scan's style. Kept / removed / moved pixels
are split per glyph, not per column (an oblique letter is never sliced). Test `test/core/ocr_label_glyph_edit_test.dart`
(label fixture with the owner's misreads); OCR / Edit Text suites 86/86; `flutter analyze` clean. Emulator (QA x64 APK
`dist/PDF-NOVA-1.0.0-qa-x64-glyphedit.apk`, worktree; on a temporary AVD because Paperly_API35 was in use by another
project): real ML Kit OCR on the label scan, X / 2 / W added, saved PDF clean, misread "WIRELEsSUSB" did not leak —
`docs/round21/label_before_after_emulator.png`. Overlap fix (owner: "XX5TECH" covered "XBL-LW02"; merged to master and pushed 2026-11-04):
recognised lines also list the blocks on their rows (`neighbours`; only `touching` ones feed the ink analysis); a
line an edit makes run into a block on its right moves left into free paper (`_freeBeside`), what still doesn't fit is
cut at the block; outside its own box a changed line never changes another block's pixels. Label test 6/6, suites
87/87, emulator PNG updated. Known limits: a far-too-long edit is cut (no squeeze); with two neighbouring edited lines
the editor preview can hide the overlap that Save draws correctly; the sheet still says "Substitute: Helvetica" for an
edit that only copies glyphs. The editor's coloured outline around an edited OCR line is editor
chrome only (never saved). Not yet tried on a phone.

**App Check / Play Integrity (2026-10-30; roadmap step 2; merged in master; Worker DEPLOYED in monitor mode
2026-10-30, version 82757e0b).** App: `firebase_app_check` 0.4.9, `lib/core/auth/app_check.dart`, activated in `FirebaseSetup.init`: the
prod release build attests with Play Integrity, QA and debug builds use the debug provider (optional fixed token
`PDFNOVA_APPCHECK_DEBUG_TOKEN` in `config/firebase_qa.json`; without it the SDK prints a per-install token to logcat).
Every Worker call (AI, convert, vault, account, rewards, events) goes through `WorkerClient`, which adds
`X-Firebase-AppCheck` when a token exists; no token → the request still goes. Worker: `src/app_check.ts` checks RS256 +
typ JWT + kid against `https://firebaseappcheck.googleapis.com/v1/jwks` (cached ≤ 6 h; one JWKS cache per URL, shared
with the ID-token code), iss / aud = project number 736557463417, exp, sub (app id), on every `/v1/*` route except
AdMob's `/v1/admob/ssv`. `wrangler.jsonc`: `FIREBASE_PROJECT_NUMBER` (turns it on) + `APP_CHECK_ENFORCE` "false" =
MONITOR: the outcome is appended to the request log line (`appcheck=ok|missing|invalid:<reason>`), nothing is refused;
"true" = 401 `{"error":"app_check"}` for missing / invalid tokens (a JWKS outage then fails closed). Tests: Worker
74/74, `flutter analyze` clean, `test/core/app_check_test.dart` 3/3 + the callers' tests. **Console DONE 2026-10-30**
(Claude in Chrome, after the owner unblocked the sites; owner accepted the Google API + Play Integrity API terms):
1. DONE — Play Console (hanoonlabs `/console/u/2/`) → PDF NOVA → Protégé avec Play → API Play Integrity → Paramètres:
   Cloud project PDF NOVA 736557463417 linked; daily limit 10,000; responses on: app licence, app integrity
   (PLAY_RECOGNIZED…), device integrity (MEETS_DEVICE_INTEGRITY). ("App integrity" settings moved to "Protégé avec Play".)
2. DONE — Firebase (hanoonlabs `/u/2/`) → App Check → Apps → `com.pdfnova.android` → Play Integrity, SHA-256 83:32:A9…
   (app signing) + FD:92:B6… (upload), TTL 1 h, saved; Firebase shows all three Android apps (`com.pdfnova.app`,
   `.android`, `.app.qa`) "Registered" with Play Integrity. APIs tab: Authentication "Non appliqué" — keep it so (the
   SDK also sends App Check to Firebase Auth; enforcing there would lock out builds ≤ 9).
3. DONE 2026-10-30 — debug token "QA builds (fixed)" generated in App Check → Apps → `com.pdfnova.app.qa` → ⋮ →
   Manage debug tokens, saved as `PDFNOVA_APPCHECK_DEBUG_TOKEN` in `config/firebase_qa.json` (git-ignored; worktree +
   main checkout); QA APKs built from now on carry it. Enforce mode tested on a local Worker (`wrangler dev --var
   APP_CHECK_ENFORCE:true`) with a real App Check token minted from it (`exchangeDebugToken`): no token 401, fake
   token 401, real token 200 `appcheck=ok`. Emulator (Paperly_API35, QA x86_64 APK with the token,
   `dist/PDF-NOVA-1.0.0-qa-x64-appcheck.apk`): cloud AI from Ask PDF → live Worker `POST /v1/ai/ask 200 appcheck=ok`.
   The emulator's old debug-signed QA app was replaced (signature mismatch).
4. DONE 2026-10-30 (owner: "Yes, deploy it") — Worker deployed from master a27619a (the only Worker change since
   e042134c was App Check): `npm test` 74/74; version 82757e0b lists `FIREBASE_PROJECT_NUMBER` 736557463417 and
   `APP_CHECK_ENFORCE` "false". Live: /healthz 200, /v1/convert/capabilities 200; `wrangler tail` shows
   `appcheck=missing` (no token) and `appcheck=invalid:malformed_token` (fake token), nothing refused (monitor).
5. Shipped in 1.0.0 (10) (internal + alpha, 2026-10-30). For 1–2 weeks read Cloudflare →
   Workers → pdf-nova-api → Logs, filter "appcheck=".
   Enforce (`APP_CHECK_ENFORCE` "true" + deploy) only once builds ≤ 9 (no token) are rare and invalid ≈ 0.
6. Before a wide rollout: Play Integrity's default quota is 10,000 requests/day per app (App Check asks about once
   per TTL per active device) → Play Console → Protégé avec Play → API Play Integrity → request a higher tier.
7. Data story (`docs/PRIVACY.md` "App Check"): add the suggested paragraph to https://pdf-nova.com/privacy (website
   repo `C:\claude\pdf-nova`) and, in Play Data safety, "Fraud prevention, security, and compliance" as a purpose
   of Device or other IDs — owner decision, both before the first build with App Check reaches users.

Ads 2026-10-15: every user-started OCR (editor "make editable", OCR / Searchable PDF tools, scan export with OCR,
receipt reader) shows a preloaded interstitial first (`MonetizationCoordinator.beforeOcr`, rules in `docs/ADS.md`).
Unit-tested; not yet checked on the phone (next QA APK).

Feature research 2026-10-17: ranked gaps vs. Acrobat / CamScanner / WPS / Simple Design readers etc. in
`docs/research/feature-gap-2026-10.md`.

**Round 20 (2026-10-17/18; merged to master 2026-10-28) — host-tested, phone test OPEN** (request
`docs/round20/OWNER_REQUEST.md`, log `docs/round20/PROGRESS.md`): (A) "Open with" / "Share to" PDF NOVA for Word, Excel,
PowerPoint (and "Open with" for .txt): converted on the phone, saved to the library, opened in the viewer
(`lib/features/files/incoming_files.dart`); (B) Translate "Preserve exact layout": a document translated on the phone
(ML Kit) and written back in place with the Edit Text engine (fonts, colours, positions kept; scans kept as they are);
(C) Magic eraser in scan review: paint over fingers / stains / handwriting, filled with the paper around; (D) business
card → "Add to contacts" (contacts app form, no permission), AI summary "Save as audio (MP3)", AI citations open the
page with the quote highlighted. All free (no new gate). Strings: `tool/l10n/<loc>_r20b.json` (A–C) and `_r20c.json`
(D). Not built: "find all documents on the phone" (needs All-files access + Play declaration: owner decision).

Communication: follow CLAUDE.md "Communication & Context Efficiency Policy" (silent work, one short final report).

Cleanup 2026-10-14: removed unused app code (feature flags, helpers, API/DB methods), moved the old root trackers (TASKS.md, AUDIT_FIXES.md) to docs/history/, deleted local scratch probes and superseded APKs (dist/ keeps the current QA APK). APK size drivers, all in use: ML Kit translation (15.6 MB) + ML Kit OCR (10.6 MB) + Tesseract (~12.7 MB with data) — trimming them would be a product decision.

**ACCOUNT SWITCH 2026-10-26 (until the weekly reset 2026-10-28 14:00 UTC).** The owner continues in this same folder
(`C:\claude\app-pdf-nova`) from ANOTHER Claude account. The new chat has none of this chat's memory; this file is the whole
context. Rules for the switch:
- One account works at a time: the old chat is idle. Never run `flutter` in two chats at once (shared `build/`, `.dart_tool/`).
- Start with `git pull` (master pushed to origin at the last commit), `git status` clean, `git log --oneline -5`.
- Everything local is shared, because it is the same Windows user: `android/key.properties` + upload keystore, `config/*.json`
  dart-defines, the Play service-account JSON used by `tool/play/*.py`, Wrangler login for `backend/worker`, both
  phones on USB. Never print or commit them.
- Usage caps are per account. Check `get_usage` at the start and stop and save (this file + commit + push) before the
  other account's cap.
- On return to the first account (after the reset): read this file, `git pull`, continue from the first open item below.

**Resumed 2026-10-28 from the other Claude account** (branch `claude/recover-project-handoff-ac9119` from master
136dce5, worktree `.claude/worktrees/recover-project-handoff-ac9119`; merged to master and pushed 2026-10-28). Log:
`docs/retest_2026-10-26/PROGRESS.md`.
- Retest step 1: `flutter analyze` clean; Worker 70/70; full host suite 1159 passed / 65 skipped / 3 flaky (new flaky:
  `cloud_flow_test`, 7/8 alone). Step 2 Free pass on the S24 FE (Free QA APK of 2026-10-27): native ads, interstitials
  (session rule, after the 3rd save, before OCR), free-operation counter, reward gate, rewarded unlock → export: all
  PASS, no app crash. Not verifiable on the QA package: Play review prompt. Not checked: Settings ad panel (phone left USB).
- Compress raster levels now stop as soon as the result can't be smaller (was ~80 s on a 101-page text PDF);
  host-tested, not yet on a phone.
- **Discrepancy found: Round 20 (2026-10-17/18) never reached master and this file never mentioned it.** Branches
  `claude/bold-mirzakhani-86f077` (open docx/xlsx/pptx/txt with PDF NOVA, layout-keeping Translate, magic eraser for
  scans, research `docs/research/feature-gap-2026-10.md`) and `claude/sleepy-nash-f06973` (open Office/text files,
  business card → Add to contacts, summary as MP3, highlighted AI citations). Host-tested only; both implement "open
  Office files" differently; both conflict with master (MainActivity, platform_bridge, l10n, `tool/l10n/*_r20.json`,
  a name the growth round reused). **Owner 2026-10-28: "do all" → both merged** (bold-mirzakhani's `incoming_files.dart`
  kept; sleepy-nash's duplicate `open_any.dart` dropped); see "Round 20" above. After the merge: `flutter analyze`
  clean; full host suite 1182 passed / 65 skipped / 1 failed → `android_security_test` (the merge had put the Office
  types into the PDF filter too; fixed: PDF filter is PDF-only again, the test now allows exactly PDF + 3 OOXML types +
  text for VIEW; 5/5 pass). QA APK (Pro QA flavor) built 2026-10-28 20:34 = Kotlin + manifest compile:
  `dist/PDF-NOVA-1.0.0-qa-arm64-r20.apk` — not yet installed on a phone.
- **Intro offer LIVE (owner "Approve both", 2026-10-28):** Play Console → PDF NOVA Pro Yearly → base plan `yearly` →
  offer `trial-7d` = 7 days free, New customer acquisition, "never had any subscription in this app", tag `intro`, 175
  countries, state ACTIVE (checked with the Play API). Created in the console UI (Claude in Chrome, account
  hanoonlabs = `/console/u/2/`): the upload service account may read subscriptions but not create offers
  (PERMISSION_DENIED; left as is). Monthly has no offer. Not yet seen in the app (needs a Play-installed build + a
  license tester).
- **Analytics ON for the next prod release (owner "Approve both", 2026-10-28):** privacy paragraph "Android app usage
  statistics" + "Android app usage counts: up to 3 months" live on https://pdf-nova.com/privacy (website deploy
  d9313a5, done by the website session in `C:\claude\pdf-nova`); Play Data safety already declared App activity → App
  interactions (collected + shared, required, Analytics among the purposes: the ads SDK) → no change needed;
  `"PDFNOVA_ANALYTICS": "true"` added to `config/firebase_prod.json` (git-ignored; main checkout and this worktree).
  Shipped in 1.0.0 (5) (below).
- CI's first run still unchecked: `gh` is not logged in here, and Claude in Chrome refuses github.com (every navigation
  falls back to a blank tab; the owner is signed in to GitHub in Chrome) → allow github.com for the extension, or `gh auth login`.

**Growth round 2026-10-27 (owner: "add items 1-7"; merged to master af80502, pushed).** Code done + host-tested,
device steps waiting for the phone:
1. Anonymous usage counters: `lib/core/analytics/analytics.dart` → Worker `POST /v1/events` (`src/events.ts`, Workers
   Analytics Engine binding `EVENTS`, dataset `pdfnova_events`); Settings toggle. Off unless the build sets
   `PDFNOVA_ANALYTICS=true` — **set in the prod config 2026-10-28** after the privacy page went live (`docs/PRIVACY.md`
   "Logging and analytics"). Worker **DEPLOYED 2026-10-27** (owner OK): version b73e577d, Analytics Engine enabled in the dashboard; live
   `/v1/events` answers 204 to a valid count and 400 to free text (`npm test` 70/70; one test point `v=qa-check` was written).
2. Play in-app review after the 3rd / 12th / 40th saved document, never when an interstitial is due
   (`lib/core/services/play_store.dart`, `in_app_review`).
3. Play in-app updates (prod flavor): flexible download + "Restart" snackbar; priority ≥ 4 = immediate update
   (`tool/play/upload_bundle.py --priority N`).
4. Billing: Monthly → Yearly in place (`ReplacementMode.withTimeProration`, refuses if the running purchase can't be
   found, so never two subscriptions); introductory offers (free trial of N days/weeks or one discounted year) shown and
   sold when Play lists one for the user. Yearly offer `trial-7d` (7 days free, new customers) **ACTIVE since 2026-10-28**.
5. RTL: ~60 reading-relative paddings / alignments in 31 files made directional; geometry (page canvas, scanner, crop,
   gradients) left absolute; badges over thumbnails left as is.
6./7. `integration_test/perf_budget_test.dart` (open / first render / merge of the 150-page fixture, budgets + peak RSS;
   `flutter drive --profile --flavor qa`): **PASS 2026-10-27 on the Honor BRP-NX1 (Android 16, 11 GB)**: open 131 ms, render
   p1 @150 dpi 37 ms, merge 2×150 p 554 ms, peak RSS 313 MB. Still to measure: a cheap 2–4 GB phone (none available).
Tests: analytics, billing, premium widget tests 21/21; Worker 70/70.

**1.0.0 (12) UPLOADED 2026-11-04 (owner: "Yes, build 12"): internal + alpha (closed) = versionCode 12** (production
empty; read back with `console_snapshot.py`; Google reviews the alpha release). Contents vs build 11: round 21 — OCR
Edit Text cut at the scanned glyphs (letters the line shows are copied, the rest typeset on the whole word) and a
growing line never covers a neighbouring block (top of this file). Built from master 02f8c26 + version bump 058c3d2;
AAB `dist/PDF-NOVA-1.0.0-12-prod.aab` (main checkout, 77 MB), symbols `dist/symbols/12/`, notes
`docs/play/release_notes/1.0.0-12.json`, upload cert SHA-1 56:50:E2…55:BF checked, versionCode 12 checked. Before it:
`flutter analyze` clean; the 41 test files touching the edit code 270 passed / 2 skipped (full host suite not re-run:
3 lib files changed since build 11). Not yet tried on a phone.

**1.0.0 (11) UPLOADED 2026-11-04 (owner: "Yes, build 11"): internal + alpha (closed) = versionCode 11** (production
empty; read back with `console_snapshot.py`; the console shows the alpha release "en cours d'examen" until Google's
review ends). Contents vs build 10: Arabic Edit Text fix (9486e0d). Built from branch
`claude/admob-account-approval-23ffc8` (= master 6de82d7 + docs + version bump); AAB `dist/PDF-NOVA-1.0.0-11-prod.aab`
(77 MB), symbols `dist/symbols/11/`, notes `docs/play/release_notes/1.0.0-11.json`, upload cert SHA-1 56:50:E2…55:BF
checked. Before it: `flutter analyze` clean; the 39 test files touching the edit-text / pdfium-edit code + snapshot
tests 262 passed / 15 skipped (full host suite not re-run: 7-file diff since the fully tested build 10).
**Testers cut to ONE 2026-11-04 (owner: "delete all testeurs mails and for now add only kamar.benarbia@gmail.com"):**
e-mail list "PDF NOVA testers" (used by internal + closed tests and license testing) now holds only
kamar.benarbia@gmail.com; the 10 others removed. Production access needs 12+ testers opted in for 14 days in a row:
that count restarts when testers are added back.

**1.0.0 (10) UPLOADED 2026-10-30 (owner: "do all of that"): internal + alpha (closed) = versionCode 10** (production
empty). Contents vs build 9: Firebase App Check / Play Integrity token on every Worker call (top of this file) + the
free-AI ad gate keeps an earned unlock when the sheet closes during an ad (32b01c9). Built from afb6e10 (branch
`claude/clever-moser-4c5256` = master fa8a42b + App Check + version bump); AAB `dist/PDF-NOVA-1.0.0-10-prod.aab` (80.8 MB),
symbols `dist/symbols/10/`, notes `docs/play/release_notes/1.0.0-10.json`, same upload cert (SHA-1 56:50:E2…55:BF).
Host suite before it (in the new worktree): 1103 passed / 62 skipped / 49 failed → 45 were git-ignored test data missing
in the worktree (`test_assets/`, `test/fixtures/*.p12`; 159/163 pass once copied) + 4 known load-flakes
(conversion_ui_stall ×2, my_designs, round2; each file passes alone); text_wrap_audit's teardown hung under full load
(the run hit its 60-min limit), it passes in the re-run. Targeted after the merge: ai_ad_gate + rewards_flow + app_check
32/32. Worker deployed in monitor mode the same day (82757e0b, step 4 above). Not yet checked on a phone.

**1.0.0 (9) UPLOADED 2026-10-30 (owner: "Build 9 now"): internal + alpha (closed) = versionCode 9** (production
empty). Contents vs build 8: AI citation quote found across lines (f4f55db) + OCR search-layer spaces (b3d19b3). AAB
`dist/PDF-NOVA-1.0.0-9-prod.aab`, symbols `dist/symbols/9/`, notes `docs/play/release_notes/1.0.0-9.json`, same upload
cert. Host suite before it: 1189 passed / 65 skipped / 1 flake (font_picker, passes alone). **Checked on the Honor from
Play 2026-10-30 12:54:** citation highlight across lines PASS; layout Translate keeps table rows PASS (build 7 fix).
The Honor's USB link drops often (adb freezes): use a steadier cable / port for device suites.

**Build 8 checked on the Honor 2026-10-30 (owner: "Honor plugged in"):** Play update to versionCode 8; Files "Ajouter
un document" fully above the dock on 3-button navigation and the tab lists end above it (PASS, screenshot to the owner);
Settings compact ad panel (QA Free sample-ads build): appears after ~3 min, AdMob validator "No implementation issues",
"Fermer" closes it (PASS); cloud Ask PDF with Worker e042134c now returns a quoted source, but the viewer search missed a
quote spanning two lines → fixed on master (f4f55db), next build. Account device suite PASS on the phone after the
emulator host-mapping fix (9e77d5c). Tool sweep and device-suite details: `docs/retest_2026-10-26/PROGRESS.md`.

**1.0.0 (8) UPLOADED 2026-10-29 (owner: "Build 8 now"): internal + alpha (closed) = versionCode 8** (production
empty). Contents vs build 7: Files "Add Document" and the tab lists' ends follow the dock's real height (hidden behind
the dock on 3-button phones, owner on the Honor; 32f7b22); Arabic OCR edit search layer keeps و / م (9ce1a8a). Built
from d81e40f; AAB `dist/PDF-NOVA-1.0.0-8-prod.aab`, symbols `dist/symbols/8/`, notes `docs/play/release_notes/1.0.0-8.json`,
same upload cert (FD:92:B6:…:1D:16:04). Host suite before it: 1188 passed / 65 skipped / 1 load flake (round2_test, 10/10
alone). **Worker DEPLOYED 2026-10-29** (owner: "run the cmd urself"): version e042134c, `npm test` 70/70, /healthz ok —
cloud Ask PDF citations now carry a word-for-word quote. **On master after build 8 (next build):** OCR search layer:
a left-to-right line's last word keeps its space ("withinthirty" on a phone; b3d19b3, host-tested 42/42 OCR tests).

**1.0.0 (7) UPLOADED 2026-10-29 (owner: "Build 7 now"): internal + alpha (closed) = versionCode 7** (production
empty). Contents vs build 6: layout Translate keeps table rows (daccec8). AAB `dist/PDF-NOVA-1.0.0-7-prod.aab`, symbols
`dist/symbols/7/`, notes `docs/play/release_notes/1.0.0-7.json`, same upload cert. Host suite before it: 1183 passed / 65
skipped / 2 flakes (pass alone). **On master after build 7 (need build 8):** (1) Files "Add Document" hidden behind the
dock on 3-button phones (owner, Honor) + tab lists' ends follow the dock height (32f7b22); (2) Arabic OCR edit search
layer keeps و / م (9ce1a8a, from the linked session, verified on the Honor: ocr_edit 3/3); (3) device-test fixes.
**Server change waiting for a deploy:** cloud Ask PDF citations now require a word-for-word quote (4a6a562,
`backend/prompts.json`) so the viewer can highlight it — this session's permission check blocked `npx wrangler deploy`;
the owner runs it from `backend/worker` (`npm test` 70/70 first). License-tester Pro purchase done on the Honor (test
card); CI: all 18 runs green (checked in Chrome). Tool sweep: 63/63 tools open, 0 crashes. Compress "Recommended" on a
101-page text PDF: "already optimised" in 8 s. Device suites: large_pdf 2/2 (open 106 ms, peak RSS 443 MB),
convert_acceptance PASS, round2 3/3, round9 5/5; stale tests listed in `docs/retest_2026-10-26/PROGRESS.md`; account
suite: Firebase SDK → emulator "network" error, open.

**1.0.0 (6) UPLOADED 2026-10-29 (owner: "go all remaining work"): internal + alpha (closed) = versionCode 6**
(console_snapshot.py; production empty). Contents vs build 5: the 4 phone fixes below (purchase-sheet cancel, review
prompt for Free users, layout Translate table headers, "Open with" a file > 512 MB now says why). AAB
`dist/PDF-NOVA-1.0.0-6-prod.aab` (main checkout), symbols `dist/symbols/6/`, notes `docs/play/release_notes/1.0.0-6.json`;
same upload certificate (CN=PDF NOVA, SHA-256 FD:92:B6:…:1D:16:04). Host suite before the build: 1183 passed / 65
skipped / 1 timing flake (passes alone). Alpha commit needed 3 tries (transient SSL EOF from the Google API).
Remaining-work round 2026-10-29 (Honor): magic eraser, business card → contact fields, Licences, no Facebook sign-in,
PDF links (http asks, file:/intent: inert), cold-start Open with, "p. n" labels: PASS (table in
`docs/retest_2026-10-26/PROGRESS.md`). Device suite `ui_screens_test` (QA flavor) PASS.
**Build 6 checked from Play on the Honor (2026-10-29 afternoon): all 4 fixes PASS** (purchase sheet closed → "Achat
annulé." and buy usable; Play review sheet after the 3rd save on Free; "too large" message for a 520 MB file; table
header readable in layout Translate); the Play sheet shows the trial (license-tester cadence). **New bug, fixed on master
(daccec8), not in build 6 → needs build 7:** layout Translate joined a table column ("North / South / East") into one
"Nord-Sud-Est" on the first row. Device suites (QA flavor): round2 3/3, round9 5/5, ui_screens 1/1, OCR edit English PASS;
round3 / scanner / OCR-edit assertions were stale (fixed or logged); **lead:** an edited Arabic OCR line's search layer
reads back without و / م (search may miss it). round8 coverage runner not run (phone left USB at ~13:45).

**Build 5 phone test 2026-10-29 (Honor BRP-NX1, installed from Play internal, Free account; log
`docs/retest_2026-10-26/PROGRESS.md` "2026-10-29"):** PASS: Play install (versionCode 5), cold start 1.05 s, Yearly
card "Essai gratuit de 7 jours / puis 19,99 $US / an", usage counts (`POST /v1/events` → 204 when the app goes to the
background, seen with `wrangler tail`), "Open with" .docx / .xlsx / .pptx / .txt → PDF in the viewer, Translate "Preserve
exact layout" (on-device EN→FR, saved `… (FR).pdf`), summary "Save as audio (MP3)" (valid MP3 in Documents/PDF NOVA/Audio).
**3 bugs found, fixed on this branch (not in build 5, need build 6):** (1) closing the Play purchase sheet left Premium on
"Processing…" (the plugin reports the cancel under productID ''); (2) the review prompt never reached Free users (save #3
always has an interstitial due; ads are now held while the sheet is open); (3) layout Translate merged a white table
header with the black cell under it (blocks now split where colour/weight changes). Not tested: cloud AI citation
highlight (Ask PDF is Pro: needs a license-tester purchase, owner's OK), magic eraser, Add to contacts, retest steps 3–6.
**Stopped early:** another Claude session drove the same phone over adb at the same time (taps I did not send opened a
real business card from the gallery; discarded, nothing saved). One session per phone.

**1.0.0 (5) UPLOADED 2026-10-28 (owner: "start the next prod release (build 5)"): internal + alpha (closed) =
versionCode 5** (console_snapshot.py; production empty). Contents vs build 4: Round 20 (A–D), Compress early stop,
analytics ON (`PDFNOVA_ANALYTICS=true` in the prod config), Yearly `trial-7d` sellable. AAB
`dist/PDF-NOVA-1.0.0-5-prod.aab` (main checkout), symbols `dist/symbols/5/`, notes `docs/play/release_notes/1.0.0-5.json`.
Same upload certificate as build 4 (CN=PDF NOVA). Host suite on this code: 1182 passed / 65 skipped after the
`android_security_test` fix. **Not phone-tested before upload** (no phone on USB): Round 20 and the Free pass items left
open are checked on the Play-installed build.

**1.0.0 (4) UPLOADED 2026-10-27: internal + alpha (closed) = versionCode 4** (checked with console_snapshot.py; production
   empty). AAB `dist/PDF-NOVA-1.0.0-4-prod.aab`, symbols `dist/symbols/4/app.android-arm64.symbols` (Flutter wrote no
   `build/symbols/`; the Dart debug info is the bundle's `libapp.so.sym`). Full host suite 1160 passed / 65 skipped / 2
   load flakes (pass alone). Phone QA on the Honor BRP-NX1 (serial AB3S6R5527011586 — older notes call it "the Xiaomi"),
   QA APK Pro `dist/PDF-NOVA-1.0.0-qa-arm64.apk`: cold start 975 ms, "Open with" a 101-page PDF, every tab, Premium
   (Pro active), Compress (correctly keeps an already-small text PDF), About = build 4, Licences, Arabic RTL on Home /
   Tools / Settings: all PASS, no crash in logcat. **Open:** the Free pass (`PDFNOVA_QA_FREE=true
   PDFNOVA_QA_SAMPLE_ADS=true`: ads, review prompt after the 3rd save, plan cards); Play upload retries: the Google API
   gave transient SSL EOF errors, a retry worked. Observation: Compress "Recommended" rasterises all pages (~80 s for 101
   pages) before finding the result is bigger — a quick size estimate first would save the wait (not a regression).

**DONE 2026-10-27 (kept for reference): build 1.0.0 (4) and upload it to internal + closed testing.**
Play has 1.0.0 (3) (built 2026-10-24) on internal + alpha; production is empty (checked by API 2026-10-26). Not in any
upload yet: own AdMob units (0f5aa7f) and both audit rounds (file import cap, app lock, vault, PDF links, error log,
l10n, Facebook hidden, licences). The Worker needs no upload (5367a078 is live).
1. `pubspec.yaml` `version: 1.0.0+4`. Write `docs/play/release_notes/1.0.0-4.json` in the 6 languages, same shape as
   `1.0.0-3.json`: short user-facing notes such as stability and security fixes, better translations, faster file opening.
2. QA APK (command under "Builds and test status"; it now has `--obfuscate`). Install it on a phone and test **Pro first**
   (default QA build), then a Free pass (`PDFNOVA_QA_FREE=true PDFNOVA_QA_SAMPLE_ADS=true`). At minimum check: cold start,
   open a PDF with "Open with", each main tab, Premium screen, one tool, Settings → Licences. Plan:
   `docs/retest_2026-10-26/PLAN.md`.
3. Prod AAB with the Production command (`--obfuscate`). Copy it to `dist/PDF-NOVA-1.0.0-4-prod.aab` and copy
   `build/symbols/` to `dist/symbols/4/`. Check that versionCode is 4 and it is signed with the upload key.
4. `python tool/play/upload_bundle.py dist/PDF-NOVA-1.0.0-4-prod.aab internal docs/play/release_notes/1.0.0-4.json`, then
   `python tool/play/upload_bundle.py 4 alpha docs/play/release_notes/1.0.0-4.json`. A VERSION_CODE in place of the .aab
   reuses the uploaded bundle. Use `PYTHONUTF8=1` on Windows; `console_snapshot.py` fails with cp1252 without it. Verify with
   `PYTHONUTF8=1 python tool/play/console_snapshot.py` (tracks internal + alpha = versionCode 4).
5. Update this file and commit + push.

**State 2026-10-26 (master b4557d9, pushed):** app 1.0.0 (3) live on the internal + closed tracks; Worker 5367a078
deployed; `flutter analyze` clean; host suite green apart from load flakes (19 quality goals skipped, tag `goal`); CI
workflow added (first run not yet checked in GitHub Actions). Audit report `docs/APP_AUDIT_REPORT.md`. Owner-only items:
12+ testers × 14 days, one license-tester purchase per product, AdMob approval + store link, Syncfusion Community
licence (LIC-1), FLAG_SECURE decision for the vault code (SEC2-5).

## ▶ When the owner says "proceed" (any chat)
00000000000000. **Round 24 (splice save + editing existing pictures; branch `claude/pdf-nova-android-editing-eb5078`,
   worktree `.claude/worktrees/pdf-nova-android-editing-eb5078`) — DONE, merged to master and pushed 2026-11-22 (owner: "Merge and push").** Report
   `docs/round24/REPORT.md`. Tests pass (analyze clean; splice 18/18; round 22 exact suite; 48 editor / engine files).
   QA APK `dist/PDF-NOVA-1.0.0-qa-arm64-r24.apk` in the worktree (89.6 MB). Next: (1) hands-on check on a phone or a
   non-starved emulator (QA flavor): Edit PDF → Edit Text → tap a picture → move / resize / Replace / delete → Save,
   then delete a line and move another, and compare the saved file (the emulator could not run: the PC was at 100 % CPU,
   Windows `CrossDeviceService` / Phone Link using most of it); (2) DONE: merged + pushed; (2b) DONE: exact moves merged + pushed 2026-11-22 (owner: "Merge and push", e2189bb); (3) next
   improvements in the report §6 (exact moves that keep a moved line's kerning; subset new fonts). The worktree holds
   git-ignored copies: junction `test_assets` → the main checkout's, `config/firebase_qa.json`, `android/key.properties`,
   `test/fixtures/test_signer*.p12` — remove the junction (and these files) before deleting the worktree.
0000000000000. **Round 23 (production quality pass; branch `claude/pdf-nova-production-quality-07b85a`):** done + committed,
   not merged. Before merging: the owner reads `docs/round23/REPORT.md`; decisions there (§5: Firebase init after the
   first frame needs an auth-readiness gate; deferring the Mobile Ads init provider is an ads change → owner OK).
   Then merge + push, build a QA APK, and after the next Play release read Android vitals (crash-free ≥ 99.9 %).
   The Redmi was left portrait-locked during the runs (restored at the end: accelerometer_rotation 1). The
   measuring checkout was removed 2026-11-19.
000000000000. **Round 22 (exact text edits; branch `claude/pdf-nova-android-editing-93433b`, worktree
   `.claude/worktrees/pdf-nova-android-editing-93433b`):** (1) DONE 2026-11-13: device test and hands-on pass on the
   Redmi Note 13 (report §11; on HyperOS each USB install needs the "Installer" tap — ask the owner before tapping
   it through adb). (2) DONE 2026-11-13: merged to master + pushed (owner: "Merge and push"); shipped in build 14
   (uploaded the same day; check it from Play on the S24 FE, see the build 14 entry at the top). (3) Next steps listed in the report §12
   (exact moves / deletions, Find & Replace and Translate on the exact engine, a second renderer in CI).
00000000000. **2026-11-05 audit (merged + pushed, Worker deployed):** (1)-(2) DONE; Worker logs now show
   `appcheck=invalid:foreign_app` for QA builds (expected); (2b) Play Console: Data safety row + trader status DONE (both in review); (3) DONE on the S24 FE (see the audit entry at the top);
   paywall trial line still to see on the next Play build (license tester); (4) owner decisions in
   `docs/PRODUCTION_AUDIT_AND_OPTIMIZATION.md` §10; (5) testers back to 12+ for the 14-day closed test;
   (6) DONE 2026-11-13: build 14 (Drive file scope + ad gap / first session + round 22 exact text edits) uploaded to internal + alpha; check them from Play on the S24.
0000000000. **2026-10-30 next (build 10 on Play; App Check Worker deployed, monitor):** check build 10 from Play on the Honor (AI, conversion, vault still work; Worker logs show `appcheck=ok`).
000000000. **2026-10-30 (build 9 on Play, checked on the Honor):** (1) Stale device tests to finish when the
   Honor is on a steady USB link (QA flavor only, never `--flavor prod` on the Play phone; one session per phone):
   round8 ads flow and edit-OCR inspector step, round3 from the voice "Change" button on (fixes committed, not run: the
   last runs died on Gradle / app start, not on the tests). (2) Owner: choose a default contacts storage once on the
   Honor. (3) Production stays empty until the owner decides (12+ testers × 14 days on the closed test first).
   Test files on the Honor: `Download/pdfnova_b5/`.
   2026-10-30 afternoon: free AI unlock checked by hand on the Honor (2 ads → cloud summary PASS); fixed the gate
   sheet being closable while an ad runs, which could throw away an earned unlock (now kept for the next AI action;
   host tests added; not in a Play build yet, ships with build 10). Round 3 "Change" fix committed.
00000000. **Full retest + bug hunt (owner 2026-10-26) — IN PROGRESS (steps 1–2 done 2026-10-28).** Follow
   `docs/retest_2026-10-26/PLAN.md` steps 3–6. Both phones were
   on USB (Xiaomi AB3S6R5527011586, S24 FE R5CX92TT0VB). Test as Pro first (owner: "make it pro to test pro options"), then one Free pass.
0000000. **Audit round 2 2026-10-26 (owner "do what u can from G and H, then one last clean up"; log: report §15 "round 2").**
   Done + tested: drift schema snapshots + migration test, known quality goals tagged `goal` (skipped by default), CI
   workflow (analyze + migration test + Worker tests), on-device error log appended to support e-mails, vault code copied
   as a sensitive clip, `pageShort` / not-found / image-error strings in 6 languages, Facebook button hidden in release
   while parked, licence notices (PDFium, ML Kit, Facebook SDK), `--obfuscate` + symbol archiving in the build commands,
   229 unused l10n keys removed. Worker: per-account vault cap (150 MB) + /v1/convert budgets, `npm test` 67/67,
   **DEPLOYED 2026-10-26** (owner OK): version 5367a078, cron `23 3 * * *`, live /healthz ok (convert engine: none). Full host suite
   2026-10-26: 1147 passed / 65 skipped / 7 failed; all 7 pass when their files run alone (load flakes: conversion_ui_stall,
   error_log (made lighter), cloud_processing_mode, my_designs, round2, round8_gaps #46, round9_editor_tools). Open: owner items
   (testers, license-tester purchases, AdMob, Syncfusion licence, FLAG_SECURE decision), SEC2-4, UX-2 RTL pass, the flaky
   widget tests under full-suite load, first `--obfuscate` QA APK check.
000000. **Full app audit 2026-10-25 (master; report `docs/APP_AUDIT_REPORT.md`, request `docs/audit_2026-10-25/`).**
   Verdict: well engineered, no rewrite; production blocked only by owner/external items. Fixed + verified: analyze was
   broken by 0f5aa7f (integration_test `CountingAds` overrides), files opened from other apps are copied off the UI
   thread with a 512 MiB cap (emulator: warm + cold "Open with" PASS), app-lock grace can't be skipped by setting the
   clock back, failed vault downloads leave no decrypted temp file, PDF links open only http/https/mailto/tel.
   **New owner item LIC-1:** register a Syncfusion Community licence (syncfusion_flutter_pdf; free < USD 1M revenue,
   < 5 devs) before production. **On "proceed":** report §14 roadmap — P1: license-tester purchases, LIC-1, drift schema
   dumps + migration test (before any schema v3), per-account vault byte cap (SEC2-2, Worker deploy needs OK), minimal
   CI; owner decisions: TEST-1 (tag the 19 known failures + fix 2 load-flaky round2 tests so `flutter test` is green; full suite 2026-10-25: 1149 passed / 46 skipped / 21 failed, no regression), SEC2-5 FLAG_SECURE.
00000. **Full audit 2026-10-24 (branch `claude/app-audit-optimization-df8878`, 5 commits; report
   `docs/audit_2026-10-24/REPORT.md`, request `OWNER_REQUEST.md` there; backup `C:\Users\NazGouL\backups\pdf-nova\2026-10-24-audit`).**
   Fixed in code: Worker — junk-signature tokens no longer skip the AI caps, per-network AI cap + IPv6 /64 keys, linked
   Play purchases re-checked daily (refunds end account Pro), vault quota counts staged uploads + D1 size guard (default
   100 MB/vault), daily cron purge, account deletion erases reward rows; app — Restore reads settled purchases (no Pro for
   an unpaid order), paywall respects account Pro, Restore only when signed in, Manage subscription → com.pdfnova.android,
   consent form no longer cut at 15 s, test devices set before ads init, expired ads replaced, start-failure page, Report
   on AI answers (Play AI policy), camera optional in the manifest, staged rollout in `tool/play/upload_bundle.py`.
   **Worker DEPLOYED 2026-10-24** (owner OK): version 0e50e8e6, cron `23 3 * * *`, `npm test` 65/65; live checks:
   /healthz ok, a junk-signature token now gets 401 (was a skipped AI cap). **Same day, owner "do all of that":**
   merged to master + pushed; Facebook keys moved out of the prod config (`config/firebase_prod.facebook-parked.json`,
   git-ignored); blocked-ad free passes capped (3 docs + 1 AI / day, network error only); **1.0.0 (3) uploaded to
   internal (live) + alpha (closed test, in Google review)**, AAB `dist/PDF-NOVA-1.0.0-3-prod.aab`; emulator smoke PASS;
   AdMob still "pas encore approuvé"; 2 more AdMob units created (native panel `/8499086823`, interstitial before OCR
   `/3522218621`) and wired (next build), so each placement has its own unit in AdMob reports. **On "proceed" now:** (a) DONE 2026-10-24 (owner set it; live Pro gate answers 402 to a fake token) — owner ran in PowerShell, in
   `C:\claude\app-pdf-nova\backend\worker`: `npx.cmd wrangler secret put PLAY_PACKAGE_NAME` and type
   com.pdfnova.android at the prompt (never pipe it: PowerShell 5.1 adds a newline; secret writes are refused to Claude); (b) owner gives 1-3 more tester e-mails (12+ needed for 14 days), add them to
   the "PDF NOVA testers" list; (c) with a license-tester phone on USB: install 1.0.0 (3) from the closed test, buy
   each product with "Test card, always approves", check Pro, Restore, Manage subscription; (d) when AdMob approves and
   the app is public: link the store listing. Earlier list, for reference: (1) done; (2) owner
   decision PLAY-1: the prod build shows "Continue with Facebook" (ids in `config/firebase_prod.json`) while the privacy
   policy / Data safety don't mention Meta — drop the two PDFNOVA_FACEBOOK_* keys from the prod config, or disclose;
   (3) owner decision ADS-3: cap the "no ad = free pass" once AdMob fills; (4) merge the branch to master, build 1.0.0+3,
   QA on the phone (Report button, start page, consent), upload to alpha; (5) a license-tester purchase of each product
   (proves billing + the PLAY_PACKAGE_NAME secret). Open items with IDs: REPORT.md §C. Tests: Worker 65/65; full host
   suite = only the 19 known failures (needs the git-ignored test_assets/ + test/fixtures/*.p12 copied into a worktree);
   prod AAB from ae5fa5c builds and is signed with the upload key (versionCode 2: validation only).
0000. **Every-tool phone QA on the Xiaomi — done for everything except cloud drives** (owner 2026-10-19 "test evrytool").
   Log `docs/qa_xiaomi/PROGRESS.md`: 29 rows PASS (the never-tested rows + core tools + cloud AI / Web → PDF on Wi-Fi);
   3 bugs fixed, host-tested, re-checked on the phone and merged to master 2026-10-20 (Office → PDF note, snackbars with an
   action never closed — Flutter 3.47 `persist`, invalid PDF refused silently in the document picker). Open: cloud-drive
   sign-ins with the owner; the ~45 rows that passed on the S24 FE were not re-run on the Xiaomi. Helpers:
   `docs/qa_device/tools/open_tool.py "<tool>" <file>`; HyperOS drops some taps (retry; 110 ms presses help).
00. **Firebase moved to hanoonlabs@gmail.com; Microsoft sign-in, OneDrive, Dropbox configured (2026-10-12).** Worker
   redeployed with FIREBASE_PROJECT_ID `pdf-nova-24819` (version de75463a). Next: a QA
   APK (uninstall the old-key app first) to try Email / Google / Microsoft sign-in and Google Drive / OneDrive / Dropbox
   on the phone. Microsoft work/school accounts may be refused (unverified multitenant publisher); personal ones work.
   Facebook: PARKED (2026-10-12) — Meta wouldn't register the owner as a developer (Accounts Center SMS "temporary
   error" for Tunisian numbers on several accounts, card declined). When it works: owner finishes the developer
   sign-up, then follow `docs/round9/OWNER_CLOUD_AUTH.md` §3 with key hash `VlDi0hsYAH00grkC7B9zM02wVb8=` and Firebase
   redirect `https://pdf-nova-24819.firebaseapp.com/__/auth/handler`; the button says "Configuration required" until then.
0. **Open round: full device QA on the real phone** (owner request 2026-10-12, full text `docs/qa_device/OWNER_REQUEST.md`;
   working log `docs/qa_device/QA_LOG.md`; **report `docs/FULL_DEVICE_QA_REPORT.md`** — verdict NOT READY only because
   parts are still untested, no open bug). Owner cap for this round: "stop at 98 % weekly usage"; paused at 94 % when the
   phone locked itself (2026-10-12 ~16:35). Full host suite after the fixes: 1078 passed / 46 skipped / 19 failed = the
   18 known scanner_planar goals + the flaky fps test (no regression). Owner decision open: Remove blank pages flags a
   very faint real scan as blank (smart level treats < 60-level marks as bleed-through) — bias toward keeping?
   12 bugs found, all fixed, verified on the phone and committed (QA-001…012: TOC/Compress/Split on named-destination
   outlines, French zero plurals, viewer scrubber / search / double tap, page canvas vs system font scale, highlight on
   scans, pinch hint covering placed objects, scanner Done → fresh scanner, OCR'd scans stay in Scans, Translate result
   scrolled into view, Files label). Covered: §0–17, 23, 24, 27, 29/30 (Word), 33/36/39 (scanner import with the Desktop
   images), 18, 19, 25 (rotate/delete), 26, 29/30 (Excel), 41, 43, 44 (Translate), 45/46 (Free ads with a QA_FREE +
   sample-ads build), 51, 52, 55, 56.
   QA APK with every fix (Pro QA flavor): `dist/PDF-NOVA-1.0.0-qa-arm64.apk`, installed on the phone.
   **The owner uses the phone during QA**: `docs/qa_device/tools/qa.py` refuses input unless PDF NOVA (or a picker /
   permission dialog it opened) has focus, never while an ad is in front, and closes the keyboard before swipes; never
   open the notification shade (private notifications). **On "proceed":** check usage; confirm the phone is free; run
   the report's "Remaining work" list, then the final clean build (§67) and update the report. Never run a `flutter`
   command while an APK builds. Owner-only: sign-ins (email / Google / Microsoft), cloud-drive OAuth, real-camera paper.
1. Check weekly usage (`get_usage`, "Weekly · all models"); stop and save at the owner's cap (90 % for rounds 12–14).
   APKs (owner, 2026-10-12): don't build one for the owner unless asked; emulator builds for your own checks are fine.
000. **Round 19 — code done + host-tested; phone-tested 2026-10-19 on a Xiaomi Redmi Note 13 (all 5 items PASS); the 3
   app-side findings fixed and re-checked on the Xiaomi 2026-10-19 (master 0f82ee0, QA APK installed; all PASS) — sheets and the Help / About / Privacy pages keep
   their buttons above a 3-button navigation bar, viewer dock labels fit at font scale 1.1, an edited OCR line's outline
   fits the new words; intro stays full screen (owner 2026-10-19: the ~0.3 s mid-zoom clip of "NOVA" is accepted); web: English legal URLs stay English, live 2026-10-19; /fr header logo not reproducible)** (owner 2026-10-15; request `docs/round19/OWNER_REQUEST.md`,
   log `docs/round19/PROGRESS.md`). Fixed rotated OCR-text editing ("610" → "6100" white on blue reading up the page:
   digits sized as capitals, weight matched on digits, the line's ground carried under new letters that leave it), a
   true full-screen intro (BoxFit.cover, edge to edge), viewer main action Edit PDF (Annotate under More), Restore
   Purchases for signed-in accounts only, Night reading under Keep screen awake, and legal links in the app's language
   (`lib/core/utilities/legal_links.dart`, routes `/{fr,ar,es,de,it}/privacy|terms` verified live). Full suite
   2026-10-15: 1129 passed / 46 skipped / 21 failed = 18 known scanner_planar goals + pre-existing editor e2e "OCR
   fallback path" + settings_order_test (old layout; updated, passes) + round8 #46 (passes alone, load-flaky).
   Web blocker: the localized legal routes exist but their legal body text is English on the live site (web branch
   `legal-pages-i18n` not deployed). **On "proceed":** phone on USB → QA APK → check PROGRESS.md "Open / next" (intro
   from a cold start, viewer Edit PDF, Restore Purchases signed out/in, legal pages ar/fr/en, the owner's Lumia 610 → 6100).
00a. **Round 18 OPEN — OCR once + rotated / light-on-dark scans** (owner 2026-10-13: OCR asked again on reopen and
   after scanning with OCR; edits not showing; rotated text gets horizontal letters; the Lumia 610 box destroyed).
   DONE 2026-10-14 and verified on the phone (QA APK 17:34 installed): OCR kept on disk + restored on open (cache or the
   file's invisible layer; saved PDFs carry the layer, replacing an old one); light-on-dark text; sideways text (quarter
   turns) incl. layers; "Relancer l'OCR" button; tap no-op fixed. 2026-10-15: lines tilted off a quarter turn (≥ 2°)
   read, patched and layered in their own upright frame (resampling only the changed pixels); host-tested at 8/20/35°;
   an edited line's search layer is now written word by word (level, sideways, tilted), so a saved PDF reopens with
   that line's words and a second edit stays minimal (host-tested; in the QA APK of 2026-10-15 13:55, not yet tried on the phone);
   QA APK built (`dist/`), phone test on a tilted packaging photo still open (phone was not on USB). Open items: `docs/round18/PROGRESS.md` "Open / next". **On "proceed":** continue PROGRESS.md "Next"; plan in
   `docs/round18/PLAN.md` (root causes found: in-memory-only OCR caches never consulted on open; invisible OCR layer
   ignored by Edit Text; dark-ink-on-paper assumption ⇒ white-on-blue text destroyed; horizontal-only geometry) and
   do its steps in order; request `docs/round18/OWNER_REQUEST.md`; test on the phone at the end.
0a. **Round 17 (OCR edit = only what changed) — code done + host-tested, phone test OPEN** (`docs/round17/PROGRESS.md`,
   request `docs/round17/OWNER_REQUEST.md`). An edit of a recognised line now redraws only the words it changes, each in
   its own look (per-word size / weight / italic / ink); an added ending keeps the word's scanned letters; the words
   after shift as scanned pixels; a smaller line nested in the edited box is protected; Save leaves every other pixel
   of the scan untouched. **On "proceed":** phone on USB (`adb devices`), build the QA APK (command below; uninstall
   an old-key app first), then on the owner's packaging scan: OCR → "opalia" → "opaliaa" → Save as new PDF → reopen →
   crops before/after; the owner's definition of done needs this step. Not built: glyph-shape font matcher over the
   library, confidence score, QA diagnostics overlay, finer selection.
   Second pass (same day, owner "make sure works perfectly", more screenshots): new letters calibrated on the scanned
   word they replace (size / baseline / width / softness / weight / ink), paper fill keeps the photocopy haze (no white
   box), editor shows the exact saved image; checked on fixtures built from the owner's own form and packaging scans
   (`docs/round17/real_scans_before_after.png`). Paused at the 98 % weekly cap; phone test still the next step.
1a. Round 16 is **done** (`docs/round16/PROGRESS.md`): OCR edits on scans keep the scan's look in the editor too
   (no paper box / app font: the canvas draws the same pieces Save writes, letters moving live with a drag), the
   file keeps it on rotated pages (flat patch deleted), overlapping OCR boxes never damage a neighbour's letters,
   the patch is pixel-exact, no ghost where words were. Host-tested on a fixture like the owner's form. Open: the
   owner's own scanned form on the phone with the next QA APK (not built: owner).
1b. Round 15 is **done** (`docs/round15/PROGRESS.md`): faster scanning — camera photo capped at ~12 MP (the S24 FE
   could deliver 50 MP), photos decoded / turned / resized / saved natively by Android (`ScanImages.kt`, channel
   `scanDecode`; the Dart decoder stays as fallback), camera frames the scanner drops no longer copied to Dart.
   Emulator A/B, same 9 MP photo: shutter-to-corner-screen 9.0 s → 4.2 s; Java GC with the camera open 23 → 4 per
   10 s. Clean-up audit: no unused dependency or dead file; APK size = features (ship an AAB). Open: check the
   speed on the phone (QA builds log `[scan] takePicture / prepared / export page` timings to logcat).
2. Round 14 is **done** (`docs/round14/PROGRESS.md`): the scanner hands over to Google's ML Kit scanner for objects —
   automatically (aimed coloured / dark object held ~0.75 s, Google's module ready) or with the "Google" button right
   of the shutter. Emulator: button shown, trigger fired on the owner's red-card photo; Google's own screens never
   opened there (its module can't download on this emulator). Open: try it on the phone (objects AND documents), then
   decide whether the thresholds need tuning (numbers in PROGRESS.md).
2b. Round 13 is **done** (`docs/round13/PROGRESS.md`): OCR edits on scans keep the scan's look (host-tested on the
   exported file); scanner audit found no proven-dead code (nothing removed). No APK was built (owner: "don't build
   the apk"). Open: try an OCR edit on a real scanned form on the phone / emulator with the next QA APK.
3. Round 12 (`docs/round12/PROGRESS.md`): code done + host-tested; open: emulator / phone UI check of the scanner row,
   colour rows and sign-in buttons; real Facebook / Microsoft sign-in once the owner has created the apps (below).
3. Scanner decision: made (round 14, "mix"): ours stays, Google takes over for objects. Still open: Play Console Data
   safety entry for ML Kit (below, owner item 9).
4. With the phone on USB: phone QA of rounds 11–12 (scanner UI, Edit Text preview + export, colours, sign-in).
5. Without the owner: launch-readiness TODO list (roadmap step 2).

## Where things are
- Project `C:\claude\app-pdf-nova` (SSD; renamed from `C:\claude\paperly` 2026-10-15, older docs still say paperly). `F:\claude\paperly` and `F:\dev\*` are old backups on a failing disk — never work
  there; deleting them (~59 GB) still needs the owner's OK. Package `pdf_nova`; app id `com.pdfnova.app`, QA flavor
  `com.pdfnova.app.qa` (Pro unlocked only there).
- Toolchain: `export PATH="/c/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"` (Git Bash); `dart format` width 200.
- Backend: Cloudflare Worker `pdf-nova-api` (`backend/worker`, D1 `pdfnova-vault`) at
  `https://pdf-nova-api.paperly-api-worker.workers.dev`. Deploy `cd backend/worker && npm test && npx wrangler deploy` —
  the owner approves every deploy. AI = Groq (`GROQ_API_KEY` set), Workers AI fallback; hourly AI caps in D1 (30 per
  user, 3000 global; deployed version e3477ce8). In PowerShell use `npx.cmd`; paste secrets with right-click or
  Ctrl+Shift+V (Ctrl+V stores an invisible character).
- Firebase project `pdf-nova-24819` (number 736557463417) in **hanoonlabs@gmail.com** = Chrome **`/u/2/`** since
  2026-10-30 (was u/3; u/3 is now another person's account, mahdi bejaoui — never use it). The old `pdf-nova-2e8ae` in
  mobilenweb.innova = u/1 is abandoned: that account can't pass Google's mandatory 2-step verification; its users /
  data did not move. u/0 (kamar.benarbia) is another person's account: never use it.
  Providers Email/Password, Google, Microsoft. Build values in git-ignored `config/firebase_{qa,prod}.json` (old ones in
  `config/firebase_*.old-2e8ae.json`); re-read from Firebase > Project settings and Google Cloud > Credentials if lost.
- Microsoft Entra app "PDF NOVA" (nazgoulmt@outlook.fr, Default Directory, no Azure subscription → nothing billable),
  client id `37cd7f62-5ff9-476b-8ced-de745f326af1` = `PDFNOVA_MS_CLIENT_ID` (OneDrive) and Firebase's Microsoft
  provider (client secret only in Firebase; renew before it expires 2027-10-12). Dropbox app "PDF NOVA" (Development
  status: only the owner can connect until "Apply for production"), key `PDFNOVA_DROPBOX_APP_KEY`.
- Signing (new key 2026-10-12, owner's choice "A"): upload key `C:/Users/NazGouL/.paperly/keys/pdfnova-upload-2026.jks`
  (alias `upload`, password in `android/key.properties`), SHA-1 `56:50:E2:D2:1B:18:00:7D:34:82:B9:02:EC:1F:73:33:4D:B0:55:BF`.
  The old `paperly-upload.jks` (SHA-1 D7:6B…, properties in `.paperly/keys/paperly-upload.key.properties`) and the
  machine debug key (46:1F…) are owned by the old Firebase project's OAuth clients → no Google sign-in with them. An
  app signed with the old key must be UNINSTALLED before installing a new-key build (`install -r` fails: signature).
- Devices: phone Samsung S24 FE SM-S721B, Android 16, adb serial `R5CX92TT0VB`; extra users 95 (Dual App) and 150 (Secure
  Folder) → `adb install --user 0 -r …`, `pm … --user 0`; never change the phone's settings without asking. Emulator
  `Paperly_API35` (x86_64, google_apis, PIN 1234; `adb shell svc power stayon true`).
- Second phone (2026-10-19): Xiaomi Redmi Note 13 `23124RA7EO`, adb `9dabaeae`, HyperOS/Android 15, 3-button nav, French,
  font 1.1. `adb install -r` and adb taps work since the owner enabled "Install via USB" + "USB debugging (Security
  settings)" (2026-10-19). `qa.py`: `SER=9dabaeae`; set `MSYS_NO_PATHCONV=1` in Git Bash.

## Builds and test status
QA APK (deliver with SendUserFile):
```
flutter build apk --release --flavor qa --target-platform android-arm64 --obfuscate --split-debug-info=build/symbols \
  --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev --dart-define=PDFNOVA_AI_MAX_CHARS=9000 \
  --dart-define=PDFNOVA_ADMOB_REWARDED_ID=ca-app-pub-3940256099942544/5224354917 \
  --dart-define=PDFNOVA_ADMOB_INTERSTITIAL_ID=ca-app-pub-3940256099942544/1033173712 \
  --dart-define=PDFNOVA_ADMOB_NATIVE_ID=ca-app-pub-3940256099942544/2247696110 \
  --dart-define=PDFNOVA_ADMOB_NATIVE_PANEL_ID=ca-app-pub-3940256099942544/2247696110 \
  --dart-define=PDFNOVA_ADMOB_INTERSTITIAL_OCR_ID=ca-app-pub-3940256099942544/1033173712 \
  --dart-define-from-file=config/firebase_qa.json
```
Copy `build/app/outputs/flutter-apk/app-qa-release.apk` → `dist/PDF-NOVA-1.0.0-qa-arm64.apk`. First delete
`android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` if it mentions integration_test; never build
while `flutter test` runs; `--split-per-abi` fails (build each `--target-platform` separately); test ad ids only in test builds.
- Ads QA: drop the five `PDFNOVA_ADMOB_*_ID` defines, add `--dart-define=PDFNOVA_QA_FREE=true` (real units in test mode;
  QA phones are registered test devices in `AdConfig.requestTestDeviceIds`). While real units have no fill:
  `--dart-define=PDFNOVA_QA_SAMPLE_ADS=true` (qa only: Google sample units).
- Production: `flutter build apk|appbundle --release --flavor prod --target-platform android-arm64 --obfuscate --split-debug-info=build/symbols
  --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev --dart-define=PDFNOVA_AI_MAX_CHARS=9000
  --dart-define-from-file=config/firebase_prod.json`.
  `--obfuscate` since 2026-10-26 (audit SEC2-11; first used on the next QA APK — check it there before a prod upload). After
  every Play upload copy `build/symbols/` to `dist/symbols/<versionCode>/` (git-ignored, back it up): without the
  matching symbols Dart crash traces from Play / the support-mail error log can't be read (`flutter symbolize`).
- Status 2026-10-26: `flutter test` skips the 19 known quality goals (tag `goal`, `dart_test.yaml`; run them with
  `flutter test --run-skipped --tags goal`), so a red suite is a regression. CI (`.github/workflows/ci.yml`): analyze +
  migration test + Worker tests on every push.
- Status (2026-11-22, round 24, branch only): `flutter analyze` no issues; `splice_save_fidelity_test` 18/18,
  `exact_edit_fidelity_test` pass; the 48 other editor / PDFium-engine test files pass (341 in one batch, the 12 batch
  failures — an intermediate build's widget-test hang cascade, 2 load timeouts, a missing git-ignored fixture — pass on
  rerun, 55/55). QA APK built (arm64, obfuscated, 89.6 MB). No device run.
  Exact moves follow-up (2026-11-22): analyze clean; splice suite 20/20; 15 editor / exact files 245 passed + the pypdf
  reader test (30 s load timeout in the batch) passes alone. The r24 QA APK predates exact moves.
- Status (2026-10-12, round 16): `flutter analyze` clean on the changed areas; OCR-edit, editor-preview and inspector
  suites pass (`docs/round16/PROGRESS.md`). Full host suite last run 2026-10-11 (round 13): 1068 passed / 46 skipped / 18 failed — all 18
  are the strict scanner real-photo / synthetic-object goals in `scanner_planar_test` (progress_scan.md, not regressions).
  `edge_detect_robust` "fps budget" is flaky at its 100 ms limit on this PC. Last QA APK: 2026-10-13 11:39 (everything up
  to round 17's second pass: OCR edits redraw only changed words, calibrated on the scan), `dist/PDF-NOVA-1.0.0-qa-arm64.apk`,
  89.2 MB, given to the owner (desktop app; over the 30 MB phone-relay limit); not yet tried on the phone. Build gotchas:
  `flutter build` once failed with "'pwsh' n'est pas reconnu / Unable to determine engine version" (transient; the retry
  built); the build rewrites `lib/l10n/generated` with LF line endings (committed: CRLF) — `git checkout -- lib/l10n/generated`.
- Device tests: select what to rerun with `python tool/affected_tests.py --ledger` / `--flows` (`docs/round8/qa/LEDGER.md`);
  runners `docs/round9/qa/run_r9_device.sh` (`OUT=<dir> [DARK=true] [NAME=<flow>]`, `DEVICE=R5CX92TT0VB` for the phone).

## Standing rules (owner's)
- Never hardcode OpenAI/Anthropic/Gemini or any private key; no client secrets or cloud passwords in the APK.
- Never test with production ad ids. Never auto-save contacts without permission. Keep the Free operation-limit system
  exactly as is. Pro expiry never deletes user content. UNLOCK PDF must NOT be active. No permanent Pro bypass in
  production (Pro unlock only in the QA flavor).
- No fake features, connected accounts, AI results or social buttons: "Configuration required" when ids are missing.
- Cloud Processing ON ⇔ Offline Mode OFF; signing in or connecting a drive never turns Cloud Processing on.
- Never delete original documents, exports, signatures, templates or other user files; keep offline OCR data.
- Scanner on-device only; CamScanner is a quality benchmark only (no code, assets or branding copied).
- Intro: muted, at most 2.75 s. Never claim something works unless it was tested end to end.

## Current state (principal)
- Round 20: opens DOCX / XLSX / PPTX / TXT from other apps (converted on the phone); Translate can keep the PDF's
  layout (on-device); scan review has a magic eraser (`docs/round20/PROGRESS.md`).
- Product: PDF suite — reader, 17 page tools on one shared canvas with side page navigation (Save/Apply only after a
  real change; new tools reuse `DocumentCanvas`, `ToolScaffold(dirty:)`, `PreviewFirstLayout`, `ObjectControls`), Edit
  PDF / Edit Text, scanner (6 modes), on-device OCR, Office↔PDF conversion, AI tools via the Worker, Vault Sync (E2EE,
  account-bound), cloud drives, optional accounts, Free/Pro with operation limits, ads. Per-tool status: `docs/TOOL_STATUS.md`.
- Scan speed (round 15): photo ≤ 4096 × 3072 (vendored CameraX patch 2); native decode for capture, review previews,
  the quality check and export (`decodeScanNative` / `prepareDecoded` / `processScanFile` / `assessScanFile`);
  frame gate `AndroidCameraCameraX.wantsFrame` (patch 3). QA-only A/B switch: an empty file `qa_dart_decode` in
  /sdcard/Android/data/com.pdfnova.app.qa/files forces the old Dart decoder. Remaining cost after the shutter:
  detection + refinement (~2.5 s on the emulator); export stages unchanged.
- Scanner (`docs/SCANNER_ARCHITECTURE.md`): multi-cue planar detector (lines, colour, segmentations, scored candidates)
  + full-resolution refinement; AUTO colour profile (paper / colour document / object) with Object override; live dashed
  outline until ready; QA diagnostics. Documents are good (light-desk page, owner notebook 3.3 %). Objects held over a
  busy desk remain weak: 10 owner photos (`test_assets/scanner_real/`, git-ignored; labels copied in progress_scan.md)
  → 3/10 right on capture, 4/10 live; the hand-tuned scorer cannot tell a rectangle printed on an object from the object,
  or a plain desk patch from paper (9 attempts measured and reverted). Also open: a false paper-clip removal offer
  ("Trombone") on a real desk scan (round 10, `scan_objects`). Tool: `PDFNOVA_REAL_DIAG=1 flutter test
  test/core/scanner_real_diag_test.dart`. **Google hand-over (round 14, all builds):** Google's ML Kit scanner
  (`google_mlkit_document_scanner`, base mode) → our review + AUTO processing. (a) "Google" button right of the shutter
  (document, batch, receipt, business card, whiteboard; not ID / double-sided / book / retake); (b) automatic in the
  single-page modes when the live leading outline is an aimed object (`lib/core/scanner/scene_check.dart`: AUTO's
  object rule + centre within 20 %) held still for 5 frames, only if Play services reports the module ready
  (MainActivity `googleScannerReady`, which also requests a background download), once per scanner visit. Measured
  (`test/core/scanner_switch_test.dart`): 0 / 16 documents, 0 / 10 bare desks, 8 / 9 synthetic objects, 5 / 10 owner
  object photos (white boxes / white tables stay ours → the button).
- Edit Text: style-preserving edits (export keeps family / size / weight / colour / baseline; font resolver EXACT →
  MATCHED twin → FALLBACK) and, since round 12, a preview that IS the export: PDFium renders the edited line with the
  same code as Save (`renderTextEditPreview`). Font library 40 families / 309 faces (41 fonts from raw.githubusercontent.com).
  OCR lines on scans (round 13, `scan_patch.dart`): the edit is written INTO the scan on its own pixel grid — a move
  pastes the scanned letters themselves, an edit draws the new words in the inferred style + sampled ink + scan
  softness; only the letters are inpainted (borders / rules kept, paper grain restored); invisible search layer
  follows. Round 16: rotated pages too (no flat patch any more); the editor draws the same pieces
  (`PdfiumPage.patchRecognized` → paper with the letters taken out + letters layer, `TextEditPreview.letters`) —
  never a paper box or an app font — and moves the scanned letters live while dragging; neighbouring OCR boxes
  that overlap (`RecognizedLine.neighbours`) are protected by ink connectivity, in the patch and in the style read.
  Round 17: minimal edits — `editSpan` picks the words a text change touches; only those are inpainted and retyped
  (in the word's own style when it differs from the line: `RecognizedLine.words`, italic from stroke slant); unchanged
  words keep their pixels (`ScanPatch.still` for in-place saves), later words shift as scanned pixels; lines nested
  inside the edited box are kept (`markNested`). Whole-line retype remains for Arabic, inspector style overrides, wrap.
- Appearance: background and tint as compact scrolling swatch rows + "More colours" picker (custom colours persisted);
  default background "Rose poudré" (blush); generated tints keep white text ≥ 4.5:1.
- Accounts / cloud: Firebase Auth — email, Google, Microsoft (Firebase hosted flow, flag `PDFNOVA_MICROSOFT_SIGNIN`),
  Facebook (Facebook Android SDK → Firebase credential, vendored `third_party/flutter_facebook_auth`, defines
  `PDFNOVA_FACEBOOK_APP_ID` / `_CLIENT_TOKEN` decoded by Gradle into the manifest). Each provider says "Configuration
  required" until configured; linking never merges on an e-mail alone. Tested with fakes / the Auth emulator only; no
  real provider sign-in yet. Drives (Google Drive, Dropbox, OneDrive): real REST + PKCE + secure storage, "Configuration
  required" until the owner's client ids exist. Dropbox configured 2026-10-12: Dropbox app "PDF NOVA" (Scoped, Full
  Dropbox, Development status = owner only; 4 scopes + both redirects), key `PDFNOVA_DROPBOX_APP_KEY` in the gitignored
  `config/firebase_qa.json` + `firebase_prod.json`; first real connect not yet confirmed by the owner.
- Ads: AdMob app + 4 real units (`AdConfig`, gradle `realAdmobAppId`), SSV live on the Worker (`docs/ads/`). Real units
  serve nothing until AdMob approves the account and the app is linked to its Play listing; the end-to-end rewarded
  flow (D1 `ad_reward_transactions` row `verified`, claim granted) is still unproven. Set `REQUIRE_AI_UNLOCK="true"`
  only after `PLAY_SERVICE_ACCOUNT_JSON` / `PLAY_PACKAGE_NAME` exist.
- Branding: logos via `tool/branding/make_logo.py` → `dart run flutter_launcher_icons && dart run flutter_native_splash:create`.
  Intro = the owner's light/dark videos (2026-10-11), 1.00–3.75 s, muted, letterboxed on #DEE0E6 / #01040D (= native splash
  colours); Android 12+ splash follows the in-app theme.
- Conversion: Office→PDF fidelity docx 0.77–0.91 / pptx 0.96–0.97 NCC; Arabic via Noto Sans Arabic ExtraCondensed (OFL).
  Known limit: an xlsx formula saved without a cached value prints empty.
- Security: `docs/SECURITY.md` (rounds 9–11 reviewed; Office zip-bomb guard; AI caps).

## What the owner must provide (cannot be done from code)
1. Microsoft: (a) sign-in — Entra app "Accounts in any organizational directory and personal Microsoft accounts", Web
   redirect `https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler`, a client secret, then Firebase > Authentication >
   Microsoft enabled with that client id + secret; build with `--dart-define=PDFNOVA_MICROSOFT_SIGNIN=true`. (b) OneDrive —
   public client, redirects `com.pdfnova.app.oauth://callback` and `com.pdfnova.app.qa.oauth://callback` →
   `PDFNOVA_MS_CLIENT_ID`, Graph delegated `offline_access User.Read Files.ReadWrite` (no `Sites.Read.All` on mobile).
   Blocker (2026-10-12): the owner's Microsoft account has no Entra directory ("No directories found"; apps outside a
   directory are deprecated) → needs a free Azure account first (card verification, no charge); the owner chose
   Dropbox instead for now. Once a directory exists, the registration can be done in the browser.
1b. Facebook: Meta app (Consumer, Facebook Login), Android platform with packages `com.pdfnova.app` +
   `com.pdfnova.app.qa`, class `com.pdfnova.app.MainActivity`, key hash `VlDi0hsYAH00grkC7B9zM02wVb8=` (upload / QA
   key since 2026-10-12) + Play App Signing's hash; permissions public_profile + email; Firebase >
   Authentication > Facebook with App ID + App secret; build with `PDFNOVA_FACEBOOK_APP_ID` + `PDFNOVA_FACEBOOK_CLIENT_TOKEN`.
2. ~~Dropbox app key~~ done 2026-10-12 (see Accounts / cloud). Before public release: Dropbox **Apply for production**
   (Development status lets only the owner connect).
3. Google Drive: Drive API, OAuth consent screen + test users, Android OAuth clients for both package names / SHA-1s
   (`drive.readonly` is restricted → Google verification/CASA for production; alternative `PDFNOVA_GOOGLE_DRIVE_SCOPE=file`).
4. AdMob: account approval, link to the Play listing, GDPR message (Privacy & messaging); site pdf-nova.com with
   /privacy, /terms (linked by the app) and /app-ads.txt (line in `docs/ads/ADMOB.md`).
   **Legal pages LIVE 2026-10-14** on https://pdf-nova.com: /privacy (one policy for app + web), /terms,
   /delete-account (Play's account-deletion URL), /app-ads.txt. Publisher "individual developer based in France"
   (briefly "Innova Mobile & Web" on 2026-10-22, undone at the owner's request); contact `contact@pdf-nova.com`, help `support@pdf-nova.com` (both mailboxes exist). Web repo branches:
   `deploy-legal` (what is live: f8ad499, also website mail links tagged "[PDF NOVA website]") and `legal-pages-i18n` (for the web lead to merge); details at the top of
   `C:\Users\NazGouL\dev\wt\legal\docs\HANDOFF.md`. App: Help "Contact" and "Suggest a tool" mail support@ with
   subject "[PDF NOVA Android] ..." + app/Android/device/language footer (`lib/core/utilities/support_mail.dart`).
   Owner next: Play Console privacy URL + account-deletion URL `https://pdf-nova.com/delete-account` + Data safety;
   AdMob GDPR message.
   Checked 2026-10-12 (console, mobilenweb.innova@gmail.com): account still "en cours de validation" (not approved);
   payment profile complete; app PDF NOVA = "Examen requis · diffusion d'annonces limitée" until it is linked to its
   Play listing (needs the app on Google Play); 4 ad units active; app-ads.txt not set up.
   **2026-10-22: the AdMob account application was REJECTED** — e-mail "État de votre demande d'inscription à AdMob"
   (admob-noreply@google.com, 2026-10-15) to mobilenweb.innova@gmail.com: "ne répondait pas aux critères … nous ne
   pouvons pas accepter votre demande", no reason given. The console home still says "en cours de validation" (stale);
   Policy center: no issues; payment profile: France, account type **Organisation**, name "Innova Mobile & Web",
   address as entered looks incomplete ("plaisir 12 rue LS, 78370 PLAISIR"); no identity check pending; signed up
   2026-09-25. Likely causes (Google gives none): no published app to review; an Organisation profile that must match
   a registered business; the incomplete address; and two Google publisher accounts for one owner (AdMob/AdSense
   pub-3889070640803851 in mobilenweb.innova = Organisation, website AdSense pub-5253905403745879 in hanoonlabs =
   personal; Google allows one per publisher; the Play developer identity verification also runs in hanoonlabs). An Organisation
   profile needs a registered company (Kbis + representative's ID, name/address matching exactly) at identity
   verification, and the account type can't be changed — without a company, close it and use ONE individual account
   for app + website. Owner 2026-10-22: Innova Mobile & Web is NOT a registered company → AdMob moves to
   **hanoonlabs@gmail.com** (Chrome `?authuser=2`). State 2026-10-22: AdMob account created there (same AdSense
   pub-5253905403745879 as the website = one publisher id), "pas encore approuvé", no app yet; payment profile France,
   **Particulier**, name SABER BENARBIA "en cours d'examen", address only "Plaisir, 78370 Plaisir" (NO street — owner
   must complete it, must match the ID), phone empty. Website AdSense site pdf-nova.com "En préparation", ads.txt
   "Introuvable" as of its 10-17 crawl (file is live and correct now). Third AdSense account seen:
   kamar.benarbia@gmail.com (Chrome u/0) pub-8634838226515874 — a duplicate if it is the same payee (owner to check).
   Done 2026-10-22 (owner request "move the pdf nova from old admob account to new one"): app PDF NOVA + 4 units
   created in hanoonlabs (ids in `docs/ads/ADMOB.md`; rewarded units with the SSV URL, validated by AdMob's test
   callback), ids switched in `AdConfig`, gradle `realAdmobAppId`, Worker `wrangler.jsonc` `ADMOB_REWARDED_UNITS`
   (+ its test); pdf-nova.com/app-ads.txt → pub-5253905403745879 (web `7c8fb7d`). Worker deployed 2026-10-22 (owner OK),
   version 63b7c5ea, `npm test` 56/56; live vars list the new rewarded units. End-to-end SSV with a real ad still
   unproven (units serve nothing until the account + app are approved).
   GDPR message "PDF NOVA GDPR" published 2026-10-22 (docs/ads/ADMOB.md). AdMob payments phone set 2026-10-22 (+33 6 40 75 41 60, from Play Console contact; re-added after the owner's
   address edit cleared it). AdMob address now "Plaisir 8 RUE MICHEL ANGE, 78370 Plaisir" (owner); its editor would not
   open for Claude (3 tries); owner decided to keep it (harmless). The same address now shows in Play Console (shared
   payment profile). Open owner check (parked 2026-10-22): payee name "SABER BENARBIA" must match the ID letter for
   letter (old account / Play contact use "Sabeur"). If AdMob refuses again: fix, then resubmit the SAME hanoonlabs
   account — never open another publisher account. Checked 2026-10-29: the owner's repeated "Votre compte n'a pas été
   approuvé / Vous devez résoudre certains problèmes" screen is the OLD mobilenweb.innova AdMob (`?authuser=1`), asking
   to close the duplicate; don't resubmit it. The real hanoonlabs account (`?authuser=2`) shows no problem: "en cours de
   validation", payment profile complete, units set up; only open step is linking PDF NOVA to its Play listing (needs
   the app public). Owner asked to close the old account (2026-10-29): NOT possible from the UI — the rejected
   mobilenweb AdSense pub-3889070640803851 (€0) opens only Accueil/Rapports/Paiements; "Informations sur le compte"
   (where "Fermer le compte" lives) redirects to home, and its AdMob shows only the duplicate screen (no Paramètres).
   kamar.benarbia's AdSense pub-8634838226515874 (€0) shows the same limited menu. Play Console (Hanoon LABS,
   personal, id 7787377970175235963): identity documents uploaded 2026-10-22, **identity verification APPROVED
   2026-10-23** (owner), contact phone verified. **App created 2026-10-23 with package `com.pdfnova.android`**
   (`com.pdfnova.app` was taken on Play; prod flavor id changed, QA keeps `com.pdfnova.app.qa`; Firebase app + SHA
   added, prod config updated; AAB rebuilt in `dist/`). Store listing EN + FR saved as draft (text
   `docs/play/STORE_LISTING.md`, graphics `C:\claude\app-pdf-nova\dist\play\`, scripts `tool/play/`). App content:
   **all setup tasks complete 2026-10-23** (10/10 App content, store settings, listing EN + FR; reviewer login
   kamar.benarbia@finacorp.net). Listing + release notes in all 6 app languages (es-ES and es-419). AAB 1 (1.0.0)
   uploaded by the owner; internal-testing release drafted with notes, NOT rolled out (no testers yet); Play
   app-signing SHA-1 52:F5:E2:…:2F:A7 / SHA-256 83:32:A9:…:F7:C3 added to Firebase. Testers: e-mail list "PDF NOVA testers"
   (11: emnaabbes29, kamar.benarbia, balrogmt, mobilenweb.innova, sabeur.benarbia, trabelsihaithem172, nazgoultv,
   importationmohamed106, zamen.nazgoul, sabeur.bartouli, aroua.benarbia @gmail.com; nazgoulmt@gmail.com does not exist). **Internal test LIVE 2026-10-23**
   (opt-in https://play.google.com/apps/internaltest/4701613575939440659). **Closed test (Alpha, all countries,
   feedback support@pdf-nova.com) + listing + app content APPROVED and LIVE 2026-10-23 17:38** (review took hours; opt-in https://play.google.com/apps/testing/com.pdfnova.android).
   **2026-10-24 ads + purchases don't work in the test** (owner): AdMob account still unapproved, and AdMob can't link
   a test-only app (its Play search finds nothing until the app is public), so ads can't fill. **Purchases set up
   2026-10-24:** merchant account (business Hanoon LABS, statement name PDF NOVA, support@pdf-nova.com), products ACTIVE
   and read back via the API: `pdf_nova_pro_monthly` base plan `monthly` P1M $2.99, `pdf_nova_pro_yearly` base plan
   `yearly` P1Y $19.99, one-time `pdf_nova_pro_lifetime` purchase option `lifetime` (backward compatible) $39.99, local
   prices auto-converted; license testers = the "PDF NOVA testers" list, RESPOND_NORMALLY (test purchases are free).
   Owner still: add a payout bank account (Profil de paiement → Mode de paiement) to receive revenue; optionally enrol
   in the 15 % service-fee programme (notification in Play Console, needs the owner to accept its terms).
   Done: no rewarded ad to show = free pass (tools + AI, build 1.0.0 (2));
   service account play-publisher@pdf-nova-24819.iam.gserviceaccount.com (key in the `.paperly\keys` folder as
   play-publisher.json; Play perms: testing tracks, financial data, orders/subscriptions) → Worker secrets
   PLAY_SERVICE_ACCOUNT_JSON + PLAY_PACKAGE_NAME (REQUIRE_AI_UNLOCK stays "false": the AI free pass is client-side);
   `tool/play/upload_bundle.py` uploads builds (notes in `docs/play/release_notes/`). Production needs 12+ testers
   opted in to the CLOSED test for 14 days in a row: add 1+ more (aim 14-15), every tester opens the opt-in link and installs. Exact steps: **`docs/play/APP_CONTENT.md`**. Then the mandatory closed test (12+ testers, 14 days) before production. When the app is live on Play, AdMob → Apps → PDF NOVA →
   App settings → link the store listing. The next release AAB must be built from this code (new app id).
   In the owner's Chrome: mobilenweb = `?authuser=1`, hanoonlabs = `?authuser=2`, u/0 = kamar.benarbia.
5. Play Console products `pdf_nova_pro_monthly / _yearly / _lifetime`; Worker secrets `PLAY_SERVICE_ACCOUNT_JSON` + `PLAY_PACKAGE_NAME`.
6. Rotate `GROQ_API_KEY` once (it was pasted in a chat); confirm 2-step verification on the Google account (Firebase).
7. Cloudflare card (R2) + budget alerts (Cloudflare, Groq, Firebase) + a rate-limiting rule; App Check: Worker deploy
   ("App Check / Play Integrity" at the top).
8. 2–3 cheap low-memory Android phones (or Firebase Test Lab). Optional: Adobe PDF Services / Gotenberg; Kaspersky
   exclusions for the build folders.
9. Play Console Data safety: declare Google's ML Kit document scanner (runs in Google Play services; may send usage
   / diagnostics data to Google). Open question: delete the F: backups?

Play bundle (rebuilt 2026-10-22 from master 5e9da1f with the hanoonlabs AdMob app id
`ca-app-pub-5253905403745879~1499686366`; the 10-15 one carried the dead mobilenweb id): `dist/PDF-NOVA-1.0.0-prod.aab`
(version 1.0.0+1, prod flavor, arm64 + x86_64 via `--target-platform android-arm64,android-x64`, signed with the
upload key SHA-1 56:50:E2…55:BF; production command in "Builds and test status"). The build rewrites
`lib/l10n/generated/*` with other line endings only (content equal): `git checkout -- lib/l10n/generated` after it. Estimated Play download on an arm64
phone ≈ 46 MB (the 138 MB file includes 53 MB of debug symbols Play keeps). `flutter build appbundle` ends with
"failed to strip debug symbols" although the bundle is stripped (symbols present in BUNDLE-METADATA; apkanalyzer run by
hand lists them): a false alarm of the tool check on this PC, the .aab is complete. Dart symbols: `build/symbols`.

## ★ LAUNCH ROADMAP (owner's goal: 30 million+ users; agreed 2026-10-10) — include whenever the owner asks "what's left"
1. Scanner: Google vs ours decided (round 14: ours + Google hand-over for objects); phone QA of both.
2. Launch readiness (code): DONE — AI caps in the Worker, Office zip-bomb guard, per-IP rate limits on account / vault
   routes (Cloudflare Rate Limiting bindings, 2026-10-15, Worker version 3aa4f4c2). Crashlytics deferred: Play Console
   Android vitals gives the crash-free rate for the staged rollout, and the privacy policy promises no crash SDK.
   App Check / Play Integrity: code + Worker monitor mode done 2026-10-30 (branch `claude/clever-moser-4c5256`);
   console registration done 2026-10-30; Worker deploy, then enforce = owner steps (top of this file). TODO: move the 41 library fonts to
   Cloudflare R2; Vault Sync blobs D1 → R2 (both need the owner's R2 card); a MEASURED performance pass on a cheap low-memory phone (cold start, memory
   peaks when scanning / opening big PDFs; capture ≈ 2.2 s and export ≈ 3.3 s on the PC; 88 MB APK) — fix only what
   the measurements show.
3. Owner steps: list above (R2, budgets, App Check, rate limiting, AdMob approval + Play link, test phones).
4. Gradual launch: closed test → open test → one country → staged rollout 1 % → 10 % → 100 %; continue only with
   crash-free sessions ≥ 99.5 % and AI cost per user within budget.
5. Only when growth needs it: split the accounts / rewards database, monitoring dashboards.
Why: editing, scanning, OCR and fonts run on the phone (scale freely); the known server upgrades (vault documents in D1,
one D1 for everything, AI cost, no App Check / rate limits, GitHub-hosted fonts, no crash reporting, APK size, little
device coverage) need no rewrite.
