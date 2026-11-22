import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../viewer/password_sheet.dart';
import 'tool_scaffold.dart' show ToolSource;

/// Resolves `?doc=<id>` for a tool: loads the row, asks for the password once if encrypted,
/// then builds the tool with (document, password). Password stays in memory only.
class ToolDocument extends ConsumerStatefulWidget {
  const ToolDocument({super.key, required this.docId, required this.builder});
  final String docId;
  final Widget Function(BuildContext context, Document doc, String? password) builder;

  @override
  ConsumerState<ToolDocument> createState() => _ToolDocumentState();
}

class _ToolDocumentState extends ConsumerState<ToolDocument> {
  Document? _doc;
  String? _password;
  bool _ready = false;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await ref.read(documentRepositoryProvider).byId(widget.docId);
    if (!mounted) return;
    if (d == null) {
      setState(() => _missing = true);
      return;
    }
    if (d.encrypted) {
      final pw = await askPdfPassword(context, d.path);
      if (!mounted) return;
      if (pw == null) {
        Navigator.of(context).maybePop();
        return;
      }
      _password = pw;
    }
    setState(() {
      _doc = d;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_missing) {
      return Scaffold(
        appBar: PdfNovaFlowHeader(title: l.appName),
        body: PdfNovaErrorState(title: l.errTitle, message: l.errFileNotFound),
      );
    }
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return ToolSource(password: _password, child: widget.builder(context, _doc!, _password));
  }
}

/// "12 pages • 2.4 MB" for a tool's document summary.
String docMeta(BuildContext context, Document d) => [if (d.pageCount != null) context.l10n.commonPages(d.pageCount!), formatBytes(d.sizeBytes)].join(' • ');

/// The document card on top of a tool screen (Stitch phase 1): name, pages and size, an optional status tag.
class ToolDocHeader extends StatelessWidget {
  const ToolDocHeader({super.key, required this.doc, this.status, this.statusTone = TagTone.brand, this.icon = Icons.description_outlined, this.trailing});
  final Document doc;
  final String? status;
  final TagTone statusTone;
  final IconData icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => PdfNovaDocSummary(
    name: doc.displayName,
    meta: docMeta(context, doc),
    icon: Icons.picture_as_pdf_outlined, // Stitch: every document card shows the PDF glyph
    status: status,
    statusTone: statusTone,
    badgeIcon: doc.encrypted ? Icons.lock_rounded : null,
    trailing: trailing,
  );
}
