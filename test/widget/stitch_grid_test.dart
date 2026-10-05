import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/tables/tables_screen.dart';

void main() {
  testWidgets('StitchGrid stretches its first column to the card width and reports the tapped cell', (t) async {
    (int, int)? tapped;
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 334,
              child: StitchGrid(
                rows: const [
                  ['Item', 'Qty', 'Price', 'Amt'],
                  ['Tea', '1', '4', '4.5'],
                ],
                numeric: const {1, 2, 3},
                flexColumn: 0,
                onCell: (r, c) => tapped = (r, c),
              ),
            ),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(t.getSize(find.byType(Table)).width, closeTo(334, 0.5));
    await t.tap(find.text('4.5'));
    expect(tapped, (1, 3));
  });
}
