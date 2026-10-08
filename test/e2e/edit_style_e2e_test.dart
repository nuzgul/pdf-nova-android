// Edit Text keeps the original's style (owner, round 8 #38 / #39), measured end to end: a page drawn the way real
// PDFs draw text (right-aligned amounts, a centred title, a paragraph with its own line spacing, a letter-spaced heading
// written one object per glyph, rotated, condensed and letter / word-spaced runs, a subset-named font, bold italic
// serif) is read the way the editor reads it (readTextObjects -> editableTextUnits), edited through the editor's model
// (TextObjectEdit -> applyEdits, what Save runs), and the exported file is reopened with PDFium to compare every style
// value with the original: family, size, weight, slant, colour, letter / word spacing, horizontal scale, line spacing,
// alignment, baseline, rotation.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/widgets.dart' show Matrix4;
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
// ignore: implementation_imports
import 'package:pdf/src/pdf/obj/type1_font.dart' show PdfType1Font; // a Type 1 font under any name (not exported)
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import 'e2e_helpers.dart';

const pageW = 595.28, pageH = 841.89;

/// Baselines (page space, y up) of the test page's lines.
const yAmount = 780.0, yTitle = 720.0, yPara = 680.0, pitch = 18.0, yTracked = 540.0, yCondensed = 400.0, ySubset = 360.0, ySpaced = 320.0, ySerif = 280.0;

Future<Uint8List> stylePage() async {
  final doc = pw.Document();
  final helv = PdfFont.helvetica(doc.document), bold = PdfFont.helveticaBold(doc.document), times = PdfFont.times(doc.document);
  final timesBi = PdfFont.timesBoldItalic(doc.document);
  // A producer's subset-named copy of Arial Bold (not embedded: Helvetica-Bold metrics), as PDFs from Word name it.
  final subset = PdfType1Font.create(
    doc.document,
    fontName: 'ABCDEF+Arial-BoldMT',
    ascent: .962,
    descent: -.228,
    fontBBox: const [-170, -228, 1003, 962],
    capHeight: 718,
    stdHW: 118,
    stdVW: 140,
    widths: (bold as PdfType1Font).widths,
  );
  final g = PdfPage(doc.document, pageFormat: PdfPageFormat.a4).getGraphics();
  double w(PdfFont f, double size, String s) => f.stringMetrics(s).advanceWidth * size;
  void text(PdfFont f, double size, String s, double x, double y, {int argb = 0xFF000000, double? charSpace, double? wordSpace, double? scale}) {
    g
      ..saveContext() // Tc / Tw / Tz are graphics state: keep them to this run
      ..setFillColor(PdfColor.fromInt(argb))
      ..drawString(f, size, s, x, y, charSpace: charSpace, wordSpace: wordSpace, scale: scale)
      ..restoreContext();
  }

  // Amounts right-aligned on x = 523, one pitch apart.
  for (final (i, s) in ['Amount', '100.00', '2,500.00'].indexed) {
    text(helv, 12, s, 523 - w(helv, 12, s), yAmount - i * pitch);
  }
  text(bold, 18, 'Annual Report', (pageW - w(bold, 18, 'Annual Report')) / 2, yTitle, argb: 0xFF1D4ED8);
  for (final (i, s) in ['First line of the paragraph', 'Second line goes here', 'Third line ends it'].indexed) {
    text(times, 12, s, 72, yPara - i * pitch);
  }
  // A heading written one object per glyph with 2 pt tracking (PDF NOVA's own spaced rewrites, some generators).
  var x = 72.0;
  for (final word in ['SUB', 'TOTAL']) {
    for (final ch in word.split('')) {
      text(bold, 14, ch, x, yTracked);
      x += w(bold, 14, ch) + 2;
    }
    x += w(bold, 14, ' ');
  }
  g
    ..saveContext()
    ..setTransform(Matrix4.translationValues(100, 450, 0)..rotateZ(math.pi / 6));
  text(helv, 12, 'Rotated words', 0, 0, argb: 0xFF0E9F6E);
  g.restoreContext();
  text(helv, 12, 'Condensed text', 72, yCondensed, scale: .8);
  text(subset, 12, 'Subset name', 72, ySubset, argb: 0xFF1D4ED8);
  text(helv, 11, 'Wide spaced words', 72, ySpaced, charSpace: 1.5, wordSpace: 4);
  text(timesBi, 12, 'Bold italic serif', 72, ySerif, argb: 0xFFDC2626);
  return doc.save();
}

void main() {
  setUpAll(() => initEngines('edit_style'));
  tearDownAll(disposeEngines);

  test('Edit Text keeps family, size, weight, slant, colour, spacing, scale, line spacing, alignment, baseline and rotation (reopened)', () async {
    final src = save('style_page.pdf', await stylePage());
    final objs = await readTextObjects(src, 0);
    // What Edit Text lists (EditorWorkspace._loadExisting): lines with their paragraph style.
    final units = editableTextUnits(objs, pageWidth: pageW);
    TextUnit unit(String t) => units.firstWhere((u) => u.text.trim() == t, orElse: () => throw StateError('no "$t" in ${units.map((u) => u.text).toList()}'));

    // Detection (#39).
    expect(
      [
        for (final s in ['Amount', '100.00', '2,500.00']) unit(s).style.align,
      ],
      everyElement(LineAlign.right),
      reason: 'amounts share their right edge',
    );
    expect(unit('100.00').style.linePitch, closeTo(pitch, .05));
    expect(unit('Annual Report').style.align, LineAlign.center, reason: 'a lone line centred on the page');
    expect([unit('Third line ends it').style.align, unit('Third line ends it').style.linePitch], [LineAlign.left, closeTo(pitch, .05)]);
    expect(unit('SUB TOTAL').members, hasLength(7), reason: 'one box for the glyph-by-glyph heading');
    final heading0 = unit('SUB TOTAL');
    final m = await measureText(src, 0, heading0.index, 'SUB TOTAL', members: heading0.members);
    expect(m.width, closeTo(heading0.viewRect.width, 1.5), reason: 'the inspector measures the heading with its tracking');
    final sub = unit('Subset name').style;
    expect([sub.family, sub.bold, sub.source!.subset, sub.fontName], ['Arial', true, true, 'Arial-BoldMT'], reason: 'subset prefix and MT / Bold tokens normalised');
    expect(unit('Condensed text').style.source!.horizontalScaling, closeTo(.8, .01));
    final spaced = unit('Wide spaced words').style.source!;
    expect([spaced.charSpacing, spaced.wordSpacing], [closeTo(1.5, .2), closeTo(4, .3)]);

    TextObjectEdit edit(String t, String to, {TextFit fit = TextFit.expand}) {
      final u = unit(t);
      return TextObjectEdit(page: 0, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: to, fit: fit);
    }

    final out = save(
      'style_page_edited.pdf',
      await applyEdits(src, [
        edit('100.00', '12,345.00'),
        edit('Annual Report', 'Annual Report 2026'),
        edit('Third line ends it', 'Third line ends it and now it is much longer than the box', fit: TextFit.wrap),
        edit('SUB TOTAL', 'SUB TOTALS'),
        edit('Rotated words', 'Rotated text here'),
        edit('Condensed text', 'Condensed words'),
        edit('Subset name', 'Subset label'),
        edit('Wide spaced words', 'Wide spaced phrase'),
        edit('Bold italic serif', 'Bold italic type'),
      ]),
    );
    final after = await readTextObjects(out, 0);
    final was = {for (final o in objs) o.text.trim(): o};
    Obj obj(String t) => after.firstWhere((o) => o.text.trim() == t, orElse: () => throw StateError('no "$t" in ${after.map((o) => o.text).toList()}'));
    void sameStyle(Obj a, Obj b, String why) {
      expect(b.style.size, closeTo(a.style.size, .05), reason: '$why size');
      expect(b.style.color, a.style.color, reason: '$why colour');
      expect([b.style.bold, b.style.italic], [a.style.bold, a.style.italic], reason: '$why weight / slant');
      expect(b.style.source!.family, a.style.source!.family, reason: '$why family');
    }

    // Alignment: the right edge / the centre stays where it was (#38).
    final amount = obj('12,345.00');
    sameStyle(was['100.00']!, amount, 'amount');
    expect(amount.viewRect.right, closeTo(was['100.00']!.viewRect.right, .6), reason: 'right-aligned: grows to the left');
    expect(amount.style.source!.baselineY, closeTo(yAmount - pitch, .05));
    final title = obj('Annual Report 2026');
    sameStyle(was['Annual Report']!, title, 'title');
    expect(title.viewRect.center.dx, closeTo(was['Annual Report']!.viewRect.center.dx, .6), reason: 'centred: grows both ways');

    // Line spacing: wrapped lines one paragraph pitch apart, from the line's own start.
    final wrapped = [
      for (final o in after)
        if (o.style.fontName == 'Times-Roman' && o.style.source!.baselineY <= yPara - 2 * pitch + .05) o,
    ]..sort((a, b) => b.style.source!.baselineY.compareTo(a.style.source!.baselineY));
    expect(wrapped.map((o) => o.text.trim()).join(' '), 'Third line ends it and now it is much longer than the box');
    expect(wrapped.length, greaterThan(2));
    for (var i = 1; i < wrapped.length; i++) {
      expect(wrapped[i - 1].style.source!.baselineY - wrapped[i].style.source!.baselineY, closeTo(pitch, .05), reason: 'line $i: the paragraph pitch, not 1.2 em');
      expect(wrapped[i].style.source!.baselineX, closeTo(72, .05));
    }

    // Tracking of the glyph-by-glyph heading: the old letters stay where they were, the new one follows 2 pt after.
    List<({String ch, double x})> glyphs(List<Obj> list) => [
      for (final o in list)
        if ((o.style.source!.baselineY - yTracked).abs() < .05) (ch: o.text.trim(), x: o.style.source!.baselineX),
    ]..sort((a, b) => a.x.compareTo(b.x));
    final before = glyphs(objs), now = glyphs(after);
    expect(now.map((g) => g.ch).join(), 'SUBTOTALS');
    for (var i = 0; i < before.length; i++) {
      expect(now[i].x, closeTo(before[i].x, .05), reason: '${before[i].ch}: same place, tracking and word gap kept');
    }
    final helvBold = PdfFont.helveticaBold(PdfDocument());
    expect(now.last.x - now[now.length - 2].x, closeTo(helvBold.stringMetrics('L').advanceWidth * 14 + 2, .05));
    final heading = editableTextUnits(after, pageWidth: pageW).firstWhere((u) => u.text.trim() == 'SUB TOTALS');
    expect([heading.style.fontName, heading.style.size, heading.style.color], ['Helvetica-Bold', closeTo(14, .05), 0xFF000000], reason: 'edited again later as one line');

    // Rotation and origin.
    final rot = obj('Rotated text here').style.source!, rot0 = was['Rotated words']!.style.source!;
    expect(math.atan2(rot.b, rot.a), closeTo(math.pi / 6, .001));
    expect([rot.e, rot.f], [closeTo(rot0.e, .05), closeTo(rot0.f, .05)]);
    sameStyle(was['Rotated words']!, obj('Rotated text here'), 'rotated');

    // Horizontal scale.
    final cond = obj('Condensed words');
    expect(cond.style.source!.horizontalScaling, closeTo(.8, .01));
    sameStyle(was['Condensed text']!, cond, 'condensed');

    // Subset-named font: the same (normalised) family, bold, size, colour and baseline.
    final label = obj('Subset label');
    sameStyle(was['Subset name']!, label, 'subset');
    expect(label.style.source!.baselineY, closeTo(ySubset, .05));

    // Letter and word spacing of a native run: as wide as its glyphs plus the spacing it had.
    final runs = await pdfiumRead(out, (e) => e.withPage(0, (p) => p.textRuns()));
    final phrase = runs.where((r) => const {'Wide', 'spaced', 'phrase'}.contains(r.text.trim())).map((r) => r.bounds).reduce((a, b) => a.expandToInclude(b));
    final natural = PdfFont.helvetica(PdfDocument()).stringMetrics('Wide spaced phrase').advanceWidth * 11;
    expect(phrase.width, closeTo(natural + 17 * 1.5 + 2 * 4, 1.5), reason: 'Tc on 17 gaps, Tw on 2 spaces');
    expect(after.where((o) => (o.style.source!.baselineY - ySpaced).abs() < .05).every((o) => o.style.size == 11), isTrue);

    // Bold italic serif.
    final serif = obj('Bold italic type');
    expect(serif.style.fontName, 'Times-BoldItalic');
    sameStyle(was['Bold italic serif']!, serif, 'serif');
    expect(serif.style.source!.baselineX, closeTo(72, .05));

    expect((await texts(File(out).readAsBytesSync()))[0], isNot(contains('100.00')), reason: 'old words gone');
  });

  test('a number retyped in an Arabic line keeps the line’s Noto Naskh, not a Latin substitute (device QA, round 8)', () async {
    // Arabic PDFs PDF NOVA writes (OCR layer, templates, Text to PDF) and many others use Noto Naskh Arabic, embedded
    // as a subset: the new digits are not in it, but the app ships the full face. Found on the emulator: "7777" came
    // back in Liberation Sans.
    final naskh = pw.Font.ttf(ByteData.sublistView(File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync()));
    final doc = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Text('فاتورة رقم 4821', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: naskh, fontSize: 16)),
        ),
      );
    final src = save('naskh_number.pdf', await doc.save());
    final units = editableTextUnits(await readTextObjects(src, 0), pageWidth: pageW);
    final number = units.firstWhere((u) => u.text.trim() == '4821');
    expect(number.style.source!.family, 'Noto Naskh Arabic');
    final out = save(
      'naskh_number_edited.pdf',
      await applyEdits(src, [
        TextObjectEdit(page: 0, index: number.index, members: number.members, original: number.viewRect, originalText: number.text, style: number.style, text: '7777', fit: TextFit.expand),
      ]),
    );
    final after = await readTextObjects(out, 0);
    final edited = after.firstWhere((o) => o.text.trim() == '7777');
    expect(edited.style.source!.family, 'Noto Naskh Arabic', reason: 'written in ${edited.style.fontName}');
    expect(edited.style.size, closeTo(number.style.size, .05));
    expect(edited.viewRect.right, closeTo(number.viewRect.right, 1), reason: 'the right edge of the number stays');
    expect(after.where((o) => o.text.contains('4821')), isEmpty);
  });
}

typedef Obj = ({int index, String text, Rect viewRect, SourceTextStyle style});
