import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/feedback.dart';
import 'package:pdf_nova/core/design_system/theme.dart';

void main() {
  // A snackbar raised from the document picker sheet was drawn under the sheet: an invalid PDF was refused silently.
  testWidgets('an error raised inside a bottom sheet shows on top of it', (t) async {
    late BuildContext root;
    await t.pumpWidget(MaterialApp(theme: buildPdfNovaTheme(Brightness.light), home: Scaffold(body: Builder(builder: (c) => Text('home${(root = c).hashCode * 0}')))));
    late BuildContext sheet;
    showPdfNovaSheet<void>(root, builder: (c) => SizedBox(height: 300, child: Text('picker${(sheet = c).hashCode * 0}')));
    await t.pumpAndSettle();
    showPdfNovaError(sheet, 'Error', 'fake.pdf: not a PDF');
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(BottomSheet).last, matching: find.text('fake.pdf: not a PDF')), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('outside a sheet it stays a snackbar', (t) async {
    late BuildContext root;
    await t.pumpWidget(MaterialApp(theme: buildPdfNovaTheme(Brightness.light), home: Scaffold(body: Builder(builder: (c) => Text('home${(root = c).hashCode * 0}')))));
    showPdfNovaError(root, 'Error', 'boom');
    await t.pump();
    expect(find.widgetWithText(SnackBar, 'boom'), findsOneWidget);
  });
}
