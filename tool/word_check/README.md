# PDF → Word visual check (Windows + Microsoft Word)

Compares a PDF page with what Word shows for PDF NOVA's DOCX of it, without saving anything in Word.

1. Convert with the app's own converter on the PC (host PDFium): copy `convert_probe_test.dart.txt` to
   `scratch_tests/convert_probe_test.dart` (git-ignored) and run
   `PROBE_DIR=<folder> PROBE_FILES=<name> flutter test scratch_tests/convert_probe_test.dart`
   → `<folder>/<name>.docx`, `<name>.pptx` and `<name>-pdf-1.png` (the PDF page at 110 dpi).
2. Render the DOCX pages with Word (opened read-only, never saved):
   `powershell -ExecutionPolicy Bypass -File tool/word_check/docx_pages.ps1 -file <folder>\<name>.docx -outPrefix <folder>\<name>-word`
   → one EMF per page. Run it in a job with a timeout: Word can hang on hidden dialogs.
3. `python -c "from PIL import Image; w=Image.open('<name>-word-1.emf'); w.load(dpi=110); w.save('<name>-word-1.png')"`
   and put the two PNGs side by side.
