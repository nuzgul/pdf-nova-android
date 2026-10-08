// Description rule (owner, round 9 #28): at most two visible lines; a longer text ends with an ellipsis and an (i) opens
// the full text in the same bottom sheet system the Tools info uses. A text that fits shows no (i).
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

import 'screen_harness.dart';

const _short = 'Straighten and crop scans';
final _long = List.filled(14, 'This explanation is much too long for a settings row on a small phone screen.').join(' ');

Future<void> _pump(WidgetTester t, Widget child, {double width = 320, double textScale = 1}) => pumpScreen(
  t,
  Scaffold(
    body: Center(
      child: SizedBox(width: width, child: child),
    ),
  ),
  size: const Size(412, 800),
  textScale: textScale,
);

void main() {
  testWidgets('short text: one plain Text, no (i)', (t) async {
    await _pump(t, const ClampedDescription(_short, title: 'Auto-rectify'));
    expect(find.byKey(const Key('description-info')), findsNothing);
    expect(find.text(_short), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('long text: two lines with an ellipsis and an (i)', (t) async {
    await _pump(t, ClampedDescription(_long, title: 'Auto-rectify'));
    final text = t.widget<Text>(find.text(_long));
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(t.renderObject<RenderParagraph>(find.text(_long)).didExceedMaxLines, isTrue);
    final lineHeight = (text.style!.fontSize! * (text.style!.height ?? 1.4));
    expect(t.getSize(find.text(_long)).height, lessThanOrEqualTo(lineHeight * 2 + 1), reason: 'never more than two lines');
    expect(find.byKey(const Key('description-info')), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('tapping the (i) opens a sheet with the full text and the row title', (t) async {
    await _pump(t, ClampedDescription(_long, title: 'Auto-rectify', icon: Icons.crop_free_rounded));
    await t.tap(find.byKey(const Key('description-info')));
    await t.pumpAndSettle();
    expect(find.byType(PdfNovaSheetBody), findsOneWidget);
    expect(
      find.descendant(of: find.byType(PdfNovaSheetBody), matching: find.text(_long)),
      findsOneWidget,
      reason: 'the whole text, not clamped',
    );
    expect(find.descendant(of: find.byType(PdfNovaSheetBody), matching: find.text('Auto-rectify')), findsOneWidget);
    final sheetText = t.widget<Text>(find.descendant(of: find.byType(PdfNovaSheetBody), matching: find.text(_long)));
    expect(sheetText.maxLines, isNull);
    await closeScreen(t);
  });

  testWidgets('the same text fits a wide screen but is clamped at a large text size', (t) async {
    await t.runAsync(loadRealFonts); // measured with Inter, not the test font
    const mid = 'Encrypted sync between your devices, backed up on the PDF NOVA service.';
    await _pump(t, const ClampedDescription(mid, title: 'Vault'), width: 380);
    expect(find.byKey(const Key('description-info')), findsNothing, reason: 'two lines are enough');
    await closeScreen(t);
    await _pump(t, const ClampedDescription(mid, title: 'Vault'), width: 380, textScale: 2);
    expect(find.byKey(const Key('description-info')), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('a settings row (StitchRow) follows the rule: long subtitle gets the (i), short one does not', (t) async {
    await t.runAsync(loadRealFonts);
    await _pump(
      t,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const StitchRow(key: Key('short-row'), icon: Icons.crop_free_rounded, title: 'Auto-rectify', subtitle: _short),
          StitchRow(key: const Key('long-row'), icon: Icons.crop_free_rounded, title: 'Auto-rectify', subtitle: _long),
        ],
      ),
      width: 360,
    );
    expect(find.descendant(of: find.byKey(const Key('short-row')), matching: find.byKey(const Key('description-info'))), findsNothing);
    expect(find.descendant(of: find.byKey(const Key('long-row')), matching: find.byKey(const Key('description-info'))), findsOneWidget);
    await closeScreen(t);
  });

  // Tools rows (PdfNovaToolRow) clamp to two lines and always have their (i); the copy audit keeps every description inside
  // those two lines in every language, so nothing the row shows is cut off.
  testWidgets('every tool description fits its two lines on a 360 px phone, in all six languages', (t) async {
    await t.runAsync(loadRealFonts);
    const textWidth = 360 - 2 * PSpace.margin - PSpace.md - 48 - 14 - 4 - 48; // card margin, padding, icon tile, gap, (i) button
    final tooLong = <String>[];
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final tool in allTools) {
        final painter = TextPainter(
          text: TextSpan(text: toolSubtitle(l, tool.id), style: PType.bodySm),
          maxLines: 2,
          textDirection: locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        )..layout(maxWidth: textWidth);
        if (painter.didExceedMaxLines) tooLong.add('${locale.languageCode}:${tool.id}');
      }
    }
    expect(tooLong, isEmpty);
  });
}
