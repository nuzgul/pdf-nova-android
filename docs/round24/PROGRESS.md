# Round 24 — progress log (branch `claude/pdf-nova-android-editing-eb5078`)

Request: `OWNER_REQUEST.md`. Round 22 (`docs/round22/REPORT.md`) already made plain retypes exact.

## Diagnosis (audit, 2026-11-21)

Root cause of the remaining "other things change" defects: **every edit that is not a plain retype makes PDFium
regenerate the whole page** (`PdfiumEditor.withPage` → `FPDFPage_GenerateContent`): delete, move, restyle, Fit / Wrap,
a letter the line's font lacks, a change across several word objects, new text / pictures / shapes / white-out, scan
(OCR) line edits. Regeneration drops TJ kerning, Tc / Tw, clips and CMYK colours of every OTHER line of the page.
Annotation adders (ink, markup, notes) also set `dirty`, so adding a highlight regenerated the page too.

Reproduction: `test/e2e/splice_save_fidelity_test.dart` (designed invoice + package:pdf Inter subset). Baseline before
the fix, pixels changed OUTSIDE the edited objects: delete a table cell, move the heading, add text + picture +
white-out, retype + move on one page — **3,809 px at 144 dpi / 12,892 px at 300 dpi** each (plain and Flate variants).
(Restyle test needed `text:` set with the overrides; missing-glyph and two-word cases on the package:pdf doc happen to
show 0 outside — that document has no kerning / clips to lose.)

Other gaps found: no editing of pictures already in the PDF (only new `ImageItem`s can be moved / swapped); the
editing UX is tap-a-line → bottom sheet with a TextField (native cursor, handles, copy / paste there) — kept.

## Fix in progress: splice save

- `lib/core/pdf/exact_splice.dart` (part of exact_text_edit.dart): `exactSplice(base, overlay, pages)` takes the
  removed / changed objects' operators out of the page's own content stream (text → its pen advance as a TJ number
  when the next operator continues from it; image Do / inline image → nothing), wraps the page content in q … Q and
  appends the overlay page's content; overlay resources mapped to the page's own when identical (deep compare), else
  copied under fresh `NV…` names. Incremental update via `_Update.page(suffix:, resources:)`.
- `pdfium_edit.dart`: `PdfiumEditor.spliceMode` — `withPage` snapshots every object (address + fingerprint), after the
  edits records removed / changed originals (`spliced[page]`) and removes untouched originals before generating, so
  the overlay page holds only the new drawing. Annotation adders no longer set `dirty`. New `pictures()`,
  `transformPicture()`, `replacePicture()` for existing images (engine side of image editing, not wired yet).
- `edit_items.dart`: `applyEditsReport` → exact retypes, then `_spliceSave` (PDFium pass in splice mode →
  `exactSplice` in an isolate → `_spliceCheck`: PDFium reads base − removed + overlay = result, by kind + text) →
  annotations added afterwards; any failure falls back to the old regenerating pass (`spliceEnabled` switch).
  `EditReport.spliced` / `spliceDeclined`.

## Status at the last save (2026-11-22 ~23:30, paused: 5-hour usage window at 100 %)

- `flutter analyze` on the 6 changed files: 1 error, fixed (`const <int, String>{}` in `_spliceSave`). Not re-run.
- Engine side of picture editing added: `ImageObjectEdit` (edit_items.dart; move / resize via `box`, `deleted`,
  `replacement`), handled in `_pdfiumPass` step -1 (`replacePicture`, `transformPicture`, delete by handle address at
  the end); `PdfiumPage.objectAddress` / `removeObjectAt`; canvas painter switch updated. No UI yet.
- First splice test results (`splice_save_fidelity_test.dart`, plain variant, measured on the exported file):
  delete a cell, move the heading, bold + red a cell, add text + picture + white-out → all **spliced, 0 px changed
  outside the edit at 144 and 300 dpi** (before: 3,809 / 12,892). Flate variants, retype + move on one page, and
  existing-picture move / delete / replace: also spliced, 0 px outside. The only failure was a too-strict byte-growth
  assertion in the picture test (replaced by "no /NVX copy of the image"; not re-run). Missing-glyph and two-word
  scenarios had not reported yet at the pause
  (log: `%TEMP%/splice1.log`, numbers also in `build/fidelity/splice_*/result.json`).

## Next steps ("proceed")

1. `flutter analyze` (whole project: the sealed `EditItem` gained `ImageObjectEdit`); fix errors.
2. `flutter test test/e2e/splice_save_fidelity_test.dart` — every scenario must be `spliced` with 0 px outside
   (incl. the new picture move / delete / replace test).
3. Regression: `flutter test test/e2e/exact_edit_fidelity_test.dart test/e2e/editor_e2e_test.dart
   test/e2e/edit_style_e2e_test.dart test/e2e/redaction_annotations_e2e_test.dart` + the edit-related unit tests
   (`python tool/affected_tests.py` if useful).
4. Image editing (Engine C): an `ImageObjectEdit` item (move / resize / delete / replace an existing picture) using
   `pictures()` / `transformPicture()` / `replacePicture()`; the splice already removes the picture's Do.
5. Report (`REPORT.md`), HANDOFF, QA APK.
