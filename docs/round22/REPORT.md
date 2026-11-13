# Round 22 — exact native text edits (2026-11-13)

Owner request: `OWNER_REQUEST.md` ("when I edit one letter, only that letter should visually change"; the exported PDF
is the measure). Every number below comes from a run on this checkout; the full table is `RESULTS.md` /
`results.json`, the pictures are in `evidence/`.

## Result in one table

| | Before (PDFium engine alone) | After (exact engine) |
|---|---|---|
| Designed invoice, one digit changed in the heading: pixels changed outside the edited line, 144 dpi | 3,809 | **0** |
| Word export (`docx_text_styles`), one letter changed | 4,267 | **0** |
| What Save writes | the whole page's content stream again + the whole file | one text operator; one new stream + the page dictionary appended |
| Kerning (TJ), clip paths, CMYK colours, form XObject state, transparency elsewhere on the page | lost or altered | untouched, byte for byte |
| Other pages | re-serialised (same pixels) | the same bytes |
| File size after one edit | whole file rewritten | + 1.1 KB (median) |
| Save time on the host, one edit | 95–139 ms | 21 ms median, 313 ms on 500 pages |
| Save time on a Redmi Note 13, one edit | not measured | 23–24 ms once warm (213 ms the first time), 817 ms on page 75 of 150 pages; peak RSS 330 MB |

149 measured scenarios: 144 written by the exact engine (99 locked, 45 flowed) — **0 pixels changed outside the
allowed region at 144 and 300 dpi in all 144, 0 of 267 other pages changed**; 5 written by the PDFium engine on
purpose (2 baselines with the exact engine switched off, 1 encrypted file, 2 characters the embedded subset does not
have).

## 1. What the app had (audit)

PDF NOVA is a Flutter app; there is no Kotlin / Compose PDF code. Edit Text:

- UI: `features/pdf_editor/editor_workspace.dart` (the inspector sheet: detected font, text field, size / colour /
  weight, Fit · Expand · Wrap, font note), `page_edit_canvas.dart` (the page, boxes, live preview images).
- Model and Save: `features/pdf_editor/edit_items.dart` — `TextObjectEdit` (line = lead object + members), undo / redo
  history, `applyEdits`, `renderTextEditPreview`.
- Reading: PDFium (pdfrx / pdfium_dart FFI, on pdfrx's worker isolate) — text objects with matrix, font facts, inferred
  letter / word spacing; objects joined into lines (`groupTextLines`), twins (text drawn twice) folded.
- Writing: `core/pdf/pdfium_edit.dart` (3,400 lines) — `FPDFText_SetText` on the object when its own font can write the
  new text, else new objects in a matched face (own program → standard-14 → metric twin → nearest bundled → Inter /
  Noto Naskh; each step read back and verified), then `FPDFPage_GenerateContent` and a full save.
- Scans: OCR lines edited in the scan's own pixels (`scan_patch.dart`, rounds 13–21).

## 2. Root cause of "other things change"

Not the font logic: the **save step**. `FPDFPage_GenerateContent` writes the whole page's content stream again from
PDFium's object model, and that model does not carry everything the stream said:

- TJ kerning is dropped (every kerned line of the page is re-laid at natural advances);
- Tc / Tw are dropped (the app already worked around that by splitting spaced text into one object per glyph);
- clip paths are lost (the invoice's clipped line showed the text hidden behind its clip);
- graphics state inherited by form XObjects changes (the form's text re-laid);
- colours are written as RGB (CMYK / separation colours converted), transparency changed;
- then the whole file is written again (object numbers, cross-reference, signatures gone).

Measured with the exact engine switched off (`exactEditsEnabled = false`, test group "baseline"):
`evidence/before_invoice_pdfium_engine_diff.png`, `evidence/before_word_pdfium_engine_diff.png` (red = changed
outside the edit).

## 3. New architecture

`lib/core/pdf/exact_text_edit.dart` — pure Dart, no new dependency, runs in an isolate:

1. **Reads the PDF itself**: cross-reference tables and streams (PNG predictors), object streams, `/Prev` chains,
   hybrid files; page tree with inherited resources; content streams (none / Flate), several streams per page.
2. **Interprets the content stream**: q / Q, cm, BT / ET, Tf, Tm, Td, TD, T*, TL, Tc, Tw, Tz, Ts, Tj, TJ, ', ", inline
   images — so every text-showing operator is known with its text matrix, font, size, spacing and pen position.
3. **Reads the fonts as the PDF defines them**: simple fonts (Type 1, TrueType, MMType1: WinAnsi / MacRoman /
   Standard encodings, /Differences, ToUnicode, /Widths, standard-14 metrics) and composite fonts (Type 0,
   Identity-H: ToUnicode, /W, /DW).
4. **Finds the edited line's operator** by PDFium's matrix origin and by spelling (PDFium's text of the object must be
   what the operator's codes decode to; spaces PDFium makes up from gaps and ligatures it expands are understood).
5. **Re-encodes only the changed characters in the line's own font.** A code is used only when the font provably has
   the glyph: the document already draws that code with this font (all pages are scanned when needed), or the font is
   not embedded (the reader's font draws it), or a complete embedded TrueType program maps it. Otherwise the edit is
   refused ("the font has no glyph for …") — nothing is substituted here.
6. **Writes the operator again, nothing else**: untouched elements of a TJ array are copied byte for byte.
   - *locked* — same number of glyphs, widths within 0.06 em: every other glyph keeps its position (a width
     difference is absorbed around the new glyph by TJ adjustments);
   - *flowed* — the line changes width: the rest of the line moves by the difference; later word objects of the line
     are shifted by a TJ adjustment in front of them; a right-aligned line keeps its right edge, a centred one its
     centre. Nothing outside the line moves.
7. **Saves as an incremental update**: the original bytes, then the new content stream, the page dictionary pointing at
   it, and a cross-reference section of the file's own kind (table or stream). The replaced stream is blanked in the
   copy (when no other page uses it and the file is not signed), so the old words are not left readable in the file's
   earlier revision.

Integration (`edit_items.dart`): `applyEditsReport` runs the exact engine first on every plain retype
(`exactCandidate`), **verifies each result by reading the line back through PDFium** (it must read as typed, else the
edit is taken out and done by the PDFium engine), then applies what is left (moves, deletions, style changes, new
content, OCR lines) with the PDFium engine on top. `EditReport` says per edit: exact (locked / flowed) or why not.
The source file is never written; Save produces a new document as before.

## 4. Capability levels (never a silent downgrade)

| Level | When | How it is written | What the inspector says before Apply |
|---|---|---|---|
| 1 Exact native | plain retype, glyphs available in the line's own font | exact engine, locked or flowed | "Exact edit: only the changed letters are rewritten." / "Exact edit: the rest of this line moves with the new width, nothing else changes." |
| 2 High-fidelity native | own font, but not a case the exact engine takes (several objects changed, move, delete …) | PDFium engine, own font; the page is written again | "Original font" |
| 3 Controlled layout | missing glyph, style override, Fit / Wrap | PDFium engine, matched face | "Same family: …", "Metric-compatible: …", "Substitute: … (closest match)" |
| 4 OCR-assisted | text is pixels of a scan | scan patch (rounds 13–21) | "Recognised text" + substitute note |
| 5 Unsupported | no face can write the text | nothing written | "No available font can write this text, so the original stays." |

## 5. Layout Lock and reflow

- Default (the inspector's "Expand", exact size): a same-shape change is **locked**; anything that changes the line's
  width **flows inside that line only**. No size is ever shrunk, no other line or object moved.
- A longer line that would run into the next run on the same line: the inspector preselects Fit and shows the Fit ·
  Expand · Wrap choice (existing behaviour, kept) — the user decides; Fit and Wrap are the controlled-reflow mode and
  are written by the PDFium engine.

## 6. Touch editing, preview, signature warning

- The editing pattern is unchanged (tap a line → inspector sheet with a text field → Apply → Save).
- The live preview of a plain retype is now PDFium's rendering of **the exact engine's bytes** — what Save writes.
- Edit Text shows a warning bar on a digitally signed PDF ("… Saving a change invalidates the signature."). On a
  signed file the exact engine leaves the signed bytes untouched (the signature still checks out for the signed
  revision; readers report the document as changed after signing).
- New strings in the six languages (`tool/l10n/*_r22.json`).

## 7. Tests

`test/e2e/exact_edit_fidelity_test.dart` + `fidelity_helpers.dart`: each scenario goes through the editor's own Save;
PDFium renders original and result at 144 and 300 dpi; **zero tolerance** — one pixel outside the changed glyphs
(locked), outside the edited line from the change on (flowed) or on another page fails. Also per scenario: the line
reads as typed; the page's text holds nothing more or less than the change; bytes of the source that differ in the
result are counted.

| Group | Scenarios | Result |
|---|---|---|
| Hand-written "designed invoice" × plain / Flate / three streams per page: heading, CMYK amount, kerned TJ letter, Tc / Tw heading, three lines in one BT, table cells, rotated 45°, Tz, Ts, outlined, clipped, half transparent, ' and " operators, width within tolerance, pages 2 and 3, insert / delete / replace word / narrow → wide / grow a kerned line / shorten the heading | 81 | 81 exact (63 locked, 18 flowed), 0 px |
| package:pdf documents (what the app's converters write; word-by-word objects) × Helvetica / embedded Inter subset (Type 0) / object streams: letter, digit, right-aligned digit and growth, centred growth, paragraph word, table cell | 21 | 21 exact, 0 px |
| Missing glyph in an embedded subset | 1 | refused → PDFium engine, text right |
| Page 12 of 40 | 1 | exact, 39 other pages identical |
| Microsoft Word / Excel / PowerPoint exports (cross-reference streams, object streams, subset TrueType): letter, digit, insert on 10 files | 30 (1 skipped: no word found) | 28 exact, 0 px; 1 refused (digit not in the subset) |
| Integrity: links + annotations + metadata + page geometry; form fields; signed file; encrypted file; edit → save → reopen ×3 and typed back = original pixels; several lines on two pages in one save; exact edit + new content on another page; preview = export; candidates | 9 tests | pass |
| Independent readers of the result: Syncfusion, poppler `pdftotext`, pypdf (strict) | 3 | parse cleanly, read the new words |
| Large: 100 and 500 pages | 2 | exact; 73 ms / 313 ms |
| Baseline (exact engine off) | 2 | 3,809 / 4,267 px changed outside the edit |

Regression: the 46 test files that touch the edit code — see "Verification" in `docs/HANDOFF.md` for the final count.
Three older assertions were updated: they required a retyped word-by-word line to come back as ONE object (the old
engine re-set it); the exact engine keeps the line's own word objects (the editor reads one line either way).

## 8. Supported / not supported by the exact engine

Supported: unencrypted PDFs up to 48 MB; left-to-right text in simple and Identity-H composite fonts; classic and
stream cross-references, object streams; any text matrix (rotation, scaling), Tc / Tw / Tz / Ts, any colour space,
clips, transparency (they are not touched); lines drawn as one object or word by word; twins.

Left to the PDFium engine (as before round 22, each with its note in the inspector): encrypted files; right-to-left
text (Arabic keeps its shaping engine); text inside form XObjects (not listed by the editor at all); Type 3,
vertical and non-Identity composite fonts; fonts without ToUnicode and without a standard encoding; a change that
spans several text objects or removes a space the PDF does not draw as a glyph; a letter-spaced line drawn glyph by
glyph that changes length; moves, deletions, style overrides, Fit / Wrap; files over 48 MB.

## 9. Limits to know

- A page that also gets new content, a move or a deletion in the same Save is still written again by PDFium
  afterwards (its exact text edit survives, its kerning elsewhere does not). Text-only saves are fully exact.
- "Exact" is proven with PDFium as renderer (the app's renderer) and structurally with three other parsers; no second
  *renderer* was available on this machine (poppler's `pdftoppm` / MuPDF not installed).
- An incremental save grows the file by the edited page's content stream each time; the blanked old stream stays as
  dead bytes until the file is rewritten (Compress → Light does that).
- On a signed PDF the old content stream is deliberately not blanked (the signed bytes must stay).
- Linearised ("fast web view") files: handled by the same code path (the update is appended), not covered by a
  fixture here.

## 10. Libraries and licences

Nothing added. The engine is the app's own Dart code; it uses `dart:io` zlib and the standard-14 metrics of the
already bundled `pdf` package (Apache-2.0). No cloud call: Save never leaves the phone.

## 11. Build and device status

- `flutter analyze`: clean. QA release APK (arm64, obfuscated) builds: `dist/PDF-NOVA-1.0.0-qa-arm64-r22.apk`, 89.5 MB
  (Gradle 711 s). The profile APK for the device test builds too (`app-qa-profile.apk`, 92.4 MB).
- **On a phone: PASS** (2026-11-13, Xiaomi Redmi Note 13, Android 15 / HyperOS, 6 GB, arm64, profile build).
  `integration_test/exact_edit_device_test.dart` saves six edits of the designed invoice through the editor's Save
  and compares the phone's own PDFium renderings of original and result at 144 dpi: 0 pixels changed outside the
  edited line in all six, page 2 untouched, the text reads back. Then one digit on page 75 of the 150-page fixture
  (3.9 MB; text, photos, scans): locked, neighbouring pages unchanged. Printed by the test:
  `invoice [2026-001→2026-002 locked 213ms · 1250.00→1280.00 locked 90ms · Complete→Complate locked 24ms ·
  45.00→46.00 locked 24ms · Project→Projects flowed 23ms · Total→Totals flowed 23ms] · 150 pages (3871 KB) page 75
  locked 817ms · peak RSS 330 MB` (the first save includes loading the font pack and starting the isolate).
  Command: `flutter drive --profile --flavor qa -d <serial> --driver=test_driver/integration_test.dart
  --target=integration_test/exact_edit_device_test.dart --dart-define-from-file=config/firebase_qa.json`.
- HyperOS asks for a tap on the phone at every USB install ("Installer via USB"); with the owner's OK the prompt's
  "Installer" button was tapped through adb for these two installs.
- **Through the app's own screens on the Redmi: PASS** (release QA APK 1.0.0-qa of this branch, French UI, driven over
  adb, 2026-11-13). Import `r22_word_styles.pdf` (the Word export) → Modifier le PDF → Modifier le texte → tap the
  line "Third bullet" (detected: Cambria · Normal · 11 pt) → type "s": the sheet says "Modification exacte : le reste
  de la ligne suit la nouvelle largeur, rien d'autre ne change." with Ajuster · Étendre · Retour à la ligne (Étendre
  selected) → Appliquer (the page shows "Third bullets" in place) → Enregistrer comme nouveau PDF → "Enregistré dans
  Documents/PDF NOVA/PDF". The saved file was pulled from the phone and compared with the original on the host:
  **0 pixels changed outside the edited line at 144 and 300 dpi** (83 / 252 inside), page 2 untouched, 514,234 bytes
  = the original 511,045 + 3,189 appended, 2,392 source bytes changed (the replaced stream, blanked); Syncfusion
  reads "Third bullets". `r22_invoice_signed.pdf` opened in Edit Text shows the bar "Ce PDF est signé numériquement.
  Enregistrer une modification invalide la signature." Screens and the diff: `evidence/phone_*.png`.
- Left on the Redmi: the QA app with the two imported samples and `Documents/PDF NOVA/PDF/r22_word_styles
  edited.pdf`; the samples in `Download/pdfnova_r22/`.
- Not measured: a low-memory (2–4 GB) phone; none available.
- Merged to master and pushed 2026-11-13 (owner: "Merge and push"). Shipped in 1.0.0 (14): internal + closed testing, uploaded 2026-11-13.

## 12. Next improvements worth doing

1. Exact moves and deletions (rewrite Tm / replace the operator by its pen advance) so mixed saves stay exact.
2. Use the exact engine in Find & Replace and in layout-preserving Translate where the glyphs exist.
3. Changes across several word objects of one line (retyping two words at once).
4. Text inside form XObjects (headers / footers of some generators).
5. A second renderer in CI (MuPDF or poppler) for an independent pixel check.
