import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';

/// Settings information sheet, easy to scan: "What it does" (short bullets), "Current status" (one line with its
/// tone) and "What is required" (bullets, only when something is missing or needed).
Future<void> showStructuredInfo(
  BuildContext context, {
  required IconData icon,
  required String title,
  required List<String> what,
  required String status,
  StitchBadgeTone tone = StitchBadgeTone.neutral,
  List<String> required = const [],
  Widget? action,
}) => showPdfNovaSheet<void>(
  context,
  builder: (ctx) {
    final l = ctx.l10n;
    final c = ctx.pc;
    Widget head(String t) => Padding(
      padding: const EdgeInsets.only(top: PSpace.md, bottom: 6),
      child: Text(t.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
    );
    Widget bullet(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(t, style: PType.bodyMd.copyWith(color: c.textPrimary)),
          ),
        ],
      ),
    );
    return PdfNovaSheetBody(
      icon: icon,
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head(l.infoWhat),
          for (final w in what) bullet(w),
          head(l.infoStatus),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StitchBadge(status, tone: tone),
          ),
          if (required.isNotEmpty) ...[head(l.infoRequired), for (final r in required) bullet(r)],
          if (action != null) ...[const SizedBox(height: PSpace.md), action],
        ],
      ),
      primary: PdfNovaSecondaryButton(label: l.commonClose, onPressed: () => Navigator.pop(ctx)),
    );
  },
);
