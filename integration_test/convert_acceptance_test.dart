// Acceptance run for PDF → Office on a device: converts cache/acceptance/source.pdf (e.g. a PDF exported by Word)
// to converted.docx / converted.pptx / converted.xlsx next to it, for opening in Word / PowerPoint / Excel.
//   adb push source.pdf /data/local/tmp/ && adb shell run-as com.paperly.mobile sh -c 'mkdir -p cache/acceptance && cp /data/local/tmp/source.pdf cache/acceptance/'
//   flutter test integration_test/convert_acceptance_test.dart -d <device> --no-uninstall
//   adb exec-out run-as com.paperly.mobile cat cache/acceptance/converted.docx > converted.docx
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:paperly/core/conversion/conversion_provider.dart';
import 'package:paperly/core/conversion/ooxml.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PDF → DOCX / PPTX / XLSX from the pushed source.pdf', (t) async {
    await pdfrxFlutterInitialize();
    final dir = Directory('${(await getTemporaryDirectory()).path}/acceptance');
    final src = File('${dir.path}/source.pdf');
    if (!await src.exists()) {
      markTestSkipped('push source.pdf first (see the comment at the top)');
      return;
    }
    const conv = LocalOfficeConversionProvider();
    final sw = Stopwatch()..start();
    final docx = await conv.convert(src, DocFormat.pdf, DocFormat.docx);
    await File('${dir.path}/converted.docx').writeAsBytes(docx);
    final docxMs = sw.elapsedMilliseconds;
    final pptx = await conv.convert(src, DocFormat.pdf, DocFormat.pptx);
    await File('${dir.path}/converted.pptx').writeAsBytes(pptx);
    try {
      await File('${dir.path}/converted.xlsx').writeAsBytes(await conv.convert(src, DocFormat.pdf, DocFormat.xlsx));
    } catch (_) {
      // no tables: nothing to write
    }
    final blocks = readDocx(docx);
    // ignore: avoid_print
    print('[acceptance] docx ${docx.length} B in $docxMs ms, ${blocks.length} blocks; pptx ${pptx.length} B in ${sw.elapsedMilliseconds - docxMs} ms');
    expect(blocks.whereType<ParaBlock>(), isNotEmpty);
  });
}
