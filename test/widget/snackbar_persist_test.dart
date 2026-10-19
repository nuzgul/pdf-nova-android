import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/feedback.dart';

void main() {
  // Flutter keeps a SnackBar with an action until dismissed unless persist is false: the "Saved · Share" snackbar
  // stayed over every later screen (Xiaomi QA 2026-10-19).
  testWidgets('a snackbar with an action still closes on its own', (t) async {
    late BuildContext ctx;
    await t.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (c) => Text('x', key: Key('${ctx = c}'))))));
    showPdfNovaSnack(ctx, 'Saved', actionLabel: 'Share', onAction: () {});
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Saved'), findsOneWidget);
    await t.pump(const Duration(seconds: 10));
    await t.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });
}
