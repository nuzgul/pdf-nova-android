import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart' show SourceType;
import '../../core/providers.dart';
import '../../core/security/certificates.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart' show launchTool;
import '../settings/structured_info.dart';
import '../tools/tool_document.dart';
import '../tools/tool_registry.dart' show toolById;
import '../tools/tool_scaffold.dart';

final certificateStoreProvider = Provider((ref) => CertificateStore());

/// The imported certificates (refreshed after an import or a deletion).
final certificatesProvider = FutureProvider.autoDispose<List<StoredCertificate>>((ref) => ref.watch(certificateStoreProvider).list());

/// Asks for the certificate file and its password, checks them and imports the certificate.
Future<StoredCertificate?> importCertificate(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  // Any file type: .p12 / .pfx have no MIME type the picker can filter on.
  final picked = await FilePicker.pickFiles(type: FileType.any);
  if (picked.isEmpty || !context.mounted) return null;
  final f = picked.first;
  final path = f.path;
  if (path == null) return null;
  final bytes = await File(path).readAsBytes();
  await ref.read(documentRepositoryProvider).discardTemp([f.path]); // the picker's cache copy
  if (!context.mounted) return null;
  final pw = TextEditingController();
  String? error;
  StoredCertificate? done;
  await showPdfNovaSheet<void>(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => PdfNovaSheetBody(
        icon: Icons.verified_user_outlined,
        title: l.certImport,
        message: f.name,
        child: TextField(
          key: const Key('certPassword'),
          controller: pw,
          obscureText: true,
          autofocus: true,
          decoration: InputDecoration(labelText: l.certPassword, errorText: error, errorMaxLines: 2),
        ),
        primary: PdfNovaPrimaryButton(
          label: l.certImport,
          onPressed: () async {
            try {
              done = await ref.read(certificateStoreProvider).import(bytes, f.name, pw.text);
              if (ctx.mounted) Navigator.pop(ctx);
            } on CertificateOpenError {
              set(() => error = l.certPasswordWrong);
            }
          },
        ),
        secondary: PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => Navigator.pop(ctx)),
      ),
    ),
  );
  pw.dispose();
  ref.invalidate(certificatesProvider);
  return done;
}

Widget _certTile(BuildContext context, StoredCertificate c, {Widget? trailing, VoidCallback? onTap, bool selected = false}) {
  final l = context.l10n;
  final pc = context.pc;
  final tag = Localizations.localeOf(context).toLanguageTag();
  return StitchRow(
    icon: Icons.verified_user_outlined,
    iconColor: c.expired ? pc.error : pc.brandStrong,
    title: c.name,
    badge: c.expired ? StitchBadge(l.certExpired, tone: StitchBadgeTone.error) : (selected ? const StitchBadge('✓', tone: StitchBadgeTone.brand) : null),
    subtitle: [l.certIssuedBy(StoredCertificate.commonName(c.issuer)), l.certValidRange(DateFormat.yMMMd(tag).format(c.validFrom), DateFormat.yMMMd(tag).format(c.validTo)), c.fileName].join('\n'),
    trailing: trailing,
    onTap: onTap,
  );
}

void showCertificateInfo(BuildContext context, int count) {
  final l = context.l10n;
  showStructuredInfo(
    context,
    icon: Icons.verified_user_outlined,
    title: l.settingsCryptoSignatures,
    what: [l.certWhat1, l.certWhat2, l.certStoredHere],
    status: l.certCount(count),
    tone: count > 0 ? StitchBadgeTone.tertiary : StitchBadgeTone.neutral,
    required: count > 0 ? const [] : [l.certNeeds],
  );
}

/// Settings → Cryptographic signatures: the imported certificates (import, delete) and what they are for.
class CertificatesScreen extends ConsumerWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final certs = ref.watch(certificatesProvider);
    final list = certs.value ?? const <StoredCertificate>[];
    return Scaffold(
      appBar: PdfNovaFlowHeader(
        title: l.settingsCryptoSignatures,
        actions: [PdfNovaIconButton(icon: Icons.info_outline_rounded, tooltip: l.infoWhat, color: c.textSecondary, onPressed: () => showCertificateInfo(context, list.length))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 40),
        children: [
          PdfNovaNoteCard(title: l.toolCertSign, body: '${l.certWhat1}\n${l.certWhat2}', icon: Icons.verified_outlined, tone: TagTone.brand),
          const SizedBox(height: 12),
          if (certs.isLoading)
            const LinearProgressIndicator()
          else if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l.certNoneYet, style: PType.bodyMd.copyWith(color: c.textSecondary)),
            )
          else
            StitchCard(
              children: [
                for (final cert in list)
                  _certTile(
                    context,
                    cert,
                    trailing: IconButton(
                      tooltip: l.certDelete,
                      icon: Icon(Icons.delete_outline_rounded, color: c.error),
                      onPressed: () async {
                        if (!await showPdfNovaConfirm(context, title: l.certDelete, message: l.certDeleteBody, confirmLabel: l.commonDelete, destructive: true)) return;
                        await ref.read(certificateStoreProvider).delete(cert.id);
                        ref.invalidate(certificatesProvider);
                      },
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          PdfNovaPrimaryButton(key: const Key('certImport'), label: l.certImport, icon: Icons.upload_file_rounded, onPressed: () => importCertificate(context, ref)),
          const SizedBox(height: 8),
          if (list.isNotEmpty) PdfNovaSecondaryButton(label: l.toolCertSign, icon: Icons.draw_outlined, onPressed: () => launchTool(context, ref, toolById('cert_sign'))),
          const SizedBox(height: 12),
          Text(l.certStoredHere, style: PType.bodySm.copyWith(color: c.textTertiary)),
        ],
      ),
    );
  }
}

/// Certificate Signature tool: pick a certificate, optional reason / location, a visible box or not, the
/// certificate password; the signed copy is saved as a new document (the original is unchanged).
class CertSignScreen extends ConsumerStatefulWidget {
  const CertSignScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<CertSignScreen> createState() => _CertSignScreenState();
}

class _CertSignScreenState extends ConsumerState<CertSignScreen> {
  String? _certId;
  final _reason = TextEditingController();
  final _location = TextEditingController();
  final _password = TextEditingController();
  bool _visible = true;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    _location.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final certs = ref.watch(certificatesProvider).value ?? const <StoredCertificate>[];
    final chosen = certs.where((x) => x.id == _certId).firstOrNull ?? certs.where((x) => !x.expired).firstOrNull;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'cert_sign',
        title: l.toolCertSign,
        actionLabel: l.certSignAction,
        actionIcon: Icons.verified_outlined,
        canRun: chosen != null && _password.text.isNotEmpty,
        unsavedChanges: _reason.text.isNotEmpty || _location.text.isNotEmpty,
        run: (progress) async {
          progress.indeterminate(l.processingSaving);
          try {
            final font = await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf');
            final bytes = await signPdfWithCertificate(
              await File(doc.path).readAsBytes(),
              await File(chosen!.path).readAsBytes(),
              _password.text,
              pdfPassword: password,
              reason: _reason.text,
              location: _location.text,
              visible: _visible,
              unicodeFont: font.buffer.asUint8List(),
            );
            if (mounted) setState(() => _error = null);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} digitally signed.pdf', sourceType: SourceType.signed, bytes: bytes)]);
          } on CertificateOpenError {
            if (mounted) setState(() => _error = l.certPasswordWrong);
            rethrow;
          }
        },
        body: ListView(
          padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
          children: [
            StitchPageTitle(l.toolCertSign, trailing: const StitchPill('PAdES · SHA-256', icon: Icons.verified_outlined)),
            const SizedBox(height: 4),
            Text(l.certWhat2, style: PType.bodySm.copyWith(color: c.textSecondary)),
            const SizedBox(height: 12),
            StitchSectionLabel(l.certChoose),
            if (certs.isEmpty)
              PdfNovaNoteCard(title: l.certNoneYet, body: l.certNeeds, icon: Icons.info_outline_rounded, tone: TagTone.warning)
            else
              StitchCard(
                children: [for (final cert in certs) _certTile(context, cert, selected: cert.id == chosen?.id, onTap: cert.expired ? null : () => setState(() => _certId = cert.id))],
              ),
            const SizedBox(height: 8),
            PdfNovaSecondaryButton(
              label: l.certImport,
              icon: Icons.upload_file_rounded,
              onPressed: () async {
                final added = await importCertificate(context, ref);
                if (added != null && mounted) setState(() => _certId = added.id);
              },
            ),
            const SizedBox(height: 12),
            StitchField(
              label: l.certPassword,
              child: TextField(
                key: const Key('certSignPassword'),
                controller: _password,
                obscureText: true,
                onChanged: (_) => setState(() => _error = null),
                decoration: InputDecoration(errorText: _error, prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18)),
              ),
            ),
            const SizedBox(height: 10),
            StitchField(
              label: l.certReason,
              child: TextField(controller: _reason, onChanged: (_) => setState(() {})),
            ),
            const SizedBox(height: 10),
            StitchField(
              label: l.certLocation,
              child: TextField(controller: _location, onChanged: (_) => setState(() {})),
            ),
            const SizedBox(height: 10),
            PdfNovaSwitchRow(title: l.certVisible, value: _visible, onChanged: (v) => setState(() => _visible = v)),
          ],
        ),
      ),
    );
  }
}
