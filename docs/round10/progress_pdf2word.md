# Round 10 — pdf2word (PDF → Word: separate lines merged into one paragraph)

Finding (progress_phone.md A4): `PDFNOVA_QA_Text.pdf` → .docx kept the text but made the 3 lines one paragraph.

## The real input
The phone file is not the device tests' `textPdf` (that one, 16 pt with a 2.3× pitch, already converted to 3
paragraphs on the host before any change). It is a hand-written 688-byte PDF: Helvetica 14 pt at x 60, lines 22 pt apart
(1.57× the size): "PDF NOVA convert test" / "A small text paragraph for Word." / "Second line of text.".
PDFium line boxes (host probe): 16.4 pt high, rights 207.8 / 261.5 / 179.1.

## Root cause (lib/core/conversion/pdf_layout.dart `paragraphs`)
- Gap rule: new paragraph when the gap > 0.8 × the line box height → only from a pitch of ~2.1× the size. The gap here
  is 5.7 pt (< 13.1), and must stay so: Word's 1.5 line spacing (pitch ~1.7× the size) is one paragraph.
- Short-line rule: new paragraph when the line stops > 4 em short of the flow's widest line. The title stops 53.7 pt
  short = 3.8 em (< 56 pt), so it ran into the next line although the next line's first word ("A") fits 3 times over.
- Lines 2-3: line 2 is the widest line, line 3 is under it at the same pitch: geometrically a wrapped paragraph at
  ~1.5 line spacing. Splitting them would need a pitch threshold that also splits every 1.5 / double-spaced paragraph.

## Fix (round 10)
A line also ends its paragraph when the next line's first word (width estimated from the next line's average glyph
width, plus a space) would have fitted at its end with 1 em to spare, judged against the widest of this paragraph's
lines and the next line (local, so a narrower block quote or a right indent is not split). Left-to-right lines only.
Result for the phone file: "PDF NOVA convert test" | "A small text paragraph for Word. Second line of text."

## Checks (host, PDFium)
- Regression: test/core/pdf_to_office_fidelity_test.dart "a short line above a longer one ends its paragraph; lines far
  apart stay apart (round 10 phone smoke)" — the phone file rebuilt with package:pdf (failed before: one paragraph) +
  the textPdf layout (3 paragraphs).
- Round 8 fixtures (test/e2e/create_convert_e2e_test.dart CONVERSION NUMBERS), before = after:
  pdf->docx docx_charts 100.0 % / 1 table / 0 pictures; docx_columns 100.0 % / 0 / 0; docx_table_image 100.0 % / 1 / 1;
  docx_text_styles 95.5 % / 0 / 0; pdf->pptx agenda / charts / launch 100.0 %; pdf->xlsx grid 100.0 % (156 numeric),
  invoice 96.4 % (17), print 89.7 % (56).
- Structure probe (temporary test, not committed): every test_assets/conversion/*.ref.pdf → docx, paragraph count and
  every paragraph's text dumped before and after: identical (26 / 17 / 6 / 29 / 10 / 19 / 8 / 2 / 8 / 5 paragraphs).
- pdf_layout_test, ooxml_test, pdf_to_office_fidelity_test, create_convert_e2e_test: pass. conversion_ui_stall_test:
  PDF → Excel froze 335 ms once when run with the other suites (PDF → Word, same layout code, 74 ms in that run);
  alone it passes, 22 / 20 ms. `flutter analyze` on the two files: no issues.
- Not done: line 3 of the phone file stays in line 2's paragraph (see root cause); if the owner wants every evenly
  spaced line apart, that needs a pitch rule that would also split 1.5 / double-spaced paragraphs.
