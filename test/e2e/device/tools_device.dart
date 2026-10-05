// Round 6 tool fixes on Android's own PDFium (emulator / phone). Not a *_test.dart file, so the host suite skips it.
// Run (emulator lock first):
//   flutter drive --flavor prod -d emulator-5554 --driver=test_driver/integration_test.dart --target=test/e2e/device/tools_device.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

late Directory tmp;

String write(String name, List<int> bytes) => (File('${tmp.path}/$name')..writeAsBytesSync(bytes)).path;

Future<List<String>> texts(Uint8List pdf) async {
  final d = await PdfDocument.openData(pdf);
  try {
    return [for (final p in d.pages) await pageText(p)];
  } finally {
    await d.dispose();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await pdfrxFlutterInitialize();
    tmp = await Directory('${(await getTemporaryDirectory()).path}/tools_device').create(recursive: true);
  });

  testWidgets('wrong password fails fast with "incorrect password" (no endless retry on Android PDFium)', (t) async {
    final doc = pw.Document()..addPage(pw.Page(build: (_) => pw.Text('Secret page')));
    final path = write('locked.pdf', await protectPdf(await doc.save(), userPassword: 'right'));
    final sw = Stopwatch()..start();
    Object? error;
    try {
      await openForProcessing(path, password: 'wrong').timeout(const Duration(seconds: 20));
    } catch (e) {
      error = e;
    }
    expect(error, isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.incorrectPassword), reason: '$error after ${sw.elapsed}');
    final ok = await openForProcessing(path, password: 'right');
    expect(await pageText(ok.pages.first), contains('Secret page'));
    await ok.dispose();
  });

  testWidgets('organize / merge / split keep shared fonts and pictures once, order and rotation right', (t) async {
    final logo = img.Image(width: 300, height: 100)..clear(img.ColorRgb8(200, 40, 40));
    final image = pw.MemoryImage(img.encodeJpg(logo));
    final doc = pw.Document();
    for (var i = 1; i <= 30; i++) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Column(children: [pw.Image(image, width: 120), pw.Text('Handbook page $i')]),
        ),
      );
    }
    final src = write('handbook.pdf', await doc.save());
    final size = File(src).lengthSync();
    final organized = await reorganizePdf(src, [for (var i = 30; i >= 1; i--) PageSpec(i, quarterTurns: i == 1 ? 1 : 0)]);
    expect(organized.length, lessThan(size * 1.3), reason: '$size -> ${organized.length}');
    final t1 = await texts(organized);
    expect(t1.first, contains('Handbook page 30'));
    expect(t1.last, contains('Handbook page 1'));
    final d = await PdfDocument.openData(organized);
    expect(d.pages.last.rotation, PdfPageRotation.clockwise90);
    await d.dispose();
    final merged = await mergePdfs([(path: src, password: null), (path: src, password: null)]);
    expect(merged.length, lessThan(size * 2.6));
    expect((await texts(merged))[30], contains('Handbook page 1'));
    final part = (await splitPdf(src, [
      [2, 3],
    ])).single;
    expect(part.length, lessThan(size));
    expect((await texts(part)).first, contains('Handbook page 2'));
  });

  testWidgets('extract images keeps a transparent picture transparent at its own size', (t) async {
    final png = img.Image(width: 200, height: 100, numChannels: 4);
    for (var y = 0; y < 100; y++) {
      for (var x = 0; x < 200; x++) {
        png.setPixelRgba(x, y, 220, 38, 38, x < 100 ? 255 : 0);
      }
    }
    final doc = pw.Document()..addPage(pw.Page(build: (_) => pw.Center(child: pw.Image(pw.MemoryImage(img.encodePng(png)), width: 400))));
    final list = await extractImages(write('alpha.pdf', await doc.save()));
    expect(list.single.png, isTrue);
    final back = img.decodePng(list.single.bytes)!;
    expect([back.width, back.height], [200, 100]);
    expect(back.getPixel(150, 50).a, 0);
  });

  testWidgets('Annotate -> Flatten on save: pen strokes become page content, highlight burned in', (t) async {
    final doc = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Marked line')));
    final src = write('marks.pdf', await doc.save());
    final bytes = await flattenPdf(
      await applyEdits(src, [
        InkItem(
          page: 0,
          strokes: const [
            [Offset(100, 400), Offset(300, 450)],
          ],
          width: 4,
        ),
        MarkupItem(page: 0, kind: MarkupKind.highlight, viewRects: const [Rect.fromLTWH(28, 28, 100, 16)], pageRects: const [Rect.fromLTRB(28, 798, 128, 814)]),
      ], inkAsContent: true),
    );
    final back = sf.PdfDocument(inputBytes: bytes);
    expect(back.pages[0].annotations.count, 0, reason: 'highlight flattened; the strokes were never annotations');
    back.dispose();
    final d = await PdfDocument.openData(bytes);
    final r = await renderPageBgra(d.pages.first, 72);
    await d.dispose();
    var blue = 0;
    for (var y = 400; y < 460; y++) {
      for (var x = 100; x < 300; x++) {
        final o = (y * r.width + x) * 4;
        if (r.bgra[o] > 150 && r.bgra[o + 2] < 120) blue++;
      }
    }
    expect(blue, greaterThan(50), reason: 'the stroke is drawn');
  });
}
