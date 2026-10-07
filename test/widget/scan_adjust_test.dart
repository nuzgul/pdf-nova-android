import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/core/scanner/scan_quality.dart';
import 'package:pdf_nova/features/scan_review/scan_review_screen.dart';
import 'package:pdf_nova/features/scanner/scan_session.dart';

import 'screen_harness.dart';

/// One captured page with the scanner's default Document filter (ScanEdit defaults: sharpening on).
class _OnePage extends ScanSessionNotifier {
  _OnePage(this.path);
  final String path;
  @override
  ScanSession build() => ScanSession(
    pages: [
      ScanPage(
        id: 'page-0001',
        photoPath: path,
        edit: const ScanEdit(filter: ScanFilter.document),
      ),
    ],
  );
}

void main() {
  testWidgets('Adjust: "Sharpen text" is on by default, really toggles, Reset turns it back on; off and disabled for Original', (t) async {
    final dir = Directory.systemTemp.createTempSync('scan_adjust');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        // the preview image may still hold the photo open (Windows); the OS temp dir is cleaned anyway
      }
    });
    final photo = File('${dir.path}/photo.png')..writeAsBytesSync(img.encodePng(img.Image(width: 30, height: 40)..clear(img.ColorRgb8(230, 230, 230))));
    late WidgetRef ref;
    await pumpScreen(
      t,
      Consumer(
        builder: (context, r, _) {
          ref = r;
          return const ScanReviewScreen();
        },
      ),
      overrides: [
        scanSessionProvider.overrideWith(() => _OnePage(photo.path)),
        // The preview and the quality check run processScan off the test clock: shown as the photo, judged fine.
        scanPreviewProvider.overrideWith((ref, a) async => a.$1),
        scanQualityProvider.overrideWith((ref, a) async => ScanQuality.fine),
      ],
    );
    ScanEdit edit() => ref.read(scanSessionProvider).pages.single.edit;
    SwitchListTile sharpen() => t.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Sharpen text'));

    await t.tap(find.text('Adjust'));
    await t.pumpAndSettle();
    expect(sharpen().value, isTrue);
    expect(sharpen().onChanged, isNotNull);
    await t.tap(find.text('Sharpen text'));
    await t.pumpAndSettle();
    expect(sharpen().value, isFalse);
    expect(edit().sharpen, isFalse, reason: 'the switch sets what processScan reads');
    await t.tap(find.text('Reset'));
    await t.pumpAndSettle();
    expect(edit().sharpen, isTrue, reason: 'Reset = the defaults: sharpening on');
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();

    // Original is the photo as taken: never sharpened, so the switch shows off and cannot be changed.
    await t.tap(find.text('Original'));
    await t.pumpAndSettle();
    await t.tap(find.text('Adjust'));
    await t.pumpAndSettle();
    expect(sharpen().value, isFalse);
    expect(sharpen().onChanged, isNull);
    await closeScreen(t);
  });
}
