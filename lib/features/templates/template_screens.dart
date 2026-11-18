import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart' show SourceType;
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../tools/tool_scaffold.dart';
import 'my_designs.dart';
import 'template_catalog.dart';
import 'template_pdf.dart';

/// Printed labels in the UI language, with localized weekday names for planners.
Map<String, String> _labelsOf(BuildContext context) {
  final lang = Localizations.localeOf(context).toLanguageTag();
  final days = [for (var i = 0; i < 7; i++) DateFormat.E(lang).format(DateTime(2024, 1, 1 + i))]; // 1 Jan 2024 = Monday
  return templateLabels(context.l10n, days);
}

bool _rtl(BuildContext context) => Localizations.localeOf(context).languageCode == 'ar';

// ------------------------------------------------------------------------------------------------ previews

/// First page of a template as an image, rendered once per (template, language, content) and kept in a small cache.
class TemplatePageImage extends StatefulWidget {
  const TemplatePageImage({super.key, required this.template, this.values, this.design});
  final DocTemplate template;
  final Map<String, String>? values; // null = sample content
  final MyDesign? design; // drawn behind the page, text in its blank band (My designs)

  static final _cache = <String, Future<ui.Image>>{}; // insertion-ordered: oldest first

  @override
  State<TemplatePageImage> createState() => _TemplatePageImageState();
}

class _TemplatePageImageState extends State<TemplatePageImage> {
  Future<ui.Image>? _image;
  String? _key;

  Future<ui.Image> _render(Map<String, String> values, Map<String, String> labels, bool rtl, double width) async {
    final design = widget.design;
    final Uint8List bytes = design == null
        ? await renderTemplatePdf(widget.template, values, labels, rtl: rtl)
        : await onDesign(await renderTemplatePdf(widget.template, values, labels, rtl: rtl, top: design.top, bottom: design.bottom), design);
    final doc = await PdfDocument.openData(bytes);
    try {
      final page = doc.pages.first;
      final img = await page.render(fullWidth: width, fullHeight: width * page.height / page.width, backgroundColor: 0xFFFFFFFF);
      if (img == null) throw StateError('render');
      try {
        return await img.createImage();
      } finally {
        img.dispose();
      }
    } finally {
      await doc.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return LayoutBuilder(
      builder: (context, box) {
        final values = widget.values ?? templateSamples[widget.template.category]!;
        final lang = Localizations.localeOf(context).languageCode;
        // ponytail: 3 width buckets keep the cache small; a bucket is re-rendered only when a card grows past it.
        final px = ((box.maxWidth * MediaQuery.devicePixelRatioOf(context)) / 240).ceil().clamp(1, 4) * 240.0;
        final key = '${widget.template.id}|${widget.design?.id}|$lang|$px|${Object.hashAll(values.entries.map((e) => '${e.key}=${e.value}'))}';
        if (key != _key) {
          _key = key;
          final cache = TemplatePageImage._cache;
          _image = cache.remove(key) ?? _render(values, _labelsOf(context), _rtl(context), px);
          cache[key] = _image!; // most recent last
          while (cache.length > 48) {
            cache.remove(cache.keys.first);
          }
        }
        return FutureBuilder<ui.Image>(
          future: _image,
          builder: (context, snap) => snap.hasData
              ? RawImage(image: snap.data, fit: BoxFit.contain, filterQuality: FilterQuality.medium)
              : Center(
                  child: snap.hasError ? Icon(Icons.description_outlined, color: c.textTertiary) : SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2, color: c.iris)),
                ),
        );
      },
    );
  }
}

/// A4 sheet frame for previews: white paper, soft shadow.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child, this.radius = 6});
  final Widget child;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return AspectRatio(
      aspectRatio: 1 / 1.4142,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [BoxShadow(color: c.shadow.withValues(alpha: .10), blurRadius: 14, offset: const Offset(0, 5))],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: child),
      ),
    );
  }
}

// ------------------------------------------------------------------------------------------------ gallery

enum _Filter { all, free }

/// Create PDF → template gallery: search, Free / category chips, template cards with FREE or PRO status.
class CreatePdfScreen extends ConsumerStatefulWidget {
  const CreatePdfScreen({super.key, this.category});
  final String? category;
  @override
  ConsumerState<CreatePdfScreen> createState() => _CreatePdfScreenState();
}

class _CreatePdfScreenState extends ConsumerState<CreatePdfScreen> {
  _Filter _filter = _Filter.all;
  late TemplateCategory? _category = TemplateCategory.values.asNameMap()[widget.category];
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _filter = _Filter.all;
    _category = null;
    _query = '';
    _search.clear();
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final t in allTemplates)
        if ((_category == null || t.category == _category) &&
            (_filter == _Filter.all || !t.pro) &&
            (q.isEmpty || '${templateName(l, t)} ${templateCategoryName(l, t.category)} ${t.category.name}'.toLowerCase().contains(q)))
          t,
    ];
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: l.toolCreatePdf),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.md, PSpace.margin, 0),
            sliver: SliverList.list(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: PdfNovaTag(l.tplTitle.toUpperCase(), icon: Icons.auto_awesome_mosaic_outlined, tone: TagTone.brand),
                ),
                const SizedBox(height: PSpace.sm),
                Semantics(
                  header: true,
                  child: Text(_category == null ? l.tplAllTemplates : templateCategoryName(l, _category!), style: PType.displayLg.copyWith(fontSize: 26, color: c.textPrimary)),
                ),
                const SizedBox(height: 4),
                Text(l.tplSubtitle, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                const SizedBox(height: PSpace.md),
                // Pro (round 8 #63): the user's own letterheads / backgrounds, used like these templates.
                PdfNovaChoiceCard(
                  key: const Key('my-designs-card'),
                  title: l.myDesigns,
                  subtitle: l.myDesignsSub,
                  icon: Icons.collections_bookmark_outlined,
                  badge: ref.watch(isPremiumProvider) ? null : 'PRO',
                  selected: false,
                  trailingIcon: Icons.chevron_right_rounded,
                  onTap: () => ref.read(isPremiumProvider) ? context.push('/create/designs') : showMyDesignsProOffer(context),
                ),
                const SizedBox(height: PSpace.md),
                PdfNovaSearchField(hint: l.tplSearchHint, controller: _search, onChanged: (v) => setState(() => _query = v)),
                const SizedBox(height: PSpace.md),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: PdfNovaHScroll(
              padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
              children: [
                PdfNovaFilterChip(
                  label: l.chipAll,
                  selected: _filter == _Filter.all && _category == null,
                  onTap: () => setState(() {
                    _filter = _Filter.all;
                    _category = null;
                  }),
                ),
                PdfNovaFilterChip(label: l.tplFreeFilter, selected: _filter == _Filter.free, onTap: () => setState(() => _filter = _filter == _Filter.free ? _Filter.all : _Filter.free)),
                for (final cat in TemplateCategory.values)
                  PdfNovaFilterChip(
                    label: templateCategoryName(l, cat),
                    icon: templateCategoryIcon(cat),
                    selected: _category == cat,
                    onTap: () => setState(() => _category = _category == cat ? null : cat),
                  ),
              ],
            ),
          ),
          if (shown.isEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 320,
                child: PdfNovaEmptyState(
                  icon: Icons.search_off_rounded,
                  title: l.tplNoResults,
                  message: l.tplNoResultsBody,
                  actions: [PdfNovaSecondaryButton(label: l.tplResetFilters, onPressed: _reset)],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: width >= 900 ? 4 : (width >= 600 ? 3 : 2),
                  mainAxisSpacing: PSpace.md,
                  crossAxisSpacing: PSpace.gutterSm,
                  childAspectRatio: .56 / MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3),
                ),
                itemCount: shown.length,
                itemBuilder: (context, i) => _TemplateCard(template: shown[i]),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, PSpace.xl),
            sliver: SliverToBoxAdapter(
              child: PdfNovaChoiceCard(
                title: l.tplBlank,
                subtitle: l.tplBlankSub,
                icon: Icons.add_rounded,
                selected: false,
                trailingIcon: Icons.chevron_right_rounded,
                onTap: () => context.push('/text-to-pdf'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template});
  final DocTemplate template;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final t = template;
    final name = templateName(l, t);
    return Semantics(
      button: true,
      label: '$name, ${t.pro ? 'PRO' : l.tplFree}',
      excludeSemantics: true,
      onTap: () => context.push('/create/preview?id=${t.id}'),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: () => context.push('/create/preview?id=${t.id}'),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
                          child: Center(
                            child: _Sheet(radius: 3, child: TemplatePageImage(template: t)),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: PdfNovaTierPill(pro: t.pro, label: t.pro ? 'PRO' : l.tplFree),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.labelLg.copyWith(fontWeight: FontWeight.w700, color: c.textPrimary),
                ),
                Text(
                  templateCategoryName(l, t.category),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.labelSm.copyWith(color: c.textTertiary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------------------------------------ preview

/// Upgrade prompt, shown only when a free user tries to use a Pro template.
Future<void> showProTemplateSheet(BuildContext context) async {
  final l = context.l10n;
  final go = await showPdfNovaConfirm(context, title: l.tplProTitle, message: l.tplProBody, confirmLabel: l.tplUpgrade, cancelLabel: l.aiConsentNotNow, icon: Icons.workspace_premium_outlined);
  if (go && context.mounted) unawaited(context.push('/premium'));
}

class TemplatePreviewScreen extends ConsumerWidget {
  const TemplatePreviewScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final t = templateById(id);
    if (t == null) {
      return Scaffold(
        appBar: PdfNovaFlowHeader(title: l.toolCreatePdf),
        body: PdfNovaErrorState(title: l.errTitle, message: l.tplNoResults),
      );
    }
    final premium = ref.watch(isPremiumProvider);
    void use() => t.pro && !premium ? showProTemplateSheet(context) : context.push('/create/edit?id=${t.id}');
    return Scaffold(
      appBar: PdfNovaFlowHeader(
        title: templateName(l, t),
        subtitle: Text(templateCategoryName(l, t.category), style: PType.bodySm.copyWith(color: c.textSecondary)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          Row(
            children: [
              PdfNovaTierPill(pro: t.pro, label: t.pro ? 'PRO' : l.tplFree),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.tplFormatA4, style: PType.labelMd.copyWith(color: c.textSecondary)),
              ),
            ],
          ),
          const SizedBox(height: PSpace.md),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: _Sheet(child: TemplatePageImage(template: t)),
            ),
          ),
          const SizedBox(height: PSpace.lg),
          PdfNovaCapsLabel(l.tplEditableFields(t.fields.length)),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final f in t.fields) PdfNovaTag(templateFieldLabel(l, f.key), tone: TagTone.neutral)]),
          const SizedBox(height: PSpace.md),
          PdfNovaNoteCard(icon: Icons.edit_note_rounded, title: l.tplSampleNote),
          const SizedBox(height: 90),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.margin, PSpace.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PdfNovaPrimaryButton(label: l.tplUse, icon: t.pro && !premium ? Icons.workspace_premium_outlined : Icons.arrow_forward_rounded, onPressed: use),
              if (t.pro && !premium) ...[
                const SizedBox(height: 6),
                Text(
                  l.tplProIncluded,
                  textAlign: TextAlign.center,
                  style: PType.labelMd.copyWith(color: c.textTertiary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------------------------------------ editor

const _infoKeys = {'title', 'subtitle', 'invoiceNo', 'date', 'dueDate', 'currency', 'period', 'course', 'grade', 'subject'};
const _peopleKeys = {'company', 'from', 'billTo', 'client', 'to', 'name', 'jobTitle', 'email', 'phone', 'location', 'author', 'teacher', 'owner', 'organization', 'contact', 'closing', 'signature'};
const _totalsKeys = {'taxRate', 'notes', 'terms'};

/// Stitch "Template Editor" (design_reference/v2/template_editor.png): preview status and toggle, the mini
/// preview, then the template's fields in collapsible sections — document information, sender & recipient, line
/// items (one card per row: description, quantity, rate; add / delete), totals (calculated) & instructions,
/// content — and Preview PDF / Export PDF. Layout, fonts and colours stay the template's.
class TemplateEditorScreen extends ConsumerStatefulWidget {
  const TemplateEditorScreen({super.key, required this.id, this.designId});
  final String id;

  /// A design from My designs (Pro) drawn behind the template, the text placed in its blank band.
  final String? designId;
  @override
  ConsumerState<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends ConsumerState<TemplateEditorScreen> {
  late final DocTemplate? _t = templateById(widget.id);
  late final Map<String, TextEditingController> _fields = {
    if (_t != null)
      for (final f in _t.fields) f.key: TextEditingController(text: templateSamples[_t.category]![f.key] ?? ''),
  };

  /// Row fields ("a | b | c" lines) edited cell by cell: one controller per cell, written back into [_fields].
  late final Map<String, List<List<TextEditingController>>> _rows = {
    if (_t != null)
      for (final f in _t.fields)
        if (f.kind == FieldKind.rows) f.key: [for (final line in _fields[f.key]!.text.split('\n').where((l) => l.trim().isNotEmpty)) _rowOf(f.key, line.split('|').map((c) => c.trim()).toList())],
  };
  late Map<String, String> _previewValues = _values;
  bool _showPreview = true;
  bool _pending = false; // typed since the preview was last drawn
  bool _typed = false; // the user changed a field (unsaved changes)
  final _closed = <String>{}; // collapsed sections
  Timer? _debounce;

  Map<String, String> get _values => {for (final e in _fields.entries) e.key: e.value.text};

  static int _columns(String key) => key == 'figures' ? 2 : 3;

  List<TextEditingController> _rowOf(String key, List<String> cells) => [for (var i = 0; i < _columns(key); i++) TextEditingController(text: i < cells.length ? cells[i] : '')];

  void _syncRows(String key) {
    _fields[key]!.text = [for (final r in _rows[key]!) r.map((c) => c.text.replaceAll('|', '/').trim()).join(' | ')].join('\n');
    _changed();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    for (final c in _fields.values) {
      c.dispose();
    }
    for (final rows in _rows.values) {
      for (final r in rows) {
        for (final c in r) {
          c.dispose();
        }
      }
    }
    super.dispose();
  }

  void _changed() {
    _debounce?.cancel();
    setState(() => _pending = _typed = true);
    _debounce = Timer(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _previewValues = _values;
          _pending = false;
        });
      }
    });
  }

  String? _hint(AppLocalizations l, TemplateField f) => switch (f.kind) {
    FieldKind.list => l.tplHintList,
    FieldKind.rows => f.key == 'figures' ? l.tplHintFigures : l.tplHintRows,
    FieldKind.text when f.key == 'experience' || f.key == 'education' || f.key == 'body' && _t!.category == TemplateCategory.report => l.tplHintEntries,
    _ => null,
  };

  static double _num(String v) => double.tryParse(v.replaceAll(RegExp(r'[^0-9.,-]'), '').replaceAll(',', '.')) ?? 0;

  static IconData? _iconFor(String key) => switch (key) {
    'invoiceNo' => Icons.tag_rounded,
    'date' || 'period' => Icons.calendar_today_outlined,
    'dueDate' => Icons.event_repeat_outlined,
    'email' || 'contact' => Icons.mail_outline_rounded,
    'phone' => Icons.call_outlined,
    'company' || 'from' || 'organization' => Icons.storefront_outlined,
    'billTo' || 'client' || 'to' => Icons.business_outlined,
    'name' || 'author' || 'teacher' || 'owner' || 'signature' => Icons.person_outline_rounded,
    'location' => Icons.place_outlined,
    'jobTitle' => Icons.work_outline_rounded,
    'title' || 'subtitle' || 'subject' => Icons.title_rounded,
    'taxRate' => Icons.percent_rounded,
    _ => null,
  };

  Future<void> _pickDate(String key) async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: now, firstDate: DateTime(now.year - 10), lastDate: DateTime(now.year + 10));
    if (d == null || !mounted) return;
    _fields[key]!.text = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(d);
    _changed();
  }

  /// The whole page, zoomable, with what is typed now.
  Future<void> _fullPreview(DocTemplate t, MyDesign? design) => showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: 16),
              Expanded(
                child: Text(ctx.l10n.tplPreviewPdf, style: PType.titleMd.copyWith(color: ctx.pc.textPrimary)),
              ),
              IconButton(tooltip: MaterialLocalizations.of(ctx).closeButtonLabel, icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
            ],
          ),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: InteractiveViewer(
                maxScale: 4,
                child: _Sheet(
                  child: TemplatePageImage(template: t, values: _values, design: design),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final t = _t;
    final premium = ref.watch(isPremiumProvider);
    final wantsDesign = widget.designId != null;
    final designs = wantsDesign && premium ? ref.watch(myDesignsProvider) : null;
    final design = designs?.value?.where((d) => d.id == widget.designId).firstOrNull;
    if (designs != null && design == null) {
      return Scaffold(
        appBar: PdfNovaFlowHeader(title: l.myDesigns),
        body: designs.isLoading ? const Center(child: CircularProgressIndicator()) : PdfNovaErrorState(title: l.errTitle, message: l.myDesignsEmpty),
      );
    }
    if (t == null || ((t.pro || wantsDesign) && !premium)) {
      return Scaffold(
        appBar: PdfNovaFlowHeader(title: l.toolCreatePdf),
        body: PdfNovaEmptyState(
          icon: Icons.workspace_premium_outlined,
          title: wantsDesign ? l.myDesignsProTitle : l.tplProTitle,
          message: wantsDesign ? l.myDesignsProBody : l.tplProBody,
          actions: [PdfNovaPrimaryButton(label: l.tplUpgrade, onPressed: () => context.push('/premium'))],
        ),
      );
    }
    final labels = _labelsOf(context);
    final rtl = _rtl(context);
    final name = templateName(l, t);
    final valid = _fields.values.any((c) => c.text.trim().isNotEmpty);
    final rowFields = [
      for (final f in t.fields)
        if (f.kind == FieldKind.rows) f,
    ];
    final priced = rowFields.where((f) => _columns(f.key) == 3).firstOrNull; // items / pricing: description | qty | price
    final info = [
      for (final f in t.fields)
        if (_infoKeys.contains(f.key)) f,
    ];
    final people = [
      for (final f in t.fields)
        if (_peopleKeys.contains(f.key)) f,
    ];
    final totals = [
      for (final f in t.fields)
        if (priced != null && _totalsKeys.contains(f.key)) f,
    ];
    final content = [
      for (final f in t.fields)
        if (!info.contains(f) && !people.contains(f) && !totals.contains(f) && f.kind != FieldKind.rows) f,
    ];
    final currency = _fields['currency']?.text.trim() ?? '';
    String money(double v) => '$currency${NumberFormat('#,##0.00').format(v)}';
    final subtotal = priced == null ? 0.0 : _rows[priced.key]!.fold<double>(0, (s, r) => s + (r[1].text.trim().isEmpty ? 1 : _num(r[1].text)) * _num(r[2].text));
    final taxRate = _fields.containsKey('taxRate') ? _num(_fields['taxRate']!.text) : 0.0;

    InputDecoration deco({IconData? icon, String? hint, String? helper, Widget? suffix}) => InputDecoration(
      isDense: true,
      hintText: hint,
      helperText: helper,
      helperMaxLines: 2,
      prefixIcon: icon == null ? null : Icon(icon, size: 20, color: c.textSecondary),
      suffixIcon: suffix,
    );

    Widget field(TemplateField f) {
      final isDate = f.key == 'date' || f.key == 'dueDate';
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              templateFieldLabel(l, f.key),
              style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            if (f.key == 'currency') ...[
              Row(
                children: [
                  for (final (i, (sym, label)) in const [(r'$', r'USD ($)'), ('€', 'EUR (€)'), ('£', 'GBP (£)')].indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: currency == sym,
                        child: Material(
                          color: currency == sym ? c.brandStrong : c.surfaceContainer.withValues(alpha: .6),
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            onTap: () {
                              _fields['currency']!.text = sym;
                              _changed();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: PType.labelMd.copyWith(color: currency == sym ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _fields[f.key],
              onChanged: (_) => _changed(),
              minLines: f.kind == FieldKind.line ? 1 : 3,
              maxLines: f.kind == FieldKind.line ? 1 : 10,
              keyboardType: f.key == 'email'
                  ? TextInputType.emailAddress
                  : f.key == 'phone'
                  ? TextInputType.phone
                  : f.key == 'taxRate'
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : f.kind == FieldKind.line
                  ? TextInputType.text
                  : TextInputType.multiline,
              decoration: deco(
                icon: f.kind == FieldKind.line ? _iconFor(f.key) : null,
                hint: f.key == 'currency' ? l.tplCurrencyHint : null,
                helper: _hint(l, f),
                suffix: isDate ? IconButton(tooltip: l.tplPickDate, icon: const Icon(Icons.edit_calendar_outlined, size: 20), onPressed: () => _pickDate(f.key)) : null,
              ),
            ),
          ],
        ),
      );
    }

    Widget section(String id, IconData icon, String title, String sub, List<Widget> children, {Widget? badge}) {
      final open = !_closed.contains(id);
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: PShadow.card(c)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(PRadius.sm),
                onTap: () => setState(() => open ? _closed.add(id) : _closed.remove(id)),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Icon(icon, size: 20, color: c.brandStrong),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: PType.titleMd.copyWith(color: c.textPrimary)),
                          Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                    ?badge,
                    Semantics(
                      label: open ? MaterialLocalizations.of(context).collapsedIconTapHint : MaterialLocalizations.of(context).expandedIconTapHint,
                      child: Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              if (open) ...[const SizedBox(height: 12), ...children],
            ],
          ),
        ),
      );
    }

    Widget rowsEditor(TemplateField f) {
      final rows = _rows[f.key]!;
      final three = _columns(f.key) == 3;
      Widget cell(TextEditingController ctrl, String label, {bool number = false, int flex = 1}) => Expanded(
        flex: flex,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
          child: Row(
            children: [
              Text(label, style: PType.labelSm.copyWith(color: c.textSecondary)),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: ctrl,
                  onChanged: (_) => _syncRows(f.key),
                  textAlign: number ? TextAlign.end : TextAlign.start,
                  keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
                  style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, r) in rows.indexed)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 4, 8),
              decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: r[0],
                          onChanged: (_) => _syncRows(f.key),
                          style: PType.titleSm.copyWith(color: c.textPrimary),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: false,
                            hintText: three ? l.tplRowDescription : l.tplRowLabel,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l.commonDelete,
                        icon: Icon(Icons.delete_outline_rounded, size: 20, color: c.textSecondary),
                        onPressed: () {
                          final removed = rows.removeAt(i);
                          _syncRows(f.key);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            for (final ctrl in removed) {
                              ctrl.dispose();
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: Row(
                      children: three ? [cell(r[1], l.tplRowQty, number: true), const SizedBox(width: 8), cell(r[2], l.tplRowRate, number: true, flex: 3)] : [cell(r[1], l.tplRowValue, flex: 1)],
                    ),
                  ),
                ],
              ),
            ),
          Material(
            color: c.brandTint.withValues(alpha: .6),
            borderRadius: BorderRadius.circular(PRadius.card),
            child: InkWell(
              borderRadius: BorderRadius.circular(PRadius.card),
              onTap: () {
                rows.add(_rowOf(f.key, three ? ['', '1', ''] : ['', '']));
                _syncRows(f.key);
              },
              child: SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline_rounded, size: 20, color: c.brandStrong),
                    const SizedBox(width: 8),
                    Text(
                      three ? l.tplAddLine : l.tplAddRow,
                      style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    Widget totalLine(String label, String value, {bool strong = false, Widget? chip}) => Padding(
      padding: EdgeInsets.symmetric(vertical: strong ? 6 : 3),
      child: Row(
        children: [
          Flexible(
            child: PdfNovaFitText(
              label,
              maxLines: 2,
              style: strong ? PType.titleMd.copyWith(color: c.textPrimary) : PType.bodySm.copyWith(color: c.textSecondary),
            ),
          ),
          if (chip != null) ...[const SizedBox(width: 6), chip],
          const Spacer(),
          const SizedBox(width: 8),
          Text(
            value,
            style: strong ? PType.titleMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w700) : PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );

    return ToolScaffold(
      toolId: 'create_pdf',
      unsavedChanges: _typed,
      title: name,
      overline: design == null ? templateCategoryName(l, t.category) : '${l.myDesigns} · ${design.name}',
      actionLabel: l.tplExport,
      actionIcon: Icons.file_download_outlined,
      canRun: valid,
      secondaryAction: (label: l.tplPreviewPdf, icon: Icons.preview_outlined, onPressed: () => _fullPreview(t, design)),
      run: (progress) async {
        progress.indeterminate(l.processingSaving);
        final plain = await renderTemplatePdf(t, _values, labels, rtl: rtl, top: design?.top ?? 40, bottom: design?.bottom ?? 44);
        final bytes = design == null ? plain : await onDesign(plain, design);
        final base = (_values['title'] ?? _values['name'] ?? '').trim();
        return ToolOutput([ToolResultFile(name: '${base.isEmpty ? name : base}.pdf', sourceType: SourceType.converted, bytes: bytes)]);
      },
      body: ListView(
        padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PdfNovaTierPill(pro: t.pro, label: t.pro ? 'PRO' : l.tplFree),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.pill)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _pending ? l.tplUpdating : l.tplUpToDate,
                            style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Text(l.tplFormatA4, style: PType.labelMd.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: c.brandTint,
                borderRadius: BorderRadius.circular(PRadius.sm),
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.sm),
                  onTap: () => setState(() => _showPreview = !_showPreview),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_showPreview ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: c.brandStrong),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .3),
                          child: Text(
                            _showPreview ? l.tplHidePreview : l.tplShowPreview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSize(
            duration: PMotion.of(context, PMotion.expand),
            curve: PMotion.expandCurve,
            alignment: Alignment.topCenter,
            child: _showPreview
                ? Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: PShadow.md(c)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.picture_as_pdf_outlined, size: 20, color: c.brandStrong),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l.tplMiniPreview,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.titleSm.copyWith(color: c.textPrimary),
                              ),
                            ),
                            const SizedBox(width: 6),
                            StitchBadge(l.commonPageN(1), tone: StitchBadgeTone.neutral, pill: true),
                            const Spacer(),
                            Icon(valid ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded, size: 16, color: valid ? c.tertiary : c.warningOn),
                            const SizedBox(width: 2),
                            Text(
                              valid ? l.tplValid : l.tplEmpty,
                              style: PType.labelSm.copyWith(color: valid ? c.tertiary : c.warningOn, fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              tooltip: l.tplPreviewPdf,
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.fullscreen_rounded, size: 20, color: c.textSecondary),
                              onPressed: () => _fullPreview(t, design),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .7), borderRadius: BorderRadius.circular(PRadius.card)),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .6),
                              child: _Sheet(
                                child: TemplatePageImage(template: t, values: _previewValues, design: design),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (info.isNotEmpty) section('info', Icons.description_outlined, l.tplSecInfo, l.tplSecInfoSub, [for (final f in info) field(f)]),
          if (people.isNotEmpty) section('people', Icons.group_outlined, l.tplSecPeople, l.tplSecPeopleSub, [for (final f in people) field(f)]),
          for (final f in rowFields)
            section(
              'rows.${f.key}',
              Icons.table_rows_outlined,
              templateFieldLabel(l, f.key),
              _hint(l, f) ?? '',
              [rowsEditor(f)],
              badge: Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: StitchBadge(l.tplRowsCount(_rows[f.key]!.length), tone: StitchBadgeTone.brand, pill: true),
              ),
            ),
          if (priced != null)
            section('totals', Icons.payments_outlined, l.tplSecTotals, l.tplSecTotalsSub, [
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
                child: Column(
                  children: [
                    if (_fields.containsKey('taxRate')) ...[
                      totalLine(l.tplSubtotal, money(subtotal)),
                      totalLine(l.tplTaxRate, money(subtotal * taxRate / 100), chip: StitchBadge('${taxRate.toStringAsFixed(taxRate % 1 == 0 ? 0 : 1)}%', tone: StitchBadgeTone.brand)),
                      Divider(height: 12, color: c.border),
                    ],
                    totalLine(l.tplTotal, money(subtotal * (1 + taxRate / 100)), strong: true),
                  ],
                ),
              ),
              for (final f in totals) field(f),
            ]),
          if (content.isNotEmpty) section('content', Icons.notes_rounded, l.tplSecContent, l.tplSecContentSub, [for (final f in content) field(f)]),
        ],
      ),
    );
  }
}
