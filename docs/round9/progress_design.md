# Round 9 — agent "design" progress (Watermark, Stamps, Page Numbers, Header & Footer)

Owner items: 1–13, 16, 24, 32–35, 38 for these four tools; #7 (existing page numbers), #8/#9/#10 (Header & Footer).

## Done
- C6 numbering metadata (core): `applyDesign` draws page numbers inside the optional-content layer
  `PDF NOVA page numbers` (marked content) and stores the tool settings (JSON) in the document information
  (`PdfNovaPageNumbers`, Syncfusion internal dictionary; no public setter). `lib/core/pdf/page_numbering.dart`:
  `scanNumbering` (stored settings + layer on the first pages, PDFium marks), `stripNumbering` (removes every object of
  the layer, regenerates only those pages, keeps text spacing via `PdfiumEditor.withPage`), `looksNumbered` (foreign
  numbers hint, #8). Test: `test/core/page_numbering_test.dart` (renumber → exactly one new number per page at the new
  place; no stored settings → still no duplicate; foreign hint). `test/e2e/design_e2e_test.dart` green (rotated / cropped).

## Next
- Screens: dirty state, canvas cleanup, colour rows, H&F tabs + auto-dirty fix, Page Numbers detection UI.
