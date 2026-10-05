// 1. Renders the page content textures (test/fixtures/scanner/content_*.png) once, with the Flutter engine
//    (shaped Arabic in Noto Naskh, Inter paragraphs) — the benchmark itself is pure Dart and only reads them.
//    Re-render with PDFNOVA_CONTENT_REGEN=1.
// 2. With PDFNOVA_SCENES_OUT=<dir>: writes every benchmark scene as <name>.jpg + <name>.json (truth) and a
//    1536 × 2048 <name>_poster.png for the Android emulator's virtual-scene camera (-virtualscene-poster).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/scan_processing.dart';

import '../widget/screen_harness.dart';
import 'scanner_scenes.dart';

const _cw = 1000, _ch = 1414; // A4 proportions

const _latin = [
  'Minutes of the quarterly planning meeting held on the fourteenth of March in the main conference room.',
  'Attendance was complete. The agenda covered the renewal of the maintenance contract, the migration of the archive to the new storage system, and the budget for the second half of the year.',
  'The committee agreed that the archive migration should start in May and finish before the summer break. Each department will name one person responsible for checking its own records after the move.',
  'Budget requests must reach the finance office by the end of April. Late requests will be considered only in the autumn round. The next meeting is scheduled for the first week of June.',
];

const _arabic = [
  'محضر اجتماع لجنة التخطيط الفصلي المنعقد يوم الرابع عشر من شهر مارس في قاعة الاجتماعات الرئيسية.',
  'كان الحضور كاملاً. تناول جدول الأعمال تجديد عقد الصيانة، ونقل الأرشيف إلى نظام التخزين الجديد، وميزانية النصف الثاني من السنة.',
  'اتفقت اللجنة على أن يبدأ نقل الأرشيف في شهر مايو وينتهي قبل العطلة الصيفية. تعين كل إدارة شخصاً مسؤولاً عن مراجعة سجلاتها بعد النقل.',
  'يجب أن تصل طلبات الميزانية إلى مكتب المالية قبل نهاية شهر أبريل. الاجتماع القادم مقرر في الأسبوع الأول من شهر يونيو.',
];

void _text(
  Canvas c,
  String s,
  double x,
  double y, {
  double size = 26,
  FontWeight weight = FontWeight.w400,
  Color color = const Color(0xFF1A1A1A),
  double maxWidth = 860,
  String family = 'Inter',
  TextDirection dir = TextDirection.ltr,
  TextAlign align = TextAlign.left,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(fontFamily: family, fontSize: size, fontWeight: weight, color: color, height: 1.35),
    ),
    textDirection: dir,
    textAlign: align,
  )..layout(maxWidth: maxWidth);
  tp.paint(c, Offset(x, y));
}

void _rule(Canvas c, double x0, double x1, double y, {double width = 2.5, Color color = const Color(0xFF333333)}) => c.drawLine(
  Offset(x0, y),
  Offset(x1, y),
  Paint()
    ..color = color
    ..strokeWidth = width,
);

/// Handwriting: chained cubic Béziers 2–3 px wide with pressure variation (thinner on fast strokes).
void _handwriting(Canvas c, math.Random rnd) {
  final ink = Paint()
    ..color = const Color(0xFF1C2238)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  for (var row = 0; row < 16; row++) {
    final baseY = 170.0 + row * 72;
    _rule(c, 70, 930, baseY + 8, width: 1, color: const Color(0xFFC8C8D0));
    var x = 80.0 + rnd.nextInt(40);
    while (x < 880) {
      final letters = 2 + rnd.nextInt(5);
      final path = Path()..moveTo(x, baseY);
      var cx = x, cy = baseY;
      for (var i = 0; i < letters; i++) {
        final nx = cx + 14 + rnd.nextDouble() * 14, ny = baseY + (rnd.nextDouble() - .5) * 10;
        path.cubicTo(cx + 4 + rnd.nextDouble() * 10, cy - 10 - rnd.nextDouble() * 22, nx - 10 + rnd.nextDouble() * 8, ny + 6 + rnd.nextDouble() * 18, nx, ny);
        cx = nx;
        cy = ny;
      }
      for (final m in path.computeMetrics()) {
        const step = 6.0;
        for (var d = 0.0; d < m.length; d += step) {
          final seg = m.extractPath(d, math.min(m.length, d + step + 1));
          c.drawPath(seg, ink..strokeWidth = 2 + .8 * (1 + math.sin(d / 9 + row)) / 2 + .2 * rnd.nextDouble());
        }
      }
      x = cx + 18 + rnd.nextInt(16);
    }
  }
  _text(c, 'Notes — do not forget!', 70, 90, size: 30, weight: FontWeight.w600, color: const Color(0xFF1C2238));
}

void _coloured(Canvas c, math.Random rnd) {
  c.drawRect(const Rect.fromLTWH(0, 0, _cw * 1.0, 150), Paint()..color = const Color(0xFF0C4A9E));
  _text(c, 'Northwind Logistics', 70, 40, size: 46, weight: FontWeight.w700, color: Colors.white);
  _text(c, 'Delivery note  ·  No. 2041-388', 70, 100, size: 24, color: const Color(0xFFD6E4F7));
  // A small photo block: sky gradient, a dark hill and a sun.
  c.drawRect(const Rect.fromLTWH(640, 200, 290, 200), Paint()..shader = ui.Gradient.linear(const Offset(0, 200), const Offset(0, 400), [const Color(0xFF4A8FD9), const Color(0xFFBFD8F2)]));
  c.drawCircle(const Offset(860, 250), 24, Paint()..color = const Color(0xFFFFE07A));
  c.drawPath(
    Path()
      ..moveTo(640, 400)
      ..quadraticBezierTo(760, 290, 930, 380)
      ..lineTo(930, 400)
      ..close(),
    Paint()..color = const Color(0xFF2E6B3A),
  );
  c.drawRect(
    const Rect.fromLTWH(640, 200, 290, 200),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF333333),
  );
  var y = 210.0;
  for (final line in _latin) {
    _text(c, line, 70, y, size: 23, maxWidth: 540);
    y += 170;
  }
  // Yellow highlighter over one line, text drawn again on top.
  c.drawRect(const Rect.fromLTWH(64, 902, 560, 36), Paint()..color = const Color(0xFFFFEB7A));
  _text(c, 'Payment due within 30 days of delivery.', 70, 900, size: 24, weight: FontWeight.w600);
  // Red stamp: ring + rotated text.
  c.save();
  c.translate(760, 1150);
  c.rotate(-.25);
  final red = Paint()
    ..color = const Color(0xFFC62828)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  c.drawCircle(Offset.zero, 110, red);
  c.drawCircle(Offset.zero, 96, red..strokeWidth = 2);
  _text(c, 'RECEIVED', -92, -22, size: 36, weight: FontWeight.w700, color: const Color(0xFFC62828), maxWidth: 200, align: TextAlign.center);
  _text(c, '14 MAR', -60, 20, size: 24, weight: FontWeight.w600, color: const Color(0xFFC62828), maxWidth: 120, align: TextAlign.center);
  c.restore();
  // A green logo mark and a signature-like scribble.
  c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(70, 1240, 60, 60), const Radius.circular(12)), Paint()..color = const Color(0xFF2E7D32));
  final p = Path()..moveTo(160, 1290);
  for (var i = 0; i < 6; i++) {
    p.cubicTo(180 + i * 40 + rnd.nextDouble() * 10, 1250 + rnd.nextDouble() * 20, 200 + i * 40, 1320 - rnd.nextDouble() * 20, 220 + i * 40, 1290);
  }
  c.drawPath(
    p,
    Paint()
      ..color = const Color(0xFF1A237E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5,
  );
}

void _form(Canvas c) {
  _text(c, 'Application form', 70, 70, size: 42, weight: FontWeight.w700);
  _rule(c, 70, 930, 130, width: 3);
  const labels = ['Family name', 'Given names', 'Date of birth', 'Place of birth', 'Address', 'Postal code / City', 'Telephone', 'E-mail', 'Occupation', 'Employer'];
  for (var i = 0; i < labels.length; i++) {
    final y = 190.0 + i * 64;
    _text(c, labels[i], 70, y, size: 22);
    _rule(c, 330, 930, y + 32);
  }
  _text(c, 'Documents enclosed (tick all that apply):', 70, 850, size: 24, weight: FontWeight.w600);
  const boxes = ['Identity card', 'Birth certificate', 'Proof of address', 'Two photographs', 'Previous permit', 'Fee receipt'];
  for (var i = 0; i < boxes.length; i++) {
    final x = 70.0 + (i % 2) * 430, y = 910.0 + (i ~/ 2) * 56;
    c.drawRect(
      Rect.fromLTWH(x, y, 28, 28),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xFF222222),
    );
    if (i.isEven) {
      c.drawLine(
        Offset(x + 5, y + 14),
        Offset(x + 12, y + 23),
        Paint()
          ..strokeWidth = 3
          ..color = const Color(0xFF222222),
      );
      c.drawLine(
        Offset(x + 12, y + 23),
        Offset(x + 25, y + 4),
        Paint()
          ..strokeWidth = 3
          ..color = const Color(0xFF222222),
      );
    }
    _text(c, boxes[i], x + 44, y - 2, size: 22);
  }
  _rule(c, 70, 930, 1120, width: 1.5);
  _text(c, 'Signature of the applicant', 70, 1240, size: 20, color: const Color(0xFF555555));
  _rule(c, 70, 450, 1230);
  _text(c, 'Date', 560, 1240, size: 20, color: const Color(0xFF555555));
  _rule(c, 560, 930, 1230);
}

void _paint(String name, Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 0, _cw * 1.0, _ch * 1.0), Paint()..color = Colors.white);
  final rnd = math.Random(42);
  switch (name) {
    case 'latin':
      _text(c, 'Planning committee', 70, 80, size: 44, weight: FontWeight.w700);
      _text(c, 'Minutes · 14 March', 70, 145, size: 24, color: const Color(0xFF555555));
      _rule(c, 70, 930, 195);
      var y = 230.0;
      for (final p in _latin) {
        _text(c, p, 70, y);
        y += 200;
      }
      _text(c, 'Page 1 of 3', 70, 1330, size: 18, color: const Color(0xFF777777));
    case 'arabic':
      _text(c, 'لجنة التخطيط', 70, 70, size: 48, weight: FontWeight.w700, family: 'Noto Naskh Arabic', dir: TextDirection.rtl, align: TextAlign.right);
      _rule(c, 70, 930, 190);
      var y = 220.0;
      for (final p in _arabic) {
        _text(c, p, 70, y, size: 30, family: 'Noto Naskh Arabic', dir: TextDirection.rtl, align: TextAlign.right);
        y += 230;
      }
      _text(c, 'صفحة ١ من ٣', 70, 1320, size: 20, family: 'Noto Naskh Arabic', dir: TextDirection.rtl, align: TextAlign.right, color: const Color(0xFF777777));
    case 'handwriting':
      _handwriting(c, rnd);
    case 'coloured':
      _coloured(c, rnd);
    case 'form':
      _form(c);
  }
}

const contentNames = ['latin', 'arabic', 'handwriting', 'coloured', 'form'];

void main() {
  testWidgets('content textures exist (rendered once with the real fonts)', (t) async {
    final regen = Platform.environment['PDFNOVA_CONTENT_REGEN'] == '1';
    Directory(scannerFixtures).createSync(recursive: true);
    await loadRealFonts();
    await t.runAsync(() async {
      for (final name in contentNames) {
        final f = File('$scannerFixtures/content_$name.png');
        if (f.existsSync() && !regen) continue;
        final rec = ui.PictureRecorder();
        _paint(name, Canvas(rec));
        final im = await rec.endRecording().toImage(_cw, _ch);
        final png = (await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
        // Re-encode through package:image: a plain 8-bit RGB PNG, no engine-specific chunks.
        f.writeAsBytesSync(img.encodePng(img.decodePng(png)!.convert(numChannels: 3)));
        // ignore: avoid_print
        print('rendered ${f.path}');
      }
    });
    for (final name in contentNames) {
      final im = loadContent(name);
      var ink = 0;
      for (var y = 0; y < im.height; y += 4) {
        for (var x = 0; x < im.width; x += 4) {
          if (im.getPixel(x, y).luminance < 128) ink++;
        }
      }
      expect(ink, greaterThan(400), reason: 'content_$name.png has text/strokes (sampled ink pixels: $ink)');
    }
  });

  test('export scenes + posters to \$PDFNOVA_SCENES_OUT', () {
    final out = Platform.environment['PDFNOVA_SCENES_OUT'];
    if (out == null || out.isEmpty) return;
    final dir = Directory(out)..createSync(recursive: true);
    void poster(String name, img.Image im) {
      final p = im.width <= im.height
          ? img.copyResize(im, width: 1536, height: 2048, interpolation: img.Interpolation.cubic)
          : img.copyResize(im, width: 2048, height: 1536, interpolation: img.Interpolation.cubic);
      File('${dir.path}/${name}_poster.png').writeAsBytesSync(img.encodePng(p));
    }

    for (final spec in benchmarkScenes) {
      final s = renderScene(spec, keepImage: true);
      File('${dir.path}/${s.name}.jpg').writeAsBytesSync(s.jpeg);
      File('${dir.path}/${s.name}.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert({...s.toJson(), 'knobs': spec.knobs}));
      poster(s.name, s.image!);
      // ignore: avoid_print
      print('wrote ${s.name}');
    }
    for (final s in loadRealScenes()) {
      File('${dir.path}/${s.name}.jpg').writeAsBytesSync(s.jpeg);
      File('${dir.path}/${s.name}.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert(s.toJson()));
      poster(s.name, decodeUpright(s.jpeg));
      // ignore: avoid_print
      print('wrote ${s.name}');
    }
  }, timeout: const Timeout(Duration(minutes: 10)));
}
