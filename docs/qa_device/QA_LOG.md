# Full device QA — working log (2026-10-12)

Owner request: full end-to-end QA + fix pass on the real phone (owner-requests.md, 2026-10-12 "REAL Android phone").
Rule: test → bug → root cause → fix → rebuild → reinstall → retest → next. Final report: `docs/FULL_DEVICE_QA_REPORT.md`.

## Environment
- Phone Samsung Galaxy S24 FE SM-S721B (adb `R5CX92TT0VB`), Android 16 (SDK 36), 1080 × 2340, density 450
  (override 420), font scale 1.15, system language French, dark system theme; 7.2 GB free of 105 GB.
- App under test: QA flavor `com.pdfnova.app.qa` 1.0.0-qa (versionCode 1), release arm64, test ad ids, new upload key,
  Firebase pdf-nova-24819. The old-key QA app was uninstalled first (owner OK, 2026-10-12 11:13).
- Fixtures: `/sdcard/Download/NovaQA/` (see `tools/make_fixtures.py`); 11 PDFs imported into the library.
- Helpers: `tools/qa.py` (dump / tap / shots), `tools/routes.py` (opens every tool from the Tools list).
- Weekly usage at start: 87 %.

## Bugs
| ID | Area | Severity | Symptom | Root cause | Fix | Retest |
|---|---|---|---|---|---|---|
| QA-001 | Files | LOW | "STOCKAGE DE L'APPAREIL (7.2 …" cut: free space unreadable at 1.15× font | label and "Local only" each got half the row | Wrap: "Local only" drops to its own line when needed | PASS (phone) |
| QA-002 | l10n (French) | MEDIUM | Tasks: "1 tâche trouvée" above "Toutes les tâches (0)"; same for every French count at 0 (files, pages, changes, zones…) | French CLDR puts 0 in "one"; 60 French plurals wrote a literal "1" in the `=1` branch | branch uses the placeholder (`{count} fichier` → "0 fichier"); test `l10n_plural_test.dart` | PASS (phone: "0 tâche trouvée") |
| QA-003 | TOC / Compress / Split | HIGH | TOC tool on a ReportLab PDF: "1 page • Aucun chapitre", outline empty; same files make Compress (light) and Split-by-chapters fail | Syncfusion throws (null check) resolving named destinations in a flat /Dests name tree | `readToc` reads the outline with PDFium (`loadOutline`); test with a hand-built named-dest PDF | PASS (phone: 11 pages, 10 chapters) |
| QA-004 | Viewer | MEDIUM | Right-edge page scrubber always on screen (outside reading mode), hiding the page's right edge at fit-width | shown whenever the chrome is | fades out 2.5 s after the last scroll / zoom / page change, shown again on interaction | PASS (phone) |
| QA-005 | Viewer search | MEDIUM | Search jumped so the match sat under the floating action dock (INV-1050 on p. 50 invisible) | pdfrx `goToMatch` stops 50 px inside the view | searcher subclass centres the match | PASS (phone) |
| QA-006 | Viewer | MEDIUM | Double tap did nothing | no double-tap handler (pdfrx has none by default) | double tap zooms 2.5× at the finger, again → width fit | PASS (phone) |
| QA-007 | Edit / all page tools | HIGH | Add Text preview 15 % wider than its frame and than the exported text at the phone's 1.15× font size (WYSIWYG broken for every on-page text preview) | page-content `Text` widgets used the system text scaler | `DocumentCanvas` draws its page child with `MediaQuery.withNoTextScaling` (first attempt, registering the face before measuring, did not fix it and was reverted) | PASS (phone: frame = text) |

## Test progress
- §0 setup: PASS. §4 startup (dark): cold start 722 ms to first frame; dark splash → intro ≈ 2.7 s → fade, no white
  flash, logo whole; onboarding 3 pages; notification permission denied (later retried from Settings).
- §5 Home: quick actions, search (tools found, e.g. "compress"), import (system picker, 11 PDFs multi-select), recent
  list (3 + See all) PASS. §6 Tools: all 63 tools open the right screen (routes.py: 57 with a sample PDF, 6 scan modes
  later with the camera). §7 Files: Recent 5 + Show more, sort, rename, details, duplicate, delete PASS.
- §8 Viewer: 100-page PDF, go to page, bookmark add/list/delete, outline (Sommaire) jump, thumbnails, horizontal
  mode (no page snap, minor), landscape (thumb rail), night filter (LOW: gutters turn light, logged), last page restored
  on reopen, search → QA-005, scrubber → QA-004, double tap → QA-006. Fixture note: the "—" in sample PDFs is a box in
  the fixture itself (ReportLab Helvetica), not an app bug.
- §9/§10 Edit PDF: canvas rules hold (page area, side arrows dimmed at the ends, fullscreen top-right, bounded pinch hint,
  Save only after a change, no Save after add+delete). Existing text "Long document for scrolling" → "…scrollingh":
  export identical Helvetica 14, identical x / baseline for every word, no duplicate. Subset font (Word PDF, Georgia
  Bold 24 navy) "Quarterly report" → "…reports": exported in Gelasio Bold (Georgia's metric twin), 24 pt, same colour,
  same baseline 747.82, centre kept (297.6 → 297.7). Add Text with library fonts (Amiri, Playfair Display, downloaded on
  first use): export uses the chosen face (NvAmiriRegula 16 pt); move, rotate handle, undo/redo, X delete PASS; frame →
  QA-007. Done on the result screen returns to Edit PDF's document picker (§59).
