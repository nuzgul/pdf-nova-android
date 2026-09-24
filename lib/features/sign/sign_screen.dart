import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/utilities/l10n_x.dart';
import '../image_to_pdf/image_to_pdf_screen.dart';
import '../page_organizer/page_grid.dart';
import '../pdf_editor/edit_items.dart';
import '../pdf_editor/editor_workspace.dart';
import '../pdf_editor/page_edit_canvas.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'signature_capture.dart';

enum _SignTab { saved, draw, type }

/// Stitch "Sign PDF". Image-based e-signature (drawn, typed or imported) placed on the page;
/// NOT a certificate-based digital signature, and the UI says so.
class SignScreen extends ConsumerStatefulWidget {
  const SignScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends ConsumerState<SignScreen> {
  final _history = EditHistory();
  final _pad = SignaturePadController();
  final _typed = TextEditingController();
  _SignTab _tab = _SignTab.saved;
  int _page = 0;
  String? _selected;
  bool _initials = false;
  bool _keep = false; // save for reuse: off unless the user opts in
  bool _dateStamp = false;
  int _ink = 0xFF171B26;
  int _typedFont = 0;

  static const _inks = [0xFF171B26, 0xFF1D3FBB, 0xFF3525CD];
  static const _typedStyles = [
    TextStyle(fontFamily: 'serif', fontStyle: FontStyle.italic, fontSize: 44),
    TextStyle(fontFamily: 'Inter', fontStyle: FontStyle.italic, fontWeight: FontWeight.w600, fontSize: 40),
    TextStyle(fontFamily: 'cursive', fontSize: 44),
  ];

  @override
  void dispose() {
    _pad.dispose();
    _typed.dispose();
    super.dispose();
  }

  /// Places a signature image centred on the current page, sized for signature / initials.
  Future<void> _place(String path, {required bool initials, required Size pageSize}) async {
    final image = await decodeImageFromList(await File(path).readAsBytes());
    final ratio = image.width / image.height;
    image.dispose();
    final w = (initials ? 70.0 : 160.0).clamp(20.0, pageSize.width * .8);
    final h = w / ratio;
    final box = Rect.fromCenter(center: Offset(pageSize.width / 2, pageSize.height * .7), width: w, height: h);
    final item = ImageItem(page: _page, box: box, path: path, isSignature: true);
    setState(() {
      _history.add(item);
      if (_dateStamp) {
        final date = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());
        _history.add(TextItem(page: _page, box: Rect.fromLTWH(box.left, box.bottom + 4, 140, 14), text: date, size: 10, color: 0xFF4B5563));
      }
      _selected = item.id;
    });
  }

  Future<void> _useDrawn(Size pageSize) async {
    final png = await strokesToPng(_pad.strokes, Color(_ink), 3);
    if (png == null || !mounted) return;
    final path = await storeSignature(ref, png, keep: _keep, kind: _initials ? 'initials' : 'signature');
    _pad.clear();
    await _place(path, initials: _initials, pageSize: pageSize);
  }

  Future<void> _useTyped(Size pageSize) async {
    final text = _typed.text.trim();
    if (text.isEmpty) return;
    final png = await typedToPng(text, _typedStyles[_typedFont].copyWith(color: Color(_ink)));
    if (!mounted) return;
    final path = await storeSignature(ref, png, keep: _keep, kind: _initials ? 'initials' : 'signature');
    await _place(path, initials: _initials, pageSize: pageSize);
  }

  Future<void> _import(Size pageSize) async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    final png = await cleanSignaturePhoto(paths.first);
    if (!mounted) return;
    final path = await storeSignature(ref, png, keep: _keep, kind: _initials ? 'initials' : 'signature');
    await _place(path, initials: _initials, pageSize: pageSize);
  }

  void _addField(String kind, Size pageSize) async {
    final l = context.l10n;
    final c = Offset(pageSize.width / 2, pageSize.height / 2);
    EditItem? item;
    switch (kind) {
      case 'date':
        final date = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());
        item = TextItem(
          page: _page,
          box: Rect.fromCenter(center: c, width: 110, height: 18),
          text: date,
          size: 12,
          color: _ink,
        );
      case 'text':
        final ctrl = TextEditingController();
        final t = await showPaperlySheet<String>(
          context,
          builder: (ctx) => PaperlySheetBody(
            icon: Icons.text_fields_rounded,
            title: l.editAddTextTitle,
            child: TextField(
              controller: ctrl,
              autofocus: true,
              decoration: InputDecoration(hintText: l.editTextHint),
            ),
            primary: PaperlyPrimaryButton(label: l.commonDone, onPressed: () => Navigator.pop(ctx, ctrl.text)),
          ),
        );
        if (t == null || t.trim().isEmpty) return;
        item = TextItem(
          page: _page,
          box: Rect.fromCenter(center: c, width: (t.length * 7.0 + 8).clamp(30, pageSize.width * .8), height: 18),
          text: t,
          size: 12,
          color: _ink,
        );
      case 'check':
        item = InkItem(
          page: _page,
          strokes: [
            [c + const Offset(-7, 0), c + const Offset(-2, 6), c + const Offset(8, -7)],
          ],
          color: _ink,
          width: 2.4,
        );
    }
    if (item == null || !mounted) return;
    setState(() {
      _history.add(item!);
      _selected = item.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) {
          final pg = pdf.pages[_page];
          final pageSize = Size(pg.width, pg.height);
          final selectedItem = _history.items.where((i) => i.id == _selected).firstOrNull;
          return ToolScaffold(
            toolId: 'sign',
            title: l.toolSign,
            subtitle: Text(
              '${doc.displayName} • ${l.commonPageOf(_page + 1, pdf.pages.length)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.bodySm.copyWith(color: c.textSecondary),
            ),
            unsavedChanges: _history.items.isNotEmpty,
            actions: [PaperlyIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.canUndo ? () => setState(_history.undo) : null)],
            actionLabel: l.signApply,
            actionIcon: Icons.check_circle_outline_rounded,
            canRun: _history.items.any((i) => i is ImageItem),
            bottomExtra: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(l.signNotDigital, style: PType.labelMd.copyWith(color: c.textTertiary)),
                  ),
                ],
              ),
            ),
            run: (progress) async {
              progress.indeterminate(l.processingSaving);
              final bytes = await applyEdits(doc.path, _history.items, password: password);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} signed.pdf', sourceType: SourceType.signed, bytes: bytes)]);
            },
            body: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.md, PSpace.md, 0),
                    child: Center(
                      child: PageEditCanvas(
                        doc: pdf,
                        pageIndex: _page,
                        items: _history.items.where((i) => i.page == _page).toList(),
                        tool: CanvasTool.select,
                        style: const ToolStyle(),
                        selectedId: _selected,
                        onAdd: (i) => setState(() => _history.add(i)),
                        onUpdate: (i) => setState(() => _history.replace(i)),
                        onSelect: (id) => setState(() => _selected = id),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: EditorPageBar(
                        page: _page,
                        count: pdf.pages.length,
                        onPage: (v) => setState(() {
                          _page = v;
                          _selected = null;
                        }),
                      ),
                    ),
                    if (selectedItem != null)
                      PaperlyIconButton(
                        icon: Icons.delete_outline_rounded,
                        tooltip: l.commonDelete,
                        color: c.error,
                        onPressed: () => setState(() {
                          _history.remove(selectedItem.id);
                          _selected = null;
                        }),
                      ),
                  ],
                ),
                _panel(context, pageSize),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _panel(BuildContext context, Size pageSize) {
    final l = context.l10n;
    final c = context.pc;
    final saved = ref.watch(savedSignaturesProvider).value ?? const <SavedSignature>[];
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .42),
      decoration: BoxDecoration(
        boxShadow: PShadow.modal(c),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(PRadius.sheet)),
      ),
      child: Material(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(PRadius.sheet)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, PSpace.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: c.divider, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: PSpace.sm),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final (t, icon, label) in [
                      (_SignTab.saved, Icons.bookmarks_outlined, l.signSaved),
                      (_SignTab.draw, Icons.gesture_rounded, l.signDraw),
                      (_SignTab.type, Icons.keyboard_outlined, l.signType),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: PaperlyFilterChip(label: label, icon: icon, selected: _tab == t, onTap: () => setState(() => _tab = t)),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: PaperlyFilterChip(label: l.signImport, icon: Icons.photo_camera_outlined, selected: false, onTap: () => _import(pageSize)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.sm),
              switch (_tab) {
                _SignTab.saved => _savedStrip(context, saved, pageSize),
                _SignTab.draw => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: c.container,
                        borderRadius: BorderRadius.circular(PRadius.card),
                        border: Border.all(color: c.border),
                      ),
                      child: Stack(
                        children: [
                          Positioned(left: 16, right: 16, bottom: 36, child: Divider(color: c.textTertiary.withValues(alpha: .5))),
                          Positioned.fill(
                            child: SignaturePad(controller: _pad, color: Color(_ink), width: 3, semanticLabel: l.signPadLabel),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        for (final ink in _inks)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Semantics(
                              selected: ink == _ink,
                              button: true,
                              label: l.signInkColor,
                              child: GestureDetector(
                                onTap: () => setState(() => _ink = ink),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  margin: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Color(ink),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: ink == _ink ? c.brand : Colors.transparent, width: 3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const Spacer(),
                        TextButton(onPressed: _pad.clear, child: Text(l.signClear)),
                        ListenableBuilder(
                          listenable: _pad,
                          builder: (_, _) => FilledButton(onPressed: _pad.isEmpty ? null : () => _useDrawn(pageSize), child: Text(l.signUse)),
                        ),
                      ],
                    ),
                  ],
                ),
                _SignTab.type => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _typed,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(hintText: l.signTypeHint),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 64,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final (i, st) in _typedStyles.indexed)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: PaperlyCard(
                                selected: i == _typedFont,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                onTap: () => setState(() => _typedFont = i),
                                child: Text(_typed.text.isEmpty ? l.signKindSignature : _typed.text, style: st.copyWith(fontSize: 24, color: Color(_ink))),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(onPressed: _typed.text.trim().isEmpty ? null : () => _useTyped(pageSize), child: Text(l.signUse)),
                    ),
                  ],
                ),
              },
              if (_tab != _SignTab.saved) ...[
                const SizedBox(height: PSpace.sm),
                PaperlySegmented<bool>(
                  segments: [(value: false, label: l.signKindSignature, icon: null), (value: true, label: l.signKindInitials, icon: null)],
                  value: _initials,
                  onChanged: (v) => setState(() => _initials = v),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _keep,
                  onChanged: (v) => setState(() => _keep = v ?? false),
                  title: Text(l.signKeep, style: PType.labelLg),
                  subtitle: Text(l.signKeepBody, style: PType.labelMd.copyWith(color: c.textTertiary)),
                ),
              ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _dateStamp,
                onChanged: (v) => setState(() => _dateStamp = v),
                secondary: Icon(Icons.event_outlined, color: c.brand),
                title: Text(l.signDateStamp, style: PType.labelLg),
              ),
              Text(l.signAddField, style: PType.labelMd.copyWith(color: c.textSecondary)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  PaperlyFilterChip(label: l.signFieldDate, icon: Icons.today_outlined, selected: false, onTap: () => _addField('date', pageSize)),
                  PaperlyFilterChip(label: l.signFieldText, icon: Icons.text_fields_rounded, selected: false, onTap: () => _addField('text', pageSize)),
                  PaperlyFilterChip(label: l.signFieldCheck, icon: Icons.check_rounded, selected: false, onTap: () => _addField('check', pageSize)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _savedStrip(BuildContext context, List<SavedSignature> saved, Size pageSize) {
    final l = context.l10n;
    final c = context.pc;
    return SizedBox(
      height: 112,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final s in saved)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SizedBox(
                width: 130,
                child: PaperlyCard(
                  padding: const EdgeInsets.all(8),
                  semanticLabel: s.kind == 'initials' ? l.signKindInitials : l.signKindSignature,
                  onTap: () => _place(s.path, initials: s.kind == 'initials', pageSize: pageSize),
                  onLongPress: () async {
                    final ok = await showPaperlyConfirm(context, title: l.signDeleteSaved, message: l.signDeleteSavedBody, confirmLabel: l.commonDelete, destructive: true);
                    if (ok) await deleteSavedSignature(ref, s);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.kind == 'initials' ? l.signKindInitials : l.signKindSignature, style: PType.labelSm.copyWith(color: c.textSecondary)),
                      Expanded(
                        child: Center(
                          child: Image.file(
                            File(s.path),
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(Icons.broken_image_outlined, color: c.textTertiary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SizedBox(
            width: 130,
            child: PaperlyCard(
              onTap: () => setState(() => _tab = _SignTab.draw),
              color: c.container,
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PaperlyIconTile(icon: Icons.add_rounded, size: 36, color: c.brand),
                  const SizedBox(height: 6),
                  Text(l.signAddNew, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
                  Text(l.signAddNewBody, style: PType.labelSm.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
