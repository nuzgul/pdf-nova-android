// Conversion visual-QA harness (docs/VISUAL_QA.md): for every fixture in test_assets/conversion, converts
// Office → PDF with the app's LocalOfficeConversionProvider and PDF → Office (the Office reference PDF back to
// DOCX/XLSX/PPTX, then rendered to PDF again by Office through tool/conversion_qa/office_render.ps1), rasterises every
// page of the reference and the result at 110 dpi, dumps the PDFium word boxes and calls tool/conversion_qa/compare.py.
// Needs Windows + Office + python (PIL, numpy) and the host PDFium; skipped unless OFFICE_QA_DIR is set:
//   OFFICE_QA_DIR=build/office_qa flutter test test/core/conversion_visual_test.dart
// Output: <OFFICE_QA_DIR>/report.md (metric table), <case>/side-<n>.png, <case>/meta.json, ref-/out-<n>.png + .json.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/conversion/conversion_provider.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

const _fixtures = 'test_assets/conversion';
const _renderScript = 'tool/conversion_qa/office_render.ps1';
const _compareScript = 'tool/conversion_qa/compare.py';
const _dpi = 110.0;

/// Page sizes (pt), and per page a PNG at [_dpi] plus the word boxes as JSON.
Future<List<List<double>>> _dump(File pdf, Directory dir, String prefix) async {
  // Font sizes come from the text runs (pdfium_edit), boxes from pdfrx's character rectangles.
  final runs = await pdfiumRead(
    pdf.path,
    (e) => [
      for (var i = 0; i < e.pageCount; i++) e.withPage(i, (pg) => [for (final r in pg.textRuns()) (pg.rectToView(r.bounds), r.effectiveSize)]),
    ],
  );
  final doc = await PdfDocument.openFile(pdf.path);
  final sizes = <List<double>>[];
  try {
    for (var i = 0; i < doc.pages.length; i++) {
      final page = doc.pages[i];
      sizes.add([page.width, page.height]);
      final r = await renderPageBgra(page, _dpi);
      final im = img.Image.fromBytes(width: r.width, height: r.height, bytes: r.bgra.buffer, order: img.ChannelOrder.bgra, numChannels: 4).convert(numChannels: 3);
      File(p.join(dir.path, '$prefix-${i + 1}.png')).writeAsBytesSync(img.encodePng(im, level: 4));
      final text = await page.loadStructuredText();
      final words = <Map<String, Object>>[];
      var start = -1;
      void flush(int end) {
        if (start < 0) return;
        final t = text.fullText.substring(start, end);
        var l = double.infinity, tp = double.infinity, rt = -double.infinity, bt = -double.infinity;
        for (var k = start; k < end; k++) {
          final c = text.charRects[k];
          l = l < c.left ? l : c.left;
          rt = rt > c.right ? rt : c.right;
          tp = tp < page.height - c.top ? tp : page.height - c.top;
          bt = bt > page.height - c.bottom ? bt : page.height - c.bottom;
        }
        final cx = (l + rt) / 2, cy = (tp + bt) / 2;
        var size = bt - tp;
        for (final (box, s) in runs[i]) {
          if (box.inflate(1).contains(Offset(cx, cy))) {
            size = s;
            break;
          }
        }
        words.add({'t': t, 'x': l, 'y': tp, 'w': rt - l, 'h': bt - tp, 's': size});
        start = -1;
      }

      for (var k = 0; k < text.fullText.length; k++) {
        final ws = text.fullText[k].trim().isEmpty;
        if (ws) {
          flush(k);
        } else if (start < 0) {
          start = k;
        }
      }
      flush(text.fullText.length);
      File(p.join(dir.path, '$prefix-${i + 1}.json')).writeAsStringSync(jsonEncode({'width': page.width, 'height': page.height, 'words': words}));
    }
  } finally {
    await doc.dispose();
  }
  return sizes;
}

Future<void> _officeToPdf(File office, File out) async {
  final r = await Process.run('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', _renderScript, '-In', office.path, '-Out', out.path]);
  if (r.exitCode != 0 || !out.existsSync()) throw StateError('office_render.ps1 failed: ${r.stdout}${r.stderr}');
}

void main() {
  final qaDir = Platform.environment['OFFICE_QA_DIR'];
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  final skip = qaDir == null ? 'set OFFICE_QA_DIR to run the Office visual QA (needs Windows + Office + python)' : (pdfium.existsSync() ? null : 'host PDFium not built');

  TestWidgetsFlutterBinding.ensureInitialized(); // rootBundle for the provider's fonts
  const provider = LocalOfficeConversionProvider();

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
  });

  /// One case: writes meta.json (or an error) and the page dumps.
  Future<void> runCase(String name, String direction, File ref, Future<File> Function(Directory dir) produce) async {
    final dir = Directory(p.join(qaDir!, name))..createSync(recursive: true);
    final meta = <String, Object>{'direction': direction, 'ref': ref.path};
    try {
      final sw = Stopwatch()..start();
      final out = await produce(dir);
      meta['ms'] = sw.elapsedMilliseconds;
      meta['ref_sizes'] = await _dump(ref, dir, 'ref');
      meta['out_sizes'] = await _dump(out, dir, 'out');
    } catch (e) {
      meta['error'] = '$e'.split('\n').first;
    }
    File(p.join(dir.path, 'meta.json')).writeAsStringSync(jsonEncode(meta));
    // ignore: avoid_print
    print('$name: ${meta['error'] ?? 'ok ${meta['ms']} ms'}');
  }

  test(
    'Office ⇄ PDF visual QA against the Office rendering',
    () async {
      final fixtures = Directory(_fixtures).listSync().whereType<File>().where((f) => const ['.docx', '.xlsx', '.pptx'].contains(p.extension(f.path))).toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      expect(fixtures, isNotEmpty);
      for (final f in fixtures) {
        final base = p.basenameWithoutExtension(f.path);
        final from = formatOf(f.path)!;
        final ref = File(p.join(_fixtures, '$base.ref.pdf'));
        expect(ref.existsSync(), isTrue, reason: 'export the reference PDF with office_render.ps1 first: ${ref.path}');
        // 1. Office → PDF with the app's converter.
        await runCase('${base}_to_pdf', '${from.name} → pdf', ref, (dir) async {
          final out = File(p.join(dir.path, 'out.pdf'));
          out.writeAsBytesSync(await provider.convert(f, from, DocFormat.pdf));
          return out;
        });
        // 2. PDF → Office with the app's converter, rendered back by Office.
        await runCase('${base}_roundtrip', 'pdf → ${from.name} → Office', ref, (dir) async {
          final office = File(p.join(dir.path, 'out.${from.name}'));
          office.writeAsBytesSync(Uint8List.fromList(await provider.convert(ref, DocFormat.pdf, from)));
          final out = File(p.join(dir.path, 'out.pdf'));
          await _officeToPdf(office, out);
          return out;
        });
      }
      final r = await Process.run('python', [_compareScript, qaDir!], environment: {'PYTHONUTF8': '1', 'PYTHONIOENCODING': 'utf-8'});
      // ignore: avoid_print
      print(r.stdout);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(File(p.join(qaDir, 'report.md')).existsSync(), isTrue);
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 20)),
  );
}
