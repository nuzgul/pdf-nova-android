# tools worker progress (round 6)

## Plan
1. [x] Survey: placeholder/TODO hunt in owned area; map every registry tool -> engine function the screen calls
2. [x] test/e2e harness (host PDFium + Syncfusion + archive), fixtures generated in-test
3. [x] E2E organize: merge, split, extract, organize (rotate/delete/reorder/duplicate), insert, remove blank, crop, resize, toc
4. [x] E2E optimize: compress (light/balanced/max), flatten, repair, grayscale/B&W, pdfa
5. [x] E2E design: watermark, page numbers, header/footer, stamp, letterhead
6. [x] E2E security: protect (+unlock stays inactive), redact (content stream), metadata, cert sign
7. [x] E2E create/convert: image->pdf, text->pdf, create_pdf/templates, pdf->jpg/png, pdf->text, extract images, office<->pdf fixtures
8. [x] E2E forms/links/find-replace/create form/compare/tables/receipt
9. [x] Edit PDF retest (model/export; widget multi-select test next) (all functions + style preservation + OCR fallback)
10. [x] Conversions on fixtures + Office COM QA (if available) with numbers
11. [x] Item 24: scaffold progress/cancel/timeout/temp cleanup per tool type
12. [x] Fix broken tools found (root cause + regression test)
13. [x] tool_status_tools.md, docs (PDF_ENGINE / CONVERSION_ARCHITECTURE / FEATURE_MATRIX)
14. [x] dart format + analyze on touched files; tests green; cleanup processes

## Log
- Survey: no placeholder/Coming soon in owned area; every registry tool except 'unlock' (kept inactive) is implemented.
  Multi-select of objects in the editor does NOT exist (r6 item 9 lists it) -> to implement.
- test/e2e/e2e_helpers.dart: host PDFium + Syncfusion readers, realistic fixtures (report w/ photo+link, AcroForm, annotations).
- test/e2e/organize_e2e_test.dart (10 tests green): merge/split/extract/organize/insert/remove blank/crop/resize/toc + size regression.
- FIX (root cause, core/pdf/pdf_ops.dart assemblePdf): pdfrx page-by-page import copied shared fonts/images per page.
  30-page 41 KB doc: organize 639 KB -> 43 KB, merge x2 1.28 MB -> 85 KB, split 5 pages 107 KB -> 25 KB.
  Used by merge, split, extract, organize, insert, remove blank, redact, repair, (unlock). Regression test in organize_e2e.
- FIX compress Light (compress_screen.dart compressPdf/_lossless): Syncfusion never recompressed loaded streams (every
  test file got bigger -> always "not smaller"); now the smaller of Syncfusion and PDFium rebuild (+toc/metadata copied back).
  Uncompressed 4-page report 198,769 -> 181,316 B. Engine extracted from the screen so tests run the same code.
- FIX textToPdf/bilingualPdf: pw.MultiPage maxPages 20 -> 5000 (Text->PDF, Repair text-only, AI save, translations
  failed beyond 20 pages). Test: repair text-only of 60 pages.
- Repair engine extracted to repairPdf()/diagnosePdf() (simple_tools.dart) for e2e.
- test/e2e/optimize_e2e_test.dart (11 tests green): compress light/not-smaller/balanced+max on scans/text doc not smaller/cancel,
  flatten, repair (damaged file), repair 60p text, grayscale/B&W/auto + one page, PDF/A-2b.
- FIX rotated pages (sf_ops.dart displayedSpace, used by applyDesign + applyHeaderFooter): Syncfusion draws in unrotated
  space -> watermark/page numbers/stamps/header-footer came out sideways along an edge on /Rotate 90 pages. Tests in design_e2e.
- test/e2e/design_e2e_test.dart (9 green): watermark (text/tiled/logo/underlay/range), page numbers (formats, Times, custom),
  rotated page, cropped page, stamp position+frame, header/footer zones/mirror/skip-first/logo, rotated HF, letterheads.
- FIX wrong password = endless retry (pdf_ops.dart passwordOnce): pdfrx re-asks the provider after FPDF_ERR_PASSWORD; `() => pw`
  looped forever (Android) / ended as "corrupt PDF" after ~30 s (Windows). openForProcessing + organize add-files fixed.
  REQUEST: viewer/password_sheet.dart:45 (user-typed wrong password -> endless 'checking' spinner) -> passwordOnce(pw).
- FIX protect AES-256 now revision 6 (ISO 32000-2) instead of deprecated R5 (single SHA-256 password check).
- Found: pdfrx PdfPermissions getters read wrong bits (not used by the app; tests decode P per ISO table 22).
- test/e2e/security_e2e_test.dart (8 green): protect AES-256/AES-128+permissions/re-protect, unlock inactive, redact
  (term+PII+drawn box; absent from PDFium, Syncfusion, inflated streams, 0 text objects, black/white pixels), verification
  failure, wrong-password fast fail, metadata + EXIF strip, cert signature (OpenSSL cms -verify OK, tamper fails).
- FIX extract images (pdfium_edit.dart images()): pictures with /SMask came out without their mask (transparent logo /
  signature -> filled rectangle); now masked bitmap at the picture's own pixel size, PNG with alpha. Test in create_convert_e2e.
- test/e2e/create_convert_e2e_test.dart (24 green): image->PDF (orientation/EXIF/crop/turn/margins/fill/fit), text->PDF (70 p,
  Arabic, Letter), PDF->JPG/PNG (dpi/quality/size), PDF->text (+OCR hand-off), extract images, 10 Office fixtures both ways.
  Numbers (words of Office's PDF found): docx->pdf 97-100 %, pptx->pdf 93.8-100 %, xlsx->pdf 100 %; pdf->docx 95.5-100 %,
  pdf->pptx 100 %, pdf->xlsx 89.7-100 %. xlsx_invoice: Excel printed landscape from PC default (file has no page setup).
- test/e2e/forms_links_e2e_test.dart (6 green): fill forms (5 kinds + flatten), create form (5 kinds, then filled), add links
  (web/mail/tel/page, underline, move existing, highlight), find & replace (case/whole word/regex/one/comments), compare, tables (+XLSX/CSV).
- All e2e together: 68 tests green in 50 s.
- MULTI-SELECT implemented (r6 item 9): long-press objects to add/remove them from the selection (any tool), drag any
  member moves all (one undo step), Delete removes all (one step), bar shows "N selected" / "Long-press to select more"
  (new string editLongPressMore, 6 languages via s_tools_1.py). Files: edit_items.dart (EditHistory.removeAll),
  page_edit_canvas.dart (group, onLongPressItem, group drag, outlines), editor_workspace.dart (state + SelectionActions label).
- FIX Annotate "Flatten on save": pen/marker strokes stayed ink annotations (Syncfusion's flattener has no ink type).
  applyEdits(inkAsContent: true) writes them as page content when flattening (editor_workspace + annotate_layout).
  Investigated a PDFium flatten pass: FPDFPage_Flatten DELETES annotations without /AP and lost Syncfusion-drawn
  highlights in mixed pages -> not used. Third-party ink annotations stay annotations after Flatten (limitation, visible, no loss).
- FIX re-edit of PDF NOVA output: normalizeFontName strips the "Nv" prefix of renamed bundled fonts (NvInterBol -> Inter),
  so a second edit resolves to the same family (was "Nv Inter Bol" -> nearest fallback). lib/core/fonts/bundled_fonts.dart.
- test/e2e/editor_e2e_test.dart (8 green): Edit Text style preservation (Helvetica/Bold/Times-Italic/Courier exact, Inter subset
  -> full Inter), delete/move existing, inspector overrides; Add Text fonts/styles/align/rotation/unicode; Add Image + opacity,
  corners, border, crop; signature transparency; annotations + multiply + flatten; shapes/line/arrow/check/cross; whiteout;
  history (move/resize/rotate/duplicate/z-order/delete/undo/redo/multi-select move+delete); OCR-line edit on a scan.
- e2e + related suites: 134 tests green.
- Multi-select widget test test/widget/editor_multiselect_test.dart (green): long-press A, B -> "2 selected", outline, focus mode
  left (whole page shown), drag B moves both (1 undo step), saved PDF has them moved, Delete removes both, Undo x2 restores.
  editor_workspace._focusItem: no focus mode while several objects are selected.
- ITEM 24 tool_scaffold.dart: Cancel now ends the wait at once (Future.any with ToolProgress.stopped) even if the engine
  call never checks (was: spinner until the call returned); stall watchdog (ToolScaffold.stallLimit 10 min without any
  progress/label) -> clear message toolStalled (new string, 6 languages, s_tools_2.py); dispose cancels; nothing saved by a
  dropped run. test/e2e/tool_scaffold_flow_test.dart (4 green): progress page x of y + success, cancel w/o check,
  stall message + Try again, engine error message.
- FIX PDF -> Word (ooxml.dart): the section opened by a column page's break kept the previous page size (landscape page
  after a two-column Letter page came back Letter). Regression: create_convert_e2e "PDF -> Word keeps each section page size".
- FIX Remove metadata (sf_ops.removeMetadata): incremental save kept removed author/keywords in the earlier revision;
  now full rewrite (probe on 8 files: same pages/text, one xref). Regression: security_e2e metadata raw-bytes check.
- FIX XLSX -> PDF default column width (xlsx_read._defaultColChars): 61 px (Excel's own PDF: 49.06 pt pitch) instead of 64 px
  (51.55 pt). test/core/office_to_pdf_test.dart value updated with the measurement.
- Office QA (r6/office_qa/report.md, compare.txt): DOCX->PDF NCC 0.77-0.94, PPTX->PDF 0.72-0.97, XLSX->PDF 0.84-0.89 (grid 0.28),
  roundtrips DOCX 0.40-0.92, PPTX 0.96-0.99, XLSX ~0.2 (cell data). Leaked POWERPNT killed after each run.
- EMULATOR (lock taken/released; emulator started by me and stopped): integration_test/engine_test.dart 13/13;
  test/e2e/device/tools_device.dart 4/4 via flutter drive (wrong password fast fail, shared resources/order/rotation,
  transparent extract, annotate flatten). GeneratedPluginRegistrant.java (integration_test) deleted afterwards.
- Final: dart format + analyze clean on touched files; 249 tests green (test/e2e + related core/widget suites).
- DONE. Status rows: r6/tool_status_tools.md.
