import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/conversion/conversion_provider.dart';
import '../../core/conversion/web_to_pdf.dart';
import '../../core/database/database.dart';
import '../../core/errors/paperly_failure.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../ai/cloud_gate.dart' show CloudNotConfiguredCard;
import '../files/document_actions.dart';
import '../viewer/password_sheet.dart';
import '../pdf_editor/editor_workspace.dart' show EditorInfoBar;
import '../scan_review/scan_export_screen.dart' show scanOcrProvider;
import '../tools/tool_scaffold.dart';

/// Web page → PDF. The phone downloads the page itself; nothing goes through Paperly's servers.
class WebToPdfScreen extends StatefulWidget {
  const WebToPdfScreen({super.key});
  @override
  State<WebToPdfScreen> createState() => _WebToPdfScreenState();
}

class _WebToPdfScreenState extends State<WebToPdfScreen> {
  final _url = TextEditingController();

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final uri = parseWebUrl(_url.text);
    return ToolScaffold(
      toolId: 'web_to_pdf',
      title: l.toolWebToPdf,
      actionLabel: l.webConvert,
      actionIcon: Icons.picture_as_pdf_outlined,
      canRun: uri != null,
      run: (progress) async {
        progress.indeterminate(l.webDownloading);
        final r = await webPageToPdf(uri!);
        final name = DocumentRepository.sanitizeFileName(r.title ?? uri.host);
        return ToolOutput([ToolResultFile(name: '$name.pdf', sourceType: SourceType.converted, bytes: r.pdf)]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.md),
        children: [
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(hintText: 'https://example.com/article', prefixIcon: const Icon(Icons.public_rounded), errorText: _url.text.isNotEmpty && uri == null ? l.webInvalidUrl : null),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: PSpace.md),
          EditorInfoBar(icon: Icons.shield_outlined, text: l.webPrivacy),
          const SizedBox(height: PSpace.sm),
          Text(l.webLimits, style: PType.labelMd.copyWith(color: c.textTertiary)),
        ],
      ),
    );
  }
}

/// What Paperly Cloud can convert, asked once per screen (null = only on-device conversions).
final cloudConversionProvider = FutureProvider.autoDispose<CloudOfficeConversionProvider?>((ref) => connectCloudConversion());

/// Office ↔ PDF. On-device when possible (no upload; what the result keeps is stated before converting); Paperly
/// Cloud for legacy formats and high fidelity when the server offers it, only after explicit consent to upload.
class OfficeConvertScreen extends ConsumerStatefulWidget {
  const OfficeConvertScreen({super.key, this.fromPdf = false, this.docId});
  final bool fromPdf;
  final String? docId;
  @override
  ConsumerState<OfficeConvertScreen> createState() => _OfficeConvertScreenState();
}

class _OfficeConvertScreenState extends ConsumerState<OfficeConvertScreen> {
  late final _local = LocalOfficeConversionProvider(scanOcr: ref.read(scanOcrProvider));
  File? _file;
  String? _name;
  bool _encrypted = false;
  DocFormat _target = DocFormat.docx;
  bool _useCloud = false;

  @override
  void initState() {
    super.initState();
    if (widget.docId != null) {
      ref.read(documentRepositoryProvider).byId(widget.docId!).then((Document? d) {
        if (mounted && d != null) _set(File(d.path), d.displayName, encrypted: d.encrypted);
      });
    }
  }

  void _set(File f, String name, {bool encrypted = false}) => setState(() {
    _file = f;
    _name = name;
    _encrypted = encrypted;
    _useCloud = false;
  });

  Future<void> _pick() async {
    if (widget.fromPdf) {
      final docs = await pickDocuments(context, ref);
      if (docs.isNotEmpty) _set(File(docs.first.path), docs.first.displayName, encrypted: docs.first.encrypted);
      return;
    }
    final picked = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: officeInputExtensions);
    if (picked.isEmpty || !mounted) return;
    final f = picked.first;
    final dest = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, DocumentRepository.sanitizeFileName(f.name)));
    final sink = dest.openWrite();
    await sink.addStream(f.readAsByteStream());
    await sink.close();
    await ref.read(documentRepositoryProvider).discardTemp([f.path]);
    if (mounted) _set(dest, f.name);
  }

  Future<bool> _consent() async {
    if (ref.read(settingsProvider).cloudConversionConsent) return true;
    final l = context.l10n;
    final ok = await showPaperlyConfirm(
      context,
      title: l.convertConsentTitle,
      message: l.convertConsentBody,
      confirmLabel: l.aiConsentAllow,
      cancelLabel: l.aiConsentNotNow,
      icon: Icons.cloud_upload_outlined,
    );
    if (ok) ref.read(settingsProvider.notifier).update((s) => s.copyWith(cloudConversionConsent: true));
    return ok;
  }

  static String fidelityNote(AppLocalizations l, Fidelity f, DocFormat to) => switch (f) {
    Fidelity.basic when to == DocFormat.xlsx => l.convertFidelityTables,
    Fidelity.basic => l.convertFidelityBasic,
    Fidelity.layout when to == DocFormat.pptx => l.convertFidelityLayoutPptx,
    Fidelity.layout => l.convertFidelityLayoutDocx,
    Fidelity.high => l.convertFidelityHigh,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final remote = ref.watch(cloudConversionProvider).value;
    final from = _file == null ? null : (widget.fromPdf ? DocFormat.pdf : formatOf(_name ?? _file!.path));
    final to = widget.fromPdf ? _target : DocFormat.pdf;
    final localFid = from == null ? null : _local.capability(from, to);
    final remoteFid = from == null ? null : remote?.capability(from, to);
    final cloud = remoteFid != null && (_useCloud || localFid == null);
    final fidelity = cloud ? remoteFid : localFid;
    // Would work with Paperly Cloud, but it isn't configured in this build.
    final needsCloud = from != null && fidelity == null && to == DocFormat.pdf && CloudOfficeConversionProvider.cloudOnlyFormats.contains(from);
    return ToolScaffold(
      toolId: widget.fromPdf ? 'pdf_to_office' : 'office_to_pdf',
      title: widget.fromPdf ? l.toolPdfToOffice : l.toolOfficeToPdf,
      actionLabel: l.convertRun,
      actionIcon: cloud ? Icons.cloud_sync_outlined : Icons.sync_alt_rounded,
      canRun: _file != null && fidelity != null,
      run: (progress) async {
        final provider = cloud ? remote! : _local;
        String? password;
        if (_encrypted) {
          if (cloud) throw const PaperlyFailure(FailureKind.encryptedPdf, detail: 'unlock before cloud conversion');
          if (!mounted) throw const PaperlyFailure(FailureKind.cancelled);
          password = await askPdfPassword(context, _file!.path);
          if (password == null) throw const PaperlyFailure(FailureKind.cancelled);
        }
        if (cloud && !await _consent()) throw const PaperlyFailure(FailureKind.cancelled); // declined upload: nothing sent
        progress.indeterminate(cloud ? l.convertUploading : l.convertConverting);
        final bytes = await provider.convert(_file!, from!, to, password: password, onProgress: (d, t) => progress.report(d, t));
        final base = p.basenameWithoutExtension(_name ?? 'document');
        return ToolOutput([ToolResultFile(name: '$base.${to.name}', sourceType: SourceType.converted, bytes: bytes)]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.md),
        children: [
          PaperlyCard(
            onTap: _pick,
            child: Row(
              children: [
                PaperlyIconTile(icon: _file == null ? Icons.upload_file_rounded : Icons.description_outlined, size: 44, color: c.brand),
                const SizedBox(width: PSpace.md),
                Expanded(
                  child: Text(_name ?? (widget.fromPdf ? l.compareChoose : l.convertChooseOffice), style: PType.titleMd, maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          if (widget.fromPdf) ...[
            const SizedBox(height: PSpace.md),
            Wrap(
              spacing: 8,
              children: [
                for (final t in [DocFormat.docx, DocFormat.xlsx, DocFormat.pptx]) PaperlyFilterChip(label: t.name.toUpperCase(), selected: _target == t, onTap: () => setState(() => _target = t)),
              ],
            ),
          ],
          if (localFid != null && remoteFid != null) ...[
            const SizedBox(height: PSpace.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PaperlyFilterChip(label: l.convertOnDevice, icon: Icons.phonelink_lock_outlined, selected: !_useCloud, onTap: () => setState(() => _useCloud = false)),
                PaperlyFilterChip(label: l.convertCloudHigh, icon: Icons.cloud_outlined, selected: _useCloud, onTap: () => setState(() => _useCloud = true)),
              ],
            ),
          ],
          const SizedBox(height: PSpace.md),
          if (needsCloud)
            CloudNotConfiguredCard(message: l.convertNeedsCloud)
          else if (from != null && fidelity == null)
            EditorInfoBar(icon: Icons.block_rounded, text: l.convertUnsupported, warning: true)
          else if (fidelity != null)
            EditorInfoBar(icon: cloud ? Icons.cloud_outlined : Icons.phonelink_lock_outlined, text: fidelityNote(l, fidelity, to)),
          if (cloud) ...[const SizedBox(height: PSpace.sm), EditorInfoBar(icon: Icons.shield_outlined, text: l.convertPrivacy)],
        ],
      ),
    );
  }
}
