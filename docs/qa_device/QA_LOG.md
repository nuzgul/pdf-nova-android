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
| QA-001 | Files | LOW | "STOCKAGE DE L'APPAREIL (7.2 …" cut: free space unreadable at 1.15× font | label and "Local only" each got half the row | label gets 2/3 (`flex: 2`) | pending |
| QA-002 | l10n (French) | MEDIUM | Tasks: "1 tâche trouvée" above "Toutes les tâches (0)"; same for every French count at 0 (files, pages, changes, zones…) | French CLDR puts 0 in "one"; 60 French plurals wrote a literal "1" in the `=1` branch | branch uses the placeholder (`{count} fichier` → "0 fichier"); test `l10n_plural_test.dart` | pending |
| QA-003 | TOC / Compress / Split | HIGH | TOC tool on a ReportLab PDF: "1 page • Aucun chapitre", outline empty; same files make Compress (light) and Split-by-chapters fail | Syncfusion throws (null check) resolving named destinations in a flat /Dests name tree | `readToc` reads the outline with PDFium (`loadOutline`); test with a hand-built named-dest PDF | pending |

## Test progress
- §0 setup: PASS. §4 startup (dark): cold start 722 ms to first frame; dark splash → intro ≈ 2.7 s → fade, no white
  flash, logo whole; onboarding 3 pages; notification permission denied (later retried from Settings).
- §5 Home: quick actions, search (tools found, e.g. "compress"), import (system picker, 11 PDFs multi-select), recent
  list (3 + See all) PASS. §6 Tools: all 63 tools open the right screen (routes.py: 57 with a sample PDF, 6 scan modes
  later with the camera). §7 Files: Recent 5 + Show more, sort, rename, details, duplicate, delete PASS.
