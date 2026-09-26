import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/document_actions.dart';
import 'tool_registry.dart';

/// Full description of a tool (falls back to its short one).
String toolAbout(AppLocalizations l, String id) {
  final s = l.toolAbout(id);
  return s.isEmpty ? toolSubtitle(l, id) : s;
}

/// What a tool does, a typical use and an "Open tool" button. Tool cards open it from their info button and on
/// long-press; a normal tap still launches the tool.
Future<void> showToolInfo(BuildContext context, WidgetRef ref, ToolDef tool) {
  final l = context.l10n;
  final availability = availabilityOf(tool);
  final ready = availability == ToolAvailability.ready;
  return showPaperlySheet<void>(
    context,
    builder: (ctx) {
      final c = ctx.pc;
      final use = l.toolUseCase(tool.id);
      return PaperlySheetBody(
        icon: tool.icon,
        iconColor: tool.color,
        title: toolTitle(l, tool.id),
        message: toolAbout(l, tool.id),
        child: use.isEmpty
            ? null
            : Container(
                padding: const EdgeInsets.all(PSpace.md),
                decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, size: 18, color: c.brand),
                        const SizedBox(width: 8),
                        Text(
                          l.toolTypicalUse,
                          style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(use, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
        primary: PaperlyPrimaryButton(
          label: ready ? l.toolOpen : (availability == ToolAvailability.needsBackend ? l.toolDisabledNeedsBackend : l.toolDisabledNotReady),
          icon: ready ? Icons.arrow_forward_rounded : null,
          onPressed: ready
              ? () {
                  Navigator.pop(ctx);
                  launchTool(context, ref, tool);
                }
              : null,
        ),
      );
    },
  );
}
