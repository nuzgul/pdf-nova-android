import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/utilities/l10n_x.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

class ProtectScreen extends ConsumerStatefulWidget {
  const ProtectScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<ProtectScreen> createState() => _ProtectScreenState();
}

class _ProtectScreenState extends ConsumerState<ProtectScreen> {
  final _pw = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _allowPrint = true;
  bool _allowCopy = false;

  @override
  void dispose() {
    _pw.dispose();
    _confirm.dispose();
    super.dispose();
  }

  int get _strength {
    final s = _pw.text;
    var score = 0;
    if (s.length >= 8) score++;
    if (s.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(s) && RegExp(r'[a-z]').hasMatch(s)) score++;
    if (RegExp(r'\d').hasMatch(s)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(s)) score++;
    return score.clamp(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        final mismatch = _confirm.text.isNotEmpty && _confirm.text != _pw.text;
        final ok = _pw.text.length >= 6 && _confirm.text == _pw.text;
        final strength = _strength;
        final colors = [c.error, c.error, c.warning, c.success, c.success];
        return ToolScaffold(
          toolId: 'protect',
          title: l.toolProtect,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.protectAction,
          actionIcon: Icons.lock_outline_rounded,
          canRun: ok,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await protectPdf(await File(doc.path).readAsBytes(), userPassword: _pw.text, currentPassword: password, allowPrint: _allowPrint, allowCopy: _allowCopy);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} protected.pdf', sourceType: SourceType.protected, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              PaperlyCard(
                color: c.aiTint,
                child: Row(
                  children: [
                    PaperlyIconTile(icon: Icons.enhanced_encryption_outlined, color: c.brand),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(l.protectInfo, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.lg),
              TextField(
                controller: _pw,
                obscureText: _obscure,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l.protectPassword,
                  helperText: l.protectMinLength,
                  suffixIcon: IconButton(
                    tooltip: _obscure ? l.passwordShow : l.passwordHide,
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: Container(
                        height: 5,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(color: i < strength ? colors[strength] : c.containerHigh, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(switch (strength) {
                0 || 1 => l.protectWeak,
                2 => l.protectFair,
                _ => l.protectStrong,
              }, style: PType.labelMd.copyWith(color: colors[strength])),
              const SizedBox(height: PSpace.md),
              TextField(
                controller: _confirm,
                obscureText: _obscure,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.protectConfirm, errorText: mismatch ? l.protectMismatch : null),
              ),
              const SizedBox(height: PSpace.lg),
              PaperlyCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(title: Text(l.protectAllowPrint), value: _allowPrint, onChanged: (v) => setState(() => _allowPrint = v)),
                    const Divider(indent: 16, endIndent: 16),
                    SwitchListTile(title: Text(l.protectAllowCopy), value: _allowCopy, onChanged: (v) => setState(() => _allowCopy = v)),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 18, color: c.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l.protectNoRecovery, style: PType.bodySm.copyWith(color: c.textSecondary)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Removes encryption only after the correct password was entered (verified by PDFium in ToolDocument).
class UnlockScreen extends ConsumerWidget {
  const UnlockScreen({super.key, required this.docId});
  final String docId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) {
        if (!doc.encrypted) {
          return Scaffold(
            appBar: PaperlyFlowHeader(title: l.toolUnlock),
            body: PaperlyEmptyState(icon: Icons.lock_open_rounded, title: l.unlockNotProtected, message: l.unlockNotProtectedBody),
          );
        }
        return ToolScaffold(
          toolId: 'unlock',
          title: l.toolUnlock,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.unlockAction,
          actionIcon: Icons.lock_open_rounded,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await resavePdf(doc.path, password: password, removeSecurity: true);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} unlocked.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              PaperlyCard(
                child: Row(
                  children: [
                    PaperlyIconTile(icon: Icons.verified_user_outlined, color: c.success),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(l.unlockInfo, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Before/after document properties; removal is verified by re-reading the output.
class MetadataScreen extends ConsumerStatefulWidget {
  const MetadataScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<MetadataScreen> createState() => _MetadataScreenState();
}

class _MetadataScreenState extends ConsumerState<MetadataScreen> {
  Future<PdfMetadata>? _before;

  String _label(String k) {
    final l = context.l10n;
    return switch (k) {
      'title' => l.metaTitle,
      'author' => l.metaAuthor,
      'subject' => l.metaSubject,
      'keywords' => l.metaKeywords,
      'creator' => l.metaCreator,
      'producer' => l.metaProducer,
      'created' => l.metaCreated,
      'modified' => l.metaModified,
      _ => k,
    };
  }

  Widget _table(PdfMetadata m) {
    final c = context.pc;
    final l = context.l10n;
    if (m.fields.isEmpty) return Text(l.metaNone, style: PType.bodyMd.copyWith(color: c.textSecondary));
    return Column(
      children: [
        for (final e in m.fields.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(_label(e.key), style: PType.bodySm.copyWith(color: c.textTertiary)),
                ),
                Expanded(
                  child: Text(e.value, style: PType.bodyMd.copyWith(color: c.textPrimary)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        _before ??= File(doc.path).readAsBytes().then((b) => readMetadata(b, password: password));
        return ToolScaffold(
          toolId: 'metadata',
          title: l.toolMetadata,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.metaAction,
          actionIcon: Icons.cleaning_services_outlined,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await removeMetadata(await File(doc.path).readAsBytes(), password: password);
            final after = await readMetadata(bytes, password: password);
            return ToolOutput(
              [ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} clean.pdf', sourceType: SourceType.edited, bytes: bytes)],
              details: (context, _) => PaperlyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.metaAfter, style: PType.titleMd.copyWith(color: c.textPrimary)),
                    const SizedBox(height: 8),
                    _table(after),
                  ],
                ),
              ),
            );
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              PaperlyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.metaBefore, style: PType.titleMd.copyWith(color: c.textPrimary)),
                    const SizedBox(height: 8),
                    FutureBuilder<PdfMetadata>(
                      future: _before,
                      builder: (_, s) => s.hasError
                          ? Text(failureMessage(l, s.error!), style: PType.bodyMd.copyWith(color: c.error))
                          : s.hasData
                          ? _table(s.data!)
                          : const LinearProgressIndicator(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.md),
              Text(l.metaInfo, style: PType.bodySm.copyWith(color: c.textSecondary)),
            ],
          ),
        );
      },
    );
  }
}
