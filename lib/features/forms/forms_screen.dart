import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/save_location.dart';
import '../tables/tables_screen.dart' show csvBytes;
import '../tools/document_canvas.dart' show DocumentFullscreenControl;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import '../tools/workspace_ui.dart' show UnsavedChoice, askUnsavedChanges;
import 'autofill_profile.dart';

/// Stitch "Fill Forms & Builder" (design_reference/v2/forms.png). Fills the PDF's real AcroForm fields (text,
/// checkbox, radio, dropdown, list) with completion progress, a jump to the next empty field and an on-device
/// autofill profile; exports the filled values as CSV / JSON. Creating fields is the Builder tab (/create-form);
/// signing goes through Sign PDF. PDFs without fields get an honest empty state pointing to the builder.
class FormsScreen extends StatelessWidget {
  const FormsScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context) => ToolDocument(
    docId: docId,
    builder: (context, doc, password) => _FormsBody(doc: doc, password: password),
  );
}

class _FormsBody extends ConsumerStatefulWidget {
  const _FormsBody({required this.doc, this.password});
  final Document doc;
  final String? password;
  @override
  ConsumerState<_FormsBody> createState() => _FormsBodyState();
}

class _FormsBodyState extends ConsumerState<_FormsBody> {
  late final Future<List<FormFieldInfo>> _fields = File(widget.doc.path).readAsBytes().then((b) => readFormFields(b, password: widget.password));
  final _values = <int, Object>{};
  final _keys = <int, GlobalKey>{};
  final _ctrls = <int, TextEditingController>{};
  final _profileStore = AutofillProfileStore();
  Map<String, String> _profile = const {};
  bool _flatten = true;
  bool _export = false; // Export tab

  @override
  void initState() {
    super.initState();
    _profileStore.load().then((p) {
      if (mounted) setState(() => _profile = p);
    });
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _text(FormFieldInfo f) => (_values[f.index] as String?) ?? f.text;

  bool _filled(FormFieldInfo f) {
    final v = _values[f.index];
    return switch (f.kind) {
      FormFieldKind.text => _text(f).trim().isNotEmpty,
      FormFieldKind.checkbox => (v as bool?) ?? f.checked,
      FormFieldKind.radio || FormFieldKind.combo => ((v as int?) ?? f.selected.firstOrNull ?? -1) >= 0,
      FormFieldKind.list => ((v as List<int>?) ?? f.selected).isNotEmpty,
    };
  }

  void _jumpToEmpty(List<FormFieldInfo> fields) {
    final next = fields.where((f) => !f.readOnly && !_filled(f)).firstOrNull;
    final ctx = next == null ? null : _keys[next.index]?.currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, duration: PMotion.of(ctx, PMotion.base), alignment: .2);
  }

  /// Empty text fields whose name asks for a profile entry (or a date) get it; nothing else is touched.
  int _applyProfile(List<FormFieldInfo> fields) {
    var n = 0;
    final today = DateFormat.yMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());
    setState(() {
      for (final f in fields) {
        if (f.kind != FormFieldKind.text || f.readOnly || _text(f).trim().isNotEmpty) continue;
        final key = autofillKeyFor(f.name);
        final v = key != null ? _profile[key] : (isDateField(f.name) ? today : null);
        if (v == null || v.isEmpty) continue;
        _values[f.index] = v;
        _ctrls[f.index]?.text = v;
        n++;
      }
    });
    return n;
  }

  Future<void> _editProfile() async {
    final l = context.l10n;
    final ctrls = {for (final k in autofillKeys) k: TextEditingController(text: _profile[k] ?? '')};
    final labels = {
      'fullName': l.formsProfileFullName,
      'firstName': l.formsProfileFirst,
      'lastName': l.formsProfileLast,
      'email': l.formsProfileEmail,
      'phone': l.formsProfilePhone,
      'company': l.formsProfileCompany,
      'address': l.formsProfileAddress,
      'city': l.formsProfileCity,
      'postcode': l.formsProfilePostcode,
      'country': l.formsProfileCountry,
    };
    final ok = await showPdfNovaSheet<bool>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.badge_outlined,
        title: l.formsProfileTitle,
        message: l.formsProfileLocal,
        primary: PdfNovaPrimaryButton(label: l.commonSave, onPressed: () => Navigator.pop(ctx, true)),
        child: Column(
          children: [
            for (final k in autofillKeys)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: ctrls[k],
                  keyboardType: switch (k) {
                    'email' => TextInputType.emailAddress,
                    'phone' => TextInputType.phone,
                    _ => TextInputType.text,
                  },
                  decoration: InputDecoration(labelText: labels[k]),
                ),
              ),
          ],
        ),
      ),
    );
    final profile = {for (final e in ctrls.entries) e.key: e.value.text.trim()};
    for (final c in ctrls.values) {
      c.dispose();
    }
    if (ok != true || !mounted) return;
    await _profileStore.save(profile);
    if (!mounted) return;
    setState(
      () => _profile = {
        for (final e in profile.entries)
          if (e.value.isNotEmpty) e.key: e.value,
      },
    );
  }

  Future<void> _exportData(List<FormFieldInfo> fields, {required bool json}) async {
    final l = context.l10n;
    String value(FormFieldInfo f) => switch (f.kind) {
      FormFieldKind.text => _text(f),
      FormFieldKind.checkbox => '${(_values[f.index] as bool?) ?? f.checked}',
      FormFieldKind.radio || FormFieldKind.combo => () {
        final i = (_values[f.index] as int?) ?? f.selected.firstOrNull ?? -1;
        return i >= 0 && i < f.options.length ? f.options[i] : '';
      }(),
      FormFieldKind.list => [
        for (final i in (_values[f.index] as List<int>?) ?? f.selected)
          if (i < f.options.length) f.options[i],
      ].join('; '),
    };
    final base = p.basenameWithoutExtension(widget.doc.displayName);
    final List<int> bytes = json
        ? utf8.encode(const JsonEncoder.withIndent('  ').convert({for (final f in fields) f.name: value(f)}))
        : csvBytes([
            ['field', 'page', 'value'],
            for (final f in fields) [f.name, f.page < 0 ? '' : '${f.page + 1}', value(f)],
          ]);
    try {
      final doc = await ref.read(documentRepositoryProvider).saveBytes(bytes, '$base form data.${json ? 'json' : 'csv'}', sourceType: SourceType.converted);
      if (!mounted) return;
      final where = await publishSaved(context, ref, [doc]);
      if (mounted) showPdfNovaSnack(context, where == null ? l.successSavedToLibrary : l.successSavedTo(where.shown));
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    }
  }

  /// To the form builder or Sign: typed values not saved yet are asked about first (the route is replaced or the
  /// original opened, so they were lost or signed empty; audit 2026-11-21). "Save" stays here: the action saves.
  Future<void> _leave(VoidCallback go) async {
    if (_values.isNotEmpty && await askUnsavedChanges(context) != UnsavedChoice.discard) return;
    if (mounted) go();
  }

  Widget _tabs(List<FormFieldInfo>? fields) {
    final l = context.l10n;
    return PdfNovaSegmented<int>(
      value: _export ? 2 : 0,
      onChanged: (v) {
        if (v == 1) {
          _leave(() => context.pushReplacement('/create-form?doc=${widget.doc.id}'));
        } else {
          setState(() => _export = v == 2);
        }
      },
      segments: [
        (value: 0, label: l.formsTabFillComplete, icon: Icons.edit_note_rounded),
        (value: 1, label: l.formsTabBuild, icon: Icons.add_box_outlined),
        (value: 2, label: l.formsTabExport, icon: Icons.ios_share_rounded),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return FutureBuilder<List<FormFieldInfo>>(
      future: _fields,
      builder: (context, snap) {
        final fields = snap.data;
        final fillable = fields?.where((f) => !f.readOnly).toList() ?? const <FormFieldInfo>[];
        final done = fillable.where(_filled).length;
        return ToolScaffold(
          toolId: 'fill_forms',
          title: l.toolFillForms,
          unsavedChanges: _values.isNotEmpty,
          actionLabel: _flatten ? l.formsFlattenSave : l.formsSave,
          actionIcon: _flatten ? Icons.lock_outline_rounded : Icons.check_circle_outline_rounded,
          canRun: _values.isNotEmpty,
          dirty: _values.isNotEmpty, // Save slides in with the first filled / edited field (owner, round 9 #6)
          // Full-screen focus (owner, round 8 #2): only the fields to fill (and the jump / autofill helpers) stay.
          focusable: true,
          bottomLeading: _values.isEmpty
              ? null
              : Semantics(
                  button: true,
                  label: l.formsReset,
                  child: Material(
                    color: c.surfaceContainer,
                    borderRadius: BorderRadius.circular(PRadius.card),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(PRadius.card),
                      onTap: () => setState(() {
                        _values.clear();
                        for (final f in fields ?? const <FormFieldInfo>[]) {
                          _ctrls[f.index]?.text = f.text;
                        }
                      }),
                      child: const SizedBox(width: 48, height: 48, child: Icon(Icons.clear_all_rounded)),
                    ),
                  ),
                ),
          bottomExtra: fields == null || fields.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(l.formsProgress, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          ),
                          Text(
                            l.formsProgressValue(done, fillable.length, fillable.isEmpty ? 100 : (done * 100 / fillable.length).round()),
                            style: PType.labelMd.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(value: fillable.isEmpty ? 1 : done / fillable.length, minHeight: 6, backgroundColor: c.surfaceContainer, color: c.brandStrong),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(l.formsFlatten, style: PType.labelMd.copyWith(color: c.textSecondary)),
                          ),
                          StitchToggle(value: _flatten, onChanged: (v) => setState(() => _flatten = v), semanticLabel: l.formsFlatten),
                        ],
                      ),
                    ],
                  ),
                ),
          run: (progress) async {
            progress.indeterminate(l.processingSaving);
            final bytes = await fillFormFields(await File(widget.doc.path).readAsBytes(), _values, password: widget.password, flatten: _flatten);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(widget.doc.displayName)} filled.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: switch (snap.connectionState) {
            ConnectionState.done when snap.hasError => PdfNovaErrorState(title: l.errTitle, message: failureMessage(l, snap.error!)),
            ConnectionState.done when fields!.isEmpty => ListView(
              padding: const EdgeInsets.all(PSpace.margin),
              children: [
                _tabs(fields),
                const SizedBox(height: PSpace.lg),
                PdfNovaEmptyState(
                  icon: Icons.edit_note_outlined,
                  title: l.formsNoneTitle,
                  message: l.formsNoneBody,
                  actions: [
                    PdfNovaPrimaryButton(label: l.formsTabBuild, icon: Icons.dynamic_form_outlined, onPressed: () => context.pushReplacement('/create-form?doc=${widget.doc.id}')),
                    PdfNovaSecondaryButton(label: l.toolEditText, icon: Icons.text_fields_rounded, onPressed: () => context.pushReplacement('/editor?doc=${widget.doc.id}')),
                  ],
                ),
              ],
            ),
            // Under the scaffold, so the list sees its full-screen focus.
            ConnectionState.done => Builder(builder: (context) => _list(context, fields!, done, fillable.length)),
            _ => const Center(child: CircularProgressIndicator()),
          },
        );
      },
    );
  }

  Widget _card(List<Widget> children, {Color? color, Key? key}) {
    final c = context.pc;
    return Container(
      key: key,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color ?? c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: color == null ? PShadow.card(c) : null),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _list(BuildContext context, List<FormFieldInfo> fields, int done, int total) {
    final l = context.l10n;
    final c = context.pc;
    final byPage = <int, List<FormFieldInfo>>{};
    for (final f in fields) {
      byPage.putIfAbsent(f.page, () => []).add(f);
    }
    final next = fields.where((f) => !f.readOnly && !_filled(f)).firstOrNull;
    final matches = fields.where((f) => f.kind == FormFieldKind.text && !f.readOnly && _text(f).trim().isEmpty && (autofillKeyFor(f.name) != null || isDateField(f.name))).length;
    var number = 0;
    final focus = DocumentFocus.activeOf(context);
    final list = ListView(
      // Full screen: the exit control floats in the top-right corner, above the first field.
      padding: focus ? const EdgeInsets.fromLTRB(PSpace.margin, 52, PSpace.margin, PSpace.margin) : const EdgeInsets.all(PSpace.margin),
      children: [
        if (!focus) ...[
        _card([
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.card)),
                child: Icon(Icons.description_outlined, size: 22, color: c.brandInk),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.doc.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.titleSm.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      '${docMeta(context, widget.doc)} • AcroForm',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.bodySm.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StitchPill(l.formsValid, icon: Icons.verified_outlined, color: c.successOn, background: c.successTint.withValues(alpha: .6)),
              // The one full-screen control (owner, round 9 #1): no page preview here, so it sits on the document card.
              const DocumentFullscreenControl(),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: c.tertiary, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.formsCount(fields.length),
                    style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  l.formsFilledPending(done, total - done),
                  style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ]),
        const SizedBox(height: PSpace.md),
        _tabs(fields),
        const SizedBox(height: PSpace.md),
        ],
        if (_export) ...[
          _card([
            Text(l.formsExportTitle, style: PType.titleSm.copyWith(color: c.textPrimary)),
            Text(l.formsExportSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
            const SizedBox(height: 12),
            PdfNovaChoiceCard(
              title: l.formsExportCsv,
              subtitle: l.formsExportCsvSub,
              icon: Icons.table_rows_outlined,
              selected: false,
              trailingIcon: Icons.download_rounded,
              onTap: () => _exportData(fields, json: false),
            ),
            const SizedBox(height: 8),
            PdfNovaChoiceCard(
              title: l.formsExportJson,
              subtitle: l.formsExportJsonSub,
              icon: Icons.data_object_rounded,
              selected: false,
              trailingIcon: Icons.download_rounded,
              onTap: () => _exportData(fields, json: true),
            ),
            const SizedBox(height: 8),
            PdfNovaChoiceCard(
              title: l.formsSignTitle,
              subtitle: l.formsSignSub,
              icon: Icons.draw_outlined,
              selected: false,
              trailingIcon: Icons.chevron_right_rounded,
              onTap: () => _leave(() => context.push('/sign?doc=${widget.doc.id}')),
            ),
          ]),
        ] else ...[
          if (next != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: c.brandTint.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
                    child: Icon(Icons.rule_rounded, size: 18, color: c.brandInk),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.formsRemain(total - done), style: PType.titleSm.copyWith(color: c.textPrimary)),
                        Text(
                          l.formsNext(next.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.bodySm.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PRadius.sm)),
                    ),
                    onPressed: () => _jumpToEmpty(fields),
                    child: Text(l.formsJump),
                  ),
                ],
              ),
            ),
          const SizedBox(height: PSpace.md),
          _card([
            Row(
              children: [
                Icon(Icons.auto_awesome_outlined, size: 20, color: c.brandInk),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.formsAutofill, style: PType.titleSm.copyWith(color: c.textPrimary)),
                ),
                Text(
                  l.formsOnDevice,
                  style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: c.brandStrong,
                    child: Text(
                      _initials(_profile),
                      style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _profile.isEmpty ? l.formsProfileEmpty : (_profile['fullName'] ?? [_profile['firstName'], _profile['lastName']].whereType<String>().join(' ')),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.titleSm.copyWith(color: c.textPrimary),
                        ),
                        Text(_profile.isEmpty ? l.formsProfileEmptySub : l.formsProfileMatches(matches), style: PType.bodySm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                  if (_profile.isNotEmpty)
                    TextButton(
                      onPressed: matches == 0
                          ? null
                          : () {
                              final n = _applyProfile(fields);
                              showPdfNovaSnack(context, l.formsAutofilled(n));
                            },
                      child: Text(l.formsApply),
                    ),
                  IconButton(tooltip: l.formsProfileTitle, onPressed: _editProfile, icon: const Icon(Icons.edit_outlined, size: 18)),
                ],
              ),
            ),
          ]),
          for (final e in (byPage.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))) ...[
            const SizedBox(height: PSpace.lg),
            Row(
              children: [
                Expanded(
                  child: Text(e.key < 0 ? l.formsOther : l.commonPageN(e.key + 1), style: PType.titleMd.copyWith(color: c.textPrimary)),
                ),
                Text(l.formsCount(e.value.length), style: PType.labelSm.copyWith(color: c.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            for (final f in e.value) ...[
              _card(key: _keys.putIfAbsent(f.index, GlobalKey.new), [_field(context, f, ++number)]),
              const SizedBox(height: 10),
            ],
          ],
          if (!focus) ...[
          const SizedBox(height: PSpace.md),
          Row(
            children: [
              Icon(Icons.build_outlined, size: 18, color: c.brandInk),
              const SizedBox(width: 6),
              Expanded(
                child: Text(l.formsToolbox, style: PType.titleSm.copyWith(color: c.textPrimary)),
              ),
              Text(l.formsToolboxSub, style: PType.labelSm.copyWith(color: c.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          PdfNovaScrollCue(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (icon, t) in [(Icons.title_rounded, l.formsAddText), (Icons.check_box_outlined, l.formsAddCheckbox), (Icons.draw_outlined, l.formsAddSignature)])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: StitchSmallButton(label: t, icon: icon, onPressed: () => _leave(() => context.pushReplacement('/create-form?doc=${widget.doc.id}'))),
                    ),
                ],
              ),
            ),
          ),
          ],
        ],
      ],
    );
    if (!focus) return list;
    return Stack(
      children: [
        Positioned.fill(child: list),
        const PositionedDirectional(top: 4, end: 4, child: DocumentFullscreenControl()),
      ],
    );
  }

  static String _initials(Map<String, String> p) {
    final name = p['fullName'] ?? [p['firstName'], p['lastName']].whereType<String>().join(' ');
    final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((s) => s[0].toUpperCase()).join();
  }

  Widget _field(BuildContext context, FormFieldInfo f, int n) {
    final l = context.l10n;
    final c = context.pc;
    final ro = f.readOnly;
    final filled = _filled(f);
    final label = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text('$n. ${f.name}', style: PType.titleSm.copyWith(color: c.textPrimary)),
        ),
        if (ro)
          StitchPill(l.formsReadOnly, icon: Icons.lock_outline_rounded)
        else if (f.kind == FormFieldKind.text)
          Text(
            l.formsEditable,
            style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
          ),
      ],
    );
    switch (f.kind) {
      case FormFieldKind.text:
        final ctrl = _ctrls.putIfAbsent(f.index, () => TextEditingController(text: _text(f)));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label,
            const SizedBox(height: 8),
            TextField(
              controller: ctrl,
              enabled: !ro,
              minLines: 1,
              maxLines: f.multiline ? 5 : 1,
              decoration: InputDecoration(
                hintText: ro ? l.formsReadOnly : null,
                suffixIcon: filled ? Icon(Icons.check_circle_outline_rounded, color: c.tertiary) : null,
              ),
              onChanged: (v) => setState(() => _values[f.index] = v),
            ),
          ],
        );
      case FormFieldKind.checkbox:
        final v = (_values[f.index] as bool?) ?? f.checked;
        return InkWell(
          onTap: ro ? null : () => setState(() => _values[f.index] = !v),
          child: Row(
            children: [
              Checkbox(value: v, onChanged: ro ? null : (x) => setState(() => _values[f.index] = x ?? false)),
              Expanded(child: label),
            ],
          ),
        );
      case FormFieldKind.radio:
        final sel = (_values[f.index] as int?) ?? f.selected.firstOrNull ?? -1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label,
            const SizedBox(height: 8),
            for (final (i, o) in f.options.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Material(
                  color: sel == i ? c.brandStrong : c.container,
                  borderRadius: BorderRadius.circular(PRadius.card),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.card),
                    onTap: ro ? null : () => setState(() => _values[f.index] = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          Icon(sel == i ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: sel == i ? Colors.white : c.outlineVariant),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              o,
                              style: PType.bodyMd.copyWith(color: sel == i ? Colors.white : c.textPrimary, fontWeight: sel == i ? FontWeight.w600 : FontWeight.w400),
                            ),
                          ),
                          if (sel == i) StitchPill(l.formsSelected, color: Colors.white, background: Colors.white24),
                        ],
                      ),
                    ),
                  ),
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
            const SizedBox(height: 8),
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
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, o) in f.options.indexed)
                  PdfNovaFilterChip(
                    label: o,
                    selected: sel.contains(i),
                    onTap: () {
                      if (ro) return;
                      setState(() => _values[f.index] = sel.contains(i) ? (List<int>.of(sel)..remove(i)) : [...sel, i]);
                    },
                  ),
              ],
            ),
          ],
        );
    }
  }
}

/// Fill ↔ build: the two form tools share these tabs.
Widget formTabs(BuildContext context, String docId, {required bool builder}) {
  final l = context.l10n;
  return PdfNovaSegmented<bool>(
    value: builder,
    onChanged: (v) {
      if (v != builder) context.pushReplacement(v ? '/create-form?doc=$docId' : '/forms?doc=$docId');
    },
    segments: [(value: false, label: l.formsTabFill, icon: Icons.edit_note_outlined), (value: true, label: l.formsTabBuild, icon: Icons.dynamic_form_outlined)],
  );
}
