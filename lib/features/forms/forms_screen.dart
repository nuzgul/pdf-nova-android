import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/utilities/l10n_x.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

/// Fills the PDF's real AcroForm fields (text, checkbox, radio, dropdown, list). PDFs without fields
/// get an honest empty state pointing to "Add text" in the editor.
class FormsScreen extends StatelessWidget {
  const FormsScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context) => ToolDocument(
    docId: docId,
    builder: (context, doc, password) => _FormsBody(path: doc.path, name: doc.displayName, docId: doc.id, password: password),
  );
}

class _FormsBody extends StatefulWidget {
  const _FormsBody({required this.path, required this.name, required this.docId, this.password});
  final String path;
  final String name;
  final String docId;
  final String? password;
  @override
  State<_FormsBody> createState() => _FormsBodyState();
}

class _FormsBodyState extends State<_FormsBody> {
  late final Future<List<FormFieldInfo>> _fields = File(widget.path).readAsBytes().then((b) => readFormFields(b, password: widget.password));
  final _values = <int, Object>{};
  bool _flatten = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return FutureBuilder<List<FormFieldInfo>>(
      future: _fields,
      builder: (context, snap) {
        final fields = snap.data;
        return ToolScaffold(
          toolId: 'fill_forms',
          title: l.toolFillForms,
          subtitle: Text(
            widget.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          unsavedChanges: _values.isNotEmpty,
          actionLabel: l.formsSave,
          actionIcon: Icons.check_circle_outline_rounded,
          canRun: _values.isNotEmpty,
          bottomExtra: fields == null || fields.isEmpty
              ? null
              : SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _flatten,
                  onChanged: (v) => setState(() => _flatten = v),
                  title: Text(l.formsFlatten, style: PType.labelLg),
                  subtitle: Text(l.formsFlattenBody, style: PType.labelMd.copyWith(color: c.textTertiary)),
                ),
          run: (progress) async {
            progress.indeterminate(l.processingSaving);
            final bytes = await fillFormFields(await File(widget.path).readAsBytes(), _values, password: widget.password, flatten: _flatten);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(widget.name)} filled.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: switch (snap.connectionState) {
            ConnectionState.done when snap.hasError => PaperlyErrorState(title: l.errTitle, message: failureMessage(l, snap.error!)),
            ConnectionState.done when fields!.isEmpty => PaperlyEmptyState(
              icon: Icons.edit_note_outlined,
              title: l.formsNoneTitle,
              message: l.formsNoneBody,
              actions: [PaperlyPrimaryButton(label: l.toolEditText, icon: Icons.text_fields_rounded, onPressed: () => context.pushReplacement('/editor?doc=${widget.docId}'))],
            ),
            ConnectionState.done => _list(context, fields!),
            _ => const Center(child: CircularProgressIndicator()),
          },
        );
      },
    );
  }

  Widget _list(BuildContext context, List<FormFieldInfo> fields) {
    final l = context.l10n;
    final c = context.pc;
    final byPage = <int, List<FormFieldInfo>>{};
    for (final f in fields) {
      byPage.putIfAbsent(f.page, () => []).add(f);
    }
    return ListView(
      padding: const EdgeInsets.all(PSpace.md),
      children: [
        Text(l.formsCount(fields.length), style: PType.labelLg.copyWith(color: c.textSecondary)),
        for (final e in (byPage.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))) ...[
          const SizedBox(height: PSpace.md),
          PaperlySectionHeader(title: e.key < 0 ? l.formsOther : l.commonPageN(e.key + 1), count: e.value.length),
          const SizedBox(height: PSpace.sm),
          PaperlyCard(
            child: Material(
              type: MaterialType.transparency, // ListTile ink needs a Material inside the coloured card
              child: Column(
                children: [
                  for (final (i, f) in e.value.indexed) ...[if (i > 0) Divider(height: 24, color: c.divider), _field(context, f)],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _field(BuildContext context, FormFieldInfo f) {
    final l = context.l10n;
    final c = context.pc;
    final label = Text(f.name, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600));
    final ro = f.readOnly;
    switch (f.kind) {
      case FormFieldKind.text:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label,
            const SizedBox(height: 6),
            TextFormField(
              initialValue: f.text,
              enabled: !ro,
              minLines: 1,
              maxLines: f.multiline ? 5 : 1,
              decoration: InputDecoration(hintText: ro ? l.formsReadOnly : null),
              onChanged: (v) => setState(() => _values[f.index] = v),
            ),
          ],
        );
      case FormFieldKind.checkbox:
        return CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: label,
          value: (_values[f.index] as bool?) ?? f.checked,
          onChanged: ro ? null : (v) => setState(() => _values[f.index] = v ?? false),
        );
      case FormFieldKind.radio:
        final sel = (_values[f.index] as int?) ?? f.selected.firstOrNull ?? -1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            label,
            RadioGroup<int>(
              groupValue: sel,
              onChanged: (v) {
                if (!ro && v != null) setState(() => _values[f.index] = v);
              },
              child: Column(
                children: [
                  for (final (i, o) in f.options.indexed)
                    RadioListTile<int>(
                      contentPadding: EdgeInsets.zero,
                      value: i,
                      enabled: !ro,
                      title: Text(o, style: PType.bodyMd),
                    ),
                ],
              ),
            ),
          ],
        );
      case FormFieldKind.combo:
        final sel = (_values[f.index] as int?) ?? f.selected.firstOrNull ?? -1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label,
            const SizedBox(height: 6),
            DropdownButtonFormField<int>(
              initialValue: sel >= 0 && sel < f.options.length ? sel : null,
              items: [for (final (i, o) in f.options.indexed) DropdownMenuItem(value: i, child: Text(o))],
              onChanged: ro ? null : (v) => setState(() => _values[f.index] = v ?? 0),
            ),
          ],
        );
      case FormFieldKind.list:
        final sel = (_values[f.index] as List<int>?) ?? f.selected;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            label,
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, o) in f.options.indexed)
                  PaperlyFilterChip(
                    label: o,
                    selected: sel.contains(i),
                    onTap: () {
                      if (ro) return;
                      setState(() => _values[f.index] = sel.contains(i) ? (List<int>.of(sel)..remove(i)) : [...sel, i]);
                    },
                  ),
              ],
            ),
            if (ro) Text(l.formsReadOnly, style: PType.labelMd.copyWith(color: c.textTertiary)),
          ],
        );
    }
  }
}
