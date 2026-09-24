import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../tools/tool_registry.dart';

/// Global search over the library (names, tags, categories) and the tool catalog.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final q = _q.trim().toLowerCase();
    final tools = q.isEmpty ? const <ToolDef>[] : allTools.where((t) => toolTitle(l, t.id).toLowerCase().contains(q) || toolSubtitle(l, t.id).toLowerCase().contains(q)).take(6).toList();
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, PSpace.margin, 8),
            child: Row(children: [
              PaperlyIconButton(icon: Icons.arrow_back_rounded, tooltip: MaterialLocalizations.of(context).backButtonTooltip, onPressed: () => Navigator.pop(context), color: c.textPrimary),
              Expanded(child: PaperlySearchField(hint: l.homeSearchHint, autofocus: true, onChanged: (v) => setState(() => _q = v))),
            ]),
          ),
          Expanded(
            child: q.isEmpty
                ? PaperlyEmptyState(icon: Icons.search_rounded, title: l.homeSearchHint)
                : StreamBuilder<List<Document>>(
                    stream: ref.watch(documentRepositoryProvider).watch(query: _q),
                    builder: (context, snap) {
                      final docs = snap.data ?? const <Document>[];
                      if (docs.isEmpty && tools.isEmpty && snap.hasData) {
                        return PaperlyEmptyState(icon: Icons.search_off_rounded, title: l.filesNoResultsTitle, message: l.filesNoResultsBody(_q));
                      }
                      return ListView(padding: const EdgeInsets.all(PSpace.margin), children: [
                        if (docs.isNotEmpty) ...[
                          PaperlySectionHeader(title: l.navFiles, caps: true, count: docs.length),
                          for (final d in docs) Padding(padding: const EdgeInsets.only(bottom: PSpace.gutterSm), child: DocumentListRow(doc: d)),
                          const SizedBox(height: PSpace.md),
                        ],
                        if (tools.isNotEmpty) ...[
                          PaperlySectionHeader(title: l.navTools, caps: true, count: tools.length),
                          for (final t in tools)
                            Padding(
                              padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                              child: PaperlyToolRow(
                                icon: t.icon,
                                color: t.color,
                                title: toolTitle(l, t.id),
                                subtitle: toolSubtitle(l, t.id),
                                enabled: availabilityOf(t) == ToolAvailability.ready,
                                disabledReason: availabilityOf(t) == ToolAvailability.needsBackend ? l.toolDisabledNeedsBackend : l.toolDisabledNotReady,
                                onTap: () => launchTool(context, ref, t),
                              ),
                            ),
                        ],
                      ]);
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
