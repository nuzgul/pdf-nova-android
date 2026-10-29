import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/utilities/l10n_x.dart';
import '../cloud/cloud_browser_screen.dart' show importFromCloudDrive;
import '../premium/main_top_bar.dart';
import '../tools/tool_registry.dart';
import 'cloud_storage_screen.dart';
import 'document_actions.dart';
import 'document_thumbnail.dart';
import 'quick_folders.dart';

class _FilesQuery {
  const _FilesQuery({this.filter = DocFilter.all, this.sort = DocSort.recent, this.query = '', this.folderId, this.quick, this.grid = false});
  final DocFilter filter;
  final DocSort sort;
  final String query;
  final String? folderId;
  final QuickFolder? quick; // a category quick folder (Receipts, Tax & Fiscal, Contracts)
  final bool grid;

  _FilesQuery copyWith({DocFilter? filter, DocSort? sort, String? query, String? Function()? folderId, QuickFolder? Function()? quick, bool? grid}) => _FilesQuery(
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    query: query ?? this.query,
    folderId: folderId == null ? this.folderId : folderId(),
    quick: quick == null ? this.quick : quick(),
    grid: grid ?? this.grid,
  );

  /// Selects one folder view: a user folder, a quick folder, or everything (all null).
  _FilesQuery show({String? folderId, QuickFolder? quick}) =>
      copyWith(folderId: () => folderId, quick: () => quick?.filter == null ? quick : null, filter: quick?.filter ?? (folderId == null && quick == null ? DocFilter.all : filter));
}

class _FilesQueryNotifier extends Notifier<_FilesQuery> {
  @override
  _FilesQuery build() => const _FilesQuery();
  void set(_FilesQuery q) => state = q;
}

final _filesQueryProvider = NotifierProvider<_FilesQueryNotifier, _FilesQuery>(_FilesQueryNotifier.new);

final _filesProvider = StreamProvider.autoDispose<List<Document>>((ref) {
  final q = ref.watch(_filesQueryProvider);
  final docs = ref.watch(documentRepositoryProvider).watch(filter: q.filter, sort: q.sort, query: q.query, folderId: q.folderId);
  return q.quick == null ? docs : docs.map((l) => l.where(q.quick!.contains).toList());
});
final _allDocsProvider = StreamProvider.autoDispose((ref) => ref.watch(documentRepositoryProvider).watch());

/// Opens the Files tab on a folder (from Search): a user folder, or a quick folder.
void showFilesFolder(BuildContext context, WidgetRef ref, {String? folderId, QuickFolder? quick}) {
  final n = ref.read(_filesQueryProvider.notifier);
  n.set(ref.read(_filesQueryProvider).show(folderId: folderId, quick: quick));
  context.go('/files');
}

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
  int _recentShown = 5; // Recent: 5 first, "Show more" adds 10 (owner, round 8 #15)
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
    final s = await showPdfNovaSheet<DocSort>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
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
    final choice = await showPdfNovaSheet<String>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        title: l.filesAddDocument,
        child: Column(
          children: [
            ListTile(leading: const Icon(Icons.upload_file_rounded), title: Text(l.commonImportFromDevice), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'import')),
            ListTile(leading: const Icon(Icons.document_scanner_outlined), title: Text(l.toolScan), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'scan')),
            ListTile(leading: const Icon(Icons.photo_library_outlined), title: Text(l.toolImageToPdf), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'image_to_pdf')),
            ListTile(leading: const Icon(Icons.description_outlined), title: Text(l.toolTextToPdf), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'text_to_pdf')),
            ListTile(leading: const Icon(Icons.cloud_download_outlined), title: Text(l.cloudFromDrive), minTileHeight: 56, onTap: () => Navigator.pop(ctx, 'cloud')),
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
    } else if (choice == 'cloud') {
      await importFromCloudDrive(context, ref);
    } else {
      await launchTool(context, ref, toolById(choice));
    }
  }

  Future<void> _newFolder() async {
    final name = await promptFolderName(context);
    if (name != null) await ref.read(documentRepositoryProvider).createFolder(name);
  }

  Future<void> _deleteFolder(Folder f) async {
    final l = context.l10n;
    final ok = await showPdfNovaConfirm(context, title: l.filesDeleteFolder, message: l.filesDeleteFolderBody, confirmLabel: l.commonDelete, destructive: true);
    if (!ok) return;
    await ref.read(documentRepositoryProvider).deleteFolder(f.id);
    if (ref.read(_filesQueryProvider).folderId == f.id) _set((q) => q.show());
  }

  /// Every folder in one list: all files, the quick folders and the user's folders, with their file counts.
  Future<void> _showAllFolders(List<Folder> folders, Map<String, int> folderCounts, List<Document> all) async {
    final l = context.l10n;
    final c = context.pc;
    Widget tile(BuildContext ctx, IconData icon, Color color, String name, int count, _FilesQuery Function(_FilesQuery) select, {VoidCallback? onLongPress}) => ListTile(
      minTileHeight: 56,
      leading: PdfNovaIconTile(icon: icon, color: color, size: 36),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(l.filesFolderFiles(count), style: PType.labelMd.copyWith(color: c.textTertiary)),
      onTap: () {
        _set(select);
        Navigator.pop(ctx);
      },
      onLongPress: onLongPress,
    );
    await showPdfNovaSheet<void>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.folder_copy_outlined,
        title: l.filesAllFoldersTitle,
        child: Column(
          children: [
            tile(ctx, Icons.folder_copy_outlined, c.brand, l.filesAllFolders, all.length, (q) => q.show()),
            for (final f in QuickFolder.values) tile(ctx, f.icon, f.color, f.label(l), all.where(f.contains).length, (q) => q.show(quick: f)),
            for (final f in folders)
              tile(
                ctx,
                Icons.folder_outlined,
                c.iris,
                f.name,
                folderCounts[f.id] ?? 0,
                (q) => q.show(folderId: f.id),
                onLongPress: () {
                  Navigator.pop(ctx);
                  _deleteFolder(f);
                },
              ),
          ],
        ),
        primary: PdfNovaSecondaryButton(
          label: l.filesNewFolder,
          icon: Icons.create_new_folder_outlined,
          onPressed: () {
            Navigator.pop(ctx);
            _newFolder();
          },
        ),
      ),
    );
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
    final all = ref.watch(_allDocsProvider).value ?? const <Document>[];
    final free = ref.watch(_freeSpaceProvider).value?.free;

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
        // Over the glass dock while the page runs under it: the page's bottom padding is the dock's real height (68 dp
        // plus the phone's navigation area, ~48 dp with 3 buttons), 0 while an ad slot sits above the dock.
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: FloatingActionButton.extended(
          onPressed: _addDocument,
          backgroundColor: c.brandStrong,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          icon: const Icon(Icons.add_rounded),
          label: Text(l.filesAddDocument, style: PType.titleMd.copyWith(color: Colors.white)),
        ),
      ),
      body: PdfNovaBackdrop(
        style: DecorStyle.files,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.md, PSpace.margin, 0),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Semantics(
                                header: true,
                                child: PdfNovaFitText(l.filesTitle, minScale: .7, style: PType.displayLg.copyWith(color: c.textPrimary, fontSize: 32)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(child: PdfNovaTag(l.filesCount(counts[DocFilter.all] ?? 0), tone: TagTone.brand)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Sort lives in the search field and above the list; the header keeps room for its title.
                      PdfNovaViewToggle(
                        grid: q.grid,
                        onChanged: (g) => _set((q) => q.copyWith(grid: g)),
                        listTooltip: l.filesListView,
                        gridTooltip: l.filesGridView,
                      ),
                    ],
                  ),
                  const SizedBox(height: PSpace.md),
                  PdfNovaSearchField(hint: l.filesSearchHint, controller: _search, onChanged: _onSearch, onFilter: _pickSort),
                  const SizedBox(height: PSpace.md),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: PSpace.margin, vertical: 12),
                    decoration: PdfNovaSurface.of(c),
                    // Wrap: at large font scales "Local only" moves to its own line instead of cutting the free space (QA-001).
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                (free == null ? l.commonOnDevice : l.filesDeviceStorage(formatBytes(free))).toUpperCase(),
                                style: PType.labelMd.copyWith(color: c.textSecondary, letterSpacing: 1, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.phonelink_lock_outlined, size: 18, color: c.successOn),
                            const SizedBox(width: 6),
                            Text(
                              l.filesLocalOnly,
                              style: PType.labelLg.copyWith(color: c.successOn, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PSpace.md),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: PdfNovaHScroll(
                padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                spacing: 10,
                children: [
                  for (final (f, label, icon) in filters)
                    PdfNovaFilterChip(
                      label: label,
                      icon: icon,
                      count: counts[f],
                      selected: q.filter == f && q.quick == null,
                      onTap: () => _set((q) => q.copyWith(filter: f, quick: () => null)),
                    ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
              sliver: SliverToBoxAdapter(
                child: PdfNovaSectionHeader(title: l.filesQuickFolders, caps: true, actionLabel: l.filesViewAll, onAction: () => _showAllFolders(folders, folderCounts, all)),
              ),
            ),
            SliverToBoxAdapter(
              child: PdfNovaHScroll(
                padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, 8),
                spacing: 10,
                children: [
                  _FolderCard(
                    name: l.filesAllFolders,
                    icon: Icons.folder_copy_outlined,
                    count: counts[DocFilter.all] ?? 0,
                    color: c.brand,
                    selected: q.folderId == null && q.quick == null && q.filter == DocFilter.all,
                    onTap: () => _set((q) => q.show()),
                  ),
                  for (final f in QuickFolder.values)
                    _FolderCard(
                      name: f.label(l),
                      icon: f.icon,
                      count: all.where(f.contains).length,
                      color: f.color,
                      selected: q.folderId == null && (f.filter == null ? q.quick == f : q.quick == null && q.filter == f.filter),
                      onTap: () => _set((q) => q.show(quick: f)),
                    ),
                  for (final (i, f) in folders.indexed)
                    _FolderCard(
                      name: f.name,
                      icon: Icons.folder_outlined,
                      count: folderCounts[f.id] ?? 0,
                      color: [c.brand, c.success, c.iris, c.warning][i % 4],
                      selected: q.folderId == f.id,
                      onTap: () => _set((q) => q.show(folderId: f.id)),
                      onLongPress: () => _deleteFolder(f),
                    ),
                  _FolderCard(name: l.filesNewFolder, icon: Icons.create_new_folder_outlined, color: c.textSecondary, onTap: _newFolder),
                ],
              ),
            ),
            // Pro cloud drives, below the local library (local files stay primary).
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    PdfNovaSectionHeader(title: l.filesCloudDrives, caps: true, actionLabel: l.cloudManage, onAction: () => context.push('/cloud')),
                    const CloudDrivesSection(),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(child: PdfNovaSectionHeader(title: l.filesRecentDocuments, caps: true)),
                    Flexible(
                      child: TextButton.icon(
                        onPressed: _pickSort,
                        icon: Icon(Icons.arrow_downward_rounded, size: 16, color: c.textTertiary),
                        label: PdfNovaFitText(_sortLabel(q.sort), style: PType.labelLg.copyWith(color: c.textTertiary)),
                      ),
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
                child: PdfNovaErrorState(title: l.errTitle, message: failureMessage(l, e)),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return SliverToBoxAdapter(
                    child: SizedBox(
                      child: q.query.isNotEmpty
                          ? PdfNovaEmptyState(icon: Icons.search_off_rounded, title: l.filesNoResultsTitle, message: l.filesNoResultsBody(q.query))
                          : PdfNovaEmptyState(
                              icon: Icons.folder_open_outlined,
                              title: l.filesEmptyTitle,
                              message: l.filesEmptyBody,
                              // No second add button here: the floating Add document is the one add action, above the
                              // navigation (this one ended up half under it; owner, round 8 #14).
                            ),
                    ),
                  );
                }
                final shown = list.length < _recentShown ? list.length : _recentShown;
                final showMore = list.length > shown
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: PSpace.sm),
                          child: Center(
                            child: TextButton.icon(
                              key: const Key('files-show-more'),
                              onPressed: () => setState(() => _recentShown += 10),
                              icon: const Icon(Icons.expand_more_rounded),
                              label: Text(l.filesShowMore),
                            ),
                          ),
                        ),
                      )
                    : null;
                if (q.grid) {
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, MediaQuery.paddingOf(context).bottom + 88),
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        SliverGrid.builder(
                          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 200, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .72),
                          itemCount: shown,
                          itemBuilder: (_, i) => PdfNovaDocumentCard(
                            title: list[i].displayName,
                            meta: documentMeta(context, list[i]),
                            thumbnail: DocumentThumbnail(doc: list[i]),
                            favorite: list[i].favorite,
                            onTap: () => openDocument(context, list[i]),
                            onMore: () => showDocumentActions(context, ref, list[i]),
                            moreTooltip: l.viewerMore,
                          ),
                        ),
                        ?showMore,
                      ],
                    ),
                  );
                }
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, MediaQuery.paddingOf(context).bottom + 88),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverList.separated(
                        itemCount: shown,
                        separatorBuilder: (_, _) => const SizedBox(height: PSpace.gutterSm),
                        itemBuilder: (_, i) => DocumentListRow(doc: list[i]),
                      ),
                      ?showMore,
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact folder card: icon, name, and the number of files (none for "New folder").
class _FolderCard extends StatelessWidget {
  const _FolderCard({required this.name, required this.icon, required this.color, required this.onTap, this.count, this.selected = false, this.onLongPress});
  final String name;
  final IconData icon;
  final int? count;
  final Color color;
  final VoidCallback onTap;
  final bool selected;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return SizedBox(
      width: 118,
      child: PdfNovaCard(
        onTap: onTap,
        onLongPress: onLongPress,
        selected: selected,
        padding: const EdgeInsets.all(12),
        semanticLabel: count == null ? name : '$name, ${l.filesFolderFiles(count!)}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdfNovaIconTile(icon: icon, color: color, size: 36),
            const SizedBox(height: 10),
            PdfNovaFitText(
              name,
              style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              count == null ? '+' : l.filesFolderFiles(count!),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.labelMd.copyWith(color: c.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
