import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/utilities/l10n_x.dart';
import '../premium/main_top_bar.dart';
import '../tools/tool_registry.dart';
import 'document_actions.dart';
import 'document_thumbnail.dart';

class _FilesQuery {
  const _FilesQuery({this.filter = DocFilter.all, this.sort = DocSort.recent, this.query = '', this.folderId, this.grid = false});
  final DocFilter filter;
  final DocSort sort;
  final String query;
  final String? folderId;
  final bool grid;

  _FilesQuery copyWith({DocFilter? filter, DocSort? sort, String? query, String? Function()? folderId, bool? grid}) =>
      _FilesQuery(filter: filter ?? this.filter, sort: sort ?? this.sort, query: query ?? this.query, folderId: folderId == null ? this.folderId : folderId(), grid: grid ?? this.grid);
}

class _FilesQueryNotifier extends Notifier<_FilesQuery> {
  @override
  _FilesQuery build() => const _FilesQuery();
  void set(_FilesQuery q) => state = q;
}

final _filesQueryProvider = NotifierProvider<_FilesQueryNotifier, _FilesQuery>(_FilesQueryNotifier.new);

final _filesProvider = StreamProvider.autoDispose<List<Document>>((ref) {
  final q = ref.watch(_filesQueryProvider);
  return ref.watch(documentRepositoryProvider).watch(filter: q.filter, sort: q.sort, query: q.query, folderId: q.folderId);
});
final _countsProvider = StreamProvider.autoDispose((ref) => ref.watch(documentRepositoryProvider).watchCounts());
final _foldersProvider = StreamProvider.autoDispose((ref) => ref.watch(documentRepositoryProvider).watchFolders());
final _folderCountsProvider = StreamProvider.autoDispose((ref) => ref.watch(documentRepositoryProvider).watchFolderCounts());
final _freeSpaceProvider = FutureProvider.autoDispose((ref) => PlatformBridge.instance.storageInfo());

class FilesScreen extends ConsumerStatefulWidget {
  const FilesScreen({super.key});
  @override
  ConsumerState<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends ConsumerState<FilesScreen> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      if (mounted) _set((q) => q.copyWith(query: v));
    });
  }

  void _set(_FilesQuery Function(_FilesQuery) f) => ref.read(_filesQueryProvider.notifier).set(f(ref.read(_filesQueryProvider)));

  String _sortLabel(DocSort s) {
    final l = context.l10n;
    return switch (s) {
      DocSort.recent => l.sortRecent,
      DocSort.oldest => l.sortOldest,
      DocSort.nameAz => l.sortNameAz,
      DocSort.nameZa => l.sortNameZa,
      DocSort.largest => l.sortLargest,
      DocSort.smallest => l.sortSmallest,
    };
  }

  Future<void> _pickSort() async {
    final l = context.l10n;
    final current = ref.read(_filesQueryProvider).sort;
    final s = await showPaperlySheet<DocSort>(
      context,
      builder: (ctx) => PaperlySheetBody(
        icon: Icons.swap_vert_rounded,
        title: l.filesSort,
        child: RadioGroup<DocSort>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(ctx, v),
          child: Column(
            children: [for (final s in DocSort.values) RadioListTile<DocSort>(value: s, title: Text(_sortLabel(s)))],
          ),
        ),
      ),
    );
    if (s != null) _set((q) => q.copyWith(sort: s));
  }

  Future<void> _addDocument() async {
    final l = context.l10n;
    final choice = await showPaperlySheet<String>(
      context,
      builder: (ctx) => PaperlySheetBody(
        title: l.filesAddDocument,
        child: Column(
          children: [
            ListTile(leading: const Icon(Icons.upload_file_rounded), title: Text(l.commonImportFromDevice), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'import')),
            ListTile(leading: const Icon(Icons.document_scanner_outlined), title: Text(l.toolScan), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'scan')),
            ListTile(leading: const Icon(Icons.photo_library_outlined), title: Text(l.toolImageToPdf), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'image_to_pdf')),
            ListTile(leading: const Icon(Icons.description_outlined), title: Text(l.toolTextToPdf), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'text_to_pdf')),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'import') {
      final docs = await importFromDevice(context, ref);
      final folder = ref.read(_filesQueryProvider).folderId;
      if (folder != null) {
        for (final d in docs) {
          await ref.read(documentRepositoryProvider).moveToFolder(d.id, folder);
        }
      }
    } else {
      await launchTool(context, ref, toolById(choice));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final q = ref.watch(_filesQueryProvider);
    final files = ref.watch(_filesProvider);
    final counts = ref.watch(_countsProvider).value ?? const {};
    final folders = ref.watch(_foldersProvider).value ?? const [];
    final folderCounts = ref.watch(_folderCountsProvider).value ?? const {};
    final free = ref.watch(_freeSpaceProvider).value?.free;
    final width = MediaQuery.sizeOf(context).width;

    final List<(DocFilter, String, IconData?)> filters = [
      (DocFilter.all, l.filterAll, null),
      (DocFilter.scans, l.filterScans, null),
      (DocFilter.converted, l.filterConverted, null),
      (DocFilter.signed, l.filterSigned, null),
      (DocFilter.favorites, l.filterFavorites, Icons.star_rounded),
    ];

    return Scaffold(
      appBar: MainTopBar(section: l.navFiles),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: width >= 840 ? 0 : 76),
        child: FloatingActionButton.extended(
          onPressed: _addDocument,
          backgroundColor: c.brandStrong,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          icon: const Icon(Icons.add_rounded),
          label: Text(l.filesAddDocument, style: PType.titleMd.copyWith(color: Colors.white)),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.md, PSpace.margin, 0),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Semantics(
                      header: true,
                      child: Text(l.filesTitle, style: PType.displayLg.copyWith(color: c.textPrimary, fontSize: 32)),
                    ),
                    const SizedBox(width: 10),
                    PaperlyTag(l.filesCount(counts[DocFilter.all] ?? 0), tone: TagTone.brand),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                      child: Row(
                        children: [
                          _ToggleIcon(icon: Icons.view_list_rounded, tooltip: l.filesListView, selected: !q.grid, onTap: () => _set((q) => q.copyWith(grid: false))),
                          _ToggleIcon(icon: Icons.grid_view_rounded, tooltip: l.filesGridView, selected: q.grid, onTap: () => _set((q) => q.copyWith(grid: true))),
                          Container(width: 1, height: 24, color: c.divider, margin: const EdgeInsets.symmetric(horizontal: 4)),
                          _ToggleIcon(icon: Icons.swap_vert_rounded, tooltip: l.filesSort, selected: false, onTap: _pickSort),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PSpace.md),
                PaperlySearchField(hint: l.filesSearchHint, controller: _search, onChanged: _onSearch, onFilter: _pickSort),
                const SizedBox(height: PSpace.md),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: PSpace.margin, vertical: 12),
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          (free == null ? l.commonOnDevice : l.filesDeviceStorage(formatBytes(free))).toUpperCase(),
                          style: PType.labelMd.copyWith(color: c.textSecondary, letterSpacing: 1, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.phonelink_lock_outlined, size: 18, color: c.successOn),
                      const SizedBox(width: 6),
                      Text(
                        l.filesLocalOnly,
                        style: PType.labelLg.copyWith(color: c.successOn, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PSpace.md),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                itemCount: filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final (f, label, icon) = filters[i];
                  return PaperlyFilterChip(
                    label: label,
                    icon: icon,
                    count: counts[f],
                    selected: q.filter == f,
                    onTap: () => _set((q) => q.copyWith(filter: f)),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
            sliver: SliverToBoxAdapter(
              child: PaperlySectionHeader(
                title: l.filesQuickFolders,
                caps: true,
                actionLabel: l.filesNewFolder,
                onAction: () async {
                  final name = await promptFolderName(context);
                  if (name != null) await ref.read(documentRepositoryProvider).createFolder(name);
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 132,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                children: [
                  _FolderCard(
                    name: l.filesAllFolders,
                    count: counts[DocFilter.all] ?? 0,
                    color: c.brand,
                    selected: q.folderId == null,
                    onTap: () => _set((q) => q.copyWith(folderId: () => null)),
                  ),
                  for (final (i, f) in folders.indexed)
                    _FolderCard(
                      name: f.name,
                      count: folderCounts[f.id] ?? 0,
                      color: [c.brand, c.success, c.iris, c.warning][i % 4],
                      selected: q.folderId == f.id,
                      onTap: () => _set((q) => q.copyWith(folderId: () => f.id)),
                      onLongPress: () async {
                        final ok = await showPaperlyConfirm(context, title: l.filesDeleteFolder, message: l.filesDeleteFolderBody, confirmLabel: l.commonDelete, destructive: true);
                        if (ok) {
                          await ref.read(documentRepositoryProvider).deleteFolder(f.id);
                          if (q.folderId == f.id) _set((q) => q.copyWith(folderId: () => null));
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(child: PaperlySectionHeader(title: l.filesRecentDocuments, caps: true)),
                  TextButton.icon(
                    onPressed: _pickSort,
                    icon: Icon(Icons.arrow_downward_rounded, size: 16, color: c.textTertiary),
                    label: Text(_sortLabel(q.sort), style: PType.labelLg.copyWith(color: c.textTertiary)),
                  ),
                ],
              ),
            ),
          ),
          files.when(
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: PaperlyErrorState(title: l.errTitle, message: failureMessage(l, e)),
            ),
            data: (list) {
              if (list.isEmpty) {
                return SliverToBoxAdapter(
                  child: SizedBox(
                    child: q.query.isNotEmpty
                        ? PaperlyEmptyState(icon: Icons.search_off_rounded, title: l.filesNoResultsTitle, message: l.filesNoResultsBody(q.query))
                        : PaperlyEmptyState(
                            icon: Icons.folder_open_outlined,
                            title: l.filesEmptyTitle,
                            message: l.filesEmptyBody,
                            actions: [PaperlyPrimaryButton(label: l.commonImportFromDevice, icon: Icons.upload_file_rounded, expand: false, onPressed: () => importFromDevice(context, ref))],
                          ),
                  ),
                );
              }
              if (q.grid) {
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, 160),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 200, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .72),
                    itemCount: list.length,
                    itemBuilder: (_, i) => PaperlyDocumentCard(
                      title: list[i].displayName,
                      meta: documentMeta(context, list[i]),
                      thumbnail: DocumentThumbnail(doc: list[i]),
                      favorite: list[i].favorite,
                      onTap: () => openDocument(context, list[i]),
                      onMore: () => showDocumentActions(context, ref, list[i]),
                      moreTooltip: l.viewerMore,
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, 160),
                sliver: SliverList.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: PSpace.gutterSm),
                  itemBuilder: (_, i) => DocumentListRow(doc: list[i]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ToggleIcon extends StatelessWidget {
  const _ToggleIcon({required this.icon, required this.tooltip, required this.selected, required this.onTap});
  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        label: tooltip,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PRadius.input),
          child: AnimatedContainer(
            duration: PMotion.fast,
            width: 48,
            height: 44,
            decoration: BoxDecoration(color: selected ? c.card : Colors.transparent, borderRadius: BorderRadius.circular(PRadius.input), boxShadow: selected ? PShadow.card(c) : null),
            child: Icon(icon, color: selected ? c.brand : c.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({required this.name, required this.count, required this.color, required this.onTap, this.selected = false, this.onLongPress});
  final String name;
  final int count;
  final Color color;
  final VoidCallback onTap;
  final bool selected;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(right: 12, bottom: 8),
      child: SizedBox(
        width: 180,
        child: PaperlyCard(
          onTap: onTap,
          onLongPress: onLongPress,
          selected: selected,
          semanticLabel: '$name, ${l.filesFolderFiles(count)}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PaperlyIconTile(icon: Icons.folder_outlined, color: color, size: 40),
                  const Spacer(),
                  Text(l.filesFolderFiles(count), style: PType.labelMd.copyWith(color: c.textTertiary)),
                ],
              ),
              const Spacer(),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PType.titleMd.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
