import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

void main() {
  testWidgets('empty-state action inside a scrolling tool body is visible and tappable', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    var taps = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PdfNovaEmptyState(
                icon: Icons.add_photo_alternate_outlined,
                title: 'Add images',
                message: 'JPG, PNG and WEBP images become one page each.',
                actions: [PdfNovaPrimaryButton(label: 'Pick', expand: false, onPressed: () => taps++)],
              ),
              const SizedBox(height: 400, child: Placeholder()),
            ],
          ),
        ),
      ),
    );
    final button = find.text('Pick');
    expect(t.getRect(button).bottom, lessThan(800), reason: 'button must be on screen, not clipped');
    await t.tap(button);
    expect(taps, 1);
  });
}
