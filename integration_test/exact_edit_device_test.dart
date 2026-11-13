// Round 22 on a real phone: the exact text-edit engine with the phone's own PDFium, zlib and isolates.
// (1) The designed invoice (kerned TJ, Tc / Tw, CMYK, clip, form, table …): a digit (locked) and an added letter
//     (flowed) are saved through the editor's Save; the phone renders the original and the result and every pixel
//     outside the edited line must be the same, at 144 dpi. (2) One digit on page 75 of the 150-page fixture: exact, the
//     neighbouring pages unchanged, within a time budget. Prints the timings and peak RSS for docs/round22.
//   flutter drive --profile --flavor qa -d <device> --driver=test_driver/integration_test.dart \
//     --target=integration_test/exact_edit_device_test.dart --dart-define-from-file=config/firebase_qa.json
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import '../test/e2e/fidelity_helpers.dart' show designedInvoice;
import 'large_pdf_fixture.dart';

Future<({Uint8List bgra, int width, int height})> _page(Uint8List pdf, int page, double dpi) async {
  final d = await PdfDocument.openData(pdf);
  try {
    return await renderPageBgra(d.pages[page], dpi);
  } finally {
    await d.dispose();
  }
}

/// Pixels that differ between [a] and [b] outside the rows [top, bottom) (the edited line, in pixels).
int _differOutside(Uint8List a, Uint8List b, int width, int top, int bottom) {
  var n = 0;
  for (var i = 0; i < a.length; i += 4) {
    final y = i ~/ 4 ~/ width;
    if (y >= top && y < bottom) continue;
    if (a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2]) n++;
  }
  return n;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('exact edits on the phone: only the edited line changes; 150 pages within budget', (t) async {
    await t.runAsync(() async {
      await pdfrxFlutterInitialize();
      await PdfFontPack.ready();
      final dir = await getTemporaryDirectory();
      var peakRss = ProcessInfo.currentRss;
      void rss() {
        if (ProcessInfo.currentRss > peakRss) peakRss = ProcessInfo.currentRss;
      }

      Future<({Uint8List pdf, EditReport report, TextUnit unit, int ms})> edit(String path, int page, String find, String replace, double pageWidth) async {
        final u = editableTextUnits(await readTextObjects(path, page), pageWidth: pageWidth).firstWhere((x) => x.text.contains(find));
        final e = TextObjectEdit(page: page, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: u.text.replaceFirst(find, replace));
        final sw = Stopwatch()..start();
        final r = await applyEditsReport(path, [e]);
        final ms = sw.elapsedMilliseconds;
        expect(r.report.exact[e.id], isNotNull, reason: '"$find" → "$replace": ${r.report.declined[e.id]}');
        rss();
        return (pdf: r.pdf, report: r.report, unit: u, ms: ms);
      }

      // 1. The designed invoice.
      final invoice = designedInvoice(flate: true);
      final inv = File('${dir.path}/r22_invoice.pdf')..writeAsBytesSync(invoice);
      final timings = <String>[];
      for (final (find, replace) in [('2026-001', '2026-002'), ('1250.00', '1280.00'), ('Complete', 'Complate'), ('45.00', '46.00'), ('Project', 'Projects'), ('Total', 'Totals')]) {
        final r = await edit(inv.path, 0, find, replace, 612);
        final a = await _page(invoice, 0, 144), b = await _page(r.pdf, 0, 144);
        final band = r.unit.viewRect.inflate(3);
        final outside = _differOutside(a.bgra, b.bgra, a.width, (band.top * 2).floor(), (band.bottom * 2).ceil());
        expect(outside, 0, reason: '"$find" → "$replace": pixels changed outside the edited line');
        final other = await _page(invoice, 1, 96), otherAfter = await _page(r.pdf, 1, 96);
        expect(_differOutside(other.bgra, otherAfter.bgra, other.width, 0, 0), 0, reason: 'page 2 untouched');
        final d = await PdfDocument.openData(r.pdf);
        final text = await pageText(d.pages[0]);
        await d.dispose();
        expect(text, contains(replace));
        timings.add('$find→$replace ${r.report.exact.values.single.mode!.name} ${r.ms}ms');
      }

      // 2. 150 pages (text, photos, scans): page 75.
      final large = File('${dir.path}/r22_large.pdf')..writeAsBytesSync(await buildLargePdf());
      final bytes = large.readAsBytesSync();
      final r = await edit(large.path, 74, 'Page 75 of', 'Page 79 of', 595);
      for (final p in [73, 75]) {
        final a = await _page(bytes, p, 96), b = await _page(r.pdf, p, 96);
        expect(_differOutside(a.bgra, b.bgra, a.width, 0, 0), 0, reason: 'page ${p + 1} untouched');
      }
      rss();
      // ignore: avoid_print
      print('exact-edit-device: invoice [${timings.join(' · ')}] · 150 pages (${bytes.length ~/ 1024} KB) page 75 ${r.report.exact.values.single.mode!.name} ${r.ms}ms · peak RSS ${peakRss ~/ (1 << 20)} MB');
      expect(r.ms, lessThan(5000), reason: 'one exact edit of a ${bytes.length ~/ 1024} KB file');
      expect(peakRss, lessThan(900 << 20));
      inv.deleteSync();
      large.deleteSync();
    });
  });
}
