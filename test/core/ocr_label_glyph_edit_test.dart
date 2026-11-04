// Round 21 (owner 2026-11-04, phone screenshots of a USB Wi-Fi stick label): OCR read the logo "X5TECH" as "XSTEE."
// and "WIRELESS USB" as one word "WIRELESSJSB"; adding ONE letter redrew the whole OCR word from that text — misreads
// and all — in a substitute face ("XSTEE." in a slanted bold serif, "WWIRELESSJSB"). Owner: "if I want to add another
// X it is added next to the original X, same line and same style". Fixture like the label: white label on a dark
// ground, a big oblique logo, a letter-spaced model number, a small caps line; scanned soft (blur, grain, JPEG); the
// fake engine "reads" the owner's misreads. Checked on the EXPORTED file: the new letter is a copy of the scanned one,
// every other glyph keeps its pixels (in place, or moved along by exactly the copy's width), other lines untouched.
// LABEL_CROPS=<dir> writes before / after crops.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'ocr_edit_fixture.dart' show FakeOcrEngine;
import 'ocr_visual_edit_round16_test.dart' show diffIn, renderPx, softScanOf;
import 'ocr_visual_edit_test.dart' show lum;

const _pageW = 300.0, _pageH = 120.0, _ink = 0xFF1C1C1C;
const k = 200 / 72;

Future<Uint8List> labelPdf() {
  pw.TextStyle st(pw.Font f, double size, {double spacing = 0}) => pw.TextStyle(font: f, fontSize: size, color: const PdfColor.fromInt(_ink), letterSpacing: spacing);
  pw.Widget at(double l, double t, pw.Widget c) => pw.Positioned(left: l, top: t, child: c);
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(_pageW, _pageH),
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Stack(
          children: [
            pw.Positioned.fill(child: pw.Container(color: const PdfColor.fromInt(0xFF34363A))),
            pw.Positioned(left: 8, top: 8, right: 8, bottom: 8, child: pw.Container(color: const PdfColor.fromInt(0xFFFFFFFF))),
            at(22, 22, pw.Text('X5TECH', style: st(pw.Font.helveticaBoldOblique(), 34, spacing: 1.5))),
            at(186, 26, pw.Text('XBL-LW02', style: st(pw.Font.helveticaBold(), 12, spacing: 1.2))),
            // One object per word (their boxes are read back from the text layer).
            at(120, 82, pw.Text('WIRELESS', style: st(pw.Font.helveticaBold(), 9, spacing: .4))),
            at(170, 82, pw.Text('USB', style: st(pw.Font.helveticaBold(), 9, spacing: .4))),
            at(192, 82, pw.Text('LAN', style: st(pw.Font.helveticaBold(), 9, spacing: .4))),
            at(214, 82, pw.Text('CARD', style: st(pw.Font.helveticaBold(), 9, spacing: .4))),
          ],
        ),
      ),
    );
  return doc.save();
}

/// Ink column runs (scan px) across [box] (view points) in [im]: columns with at least two dark pixels.
List<(int, int)> runsIn(img.Image im, Rect box) {
  final out = <(int, int)>[];
  int? open;
  final x0 = (box.left * k).floor(), x1 = (box.right * k).ceil();
  for (var x = x0; x <= x1; x++) {
    var n = 0;
    for (var y = (box.top * k).floor(); x < x1 && y < (box.bottom * k).ceil(); y++) {
      if (lum(im.getPixel(x, y)) < 110) n++;
    }
    if (n >= 2) {
      open ??= x;
    } else if (open != null) {
      // A sliver a pixel off a glyph (a thin stroke reading a level lighter) is that glyph.
      if (out.isNotEmpty && open - out.last.$2 <= 1 && (x - open <= 3 || out.last.$2 - out.last.$1 <= 3)) {
        out.last = (out.last.$1, x);
      } else {
        out.add((open, x));
      }
      open = null;
    }
  }
  return out;
}

/// Mean |Δ lum| between glyph run [a] of [ia] and run [b] of [ib], laid left-aligned over [rows] (view points), on
/// the letter's ink (pixels dark in either; the paper's grain behind a moved letter is another spot's).
double glyphDiff(img.Image ia, (int, int) a, img.Image ib, (int, int) b, Rect rows) {
  var sum = 0.0, n = 0;
  final w = (a.$2 - a.$1) > (b.$2 - b.$1) ? a.$2 - a.$1 : b.$2 - b.$1;
  for (var y = (rows.top * k).floor(); y < (rows.bottom * k).ceil(); y++) {
    for (var x = 0; x < w; x++) {
      final la = lum(ia.getPixel(a.$1 + x, y)), lb = lum(ib.getPixel(b.$1 + x, y));
      if (la > 150 && lb > 150) continue;
      sum += (la - lb).abs();
      n++;
    }
  }
  return n == 0 ? 255 : sum / n;
}

void main() {
  late Directory tmp;
  late Uint8List srcPdf;
  final words = <String, Rect>{}; // tight ink boxes (view points)
  final cropDir = Platform.environment['LABEL_CROPS'];
  var scanW = 0, scanH = 0;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('label21');
    srcPdf = await labelPdf();
    final srcPath = '${tmp.path}/label.pdf';
    File(srcPath).writeAsBytesSync(srcPdf);
    final clean = await renderPx(srcPdf, (_pageW * k).round(), (_pageH * k).round());
    Rect inkBox(Rect around) {
      var l = 1e9, t = 1e9, r = -1.0, b = -1.0;
      for (var y = (around.top * k).floor(); y < (around.bottom * k).ceil(); y++) {
        for (var x = (around.left * k).floor(); x < (around.right * k).ceil(); x++) {
          if (lum(clean.getPixel(x, y)) > 128) continue;
          l = l < x ? l : x.toDouble();
          t = t < y ? t : y.toDouble();
          r = r > x + 1 ? r : x + 1.0;
          b = b > y + 1 ? b : y + 1.0;
        }
      }
      return Rect.fromLTRB(l / k, t / k, r / k, b / k);
    }

    for (final o in await readTextObjects(srcPath, 0)) {
      words[o.text.trim()] = inkBox(o.viewRect.inflate(1).intersect(const Rect.fromLTRB(9, 9, _pageW - 9, _pageH - 9)));
    }
    words.forEach((n, r) => print('LABEL word $n $r')); // ignore: avoid_print
  });

  Future<(String, Uint8List)> scan(String name) async {
    final s = await softScanOf(srcPdf);
    scanW = s.w;
    scanH = s.h;
    final path = '${tmp.path}/$name.pdf';
    File(path).writeAsBytesSync(s.pdf);
    return (path, s.pdf);
  }

  Future<RecognizedPage> read(String path) async {
    final logo = words['X5TECH']!, model = words['XBL-LW02']!;
    final wu = words['WIRELESS']!.expandToInclude(words['USB']!);
    final small = wu.expandToInclude(words['LAN']!).expandToInclude(words['CARD']!);
    final fake = FakeOcrEngine(
      [
        (text: 'XSTEE.', box: logo.inflate(1)), // the owner's misreads
        (text: 'XBL-LW02', box: model.inflate(1)),
        (text: 'WIRELESSJSB LAN CARD', box: small.inflate(1)),
      ],
      dpi: 200,
      words: {
        'XSTEE.': [logo.inflate(1)],
        'XBL-LW02': [model.inflate(1)],
        'WIRELESSJSB LAN CARD': [wu.inflate(1), words['LAN']!.inflate(1), words['CARD']!.inflate(1)],
      },
    );
    return (await recognizeForEdit(path, const [0], service: OcrService(latin: fake, arabic: fake), language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), dpi: 200))[0]!;
  }

  RecognizedLine line(RecognizedPage p, String text) => p.lines.firstWhere((l) => l.text == text, orElse: () => throw StateError('${p.lines.map((l) => l.text)}'));
  TextObjectEdit edit(RecognizedLine l, String text) => TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text);

  Future<(img.Image, img.Image, String)> export(String name, Map<String, String> changes) async {
    final (path, bytes) = await scan(name);
    final page = await read(path);
    final out = '${tmp.path}/${name}_out.pdf';
    File(out).writeAsBytesSync(await applyEdits(path, [for (final e in changes.entries) edit(line(page, e.key), e.value)]));
    final before = await renderPx(bytes, scanW, scanH), after = await renderPx(File(out).readAsBytesSync(), scanW, scanH);
    if (cropDir != null) {
      Directory(cropDir).createSync(recursive: true);
      File('$cropDir/${name}_before.png').writeAsBytesSync(img.encodePng(before));
      File('$cropDir/${name}_after.png').writeAsBytesSync(img.encodePng(after));
    }
    return (before, after, out);
  }

  /// Pixels (lum) that changed by more than 24 levels outside [allowed] (view points).
  int changedOutside(img.Image a, img.Image b, List<Rect> allowed) {
    var n = 0;
    for (var y = 0; y < scanH; y++) {
      for (var x = 0; x < scanW; x++) {
        if (allowed.any((r) => r.contains(Offset((x + .5) / k, (y + .5) / k)))) continue;
        if ((lum(a.getPixel(x, y)) - lum(b.getPixel(x, y))).abs() > 24) n++;
      }
    }
    return n;
  }

  /// [before]'s glyph runs of [box] against [after]'s: one more, the copy right after run [at] - 1 alike to the
  /// original [src] run, the runs before kept in place and those after moved along by one and alike.
  /// [left]: how far left the line may have moved to make room (view x), when a block on its right stops it growing.
  void copiedGlyph(img.Image before, img.Image after, Rect box, {required int at, required int src, required String name, double? left, double? right}) {
    final rb = runsIn(before, box.inflate(2));
    final room = Rect.fromLTRB(left ?? box.left - 2, box.top - 2, right ?? box.right + (rb[src].$2 - rb[src].$1 + 8) / k, box.bottom + 2); // room for the copy
    final ra = runsIn(after, room);
    // ignore: avoid_print
    print('LABEL $name runs before ${rb.length} $rb\nLABEL $name runs after  ${ra.length} $ra');
    expect(ra.length, rb.length + 1, reason: '$name: exactly one glyph added');
    final lead = ra[0].$1 - rb[0].$1; // the line moved left to make room (0: the glyphs before stay where they are)
    if (left == null) expect(lead, 0, reason: '$name: the glyphs before the change stay in place');
    for (var i = 0; i < at; i++) {
      expect((ra[i].$1 - rb[i].$1 - lead).abs(), lessThanOrEqualTo(1), reason: '$name: glyph $i keeps its place in the line');
      expect(glyphDiff(before, rb[i], after, (rb[i].$1 + lead, rb[i].$2 + lead), box), lessThan(lead == 0 ? 2 : 10), reason: '$name: glyph $i keeps its pixels');
    }
    expect(glyphDiff(before, rb[src], after, ra[at], box), lessThan(12), reason: '$name: the new glyph is a copy of the scanned one');
    expect((ra[at].$2 - ra[at].$1 - (rb[src].$2 - rb[src].$1)).abs(), lessThanOrEqualTo(2), reason: '$name: same width');
    // The glyphs after it all move by one shift (a run's edge may read a pixel off where the copy's soft edge meets it).
    final moves = [for (var i = at; i < rb.length; i++) ra[i + 1].$1 - rb[i].$1]..sort();
    final shift = moves.isEmpty ? 0 : moves[moves.length ~/ 2];
    for (var i = at; i < rb.length; i++) {
      expect((ra[i + 1].$1 - rb[i].$1 - shift).abs(), lessThanOrEqualTo(1), reason: '$name: glyph $i moved along with the rest');
      expect(glyphDiff(before, rb[i], after, (rb[i].$1 + shift, rb[i].$2 + shift), box), lessThan(10), reason: '$name: glyph $i keeps its pixels, moved');
    }
    // The gap it went into (a tight pair stays tight), or at a word's end the word's usual one.
    final gaps = [for (var i = 1; i < rb.length; i++) rb[i].$1 - rb[i - 1].$2]..sort(), gap = at < rb.length ? rb[at].$1 - rb[at - 1].$2 : gaps[gaps.length ~/ 2];
    expect((ra[at].$1 - ra[at - 1].$2 - gap).abs(), lessThanOrEqualTo(2), reason: '$name: the usual glyph gap of the word before the copy');
  }

  test('glyphSplit / clonePlan: a doubled letter copies its neighbour; a cut falls in a glyph gap', () {
    const w = RecognizedLine(text: 'XBL-LW02', box: Rect.fromLTRB(0, 0, 80, 10), baseline: 9, size: 10);
    const l = RecognizedLine(text: 'XBL-LW02', box: Rect.fromLTRB(0, 0, 80, 10), baseline: 9, size: 10, words: [w]);
    final runs = [
      [for (var i = 0; i < 8; i++) (i * 10.0, i * 10.0 + 7)],
    ];
    final c = glyphSplit(l, 'XBL-LW022', runs);
    expect(c.gap, 3);
    final span = editSpan(c.line, 'XBL-LW022')!;
    final plan = clonePlan(c.line, span, c.glyphs, c.gap)!;
    final (s0, s1, d) = plan.parts.single;
    expect([s0, s1, d], [70, 77, 80], reason: 'the scanned 2, a glyph gap after the word');
    // Inside a word whose runs don't match its letters ("X5TECH" read "XSTEE."): cut at the gap nearest 1/6.
    const lw = RecognizedLine(text: 'XSTEE.', box: Rect.fromLTRB(0, 0, 70, 30), baseline: 28, size: 30);
    const logo = RecognizedLine(text: 'XSTEE.', box: Rect.fromLTRB(0, 0, 70, 30), baseline: 28, size: 30, words: [lw]);
    final lr = [
      [(0.0, 14.0), (16.0, 26.0), (28.0, 40.0), (42.0, 52.0), (54.0, 64.0)],
    ];
    final s = glyphSplit(logo, 'XXSTEE.', lr);
    expect(s.line.words.map((x) => x.text), ['X', 'STEE.']);
    expect(s.line.words.first.box.right, 14);
    expect(s.line.words.last.box.left, 16);
    final sp = editSpan(s.line, 'XXSTEE.')!;
    expect((sp.from, sp.to, sp.text), (1, 1, 'X'));
    final (l0, l1, ld) = clonePlan(s.line, sp, s.glyphs, s.gap)!.parts.single;
    expect([l0, l1, ld], [0, 14, 16], reason: 'the X, in the gap it was set in');
    // A letter the line doesn't show: no copy (typeset in the scan's style instead).
    expect(clonePlan(s.line, editSpan(glyphSplit(logo, 'XQSTEE.', lr).line, 'XQSTEE.')!, s.glyphs, s.gap), isNull);
  });

  test('logo "XSTEE." → "XXSTEE.": a copy of the scanned X; the longer logo moves left into free space and never touches "XBL-LW02"', () async {
    final (before, after, _) = await export('logo', {'XSTEE.': 'XXSTEE.'});
    final logo = words['X5TECH']!, model = words['XBL-LW02']!;
    copiedGlyph(before, after, logo, at: 1, src: 0, name: 'logo', left: 9.5, right: model.left - .5);
    final (mean, big) = diffIn(before, after, model.inflate(2), k);
    expect(big, 0, reason: 'the model number beside the logo is untouched (mean |Δ| ${mean.toStringAsFixed(2)})');
    final runsA = runsIn(after, Rect.fromLTRB(9.5, logo.top - 2, model.left - .5, logo.bottom + 2));
    expect(runsA.last.$2 / k, lessThan(model.left - 2), reason: 'the logo stops short of the model number');
    final grown = Rect.fromLTRB(9, logo.top - 6, model.left - 2.5, logo.bottom + 6);
    expect(changedOutside(before, after, [grown]), 0, reason: 'only the logo changes');
  });

  test('a logo edit far too long for the room: hidden under the block beside it, never drawn over it', () async {
    final (before, after, _) = await export('crowded', {'XSTEE.': 'XXXXXXSTEE.'});
    final model = words['XBL-LW02']!;
    final (mean, big) = diffIn(before, after, model.inflate(2), k);
    expect(big, 0, reason: 'the model number is untouched (mean |Δ| ${mean.toStringAsFixed(2)})');
    expect(changedOutside(before, after, [Rect.fromLTRB(9, words['X5TECH']!.top - 6, model.left - .5, words['X5TECH']!.bottom + 6)]), 0, reason: 'cut at the block, not run past it below');
  });

  test('"XBL-LW02" → "XBL-LW022" and "WIRELESSJSB" → "WWIRELESSJSB": copies; the misread words never retyped', () async {
    final (before, after, out) = await export('lines', {'XBL-LW02': 'XBL-LW022', 'WIRELESSJSB LAN CARD': 'WWIRELESSJSB LAN CARD'});
    final model = words['XBL-LW02']!;
    copiedGlyph(before, after, model, at: 8, src: 7, name: 'model');
    final small = words['WIRELESS']!.expandToInclude(words['CARD']!);
    copiedGlyph(before, after, small, at: 1, src: 0, name: 'small');
    final logo = words['X5TECH']!;
    final (mean, big) = diffIn(before, after, logo.inflate(3), k);
    expect(mean, lessThan(.5), reason: 'the logo untouched');
    expect(big, 0, reason: 'the logo untouched');
    final d = await PdfDocument.openFile(out);
    final text = await pageText(d.pages.first);
    await d.dispose();
    expect(text, contains('XBL-LW022'));
    expect(text, contains('WWIRELESSJSB'));
  });

  test('one line edited: every other line keeps its exact pixels', () async {
    final (before, after, _) = await export('one', {'XBL-LW02': 'XBL-LW022'});
    final model = words['XBL-LW02']!;
    expect(changedOutside(before, after, [Rect.fromLTRB(model.left - 6, model.top - 6, model.right + 14, model.bottom + 6)]), 0);
  });

  test('a letter the line does not show is typeset in place: the glyphs around it keep their pixels', () async {
    final (before, after, _) = await export('typeset', {'XBL-LW02': 'XBL-LWQ02'});
    final model = words['XBL-LW02']!;
    final rb = runsIn(before, model.inflate(2)), ra = runsIn(after, model.inflate(2).copyWith(right: model.right + 14));
    expect(ra.length, rb.length + 1);
    for (var i = 0; i < 6; i++) {
      expect(ra[i], rb[i], reason: 'glyph $i in place');
      expect(glyphDiff(before, rb[i], after, ra[i], model), lessThan(3), reason: 'glyph $i keeps its pixels');
    }
    for (var i = 6; i < 8; i++) {
      expect(glyphDiff(before, rb[i], after, ra[i + 1], model), lessThan(6), reason: 'glyph $i moved along, unchanged');
    }
  });
}

extension on Rect {
  Rect copyWith({double? right}) => Rect.fromLTRB(left, top, right ?? this.right, bottom);
}
