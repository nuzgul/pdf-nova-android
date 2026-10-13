# Round 18 — plan (written 2026-10-13 at the 98 % weekly cap; nothing implemented yet)

Request: `OWNER_REQUEST.md` (owner's priority order: persistence → scanner reuse → edits not showing → rotation →
style → neighbours → packaging → search layer → export/reopen → performance → tests). Phone test required.

## Root causes found (from the code, before any change)
1. **OCR asked again on every open.** Both OCR caches are in memory only: `OcrPageCache` (`lib/core/ocr/ocr_service.dart`,
   "session-only LRU; persist to disk when cross-session reuse matters") and `EditableOcrCache`
   (`lib/core/ocr/editable_ocr.dart`, "for this app session"). And even inside one session the editor never consults
   them on open: `EditorWorkspace._loadExisting` (`lib/features/pdf_editor/editor_workspace.dart`) reads VISIBLE text
   objects only; recognised lines enter `_existing` solely through `_makeEditable` (the `OcrEditCta` button, ~line 1101).
   No visible text ⇒ the "Aucun texte modifiable détecté" card, always.
2. **Scanner OCR not reused.** The scanner / Searchable PDF write an invisible text layer (render mode 3) — a real,
   portable OCR result with positions — but Edit Text deliberately ignores invisible text ("a Searchable PDF's OCR layer
   leaves the page a scan") and `recognizeForEdit` runs ML Kit again unless the session cache has the page.
3. **Lumia 610 destroyed (screenshot 2).** The scan-patch pipeline assumes dark ink on light paper. `_inkStats` takes
   paper = brightest half of a ring around the box, ink = darkest 5 %; for WHITE text on BLUE the blue is taken as ink
   (or contrast < 30 ⇒ null style ⇒ ink black / paper white). `inkAlpha` then marks the blue background as "letters",
   `inpaint` replaces it with grey grain (the speckled block), and the new words are drawn in black (the "L").
4. **Rotation (screenshots 1/2).** Lines are assumed horizontal: `OcrLine`/`OcrWord` keep axis-aligned boxes only (ML Kit
   also gives corner points / angle — not stored); `RecognizedLine`, the minimal-diff column split (`editSpan`, cut1/cut2
   by x), the style read (row bands), typesetting (`Affine(hs, 0, 0, -1, x, baseline)`) and the search layer are all
   horizontal. Vertical text ⇒ wrong size/baseline, letters split by the wrong axis, new text horizontal or off-place —
   very likely also the "edit does not appear" of screenshot 1 (to confirm on the owner's file).

## Steps (each with its test; host first, then the phone)
1. Persistent OCR store: `OcrPageCache` written to disk (app support dir `ocr_cache/<sha1>/<page>-<lang>-<engine>.json`:
   lines, words, boxes, corner points/angle, confidence, pxToPt, dpi; bounded ~50 MB, LRU by file time; content hash ⇒
   page-level reuse, stale never used). `EditableOcrCache` derives from it (style re-read from pixels is cheap).
2. Editor open: page without visible text → (a) invisible OCR layer → `RecognizedLine`s from it (text + boxes, style
   from pixels; no ML Kit), else (b) persistent cache for the file hash + last language → lines, else (c) the CTA.
   "Re-run OCR" moves to the overflow menu. Status NO_OCR / READY / STALE internally. Dirty only after a real edit.
3. Save as new PDF writes the invisible layer for ALL recognised lines of OCR'd pages (not only edited ones) and seeds
   the cache for the new file's hash ⇒ the saved PDF reopens editable. Search layer: edited lines replaced (exists).
4. Scanner: confirm it writes the layer + seeds the persistent cache (same `OcrService.cache`), so Edit PDF never asks.
5. Polarity: `_inkStats` decides light-on-dark (text pixels lighter than the surrounding background); `RecognizedLine.
   inverted`; `inkAlpha`/`inpaint`/softness/weight run on inverted luminance; glyph colour = sampled light colour; the
   fill = the dark background's own colour/texture. Fixture from `owner_shot2_lumia.webp` (+ the earlier blue packaging).
6. Rotation: store angle (and corner points) per line/word; patch in the text's own frame (rotate the region by the
   angle — exact transposition for 90/180/270, bilinear for other angles — run today's pipeline, rotate back and
   composite ONLY the changed mask); typeset / search layer with the rotated matrix; editor outlines rotated. Fixture:
   the rotated Aciclovir photo (`owner_shot1_aciclovir_rotated.webp`): "ia" → "iaff" must come out vertical.
7. Reproduce "edit does not appear" on the owner's own file (pull it from the phone: app files dir of
   `com.pdfnova.app.qa`) once steps 5–6 exist; fix what remains.
8. Read Aloud / Search / AI use the same store (they already go through `OcrService.cache`; verify after step 1).
9. Tests: persistence across a new `OcrPageCache` instance (= restart), stale on file change, page-level reuse,
   invisible-layer reuse, saved-PDF reopen editable, inverted polarity (Lumia), rotated 90° and ~15°, neighbours
   untouched (pixel diff outside the change = 0), search layer. Then the six exact flows on the phone.

## Already in place (rounds 16–17, keep)
Minimal word diff (`editSpan`), per-word style, calibration of new letters on the scanned word (size, baseline,
width, softness, weight, ink), local-tone paper fill, nested-line protection, editor shows Save's exact image.
QA APK of 2026-10-13 11:39 holds all of that (not yet tried on the phone).
