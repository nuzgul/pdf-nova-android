import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import 'feedback.dart';
import 'tokens.dart';

/// The one description rule of Settings and Tools (owner, round 9 #28): at most [maxLines] (2) visible lines. When the
/// text needs more, it ends with an ellipsis and an (i) button opens the full text in the same bottom sheet the Tools
/// info uses ([showPdfNovaSheet] + [PdfNovaSheetBody]); a text that fits shows no icon. [title] heads the sheet.
class ClampedDescription extends StatelessWidget {
  const ClampedDescription(this.text, {super.key, required this.title, this.style, this.icon, this.maxLines = 2});
  final String text;
  final String title;
  final TextStyle? style;
  final IconData? icon; // the sheet's icon (the row's icon)
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final style = this.style ?? PType.bodySm.copyWith(color: c.textSecondary);
    final label = Text(text, maxLines: maxLines, overflow: TextOverflow.ellipsis, style: style);
    return LayoutBuilder(
      builder: (context, box) {
        // Measured as Text lays it out; the icon only narrows the text, so a text that is clamped stays clamped.
        final painter = TextPainter(
          text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
          maxLines: maxLines,
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
        )..layout(maxWidth: box.maxWidth);
        if (!painter.didExceedMaxLines) return label;
        final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
        final tooltip = l?.toolInfoFor(title) ?? MaterialLocalizations.of(context).moreButtonTooltip;
        return Row(
          children: [
            Expanded(child: label),
            Semantics(
              container: true,
              child: IconButton(
                key: const Key('description-info'),
                tooltip: tooltip,
                icon: Icon(Icons.info_outline_rounded, size: 18, color: c.textTertiary),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                padding: EdgeInsets.zero,
                onPressed: () => showDescriptionSheet(context, title: title, text: text, icon: icon),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The full text of a clamped description (and any other short explanation) in the shared info sheet.
Future<void> showDescriptionSheet(BuildContext context, {required String title, required String text, IconData? icon}) => showPdfNovaSheet<void>(
  context,
  builder: (_) => PdfNovaSheetBody(icon: icon, title: title, message: text),
);
