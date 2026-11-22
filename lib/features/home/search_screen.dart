import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../core/files/document_repository.dart';
import '../../core/search/search_history.dart';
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
/// With an empty query it lists the recent searches (typed words, opened tools and documents), kept on the phone.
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
  final _field = TextEditingController();
  final _focus = FocusNode();
  Animation<double>? _route;
  late final _store = SearchHistoryStore(ref.read(settingsRepositoryProvider));
  List<RecentSearch> _recent = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // N3: the keyboard opens once Home's search bar has finished morphing into this field, not mid-flight.
    if (_route != null) return;
    _route = ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    if (_route!.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusField());
    } else {
      _route!.addStatusListener(_focusWhenShown);
    }
  }

  void _focusWhenShown(AnimationStatus s) {
    if (s != AnimationStatus.completed) return;
    _route?.removeStatusListener(_focusWhenShown);
    _focusField();
  }

  /// Asks for the keyboard until the field holds it. When the route's animation completes, the field is still inside
  /// the Hero that is landing (set aside for that frame, where a focus request does nothing): asked once, the field
  /// never got the keyboard and had to be tapped (audit 2026-11-21, found on the emulator).
  void _focusField([int tries = 4]) {
    if (!mounted || _focus.hasFocus) return;
    _focus.requestFocus();
    if (tries == 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusField(tries - 1));
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void initState() {
    super.initState();
    _store.load().then((h) {
      if (mounted) setState(() => _recent = h);
    });
  }

  void _setRecent(List<RecentSearch> list) {
    setState(() => _recent = list);
    _store.save(list);
  }

  /// Remembers what led to a result: the words typed, then the tool or document that was opened.
  void _remember(RecentSearch item) {
    var list = _recent;
    final q = _q.trim();
    if (q.isNotEmpty) list = addRecent(list, RecentSearch(RecentKind.query, q));
    if (item.kind != RecentKind.query || item.value != q) list = addRecent(list, item);
    _setRecent(list);
  }

  void _searchAgain(String q) {
    _field.text = q;
    _field.selection = TextSelection.collapsed(offset: q.length);
    _onChanged(q);
  }

  Future<void> _openRecent(RecentSearch r) async {
    switch (r.kind) {
      case RecentKind.query:
        _searchAgain(r.value);
      case RecentKind.tool:
        final t = allTools.where((t) => t.id == r.value).firstOrNull;
        if (t == null) return _setRecent([..._recent]..remove(r));
        _setRecent(addRecent(_recent, r));
        launchTool(context, ref, t);
      case RecentKind.document:
        final d = await ref.read(documentRepositoryProvider).byId(r.value);
        if (!mounted) return;
        if (d == null) {
          // Deleted since: search for its name instead.
          _setRecent([..._recent]..remove(r));
          return _searchAgain(r.label ?? '');
        }
        _setRecent(addRecent(_recent, r));
        openDocument(context, d);
    }
  }

  Widget _recentList(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    if (_recent.isEmpty) return PdfNovaEmptyState(icon: Icons.search_rounded, title: l.homeSearchHint);
    return ListView(
      padding: const EdgeInsets.all(PSpace.margin),
      children: [
        Row(
          children: [
            Expanded(child: PdfNovaSectionHeader(title: l.searchRecent, caps: true)),
            TextButton(key: const Key('clearSearchHistory'), onPressed: () => _setRecent(const []), child: Text(l.searchClearHistory)),
          ],
        ),
        for (final r in _recent)
          Builder(
            builder: (context) {
              final tool = r.kind == RecentKind.tool ? allTools.where((t) => t.id == r.value).firstOrNull : null;
              final label = switch (r.kind) {
                RecentKind.query => r.value,
                RecentKind.tool => tool == null ? r.value : toolTitle(l, tool.id),
                RecentKind.document => r.label ?? r.value,
              };
              final (icon, color) = switch (r.kind) {
                RecentKind.query => (Icons.history_rounded, c.textSecondary),
                RecentKind.tool => (tool?.icon ?? Icons.handyman_outlined, tool?.color ?? c.brand),
                RecentKind.document => (Icons.picture_as_pdf_outlined, c.error),
              };
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.card),
                  onTap: () => _openRecent(r),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(PRadius.sm)),
                          child: Icon(icon, size: 20, color: color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.bodyMd.copyWith(color: c.textPrimary),
                          ),
                        ),
                        IconButton(
                          tooltip: l.searchRemoveItem(label),
                          icon: Icon(Icons.close_rounded, size: 18, color: c.textTertiary),
                          onPressed: () => _setRecent([..._recent]..remove(r)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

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
    _route?.removeStatusListener(_focusWhenShown);
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  Widget _folderRow(IconData icon, Color color, String name, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
    child: PdfNovaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: PSpace.md, vertical: 10),
      child: Row(
        children: [
          PdfNovaIconTile(icon: icon, color: color, size: 40),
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
              padding: const EdgeInsetsDirectional.fromSTEB(8, 8, PSpace.margin, 8),
              child: Row(
                children: [
                  PdfNovaIconButton(icon: Icons.arrow_back_rounded, tooltip: MaterialLocalizations.of(context).backButtonTooltip, onPressed: () => Navigator.pop(context), color: c.textPrimary),
                  Expanded(
                    child: PdfNovaSearchHero(
                      child: PdfNovaSearchField(
                        hint: l.homeSearchHint,
                        controller: _field,
                        focusNode: _focus,
                        onChanged: _onChanged,
                        onSubmitted: (v) {
                          if (v.trim().isNotEmpty) _setRecent(addRecent(_recent, RecentSearch(RecentKind.query, v.trim())));
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: q.isEmpty
                  ? _recentList(context)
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
                          return PdfNovaEmptyState(icon: Icons.search_off_rounded, title: l.filesNoResultsTitle, message: l.filesNoResultsBody(q));
                        }
                        return ListView(
                          padding: const EdgeInsets.all(PSpace.margin),
                          children: [
                            if (tools.isNotEmpty) ...[
                              PdfNovaSectionHeader(title: l.navTools, caps: true, count: tools.length),
                              for (final t in tools)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                                  child: PdfNovaToolRow(
                                    icon: t.icon,
                                    color: t.color,
                                    title: toolTitle(l, t.id),
                                    subtitle: toolSubtitle(l, t.id),
                                    enabled: availabilityOf(t) == ToolAvailability.ready,
                                    disabledReason: availabilityOf(t) == ToolAvailability.needsBackend ? l.toolDisabledNeedsBackend : l.toolDisabledNotReady,
                                    infoTooltip: l.toolInfoFor(toolTitle(l, t.id)),
                                    onInfo: () => showToolInfo(context, ref, t),
                                    onTap: () {
                                      _remember(RecentSearch(RecentKind.tool, t.id));
                                      launchTool(context, ref, t);
                                    },
                                  ),
                                ),
                              const SizedBox(height: PSpace.md),
                            ],
                            if (quick.isNotEmpty || folders.isNotEmpty) ...[
                              PdfNovaSectionHeader(title: l.searchFolders, caps: true, count: quick.length + folders.length),
                              for (final f in quick)
                                _folderRow(f.icon, f.color, f.label(l), () {
                                  _remember(RecentSearch(RecentKind.query, q));
                                  showFilesFolder(context, ref, quick: f);
                                }),
                              for (final f in folders)
                                _folderRow(Icons.folder_outlined, c.iris, f.name, () {
                                  _remember(RecentSearch(RecentKind.query, q));
                                  showFilesFolder(context, ref, folderId: f.id);
                                }),
                              const SizedBox(height: PSpace.md),
                            ],
                            for (final (title, list) in [(l.filterScans, scans), (l.searchDocuments, others)])
                              if (list.isNotEmpty) ...[
                                PdfNovaSectionHeader(title: title, caps: true, count: list.length),
                                for (final d in list)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                                    child: DocumentListRow(
                                      doc: d,
                                      onTap: () {
                                        _remember(RecentSearch(RecentKind.document, d.id, label: d.displayName));
                                        openDocument(context, d);
                                      },
                                    ),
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
