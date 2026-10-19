import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/files/smart_category.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../cloud/cloud_browser_screen.dart' show saveToCloudDrive;
import '../tools/tool_registry.dart';
import 'document_thumbnail.dart';

bool isPdf(Document d) => d.mimeType == 'application/pdf';

/// SAF picker → private library. Returns imported documents (empty when cancelled).
Future<List<Document>> importFromDevice(BuildContext context, WidgetRef ref, {bool images = false}) async {
  final l = context.l10n;
  final picked = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: images ? const ['jpg', 'jpeg', 'png', 'webp'] : const ['pdf']);
  if (picked.isEmpty) return const [];
  final repo = ref.read(documentRepositoryProvider);
  final out = <Document>[];
  for (final f in picked) {
    try {
      out.add(await repo.importStream(f.readAsByteStream(), f.name, knownSize: f.lengthSync()));
    } catch (e) {
      if (context.mounted) await showPdfNovaError(context, l.errTitle, '${f.name}: ${failureMessage(l, e)}');
    }
  }
  await repo.discardTemp(picked.map((f) => f.path));
  return out;
}

void openDocument(BuildContext context, Document d, {bool reading = false}) {
  if (d.mimeType.startsWith('image/')) {
    context.push('/image?doc=${d.id}');
    return;
  }
  if (!isPdf(d)) {
    // Word / Excel / PowerPoint / text results: hand them to an app that edits them (Word, Docs, Sheets…).
    shareFiles(context, [d.path]);
    return;
  }
  context.push('/viewer?doc=${d.id}${reading ? '&reading=1' : ''}');
}

Future<void> shareFiles(BuildContext context, List<String> paths) async {
  final box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(ShareParams(files: [for (final path in paths) XFile(path)], sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size));
}

/// SAF "Save as" — the user picks where the copy goes; no storage permission required.
Future<void> saveCopyToDevice(BuildContext context, String path, {String? mimeType}) async {
  final l = context.l10n;
  try {
    final bytes = await File(path).readAsBytes();
    final uri = await FilePicker.saveFile(fileName: p.basename(path), bytes: bytes, mimeType: mimeType ?? (path.toLowerCase().endsWith('.pdf') ? 'application/pdf' : 'application/octet-stream'));
    if (uri != null && context.mounted) showPdfNovaSnack(context, l.commonSavedToDevice);
  } catch (e) {
    if (context.mounted) showPdfNovaSnack(context, failureMessage(l, e));
  }
}

List<Widget> documentTags(BuildContext context, Document d) {
  final l = context.l10n;
  return [
    if (d.encrypted) PdfNovaTag(l.tagEncrypted, icon: Icons.lock_outline_rounded),
    if (d.sourceType == SourceType.signed.name) PdfNovaTag(l.tagSigned, icon: Icons.verified_outlined, tone: TagTone.success),
    if (d.sourceType == SourceType.ocr.name) PdfNovaTag(l.tagOcr, icon: Icons.document_scanner_outlined, tone: TagTone.ai),
    if (d.sourceType == SourceType.scan.name) PdfNovaTag(l.tagScanned),
    if (d.sourceType == SourceType.converted.name) PdfNovaTag(l.tagConverted),
    if (d.sourceType == SourceType.edited.name) PdfNovaTag(l.tagEdited),
    if (d.category != null) PdfNovaTag(categoryLabel(l, d.category), tone: TagTone.brand),
    for (final t in d.tags.split(',').where((t) => t.isNotEmpty).take(2)) PdfNovaTag(t, tone: TagTone.brand),
  ];
}

String documentMeta(BuildContext context, Document d) {
  final l = context.l10n;
  return [if (d.pageCount != null) l.commonPages(d.pageCount!), formatBytes(d.sizeBytes), relativeTime(context, d.lastOpenedAt ?? d.modifiedAt)].join(' • ');
}

class DocumentListRow extends ConsumerWidget {
  const DocumentListRow({super.key, required this.doc, this.onTap, this.selected = false, this.onLongPress});
  final Document doc;
  final VoidCallback? onTap;
  final bool selected;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return PdfNovaDocumentRow(
      title: doc.displayName,
      meta: documentMeta(context, doc),
      thumbnail: DocumentThumbnail(doc: doc),
      tags: documentTags(context, doc),
      favorite: doc.favorite,
      selected: selected,
      favoriteTooltip: doc.favorite ? l.docActionUnfavorite : l.docActionFavorite,
      moreTooltip: l.viewerMore,
      onTap: onTap ?? () => openDocument(context, doc),
      onLongPress: onLongPress,
      onFavorite: () => ref.read(documentRepositoryProvider).setFavorite(doc.id, !doc.favorite),
      onMore: () => showDocumentActions(context, ref, doc),
    );
  }
}

Future<void> showDocumentActions(BuildContext context, WidgetRef ref, Document doc) async {
  final l = context.l10n;
  final repo = ref.read(documentRepositoryProvider);
  Widget item(IconData icon, String label, VoidCallback onTap, {Color? color}) => ListTile(
    leading: Icon(icon, color: color),
    title: Text(label, style: PType.bodyLg.copyWith(color: color)),
    minTileHeight: 52,
    onTap: onTap,
  );
  await showPdfNovaSheet<void>(
    context,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.sm),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 52,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: DocumentThumbnail(doc: doc),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(doc.displayName, maxLines: 2, overflow: TextOverflow.ellipsis, style: PType.titleMd),
                  ),
                ],
              ),
            ),
            item(Icons.open_in_new_rounded, l.docActionOpen, () {
              Navigator.pop(ctx);
              openDocument(context, doc);
            }),
            item(Icons.drive_file_rename_outline_rounded, l.docActionRename, () async {
              Navigator.pop(ctx);
              await renameDocument(context, ref, doc);
            }),
            item(doc.favorite ? Icons.star_rounded : Icons.star_outline_rounded, doc.favorite ? l.docActionUnfavorite : l.docActionFavorite, () {
              Navigator.pop(ctx);
              repo.setFavorite(doc.id, !doc.favorite);
            }),
            item(Icons.ios_share_rounded, l.docActionShare, () {
              Navigator.pop(ctx);
              shareFiles(context, [doc.path]);
            }),
            item(Icons.save_alt_rounded, l.docActionSaveToDevice, () {
              Navigator.pop(ctx);
              saveCopyToDevice(context, doc.path, mimeType: doc.mimeType);
            }),
            item(Icons.cloud_upload_outlined, l.cloudSaveTo, () {
              Navigator.pop(ctx);
              saveToCloudDrive(context, ref, doc);
            }),
            item(Icons.content_copy_rounded, l.docActionDuplicate, () async {
              Navigator.pop(ctx);
              try {
                await repo.duplicate(doc);
                if (context.mounted) showPdfNovaSnack(context, l.docDuplicated);
              } catch (e) {
                if (context.mounted) showPdfNovaSnack(context, failureMessage(l, e));
              }
            }),
            item(Icons.drive_file_move_outline, l.docActionMove, () async {
              Navigator.pop(ctx);
              await moveDocument(context, ref, doc);
            }),
            item(Icons.sell_outlined, l.docActionTags, () async {
              Navigator.pop(ctx);
              await editTags(context, ref, doc);
            }),
            item(Icons.info_outline_rounded, l.docActionDetails, () {
              Navigator.pop(ctx);
              showDocumentDetails(context, doc);
            }),
            item(Icons.delete_outline_rounded, l.docActionDelete, () async {
              Navigator.pop(ctx);
              await deleteDocument(context, ref, doc);
            }, color: context.pc.error),
          ],
        ),
      ),
    ),
  );
}

Future<void> deleteDocument(BuildContext context, WidgetRef ref, Document doc) async {
  final l = context.l10n;
  final ok = await showPdfNovaConfirm(context, title: l.docDeleteTitle, message: l.docDeleteBody(doc.displayName), confirmLabel: l.commonDelete, destructive: true);
  if (ok) await ref.read(documentRepositoryProvider).delete(doc);
}

Future<void> renameDocument(BuildContext context, WidgetRef ref, Document doc) async {
  final l = context.l10n;
  final ctrl = TextEditingController(text: p.basenameWithoutExtension(doc.displayName));
  final name = await showPdfNovaSheet<String>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.drive_file_rename_outline_rounded,
      title: l.docRenameTitle,
      child: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: InputDecoration(hintText: l.docRenameHint),
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'[\\/:*?"<>|]'))],
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      primary: PdfNovaPrimaryButton(label: l.commonSave, onPressed: () => Navigator.pop(ctx, ctrl.text)),
    ),
  );
  if (name == null || name.trim().isEmpty) return;
  try {
    await ref.read(documentRepositoryProvider).rename(doc, name);
  } catch (e) {
    if (context.mounted) showPdfNovaSnack(context, failureMessage(l, e));
  }
}

Future<void> moveDocument(BuildContext context, WidgetRef ref, Document doc) async {
  final l = context.l10n;
  final repo = ref.read(documentRepositoryProvider);
  final folders = await repo.watchFolders().first;
  if (!context.mounted) return;
  final choice = await showPdfNovaSheet<Value<String?>>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.drive_file_move_outline,
      title: l.docMoveTitle,
      child: Column(
        children: [
          RadioGroup<String?>(
            groupValue: doc.folderId,
            onChanged: (v) => Navigator.pop(ctx, Value(v)),
            child: Column(
              children: [
                RadioListTile<String?>(value: null, title: Text(l.docMoveNone)),
                for (final f in folders) RadioListTile<String?>(value: f.id, title: Text(f.name)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.create_new_folder_outlined),
            title: Text(l.filesNewFolder),
            onTap: () async {
              final name = await promptFolderName(ctx);
              if (name == null) return;
              final f = await repo.createFolder(name);
              if (ctx.mounted) Navigator.pop(ctx, Value(f.id));
            },
          ),
        ],
      ),
    ),
  );
  if (choice != null) await repo.moveToFolder(doc.id, choice.value);
}

Future<String?> promptFolderName(BuildContext context) async {
  final l = context.l10n;
  final ctrl = TextEditingController();
  final name = await showPdfNovaSheet<String>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.create_new_folder_outlined,
      title: l.filesNewFolder,
      child: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: InputDecoration(hintText: l.filesFolderName),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      primary: PdfNovaPrimaryButton(label: l.commonSave, onPressed: () => Navigator.pop(ctx, ctrl.text)),
    ),
  );
  return (name == null || name.trim().isEmpty) ? null : name.trim();
}

Future<void> editTags(BuildContext context, WidgetRef ref, Document doc) async {
  final l = context.l10n;
  final repo = ref.read(documentRepositoryProvider);
  var category = doc.category;
  final ctrl = TextEditingController(text: doc.tags.replaceAll(',', ', '));
  final suggested = doc.category == null && ref.read(settingsProvider).smartCategories ? suggestCategory(doc.displayName) : null;
  final save = await showPdfNovaSheet<bool>(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => PdfNovaSheetBody(
        icon: Icons.sell_outlined,
        title: l.docTagsTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (suggested != null && category == null) ...[
              ActionChip(
                avatar: const Icon(Icons.auto_awesome_outlined, size: 18),
                label: Text(l.docCategorySuggested(categoryLabel(l, suggested))),
                onPressed: () => setState(() => category = suggested),
              ),
              const SizedBox(height: PSpace.sm),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in [null, ...documentCategories]) ChoiceChip(label: Text(categoryLabel(l, c)), selected: category == c, onSelected: (_) => setState(() => category = c)),
              ],
            ),
            const SizedBox(height: PSpace.md),
            TextField(
              controller: ctrl,
              decoration: InputDecoration(hintText: l.docTagsHint),
            ),
          ],
        ),
        primary: PdfNovaPrimaryButton(label: l.commonSave, onPressed: () => Navigator.pop(ctx, true)),
      ),
    ),
  );
  if (save != true) return;
  await repo.setCategory(doc.id, category);
  await repo.setTags(doc.id, ctrl.text.split(','));
}

void showDocumentDetails(BuildContext context, Document d) {
  final l = context.l10n;
  final df = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).add_jm();
  Widget row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(k, style: PType.bodyMd.copyWith(color: context.pc.textTertiary)),
        ),
        Expanded(
          child: SelectableText(v, style: PType.bodyMd.copyWith(color: context.pc.textPrimary)),
        ),
      ],
    ),
  );
  showPdfNovaSheet<void>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.info_outline_rounded,
      title: l.docDetailsTitle,
      child: Column(
        children: [
          row(l.docDetailsName, d.displayName),
          row(l.docDetailsType, d.mimeType == 'application/pdf' ? 'PDF' : p.extension(d.path).replaceFirst('.', '').toUpperCase()),
          row(l.docDetailsSize, formatBytes(d.sizeBytes)),
          if (d.pageCount != null) row(l.docDetailsPages, '${d.pageCount}'),
          row(l.docDetailsSource, sourceLabel(l, d.sourceType)),
          row(l.docDetailsCategory, categoryLabel(l, d.category)),
          if (d.tags.isNotEmpty) row(l.docDetailsTags, d.tags.replaceAll(',', ', ')),
          row(l.docDetailsCreated, df.format(d.createdAt)),
          row(l.docDetailsModified, df.format(d.modifiedAt)),
          if (d.lastOpenedAt != null) row(l.docDetailsOpened, df.format(d.lastOpenedAt!)),
          row(l.docDetailsLocation, l.docDetailsLocationValue),
          if (d.encrypted) row(l.tagEncrypted, l.commonYes),
        ],
      ),
    ),
  );
}

/// Library picker with "Import from device". Returns the chosen documents (PDFs only).
Future<List<Document>> pickDocuments(BuildContext context, WidgetRef ref, {bool multi = false}) async {
  final l = context.l10n;
  final result = await showPdfNovaSheet<List<Document>>(
    context,
    builder: (ctx) => _DocumentPickerSheet(multi: multi, title: multi ? l.pickerTitleMulti : l.pickerTitle),
  );
  return result ?? const [];
}

class _DocumentPickerSheet extends ConsumerStatefulWidget {
  const _DocumentPickerSheet({required this.multi, required this.title});
  final bool multi;
  final String title;
  @override
  ConsumerState<_DocumentPickerSheet> createState() => _DocumentPickerSheetState();
}

class _DocumentPickerSheetState extends ConsumerState<_DocumentPickerSheet> {
  final _selected = <String, Document>{};

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final docs = ref.watch(_pdfLibraryProvider);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .8,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.md),
            child: Row(
              children: [
                Expanded(child: Text(widget.title, style: PType.headlineSm)),
                TextButton.icon(
                  icon: const Icon(Icons.upload_file_rounded),
                  label: Text(l.commonImportFromDevice),
                  onPressed: () async {
                    final imported = await importFromDevice(context, ref);
                    if (!mounted || imported.isEmpty) return;
                    if (!widget.multi) {
                      Navigator.pop(this.context, [imported.first]);
                    } else {
                      setState(() => _selected.addAll({for (final d in imported) d.id: d}));
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: docs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => PdfNovaErrorState(title: l.errTitle, message: failureMessage(l, e)),
              data: (list) => list.isEmpty
                  ? PdfNovaEmptyState(icon: Icons.folder_open_outlined, title: l.commonNoDocumentsYet)
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: PSpace.md),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final d = list[i];
                        return PdfNovaDocumentRow(
                          title: d.displayName,
                          meta: documentMeta(context, d),
                          thumbnail: DocumentThumbnail(doc: d),
                          selected: _selected.containsKey(d.id),
                          onTap: () {
                            if (!widget.multi) {
                              Navigator.pop(context, [d]);
                              return;
                            }
                            setState(() => _selected.containsKey(d.id) ? _selected.remove(d.id) : _selected[d.id] = d);
                          },
                        );
                      },
                    ),
            ),
          ),
          if (widget.multi)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(PSpace.md),
                child: PdfNovaPrimaryButton(label: l.pickerUseSelected(_selected.length), onPressed: _selected.isEmpty ? null : () => Navigator.pop(context, _selected.values.toList())),
              ),
            ),
        ],
      ),
    );
  }
}

final _pdfLibraryProvider = StreamProvider.autoDispose<List<Document>>((ref) => ref.watch(documentRepositoryProvider).watch(filter: DocFilter.pdfs));

/// Opens a tool: explains unavailability honestly, asks for a document when needed, records recents.
/// [replace]: the new session takes the current route's place (a finished tool starting again, round 8 #5).
/// False when nothing was opened (unavailable, or no document picked).
Future<bool> launchTool(BuildContext context, WidgetRef ref, ToolDef tool, {String? docId, bool replace = false}) async {
  final l = context.l10n;
  final availability = availabilityOf(tool);
  if (availability != ToolAvailability.ready) {
    await showPdfNovaSheet<void>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: tool.icon,
        iconColor: tool.color,
        title: toolTitle(l, tool.id),
        message: availability == ToolAvailability.needsBackend ? l.toolDisabledNeedsBackend : l.toolDisabledNotReady,
        primary: PdfNovaSecondaryButton(label: l.commonClose, onPressed: () => Navigator.pop(ctx)),
      ),
    );
    return false;
  }
  var id = docId;
  if (tool.input == ToolInput.document && id == null) {
    final picked = await pickDocuments(context, ref);
    if (picked.isEmpty || !context.mounted) return false;
    id = picked.first.id;
  }
  final db = ref.read(databaseProvider);
  await db.into(db.toolHistory).insert(ToolHistoryCompanion.insert(toolId: tool.id, usedAt: DateTime.now()));
  if (!context.mounted) return false;
  final q = {...tool.query, 'doc': ?id};
  final location = Uri(path: tool.route, queryParameters: q.isEmpty ? null : q).toString();
  replace ? context.pushReplacement(location) : context.push(location);
  return true;
}
