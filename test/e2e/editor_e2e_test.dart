// End-to-end: Edit PDF and Annotate. The editor's own model (EditHistory + the item types the canvas creates) is
// driven like the UI does, saved through applyEdits (what Save runs), and the EXPORTED file is reopened: PDFium for
// text objects, fonts, sizes, colours, positions and pixels; Syncfusion for annotations and text.
// Edit Text on a scan (OCR fallback) at the UI level: test/widget/ocr_edit_test.dart; engine: test/core/editable_ocr_test.dart.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfColor, PdfColors, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show flattenPdf;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import '../core/ocr_edit_fixture.dart';
import 'e2e_helpers.dart';

typedef Obj = ({int index, String text, Rect viewRect, SourceTextStyle style});

const a4h = 841.89;

/// One A4 page with text in several styles (the kind of PDF people edit): standard fonts, an embedded subset font,
/// colours, sizes; page 2 is a plain report page.
Future<Uint8List> stylesPdf() async {
  final interBold = pw.Font.ttf(File('assets/fonts/Inter-Bold.ttf').readAsBytesSync().buffer.asByteData());
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(60),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Hello world one', style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 12)),
          pw.SizedBox(height: 14),
          pw.Text(
            'Bold heading two',
            style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 14, color: PdfColors.red),
          ),
          pw.SizedBox(height: 14),
          pw.Text('Times italic three', style: pw.TextStyle(font: pw.Font.timesItalic(), fontSize: 12)),
          pw.SizedBox(height: 14),
          pw.Text('Courier mono four', style: pw.TextStyle(font: pw.Font.courier(), fontSize: 11)),
          pw.SizedBox(height: 14),
          pw.Text(
            'Inter embedded five',
            style: pw.TextStyle(font: interBold, fontSize: 13, color: const PdfColor.fromInt(0xFF336699)),
          ),
          pw.SizedBox(height: 14),
          pw.Text('Remove this line', style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 12)),
          pw.SizedBox(height: 14),
          pw.Text('Move me', style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 12)),
        ],
      ),
    ),
  );
  doc.addPage(
    pw.Page(
      build: (_) => pw.Text('Second page body text', style: pw.TextStyle(font: pw.Font.times(), fontSize: 12)),
    ),
  );
  return doc.save();
}

void main() {
  late String src;
  late List<Obj> objs;
  setUpAll(() async {
    await initEngines('editor');
    src = save('styles.pdf', await stylesPdf());
    objs = await readTextObjects(src, 0);
  });
  tearDownAll(disposeEngines);

  Obj find(List<Obj> list, String word, {String? font}) =>
      list.firstWhere((o) => o.text.trim() == word && (font == null || o.style.fontName == font), orElse: () => throw StateError('no "$word" in ${list.map((o) => o.text).toList()}'));

  TextObjectEdit editOf(Obj o, {String? text, Offset delta = Offset.zero, bool deleted = false, TextOverrides overrides = const TextOverrides(), TextFit fit = TextFit.expand}) =>
      TextObjectEdit(page: 0, index: o.index, original: o.viewRect, originalText: o.text, style: o.style, text: text, delta: delta, deleted: deleted, overrides: overrides, fit: fit);

  test('Edit Text: new words keep each source style (font, size, colour, bold, italic, position); move and delete existing text', () async {
    final before = File(src).readAsBytesSync();
    final h = EditHistory();
    for (final (w, f, t) in [
      ('one', 'Helvetica', 'one Zq'),
      ('two', 'Helvetica-Bold', 'two Zq'),
      ('three', 'Times-Italic', 'three Zq'),
      ('four', 'Courier', 'four Zq'),
      ('embedded', 'Inter-Bold', 'embedded Zq'),
    ]) {
      h.add(editOf(find(objs, w, font: f), text: t));
    }
    // Delete a line, move another (a drag = one undo step), restyle a word through the inspector.
    for (final w in ['Remove', 'this', 'line']) {
      h.add(editOf(find(objs, w), deleted: true));
    }
    h.add(editOf(find(objs, 'Move')));
    h.beginGesture();
    for (var i = 1; i <= 10; i++) {
      h.liveReplace((h.items.last as TextObjectEdit).copy(delta: Offset(i * 10, 0)));
    }
    h.endGesture();
    h.add(editOf(find(objs, 'Hello'), text: 'Hello', overrides: const TextOverrides(size: 18, argb: 0xFF0E9F6E, bold: true)));
    final out = save('edit_text.pdf', await applyEdits(src, h.items));
    expect(File(src).readAsBytesSync(), before, reason: 'Save writes a new file, the original is untouched');
    final after = await readTextObjects(out, 0);
    for (final (w, f, t) in [('one', 'Helvetica', 'one Zq'), ('two', 'Helvetica-Bold', 'two Zq'), ('three', 'Times-Italic', 'three Zq'), ('four', 'Courier', 'four Zq')]) {
      final a = find(objs, w, font: f), b = find(after, t);
      expect(b.style.fontName, f, reason: t);
      expect(b.style.size, closeTo(a.style.size, .05), reason: '$t size');
      expect(b.style.color, a.style.color, reason: '$t colour');
      expect([b.style.bold, b.style.italic], [a.style.bold, a.style.italic], reason: t);
      expect(b.viewRect.left, closeTo(a.viewRect.left, .5), reason: '$t position');
    }
    // A subset font that lacks the new letters: the full bundled face of the same family, same size / colour / weight.
    final emb = find(after, 'embedded Zq'), was = find(objs, 'embedded');
    expect(emb.style.source!.family, 'Inter', reason: 'documented substitute: the full face of the same family');
    expect([emb.style.size, emb.style.color, emb.style.bold], [closeTo(was.style.size, .05), was.style.color, true]);
    final text = (await texts(File(out).readAsBytesSync()))[0];
    expect(text, isNot(contains('Remove this line')));
    expect(sfTexts(File(out).readAsBytesSync())[0], contains('one Zq'), reason: 'Syncfusion reads the edited text too');
    final moved = find(after, 'Move');
    expect(moved.viewRect.left, closeTo(find(objs, 'Move').viewRect.left + 100, .5), reason: 'moved 100 pt right');
    final hello = find(after, 'Hello');
    expect([hello.style.fontName, hello.style.color, hello.style.size], ['Helvetica-Bold', 0xFF0E9F6E, closeTo(18, .05)], reason: 'inspector overrides');
    expect(await inkShare(File(out).readAsBytesSync(), find(after, 'two Zq').viewRect, color: 0xF44336, tol: 90), greaterThan(.05), reason: 'red text renders red');
  });

  test('Add Text: fonts, bold / italic / underline, colour, size, alignment and rotation as set', () async {
    final out = save(
      'add_text.pdf',
      await applyEdits(src, [
        TextItem(page: 0, box: const Rect.fromLTWH(300, 60, 220, 24), text: 'Sans Note', size: 18, color: 0xFF2563EB),
        TextItem(page: 0, box: const Rect.fromLTWH(300, 100, 220, 24), text: 'Serif Bold', size: 16, font: FontKind.serif, bold: true, color: 0xFFDC2626),
        TextItem(page: 0, box: const Rect.fromLTWH(300, 140, 220, 24), text: 'Mono Italic', size: 14, font: FontKind.mono, italic: true),
        TextItem(page: 0, box: const Rect.fromLTWH(300, 180, 220, 24), text: 'Underlined', size: 14, underline: true),
        TextItem(page: 0, box: const Rect.fromLTWH(300, 220, 220, 24), text: 'RightSide', size: 14, align: TextAlignKind.right),
        TextItem(page: 0, box: const Rect.fromLTWH(300, 400, 160, 24), text: 'Tilted', size: 20, rotation: 90),
        TextItem(page: 0, box: const Rect.fromLTWH(300, 260, 220, 24), text: 'Ünïcödé €', size: 14),
      ]),
    );
    final bytes = File(out).readAsBytesSync();
    final after = await readTextObjects(out, 0);
    Obj o(String t) => after.firstWhere((x) => x.text.trim() == t, orElse: () => throw StateError('no $t in ${after.map((x) => x.text)}'));
    expect(o('Sans Note').style.source!.family, 'Inter');
    expect(o('Sans Note').style.color, 0xFF2563EB);
    expect(o('Sans Note').style.size, closeTo(18, .05));
    expect(o('Serif Bold').style.fontName, 'Times-Bold');
    expect(o('Mono Italic').style.fontName, 'Courier-Oblique');
    expect(o('Sans Note').viewRect.left, closeTo(300, 2));
    expect(o('RightSide').viewRect.right, closeTo(520, 12), reason: 'right-aligned in its box');
    final tilted = o('Tilted').viewRect;
    expect(tilted.height, greaterThan(tilted.width), reason: 'turned 90 degrees');
    expect((await texts(bytes))[0], contains('Ünïcödé €'));
    final u = o('Underlined').viewRect;
    expect(await inkShare(bytes, Rect.fromLTWH(u.left, u.bottom + .5, u.width, 3), dark: 120), greaterThan(.2), reason: 'underline drawn under the word');
  });

  test('Add Image and Signature: placed where set, opacity, rounded corners, border, crop; a transparent signature over text', () async {
    final photo = save('photo.jpg', photoJpeg(w: 600, h: 400));
    final sig = save('sig.png', pngBytes(200, 60, 0xFF1E3A8A, transparentHalf: true));
    final before = await imageCounts(src);
    final word = find(objs, 'three').viewRect;
    final out = save(
      'images.pdf',
      await applyEdits(src, [
        ImageItem(page: 0, box: const Rect.fromLTWH(320, 300, 240, 160), path: photo),
        ImageItem(page: 0, box: const Rect.fromLTWH(320, 500, 120, 80), path: photo, opacity: .4, radius: 20, borderColor: 0xFF0E9F6E, borderWidth: 3),
        ImageItem(page: 0, box: const Rect.fromLTWH(460, 500, 100, 100), path: photo, crop: const Rect.fromLTRB(.6, 0, 1, .5)),
        ImageItem(page: 0, box: Rect.fromLTWH(word.left - 10, word.top - 10, 200, 60), path: sig, isSignature: true),
      ]),
    );
    final bytes = File(out).readAsBytesSync();
    expect((await imageCounts(out))[0], before[0] + 4 + 0, reason: 'four pictures added (border is a path)');
    // The full photo: red sun near its top-right, green hill at the bottom.
    expect(await inkShare(bytes, const Rect.fromLTWH(490, 330, 20, 20), color: 0xE6281E, tol: 90), greaterThan(.5));
    // 40 % opacity: the sky is lighter than in the opaque copy.
    final opaque = await render(bytes, dpi: 72), sky1 = opaque.bgra[(310 * opaque.width + 330) * 4 + 2], sky2 = opaque.bgra[(510 * opaque.width + 340) * 4 + 2];
    expect(sky2, greaterThan(sky1 + 40), reason: 'translucent picture ($sky1 vs $sky2)');
    expect(await inkShare(bytes, const Rect.fromLTWH(320, 500, 4, 4), color: 0xFFFFFF, tol: 30), greaterThan(.5), reason: 'rounded corner left blank');
    expect(await inkShare(bytes, const Rect.fromLTWH(380, 498, 20, 3), color: 0x0E9F6E, tol: 90), greaterThan(.3), reason: 'green border');
    // Crop (right half of the top): mostly the sun's red at the left part of the cropped picture.
    expect(await inkShare(bytes, const Rect.fromLTWH(470, 520, 80, 60), color: 0xE6281E, tol: 90), greaterThan(.2));
    // Signature: ink where its strokes are, the text under its transparent half is still visible.
    expect(await inkShare(bytes, Rect.fromLTWH(word.left - 10, word.top - 10, 100, 60), color: 0x1E3A8A, tol: 60), greaterThan(.8));
    expect((await texts(bytes))[0], contains('Times italic three'));
  });

  test('Annotate: highlight, underline, strike-out, pen, marker, sticky note, stamp; flatten on save burns them in', () async {
    Rect pageRect(Rect v) => Rect.fromLTRB(v.left, a4h - v.bottom, v.right, a4h - v.top);
    final hello = find(objs, 'Hello').viewRect, two = find(objs, 'two').viewRect, four = find(objs, 'four').viewRect;
    final items = <EditItem>[
      MarkupItem(page: 0, kind: MarkupKind.highlight, viewRects: [hello], pageRects: [pageRect(hello)]),
      MarkupItem(page: 0, kind: MarkupKind.underline, viewRects: [two], pageRects: [pageRect(two)], color: 0xFFDC2626),
      MarkupItem(page: 0, kind: MarkupKind.strikeout, viewRects: [four], pageRects: [pageRect(four)], color: 0xFFDC2626),
      InkItem(
        page: 0,
        strokes: const [
          [Offset(100, 600), Offset(150, 650), Offset(200, 600)],
        ],
        color: 0xFF3525CD,
        width: 3,
      ),
      InkItem(
        page: 0,
        strokes: const [
          [Offset(100, 700), Offset(300, 700)],
        ],
        color: 0xFFFDE047,
        width: 12,
        highlighter: true,
      ),
      NoteItem(page: 0, at: const Offset(500, 80), text: 'Check the totals'),
      TextItem(page: 0, box: const Rect.fromLTWH(380, 620, 160, 40), text: 'APPROVED', size: 20, color: 0xFF0E9F6E, bold: true, border: true),
    ];
    final out = save('annotated.pdf', await applyEdits(src, items));
    final bytes = File(out).readAsBytesSync();
    final a = annotations(bytes)[0];
    final types = a.map((x) => x.type).toList();
    expect(types.where((t) => t == 'PdfTextMarkupAnnotation'), hasLength(3));
    expect(a.map((x) => x.text).join(' '), contains('Check the totals'));
    // Syncfusion's reader has no ink type: the raw file shows the ink annotations.
    expect(RegExp(r'/Subtype\s*/Ink').allMatches(latin1.decode(bytes, allowInvalid: true)).length, 2);
    expect(await inkShare(bytes, hello.deflate(1), color: 0xFDE047, tol: 120), greaterThan(.3), reason: 'yellow highlight renders');
    expect(await inkShare(bytes, const Rect.fromLTWH(148, 640, 4, 12), color: 0x3525CD, tol: 90), greaterThan(.1), reason: 'pen stroke renders');
    expect((await texts(bytes))[0], contains('APPROVED'), reason: 'the stamp is page text');
    // Marker with Multiply (Annotate → Multiply markers): page content instead of an annotation.
    final mult = await applyEdits(src, [items[4]], multiplyMarkers: true);
    expect(annotations(mult)[0], isEmpty);
    expect(latin1.decode(mult, allowInvalid: true), contains('/Multiply'), reason: 'blend mode in the ExtGState');
    // Flatten on save (what Annotate runs): strokes written as page content, the rest burned in; nothing left to edit.
    final flat = await flattenPdf(await applyEdits(src, items, inkAsContent: true));
    expect(annotations(flat)[0], isEmpty);
    expect(RegExp(r'/Subtype\s*/(Ink|Highlight|Text)').hasMatch(latin1.decode(flat, allowInvalid: true)), isFalse, reason: 'no annotation left');
    expect(await inkShare(flat, hello.deflate(1), color: 0xFDE047, tol: 120), greaterThan(.3));
    expect(await inkShare(flat, const Rect.fromLTWH(148, 640, 4, 12), color: 0x3525CD, tol: 90), greaterThan(.1), reason: 'the pen stroke is now page content');
  });

  test('Shapes, line and arrow: stroke, fill, opacity and rotation in the saved file', () async {
    final shapes = [
      for (final (i, k) in [ShapeKind.rect, ShapeKind.roundRect, ShapeKind.ellipse, ShapeKind.triangle].indexed)
        ShapeItem(page: 0, kind: k, a: Offset(60 + i * 120.0, 560), b: Offset(160 + i * 120.0, 660), color: 0xFF111111, fill: 0xFF2563EB, width: 2),
      ShapeItem(page: 0, kind: ShapeKind.rect, a: const Offset(60, 700), b: const Offset(160, 760), fill: 0xFFDC2626, opacity: .4, rotation: 45),
      ShapeItem(page: 0, kind: ShapeKind.line, a: const Offset(200, 720), b: const Offset(400, 720), color: 0xFF0E9F6E, width: 4),
      ShapeItem(page: 0, kind: ShapeKind.arrow, a: const Offset(420, 720), b: const Offset(540, 720), color: 0xFFDC2626, width: 3),
      ShapeItem(page: 0, kind: ShapeKind.check, a: const Offset(60, 780), b: const Offset(90, 810), color: 0xFF0E9F6E, width: 3),
      ShapeItem(page: 0, kind: ShapeKind.cross, a: const Offset(100, 780), b: const Offset(130, 810), color: 0xFFDC2626, width: 3),
    ];
    final bytes = await applyEdits(src, shapes);
    for (var i = 0; i < 4; i++) {
      expect(await inkShare(bytes, Rect.fromLTWH(100 + i * 120.0, 600, 20, 20), color: 0x2563EB, tol: 40), greaterThan(.9), reason: '${shapes[i].kind} filled blue');
    }
    expect(await inkShare(bytes, const Rect.fromLTWH(102, 722, 16, 16), color: 0xF4A8A8, tol: 60), greaterThan(.8), reason: '40 % red, centre of the rotated square');
    expect(await inkShare(bytes, const Rect.fromLTWH(60, 700, 3, 3), color: 0xFFFFFF, tol: 20), greaterThan(.8), reason: 'rotated 45: the corner of the frame is empty');
    expect(await inkShare(bytes, const Rect.fromLTWH(280, 718, 40, 4), color: 0x0E9F6E, tol: 80), greaterThan(.5), reason: 'line');
    expect(await inkShare(bytes, const Rect.fromLTWH(525, 712, 12, 16), color: 0xDC2626, tol: 80), greaterThan(.1), reason: 'arrow head');
    expect(await inkShare(bytes, const Rect.fromLTWH(60, 780, 70, 30), dark: 200), greaterThan(.05), reason: 'check and cross');
  });

  test('Whiteout: covers the words (visual only, stated) in the chosen colour; feathered and grainy masks too', () async {
    final w = find(objs, 'Courier').viewRect.inflate(2);
    final bytes = await applyEdits(src, [WhiteoutItem(page: 0, box: w), WhiteoutItem(page: 0, box: find(objs, 'Times').viewRect.inflate(2), color: 0xFFFAF7F0, feather: 4, grain: true)]);
    expect(await inkShare(bytes, w, dark: 200), 0, reason: 'nothing visible under the white box');
    expect((await texts(bytes))[0], contains('Courier'), reason: 'whiteout is not redaction: the text is still in the file (the UI says so)');
    expect(await inkShare(bytes, find(objs, 'Times').viewRect, dark: 200), lessThan(.01));
  });

  test('History: select & move, resize, rotate, duplicate, z-order, delete, undo / redo, multi-select move + delete; Save writes the final state', () async {
    final h = EditHistory();
    final a = ShapeItem(page: 0, kind: ShapeKind.rect, a: const Offset(60, 560), b: const Offset(120, 620), fill: 0xFF2563EB);
    final b = TextItem(page: 0, box: const Rect.fromLTWH(300, 560, 200, 24), text: 'Group text', size: 16);
    final c = ShapeItem(page: 0, kind: ShapeKind.ellipse, a: const Offset(200, 700), b: const Offset(260, 760), fill: 0xFFDC2626);
    h
      ..add(a)
      ..add(b)
      ..add(c);
    // Move (drag = one step), resize, rotate.
    h.beginGesture();
    for (var i = 1; i <= 5; i++) {
      h.liveReplace(a.moved(Offset(i * 4.0, 0)));
    }
    h.endGesture();
    h.replace((h.items.first as ShapeItem).resized(const Rect.fromLTWH(80, 560, 100, 100)));
    h.replace((h.items.firstWhere((x) => x.id == b.id) as TextItem).rotatedTo(0));
    // Duplicate, bring forward, delete, undo the delete, redo it.
    final copy = h.duplicate(c.id);
    h.reorder(copy.id, 1);
    h.remove(c.id);
    h.undo();
    expect(h.items.any((x) => x.id == c.id), isTrue);
    h.redo();
    expect(h.items.any((x) => x.id == c.id), isFalse);
    // Multi-select: the square and the text move together (one step), then the group is deleted (one step) and undone.
    final group = {a.id, b.id};
    h.beginGesture();
    final start = {
      for (final x in h.items)
        if (group.contains(x.id)) x.id: x,
    };
    for (var i = 1; i <= 4; i++) {
      h.live([for (final x in h.items) start[x.id]?.moved(Offset(0, i * 10.0)) ?? x]);
    }
    h.endGesture();
    h.removeAll(group);
    expect(h.items.map((x) => x.id), [copy.id]);
    h.undo();
    expect(h.items.map((x) => x.id).toSet(), {a.id, b.id, copy.id});
    final bytes = await applyEdits(src, h.items);
    // Square: resized to 100 x 100 at x 80, moved down 40 with the group.
    expect(await inkShare(bytes, const Rect.fromLTWH(85, 605, 90, 50), color: 0x2563EB, tol: 40), greaterThan(.9));
    expect(await inkShare(bytes, const Rect.fromLTWH(85, 562, 90, 30), color: 0x2563EB, tol: 40), lessThan(.1), reason: 'no longer at its old place');
    final t = (await wordRect(bytes, 'Group text'))!;
    expect(t.top, closeTo(600, 6), reason: 'the text moved with the group: $t');
    // The duplicate of the ellipse (offset 12, 12) is saved; the deleted original is not.
    expect(await inkShare(bytes, const Rect.fromLTWH(235, 735, 10, 10), color: 0xDC2626, tol: 40), greaterThan(.9));
    expect(await inkShare(bytes, const Rect.fromLTWH(205, 705, 6, 6), color: 0xDC2626, tol: 40), lessThan(.1));
  });

  test('Edit Text on a scanned page (OCR fallback path): the recognised line is rewritten over a paper patch, the scan stays', () async {
    final text = await sourcePdf();
    final boxes = await sourceBoxes(text);
    final scan = save('scan.pdf', await imageOnlyPdf(text));
    final line = boxes[1];
    final rec = RecognizedLine(text: line.text, box: line.box, baseline: line.box.bottom - 2, size: 12);
    final out = save(
      'scan_edited.pdf',
      await applyEdits(scan, [
        TextObjectEdit(page: 0, index: -2, original: line.box, originalText: line.text, style: const SourceTextStyle(), text: 'The payment is due within sixty days.', ocr: rec),
      ]),
    );
    final after = await readTextObjects(out, 0);
    expect(after.single.text.trim(), 'The payment is due within sixty days.');
    expect(after.single.viewRect.left, closeTo(line.box.left, 2));
    expect((await imageCounts(out))[0], greaterThanOrEqualTo(1), reason: 'the scan image is still there');
  });
}
