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

## Next (in order)
1. Step 4 of PLAN: check the scanner path writes the layer (it uses `applyTextLayer` / Searchable — restore covers it)
   and that "Re-run OCR" stays reachable (overflow) now that the card no longer shows for read pages.
2. Step 5 polarity (Lumia white-on-blue), step 6 rotation, step 7 owner's file from the phone, tests, phone QA.
