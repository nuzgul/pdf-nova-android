1. lib/core/pdf/pdf_tools.dart detectHeadings (line ~79): scan in batches of 16 pages so the single PDFium worker can serve page renders / page text in between (Reading Mode on 150 pages: a page turn waited 0.8–4.6 s on the host while the scan ran). Replace the function with:

Future<List<({String title, int page, int level})>> detectHeadings(String path, {String? password}) async {
  // In batches: one pdfiumRead holds pdfrx's single PDFium worker, so a whole-document scan made every page render /
  // text request of the viewer wait for it.
  final count = await pdfiumRead(path, password: password, _pageCountOf);
  final runs = <({int page, String text, double size, bool bold, double top})>[];
  for (var start = 0; start < count && runs.length < 20000; start += 16) {
    runs.addAll(await pdfiumRead(path, password: password, _headingRunsOf(start, math.min(count, start + 16), 20000 - runs.length)));
  }
  return Isolate.run(() => headingsFromRuns(runs));
}

int _pageCountOf(PdfiumEditor e) => e.pageCount;

/// Top level, so the closure sent to the PDFium worker captures only the page range.
List<({int page, String text, double size, bool bold, double top})> Function(PdfiumEditor e) _headingRunsOf(int from, int to, int budget) => (e) {
  final out = <({int page, String text, double size, bool bold, double top})>[];
  for (var i = from; i < to && out.length < budget; i++) {
    e.withPage(i, (p) {
      for (final o in p.textObjects()) {
        final t = o.text.trim();
        if (t.isNotEmpty) out.add((page: i, text: t, size: o.effectiveSize, bold: o.traits.bold, top: p.rectToView(o.bounds).top));
      }
    });
  }
  return out;
};

Validated on the host with the 150-page fixture (temporary test, same code): identical headings list (74, same pages/levels/titles), a page turn during the scan waited 66 ms instead of 849 ms; the scan itself 1.95 s instead of 1.16 s (document reopened per batch). After applying, test/widget/large_pdf_viewer_test.dart prints the new wait.

2. lib/core/vault/vault_library.dart line ~150: schedule Vault Sync only for changes it carries, not for a document merely opened (lastOpenedAt) — replace
    changes = repo.watch().skip(1).listen((_) => v.schedule());
with
    // Only what Vault Sync carries (content, name, folder, category, tags, favourite): opening a document doesn't sync.
    changes = repo
        .watch()
        .map((docs) => [for (final d in docs) [d.id, d.path, d.sizeBytes, d.modifiedAt.millisecondsSinceEpoch, d.displayName, d.folderId, d.category, d.tags, d.favorite].join('|')].join('\n'))
        .distinct()
        .skip(1)
        .listen((_) => v.schedule());
(The page-position writes no longer notify at all — perf fix in document_repository.saveLastPage.)

3. App size (byte-identical duplicates, 1.31 MB): delete android/app/src/main/res/drawable-night-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/android12splash.png — identical bytes to drawable-<dpi>/android12splash.png; values-night-v31/styles.xml references @drawable/android12splash, which then resolves to the same images. (flutter_native_splash recreates them when re-run with color_dark: delete again after regenerating.)

4. App size (optional, owner decision): assets/fonts/hf/Lato-Regular.ttf + Lato-Bold.ttf are the only FULL fonts among the Header & Footer fonts (2 164 code points; Arimo/Gelasio/Roboto/… are Latin subsets of ~360). Subsetting them to the same set as the other hf fonts + nova Lato italics (425 code points, fontTools, as tool/fonts/build_fonts.py does) = 641 → 145 KB each, −500 KB in the APK. Same for the UI font Inter (4 × ~410 KB → ~127 KB, −550 KB) but that drops Inter's Cyrillic/Greek/Vietnamese glyphs (UI falls back to Roboto for such file names) — not recommended without the owner's OK.

5. Observation for the tools owner (lib/core/pdf/sf_ops.dart applyDesign, not changed by me): numbering the 150-page fixture
   (3.8 MB) gives a 5.1 MB file with two %%EOF — an incremental update keeps the old page objects. A full rewrite
   (fileStructure.incrementalUpdate = false, as removeMetadata now does) would probably bring it back near the input size;
   not measured. Evidence: test/widget/large_pdf_viewer_test.dart "exporting the whole 150-page document" prints the sizes.
