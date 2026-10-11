# Round 13 — progress (2026-10-11)

## P0 OCR edits keep the scan's look — done (commit f59fee0)
- Root cause: `applyRecognized` covered the line box with a flat paper-colour rectangle (erasing borders, rules,
  texture) and re-typeset the words in Helvetica/Times, even for a pure move.
- Now (`lib/core/pdf/scan_patch.dart` + `PdfiumPage.applyRecognized`). The region around the line is rendered on the
  scan's own pixel grid. Then:
  - **Letters taken out:** `inkAlpha` takes out only the line's letters. Long or crossing straight runs (table
    borders, rules) are kept, and letter pieces outside the OCR box (descenders) are followed by connected ink.
  - **Paper grown back:** `inpaint` grows the paper back by onion peeling, then copies the paper's own grain from
    clean rows nearby.
  - **Move:** the original letter pixels are pasted at the new place. The move is snapped to whole scan pixels, so
    the letters are identical.
  - **Edit:** the new words are typeset on a scratch page in the inferred style: serif/sans, weight, size, the
    scan's width per em, alignment. They are drawn in the sampled ink, blurred to the scan's softness.
  - **Patch placement:** the region goes back as one image drawn 1:1 over the scan, with no resampling and no seam.
  - **Search layer:** the invisible words under the line are replaced by the new words at the new place.
- Style inference: an all-caps line's size is the median cap extent of its columns. Before, "RECETTE DES FINANCES"
  read as 7.5 pt bold and "BANQUE" as 14.9 pt (because of the Q's tail); now they read as 12 / 11.7 pt for a true 12 pt.
- Preview: the editor's PDFium preview now also covers OCR lines (same code as Save).
- Rotated pages keep the old flat patch (`_applyRecognizedFlat`).
- Tests:
  - `test/core/ocr_visual_edit_test.dart`. Fixture: a French bank form at 200 dpi with tinted paper, blur, noise
    and JPEG. Every check runs on the exported, reopened file:
    - the style read;
    - the pixel grid;
    - A: move (same pixels, no ghost, grain kept, search follows);
    - B + D: word edit (ink tone, letter height, grain, rule continuous, search finds the new word only);
    - C: table cell edit (borders kept).
    - Set `OCR13_CROPS=<dir>` to write before/after crops.
  - `editable_ocr_test` and `ocr_edit_test` were rewritten for the new behaviour.

## P1 Scanner legacy audit — done, nothing to remove
- Owner decision: our scanner stays production; Google ML Kit is only the QA button.
- Every `lib` file is reachable from `lib/main.dart` (import graph).
- Every scanner member is called somewhere in `lib` (comment-free reference count); `flutter analyze` reports no
  unused private members.
- All 45 pubspec dependencies are imported by `lib`. No asset is scanner-only.
- Both vendored packages (camerax, facebook_auth) are wired through `dependency_overrides`. There is no native
  scanner code in `android/`.
- The only lib-unused symbol is `detectDocument` (`edge_detect.dart`), a one-line wrapper of `detectCandidates`
  used by 11 test calls. Kept as a test helper.
- Removed: nothing. APK size change: 0.
- Checks: `flutter analyze` clean; full host suite 1068 passed / 46 skipped / 18 failed (all 18 = the known strict scanner goals in `scanner_planar_test`, unchanged since round 12). No APK built (owner).
