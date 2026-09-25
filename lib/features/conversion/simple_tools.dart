import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/design_system/design_system.dart';
import '../../core/errors/paperly_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/ocr/searchable_pdf.dart' show pageTextsWithOcr;
import '../../core/utilities/l10n_x.dart';
import '../scan_review/scan_export_screen.dart' show scanOcrProvider;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

Widget _docSubtitle(BuildContext context, String name) => Text(
  name,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: PType.bodySm.copyWith(color: context.pc.textSecondary),
);

Widget _infoCard(BuildContext context, IconData icon, String text, {Color? color}) {
  final c = context.pc;
  return PaperlyCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaperlyIconTile(icon: icon, color: color ?? c.brand),
        const SizedBox(width: 14),
        Expanded(
          child: Text(text, style: PType.bodyMd.copyWith(color: c.textSecondary)),
        ),
      ],
    ),
  );
}

class FlattenScreen extends ConsumerWidget {
  const FlattenScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'flatten',
        title: l.toolFlatten,
        subtitle: _docSubtitle(context, doc.displayName),
        actionLabel: l.flattenAction,
        actionIcon: Icons.layers_clear_outlined,
        run: (progress) async {
          progress.indeterminate(null);
          final bytes = await flattenPdf(await File(doc.path).readAsBytes(), password: password);
          return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} flattened.pdf', sourceType: SourceType.edited, bytes: bytes)]);
        },
        body: ListView(
          padding: const EdgeInsets.all(PSpace.margin),
          children: [
            _infoCard(context, Icons.layers_outlined, l.flattenInfo),
            const SizedBox(height: PSpace.md),
            _infoCard(context, Icons.warning_amber_rounded, l.flattenWarning, color: context.pc.warning),
          ],
        ),
      ),
    );
  }
}

class RepairScreen extends ConsumerWidget {
  const RepairScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'repair',
        title: l.toolRepair,
        subtitle: _docSubtitle(context, doc.displayName),
        actionLabel: l.repairAction,
        actionIcon: Icons.build_outlined,
        run: (progress) async {
          progress.indeterminate(null);
          final bytes = await resavePdf(doc.path, password: password);
          return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} repaired.pdf', sourceType: SourceType.edited, bytes: bytes)]);
        },
        body: ListView(padding: const EdgeInsets.all(PSpace.margin), children: [_infoCard(context, Icons.build_circle_outlined, l.repairInfo)]),
      ),
    );
  }
}

/// Exports the text layer; scanned pages without one are read with on-device OCR first.
class PdfToTextScreen extends ConsumerWidget {
  const PdfToTextScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'pdf_to_text',
        title: l.toolPdfToText,
        subtitle: _docSubtitle(context, doc.displayName),
        actionLabel: l.pdfToTextAction,
        actionIcon: Icons.text_snippet_outlined,
        run: (progress) async {
          final texts = await pageTextsWithOcr(
            doc.path,
            password: password,
            ocr: ref.read(scanOcrProvider),
            onText: (d, t) => progress.report(d, t),
            onOcr: (d, t) => progress.report(d, t, label: l.ocrRecognizing),
            isCancelled: () => progress.cancelled,
          );
          if (texts.every((t) => t.trim().isEmpty)) throw const PaperlyFailure(FailureKind.noTextFound);
          final b = StringBuffer();
          for (final (i, t) in texts.indexed) {
            b
              ..writeln('--- ${l.commonPageOf(i + 1, texts.length)} ---')
              ..writeln(t.trim())
              ..writeln();
          }
          return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)}.txt', sourceType: SourceType.converted, bytes: utf8.encode(b.toString()))]);
        },
        body: ListView(padding: const EdgeInsets.all(PSpace.margin), children: [_infoCard(context, Icons.text_snippet_outlined, l.pdfToTextInfo)]),
      ),
    );
  }
}

enum _Align { left, center, right, justify }

class TextToPdfScreen extends ConsumerStatefulWidget {
  const TextToPdfScreen({super.key});
  @override
  ConsumerState<TextToPdfScreen> createState() => _TextToPdfScreenState();
}

class _TextToPdfScreenState extends ConsumerState<TextToPdfScreen> {
  final _text = TextEditingController();
  final _name = TextEditingController(text: 'Notes');
  bool _letter = false;
  double _fontSize = 12;
  double _margin = 56;
  _Align _align = _Align.left;

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolScaffold(
      toolId: 'text_to_pdf',
      title: l.toolTextToPdf,
      actionLabel: l.imgCreate,
      actionIcon: Icons.picture_as_pdf_outlined,
      canRun: _text.text.trim().isNotEmpty,
      run: (progress) async {
        progress.indeterminate(null);
        final fonts = await Fonts.load();
        final bytes = await textToPdf(_text.text, fonts, letter: _letter, fontSize: _fontSize, margin: _margin, align: _align.index);
        final name = _name.text.trim().isEmpty ? 'Notes' : _name.text.trim();
        return ToolOutput([ToolResultFile(name: '$name.pdf', sourceType: SourceType.converted, bytes: bytes)]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.outputName, suffixText: '.pdf'),
          ),
          const SizedBox(height: PSpace.md),
          TextField(
            controller: _text,
            onChanged: (_) => setState(() {}),
            minLines: 10,
            maxLines: 20,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(hintText: l.textToPdfHint, alignLabelWithHint: true),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.content_paste_rounded),
              label: Text(l.textToPdfPaste),
              onPressed: () async {
                final d = await Clipboard.getData(Clipboard.kTextPlain);
                if (d?.text != null) setState(() => _text.text = '${_text.text}${d!.text}');
              },
            ),
          ),
          const SizedBox(height: PSpace.sm),
          Text(l.imgPaper, style: PType.labelLg.copyWith(color: c.textSecondary)),
          const SizedBox(height: 8),
          PaperlySegmented<bool>(value: _letter, onChanged: (v) => setState(() => _letter = v), segments: [(value: false, label: 'A4', icon: null), (value: true, label: 'Letter', icon: null)]),
          const SizedBox(height: PSpace.md),
          Text('${l.designFontSize}: ${_fontSize.round()} pt', style: PType.labelLg.copyWith(color: c.textSecondary)),
          Slider(value: _fontSize, min: 8, max: 24, divisions: 16, onChanged: (v) => setState(() => _fontSize = v)),
          Text('${l.imgMargin}: ${(_margin / 72 * 25.4).round()} mm', style: PType.labelLg.copyWith(color: c.textSecondary)),
          Slider(value: _margin, min: 18, max: 108, onChanged: (v) => setState(() => _margin = v)),
          Text(l.designAlignment, style: PType.labelLg.copyWith(color: c.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final (a, t) in [(_Align.left, l.alignLeft), (_Align.center, l.alignCenter), (_Align.right, l.alignRight), (_Align.justify, l.alignJustify)])
                PaperlyFilterChip(label: t, selected: _align == a, onTap: () => setState(() => _align = a)),
            ],
          ),
        ],
      ),
    );
  }
}

final _arabicRe = RegExp('[؀-ۿ]');

/// Paginated text → PDF with Inter + Noto Naskh Arabic fallback and RTL paragraphs. Isolate-backed.
Future<Uint8List> textToPdf(String text, Fonts fonts, {bool letter = false, double fontSize = 12, double margin = 56, int align = 0}) {
  return Isolate.run(() {
    final latin = pw.Font.ttf(fonts.latin.buffer.asByteData());
    final arabic = pw.Font.ttf(fonts.arabic.buffer.asByteData());
    final doc = pw.Document(compress: true);
    final paragraphs = text.replaceAll('\r\n', '\n').split('\n');
    doc.addPage(
      pw.MultiPage(
        pageFormat: letter ? PdfPageFormat.letter : PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(margin),
        theme: pw.ThemeData.withFont(base: latin, fontFallback: [arabic]),
        build: (_) => [
          for (final para in paragraphs)
            pw.Padding(
              padding: pw.EdgeInsets.only(bottom: fontSize * .5),
              child: pw.Text(
                para.isEmpty ? ' ' : para,
                textDirection: _arabicRe.hasMatch(para) ? pw.TextDirection.rtl : pw.TextDirection.ltr,
                textAlign: [pw.TextAlign.left, pw.TextAlign.center, pw.TextAlign.right, pw.TextAlign.justify][align],
                style: pw.TextStyle(fontSize: fontSize, lineSpacing: fontSize * .35),
              ),
            ),
        ],
      ),
    );
    return doc.save();
  });
}
