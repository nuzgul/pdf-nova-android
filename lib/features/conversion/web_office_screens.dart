import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/conversion/cloud_conversion.dart';
import '../../core/conversion/web_to_pdf.dart';
import '../../core/database/database.dart';
import '../../core/errors/paperly_failure.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../pdf_editor/editor_workspace.dart' show EditorInfoBar;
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

/// Office ↔ PDF through the Paperly conversion backend, after explicit consent to upload.
class OfficeConvertScreen extends ConsumerStatefulWidget {
  const OfficeConvertScreen({super.key, this.fromPdf = false, this.docId});
  final bool fromPdf;
  final String? docId;
  @override
  ConsumerState<OfficeConvertScreen> createState() => _OfficeConvertScreenState();
}

class _OfficeConvertScreenState extends ConsumerState<OfficeConvertScreen> {
  File? _file;
  String? _name;
  OfficeTarget _target = OfficeTarget.docx;

  @override
  void initState() {
    super.initState();
    if (widget.docId != null) {
      ref.read(documentRepositoryProvider).byId(widget.docId!).then((Document? d) {
        if (mounted && d != null) _set(File(d.path), d.displayName);
      });
    }
  }

  void _set(File f, String name) => setState(() {
    _file = f;
    _name = name;
  });

  Future<void> _pick() async {
    if (widget.fromPdf) {
      final docs = await pickDocuments(context, ref);
      if (docs.isNotEmpty) _set(File(docs.first.path), docs.first.displayName);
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final provider = createConversionProvider();
    final target = widget.fromPdf ? _target : OfficeTarget.pdf;
    return ToolScaffold(
      toolId: widget.fromPdf ? 'pdf_to_office' : 'office_to_pdf',
      title: widget.fromPdf ? l.toolPdfToOffice : l.toolOfficeToPdf,
      actionLabel: l.convertRun,
      actionIcon: Icons.cloud_sync_outlined,
      canRun: provider != null && _file != null,
      run: (progress) async {
        if (!await _consent()) throw const PaperlyFailure(FailureKind.cancelled); // declined upload: back to the form, nothing sent
        progress.indeterminate(l.convertUploading);
        final bytes = await provider!.convert(_file!, target);
        final base = p.basenameWithoutExtension(_name ?? 'document');
        return ToolOutput([ToolResultFile(name: '$base.${target.name}', sourceType: SourceType.converted, bytes: bytes)]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.md),
        children: [
          if (provider == null) ...[EditorInfoBar(icon: Icons.cloud_off_outlined, text: l.toolDisabledNeedsBackend, warning: true), const SizedBox(height: PSpace.md)],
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
                for (final t in [OfficeTarget.docx, OfficeTarget.xlsx, OfficeTarget.pptx])
                  PaperlyFilterChip(label: t.name.toUpperCase(), selected: _target == t, onTap: () => setState(() => _target = t)),
              ],
            ),
          ],
          const SizedBox(height: PSpace.md),
          EditorInfoBar(icon: Icons.cloud_outlined, text: l.convertPrivacy),
        ],
      ),
    );
  }
}
