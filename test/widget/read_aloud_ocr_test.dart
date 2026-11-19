// Read Aloud on a scanned page: OCR Text recognises the page right there and the text joins the session (Live text
// view, playback) — no detour through the OCR tool and nothing to save (owner, round 8 #34).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/features/read_aloud/read_aloud_screen.dart';
import 'package:pdf_nova/features/scan_review/scan_export_screen.dart' show scanOcrProvider;
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

Future<void> _idle(WidgetTester t, {int rounds = 30, Finder? until}) async {
  if (until != null) {
    await pumpUntil(t, () => until.evaluate().isNotEmpty);
    return;
  }
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  const tts = MethodChannel('flutter_tts');
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(tts, (call) async {
      return switch (call.method) {
        'getVoices' => <Map<String, String>>[],
        'getLanguages' => ['en-US'],
        'isLanguageAvailable' => true,
        _ => 1,
      };
    });
  });
  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(tts, null));

  testWidgets('scanned page: OCR Text reads it here at once, nothing saved, no other screen', (t) async {
    final scan = await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.SizedBox()))).save();
    var ocrCalls = 0;
    Future<List<PageOcr>> fakeOcr(String path, List<int> pages, {String? password, void Function(int, int)? onProgress, bool Function()? isCancelled}) async {
      ocrCalls++;
      return [
        for (final p in pages)
          PageOcr(
            p,
            const OcrPage([
              OcrLine('Hello from the scanned page.', Rect.fromLTWH(10, 10, 300, 20), [OcrWord('Hello', Rect.fromLTWH(10, 10, 50, 20))]),
            ], engine: 'mlkit-latin', language: 'en'),
            1,
          ),
      ];
    }

    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => ReadAloudScreen(docId: id)),
      size: const Size(412, 2600),
      overrides: [scanOcrProvider.overrideWithValue(fakeOcr)],
      seed: (db, repo) async => id = (await repo.saveBytes(scan, 'scan.pdf', sourceType: SourceType.scan)).id,
    );
    await _idle(t, rounds: 120, until: find.byKey(const Key('read-ocr-here')));
    expect(find.byKey(const Key('read-ocr-here')), findsOneWidget, reason: 'no text layer: OCR is offered');

    // Tapped in real time: the OCR runs on the PDFium worker, which the test's fake clock would never let finish.
    final ocrButton = t.widget<PdfNovaSecondaryButton>(find.byKey(const Key('read-ocr-here')));
    await t.runAsync(() async {
      ocrButton.onPressed!(); // what a tap does, run on the real clock
      for (var i = 0; i < 200 && ocrCalls == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await _idle(t, rounds: 6);
    await t.tap(find.text('Live text view'));
    await _idle(t, rounds: 4);
    expect(find.textContaining('Hello from the scanned page.'), findsWidgets, reason: 'the OCR text is in the session');
    expect(find.byKey(const Key('read-ocr-here')), findsNothing);
    expect(find.byType(ReadAloudScreen), findsOneWidget, reason: 'stayed in Read Aloud');
    expect(ocrCalls, 1);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 10)); // let the screen's timers (hints, voice probe) run out
  }, timeout: const Timeout(Duration(minutes: 2)));
}
