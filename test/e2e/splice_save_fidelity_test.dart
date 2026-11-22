// Round 24 acceptance: every edit that is not a plain retype — delete, move, restyle, a letter the font lacks, a change
// across word objects, new text / picture / white-out — must change nothing on the page outside the edited objects.
// Until round 24 such a page was written again by PDFium (FPDFPage_GenerateContent), which dropped TJ kerning, Tc / Tw,
// clips and CMYK colours of every other line of the page. Measured on the EXPORTED file at 144 and 300 dpi, zero
// tolerance outside the allowed boxes. Evidence: build/fidelity/splice_*/.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show TextOverrides, pdfiumRead;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import 'e2e_helpers.dart';
import 'exact_edit_fidelity_test.dart' show libraryDoc;
import 'fidelity_helpers.dart';

Future<TextUnit> unitOf(String path, String needle, {int page = 0, double pageWidth = 612}) async =>
    editableTextUnits(await readTextObjects(path, page), pageWidth: pageWidth).firstWhere((u) => u.text.contains(needle), orElse: () => throw StateError('no line holds "$needle"'));

TextObjectEdit editOf(TextUnit u, {int page = 0, String? text, Offset delta = Offset.zero, bool deleted = false, TextOverrides overrides = const TextOverrides()}) =>
    TextObjectEdit(page: page, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: text, delta: delta, deleted: deleted, overrides: overrides);

void main() {
  late Uint8List inter;
  late String picture;
  setUpAll(() async {
    await initEngines('splice_fidelity');
    inter = File('assets/fonts/Inter-Regular.ttf').readAsBytesSync();
    final im = img.Image(width: 40, height: 30);
    for (var y = 0; y < 30; y++) {
      for (var x = 0; x < 40; x++) {
        im.setPixelRgb(x, y, 30 + x * 5, 200 - y * 4, 90);
      }
    }
    picture = save('splice_picture.png', img.encodePng(im));
  });
  tearDownAll(() async {
    writeFidelityReport('splice_save');
    await disposeEngines();
  });

  void expectClean(Fidelity f) {
    // ignore: avoid_print
    print('FIDELITY $f');
    expect(f.textOk, isTrue, reason: '${f.name}: ${f.textAfter}');
    expect(f.outside, 0, reason: '${f.name}: pixels changed outside the edit: $f (build/fidelity/${f.name}/diff.png)');
    expect(f.otherPagesDiffer, 0, reason: '${f.name}: another page changed');
  }

  test('baseline — splice off (before round 24): a deleted cell makes PDFium rewrite the page, pixels change all over it', () async {
    final pdf = designedInvoice();
    final src = save('splice_baseline.pdf', pdf);
    final u = await unitOf(src, '45.00');
    spliceEnabled = false;
    try {
      final f = await itemsAndMeasure('splice_baseline_delete', pdf, [editOf(u, deleted: true)], allowed: [u.viewRect], gone: ['45.00']);
      // ignore: avoid_print
      print('FIDELITY $f');
      expect(f.how, 'regenerated');
      expect(f.outside, greaterThan(1000), reason: 'the regenerated page loses kerning, clips and CMYK colours elsewhere');
    } finally {
      spliceEnabled = true;
    }
  });

  group('designed invoice: non-retype edits change only what they edit', () {
    for (final flate in [false, true]) {
      final v = flate ? 'flate' : 'plain';
      test('$v / delete a table cell', () async {
        final pdf = designedInvoice(flate: flate);
        final src = save('splice_del_$v.pdf', pdf);
        final u = await unitOf(src, '45.00');
        final f = await itemsAndMeasure('splice_delete_$v', pdf, [editOf(u, deleted: true)], allowed: [u.viewRect], gone: ['45.00']);
        expectClean(f);
      });

      test('$v / move the heading down 30 pt', () async {
        final pdf = designedInvoice(flate: flate);
        final src = save('splice_move_$v.pdf', pdf);
        final u = await unitOf(src, '2026-001');
        const d = Offset(0, 30);
        final f = await itemsAndMeasure('splice_move_$v', pdf, [editOf(u, delta: d)], allowed: [u.viewRect, u.viewRect.shift(d)], present: ['2026-001']);
        expectClean(f);
      });

      test('$v / a moved kerned line is exact: the same pixels at its new place, nothing else changes', () async {
        final pdf = designedInvoice(flate: flate);
        final src = save('splice_kmove_$v.pdf', pdf);
        final u = await unitOf(src, 'Project status');
        const d = Offset(250, 0);
        final f = await itemsAndMeasure('splice_kerned_move_$v', pdf, [editOf(u, delta: d)], allowed: [u.viewRect, u.viewRect.shift(d)], present: ['Project status']);
        expectClean(f);
        expect(f.how, 'exact', reason: 'the line keeps its own operators (TJ kerning), not redrawn by PDFium');
        // Its own glyphs, unchanged: the original line's pixels and the moved line's are the same, pixel for pixel.
        final a = await render(pdf, dpi: 144), b = await render(f.edited, dpi: 144);
        final r = u.viewRect.inflate(3);
        final x0 = (r.left * 2).floor(), y0 = (r.top * 2).floor(), w = (r.width * 2).ceil(), h = (r.height * 2).ceil(), dx = (d.dx * 2).round();
        var differ = 0;
        for (var y = y0; y < y0 + h; y++) {
          for (var x = x0; x < x0 + w; x++) {
            for (var ch = 0; ch < 3; ch++) {
              if (a.bgra[(y * a.width + x) * 4 + ch] != b.bgra[(y * b.width + x + dx) * 4 + ch]) differ++;
            }
          }
        }
        expect(differ, 0, reason: 'the moved line is drawn with its own kerning and font, unchanged');
      });

      test('$v / make a table cell bold and red', () async {
        final pdf = designedInvoice(flate: flate);
        final src = save('splice_style_$v.pdf', pdf);
        final u = await unitOf(src, '78.00');
        final f = await itemsAndMeasure(
          'splice_restyle_$v',
          pdf,
          [editOf(u, text: u.text, overrides: const TextOverrides(bold: true, argb: 0xFFCC0000))],
          allowed: [Rect.fromLTRB(u.viewRect.left, u.viewRect.top, u.viewRect.right + u.viewRect.width * .3, u.viewRect.bottom)],
          present: ['78.00'],
        );
        expectClean(f);
      });

      test('$v / add a text box, a picture and a white-out', () async {
        final pdf = designedInvoice(flate: flate);
        const tb = Rect.fromLTWH(380, 150, 180, 40), ib = Rect.fromLTWH(420, 60, 80, 60), wb = Rect.fromLTWH(300, 700, 60, 20);
        final f = await itemsAndMeasure(
          'splice_add_$v',
          pdf,
          [TextItem(page: 0, box: tb, text: 'Added note'), ImageItem(page: 0, box: ib, path: picture), WhiteoutItem(page: 0, box: wb)],
          allowed: [tb.inflate(6), ib, wb],
          present: ['Added note'],
        );
        expectClean(f);
      });

      test('$v / pictures already in the PDF: move one, then delete it, then replace it', () async {
        final pdf = designedInvoice(flate: flate);
        final src = save('splice_pic_$v.pdf', pdf);
        final pics = await pdfiumRead(src, (e) => e.withPage(0, (p) => p.pictures()));
        expect(pics, hasLength(1));
        final pic = pics.single;
        const d = Offset(-60, 90);
        final moved = await itemsAndMeasure('splice_pic_move_$v', pdf, [ImageObjectEdit(page: 0, index: pic.index, original: pic.view, box: pic.view.shift(d))], allowed: [pic.view, pic.view.shift(d)]);
        expectClean(moved);
        expect(moved.how, 'spliced', reason: '${moved.why}');
        // The moved picture is drawn from the page's own image XObject: no copy of it is added under a new name.
        expect(String.fromCharCodes(moved.edited).contains('/NVX'), isFalse, reason: 'the image data is not written again');
        final gone = await itemsAndMeasure('splice_pic_delete_$v', pdf, [ImageObjectEdit(page: 0, index: pic.index, original: pic.view, deleted: true)], allowed: [pic.view]);
        expectClean(gone);
        expect(gone.diffs[144]!.insideAny, greaterThan(0), reason: 'the picture is gone');
        final swapped = await itemsAndMeasure('splice_pic_replace_$v', pdf, [ImageObjectEdit(page: 0, index: pic.index, original: pic.view, replacement: picture)], allowed: [pic.view]);
        expectClean(swapped);
        expect(swapped.diffs[144]!.insideAny, greaterThan(0), reason: 'the picture changed');
      });

      test('$v / retype a heading wider (Fit off) plus a move on the same page', () async {
        final pdf = designedInvoice(flate: flate);
        final src = save('splice_mixed_$v.pdf', pdf);
        final a = await unitOf(src, 'Toner'), b = await unitOf(src, 'Quote line one');
        const d = Offset(40, 0);
        final f = await itemsAndMeasure(
          'splice_mixed_$v',
          pdf,
          [editOf(a, text: a.text.replaceFirst('Toner', 'Tonner')), editOf(b, delta: d)],
          allowed: [Rect.fromLTRB(a.viewRect.left, a.viewRect.top, a.viewRect.right + 12, a.viewRect.bottom), b.viewRect, b.viewRect.shift(d)],
          present: ['Tonner', 'Quote line one'],
        );
        expectClean(f);
      });
    }
  });

  group('Microsoft Office exports (xref streams, object streams, marked content, subset TrueType)', () {
    for (final name in ['docx_text_styles', 'xlsx_invoice', 'pptx_agenda']) {
      test('$name: delete one line, move another', () async {
        final file = File('test_assets/conversion/$name.ref.pdf');
        if (!file.existsSync()) return markTestSkipped('test_assets/ not copied into this checkout');
        final pdf = file.readAsBytesSync();
        final src = save('splice_$name.pdf', pdf);
        final w = (await pageInfo(pdf)).first.w;
        final units = editableTextUnits(await readTextObjects(src, 0), pageWidth: w).where((u) => u.text.trim().length > 3).toList();
        expect(units.length, greaterThan(2));
        final a = units[1], b = units[2];
        const d = Offset(0, 24);
        final f = await itemsAndMeasure('splice_office_$name', pdf, [editOf(a, deleted: true), editOf(b, delta: d)], allowed: [a.viewRect, b.viewRect, b.viewRect.shift(d)], dpis: const [144]);
        expect(f.how, 'spliced', reason: '${f.why}');
        expectClean(f);
      });
    }
  });

  group('embedded subset (package:pdf, Type 0)', () {
    test('a letter the subset does not have: only the edited line changes', () async {
      final pdf = await libraryDoc(font: pw.Font.ttf(inter.buffer.asByteData()));
      final src = save('splice_glyph.pdf', pdf);
      final u = await unitOf(src, 'scrolling', pageWidth: 595.28);
      final f = await itemsAndMeasure('splice_missing_glyph', pdf, [editOf(u, text: u.text.replaceFirst('scrolling', 'scrollingz'))], allowed: [u.viewRect.expandToInclude(u.viewRect.shift(const Offset(14, 0)))], present: ['scrollingz']);
      expectClean(f);
    });

    test('a change across two word objects: only that line changes', () async {
      final pdf = await libraryDoc(font: pw.Font.ttf(inter.buffer.asByteData()));
      final src = save('splice_words.pdf', pdf);
      final u = await unitOf(src, 'confirm steady', pageWidth: 595.28);
      final f = await itemsAndMeasure('splice_two_words', pdf, [editOf(u, text: u.text.replaceFirst('confirm steady', 'confirms stable'))], allowed: [u.viewRect.expandToInclude(u.viewRect.shift(const Offset(20, 0)))], present: ['confirms stable']);
      expectClean(f);
    });
  });
}
