// Round 18, open item 2 (owner: packaging photographed at a slant): a line tilted 5–40° was handled as its nearest
// quarter turn — outlines off the slanted words, new letters level on slanted text. Fixture: round 17's packaging
// ("Aciclovir opalia" big upright + small italic, a small "Aciclovir" nested under it, "Dermic cream"), scanned soft,
// then the picture turned 8°, 20° and 35° on a page its size. Each edit is exported and reopened; the page is turned
// back upright and checked as rounds 17/18 check theirs: only the changed letters, on the line's band and baseline.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'ocr_edit_fixture.dart' show FakeOcrEngine;
import 'ocr_visual_edit_round16_test.dart' show renderPx, softScanOf;
import 'ocr_visual_edit_round17_test.dart' show packagingPdf;
import 'ocr_visual_edit_test.dart' show lum;

/// An engine reading the tilted fixture: the source's lines and words, their corners turned onto the page.
class _TiltedEngine implements OcrEngine {
  _TiltedEngine(this.lines, this.place, this.angle);
  final List<({String text, Rect box, List<Rect> words})> lines; // layout points
  final Offset Function(Offset) place; // layout points → page pixels (200 dpi)
  final double angle;
  int calls = 0;

  @override
  Future<OcrPage> recognize(String imagePath) async {
    calls++;
    List<Offset> corners(Rect r) => [for (final c in [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft]) place(c)];
    return OcrPage(
      [
        for (final l in lines)
          OcrLine(
            l.text,
            uprightBox(corners(l.box), 0),
            [for (final (i, t) in l.text.split(' ').indexed) OcrWord(t, uprightBox(corners(l.words[i]), 0), upright: uprightBox(corners(l.words[i]), angle))],
            confidence: .95,
            angle: angle,
            upright: uprightBox(corners(l.box), angle),
          ),
      ],
      engine: 'fake',
      language: 'en',
    );
  }
}

void main() {
  late Directory tmp;
  late img.Image scan; // the soft scan, upright
  final upright = <String, Rect>{}; // word boxes in the upright layout (view points)
  final cropDir = Platform.environment['OCR18_CROPS'];
  const k = 200 / 72, pw0 = 420.0, ph0 = 200.0;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('ocr18tilt');
    final src = await packagingPdf();
    final clean = await renderPx(src, (pw0 * k).round(), (ph0 * k).round());
    Rect inkBox(Rect around) {
      var l = 1e9, t = 1e9, r = -1.0, b = -1.0;
      for (var y = (around.top * k).floor(); y < (around.bottom * k).ceil(); y++) {
        for (var x = (around.left * k).floor(); x < (around.right * k).ceil(); x++) {
          if (lum(clean.getPixel(x, y)) > 150) continue;
          l = math.min(l, x.toDouble());
          t = math.min(t, y.toDouble());
          r = math.max(r, x + 1.0);
          b = math.max(b, y + 1.0);
        }
      }
      return Rect.fromLTRB(l / k, t / k, r / k, b / k);
    }

    upright['Aciclovir'] = inkBox(const Rect.fromLTRB(14, 28, 217, 66));
    upright['opalia'] = inkBox(const Rect.fromLTRB(231, 28, 333, 76));
    upright['small'] = inkBox(const Rect.fromLTRB(15, 79, 58, 90));
    upright['Dermic'] = inkBox(const Rect.fromLTRB(69, 140, 128, 162));
    upright['cream'] = inkBox(const Rect.fromLTRB(129, 140, 190, 162));
    final s = await softScanOf(src);
    scan = await renderPx(s.pdf, s.w, s.h);
  });

  /// The fixture turned [deg] degrees (clockwise): the scan's picture on a page its turned size, how a layout point
  /// lands on that page (points), and back.
  Future<({Uint8List pdf, int w, int h, Offset Function(Offset) place, Offset Function(Offset) unplace})> tilted(double deg) async {
    final a = deg * math.pi / 180, c = math.cos(a), s = math.sin(a);
    final sw = scan.width, sh = scan.height;
    final w = (sw * c.abs() + sh * s.abs()).ceil(), h = (sw * s.abs() + sh * c.abs()).ceil();
    final cs = Offset(pw0 / 2, ph0 / 2), cd = Offset(w / k / 2, h / k / 2);
    Offset place(Offset p) {
      final d = p - cs;
      return Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c) + cd;
    }

    Offset unplace(Offset q) {
      final d = q - cd;
      return Offset(d.dx * c + d.dy * s, -d.dx * s + d.dy * c) + cs;
    }

    final paper = scan.getPixel(4, 4);
    final out = img.Image(width: w, height: h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = unplace(Offset((x + .5) / k, (y + .5) / k));
        final fx = p.dx * sw / pw0 - .5, fy = p.dy * sh / ph0 - .5;
        out.setPixel(x, y, fx < 0 || fy < 0 || fx > sw - 1 || fy > sh - 1 ? paper : scan.getPixelInterpolate(fx, fy));
      }
    }
    final png = img.encodePng(out);
    final doc = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat(w / k, h / k), margin: pw.EdgeInsets.zero, build: (_) => pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.fill)));
    return (pdf: await doc.save(), w: w, h: h, place: place, unplace: unplace);
  }

  _TiltedEngine engine(double deg, Offset Function(Offset) place) {
    final a = upright['Aciclovir']!, o = upright['opalia']!, sm = upright['small']!, d = upright['Dermic']!, cr = upright['cream']!;
    final big = Rect.fromLTRB(a.left - 2, a.top - 2, o.right + 2, sm.bottom + 1);
    final dc = d.expandToInclude(cr).inflate(1);
    return _TiltedEngine(
      [
        (text: 'Aciclovir opalia', box: big, words: [Rect.fromLTRB(a.left - 1, big.top, a.right + 1, big.bottom), Rect.fromLTRB(o.left - 1, big.top, o.right + 1, big.bottom)]),
        (text: 'Aciclovir', box: sm.inflate(1), words: [sm.inflate(1)]),
        (text: 'Dermic cream', box: dc, words: [Rect.fromLTRB(d.left - .5, dc.top, d.right + .5, dc.bottom), Rect.fromLTRB(cr.left - .5, dc.top, cr.right + .5, dc.bottom)]),
      ],
      (p) => place(p) * k,
      deg,
    );
  }

  // [im] (a page rendering at k) turned back into the upright layout, at k.
  img.Image back(img.Image im, Offset Function(Offset) place) {
    final out = img.Image(width: (pw0 * k).round(), height: (ph0 * k).round());
    for (var y = 0; y < out.height; y++) {
      for (var x = 0; x < out.width; x++) {
        final q = place(Offset((x + .5) / k, (y + .5) / k)) * k;
        out.setPixel(x, y, im.getPixelInterpolate((q.dx - .5).clamp(0, im.width - 1), (q.dy - .5).clamp(0, im.height - 1)));
      }
    }
    return out;
  }

  for (final deg in [8.0, 20.0, 35.0]) {
    group('tilted $deg°', () {
      late ({Uint8List pdf, int w, int h, Offset Function(Offset) place, Offset Function(Offset) unplace}) f;
      setUpAll(() async => f = await tilted(deg));

      Future<(String, RecognizedPage)> read(String name) async {
        final path = '${tmp.path}/${deg.round()}_$name.pdf';
        File(path).writeAsBytesSync(f.pdf);
        final e = engine(deg, f.place);
        final page = (await recognizeForEdit(path, const [0], service: OcrService(latin: e, arabic: e), language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), dpi: 200))[0]!;
        return (path, page);
      }

      test('read in its upright frame: angle, words, sizes, the italic word', () async {
        final (_, page) = await read('style');
        final l = page.lines.firstWhere((l) => l.text == 'Aciclovir opalia');
        // ignore: avoid_print
        print('OCR18TILT $deg angle ${l.angle} size ${l.size.toStringAsFixed(1)} words ${[for (final w in l.words) '${w.text} ${w.size.toStringAsFixed(1)} italic ${w.italic}']}');
        expect(l.angle, closeTo(deg, .01));
        expect(l.words.map((w) => w.text), ['Aciclovir', 'opalia']);
        expect(l.words[0].size, closeTo(48, 7));
        expect(l.words[1].italic, isTrue);
        expect(l.words[1].size, lessThan(l.words[0].size * .85));
        // Its upright box is the layout box turned, so the outline runs along the words.
        final o = upright['opalia']!, u = l.words[1].upright!;
        expect((unuprightPoint(u.center, deg) - f.place(Offset(o.center.dx, (upright['Aciclovir']!.top - 2 + upright['small']!.bottom + 1) / 2))).distance, lessThan(1.5));
        expect(u.width, closeTo(o.width + 2, 1.5));
        expect(l.covers(f.place(upright['Aciclovir']!.center)), isTrue);
        expect(l.covers(f.place(upright['Dermic']!.center)), isFalse, reason: 'its box is along the line, not the view box around it');
      });

      for (final (name, text) in [('append', 'Aciclovir opaliaa'), ('replace', 'Aciclovir opalio')]) {
        test('"$text": new letters along the line on its band and baseline; nothing else changes; reopens tilted', () async {
          final (path, page) = await read(name);
          final l = page.lines.firstWhere((l) => l.text == 'Aciclovir opalia');
          final e = TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text);
          final out = '${tmp.path}/${deg.round()}_${name}_out.pdf';
          File(out).writeAsBytesSync(await applyEdits(path, [e], ocrLayer: {0: page.lines.where((x) => !identical(x, l)).toList()}));
          final before = await renderPx(f.pdf, f.w, f.h), after = await renderPx(File(out).readAsBytesSync(), f.w, f.h);
          final o = upright['opalia']!;
          final allowed = name == 'append' ? Rect.fromLTRB(o.right - 2, o.top - 4, o.right + 34 * .9, o.bottom + 4) : o.inflate(6);
          // Page pixels outside the changed words: identical (the patch is the scan's own pixels there).
          var moved = 0, differ = 0;
          for (var y = 0; y < f.h; y++) {
            for (var x = 0; x < f.w; x++) {
              if (allowed.contains(f.unplace(Offset((x + .5) / k, (y + .5) / k)))) continue;
              final d = (lum(before.getPixel(x, y)) - lum(after.getPixel(x, y))).abs();
              if (d > 0) differ++;
              if (d > 24) moved++;
            }
          }
          // ignore: avoid_print
          print('OCR18TILT $deg $name outside: $differ px differ, $moved by > 24');
          expect(moved, 0, reason: 'only the changed letters');
          expect(differ, lessThan(20), reason: 'every other pixel as scanned');
          // Turned back upright: the new ink is upright in the line, as tall as the scanned x-height, on its baseline.
          final ub = back(before, f.place), ua = back(after, f.place);
          if (cropDir != null) {
            Directory(cropDir).createSync(recursive: true);
            File('$cropDir/tilt_${deg.round()}_${name}_page.png').writeAsBytesSync(img.encodePng(after));
            File('$cropDir/tilt_${deg.round()}_${name}_upright.png').writeAsBytesSync(img.encodePng(ua));
          }
          (int, int) rows(img.Image im, Rect r) {
            var top = 1 << 30, bottom = -1;
            for (var y = (r.top * k).floor(); y < (r.bottom * k).ceil(); y++) {
              var n = 0;
              for (var x = (r.left * k).floor(); x < (r.right * k).ceil(); x++) {
                if (lum(im.getPixel(x, y)) < 110) n++;
              }
              if (n >= 4) {
                top = math.min(top, y);
                bottom = math.max(bottom, y);
              }
            }
            return (top, bottom);
          }

          final was = rows(ub, Rect.fromLTRB(o.right - 34 * .22, o.top, o.right, o.bottom));
          final now = name == 'append' ? rows(ua, Rect.fromLTRB(o.right + 1, o.top, allowed.right, o.bottom)) : rows(ua, Rect.fromLTRB(o.right - 34 * .3, o.top, o.right + 4, o.bottom));
          // ignore: avoid_print
          print('OCR18TILT $deg $name band was $was now $now');
          expect((now.$1 - was.$1).abs(), lessThanOrEqualTo(3), reason: 'x-height ($was vs $now): the letters stand upright in the line');
          expect((now.$2 - was.$2).abs(), lessThanOrEqualTo(3), reason: 'baseline ($was vs $now)');
          // The added "a" is the scanned last "a" again in the line's frame: same slant, same shape. Control: that "a"
          // turned by the tilt — how letters set level on the page would stand in the line's frame — matches less.
          if (name == 'append') {
            Set<(int, int)> glyph(img.Image im, bool last) {
              final x0 = ((o.right - 30) * k).floor(), x1 = (allowed.right * k).ceil(), y0 = (o.top * k).floor(), y1 = (o.bottom * k).ceil();
              final seen = <(int, int)>{};
              Set<(int, int)>? best;
              for (var y = y0; y < y1; y++) {
                for (var x = x0; x < x1; x++) {
                  if (seen.contains((x, y)) || lum(im.getPixel(x, y)) >= 110) continue;
                  final c = <(int, int)>{}, todo = [(x, y)];
                  seen.add((x, y));
                  while (todo.isNotEmpty) {
                    final (px, py) = todo.removeLast();
                    c.add((px, py));
                    for (var dy = -1; dy <= 1; dy++) {
                      for (var dx = -1; dx <= 1; dx++) {
                        final q = (px + dx, py + dy);
                        if (q.$1 < x0 || q.$1 >= x1 || q.$2 < y0 || q.$2 >= y1 || seen.contains(q) || lum(im.getPixel(q.$1, q.$2)) >= 110) continue;
                        seen.add(q);
                        todo.add(q);
                      }
                    }
                  }
                  if (c.length < 40) continue;
                  final l = c.map((p) => p.$1).reduce(math.min), r = c.map((p) => p.$1).reduce(math.max);
                  final ok = last ? r <= o.right * k + 2 : l >= o.right * k - 8; // round 21: the new "a" is a copy, a glyph gap after the old one
                  if (!ok || best != null && (last ? r <= best.map((p) => p.$1).reduce(math.max) : l >= best.map((p) => p.$1).reduce(math.min))) continue;
                  best = c;
                }
              }
              return best ?? {};
            }

            double iou(Set<(int, int)> a, Set<(int, int)> b) {
              if (a.isEmpty || b.isEmpty) return 0;
              (double, double) mid(Set<(int, int)> s) => (s.map((p) => p.$1).reduce((u, v) => u + v) / s.length, s.map((p) => p.$2).reduce((u, v) => u + v) / s.length);
              final (ax, ay) = mid(a);
              final (bx, by) = mid(b);
              var best = 0.0;
              for (var dy = -2; dy <= 2; dy++) {
                for (var dx = -2; dx <= 2; dx++) {
                  final m = {for (final p in b) ((p.$1 - bx + ax).round() + dx, (p.$2 - by + ay).round() + dy)};
                  final inter = a.where(m.contains).length;
                  best = math.max(best, inter / (a.length + m.length - inter));
                }
              }
              return best;
            }

            final scanned = glyph(ub, true), drawn = glyph(ua, false);
            final t = -deg * math.pi / 180;
            final (cx, cy) = (scanned.map((p) => p.$1).reduce((u, v) => u + v) / scanned.length, scanned.map((p) => p.$2).reduce((u, v) => u + v) / scanned.length);
            final level = {for (final (x, y) in scanned) ((cx + (x - cx) * math.cos(t) - (y - cy) * math.sin(t)).round(), (cy + (x - cx) * math.sin(t) + (y - cy) * math.cos(t)).round())};
            final same = iou(scanned, drawn), control = iou(scanned, level);
            // ignore: avoid_print
            print('OCR18TILT $deg glyph px scanned ${scanned.length} drawn ${drawn.length}: IoU $same, level control $control');
            expect(same, greaterThan(.6), reason: 'the new "a" has the slant and shape of the scanned one');
            expect(same, greaterThan(control), reason: 'closer to the scanned "a" than letters set level on the page');
          }
          // Search layer, and the saved PDF reopens with its lines tilted again — no OCR call.
          final texts = await pdfiumRead(out, (e) => e.withPage(0, (p) => [for (final t in p.textObjects()) t.text]));
          expect(texts.join(' '), contains(text.split(' ').last), reason: 'search layer');
          final counting = FakeOcrEngine(const [], dpi: 200);
          final reopened = await restoreRecognized(out, 0, service: OcrService(latin: counting, arabic: counting), cache: EditableOcrCache(), workDir: tmp, fallback: OcrLanguage.en);
          expect(counting.calls, 0);
          final r = reopened!.lines.firstWhere((x) => x.text == text, orElse: () => throw StateError('${reopened.lines.map((x) => '${x.text}/${x.angle}')}'));
          expect(r.angle, closeTo(deg, .2), reason: 'outlines along the slanted line');
          expect(r.words.map((w) => w.text), text.split(' '), reason: 'the edited line keeps its words');
          expect(r.words[0].upright!.left, closeTo(l.words[0].upright!.left, 2));
          final dc = reopened.lines.firstWhere((x) => x.text == 'Dermic cream');
          expect(dc.angle, closeTo(deg, .2));
          expect(dc.covers(f.place(upright['Dermic']!.center)), isTrue);
        });
      }
    });
  }

  test('Searchable PDF of a tilted page: the layer runs along the lines and reads back tilted, without OCR', () async {
    final f = await tilted(20);
    final path = '${tmp.path}/layer.pdf';
    File(path).writeAsBytesSync(f.pdf);
    final out = '${tmp.path}/layer_out.pdf';
    File(out).writeAsBytesSync(await applyTextLayer(path, [PageOcr(0, await engine(20, f.place).recognize(''), 72 / 200)]));
    final counting = FakeOcrEngine(const [], dpi: 200);
    final back = await restoreRecognized(out, 0, service: OcrService(latin: counting, arabic: counting), cache: EditableOcrCache(), workDir: tmp, fallback: OcrLanguage.en);
    expect(counting.calls, 0);
    final l = back!.lines.firstWhere((l) => l.text == 'Aciclovir opalia', orElse: () => throw StateError('${back.lines.map((l) => '${l.text}/${l.angle}')}'));
    expect(l.angle, closeTo(20, .2));
    expect(l.words.map((w) => w.text), ['Aciclovir', 'opalia']);
    expect(l.words[1].italic, isTrue, reason: 'style read in the upright frame');
  });
}
