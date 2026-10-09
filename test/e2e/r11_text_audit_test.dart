// ignore_for_file: avoid_print, prefer_is_empty
// Round 11 audit (owner P0 item 1): what Edit Text does to a real Word-made PDF, measured on the exported file.
// Exploratory: prints, no hard assertions. Kept as the measurement harness behind docs/round11/progress_text.md.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import 'e2e_helpers.dart';

String hex(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

String describe(TextObj o) {
  final s = o.style.source!;
  return '#${o.index} "${o.text.length > 28 ? '${o.text.substring(0, 28)}…' : o.text}" ${s.baseFont}${s.subset ? ' (subset)' : ''} emb=${s.embedded} data=${s.fontDataLength} fsType=${s.fsType} '
      'fam=${s.family} cls=${s.genericClass} w=${s.weight} b=${s.bold} i=${s.italic} size=${s.size.toStringAsFixed(2)} eff=${s.effectiveSize.toStringAsFixed(2)} '
      'fill=${hex(s.fillArgb)} a=${(s.fillArgb >>> 24)} mode=${s.renderMode} m=[${s.a.toStringAsFixed(3)} ${s.b.toStringAsFixed(3)} ${s.c.toStringAsFixed(3)} ${s.d.toStringAsFixed(3)} ${s.e.toStringAsFixed(2)} ${s.f.toStringAsFixed(2)}] '
      'base=(${s.baselineX.toStringAsFixed(2)},${s.baselineY.toStringAsFixed(2)}) tc=${s.charSpacing.toStringAsFixed(3)} tw=${s.wordSpacing.toStringAsFixed(3)} known=${s.spacingKnown} tz=${s.horizontalScaling.toStringAsFixed(3)}';
}

Future<void> crop(String name, List<int> pdf, Rect box, {double dpi = 300}) async {
  final im = await render(pdf, dpi: dpi);
  final k = dpi / 72;
  final r = box.inflate(6);
  final x0 = math.max(0, (r.left * k).floor()), y0 = math.max(0, (r.top * k).floor());
  final x1 = math.min(im.width, (r.right * k).ceil()), y1 = math.min(im.height, (r.bottom * k).ceil());
  final out = img.Image(width: x1 - x0, height: y1 - y0);
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final o = (y * im.width + x) * 4;
      out.setPixelRgb(x - x0, y - y0, im.bgra[o + 2], im.bgra[o + 1], im.bgra[o]);
    }
  }
  final f = File('${e2eDir.path}/$name.png')..writeAsBytesSync(img.encodePng(out));
  print('crop ${f.path}');
}

/// Max pixel difference share between two renders outside [exclude] (view points).
Future<double> diffOutside(List<int> a, List<int> b, Rect exclude, {double dpi = 150}) async {
  final ra = await render(a, dpi: dpi), rb = await render(b, dpi: dpi);
  if (ra.width != rb.width || ra.height != rb.height) return 1;
  final k = dpi / 72;
  final ex = exclude.inflate(2);
  var diff = 0, all = 0;
  for (var y = 0; y < ra.height; y++) {
    for (var x = 0; x < ra.width; x++) {
      if (ex.contains(Offset(x / k, y / k))) continue;
      final o = (y * ra.width + x) * 4;
      all++;
      if ((ra.bgra[o] - rb.bgra[o]).abs() + (ra.bgra[o + 1] - rb.bgra[o + 1]).abs() + (ra.bgra[o + 2] - rb.bgra[o + 2]).abs() > 48) diff++;
    }
  }
  return all == 0 ? 0 : diff / all;
}

void main() {
  setUpAll(() => initEngines('r11_audit'));
  tearDownAll(disposeEngines);

  for (final fixture in ['docx_text_styles', 'xlsx_invoice', 'docx_columns', 'pptx_agenda']) {
    test('audit $fixture', () async {
      final src = 'test_assets/conversion/$fixture.ref.pdf';
      final bytes = File(src).readAsBytesSync();
      final objs = await readTextObjects(src, 0);
      print('== $fixture: ${objs.length} text objects on page 1');
      for (final o in objs.take(40)) {
        print('  ${describe(o)}');
      }
      final units = editableTextUnits(objs, pageWidth: 595.28);
      print('-- ${units.length} editable units: ${units.take(40).map((u) => '"${u.text}"${u.members.isEmpty ? '' : '+${u.members.length}'}').join(' | ')}');
      // Edit the longest unit: one word changed to letters unlikely to be in a subset (Q, Z, X, q, z).
      final target = units.where((u) => u.text.trim().length > 6 && u.style.source!.renderMode != 3).reduce((a, b) => a.text.length >= b.text.length ? a : b);
      final words = target.text.trim().split(' ');
      final inside = [...words]..[0] = words.length > 1 ? words[1] : words[0]; // words already on the page: covered by the subset
      final outside = [...words]..[0] = 'Zqx${words[0]}';
      for (final (tag, newWords) in [('inside', inside), ('outside', outside)]) {
        final newText = newWords.join(' ');
        final m = await measureText(src, 0, target.index, newText, members: target.members);
        print('-- $tag: "${target.text}" -> "$newText": resolution ${m.resolution} fits=${m.fits} width=${m.width.toStringAsFixed(2)} box=${target.viewRect}');
        final out = await applyEdits(src, [
          TextObjectEdit(page: 0, index: target.index, members: target.members, original: target.viewRect, originalText: target.text, style: target.style, text: newText, fit: TextFit.expand),
        ]);
        final path = save('${fixture}_$tag.pdf', out);
        final after = await readTextObjects(path, 0);
        final edited = after.where((o) => o.text.contains(newWords.last) && (o.viewRect.center.dy - target.viewRect.center.dy).abs() < target.viewRect.height).toList();
        print('   before: ${describe(objs.firstWhere((o) => o.index == target.index))}');
        for (final e in edited) {
          print('   after : ${describe(e)}');
        }
        // Untouched neighbours: same text → baseline drift (content regeneration side effects).
        var maxDx = 0.0, maxDy = 0.0;
        String? worst;
        final byText = <String, List<TextObj>>{};
        for (final o in after) {
          (byText[o.text] ??= []).add(o);
        }
        for (final o in objs) {
          if (o.index == target.index || target.members.contains(o.index)) continue;
          final cands = byText[o.text];
          if (cands == null) continue;
          final n = cands.reduce((a, b) => (a.viewRect.center - o.viewRect.center).distance <= (b.viewRect.center - o.viewRect.center).distance ? a : b);
          final dx = (n.style.source!.baselineX - o.style.source!.baselineX).abs(), dy = (n.style.source!.baselineY - o.style.source!.baselineY).abs();
          if (dx > maxDx || dy > maxDy) worst = '"${o.text}" dx=${dx.toStringAsFixed(3)} dy=${dy.toStringAsFixed(3)} (w ${o.viewRect.width.toStringAsFixed(2)} -> ${n.viewRect.width.toStringAsFixed(2)})';
          maxDx = math.max(maxDx, dx);
          maxDy = math.max(maxDy, dy);
        }
        print('   untouched objects: ${objs.length - 1} before, ${after.length} after; max baseline drift dx=${maxDx.toStringAsFixed(3)} dy=${maxDy.toStringAsFixed(3)} worst $worst');
        final widthDrift = [
          for (final o in objs)
            if (o.index != target.index && byText[o.text] != null) (byText[o.text]!.first.viewRect.width - o.viewRect.width).abs(),
        ];
        print('   untouched width drift max ${widthDrift.isEmpty ? 0 : widthDrift.reduce(math.max).toStringAsFixed(3)} pt');
        final text = (await texts(out))[0];
        print('   extraction: new once=${RegExp(RegExp.escape(newWords.last)).allMatches(text).length >= 1} old-first-word "${words[0]}" count before=${RegExp(RegExp.escape(words[0])).allMatches((await texts(bytes))[0]).length} after=${RegExp(RegExp.escape(words[0])).allMatches(text).length}');
        print('   render diff outside the box: ${(100 * await diffOutside(bytes, out, target.viewRect)).toStringAsFixed(3)} % of pixels');
        await crop('${fixture}_${tag}_before', bytes, target.viewRect);
        await crop('${fixture}_${tag}_after', out, target.viewRect);
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  test('what FPDFPage_GenerateContent keeps: Tc / Tw / TJ kerning / Tz of untouched objects', () async {
    // A hand-written page: Helvetica, one object with Tc+Tw, one with a TJ array with big kerning, one with Tz.
    final content = 'BT /F1 12 Tf 1 0 0 1 72 700 Tm 2 Tc 5 Tw (Spaced words here) Tj ET\n'
        'BT /F1 12 Tf 1 0 0 1 72 660 Tm [(K) -400 (E) 300 (R) -800 (N)] TJ ET\n'
        'BT /F1 12 Tf 1 0 0 1 72 620 Tm 70 Tz (Condensed) Tj ET\n'
        'BT /F1 12 Tf 1 0 0 1 72 580 Tm (Plain line) Tj ET\n';
    final pdf = rawPdf(content);
    final src = save('gen_before.pdf', pdf);
    final before = await pdfiumRead(src, (e) => e.withPage(0, (p) => p.textRuns()));
    // A trivial edit elsewhere makes the stream dirty and regenerates it.
    final out = await pdfiumEdit(src, (e) => e.withPage(0, (p) => p.addRect(const Rect.fromLTWH(400, 100, 10, 10), 0xFF000000)));
    final after = await pdfiumRead(save('gen_after.pdf', out), (e) => e.withPage(0, (p) => p.textRuns()));
    print('  before: ${before.map((r) => '"${r.text}" ${r.bounds.left.toStringAsFixed(2)}..${r.bounds.right.toStringAsFixed(2)} y${r.bounds.top.toStringAsFixed(1)}').join(' | ')}');
    print('  after : ${after.map((r) => '"${r.text}" ${r.bounds.left.toStringAsFixed(2)}..${r.bounds.right.toStringAsFixed(2)} y${r.bounds.top.toStringAsFixed(1)}').join(' | ')}');
    final streams = allStreams(out);
    final i = streams.indexOf('BT');
    print('  regenerated stream: ${streams.substring(i, math.min(streams.length, i + 700)).replaceAll('\n', ' ⏎ ')}');
  });
}

/// Minimal uncompressed PDF with one A4 page, Helvetica as /F1 and [content].
Uint8List rawPdf(String content) {
  final objs = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595.28 841.89] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>',
    '<< /Length ${content.length} >>\nstream\n$content\nendstream',
  ];
  final b = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (final (i, o) in objs.indexed) {
    offsets.add(b.length);
    b.write('${i + 1} 0 obj\n$o\nendobj\n');
  }
  final xref = b.length;
  b.write('xref\n0 ${objs.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    b.write('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  b.write('trailer\n<< /Size ${objs.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
  return Uint8List.fromList(latin1.encode(b.toString()));
}
