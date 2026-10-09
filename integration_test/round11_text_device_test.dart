// Round 11 P0 (owner items 9 / 31) on a device / emulator, inside the real app (router, inspector sheet, Save as new
// PDF, Android PDFium, the bundled fonts): Edit Text on a Word-made PDF with real ArialMT / Calibri subsets and on a
// page with a Liberation Sans subset embedded under an "ABCDEE+ArialMT" name — the exported file is reopened and the
// replaced run compared with the original (family, size, weight, slant, colour, baseline, once, old words gone).
// Inputs: <files>/qa_in/docx_text_styles.ref.pdf (pushed by the runner, see round8_device_test.dart).
// Run: flutter test integration_test/round11_text_device_test.dart -d emulator-5554 --flavor prod --no-uninstall
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/fonts/bundled_fonts.dart' show psRename;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart' show ExistingText;

import 'round8_device_test.dart' show app, close, count, editLine, fixture, log, pagesText, seed;

/// The line (as Edit Text lists it: words of one style joined) carrying [marker] in the exported file.
Future<TextUnit> lineWith(String path, String marker) async => editableTextUnits(await readTextObjects(path, 0), pageWidth: 595.28).firstWhere((u) => u.text.contains(marker));

String hex(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Liberation Sans (bundled) embedded under the name Word gives Arial, with a subset tag: "Invoice Number: 3582".
Future<Uint8List> arialNamedPdf() async {
  final lib = (await rootBundle.load('assets/fonts/nova/LiberationSans-Regular.ttf')).buffer.asUint8List();
  final arial = pw.Font.ttf(ByteData.sublistView(psRename(lib, 'ArialMT')));
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Invoice Number: 3582', style: pw.TextStyle(font: arial, fontSize: 10.5, color: const PdfColor.fromInt(0xFF242424))),
            pw.SizedBox(height: 14),
            pw.Text('Digits 0123456789 keep the subset complete', style: pw.TextStyle(font: arial, fontSize: 10.5)),
          ],
        ),
      ),
    );
  final bytes = await doc.save();
  final from = latin1.encode('/ArialMTNovaFon'), to = latin1.encode('/ABCDEE+ArialMT');
  for (var i = 0; i + from.length <= bytes.length; i++) {
    var ok = true;
    for (var k = 0; k < from.length && ok; k++) {
      ok = bytes[i + k] == from[k];
    }
    if (ok) bytes.setRange(i, i + to.length, to);
  }
  return bytes;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> checkStyle(ExistingText target, TextUnit edited, {Set<String> families = const {}}) async {
    log('r11 written "${edited.text}" as ${edited.style.fontName} family ${edited.style.family} ${edited.style.size.toStringAsFixed(2)} pt w${edited.style.weight} italic ${edited.style.italic} ${hex(edited.style.color)} at ${edited.viewRect} (was ${target.style.fontName} ${target.style.size.toStringAsFixed(2)} pt w${target.style.weight} ${hex(target.style.color)} ${target.viewRect})');
    expect({target.style.family, ...families}, contains(edited.style.family), reason: 'family');
    expect(edited.style.size, closeTo(target.style.size, .06), reason: 'exact size');
    expect(edited.style.weight, target.style.weight, reason: 'weight');
    expect(edited.style.italic, target.style.italic, reason: 'slant');
    expect(edited.style.color & 0xFFFFFF, target.style.color & 0xFFFFFF, reason: 'colour');
    expect(edited.style.source!.baselineY, closeTo(target.style.source!.baselineY, .5), reason: 'baseline');
    expect(edited.viewRect.left, closeTo(target.viewRect.left, 1), reason: 'left edge');
  }

  testWidgets('Word PDF: Calibri run re-set in its own subset (EXACT), reopened', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => fixture('docx_text_styles.ref.pdf')))!, 'Styles.pdf');
    final (saved, target) = await editLine(t, a.container, doc, 'Calibri 10 pt regular', 'Calibri 10 pt popular', 'r11_calibri');
    expect([target.style.family, target.style.weight], ['Calibri', 400], reason: 'detected Regular, not Light');
    final text = (await t.runAsync(() => pagesText(saved.path)))![0];
    expect(count(text, 'Calibri 10 pt popular'), 1, reason: 'once');
    expect(count(text, 'Calibri 10 pt regular'), 0, reason: 'old words gone');
    final edited = (await t.runAsync(() => lineWith(saved.path, 'popular')))!;
    await checkStyle(target, edited);
    expect(edited.style.fontName, 'Calibri', reason: 'the original program, in place');
    await close(t);
  });

  testWidgets('Word PDF: Arial run with a character the subset lacks → Liberation Sans, same size / weight / colour, reopened', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => fixture('docx_text_styles.ref.pdf')))!, 'Styles2.pdf');
    final (saved, target) = await editLine(t, a.container, doc, 'Arial 11 pt regular', 'Arial 11 pt Zq normal', 'r11_arial');
    expect([target.style.family, target.style.weight], ['Arial', 400]);
    final text = (await t.runAsync(() => pagesText(saved.path)))![0];
    expect(count(text, 'Arial 11 pt Zq normal'), 1);
    expect(count(text, 'Arial 11 pt regular'), 0);
    final edited = (await t.runAsync(() => lineWith(saved.path, 'Zq normal')))!;
    await checkStyle(target, edited, families: {'Liberation Sans'});
    await close(t);
  });

  testWidgets('"Invoice Number: 3582" → 4917 in an ABCDEE+ArialMT subset: EXACT, in place, reopened', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(arialNamedPdf))!, 'Invoice.pdf');
    final (saved, target) = await editLine(t, a.container, doc, 'Invoice Number: 3582', 'Invoice Number: 4917', 'r11_invoice');
    expect([target.style.family, target.style.source!.subset, hex(target.style.color)], ['Arial', true, '#242424']);
    final text = (await t.runAsync(() => pagesText(saved.path)))![0];
    expect(count(text, 'Invoice Number: 4917'), 1);
    expect(text.contains('3582'), isFalse);
    final edited = (await t.runAsync(() => lineWith(saved.path, '4917')))!;
    await checkStyle(target, edited);
    expect(edited.style.fontName, 'ArialMT', reason: 'the embedded subset itself');
    await close(t);
  });
}
