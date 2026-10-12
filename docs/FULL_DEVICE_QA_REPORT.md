# PDF NOVA Full Android Device QA

Status of this report: **interim — the device pass is incomplete** (sections 0–17 + themes / startup / settings order
done; scanner, conversions, AI, ads, accounts, cloud and most page-organising tools not yet run on the phone). Every
row below says what was actually done; nothing untested is marked PASS. Working log with every detail:
`docs/qa_device/QA_LOG.md`.

## Test Environment
- Device: Samsung Galaxy S24 FE (SM-S721B), adb `R5CX92TT0VB`
- Android 16 (SDK 36), 1080 × 2340, density 450 (user override 420), **font scale 1.15**, system language French,
  system theme dark
- App: QA flavor `com.pdfnova.app.qa` 1.0.0-qa (versionCode 1), release arm64, test AdMob ids, new upload key,
  Firebase project pdf-nova-24819. QA flavor = Pro unlocked (no ads).
- APK tested: `dist/PDF-NOVA-1.0.0-qa-arm64.apk` (89.1 MB), last built from commit 1a87345 (all fixes below included)
- Date: 2026-10-12
- Fixtures: `/sdcard/Download/NovaQA/` (1/10/100/500-page PDFs, Word-made PDF with embedded subset fonts, scans EN/AR,
  blank-page test, damaged + fake PDF, docx/xlsx/pptx, owner Desktop photos, 3 object photos) — `docs/qa_device/tools/`

## Executive Summary
| | Count |
|---|---|
| Feature rows in the matrix below | 60 |
| PASS | 21 |
| FIXED → PASS (rows; they cover the 9 bugs) | 7 |
| PARTIAL (some sub-cases tested, all of them passed) | 9 |
| FAIL (open bug) | 0 |
| BLOCKED (needs the owner or external configuration) | 5 |
| N/A | 1 |
| NOT TESTED yet (time / usage budget, phone in use) | 17 |

- **9 bugs found, 9 fixed**, each reproduced, root-caused, fixed, rebuilt, reinstalled and re-tested on the phone,
  then committed. Severity: 2 HIGH, 6 MEDIUM, 1 LOW.
- 3 documented limitations (by design, not changed during QA) and 4 low cosmetic observations logged.
- Two pauses: owner "stop" (12:45), and the phone was used by a person during automated input (14:07 and 14:24) —
  input was stopped, the owner warned, and the QA helper now refuses to send input unless PDF NOVA has focus.

## Bugs Found and Fixed
| ID | Feature | Severity | Symptoms | Root cause | Fix | Retest |
|---|---|---|---|---|---|---|
| QA-003 | Table of contents / Compress / Split by chapters | HIGH | On a ReportLab-made PDF the TOC tool showed "1 page • Aucun chapitre" and an empty outline; the same files made Compress (light mode) and Split-by-chapters fail | Syncfusion throws a null-check error resolving named destinations stored in a flat /Dests name tree (a very common outline layout) | `readToc` reads the outline with PDFium (`loadOutline`), used by all three tools; host test with a hand-built named-destination PDF | PASS — "11 pages • 10 chapitres", each on its page |
| QA-007 | Edit PDF (Add Text) and every page-tool text preview | HIGH | At the phone's 1.15× font size the on-page text preview was 15 % larger than its frame and than the exported text (WYSIWYG broken) | page-content `Text` widgets inherited the system text scaler | the shared `DocumentCanvas` draws the page with `MediaQuery.withNoTextScaling` (a first attempt, registering the font face before measuring, did not fix it and was reverted) | PASS — frame = text, export unchanged |
| QA-002 | French localisation (all screens) | MEDIUM | "1 tâche trouvée" above "Toutes les tâches (0)"; any French count of 0 read "1 …" (files, pages, changes, zones…) | French CLDR puts 0 in the "one" plural; 60 French messages had a literal "1" in their `=1` branch | the branch uses the count placeholder ("0 fichier"); test `l10n_plural_test.dart` | PASS — "0 tâche trouvée" |
| QA-004 | PDF viewer | MEDIUM | The right-edge page scrubber never hid (outside reading mode) and covered the page's right edge at fit-width | shown whenever the chrome was | fades out 2.5 s after the last scroll / zoom / page change, back on interaction | PASS |
| QA-005 | Viewer search | MEDIUM | The search result landed under the floating action dock (INV-1050 on p. 50 invisible) | pdfrx stops scrolling once a match is 50 px inside the view | searcher subclass centres the match | PASS |
| QA-006 | Viewer | MEDIUM | Double tap did nothing | no handler (pdfrx has none by default) | double tap → 2.5× at the finger, again → width fit | PASS |
| QA-008 | Annotate (highlight / underline) | MEDIUM | A straight highlighter swipe on a scanned page saved an invisible highlight (Rect height 0) | the text-less fallback used the raw drag rectangle | at least a body line (14 pt) around the swipe | PASS — visible; file Rect 14 pt |
| QA-009 | Sign and every page canvas | MEDIUM | The "pinch to zoom" hint stayed full-size mid-page when the page was never touched; Sign's date (placed from a button) landed under it | the hint only collapsed on a touch seen by the canvas gesture recognizer | the hint parks in its corner after 4 s untouched (shared `PinchZoomHint`) | PASS — centred at 1 s, corner at 5 s |
| QA-001 | Files | LOW | "STOCKAGE DE L'APPAREIL (7.2 …" cut off at 1.15× font: free space unreadable | label and "Local only" each got half the row | Wrap: "Local only" drops to its own line when needed | PASS |

Commits: 778eda3, 6bb3f8f, 7f63d62, 4fe3d31, 4518a58, 1a87345 (plus docs). Automated checks after the fixes:
`flutter analyze` clean on every changed file; targeted suites pass (pdf_tools_sf, l10n_plural, files_controls,
large_pdf_viewer, editor_e2e, font_picker, focused_edit, object_controls, hf_preview, edit_text_preview,
round3, round9_editor_tools). Full suite not re-run (see Remaining work).

## Documented limitations (by design, not changed)
- OCR edit on scans: an edited line is redrawn in a generic serif / sans + inferred size, weight, ink (round 13 design);
  a specific family such as Georgia's old-style figures is not reproduced. Moving a line keeps the scanned letters
  pixel-identical.
- Redact: a redacted page is re-rendered as a 200 dpi image (guaranteed removal), so its remaining text is no longer
  selectable / searchable; other pages are untouched.
- Night reading filter inverts the whole viewer, so in dark theme the gutters between pages turn light beige (LOW).

## Low observations (not fixed)
- Annotate: the "Palm rejection" chip floats over the page's top-left corner and can cover a title (owner's round 9
  floating-controls design).
- Truncated labels at 1.15× font: viewer dock ("Dem…", "Parta…"), Redact mode tabs ("Texte / z…", "Recherc…"),
  recent-file metadata time.
- Viewer horizontal mode has no page snapping.
- Some tool panels change height when a tool is picked or Save appears, so the page shifts slightly.

## Feature Test Matrix
| § | Feature | Result | Evidence / note |
|---|---|---|---|
| 0 | Device detection, build, install | PASS | old-key QA app uninstalled with owner OK; new-key QA APK installed |
| 3 | Dark theme (all screens tested) | PASS | system dark |
| 3 | Light theme: Home, Files, Settings | PASS | contrast, cards, bars fine |
| 3 | System theme | PASS | app followed the phone's dark mode |
| 4 | Cold start + dark intro | PASS | 722 ms to first frame; dark splash → video ≈2.7 s → fade; no white flash; logo whole |
| 4 | Light intro | PASS | white splash → light video ≈2.8 s → light Home |
| 4 | Warm launch / resume | PASS | brought to front, no intro replay |
| 5 | Home (quick actions, search, import, recent 3 + See all) | PASS | tool search finds tools ("compress") |
| 6 | Tools: routing of all 63 tools | PASS | `routes.py`: 57 opened with a sample PDF, 6 scan modes route to the camera |
| 7 | Files: Recent 5 + Show more, sort, rename, details, duplicate, delete | FIXED → PASS | QA-001; QA-002 (counts) |
| 7 | Files: categories Scans / Converted / Signed, move, share | NOT TESTED | |
| 8 | Viewer: 100-page PDF, go to page, bookmarks, outline, thumbnails, horizontal, landscape, progress restore, night filter | FIXED → PASS | QA-004, QA-005, QA-006 |
| 8 | Viewer: selection, print, share | NOT TESTED | |
| — | Table of contents tool | FIXED → PASS | QA-003 |
| 9 | Canvas rules (page area, side nav dimmed at ends, fullscreen top-right, bounded hint, no Save/Apply on open) | FIXED → PASS | 10 tools checked (`dirty_check.py`); QA-009 |
| 10 | Edit existing text (standard font) | PASS | "…scrollingh": Helvetica 14, identical x / baseline per word, no duplicate |
| 10 | Edit existing text (embedded subset font) | PASS | Georgia Bold 24 navy → Gelasio Bold (metric twin) 24, same colour, baseline 747.82, centre kept |
| 10 | Add Text + font library (Amiri, Playfair, download on first use), move, rotate, undo/redo, delete | FIXED → PASS | QA-007; export uses the chosen face |
| 11 | OCR + edit scanned PDF | PASS (limitation) | OCR 7 s; move pixel-identical; no white box / ghost; new text searchable, old gone |
| 12 | Annotate: pen, highlight, shapes, eraser, undo/redo, palm rejection default ON + dot, Save after first mark | FIXED → PASS | QA-008 |
| 13 | Redact: mark, Apply after mark, confirm, export | PASS (limitation) | text gone from text layer and raw bytes |
| 13 | Redact: move / resize / colour / whole page / PII search | NOT TESTED | |
| 14 | Whiteout | PARTIAL | opens with no Apply; flow not run |
| 15 | Sign: draw, save to vault, place, resize, date, one-line note, export | FIXED → PASS | QA-009; export: image + date text, Signed folder |
| 15 | Sign: type, import image | NOT TESTED | |
| 16 | Shared object controls (move, X, resize, rotate) | PASS | text, signature, date, shape, redaction |
| 17 | Page numbers: apply, reopen recognises PDF NOVA numbering | PASS | 1…20 bottom-right; preloaded on reopen |
| 18 | Header & footer | PARTIAL | opening does not dirty (no Apply); apply not run |
| 19 | Watermark | PARTIAL | no Apply on open; apply not run |
| 20 | Add image | NOT TESTED | routing only |
| 21 | Add link | PARTIAL | no Apply on open; hint parking verified here |
| 22 | Crop | PARTIAL | no Apply on open |
| 23–26 | Organize / Merge / Split / Insert / Remove / Duplicate / Rotate / Remove blank | NOT TESTED | routing only |
| 27 | Compress | NOT TESTED | (QA-003 fixed a failure path) |
| 28 | Repair | NOT TESTED | routing only |
| 29–30 | PDF ↔ Office | NOT TESTED | |
| 31–32 | PDF ↔ images | NOT TESTED | |
| 33–39 | Scanner (Desktop images, Google scanner, real camera, filters, performance) | NOT TESTED | real-camera parts need the owner holding paper |
| 40 | OCR languages | PARTIAL | English (automatic) only |
| 41–43 | Read Aloud, MP3, searchable PDF | NOT TESTED | |
| 44 | AI tools | PARTIAL | all open; on-device summary / tasks extraction shown; cloud AI not run |
| 45–46 | Free AI ad flow, AdMob Free monetisation | NOT TESTED | needs a `PDFNOVA_QA_FREE=true` build |
| 47 | Pro state (QA flavor) | PASS | "Pro actif — sans publicité", no ads |
| 47 | Purchase / restore | BLOCKED | no Play Console products yet (owner item 5) |
| 48 | Login (email, Google, Microsoft) | BLOCKED | creating accounts / signing in with the owner's identity must be done by the owner |
| 48 | Facebook | BLOCKED | parked: Meta developer registration blocked (owner) |
| 49 | Account management | BLOCKED | needs a signed-in account |
| 50 | Cloud drives (Google Drive, Dropbox, OneDrive) | BLOCKED | OAuth with the owner's accounts must be done by the owner |
| 51 | Settings: order (Account & Plan first, Appearance next) | PASS | |
| 51 | Settings: every row / toggle / description length | NOT TESTED | |
| 52 | Appearance: themes, Rose poudré default, colour row, persistence after restart | PASS | light theme kept after a cold start |
| 53 | Storage: exports where the UI says | PASS | Documents/PDF NOVA/PDF and /Signed |
| 54 | Security (biometric lock, logs) | NOT TESTED | |
| 55 | Quick-action notification | NOT TESTED | permission was denied at onboarding (denial path: no crash) |
| 56 | Android: back, rotation, background / resume, notification permission denial | PASS | |
| 57 | Network offline / reconnect | NOT TESTED | |
| 58 | Failure / cancel paths | PARTIAL | picker cancel OK; others not run |
| 59 | Done → same tool, fresh session | PASS | Edit PDF, Annotate, Sign, Page numbers |
| 60 | Large file | PARTIAL | 100-page viewer smooth, search instant; 500-page not opened |
| 61 | Clean-code audit | N/A | no dead code met during QA |

## Scanner Test Results
Not run on the phone in this pass. Inputs are ready on the phone (`desk_*.jpg` Desktop photos, 3 object photos);
real-camera paper / object tests need the owner to hold paper (ask once, batched). Performance logging exists in QA
builds (`[scan] takePicture / prepared / export page`).

## PDF Editing Results
- Add Text: library faces are embedded (Amiri → NvAmiriRegula 16 pt; Playfair Display); after QA-007 the preview
  matches the export at any system font size.
- Existing text, standard font: identical font, size, position, baseline; no duplicate, no ghost.
- Existing text, subset font: closest metric twin (Gelasio for Georgia), same size / colour / baseline, centred
  alignment preserved.
- OCR editing: move = pixel-identical; edit = generic serif/sans in the inferred style (limitation); background and
  neighbours intact; old text not searchable after export.
- Export / reopen: verified by pulling every output to the PC (pdfplumber / pypdf).

## Authentication Results
BLOCKED for this pass: creating accounts and signing in with the owner's real Google / Microsoft / e-mail identity
must be done by the owner. Facebook remains parked (Meta registration). Builds carry the new Firebase project
pdf-nova-24819; the Worker was redeployed with it (handoff item 00).

## Cloud Drive Results
BLOCKED: Google Drive / Dropbox / OneDrive need the owner to authorise with their own accounts. Dropbox app is in
Development status (only the owner can connect) until "Apply for production".

## Ad/Pro Results
QA flavor is Pro: Pro badge and "Pro actif — sans publicité, opérations illimitées" shown, no ads anywhere tested.
Free-plan ad flows (persistent slots, 3 successful operations, rewarded reset, AI 2-ad unlock) need a Free test build
— not run. Real purchases: no Play products yet (BLOCKED).

## Security Results
Not run (biometric lock, secure storage, log audit). Release QA builds print no Flutter debug output to logcat in the
flows tested.

## Performance Results
- Cold start 722–734 ms to first frame (am start -W), intro ≈2.7–2.8 s.
- OCR of a one-page scan: 7 s. 100-page viewer: smooth scroll, search immediate, thumbnails fine.
- No crash in the crash buffer during the pass.

## Remaining Blockers
1. Owner sign-ins for accounts and cloud drives (cannot be done by the agent).
2. AdMob account approval + Play listing link; Play Console products (pdf_nova_pro_*).
3. Facebook developer registration.

## External Configuration Still Required
See `docs/HANDOFF.md` "What the owner must provide": AdMob approval / app-ads.txt, Play products + Worker secrets
`PLAY_SERVICE_ACCOUNT_JSON` / `PLAY_PACKAGE_NAME`, Dropbox production approval, Google Drive OAuth verification for
`drive.readonly`, Facebook app, GROQ key rotation, Cloudflare budgets / App Check.

## Remaining work to finish this QA pass
Sections still to run on the phone: 7 (categories / move / share), 8 (selection / print / share), 14, 18–32, 33–43
(scanner, OCR languages, Read Aloud, MP3, searchable PDF), 44–46 (cloud AI, Free ad flows with a QA_FREE build),
51 (every Settings row), 54, 55, 57, 58, 60 (500 pages); then the final clean build (§67: flutter clean, format,
analyze, full test suite, QA APK + AAB) and the critical smoke suite. Resume steps: `docs/HANDOFF.md` item 0.

## Final Release Readiness
**NOT READY** — not because of a known open defect (all 9 bugs found are fixed and verified), but because:
large parts of the product were not yet exercised on the device in this pass (scanner, conversions, AI, Free-plan
ads, accounts, cloud drives), and launch prerequisites outside the code are still missing (AdMob approval, Play
products, owner sign-in checks). The editing core (Edit PDF, OCR edit, Annotate, Redact, Sign, Page numbers, viewer)
is in good shape after the fixes.
