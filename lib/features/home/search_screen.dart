import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../tools/tool_info_sheet.dart';
import '../tools/tool_registry.dart';
import '../tools/tool_search.dart';

/// Unified search (Home, Files and Tools top bars all open it): tools first and instant, then library files
/// (name, tags, category) debounced so typing doesn't re-query the database on every keystroke.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  static const _debounce = Duration(milliseconds: 200);
  String _q = '';
  String _fileQ = '';
  Stream<List<Document>>? _files;
  Timer? _timer;

  void _onChanged(String v) {
    setState(() => _q = v);
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      if (!mounted) return;
      setState(() {
        _fileQ = v.trim();
        _files = _fileQ.isEmpty ? null : ref.read(documentRepositoryProvider).watch(query: _fileQ);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final q = _q.trim();
    final tools = q.isEmpty ? const <ToolDef>[] : searchTools(l, q).take(8).toList();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, PSpace.margin, 8),
              child: Row(
                children: [
                  PaperlyIconButton(icon: Icons.arrow_back_rounded, tooltip: MaterialLocalizations.of(context).backButtonTooltip, onPressed: () => Navigator.pop(context), color: c.textPrimary),
                  Expanded(
                    child: PaperlySearchField(hint: l.homeSearchHint, autofocus: true, onChanged: _onChanged),
                  ),
                ],
              ),
            ),
            Expanded(
              child: q.isEmpty
                  ? PaperlyEmptyState(icon: Icons.search_rounded, title: l.homeSearchHint)
                  : StreamBuilder<List<Document>>(
                      stream: _files,
                      builder: (context, snap) {
                        final settled = _fileQ == q && (_files == null || snap.hasData);
                        final docs = _fileQ == q ? snap.data ?? const <Document>[] : const <Document>[];
                        if (docs.isEmpty && tools.isEmpty && settled) {
                          return PaperlyEmptyState(icon: Icons.search_off_rounded, title: l.filesNoResultsTitle, message: l.filesNoResultsBody(q));
                        }
                        return ListView(
                          padding: const EdgeInsets.all(PSpace.margin),
                          children: [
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
                                    infoTooltip: l.toolInfoFor(toolTitle(l, t.id)),
                                    onInfo: () => showToolInfo(context, ref, t),
                                    onTap: () => launchTool(context, ref, t),
                                  ),
                                ),
                              const SizedBox(height: PSpace.md),
                            ],
                            if (docs.isNotEmpty) ...[
                              PaperlySectionHeader(title: l.navFiles, caps: true, count: docs.length),
                              for (final d in docs)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                                  child: DocumentListRow(doc: d),
                                ),
                            ],
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
