import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../core/files/document_repository.dart';
import '../../core/search/search_text.dart';
import '../files/document_actions.dart';
import '../files/files_screen.dart' show showFilesFolder;
import '../files/quick_folders.dart';
import '../tools/tool_info_sheet.dart';
import '../tools/tool_registry.dart';
import '../tools/tool_search.dart';

/// Unified search (Home, Files and Tools top bars all open it): tools, folders (quick folders and the user's),
/// scans, then other documents. Documents match on name, tags, category and where they came from ("scan",
/// "signed"…, in the UI language); the library query is debounced so typing doesn't re-query on every keystroke.
final _foldersProvider = StreamProvider.autoDispose((ref) => ref.watch(documentRepositoryProvider).watchFolders());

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
        _files = _fileQ.isEmpty ? null : ref.read(documentRepositoryProvider).watch();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _folderRow(IconData icon, Color color, String name, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
    child: PaperlyCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: PSpace.md, vertical: 10),
      child: Row(
        children: [
          PaperlyIconTile(icon: icon, color: color, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PType.titleMd),
          ),
          Icon(Icons.chevron_right_rounded, color: context.pc.disabled),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final q = _q.trim();
    final tools = q.isEmpty ? const <ToolDef>[] : searchTools(l, q).take(8).toList();
    final tokens = queryTokens(q);
    final folders = q.isEmpty
        ? const <Folder>[]
        : [
            for (final f in ref.watch(_foldersProvider).value ?? const <Folder>[])
              if (matchesAll(tokens, [f.name])) f,
          ];
    final quick = q.isEmpty
        ? const <QuickFolder>[]
        : [
            for (final f in QuickFolder.values)
              if (matchesAll(tokens, [f.label(l)])) f,
          ];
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
                        final docs = _fileQ == q
                            ? [
                                for (final d in snap.data ?? const <Document>[])
                                  if (matchesAll(tokens, [d.displayName, d.tags, d.category ?? '', categoryLabel(l, d.category), sourceLabel(l, d.sourceType)])) d,
                              ]
                            : const <Document>[];
                        final scans = docs.where((d) => d.sourceType == SourceType.scan.name).toList();
                        final others = docs.where((d) => d.sourceType != SourceType.scan.name).toList();
                        if (docs.isEmpty && tools.isEmpty && folders.isEmpty && quick.isEmpty && settled) {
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
                            if (quick.isNotEmpty || folders.isNotEmpty) ...[
                              PaperlySectionHeader(title: l.searchFolders, caps: true, count: quick.length + folders.length),
                              for (final f in quick) _folderRow(f.icon, f.color, f.label(l), () => showFilesFolder(context, ref, quick: f)),
                              for (final f in folders) _folderRow(Icons.folder_outlined, c.iris, f.name, () => showFilesFolder(context, ref, folderId: f.id)),
                              const SizedBox(height: PSpace.md),
                            ],
                            for (final (title, list) in [(l.filterScans, scans), (l.searchDocuments, others)])
                              if (list.isNotEmpty) ...[
                                PaperlySectionHeader(title: title, caps: true, count: list.length),
                                for (final d in list)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                                    child: DocumentListRow(doc: d),
                                  ),
                                const SizedBox(height: PSpace.md),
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
