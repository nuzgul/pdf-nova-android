# Round 18 — progress (plan: `PLAN.md`)

## Done (2026-10-14, commit 3995838) — steps 1–3 of PLAN.md, host-tested
- `OcrPageCache` (lib/core/ocr/ocr_service.dart) keeps every page reading on disk too: `<app support>/ocr_cache/
  <sha1(key)>.json` (lines, words, boxes, rtl, confidence, pxToPt, dpi; key = content hash | page | language | engine |
  enhance); `OcrPageCache.diskDir` set in `bootstrap.dart`; `languageOf(hash, page)`; bounded by count (> 3000 files:
  oldest 1000 dropped). A changed file has another hash ⇒ never a stale reading.
- `restoreRecognized` (lib/core/ocr/editable_ocr.dart): a page without visible text comes back from the cached reading
  (in its own language) or from the file's invisible OCR layer (`ocrFromTextLayer`: the per-word objects the scanner /
  Searchable PDF / Edit Text write, grouped back into lines); `recognizeForEdit` then finds the reading in the cache —
  no engine call. `EditorWorkspace._loadExisting` uses it before showing the "Aucun texte modifiable" card.
- `applyEdits(ocrLayer:)`: Save as new PDF writes the page's unchanged recognised lines as its invisible layer (per
  word) when the page has none ⇒ the saved PDF reopens editable (and searchable).
- Tests `test/core/ocr_persistence_test.dart` (4): restart = new caches, restored without the engine in its language;
  file changed ⇒ nothing restored; Searchable-PDF layer ⇒ editable without OCR; saved PDF ⇒ every line back, the edited
  one with its new words; never-read page ⇒ card. OCR suites (editable_ocr, ocr_cache, ocr_edit widget, round 17): pass.

## Done (2026-10-14, commit 82165fc) — step 5 polarity
- Light letters on a dark ground (the owner's white "Lumia 610" on blue): `_inkStats` decides polarity (letters
  lighter than the ring around them) and reads inverted luminance; `RecognizedLine.inverted`; `patchRecognized` works on
  inverted pixels (`RecognizedLine.negative`, `negate()`) and turns paper / letters / saved image back. Tests
  `test/core/ocr_inverted_test.dart` (3): read as inverted with white ink on blue; "610" → "620" and "610s": ground
  stays blue, new letters white, nothing outside the change. Fake OCR engine finds words of light-on-dark text.
- QA APK built 2026-10-14 14:16 with steps 1–3 + 5 (`dist/PDF-NOVA-1.0.0-qa-arm64.apk`) and INSTALLED on the phone
  (adb install --user 0 -r). Not yet exercised on the phone: the owner was using it (Facebook in front) and the weekly
  usage reached 100 %.

## Done (2026-10-14, commits 112549d, dee3cfc, efc42b7) — step 6 rotation (quarter turns)
- `OcrLine.turns` from ML Kit corner points (cached, engine r7). A sideways line is read in the page image turned so
  it reads left to right (`recognizedLines`: style, words, baseline) and keeps view rects (`RecognizedLine.turns`,
  `framed()`); `patchRecognized` runs in `PdfiumPage.turned(q)` (every view coordinate, PDFium render matrix and drawing
  in that frame) and turns the pieces back pixel for pixel (`ScanPatch.unturned`, no resampling).
- Layers: `addInvisibleTextTurned` writes words along their line (Searchable PDF / scanner, Save as new PDF);
  restore reads each word's direction (`turnsOfText`) and groups per direction, words about as tall only.
- "Run OCR again" (scanner icon beside the layers button, Edit Text, page with OCR lines): `force` skips kept readings
  — for sideways pages whose layer an older build wrote across the lines. l10n `ocrEditRerun`.
- Tests `test/core/ocr_turned_test.dart` (4): read in frame; "opaliaa" / "opalio" sideways = only the changed
  letters, same x-height and baseline once turned back; sideways searchable page reopened with turns, no engine call.
- Limit: only quarter turns; a line tilted 5–40° is handled as its nearest quarter turn (residual tilt not corrected).

## Done (2026-10-15) — tilted lines (open item 2), host-tested
- `OcrLine.angle` + `upright` boxes (line and words) from ML Kit corner points when a line reads ≥ 2° (`minTilt`) off
  its quarter turn; upright frame = the view turned by -angle about its origin (`uprightPoint`, scan_patch.dart).
  Kept on disk (cache keys `a`, `u`, word entries 9 long). Old readings (no angle) stay quarter turns until "Relancer l'OCR".
- `recognizedLines` reads a tilted line's style in an upright resampled crop (`_tilted`); `RecognizedLine.angle /
  upright` (box = view box around it; baseline, size, neighbours in the upright frame); `covers()` for hit tests and
  stale layer words; the editor outline is the upright box turned by the angle.
- `patchRecognized` → `_patchTilted`: the scan around the line resampled upright onto a scratch page (one picture),
  the normal pipeline runs there, then ONLY the pixels the edit changed (dilated 1 px) are resampled back onto the
  scan's grid (`warpPixels`, bilinear, mask-blended) — every other pixel of the patch is the scan's own.
- Text layer along the real angle (`addInvisibleTextTurned(angle:)`: Searchable PDF, Save's layer, edited line);
  read back with `angleOfText` + `viewQuad` (FPDFPageObj_GetRotatedBounds), grouped per angle in the upright frame.
- Tests `test/core/ocr_tilted_test.dart` (10): packaging fixture turned 8°, 20°, 35°: read upright (angle, sizes,
  italic word, outline box); "opaliaa" / "opalio": 0 page pixels differ outside the changed word, band and baseline
  within 1 px once turned back, the added "a" matches the scanned "a" (IoU 0.94 vs 0.42–0.80 for a level control);
  saved PDF and Searchable PDF reopen tilted without an OCR call. OCR suites + editor widget tests pass; analyze clean.
- ~~Known limit: an edited line's search layer is one object for the whole line~~ fixed below.

## Done (2026-10-15) — edited line's search layer word by word, host-tested
- `patchRecognized` returns `ScanPatch.layer` (each word of the new text with its box): kept words at their OCR boxes,
  words after the change moved by the pixels the letters moved, new words where their ink was drawn (typeset
  positions carried onto the drawn ink's extent; down: the letters' band); a word made of kept + new letters (an added
  ending) is their union. Retyped lines (style overrides, wrap, Arabic) split per word by advance (Arabic from the
  right); a move keeps the OCR word boxes. Sideways (`unturned`) and tilted (upright frame) carry it along;
  `applyRecognized` writes one invisible object per word (`addInvisibleTextTurned`). `editSpan` also gives `at`.
- Tests: round 17 file "saved and reopened…" ("Aciclovir opalia" → "opaliaa" saved, reopened without OCR = words
  ['Aciclovir', 'opaliaa'] at their boxes; then "Aciclavir" changes nothing outside that word); sideways and tilted
  append/replace reopen with their words; search still finds the new word. Old tests that expected one object per
  line now expect words. OCR suites (76) + `ocr_edit` widget: pass; analyze clean.

## Phone (S24 FE, QA APKs of 2026-10-14)
- Restore on open: the wipes scan (scanner layer) and the Lumia "edited" scan open as "Texte reconnu", no OCR card.
- "Relancer l'OCR" on the sideways wipes scan → outlines along the vertical lines; "INGREDIENTS" + "S": the new S runs
  down the line like the scanned letters, same size and purple; saved as new PDF and reopened: the S is in the file,
  the page opens editable. Found there: the reopened outlines were the file's OLD horizontal layer (save kept it) →
  fixed (commit 0b4b783: the editor's reading replaces the page's layer); re-test pending with the next APK.
- Seen: a tap on a line recorded an undoable no-op (undo enabled, nothing changed; no Save button) → fixed 2e8a41e.
- APK 17:34 (all of the above): the original wipes scan reopens straight into vertical outlines (the r7 reading kept
  on disk — no OCR); "INGREDIENTS"+"S" → saved "… edited (2).pdf" → reopened: S in the file, outlines along the lines
  (old horizontal layer replaced) — `phone_ingredientss_reopened.png`. The owner's screenshot-1 case on page 2 of
  "Scan 2026-10-12 14.48 edited.pdf": Relancer l'OCR → outlines follow the sideways text (upside-down label boxed
  too); "ia" → "iaff": the ff run down the package like the scanned ia, same blue-grey and softness
  (`phone_iaff_sideways.png`; left unsaved). Test files created on the phone: "Scan 2026-10-13 11.09 edited.pdf" and
  "… edited (2).pdf" (owner may delete).
- Not yet on the phone: a white-on-blue edit (Lumia) — the only Lumia file there is the old damaged "edited" copy;
  covered by host tests (ocr_inverted_test).

## Phone, owner's gallery photo (Ooredoo recharge card, 2026-10-14)
- Scanner → import from gallery → export with OCR (French) → Edit PDF: opens "Texte reconnu" at once (flow 2 ✓).
- "15/12/2026" → "15/12/2027": only the date redrawn, rest of the line kept; BUT the date came out sans while the card
  prints serif (`phone_ooredoo_date_sans_bug.png`): the style read said "Helvetica · Normal · 23 pt" — the stroke-
  contrast serif test fails on a blurred phone photo of small serif print. Tried (reverted): choosing serif / sans by
  normalised correlation of the scanned word with both renderings — on the owner's photocopied form it preferred
  Helvetica-Bold over Times-Bold for a serif word (weight and blur dominate the score), so it would have broken lines
  read right today. OPEN: a real face classifier (features: serifs at stem ends, stroke contrast after deblurring, or a
  small on-device model). DONE meanwhile (d31f479): a Serif chip in the edit sheet of an OCR line
  (`TextOverrides.serif`, applied to the line and its words; the edit stays minimal). Test in round 17 file.

## Open / next
1. ~~New letters lighter than the scanned ones from a tiny reference~~ fixed 74b1195 (no weight change under 3
   reference letters); phone re-check with APK 18:0x: the ff now as dark as the scanned ia
   (`phone_iaff_before_after_weightfix.png`).
2. ~~Arbitrary tilt (5–40°)~~ done 2026-10-15 (above); phone test on a tilted packaging photo pending (needs USB).
3. Searchable / Read Aloud / AI already read through the same OcrPageCache (now on disk) — verify on the phone.

## (superseded) Next list from the start of the day
0. Phone (QA APK already installed): flow 1 OCR a scan → Home → reopen → Edit Text: no OCR card; flow 2 scan with OCR →
   Edit PDF: editable; flow 5 Lumia box white-on-blue edit; save → reopen editable. Use `docs/qa_device/tools/qa.py`
   (input only when PDF NOVA has focus).
1. Step 4 of PLAN: check the scanner path writes the layer (it uses `applyTextLayer` / Searchable — restore covers it)
   and that "Re-run OCR" stays reachable (overflow) now that the card no longer shows for read pages.
2. Step 5 polarity (Lumia white-on-blue), step 6 rotation, step 7 owner's file from the phone, tests, phone QA.
