// Round 11 P1 (owner items 13–16, 28, 31) on a device / emulator: the Add Text font library with Android PDFium, the real
// app-support cache and REAL downloads (google/fonts at the pinned commit + fonts.gstatic.com).
//  1. export layer: nine families / weights / slants (bundled and downloaded) → applyEdits → the saved PDF reopened:
//     embedded PostScript name and whole font program = the chosen face; page rendered to qa_out/r11_fonts_export.png;
//     catalog load, first-download and cached-load times; offline reload from the cache.
//  2. the real editor UI: Add Text → font chip → picker (search "Lora", Italic) → Save as new PDF → reopened: Lora Italic
//     embedded; picker open time.
// Run: flutter test integration_test/round11_fonts_device_test.dart -d emulator-5554 --flavor prod --no-uninstall
// Pull: adb exec-out run-as com.pdfnova.app cat files/qa_out/r11_fonts_export.png > r11_fonts_export.png
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_nova/app/router.dart' show routerProvider;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/fonts/font_library.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show novaPsName;
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show encodeBgra, renderPageBgra;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/font_picker.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdfrx/pdfrx.dart';

import 'round8_device_test.dart' show app, close, leaveFocus, log, onCanvas, runAndSave, seed, settle, shot, textPdf, until;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('font library export on Android: bundled + downloaded faces embedded, reopened', (t) async {
    final support = (await t.runAsync(getApplicationSupportDirectory))!;
    final out = (await t.runAsync(() => Directory('${support.path}/qa_out').create(recursive: true)))!;
    // A cold library: no cached download (first-download time), nothing registered.
    await t.runAsync(() async {
      final dir = Directory('${support.path}/fonts');
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    FontLibrary.instance = FontLibrary();
    final lib = FontLibrary.instance;
    final sw = Stopwatch()..start();
    await t.runAsync(lib.load);
    log('r11 fonts: catalog load ${sw.elapsedMilliseconds} ms, ${lib.families.length} families, ${lib.families.expand((f) => f.faces).length} faces');

    final cases = [
      ('Montserrat', 600, false, 'Montserrat SemiBold 600'),
      ('Lora', 400, true, 'Lora Italic signature'),
      ('Roboto Mono', 400, false, 'INV-0042 = 17.50'),
      ('Poppins', 700, false, 'Poppins Bold heading'),
      ('Caveat', 400, false, 'Caveat handwritten note'),
      ('Noto Sans Arabic', 700, false, 'مرحبا بالعالم'),
      ('Noto Naskh Arabic', 400, false, 'نص تجريبي عربي'),
      ('Liberation Serif', 700, false, 'Times-compatible bold'),
      ('Inter', 400, true, 'Inter Italic (bundled)'),
    ];
    final faces = <FontFaceInfo>[];
    for (final (family, weight, italic, _) in cases) {
      final face = lib.family(family)!.face(weight: weight, italic: italic);
      final source = face.bundled ? 'bundled' : (face.url!.contains('gstatic') ? 'gstatic' : 'github');
      sw.reset();
      final bytes = (await t.runAsync(() => lib.loadFace(face)))!;
      log('r11 fonts: ${face.key} $source ${(bytes.length / 1024).round()} KB loaded in ${sw.elapsedMilliseconds} ms');
      faces.add(face);
    }
    final blank = (await t.runAsync(() async {
      final f = File('${out.path}/r11_blank.pdf');
      await f.writeAsBytes(await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.SizedBox()))).save());
      return f.path;
    }))!;
    final items = [
      for (final (i, c) in cases.indexed) TextItem(page: 0, box: Rect.fromLTWH(40, 40.0 + i * 82, 520, 50), text: c.$4, size: 28, family: c.$1, weight: c.$2, italic: c.$3, bold: c.$2 >= 600),
    ];
    sw.reset();
    final pdf = (await t.runAsync(() => applyEdits(blank, items)))!;
    log('r11 fonts: export ${sw.elapsedMilliseconds} ms, ${(pdf.length / 1024).round()} KB');
    final path = '${out.path}/r11_fonts_export.pdf';
    await t.runAsync(() => File(path).writeAsBytes(pdf));
    final objs = (await t.runAsync(() => readTextObjects(path, 0)))!;
    for (final (i, c) in cases.indexed) {
      final o = objs.firstWhere((o) => (o.viewRect.center.dy - (65 + i * 82)).abs() < 35, orElse: () => throw StateError('no text for ${c.$4}'));
      log('r11 fonts: reopened "${o.text}" font ${o.style.fontName} embedded ${o.style.source!.embedded} program ${o.style.source!.fontDataLength} B size ${o.style.size.toStringAsFixed(1)}');
      expect(o.style.fontName, novaPsName(faces[i].psName), reason: c.$4);
      expect(o.style.source!.fontDataLength, faces[i].bytes, reason: '${c.$4}: the whole face');
    }
    await t.runAsync(() async {
      final doc = await PdfDocument.openFile(path);
      final r = await renderPageBgra(doc.pages[0], 110);
      await File('${out.path}/r11_fonts_export.png').writeAsBytes(await encodeBgra(r.bgra, r.width, r.height, png: true));
      await doc.dispose();
    });
    // Offline afterwards: a fresh library whose network always fails serves the downloaded faces from the cache.
    final offline = FontLibrary(fetch: (u, {required maxBytes, onChunk}) => throw const SocketException('offline'));
    for (final f in faces.where((f) => !f.bundled)) {
      sw.reset();
      final b = await t.runAsync(() => offline.faceBytes(f.family, weight: f.weight, italic: f.italic));
      log('r11 fonts: offline ${f.key} from cache ${b?.length} B in ${sw.elapsedMilliseconds} ms');
      expect(b?.length, f.bytes, reason: 'cached ${f.key}');
    }
  });

  testWidgets('Add Text UI: font picker → Lora Italic → saved PDF embeds it', (t) async {
    FontLibrary.instance = FontLibrary();
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Font picker page'])))!, 'Fonts.pdf');
    a.container.read(routerProvider).push('/editor?doc=${doc.id}');
    await until(t, find.byType(PageEditCanvas));
    await settle(t, 2000);
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    await t.tap(find.byTooltip('Add text'));
    await settle(t, 800);
    await t.tapAt(onCanvas(t, const Offset(80, 300)));
    await settle(t, 800);
    if (find.byType(TextField).evaluate().isEmpty) {
      await t.tapAt(onCanvas(t, const Offset(80, 300)));
      await settle(t, 800);
    }
    await t.enterText(find.byType(TextField).last, 'Lora Italic from the picker');
    await t.tap(find.text('Done').last);
    await settle(t, 1200);
    var item = canvas().history.items.whereType<TextItem>().single;
    log('r11 fonts UI: new text family ${item.family} weight ${item.fontWeight}');
    if (canvas().selectedId != item.id) {
      await t.tapAt(onCanvas(t, item.box.center));
      await settle(t, 800);
    }
    // The focus toolbar scrolls sideways: bring the font chip to its middle (clear of the scroll cues) first.
    await t.runAsync(() => Scrollable.ensureVisible(t.element(find.byKey(const Key('addTextFont'))), alignment: .5));
    await settle(t, 600);
    final sw = Stopwatch()..start();
    await t.tap(find.byKey(const Key('addTextFont')));
    await until(t, find.byType(FontPicker));
    await until(t, find.text('SANS SERIF'));
    log('r11 fonts UI: picker open (tap → sections built) ${sw.elapsedMilliseconds} ms');
    await settle(t, 1200); // previews load
    await shot(t, 'r11_font_picker');
    await t.enterText(find.descendant(of: find.byType(FontPicker), matching: find.byType(TextField)), 'Lora');
    await settle(t, 600);
    await t.tap(find.descendant(of: find.byType(FontPicker), matching: find.text('Lora')).last); // the row, not the search field
    await until(t, find.text('Italic'), seconds: 10);
    await settle(t, 3000); // Lora Regular downloads
    await t.tap(find.text('Italic').last);
    await settle(t, 4000); // Lora Italic downloads
    await shot(t, 'r11_font_picker_lora');
    item = canvas().history.items.whereType<TextItem>().single;
    log('r11 fonts UI: after the picker family ${item.family} weight ${item.fontWeight} italic ${item.italic}');
    expect([item.family, item.fontWeight, item.italic], ['Lora', 400, true]);
    Navigator.of(t.element(find.byType(FontPicker))).pop();
    await settle(t, 1000);
    await shot(t, 'r11_font_lora_canvas');
    await leaveFocus(t);
    final saved = await runAndSave(t, a.container, find.text('Save as new PDF'));
    final objs = (await t.runAsync(() => readTextObjects(saved.path, 0)))!;
    final o = objs.firstWhere((o) => o.text.contains('Lora Italic'));
    final face = FontLibrary.instance.family('Lora')!.face(italic: true);
    log('r11 fonts UI: saved "${o.text}" ${o.style.fontName} program ${o.style.source!.fontDataLength} B');
    expect(o.style.fontName, novaPsName(face.psName));
    expect(o.style.source!.fontDataLength, face.bytes);
    await close(t);
  });
}
