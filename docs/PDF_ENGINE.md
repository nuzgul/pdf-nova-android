# PDF NOVA PDF engine

No single Flutter library covers everything, so the PDF stack is split by responsibility behind
`lib/core/pdf/` services. Every capability below was checked against the package source in the pub cache
(pdfrx 2.6.5 / pdfrx_engine 0.6.1 / pdfium_dart 0.3.1, pdf 3.13.1, syncfusion_flutter_pdf 34.2.9), not assumed.

| Capability | Engine | How |
|---|---|---|
| Rendering, zoom, continuous scroll | **pdfrx** (PDFium, MIT/BSD) | `PdfViewer`, lazy per-page rendering + tile cache |
| Text extraction / search / selection | pdfrx | `PdfPage.loadStructuredText()` (char rects), `PdfTextSearcher` |
| Outline / links | pdfrx | `loadOutline()`, `loadLinks()` |
| Open encrypted PDFs (valid password) | pdfrx | `PdfPasswordProvider` |
| Merge / split / reorder / rotate / delete / duplicate / extract / insert | PDFium via pdfrx handles | `assemblePdf` (`pdf_ops.dart`): one `FPDF_ImportPagesByIndex` call per source document, then `FPDF_MovePages` into the output order and `FPDFPage_SetRotation`; `encodePdf()`. One call per source keeps shared fonts and pictures shared (pdfrx's page-by-page `pages = [...]` copied them for every page: a 41 KB 30-page file came out of Organize at 639 KB, now 43 KB) |
| Unlock (valid password only, tool kept inactive) | pdfrx | open with password → `encodePdf(removeSecurity: true)` |
| Passwords | pdfrx | `passwordOnce(pw)`: pdfrx asks the provider again after a wrong password and stops only on null, so `() => pw` retried a wrong password forever (endless spinner on Android) |
| Image → PDF, scan → PDF, raster pages | **pdf** | JPEG page images written by the pure-Dart `pdf` package in an isolate. (Importing pages from pdfrx `createFromJpegData` documents crashes PDFium in `FPDF_ImportPagesByIndex`, so it is not used.) |
| Retype **existing** text, exactly (round 22) | **own Dart engine** (`exact_text_edit.dart`) | Reads the PDF itself (xref tables / streams, object streams), finds the Tj / TJ / ' / " operator that draws the line, re-encodes only the changed characters in the line's own font (codes the document already draws, or a non-embedded / complete font) and appends the new content stream as an incremental update. Nothing else on the page or in the file is rewritten. *locked* (same glyph count, widths within 0.06 em: no other glyph moves) or *flowed* (the rest of the line moves by the change in width). Each result is read back through PDFium before it is kept. What it does not take goes to the PDFium row below. Details and measurements: `docs/round22/REPORT.md` |
| Edit **existing** text objects (everything the exact engine does not take: moves, deletions, style changes, Fit / Wrap, missing glyphs, right-to-left text, encrypted files) | PDFium via `pdfium_dart` | `FPDFTextObj_GetText` / `FPDFText_SetText` / `FPDFPageObj_Transform` / `FPDFPage_RemoveObject` / `FPDFPage_GenerateContent`. If the new text only reuses characters the object already shows, the original (often subset) font is kept; otherwise the object is redrawn with the embedded Inter / Noto Naskh font at the same matrix, size and colour (a subset font would render missing glyphs as blanks). Verified on device with new glyphs. |
| Add text / images / shapes / ink | PDFium | `FPDFPageObj_CreateTextObj`, `FPDFPageObj_NewImageObj`, path objects, `FPDFPage_InsertObject` |
| Annotations (highlight, ink, square, …) | PDFium | `FPDFPage_CreateAnnot`, `FPDFAnnot_AddInkStroke`, `FPDFAnnot_SetColor` |
| Flatten | Syncfusion | form fields (appearances regenerated with their values) + the annotation types its loader knows (markups, notes, shapes, links). Ink annotations from other apps stay annotations (Syncfusion has no ink type; PDFium's `FPDFPage_Flatten` deletes annotations without an appearance stream, so it is not used). Annotate → Flatten on save writes pen/marker strokes as page content (`applyEdits(inkAsContent: true)`) |
| Form filling | syncfusion_flutter_pdf | `PdfDocument.form.fields`: text, checkbox, radio, combo, list (signature/button fields are listed as not fillable); appearance streams regenerated (`setDefaultAppearance(false)`); optional flatten |
| Password protection (AES-256 revision 6, or AES-128) | syncfusion_flutter_pdf | `document.security`, `aesx256BitRevision6` (ISO 32000-2; revision 5 is the deprecated extension with a single-SHA-256 password check) |
| Metadata read/remove | syncfusion_flutter_pdf | `document.documentInformation`, saved as a full rewrite (an incremental save kept the removed values in the earlier revision of the file) |
| Watermark / page numbers / header-footer / stamps | syncfusion_flutter_pdf | draw on `page.graphics` of existing pages, in the page as displayed (`displayedSpace`: Syncfusion draws in unrotated space, so marks on a /Rotate 90 page came out sideways along an edge) |
| Extract images | PDFium | each picture with its /SMask or /Mask applied at its own pixel size (`_maskedBitmap(native: true)`); PNG when transparent, else JPEG; duplicates once |
| Text → PDF, searchable PDF | **pdf** (Apache-2.0) | `PdfTextRenderingMode.invisible` OCR layer over page image; Arabic via bundled Noto Naskh Arabic + RTL |
| Print | **printing** | `Printing.layoutPdf` |
| Web page → PDF | Android WebView print | `pdfnova/web` channel: attached invisible WebView loads the URL, `createPrintDocumentAdapter` → `android.print.PdfConvert` (A4, selectable text) |
| Word diff (compare) / tables | pure Dart | `text_diff.dart` (Myers), `table_extract.dart` (line + column-projection heuristic) over `loadStructuredText` |

## True redaction (`core/pdf/redaction.dart`)
Text objects in real PDFs rarely align with the user's selection (one object may hold a whole paragraph, glyph
positions depend on the font matrix), so object-level removal can leak partial text. PDF NOVA instead **rasterizes
each page that contains a redaction zone** (200 DPI render via pdfrx, annotations and form widgets included),
burns opaque black boxes into the bitmap, and replaces that page with the image in a **new** document. Pages without
redactions are copied untouched. The original page's text, vectors, images and annotations are not carried over,
and neither are document metadata, bookmarks or attachments (the new document only receives pages).

Marks come from drag-selected areas and/or "find & mark all" (`PdfPageText.allMatches` fragment rects).

`verifyRedaction` re-opens the output and fails the export (`FailureKind.redactionVerificationFailed`, nothing
saved) if any redacted page still has extractable text, or if any searched term still occurs anywhere in the file.
Trade-off shown to the user up front: redacted pages lose selectable text. Whiteout is a separate tool and is
labelled "not secure redaction".

## Compression (honest)
- **Light** (`compressPdf` → `_lossless`, compress_screen.dart): the smaller of a Syncfusion re-save and a PDFium
  rebuild. Syncfusion never recompresses streams it loaded (alone it made every test file a little bigger); the PDFium
  rebuild Flate-compresses uncompressed streams and drops unused objects (5–12 % smaller on the Office reference PDFs,
  9 % on an uncompressed report). The rebuild is only used for unencrypted files without form fields; the outline and
  the document properties are copied back. Text, pictures and links stay.
- **Balanced / Maximum**: each page is rendered to JPEG (150 DPI q70 / 100 DPI q50) and rebuilt. Text becomes
  non-selectable; the UI says so before running. This shrinks scans and photo pages; a text/vector PDF usually
  can't get smaller this way, and then the tool says "not smaller" and keeps the original.
- Result screen shows the real byte sizes of the written file. If the output is not smaller, the original is kept,
  the user is told, and no credit is consumed.

## Threading
PDFium is not thread-safe and its font-mapper callbacks are bound to pdfrx's worker isolate. Direct PDFium edits
(`pdfiumEdit` / `pdfiumRead`) take the native document handle and run the edit function **on that worker** via
`PdfrxEntryFunctions.instance.compute`; calling PDFium from any other isolate aborts with "Cannot invoke native
callback from a different isolate". The functions sent there must be built in top-level code so they capture only
sendable values. Rasterization loops yield per page and report real `page i of n` progress. Pure-Dart work
(Syncfusion, `pdf`, image encoding) runs in `Isolate.run`.

## Large files
The viewer never renders all pages: pdfrx renders visible pages only, at the current zoom, with a bounded cache.
Batch operations (compress/redact/OCR) process one page at a time and release each bitmap before the next.

## End-to-end tests (round 6)
`test/e2e/` drives every tool's engine with the options its screen passes, writes the output to disk and reopens it
with readers that did not write it: PDFium (text, character boxes, links, pixels, text objects and fonts), Syncfusion
(text, annotations, form fields, outline, metadata), package:image (JPEG/PNG), package:archive (DOCX/XLSX/PPTX) and
OpenSSL (`openssl cms -verify` on the certificate signature, when installed). Fixtures are generated in the tests
(multi-page report with a photo, a link, a table and fonts; an AcroForm; annotations; scans) or come from
`test_assets/`. Run: `flutter test test/e2e` (host PDFium from `build/native_assets/windows/pdfium.dll`).

| File | Covers |
|---|---|
| organize_e2e_test.dart | merge, split, extract, organize (reorder/rotate/duplicate/delete/blank/other file), insert, remove blank, crop, resize, table of contents, shared-resource size regression |
| optimize_e2e_test.dart | compress light / balanced / maximum / not smaller / cancel, flatten, repair (damaged file, raster, text, 60 pages), grayscale / B&W / auto / one page, PDF/A-2b |
| design_e2e_test.dart | watermark (text, tiled, logo, multiply, range), page numbers (formats, Times, custom), stamp, header & footer, letterheads, rotated and cropped pages |
| security_e2e_test.dart | protect AES-256 R6 / AES-128 + permissions / re-protect, Unlock inactive, redact (term, PII, drawn box, verification), wrong password, metadata + EXIF, certificate signature |
| create_convert_e2e_test.dart | image → PDF, text → PDF, PDF → JPG/PNG, PDF → text, extract images, the 10 Office fixtures both ways (numbers printed) |
| forms_links_e2e_test.dart | fill forms (5 field kinds, flatten), create form, add/edit links + highlight, find & replace, compare, extract tables (XLSX, CSV) |
| exact_edit_fidelity_test.dart (+ fidelity_helpers.dart) | Round 22: 149 measured Edit Text scenarios through the editor's Save — original and export rendered at 144 / 300 dpi and compared pixel by pixel with zero tolerance (hand-written invoice with TJ kerning, Tc / Tw, CMYK, clip, form, rotation …; package:pdf documents; Word / Excel / PowerPoint exports; signed, encrypted, 500 pages); numbers and diff images in `build/fidelity/` |
| editor_e2e_test.dart | Edit Text style preservation, move/delete existing text, Add Text, Add Image, signature, annotations + flatten, shapes, whiteout, history incl. multi-select, OCR-line edit on a scan |
| tool_scaffold_flow_test.dart | progress, immediate cancel, stall watchdog, error message (no eternal spinner) |
