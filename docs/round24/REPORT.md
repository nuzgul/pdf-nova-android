# Round 24 — splice save: every edit keeps the rest of the page untouched (2026-11-22)

Owner request: `OWNER_REQUEST.md` (second "ultimate PDF editing engine" prompt: native text, scanned text, images,
"the only intended visible change must be the final character", the exported file is the measure). Round 22 had
already made plain retypes exact; this round fixes everything else. Every number below comes from a run on this
checkout; tables `build/fidelity/splice_save.md` / `.json`, pictures `build/fidelity/splice_*/` (copies in `evidence/`).

## Result in one table

| Edit on the designed invoice (kerned TJ lines, Tc / Tw, CMYK, clip, form, transparency) | Before (page regenerated) | After (spliced) |
|---|---|---|
| Delete a table cell | 3,809 px changed outside the edit @144 dpi, 12,892 @300 | **0 / 0** |
| Move the heading 30 pt | 3,809 / 12,892 | **0 / 0** |
| Make a cell bold and red | page regenerated | **0 / 0** |
| Add a text box + a picture + a white-out | 3,809 / 12,892 | **0 / 0** |
| Retype wider + move another line, same page | 3,809 / 12,892 | **0 / 0** |
| Move / delete / replace a picture already in the PDF | not possible | **0 / 0**, the moved picture keeps its own image data |
| A letter the embedded subset lacks (Inter, Type 0) | page regenerated | **0 / 0** |
| A change across two word objects | page regenerated | **0 / 0** |

Both content-stream variants (plain and Flate) measured; other pages unchanged in every scenario.

## 1. Diagnosis (audit)

Round 22's exact engine writes a plain retype into the page's own content stream. Every OTHER edit — delete, move,
restyle, Fit / Wrap, a glyph the line's font lacks, a change across word objects, added text / pictures / shapes /
white-out, scan-line edits — went to the PDFium engine, which saves through `FPDFPage_GenerateContent`: the whole page's
content stream is written again from PDFium's object model, losing TJ kerning, Tc / Tw, clips and CMYK colours on every
other line of the page (measured: 3,809 px outside the edit at 144 dpi on each such save). Annotation adders also marked
the page dirty, so a highlight or a note regenerated the page too. Pictures already in the PDF could not be edited at
all (only newly added ones). Reproduction: `test/e2e/splice_save_fidelity_test.dart` (the "baseline" test keeps the
old behaviour measured with `spliceEnabled = false`).

## 2. Architecture: splice save

1. **PDFium in splice mode** (`PdfiumEditor.spliceMode`, `pdfium_edit.dart`): before a page's edits run, every object is
   snapshotted (handle + fingerprint of what it draws). After them, the originals the edits removed or changed are
   recorded (`SplicePage`), and every UNTOUCHED original is taken off the page before PDFium generates its content —
   so PDFium writes only the new / changed objects (the overlay).
2. **The splice** (`lib/core/pdf/exact_splice.dart`, pure Dart, in an isolate): in the page's own content stream only
   the operators of the removed / changed objects are replaced — a text-showing operator by the pen advance it made
   (so the rest of its text object stays exactly where it was), an image's `Do` / inline image by nothing. The page's
   content is wrapped in `q … Q` and the overlay appended; the overlay's resources are mapped to the page's own when
   they are the same objects (deep comparison — a moved picture or line reuses its own image / font), else copied in
   under fresh `NV…` names. Written as an incremental update like round 22 (original bytes kept; the replaced stream
   blanked when unshared and the file is not signed).
3. **The proof** (`_spliceCheck`, `edit_items.dart`): PDFium must read on every spliced page exactly the page's
   objects, less the removed ones, plus the overlay's (by kind and text). Anything unexpected — an operator not found,
   unbalanced `q` / `Q`, a clipping text object, a check that does not add up — falls back to the old regenerating
   save, so no document is ever worse than before.
4. **Annotations** (highlights, notes, ink) are added after the splice and no longer regenerate the page.

## 3. Pictures already in the PDF (engine C, native images)

`ImageObjectEdit` (edit_items.dart): in Edit Text, a tap on a picture selects it; the usual handles move and resize it
(aspect kept), the bar's Replace button gives it the pixels of another picture in the same place, the delete handle
removes it (undo brings it back). The canvas shows PDFium's rendering: the page without the picture at its old place,
the picture at its new box. Saved by the splice: a moved / resized picture is drawn from the SAME image XObject (no
decode, no re-encode, no resampling); a replaced one gets a new image object; a deleted one only loses its `Do`.

## 4. Tests

`test/e2e/splice_save_fidelity_test.dart` — zero tolerance outside the allowed boxes, on the exported file, 144 and
300 dpi; other pages compared too. **18 / 18 pass**: the baseline (splice off: 3,809 px outside), the designed invoice
× plain / Flate (delete, move, restyle, add text + picture + white-out, picture move / delete / replace, retype + move),
real Microsoft Word / Excel / PowerPoint exports (delete one line + move another: spliced, 0 px), and the Inter
subset's missing glyph and two-word change.

Regression (2026-11-22, this checkout): `flutter analyze` — no issues. Round 22's `exact_edit_fidelity_test.dart`
(149 scenarios) passes, its missing-glyph test now asserting the splice (0 px outside the line). The 48 other test files
that touch the editor or the PDFium engine: 341 passed in one batch; the 12 that failed there (a 10-minute hang
cascade in the text-wrap audits from an intermediate build that waited for the picture list under the widget tests'
fake clock — fixed: pictures are read in the background; two 30 s load timeouts; the git-ignored signing fixture
missing in the worktree) pass when their 5 files are run again: **55 / 55**.

## 5. Supported / not (splice)

Spliced: unencrypted PDFs up to 48 MB; removed / changed text objects and pictures found by origin (and spelling
when several start at one place); any overlay PDFium draws (text in any face, images, paths, white-out). Falls back to
the old regenerating save: encrypted files; a changed form XObject, path or shading object of the PDF (the editor
does not change those); a removed text object that clips (Tr 4–7); content that restores more states than it saves or
ends inside BT; an operator split across content streams; anything the check does not confirm.

## 6. Limits to know

- New text and substitute faces are embedded whole by PDFium (+~220 KB for Inter) — as before this round.
- A restyled line (bold, colour, size, another face) is re-drawn by PDFium in the overlay: its own TJ kerning is not
  kept (the rest of the page is). A MOVED line is exact (section 9).
- Scanned-page edits (OCR lines) go through the same splice; their quality work is rounds 13–21.

## 7. Build and device status

- QA release APK (arm64, obfuscated) builds: `dist/PDF-NOVA-1.0.0-qa-arm64-r24.apk`, 89.6 MB.
- **Not run on a device.** The emulator was started but could not run the app (the PC sat at 100 % CPU, most of it
  Windows' CrossDeviceService / Phone Link); no phone was connected. The picture-editing screens (tap, handles,
  Replace, delete, PDFium preview) are analyzer-clean and their save path is covered by the host tests above, but
  have not been seen on a screen yet.
- Not merged to master.

## 8. Engineering scope and models

Implemented in the main session (Opus 5.5); one read-only Sonnet subagent mapped the save pipeline. No Fable run,
no paid service, no new dependency (pure Dart + the app's PDFium). Scanned-text (engine B) work was not redone:
rounds 13–21 already edit OCR lines in the scan's own pixels; those edits now also go through the splice.

## 9. Exact moves (follow-up, 2026-11-22)

A line that is only moved (words and style unchanged) is now written by the exact engine: each of its operators is
drawn at the new place with its own bytes — a `Tm` shifted by the move (mapped through the CTM), the original
`Tj` / `TJ` (a `'` / `"` keeps its line move and spacing), then the text line matrix set back and, when the next
operator continues from its pen, a TJ adjustment that puts the pen where the original left it. Kerning, spacing, font,
colour and clip state of the moved line stay exactly as they were. Checked through PDFium (the line reads the same and
sits where it was dragged, within a point), else the splice / PDFium path takes it as before.
Measured: a kerned TJ line moved 250 pt — exact, 0 px changed elsewhere, and **pixel-identical** to the original line
at its new place (plain and Flate); the heading move and the retype + move on one page are exact too (~40 ms per save).
`exactMoveCandidate` (edit_items.dart), `ExactEdit.move`, `ExactMode.moved`.
