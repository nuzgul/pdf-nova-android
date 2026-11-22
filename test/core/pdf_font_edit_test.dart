// Editing existing PDF text keeps the original font / style (SPEC §24–29): style detection, font resolution, Arabic
// shaping, spacing preservation, fit / wrap geometry and the BaseFont-collision case, on the host PDFium
// (build/native_assets/windows/pdfium.dll). Fonts come straight from the repo's asset files (no bundle needed).
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/fonts/bundled_fonts.dart';
import 'package:pdf_nova/core/pdf/arabic_shape.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart' as tools;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf/pdf.dart' show PdfColor, PdfColors, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

typedef Obj = ({int index, String text, Rect viewRect, SourceTextStyle style});

PdfFontPack filePack() {
  final manifest = File(bundledFontsManifest).readAsStringSync();
  final bytes = {for (final f in BundledFonts.fromJson(manifest).fonts) f.asset: File(f.asset).readAsBytesSync()};
  for (final a in [PdfFontPack.interRegular, PdfFontPack.interBold, PdfFontPack.notoNaskh]) {
    bytes[a] = File(a).readAsBytesSync();
  }
  return PdfFontPack(manifest, bytes);
}

Future<Uint8List> stylesPdf() async {
  final interBold = pw.Font.ttf(File('assets/fonts/Inter-Bold.ttf').readAsBytesSync().buffer.asByteData());
  final naskh = pw.Font.ttf(File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync().buffer.asByteData());
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Hello world one', style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 12)),
          pw.Text(
            'Bold heading two',
            style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 14, color: PdfColors.red),
          ),
          pw.Text('Times italic three', style: pw.TextStyle(font: pw.Font.timesItalic(), fontSize: 12)),
          pw.Text('Courier mono four', style: pw.TextStyle(font: pw.Font.courier(), fontSize: 11)),
          pw.Text(
            'Inter embedded five',
            style: pw.TextStyle(font: interBold, fontSize: 13, color: const PdfColor.fromInt(0xFF336699)),
          ),
          pw.Text(
            'مرحبا بالعالم',
            style: pw.TextStyle(font: naskh, fontSize: 14),
            textDirection: pw.TextDirection.rtl,
          ),
          pw.Text('Spaced out', style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 12, letterSpacing: 2)),
          pw.Text(
            'Big colour',
            style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 18, color: PdfColors.green),
          ),
        ],
      ),
    ),
  );
  return doc.save();
}

/// What PDF NOVA's own generators produce (templates, letterheads, text→PDF): Inter via package:pdf, as a subset.
Future<Uint8List> novaPdf() async {
  final inter = pw.Font.ttf(File('assets/fonts/Inter-Regular.ttf').readAsBytesSync().buffer.asByteData());
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Invoice', style: pw.TextStyle(font: inter, fontSize: 12)),
          pw.Text('Total', style: pw.TextStyle(font: inter, fontSize: 12)),
        ],
      ),
    ),
  );
  return doc.save();
}

/// Dark pixels of the page render inside [r] (view points) at [dpi].
Future<int> ink(String path, Rect r, {double dpi = 100}) async {
  final doc = await PdfDocument.openFile(path);
  try {
    final page = await renderPageBgra(doc.pages[0], dpi);
    final k = dpi / 72;
    var n = 0;
    for (var y = math.max(0, (r.top * k).floor()); y < math.min(page.height, (r.bottom * k).ceil()); y++) {
      for (var x = math.max(0, (r.left * k).floor()); x < math.min(page.width, (r.right * k).ceil()); x++) {
        final o = (y * page.width + x) * 4;
        if (page.bgra[o] + page.bgra[o + 1] + page.bgra[o + 2] < 3 * 128) n++;
      }
    }
    return n;
  } finally {
    await doc.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PdfFontPack pack;
  late Directory dir;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    pack = filePack();
    PdfFontPack.cached = pack;
    dir = await Directory.systemTemp.createTemp('pdf_font_edit');
  });

  /// Width of the run reading [t] (spaces ignored: per-glyph objects make PDFium generate some).
  double runWidth(List<PdfTextObject> runs, String t) =>
      runs.firstWhere((r) => r.text.replaceAll(' ', '') == t.replaceAll(' ', ''), orElse: () => throw StateError('no run "$t" in ${runs.map((r) => r.text).toList()}')).bounds.width;

  Obj find(List<Obj> objs, String word, {String? font}) =>
      objs.firstWhere((o) => o.text.trim() == word && (font == null || o.style.fontName == font), orElse: () => throw StateError('no "$word" in ${objs.map((o) => o.text).toList()}'));

  group('pure helpers', () {
    test('standard-14 faces for the metric classes only', () {
      expect(standardFontFor('Arial', bold: true), 'Helvetica-Bold');
      expect(standardFontFor('ABCDEE+Arial-BoldMT', italic: true), 'Helvetica-Oblique');
      expect(standardFontFor('Times New Roman', bold: true, italic: true), 'Times-BoldItalic');
      expect(standardFontFor('Times'), 'Times-Roman');
      expect(standardFontFor('CourierNewPSMT', italic: true), 'Courier-Oblique');
      expect(standardFontFor('Calibri'), isNull);
      expect(standardFontFor('Liberation Sans'), isNull, reason: 'the bundled face is the better match');
    });

    test('Arabic shaping joins letters and is reversible', () {
      final shaped = shapeArabic('بالعالم');
      expect(shaped.runes.where((r) => r >= 0xFB50).length, 7, reason: 'every letter in a presentation form');
      expect(shaped.runes.first, 0xFE91, reason: 'initial BEH');
      expect(shaped.runes.last, 0xFEE2, reason: 'final MEEM');
      expect(shapeArabic('بلا').runes.toList(), [0xFE91, 0xFEFC], reason: 'LAM-ALEF final ligature after a joining letter');
      expect(unshapeArabic(shapeArabic('بلا')), 'بلا');
      expect(unshapeArabic(shaped), 'بالعالم');
      expect(shapeArabic(shaped), shaped, reason: 'idempotent');
      expect(shapeArabic('abc 12'), 'abc 12');
    });

    test('Nova PostScript names are distinct for every bundled face and never collide with the originals', () {
      final reg = BundledFonts.fromJson(File(bundledFontsManifest).readAsStringSync());
      final names = [for (final f in reg.fonts) f.psName, 'Inter-Regular', 'Inter-Bold', 'NotoNaskhArabic-Regular'];
      final renamed = names.map(novaPsName).toList();
      expect(renamed.toSet().length, names.length, reason: renamed.join(','));
      for (final (i, n) in names.indexed) {
        expect(renamed[i].length, n.length);
        expect(renamed[i], isNot(n));
      }
      final bytes = File(PdfFontPack.interRegular).readAsBytesSync();
      expect(readPsName(psRename(bytes, novaPsName('Inter-Regular'))), 'NvInterRegula');
    });
  });

  group('styles PDF', () {
    late String path;
    late List<Obj> objs;
    setUpAll(() async {
      path = '${dir.path}/styles.pdf';
      File(path).writeAsBytesSync(await stylesPdf());
      objs = await readTextObjects(path, 0);
    });

    test('readTextObjects reports family, weight, slant, size, colour, embedding and spacing', () {
      PdfFontDescriptor s(String w, {String? font}) => find(objs, w, font: font).style.source!;
      final hello = s('Hello');
      expect([hello.family, hello.bold, hello.italic, hello.embedded, hello.genericClass], ['Helvetica', false, false, false, 'sans']);
      expect(hello.effectiveSize, closeTo(12, .01));
      expect(hello.fillArgb, 0xFF000000);
      expect(hello.spacingKnown, isTrue);
      expect(hello.charSpacing, closeTo(0, .1));
      expect(hello.horizontalScaling, closeTo(1, .001));
      expect(hello.baselineY, closeTo(hello.f, .01));
      final bold = s('Bold');
      expect([bold.family, bold.bold, bold.weight, bold.baseFont], ['Helvetica', true, 700, 'Helvetica-Bold']);
      expect(bold.effectiveSize, closeTo(14, .01));
      expect(bold.fillArgb, 0xFFF44336);
      final times = s('Times');
      expect([times.family, times.italic, times.genericClass, times.baseFont], ['Times', true, 'serif', 'Times-Italic']);
      expect(times.italicAngle, lessThan(0));
      final courier = s('Courier');
      expect([courier.family, courier.genericClass, courier.effectiveSize], ['Courier', 'mono', 11]);
      final inter = s('Inter');
      expect([inter.family, inter.bold, inter.embedded, inter.fillArgb], ['Inter', true, true, 0xFF336699]);
      expect(inter.fontDataLength, greaterThan(1000));
      expect(inter.fsType, greaterThanOrEqualTo(0), reason: 'OS/2 survives the subset');
      expect(inter.restrictedLicense, isFalse);
      expect(inter.fontHandle, isNot(0));
      final arabic = s('بالعالم');
      expect([arabic.family, arabic.embedded, arabic.spacingKnown], ['Noto Naskh Arabic', true, false]);
      final spaced = s('Spaced');
      expect(spaced.spacingKnown, isTrue);
      expect(spaced.charSpacing, closeTo(2, .3), reason: '2 Tc inferred from the glyph origins');
      expect(spaced.hasSpacing, isTrue);
      final big = s('Big');
      expect([big.effectiveSize, big.fillArgb], [18, 0xFF4CAF50]);
      // The convenience fields the UI already used keep working.
      final st = find(objs, 'Bold').style;
      expect([st.font, st.bold, st.size, st.color, st.family, st.weight], [FontKind.sans, true, 14.0, 0xFFF44336, 'Helvetica', 700]);
    });

    test('measureText: natural width, resolved face and room around the box', () async {
      final world = find(objs, 'world');
      final m = await measureText(path, 0, world.index, 'world wide', fonts: pack);
      expect(m.resolution.match, FontMatch.exact);
      expect(m.resolution.notice, FontNotice.none);
      expect(m.box, world.viewRect);
      expect(m.width, greaterThan(world.viewRect.width + 15));
      expect(m.fits, isFalse);
      expect(m.height, closeTo(12 * 1.15, 1.5));
      final one = find(objs, 'one');
      expect(m.spaceRight, closeTo(one.viewRect.left - world.viewRect.right, .5));
      expect(m.linePitch, inInclusiveRange(10, 25), reason: 'the heading line below');
      expect(m.spaceBelow, greaterThan(0));
      // Another weight of a standard family: the matching standard-14 face.
      final b = await measureText(path, 0, world.index, 'world', overrides: const TextOverrides(bold: true), fonts: pack);
      expect(b.resolution.psName, 'Helvetica-Bold');
      expect(b.resolution.notice, FontNotice.none);
      // A metric alias (Arial is not in this file, so ask for Carlito through a Calibri-named run): nearest fallback for
      // an unknown family is a bundled sans, never silently Inter.
      final n = await measureText(path, 0, world.index, 'wörld', fonts: pack);
      expect(n.resolution.match, FontMatch.exact, reason: 'ö is WinAnsi: still the own standard font');
    });

    test('edits keep font, size, colour, position; spacing and Arabic survive', () async {
      final out = '${dir.path}/styles_edited.pdf';
      final plan = <(String, String, String, TextFit, TextOverrides?)>[
        ('one', 'Helvetica', 'one Zq', TextFit.expand, null),
        ('two', 'Helvetica-Bold', 'two Zq', TextFit.expand, null),
        ('three', 'Times-Italic', 'three Zq', TextFit.expand, null),
        ('four', 'Courier', 'four Zq', TextFit.expand, null),
        ('five', 'Inter-Bold', 'fine', TextFit.expand, null), // every rune already drawn with the subset
        ('embedded', 'Inter-Bold', 'embedded Zq', TextFit.expand, null), // Z, q missing from the subset
        ('مرحبا', 'NotoNaskhArabic-Regular', 'بالعالم', TextFit.expand, null),
        ('Big', 'Helvetica', 'Big Zq', TextFit.expand, null), // unrelated edit on the page of the spaced heading
        ('Hello', 'Helvetica', 'Hello', TextFit.expand, const TextOverrides(bold: true, argb: 0xFF112233)),
        ('world', 'Helvetica', 'world wide web', TextFit.fit, null),
      ];
      final edits = [for (final (w, f, t, fit, ov) in plan) (index: find(objs, w, font: f).index, text: t, fit: fit, overrides: ov, key: w)];
      final (pdf: bytes, result: results) = await pdfiumEditResult(path, fonts: pack, (e) {
        return e.withPage(0, (pg) {
          final results = <String, TextEdit>{};
          final remove = <int>[];
          for (final ed in edits) {
            final r = pg.editText(ed.index, ed.text, fit: ed.fit, overrides: ed.overrides);
            results[ed.key] = r;
            if (r.appended) remove.add(ed.index);
          }
          // Highest index first: removing an object shifts every later index.
          for (final i in remove..sort((a, b) => b.compareTo(a))) {
            pg.removeObject(i);
          }
          return results;
        });
      });
      File(out).writeAsBytesSync(bytes);
      for (final ed in edits) {
        expect(results[ed.key]!.ok, isTrue, reason: ed.key);
      }
      expect(results['one']!.appended, isFalse, reason: 'own non-embedded font: in place');
      expect(results['one']!.resolution.notice, FontNotice.none);
      expect(results['five']!.resolution.notice, FontNotice.reusedEmbedded);
      expect(results['five']!.appended, isFalse);
      expect(results['embedded']!.resolution.match, FontMatch.exact, reason: 'full Inter Bold for an Inter subset');
      expect(results['embedded']!.appended, isTrue);
      expect(results['مرحبا']!.resolution.notice, FontNotice.none, reason: 'the line is Noto Naskh: the full Noto Naskh the app ships is the same family (round 11)');
      expect(results['Hello']!.resolution.psName, 'Helvetica-Bold');

      final after = await readTextObjects(out, 0);
      Obj was(String w, {String? font}) => find(objs, w, font: font);
      void same(Obj a, Obj b, {String? reason}) {
        expect(b.viewRect.left, closeTo(a.viewRect.left, .5), reason: '$reason left');
        expect(b.style.source!.e, closeTo(a.style.source!.e, .5), reason: '$reason origin x');
        expect(b.style.source!.f, closeTo(a.style.source!.f, .5), reason: '$reason baseline');
        expect(b.style.size, closeTo(a.style.size, .05), reason: '$reason size');
        expect(b.style.color, a.style.color, reason: '$reason colour');
        expect(b.style.bold, a.style.bold, reason: '$reason bold');
        expect(b.style.italic, a.style.italic, reason: '$reason italic');
      }

      for (final (w, f, t) in [
        ('one', 'Helvetica', 'one Zq'),
        ('two', 'Helvetica-Bold', 'two Zq'),
        ('three', 'Times-Italic', 'three Zq'),
        ('four', 'Courier', 'four Zq'),
        ('Big', 'Helvetica', 'Big Zq'),
      ]) {
        final o = find(after, t);
        expect(o.style.fontName, f, reason: t);
        same(was(w, font: f), o, reason: t);
        expect(await ink(out, o.viewRect), greaterThan(20), reason: '$t renders');
      }
      final fine = find(after, 'fine');
      expect(fine.style.fontName, 'Inter-Bold');
      same(was('five'), fine, reason: 'fine');
      final emb = find(after, 'embedded Zq');
      expect(emb.style.fontName, 'NvInterBol', reason: 'renamed full Inter, not the subset resource (collision)');
      same(was('embedded'), emb, reason: 'embedded Zq');
      expect(emb.viewRect.height, greaterThan(5));
      expect(emb.viewRect.width, greaterThan(was('embedded').viewRect.width + 10));
      expect(await ink(out, emb.viewRect), greaterThan(40));
      final hello = find(after, 'Hello');
      expect([hello.style.fontName, hello.style.color], ['Helvetica-Bold', 0xFF112233]);
      expect(hello.viewRect.left, closeTo(was('Hello').viewRect.left, .5));
      final fitted = find(after, 'world wide web');
      expect(fitted.style.size, closeTo(12 * .85, .05), reason: 'three words cannot fit in one at ≥ 85 %, so the floor applies');
      expect(fitted.viewRect.left, closeTo(was('world').viewRect.left, .5));

      // Arabic: written shaped and in visual order through Noto Naskh, reads back in reading order, as wide as the
      // original joined word (isolated letters would be about twice as wide) and with ink.
      final arabic = after.where((o) => o.text.trim() == 'بالعالم').toList();
      expect(arabic.length, 2, reason: 'the untouched one and the replacement');
      final neu = arabic.firstWhere((o) => o.style.fontName != 'NotoNaskhArabic-Regular');
      expect(neu.style.fontName, 'NvNotoNaskhArabicRegula');
      final orig = was('بالعالم');
      expect(neu.viewRect.width, closeTo(orig.viewRect.width, orig.viewRect.width * .15));
      expect(neu.style.source!.f, closeTo(was('مرحبا').style.source!.f, .5), reason: 'same baseline');
      expect(neu.style.source!.e, closeTo(was('مرحبا').style.source!.e, .5));
      expect(await ink(out, neu.viewRect), greaterThan(await ink(path, orig.viewRect) ~/ 2));

      // Spacing: the untouched letter-spaced heading keeps its width after the unrelated edits. It is
      // now one object per glyph; PDFium's extraction puts a space into gaps wider than a quarter glyph, so the run is
      // matched with spaces ignored (the documented trade-off).
      final runsBefore = await pdfiumRead(path, (e) => e.withPage(0, (p) => p.textRuns()));
      final runsAfter = await pdfiumRead(out, (e) => e.withPage(0, (p) => p.textRuns()));
      // textRuns keeps "Spaced out" as one run (the word gap is a normal space).
      expect(runWidth(runsBefore, 'Spaced out'), greaterThan(70), reason: '61 pt without the 2 pt letter spacing');
      expect(runWidth(runsAfter, 'Spaced out'), closeTo(runWidth(runsBefore, 'Spaced out'), .5));
      expect(await ink(out, was('Spaced').viewRect), greaterThan(30));
      expect(await ink(out, was('Spaced').viewRect), closeTo(await ink(path, was('Spaced').viewRect), 40), reason: 'same glyphs at the same places');
    });

    test('editing a letter-spaced heading keeps its spacing; wrap breaks lines one pitch apart', () async {
      final out = '${dir.path}/styles_spaced.pdf';
      final spaced = find(objs, 'Spaced'), hello = find(objs, 'Hello');
      final natural = await measureText(path, 0, find(objs, 'one').index, 'Spaced Zq', fonts: pack);
      final (pdf: bytes, result: (sp, wr)) = await pdfiumEditResult(path, fonts: pack, (e) {
        return e.withPage(0, (pg) {
          final sp = pg.editText(spaced.index, 'Spaced Zq');
          final wr = pg.editText(hello.index, 'Hello there my friend', fit: TextFit.wrap);
          for (final i in [if (sp.appended) spaced.index, if (wr.appended) hello.index]..sort((a, b) => b.compareTo(a))) {
            pg.removeObject(i);
          }
          return (sp, wr);
        });
      });
      File(out).writeAsBytesSync(bytes);
      expect(sp.appended, isTrue, reason: 'per-glyph objects');
      expect(sp.resolution.match, FontMatch.exact);
      final runs = await pdfiumRead(out, (e) => e.withPage(0, (p) => p.textRuns()));
      expect(runWidth(runs, 'Spaced Zq'), closeTo(natural.width + 8 * 2, 2), reason: '8 gaps × 2 pt on top of the natural advance');
      expect(wr.appended, isTrue);
      expect(wr.lines, 4);
      final after = await readTextObjects(out, 0);
      final lines = ['Hello', 'there', 'my', 'friend'].map((w) => find(after, w)).toList();
      for (var i = 1; i < lines.length; i++) {
        // Glyph origins, not ink bounds: H and t have different left side bearings (0.8 pt at 12 pt).
        expect(lines[i].style.source!.e, closeTo(lines[0].style.source!.e, .5));
        // Baselines, not ink bottoms: the descender of "my" would add 2.4 pt.
        expect(lines[i - 1].style.source!.f - lines[i].style.source!.f, closeTo(12 * 1.2, .1), reason: 'line $i');
        expect(lines[i].style.fontName, 'Helvetica');
      }
      expect(await ink(out, lines[3].viewRect), greaterThan(20));
    });
    test('size overrides work with Fit, Expand and Wrap (wrap pitch follows the new size)', () async {
      final out = '${dir.path}/styles_overrides.pdf';
      final hello = find(objs, 'Hello'), world = find(objs, 'world'), one = find(objs, 'one');
      final (pdf: bytes, result: results) = await pdfiumEditResult(path, fonts: pack, (e) {
        return e.withPage(0, (pg) {
          final wr = pg.editText(hello.index, 'Hello there my friend', fit: TextFit.wrap, overrides: const TextOverrides(size: 14));
          final fi = pg.editText(world.index, 'world', fit: TextFit.fit, overrides: const TextOverrides(size: 14));
          final ex = pg.editText(one.index, 'one', fit: TextFit.expand, overrides: const TextOverrides(size: 14));
          for (final (r, i) in [(wr, hello.index), (fi, world.index), (ex, one.index)]..sort((a, b) => b.$2.compareTo(a.$2))) {
            if (r.appended) pg.removeObject(i);
          }
          return [wr, fi, ex];
        });
      });
      File(out).writeAsBytesSync(bytes);
      expect(results.every((r) => r.ok), isTrue);
      expect(results[0].lines, greaterThan(1));
      final after = await readTextObjects(out, 0);
      final lines = ['Hello', 'there'].map((w) => find(after, w)).toList();
      expect(lines[0].style.size, closeTo(14, .05));
      expect(lines[0].style.source!.f - lines[1].style.source!.f, closeTo(14 * 1.2, .1), reason: 'pitch of the new size');
      final fitted = find(after, 'world');
      expect(fitted.viewRect.right, lessThanOrEqualTo(world.viewRect.right + .5), reason: 'Fit keeps the box');
      expect(fitted.style.size, inInclusiveRange(14 * .85 - .05, 14), reason: 'scaled from the 14 pt override, not below the floor');
      final grown = find(after, 'one');
      expect(grown.style.size, closeTo(14, .05), reason: 'Expand writes the overridden size as is');
      expect(grown.viewRect.left, closeTo(one.viewRect.left, .5));
    });
  });

  test('Find & Replace uses the same path: replaced words keep their standard font and size', () async {
    final path = '${dir.path}/styles_fr.pdf', out = '${dir.path}/styles_fr_out.pdf';
    File(path).writeAsBytesSync(await stylesPdf());
    File(out).writeAsBytesSync(await tools.replaceText(path, 'heading', 'title'));
    final after = await readTextObjects(out, 0);
    final o = find(after, 'title');
    expect([o.style.fontName, o.style.size, o.style.color], ['Helvetica-Bold', 14.0, 0xFFF44336]);
    expect(after.where((o) => o.text.contains('heading')), isEmpty);
  });

  test('Find & Replace reports the real count: a match split across two text runs is not replaced', () async {
    final path = '${dir.path}/split_fr.pdf';
    File(path).writeAsBytesSync(await stylesPdf());
    expect((await tools.replaceTextCounted(path, 'heading', 'title')).count, 1);
    final doc = pw.Document();
    doc.addPage(pw.Page(build: (_) => pw.Row(children: [pw.Text('Hel'), pw.Text('lo')])));
    final split = '${dir.path}/split_fr2.pdf';
    File(split).writeAsBytesSync(await doc.save());
    expect((await tools.replaceTextCounted(split, 'Hello', 'Bye')).count, 0);
  });

  test('Find & Replace: a run replaced by nothing is removed and counted; text no face can write is not counted', () async {
    // Audit 2026-11-21: both were reported as replaced (success, credit taken) while the file stayed as it was.
    final doc = pw.Document();
    doc.addPage(pw.Page(build: (_) => pw.Column(children: [pw.Text('DRAFT'), pw.Text('Body text stays')])));
    final path = '${dir.path}/draft_fr.pdf';
    File(path).writeAsBytesSync(await doc.save());
    final removed = await tools.replaceTextCounted(path, 'DRAFT', '');
    expect(removed.count, 1);
    final out = '${dir.path}/draft_fr_out.pdf';
    File(out).writeAsBytesSync(removed.pdf);
    final left = (await readTextObjects(out, 0)).map((o) => o.text).join(' ').replaceAll(RegExp(r'\s+'), ' ');
    expect(left, isNot(contains('DRAFT')));
    expect(left, contains('Body text stays'));
    expect((await tools.replaceTextCounted(path, 'DRAFT', '\u{13000}')).count, 0, reason: 'a hieroglyph is in no face: nothing written');
  });

  test('text no face can write: the original is untouched, and Save refuses instead of dropping the edit silently', () async {
    final path = '${dir.path}/nova_unwritable.pdf';
    File(path).writeAsBytesSync(await novaPdf());
    final inv = find(await readTextObjects(path, 0), 'Invoice');
    const typed = 'Invoice \u{13000}'; // an Egyptian hieroglyph: in no bundled or library face
    final (pdf: bytes, result: r) = await pdfiumEditResult(path, fonts: pack, (e) => e.withPage(0, (pg) {
      final r = pg.editText(inv.index, typed);
      return (ok: r.ok, dirty: pg.dirty);
    }));
    expect(r, (ok: false, dirty: false), reason: 'nothing written, the page is not regenerated');
    final out = '${dir.path}/nova_unwritable_out.pdf';
    File(out).writeAsBytesSync(bytes);
    final after = find(await readTextObjects(out, 0), 'Invoice');
    expect((after.text, after.style.fontName), (inv.text, inv.style.fontName), reason: 'the original object was never altered');

    final edit = TextObjectEdit(page: 0, index: inv.index, original: inv.viewRect, originalText: inv.text, style: const SourceTextStyle(), text: typed);
    await expectLater(applyEdits(path, [edit]), throwsA(isA<PdfNovaFailure>()), reason: 'no "saved" with the edit missing');
  });

  test('PDF NOVA-made PDF (Inter subset): new characters render in a renamed full Inter, not as garbage', () async {
    final path = '${dir.path}/nova.pdf', out = '${dir.path}/nova_edited.pdf';
    File(path).writeAsBytesSync(await novaPdf());
    final objs = await readTextObjects(path, 0);
    final inv = find(objs, 'Invoice');
    expect(inv.style.source!.family, 'Inter');
    final (pdf: bytes, result: r) = await pdfiumEditResult(path, fonts: pack, (e) {
      return e.withPage(0, (pg) {
        final r = pg.editText(inv.index, 'Invoice XYZ');
        if (r.appended) pg.removeObject(inv.index);
        return r;
      });
    });
    File(out).writeAsBytesSync(bytes);
    expect(r.ok, isTrue);
    expect(r.resolution.match, FontMatch.exact);
    final after = await readTextObjects(out, 0);
    final total = find(after, 'Total');
    expect(total.style.fontName, 'Inter-Regular', reason: 'the subset is still used by the untouched word');
    final edited = find(after, 'Invoice XYZ');
    expect(edited.style.fontName, 'NvInterRegula');
    expect(edited.viewRect.height, greaterThan(5), reason: 'the audit measured h = 0 with the colliding name');
    expect(edited.viewRect.left, closeTo(inv.viewRect.left, .5));
    expect(await ink(out, edited.viewRect), greaterThan(40));
  });
}
