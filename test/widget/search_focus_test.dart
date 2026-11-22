// Search opened from Home: once the search bar has morphed into the field, the field has the keyboard (audit
// 2026-11-21, found on the emulator: the field stayed without focus).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/home/search_screen.dart';

import 'screen_harness.dart';

void main() {
  testWidgets('the search field takes the keyboard when the screen has opened', (t) async {
    await pumpScreen(
      t,
      Builder(
        builder: (context) => Scaffold(
          body: Column(
            children: [
              const PdfNovaSearchHero(child: SizedBox(width: 300, height: 48, child: Material(child: Text('bar')))),
              TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SearchScreen())),
                child: const Text('go'),
              ),
            ],
          ),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.byType(EditableText), findsOneWidget);
    expect(t.testTextInput.hasAnyClients, isTrue, reason: 'the field asked for the keyboard');
    expect(t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
  });
}
