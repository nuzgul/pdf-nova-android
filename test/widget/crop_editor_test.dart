import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/features/scan_review/crop_editor.dart';
import 'package:pdf_nova/features/scanner/scan_session.dart';

import 'screen_harness.dart';

/// A session holding one page (the photo at [path], full frame), as after a capture.
class _OnePage extends ScanSessionNotifier {
  _OnePage(this.path);
  final String path;
  @override
  ScanSession build() => ScanSession(
    pages: [
      ScanPage(
        id: 'page-0001',
        photoPath: path,
        edit: const ScanEdit(filter: ScanFilter.original),
      ),
    ],
  );
}

void main() {
  testWidgets('crop editor: corners dragged past the photo edge are kept, and processScan warps exactly them', (t) async {
    // 300×400 photo: a grey page whose left part was cut off by the frame.
    final dir = Directory.systemTemp.createTempSync('crop_editor');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photo = File('${dir.path}/photo.png')..writeAsBytesSync(img.encodePng(img.Image(width: 300, height: 400)..clear(img.ColorRgb8(200, 200, 200))));
    late WidgetRef ref;
    await pumpScreen(
      t,
      Consumer(
        builder: (context, r, _) {
          ref = r;
          return Scaffold(
            body: Center(
              child: TextButton(
                // What the scanner and the review screen do with the editor's result.
                onPressed: () async {
                  final page = ref.read(scanSessionProvider).pages.single;
                  final o = await Navigator.of(context).push<PageOutline>(
                    MaterialPageRoute(
                      builder: (_) => CropEditor(photoPath: page.viewPath, initial: page.edit.quad),
                    ),
                  );
                  if (o != null) ref.read(scanSessionProvider.notifier).updateEdit(page.id, (e) => e.withOutline(o.quad, o.bend));
                },
                child: const Text('crop'),
              ),
            ),
          );
        },
      ),
      overrides: [scanSessionProvider.overrideWith(() => _OnePage(photo.path))],
    );
    // The photo is decoded off the test clock: put it in the image cache first (the editor's own provider).
    await t.runAsync(() => precacheImage(ResizeImage(FileImage(photo), width: 1440), t.element(find.text('crop'))));
    await t.tap(find.text('crop'));
    for (var i = 0; i < 40 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(CircularProgressIndicator), findsNothing, reason: 'photo shown');
    await t.pumpAndSettle();

    // Corners 1 (top-left) and 4 (bottom-left) dragged far left: they stop 15 % outside the photo, the handles
    // stay on its border.
    for (final c in ['Corner 1', 'Corner 4']) {
      final handle = find.bySemanticsLabel(c);
      final before = t.getCenter(handle);
      await t.drag(handle, const Offset(-400, 0));
      await t.pumpAndSettle();
      expect(t.getCenter(handle).dx, closeTo(before.dx, 1), reason: '$c handle pinned at the photo border');
    }
    await t.tap(find.text('Apply'));
    await t.pumpAndSettle();

    final edit = ref.read(scanSessionProvider).pages.single.edit;
    expect(edit.quad.tl.x, closeTo(-overhang, 1e-6), reason: 'the session keeps the real point: ${edit.quad}');
    expect(edit.quad.bl.x, closeTo(-overhang, 1e-6));
    expect(edit.quad.tr.x, 1);

    // The warp uses exactly that outline: 1.15 × 300 px wide, 400 px tall, the part outside the photo white.
    final out = await t.runAsync(() async => img.decodeJpg((await processScan(await photo.readAsBytes(), edit, maxLongEdge: 600, quality: 95)).jpeg)!);
    expect(out!.width, inInclusiveRange(345 - 6, 345));
    expect(out.height, inInclusiveRange(400 - 6, 400));
    expect(out.getPixel(20, 200).luminance, greaterThan(245), reason: 'nothing was photographed there: blank paper');
    expect(out.getPixel(200, 200).luminance, inInclusiveRange(190, 210), reason: 'the photo itself, as taken');
    await closeScreen(t);
  });
}
