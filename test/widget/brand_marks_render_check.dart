// Manual visual check (not part of the suite: no _test suffix): renders the three marks to build/brand_marks.png.
// Run: flutter test test/widget/brand_marks_render_check.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/account/brand_marks.dart';

void main() {
  testWidgets('render the marks', (t) async {
    final key = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(8),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.ltr,
            children: [
              BrandMarkIcon(BrandMark.google, size: 96),
              SizedBox(width: 16),
              BrandMarkIcon(BrandMark.facebook, size: 96),
              SizedBox(width: 16),
              BrandMarkIcon(BrandMark.microsoft, size: 96),
            ],
          ),
        ),
      ),
    );
    await t.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/brand_marks.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
