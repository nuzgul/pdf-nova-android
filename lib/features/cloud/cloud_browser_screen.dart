import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../core/cloud/cloud_drives.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/cloud_storage_screen.dart';
import '../files/document_actions.dart';

/// "Save here" result of the folder picker.
class CloudFolderPick {
  const CloudFolderPick(this.folderId, this.label);
  final String? folderId; // null: the drive's root
  final String label;
}

/// Runs a transfer behind a progress dialog with Cancel. Returns the result; rethrows the error after closing.
Future<T> runCloudTransfer<T>(BuildContext context, {required String title, required Future<T> Function(CloudProgress onProgress, CloudCancel cancel) op}) async {
  final cancel = CloudCancel();
  final progress = ValueNotifier<double?>(null);
  final nav = Navigator.of(context, rootNavigator: true);
  var open = true;
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: PType.titleMd),
          content: ValueListenableBuilder<double?>(
            valueListenable: progress,
            builder: (_, v, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(key: const Key('cloudTransferProgress'), value: v),
                const SizedBox(height: 8),
                Text(v == null ? '' : '${(v * 100).round()} %', textAlign: TextAlign.end, style: PType.labelMd),
              ],
            ),
          ),
          actions: [TextButton(onPressed: cancel.cancel, child: Text(ctx.l10n.commonCancel))],
        ),
      ),
    ).whenComplete(() => open = false),
  );
  try {
    return await op((done, total) => progress.value = total == null || total <= 0 ? null : (done / total).clamp(0.0, 1.0), cancel);
  } finally {
    if (open) nav.pop();
    progress.dispose();
  }
}

/// User-facing message for a drive error.
String cloudErrorMessage(AppLocalizations l, Object e) {
  if (e is! CloudException) return failureMessage(l, e);
  return switch (e.kind) {
    CloudErrorKind.authExpired => l.cloudErrAuth,
    CloudErrorKind.offline => l.cloudErrOffline,
    CloudErrorKind.rateLimited => l.cloudErrRate,
    CloudErrorKind.notFound => l.cloudErrNotFound,
    CloudErrorKind.insufficientScope => l.cloudErrScope,
    CloudErrorKind.configurationRequired => l.cloudNotConfigured,
    CloudErrorKind.conflict => l.cloudConflictBody,
    CloudErrorKind.cancelled => l.cloudCancelled,
    CloudErrorKind.timeout => l.cloudErrTimeout,
    CloudErrorKind.unknown => l.cloudErrUnknown,
  };
}

/// Downloads [e] into the library and opens it.
Future<Document?> importCloudEntry(BuildContext context, WidgetRef ref, CloudDrive drive, CloudEntry e) async {
  final l = context.l10n;
  // In the managed temp area (docs/TEMP_FILE_POLICY.md): a download cut short by the app being killed is purged.
  final tmp = Directory(p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'cloud_dl'));
  await tmp.create(recursive: true);
  if (!context.mounted) return null;
  try {
    final f = await runCloudTransfer(
      context,
      title: l.cloudDownloading(e.name),
      op: (onProgress, cancel) => ref.read(cloudLinksProvider.notifier).run(drive, (c) => c.download(e, tmp, onProgress: onProgress, cancel: cancel), syncing: true),
    );
    try {
      final doc = await ref.read(documentRepositoryProvider).importFile(f, displayName: e.name);
      if (context.mounted) {
        showPdfNovaSnack(context, l.cloudImported(doc.displayName));
        openDocument(context, doc);
      }
      return doc;
    } finally {
      if (await f.exists()) await f.delete();
    }
  } catch (err) {
    if (context.mounted) showPdfNovaSnack(context, cloudErrorMessage(l, err));
    return null;
  }
}

/// Browses one connected drive: folders with breadcrumbs, search, PDF/Office/image filter, pull to refresh.
/// Tapping a file imports it into the library and opens it; with [pickFolder] the screen returns a [CloudFolderPick].
class CloudBrowserScreen extends ConsumerStatefulWidget {
  const CloudBrowserScreen({super.key, required this.drive, this.pickFolder = false});
  final CloudDrive drive;
  final bool pickFolder;

  @override
  ConsumerState<CloudBrowserScreen> createState() => _CloudBrowserScreenState();
}

class _CloudBrowserScreenState extends ConsumerState<CloudBrowserScreen> {
  final _trail = <CloudEntry>[];
  final _search = TextEditingController();
  List<CloudEntry> _entries = const [];
  String? _cursor;
  bool _loading = true;
  Object? _error;
  bool _supportedOnly = true;
  String _query = '';
  Timer? _debounce;
  int _gen = 0;

  String? get _folder => _trail.isEmpty ? null : _trail.last.id;
  CloudLinks get _links => ref.read(cloudLinksProvider.notifier);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool more = false}) async {
    final gen = ++_gen;
    setState(() {
      _loading = true;
      _error = null;
      if (!more) {
        _entries = const [];
        _cursor = null;
      }
    });
    try {
      final page = await _links.run(widget.drive, (c) => _query.isNotEmpty ? c.search(_query, folderId: _folder) : c.list(_folder, cursor: more ? _cursor : null));
      if (gen != _gen || !mounted) return;
      setState(() {
        _entries = [..._entries, ...page.entries];
        _cursor = _query.isEmpty ? page.cursor : null;
        _loading = false;
      });
    } catch (e) {
      if (gen != _gen || !mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _open(int depth) {
    _trail.removeRange(depth, _trail.length);
    _load();
  }

  void _enter(CloudEntry folder) {
    _trail.add(folder);
    if (_query.isNotEmpty) {
      _search.clear();
      _query = '';
    }
    _load();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _query = v.trim();
      _load();
    });
  }

  Future<void> _reconnect() async {
    try {
      await _links.connect(widget.drive);
      await _load();
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, cloudErrorMessage(context.l10n, e));
    }
  }

  String _meta(CloudEntry e) {
    final parts = [if (!e.folder && e.size != null) formatBytes(e.size!), if (e.modified != null) DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(e.modified!.toLocal())];
    return parts.join(' • ');
  }

  IconData _icon(CloudEntry e) {
    if (e.folder) return widget.drive == CloudDrive.sharePoint && !e.id.startsWith('d|') ? Icons.public_rounded : Icons.folder_rounded;
    return switch (p.extension(e.name).toLowerCase()) {
      '.pdf' => Icons.picture_as_pdf_outlined,
      '.doc' || '.docx' || '.odt' || '.txt' => Icons.description_outlined,
      '.xls' || '.xlsx' || '.ods' || '.csv' => Icons.table_chart_outlined,
      '.ppt' || '.pptx' || '.odp' => Icons.slideshow_outlined,
      '.jpg' || '.jpeg' || '.png' || '.webp' => Icons.image_outlined,
      _ => Icons.insert_drive_file_outlined,
    };
  }

  /// With the `drive.file` scope the list only shows PDF NOVA's own files: any other Drive file comes through the
  /// phone's picker (Google Drive is one of its locations).
  Future<void> _openOtherDriveFile() async {
    final docs = await importFromDevice(context, ref);
    if (docs.length == 1 && mounted) openDocument(context, docs.first);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final link = ref.watch(cloudLinksProvider)[widget.drive]!;
    final client = ref.watch(cloudClientsProvider)[widget.drive]!;
    final shown = _supportedOnly ? _entries.where((e) => e.supported).toList() : _entries;
    final rootLabel = widget.drive == CloudDrive.sharePoint ? l.cloudRootSites : l.cloudRootFiles;
    final canSave = client.canUploadTo(_folder);

    Widget body;
    if (_error != null && _entries.isEmpty) {
      final auth = _error is CloudException && (_error! as CloudException).kind == CloudErrorKind.authExpired;
      body = ListView(
        children: [
          PdfNovaErrorState(title: auth ? l.cloudAuthExpired : l.cloudFailed, message: cloudErrorMessage(l, _error!)),
          Center(
            child: PdfNovaPrimaryButton(label: auth ? l.cloudReconnect : l.commonRetry, icon: Icons.refresh_rounded, expand: false, onPressed: auth ? _reconnect : () => _load()),
          ),
        ],
      );
    } else if (_loading && _entries.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (shown.isEmpty) {
      body = ListView(
        children: [PdfNovaEmptyState(icon: Icons.cloud_queue_rounded, title: l.cloudEmptyFolder, message: l.cloudEmptyFolderBody)],
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, 120),
        itemCount: shown.length + (_cursor != null ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: PSpace.gutterSm),
        itemBuilder: (context, i) {
          if (i == shown.length) {
            return Center(
              child: _loading ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()) : TextButton(onPressed: () => _load(more: true), child: Text(l.cloudLoadMore)),
            );
          }
          final e = shown[i];
          final enabled = e.folder || (!widget.pickFolder && e.supported);
          return Opacity(
            opacity: enabled ? 1 : .45,
            child: PdfNovaCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              semanticLabel: [e.name, _meta(e)].where((s) => s.isNotEmpty).join(', '),
              onTap: !enabled ? null : () => e.folder ? _enter(e) : importCloudEntry(context, ref, widget.drive, e),
              child: Row(
                children: [
                  PdfNovaIconTile(icon: _icon(e), color: e.folder ? widget.drive.color : c.brand, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                        ),
                        if (_meta(e).isNotEmpty) Text(_meta(e), style: PType.labelSm.copyWith(color: c.textTertiary)),
                      ],
                    ),
                  ),
                  if (e.folder) Icon(Icons.chevron_right_rounded, color: c.textTertiary),
                ],
              ),
            ),
          );
        },
      );
    }

    return PopScope(
      canPop: _trail.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _trail.isNotEmpty) _open(_trail.length - 1);
      },
      child: Scaffold(
        appBar: PdfNovaFlowHeader(
          title: widget.pickFolder ? l.cloudSaveTo : widget.drive.label,
          subtitle: link.account == null
              ? null
              : Text(
                  link.account!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.labelSm.copyWith(color: c.textTertiary),
                ),
        ),
        bottomNavigationBar: !widget.pickFolder
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, 8, PSpace.margin, 12),
                  child: PdfNovaPrimaryButton(
                    key: const Key('cloudSaveHere'),
                    label: canSave ? l.cloudSaveHere : l.cloudPickLibrary,
                    icon: Icons.cloud_upload_outlined,
                    onPressed: canSave ? () => Navigator.of(context).pop(CloudFolderPick(_folder, _trail.isEmpty ? rootLabel : _trail.last.name)) : null,
                  ),
                ),
              ),
        body: PdfNovaBackdrop(
          style: DecorStyle.files,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.margin, 0),
                child: PdfNovaSearchField(hint: l.cloudSearchHint(widget.drive.label), controller: _search, onChanged: _onSearch),
              ),
              const SizedBox(height: PSpace.sm),
              PdfNovaHScroll(
                padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                spacing: 8,
                children: [
                  PdfNovaFilterChip(label: rootLabel, icon: Icons.home_outlined, selected: _trail.isEmpty, onTap: () => _open(0)),
                  for (final (i, f) in _trail.indexed) PdfNovaFilterChip(label: f.name, selected: i == _trail.length - 1, onTap: () => _open(i + 1)),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.margin, 4, PSpace.margin, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(l.cloudSupportedOnly, style: PType.labelMd.copyWith(color: c.textSecondary)),
                    ),
                    Switch(key: const Key('cloudSupportedOnly'), value: _supportedOnly, onChanged: (v) => setState(() => _supportedOnly = v)),
                  ],
                ),
              ),
              if (widget.drive == CloudDrive.googleDrive && CloudConfig.googleDriveScope == 'file' && !widget.pickFolder)
                Padding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, 4),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 16, color: c.textTertiary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(l.cloudDriveFileScopeHint, style: PType.labelSm.copyWith(color: c.textTertiary)),
                      ),
                      TextButton(key: const Key('cloudDriveOtherFiles'), onPressed: _openOtherDriveFile, child: Text(l.cloudDriveOtherFiles)),
                    ],
                  ),
                ),
              if (_loading && _entries.isNotEmpty) const LinearProgressIndicator(minHeight: 2),
              Expanded(
                child: RefreshIndicator(onRefresh: () => _load(), child: body),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Library document → drive folder: pick the drive (when several), the folder, then upload with progress. A name
/// conflict asks Keep both / Replace.
Future<void> saveToCloudDrive(BuildContext context, WidgetRef ref, Document doc, {CloudDrive? drive}) async {
  final l = context.l10n;
  final d = drive ?? await pickConnectedDrive(context, ref);
  if (d == null || !context.mounted) return;
  final pick = await context.push<CloudFolderPick>('/cloud/browse?drive=${d.name}&pick=1');
  if (pick == null || !context.mounted) return;
  var conflict = CloudConflict.fail;
  while (true) {
    try {
      await runCloudTransfer(
        context,
        title: l.cloudUploading(doc.displayName),
        op: (onProgress, cancel) => ref
            .read(cloudLinksProvider.notifier)
            .run(d, (c) => c.upload(File(doc.path), folderId: pick.folderId, name: doc.displayName, conflict: conflict, onProgress: onProgress, cancel: cancel), syncing: true),
      );
      if (context.mounted) showPdfNovaSnack(context, l.cloudSavedTo('${d.label} · ${pick.label}'));
      return;
    } on CloudException catch (e) {
      if (!context.mounted) return;
      if (e.kind != CloudErrorKind.conflict || conflict != CloudConflict.fail) {
        showPdfNovaSnack(context, cloudErrorMessage(l, e));
        return;
      }
      final choice = await showPdfNovaSheet<CloudConflict>(
        context,
        builder: (ctx) => PdfNovaSheetBody(
          icon: Icons.file_copy_outlined,
          title: l.cloudConflictTitle(doc.displayName),
          message: l.cloudConflictBody,
          primary: PdfNovaPrimaryButton(label: l.cloudKeepBoth, onPressed: () => Navigator.pop(ctx, CloudConflict.keepBoth)),
          secondary: PdfNovaSecondaryButton(label: l.cloudReplace, onPressed: () => Navigator.pop(ctx, CloudConflict.replace)),
        ),
      );
      if (choice == null || !context.mounted) return;
      conflict = choice;
    } catch (e) {
      if (context.mounted) showPdfNovaSnack(context, cloudErrorMessage(l, e));
      return;
    }
  }
}

/// Add Document → From cloud drive.
Future<void> importFromCloudDrive(BuildContext context, WidgetRef ref) async {
  final d = await pickConnectedDrive(context, ref);
  if (d != null && context.mounted) await context.push('/cloud/browse?drive=${d.name}');
}
