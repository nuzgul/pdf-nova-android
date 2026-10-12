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

| QA-008 | Annotate | MEDIUM | Highlighter on a scanned / text-less area with a straight swipe saved an invisible highlight (Rect height 0) | fallback used the raw drag rectangle | at least 14 pt (a body line) around the swipe | PASS (phone: visible, file Rect 14 pt) |
| QA-009 | Sign / page tools | MEDIUM | "Pinch to zoom" hint stayed full-size mid-page when the page was never touched; Sign's date (placed from a button) landed under it | the hint only collapsed on a touch seen by the canvas recognizer | hint parks in its corner after 4 s untouched (one fix in `PinchZoomHint`, used by every canvas) | PASS (phone: centred at 1 s, corner at 5 s) |

| QA-010 | Scanner completion | MEDIUM | Done after a scan export went to Files, not a fresh scanner | scan export's own onDone (2026-09-24) predated the "Done → same tool" rule (2026-10-08) | clear the session, relaunch the same scan mode (inserted scans still end in Files) | PASS (phone) |
| QA-011 | Scanner / Files | MEDIUM | OCR'd scan saved in /PDF and counted under "Convertis" | OCR step set SourceType.ocr | a searchable scan stays SourceType.scan | PASS (phone: saved in Scans) |
| QA-012 | Translate | MEDIUM | Result card far below the fold, nothing seemed to happen (Free: 2 more ads) | no scroll; lazy ListView had no context for the off-screen card | animate to the end, then ensureVisible on the card | PASS (phone) |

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
- §11 OCR edit (scan_en.pdf): OCR 7 s, 10 editable lines; move keeps the scanned letters (pixel-identical look), no
  ghost / white box; one-word edit keeps neighbours and paper; export: new text searchable, old gone, moved line once.
  LIMITATION (by design, round 13): an edited OCR line is redrawn in a generic serif / sans (Times here), so the scan's
  Georgia old-style figures change shape.
- §12 Annotate: palm rejection ON by default (green dot), pen → /Ink, text highlight character-precise, shapes (drawn
  into the page), eraser, undo / redo, Save only after the first mark and gone when everything is erased; QA-008.
  LOW (design): the palm chip floats over the page's top-left corner and can cover a title.
- §13 Redact: no Apply before a mark, "Appliquer 1 caviardage" after, confirmation, export: text gone from the text layer
  and the raw bytes. LIMITATION (by design): a redacted page is re-rendered as a 200 dpi image (its other text is no
  longer searchable). LOW: mode tab labels truncated at 1.15× font.
- §9 rule "no Save/Apply on open": PASS on Page numbers, Header & footer, Watermark, Whiteout, Sign, Add link, Crop,
  Stamps, Letterhead, Resize (dirty_check.py).
- §15 Sign: draw, save to vault, place, resize, rotate handle, date, one-line "image signature · no certificate" note;
  export in Documents/PDF NOVA/Signed: signature image + date as real text, 20 pages kept; QA-009.
- §17 Page numbers: Apply only after choosing a position (tapping any position counts, by design); bottom-right 1…20
  exported correctly, text kept; reopening the output: "numbers added with PDF NOVA, edit them below", settings preloaded,
  no Apply on open. Done returns to the tool (§59).
- Incident 2026-10-12 14:07: someone used the phone (WhatsApp reply in the notification shade) while taps ran; QA paused,
  owner warned. Since then qa.py only sends input when PDF NOVA (or a picker / permission dialog it opened) has focus,
  and closes the keyboard before swipes (swipes over the keyboard had typed "6"s into search fields).
- Themes: light Home / Files / Settings good; light intro (white splash → light video ≈2.8 s); light kept after cold start.
  Settings order: Account & Plan, then Appearance. Rose poudré default background.
- 14:24 the phone was in use again (WhatsApp chat in front when a cold-start recording began): recording deleted
  unseen beyond the first frames, input stopped. Interim report `docs/FULL_DEVICE_QA_REPORT.md` written at 90 % weekly usage.
- Session 3 (after "contunie"): Word → PDF (5 s, metric fonts; LOW: no space glyphs), PDF → Word (valid docx), Merge
  (drag reorder, order verified), Compress (honest "already optimised"; Recommended −39 %, pages as images), Split (every
  page), Settings sections + descriptions, quick-action notification (ON by default once the permission exists; intents
  → Scanner / Edit / Sign / Ask PDF; shade never opened again after it showed private notifications), camera permission
  denial, scanner import of Desktop images (Nokia box good, Aciclovir in hand mis-detected → manual corners fix it,
  known "Trombone" false positive), searchable scans EN / AR, QA-010 / 011, Read Aloud with OCR Text, Free build with
  Google sample units (slots, interstitials at safe transitions, 3 operations, rewarded reset, AI 2-ad unlock, Ask PDF /
  Study Pro-only), Translate cloud AI + QA-012. Stopped at the owner's 98 % cap.
- Session 3 end: Header & footer ({page} {total} on 11 pages), Watermark (CONFIDENTIAL), Organize (rotate + delete),
  PDF → Excel (typed table), Excel → PDF (formula without cache prints empty, known), Remove blank pages (faint real scan
  flagged blank: owner decision). Full host suite: 1078 / 46 skipped / 19 failed, all pre-existing. The phone locked
  itself ~16:35 (not unlocked); paused at 94 % weekly usage (owner cap 98 %).
