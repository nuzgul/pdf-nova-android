// Round 20: Word / Excel / PowerPoint / text files opened with PDF NOVA become PDFs on the phone (incomingToPdf).
// Needs the host PDFium (build/native_assets/windows/pdfium.dll) and test_assets/conversion; skipped otherwise.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/files/incoming_files.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  final skip = pdfium.existsSync() && Directory('test_assets/conversion').existsSync() ? null : 'host PDFium or fixtures missing';
  TestWidgetsFlutterBinding.ensureInitialized(); // rootBundle for the bundled fonts
  late Directory tmp;

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    tmp = await Directory.systemTemp.createTemp('incoming');
  });
  tearDownAll(() => tmp.delete(recursive: true));

  Future<String> textOf(List<int> pdf) async {
    final f = File('${tmp.path}/out_${DateTime.now().microsecondsSinceEpoch}.pdf')..writeAsBytesSync(pdf);
    return pdfiumRead(f.path, (e) => [for (var i = 0; i < e.pageCount; i++) e.withPage(i, (p) => p.textRuns().map((r) => r.text).join(' '))].join('\n'));
  }

  for (final name in ['docx_text_styles.docx', 'xlsx_invoice.xlsx', 'pptx_agenda.pptx']) {
    test('$name opens as a PDF with its text', () async {
      final pdf = await incomingToPdf(File('test_assets/conversion/$name'));
      expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
      expect((await textOf(pdf)).trim(), isNotEmpty);
    }, skip: skip);
  }

  test('a text file opens as a PDF with its lines', () async {
    final f = File('${tmp.path}/notes.txt')..writeAsStringSync('Shopping list\nMilk and bread\nCafé crème');
    expect(await textOf(await incomingToPdf(f)), allOf(contains('Shopping list'), contains('Milk and bread'), contains('Café')));
  }, skip: skip);

  test('an empty text file is refused, not opened blank', () async {
    final f = File('${tmp.path}/empty.txt')..writeAsStringSync('  \n ');
    await expectLater(incomingToPdf(f), throwsA(isA<PdfNovaFailure>().having((e) => e.kind, 'kind', FailureKind.noTextFound)));
  }, skip: skip);

  test('a file the phone could not copy is explained, not ignored (build 5: a 520 MB PDF opened with no message)', () {
    expect(incomingFailure('!tooLarge')?.kind, FailureKind.fileTooLarge);
    expect(incomingFailure('!failed')?.kind, FailureKind.fileNotFound);
    expect(incomingFailure('/data/user/0/com.pdfnova.android/cache/incoming/a.pdf'), isNull);
    final kt = File('android/app/src/main/kotlin/com/pdfnova/app/MainActivity.kt').readAsStringSync();
    expect(kt, allOf(contains('IMPORT_TOO_LARGE = "!tooLarge"'), contains('IMPORT_FAILED = "!failed"')));
  });

  test('a huge text file from another app is refused before it is read (audit SEC3-2)', () async {
    final f = File('${tmp.path}/huge.txt');
    final raf = f.openSync(mode: FileMode.write)..setPositionSync(maxIncomingTextBytes)..writeByteSync(65);
    raf.closeSync();
    await expectLater(incomingToPdf(f), throwsA(isA<PdfNovaFailure>().having((e) => e.kind, 'kind', FailureKind.fileTooLarge)));
  });

  test('only the four converted types are routed to the converter', () {
    expect(incomingConvertible, {'.docx', '.xlsx', '.pptx', '.txt'});
  });
}
