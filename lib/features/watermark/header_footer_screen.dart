import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/header_footer.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/sf_ops.dart' show Fonts;
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../image_to_pdf/image_to_pdf_screen.dart' show pickImagesToWork;
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import '../tools/workspace_ui.dart';

const _palette = [0xFF171B26, 0xFF6B7280, 0xFF4F46E5, 0xFFDC2626, 0xFF059669];

String hfContentLabel(AppLocalizations l, HfContent c) => switch (c) {
  HfContent.blank => l.hfBlank,
  HfContent.text => l.hfText,
  HfContent.pageNumber => l.hfPageNumber,
  HfContent.pageOfTotal => l.hfPageOfTotalLabel,
  HfContent.totalPages => l.hfTotalPages,
  HfContent.date => l.hfDate,
  HfContent.fileName => l.hfFileName,
  HfContent.image => l.hfImage,
};

/// A header/footer font's name in the picker ("Default", "Arial-compatible", "Times"…).
String hfFontName(AppLocalizations l, HfFont f) => switch (f) {
  HfFont.sans => l.hfFontDefault,
  HfFont.arial => l.hfFontCompatible('Arial'),
  HfFont.helvetica => l.hfFontCompatible('Helvetica'),
  HfFont.serif => 'Times',
  HfFont.georgia => l.hfFontCompatible('Georgia'),
  HfFont.mono => 'Courier',
  HfFont.roboto => 'Roboto',
  HfFont.openSans => 'Open Sans',
  HfFont.lato => 'Lato',
  HfFont.montserrat => 'Montserrat',
};

/// Stitch "Header & Footer Studio" (design_reference/v2/header_footer.png): left, centre and right slots for the
/// header and the footer, each holding text (with {page} {total} {date} {filename} tokens), a page number,
/// "Page X of Y", the total, the date, the file name or a logo. The preview updates with every change and zooms
/// onto the band being edited.
class HeaderFooterScreen extends ConsumerStatefulWidget {
  const HeaderFooterScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<HeaderFooterScreen> createState() => _HeaderFooterScreenState();
}

const _defaultSpec = HeaderFooterSpec(
  footer: [
    HfZone(content: HfContent.fileName),
    HfZone(content: HfContent.pageOfTotal),
    HfZone(content: HfContent.date),
  ],
);

class _HeaderFooterScreenState extends ConsumerState<HeaderFooterScreen> {
  HeaderFooterSpec _spec = _defaultSpec;
  bool _header = false; // editing the footer first: that's where most people start
  bool _rules = false; // the "Tokens & rules" tab
  bool _focus = false; // preview zoomed on the band being edited (top for the header, bottom for the footer)
  int _zone = 1;
  int _previewPage = 0;
  bool _allPages = true;
  String _dateFormat = 'yMMMd'; // DateFormat skeleton / pattern for the date zone and {date}
  final _range = TextEditingController();
  // One text field per slot (header and footer × left, centre, right).
  final _texts = {
    for (final h in const [true, false])
      for (var z = 0; z < 3; z++) (h, z): TextEditingController(),
  };
  final _focusNodes = {
    for (final h in const [true, false])
      for (var z = 0; z < 3; z++) (h, z): FocusNode(),
  };
  final _textKeys = {
    for (final h in const [true, false])
      for (var z = 0; z < 3; z++) (h, z): GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    for (final h in const [true, false]) {
      for (var z = 0; z < 3; z++) {
        _texts[(h, z)]!.text = (h ? _spec.header : _spec.footer)[z].text;
        _focusNodes[(h, z)]!.addListener(() {
          if (_focusNodes[(h, z)]!.hasFocus && mounted) {
            setState(() {
              _header = h;
              _zone = z;
              _focus = true;
            });
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _range.dispose();
    for (final c in _texts.values) {
      c.dispose();
    }
    for (final f in _focusNodes.values) {
      f.dispose();
    }
    super.dispose();
  }

  /// After "Text" is chosen: bring its field into view and put the cursor in it (the keyboard opens).
  void _editText(int zone) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = _textKeys[(_header, zone)]!.currentContext;
      if (field == null || !mounted) return;
      final still = MediaQuery.disableAnimationsOf(context);
      Scrollable.ensureVisible(field, alignment: .25, duration: still ? Duration.zero : const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
      _focusNodes[(_header, zone)]!.requestFocus();
    });
  }

  List<HfZone> get _zones => _header ? _spec.header : _spec.footer;

  void _setZone(int zone, HfZone z) {
    final zones = [..._zones]..[zone] = z;
    setState(() {
      _spec = _header ? _spec.copyWith(header: zones) : _spec.copyWith(footer: zones);
      _zone = zone;
      _focus = true;
    });
  }

  void _select({bool? header, int? zone}) {
    setState(() {
      _header = header ?? _header;
      _zone = zone ?? _zone;
      _focus = true;
    });
  }

  void _reset() {
    setState(() {
      _spec = _defaultSpec;
      _allPages = true;
      _range.clear();
      _dateFormat = 'yMMMd';
      for (final h in const [true, false]) {
        for (var z = 0; z < 3; z++) {
          _texts[(h, z)]!.text = (h ? _spec.header : _spec.footer)[z].text;
        }
      }
    });
  }

  Future<void> _pickImage(int zone) async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    var bytes = await File(paths.first).readAsBytes();
    final ext = p.extension(paths.first).toLowerCase();
    if (ext != '.png' && ext != '.jpg' && ext != '.jpeg') {
      final decoded = img.decodeImage(bytes); // WEBP → PNG (PDF pictures are JPEG or PNG)
      if (decoded == null) return;
      bytes = img.encodePng(decoded);
    }
    ref.read(documentRepositoryProvider).discardTemp(paths).ignore();
    _setZone(zone, _zones[zone].copyWith(content: HfContent.image, image: () => bytes));
  }

  void _insertToken(String token) {
    final ctrl = _texts[(_header, _zone)]!;
    if (_zones[_zone].content != HfContent.text) _setZone(_zone, _zones[_zone].copyWith(content: HfContent.text));
    ctrl.text = '${ctrl.text}${ctrl.text.isEmpty || ctrl.text.endsWith(' ') ? '' : ' '}$token';
    _setZone(_zone, _zones[_zone].copyWith(content: HfContent.text, text: ctrl.text));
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
          final count = pdf.pages.length;
          Set<int>? pages;
          String? rangeError;
          if (!_allPages) {
            try {
              pages = parsePageSelection(_range.text, count).toSet();
            } on FormatException {
              rangeError = l.rangeSyntax;
            }
          }
          final spec = _spec.copyWith(
            pages: () => pages,
            fileName: doc.displayName,
            dateText: DateFormat(_dateFormat, Localizations.localeOf(context).toLanguageTag()).format(DateTime.now()),
            pageOfTotal: l.hfPageOfTotal('{page}', '{total}'),
          );
          final preview = _previewPage.clamp(0, count - 1);
          final effective = [
            for (var i = 1; i <= count; i++)
              if ((pages == null || pages.contains(i)) && !(spec.skipFirst && i == 1)) i,
          ];
          final first = pdf.pages.first;
          int mm(double pt) => (pt / 72 * 25.4).round();
          final (pw, ph) = (mm(first.width), mm(first.height));
          return ToolScaffold(
            toolId: 'header_footer',
            title: l.toolHeaderFooter,
            actionLabel: l.hfApplyTo(effective.length),
            actionIcon: Icons.check_circle_outline_rounded,
            canRun: !spec.isEmpty && (_allPages || pages != null) && effective.isNotEmpty,
            unsavedChanges: !_spec.isEmpty,
            secondaryAction: (label: l.hfReset, icon: Icons.restart_alt_rounded, onPressed: _reset),
            run: (progress) async {
              progress.indeterminate(null);
              final files = await loadHfFonts(spec);
              final bytes = await applyHeaderFooter(await File(doc.path).readAsBytes(), await Fonts.load(), spec, password: password, font: files.font, fallback: files.fallback);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} header footer.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            body: ListView(
              padding: const EdgeInsets.all(PSpace.margin),
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Icon(Icons.picture_as_pdf_outlined, size: 18, color: c.brandStrong),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.titleSm.copyWith(color: c.textPrimary),
                            ),
                            Text(
                              '${l.commonPages(count)} • ${first.width > first.height ? l.designLandscape : l.designPortrait} ($pw × $ph mm)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.bodySm.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      StitchPill(l.extractImagesReady, color: c.successOn, background: c.successTint.withValues(alpha: .6)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 18, color: c.brandStrong),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(l.hfPreviewing(preview + 1, count), style: PType.titleSm.copyWith(color: c.textPrimary)),
                    ),
                    if (count > 1)
                      Container(
                        decoration: BoxDecoration(color: c.brandTint.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l.editPrevPage,
                              visualDensity: VisualDensity.compact,
                              onPressed: preview > 0 ? () => setState(() => _previewPage = preview - 1) : null,
                              icon: const Icon(Icons.chevron_left_rounded, size: 18),
                            ),
                            Text(
                              l.hfPg(preview + 1),
                              style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              tooltip: l.editNextPage,
                              visualDensity: VisualDensity.compact,
                              onPressed: preview < count - 1 ? () => setState(() => _previewPage = preview + 1) : null,
                              icon: const Icon(Icons.chevron_right_rounded, size: 18),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.brandTint.withValues(alpha: .35), borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    children: [
                      SizedBox(
                        height: (MediaQuery.sizeOf(context).height * .42).clamp(240.0, 420.0),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: PinchZoomArea(
                                child: HeaderFooterPreview(pdf: pdf, pageIndex: preview, spec: spec, header: _header, zone: _zone, focused: _focus),
                              ),
                            ),
                            PositionedDirectional(
                              end: 6,
                              top: 6,
                              child: StitchPill(l.hfLiveRender, icon: Icons.circle, color: c.successOn, background: c.card),
                            ),
                            // Away from the band being looked at: top corner for the footer, bottom corner otherwise.
                            PositionedDirectional(
                              end: 0,
                              top: _focus && !_header ? 36 : null,
                              bottom: _focus && !_header ? null : 0,
                              child: PdfNovaIconButton(
                                icon: _focus ? Icons.zoom_out_map_rounded : Icons.zoom_in_rounded,
                                tooltip: _focus ? l.hfShowPage : (_header ? l.hfZoomHeader : l.hfZoomFooter),
                                tinted: true,
                                size: 40,
                                onPressed: () => setState(() => _focus = !_focus),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.hfMirrorsCaption,
                        textAlign: TextAlign.center,
                        style: PType.bodySm.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PSpace.md),
                // Same tabs as Watermark / Page numbers (design_screen.dart); this screen keeps its own zoomed preview.
                PdfNovaSegmented<int>(
                  value: 2,
                  onChanged: (v) {
                    if (v != 2) context.pushReplacement('/design?type=${v == 0 ? 'watermark' : 'page_numbers'}&doc=${widget.docId}');
                  },
                  segments: [(value: 0, label: l.toolWatermark, icon: null), (value: 1, label: l.toolPageNumbers, icon: null), (value: 2, label: l.toolHeaderFooter, icon: null)],
                ),
                const SizedBox(height: 8),
                PdfNovaSegmented<int>(
                  segments: [(value: 0, label: l.hfHeaderSetup, icon: null), (value: 1, label: l.hfFooterSetup, icon: null), (value: 2, label: l.hfTokensRules, icon: null)],
                  value: _rules ? 2 : (_header ? 0 : 1),
                  onChanged: (v) {
                    if (v == 2) {
                      setState(() => _rules = true);
                    } else {
                      setState(() => _rules = false);
                      _select(header: v == 0);
                    }
                  },
                ),
                const SizedBox(height: PSpace.md),
                if (_rules) ..._rulesTab(l, c, doc) else ...[_slotsCard(l, c, doc), const SizedBox(height: PSpace.md), _typographyCard(l, c)],
                const SizedBox(height: PSpace.md),
                _scopeCard(l, c, rangeError, effective),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _card(List<Widget> children) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _cardHead(IconData icon, String title, String sub, {Widget? trailing}) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Icon(icon, size: 18, color: c.brandStrong),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  /// What a zone shows once resolved (the value line under a non-text slot).
  String _resolved(AppLocalizations l, HfZone z, Document doc) {
    final count = doc.pageCount ?? 1;
    final date = DateFormat(_dateFormat, Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());
    return switch (z.content) {
      HfContent.pageNumber => '1',
      HfContent.pageOfTotal => l.hfPageOfTotal('1', '$count'),
      HfContent.totalPages => '$count',
      HfContent.date => date,
      HfContent.fileName => doc.displayName,
      HfContent.image => z.image == null ? l.hfChooseImage : l.hfImage,
      HfContent.blank => l.hfBlank,
      HfContent.text => z.text,
    };
  }

  Widget _slotsCard(AppLocalizations l, PdfNovaColors c, Document doc) {
    final zones = _zones;
    return _card([
      _cardHead(Icons.view_column_outlined, _header ? l.hfHeaderSlots : l.hfFooterSlots, l.hfSlotsSub, trailing: StitchPill(l.hfAutoAlign)),
      for (final (i, name, icon) in [
        (0, l.hfLeftSlot, Icons.align_horizontal_left_rounded),
        (1, l.hfCenterSlot, Icons.align_horizontal_center_rounded),
        (2, l.hfRightSlot, Icons.align_horizontal_right_rounded),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GestureDetector(
            onTap: () => _select(zone: i),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.container,
                borderRadius: BorderRadius.circular(PRadius.card),
                border: Border.all(color: i == _zone ? c.brandStrong : Colors.transparent, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 18, color: c.textSecondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(name, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 170),
                        child: StitchDropdown<HfContent>(
                          value: zones[i].content,
                          items: [for (final k in HfContent.values) (value: k, label: hfContentLabel(l, k))],
                          onChanged: (k) {
                            _select(zone: i);
                            if (k == HfContent.image && zones[i].image == null) {
                              _pickImage(i);
                              return;
                            }
                            _setZone(i, zones[i].copyWith(content: k));
                            if (k == HfContent.text) _editText(i);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (zones[i].content == HfContent.text)
                    TextField(
                      key: _textKeys[(_header, i)],
                      controller: _texts[(_header, i)],
                      focusNode: _focusNodes[(_header, i)],
                      textInputAction: TextInputAction.done,
                      onChanged: (v) => _setZone(i, zones[i].copyWith(text: v)),
                      decoration: InputDecoration(fillColor: c.card, hintText: _header ? l.hfEnterHeaderText : l.hfEnterFooterText),
                    )
                  else if (zones[i].content == HfContent.image)
                    Row(
                      children: [
                        if (zones[i].image != null)
                          Container(
                            height: 44,
                            constraints: const BoxConstraints(maxWidth: 120),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
                            child: Image.memory(zones[i].image!, fit: BoxFit.contain),
                          ),
                        const SizedBox(width: 8),
                        StitchSmallButton(label: zones[i].image == null ? l.hfChooseImage : l.hfChangeImage, icon: Icons.image_outlined, onPressed: () => _pickImage(i)),
                      ],
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              zones[i].content == HfContent.blank ? l.hfBlankSlot : l.hfValue(_resolved(l, zones[i], doc)),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: PType.bodySm.copyWith(color: c.textSecondary),
                            ),
                          ),
                          if (zones[i].content != HfContent.blank)
                            Text(
                              zones[i].content == HfContent.date ? l.hfLocalized : l.hfDynamic,
                              style: PType.labelSm.copyWith(color: c.successOn, fontWeight: FontWeight.w600),
                            ),
                        ],
                      ),
                    ),
                  if (i == _zone && zones[i].content == HfContent.text) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final (token, name) in [('{page}', l.designTokenPage), ('{total}', l.designTokenTotal), ('{date}', l.designTokenDate), ('{filename}', l.designTokenFile)])
                          ActionChip(visualDensity: VisualDensity.compact, label: Text(name), onPressed: () => _insertToken(token)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      if (zones.any((z) => z.content == HfContent.image)) ...[
        Text('${l.hfImageSize}: ${_spec.imageHeight.round()} pt', style: PType.labelMd.copyWith(color: c.textSecondary)),
        Slider(
          value: _spec.imageHeight,
          min: 12,
          max: 72,
          onChanged: (v) => setState(() => _spec = _spec.copyWith(imageHeight: v)),
        ),
      ],
    ]);
  }

  Widget _typographyCard(AppLocalizations l, PdfNovaColors c) {
    final mm = (_spec.margin / 72 * 25.4).round();
    return _card([
      _cardHead(Icons.format_shapes_outlined, l.hfTypography, l.hfTypographySub),
      Text(l.hfFont, style: PType.labelMd.copyWith(color: c.textSecondary)),
      const SizedBox(height: 6),
      PdfNovaScrollCue(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in HfFont.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Material(
                    color: _spec.font == f ? c.brandStrong : c.surfaceContainer,
                    borderRadius: BorderRadius.circular(PRadius.card),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(PRadius.card),
                      onTap: () => setState(() => _spec = _spec.copyWith(font: f)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        child: Text(
                          hfFontName(l, f),
                          style: TextStyle(
                            fontFamily: hfPreviewFamily(f),
                            fontSize: 14,
                            color: _spec.font == f ? Colors.white : c.textPrimary,
                            fontWeight: _spec.font == f ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.hfTypeSize, style: PType.labelMd.copyWith(color: c.textSecondary)),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: l.commonDecrease,
                        onPressed: _spec.fontSize > 6 ? () => setState(() => _spec = _spec.copyWith(fontSize: (_spec.fontSize - .5).clamp(6, 24))) : null,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      Expanded(
                        child: Text(
                          '${_spec.fontSize.toStringAsFixed(1)} pt',
                          textAlign: TextAlign.center,
                          style: PType.titleSm.copyWith(color: c.textPrimary),
                        ),
                      ),
                      IconButton(
                        tooltip: l.commonIncrease,
                        onPressed: _spec.fontSize < 24 ? () => setState(() => _spec = _spec.copyWith(fontSize: (_spec.fontSize + .5).clamp(6, 24))) : null,
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.hfWeight, style: PType.labelMd.copyWith(color: c.textSecondary)),
                const SizedBox(height: 6),
                PdfNovaSegmented<bool>(
                  value: _spec.bold,
                  onChanged: (v) => setState(() => _spec = _spec.copyWith(bold: v)),
                  segments: [(value: false, label: l.hfRegular, icon: null), (value: true, label: l.hfBold, icon: null)],
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(l.hfInk, style: PType.labelMd.copyWith(color: c.textSecondary)),
      const SizedBox(height: 6),
      Wrap(
        spacing: 12,
        children: [
          for (final col in _palette)
            Semantics(
              button: true,
              selected: col == _spec.color,
              label: '#${(col & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => setState(() => _spec = _spec.copyWith(color: col)),
                child: Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: col == _spec.color ? c.brandStrong : Colors.transparent, width: 2),
                  ),
                  child: Container(
                    decoration: BoxDecoration(color: Color(col), shape: BoxShape.circle),
                    child: col == _spec.color ? const Icon(Icons.check_rounded, size: 18, color: Colors.white) : null,
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_header ? l.hfDividerHeader : l.hfDividerFooter, style: PType.titleSm.copyWith(color: c.textPrimary)),
                Text(l.hfDividerSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          StitchToggle(
            value: _spec.divider,
            onChanged: (v) => setState(() => _spec = _spec.copyWith(divider: v)),
            semanticLabel: _header ? l.hfDividerHeader : l.hfDividerFooter,
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Text(_header ? l.hfTopMargin : l.hfBottomMargin, style: PType.titleSm.copyWith(color: c.textPrimary)),
          ),
          Text('$mm mm', style: PType.titleSm.copyWith(color: c.brandStrong)),
        ],
      ),
      Slider(
        value: _spec.margin,
        min: 8,
        max: 72,
        onChanged: (v) => setState(() => _spec = _spec.copyWith(margin: v)),
      ),
      Row(
        children: [
          for (final (m, name) in [(6, l.hfMarginTight), (12, l.hfMarginStandard), (25, l.hfMarginSpacious)])
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _spec = _spec.copyWith(margin: m * 72 / 25.4)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '$m mm ($name)',
                    textAlign: switch (m) {
                      6 => TextAlign.start,
                      25 => TextAlign.end,
                      _ => TextAlign.center,
                    },
                    style: PType.labelSm.copyWith(color: (_spec.margin - m * 72 / 25.4).abs() < .5 ? c.brandStrong : c.textSecondary),
                  ),
                ),
              ),
            ),
        ],
      ),
    ]);
  }

  List<Widget> _rulesTab(AppLocalizations l, PdfNovaColors c, Document doc) {
    final date = DateFormat(_dateFormat, Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());
    return [
      _card([
        _cardHead(Icons.token_outlined, l.hfTokens, l.hfTokensSub),
        for (final (token, name, value) in [
          ('{page}', l.designTokenPage, '1'),
          ('{total}', l.designTokenTotal, '${doc.pageCount ?? ''}'),
          ('{date}', l.designTokenDate, date),
          ('{filename}', l.designTokenFile, doc.displayName),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: c.container,
              borderRadius: BorderRadius.circular(PRadius.card),
              child: InkWell(
                borderRadius: BorderRadius.circular(PRadius.card),
                onTap: () {
                  setState(() => _rules = false);
                  _insertToken(token);
                  _editText(_zone);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Text(
                        token,
                        style: PType.labelMd.copyWith(color: c.brandStrong, fontFamily: 'monospace', fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name.replaceFirst('+ ', ''), style: PType.titleSm.copyWith(color: c.textPrimary)),
                            Text(
                              l.hfValue(value),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.bodySm.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.add_circle_outline_rounded, size: 18, color: c.brandStrong),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Text(l.hfTokensHint, style: PType.bodySm.copyWith(color: c.textSecondary)),
      ]),
      const SizedBox(height: PSpace.md),
      _card([
        _cardHead(Icons.calendar_today_outlined, l.hfDateFormat, l.hfDateFormatSub('{date}')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in const ['yMMMd', 'yMMMMd', 'dd/MM/yyyy', 'yyyy-MM-dd', 'MMMM y', 'MMM y'])
              PdfNovaFilterChip(label: DateFormat(f, Localizations.localeOf(context).toLanguageTag()).format(DateTime.now()), selected: _dateFormat == f, onTap: () => setState(() => _dateFormat = f)),
          ],
        ),
      ]),
    ];
  }

  Widget _scopeCard(AppLocalizations l, PdfNovaColors c, String? rangeError, List<int> effective) {
    String scope() {
      if (effective.isEmpty) return l.hfScopeNone;
      final runs = formatPageList(effective);
      return l.hfScopePages(runs, effective.length);
    }

    Widget toggle(String title, String sub, bool v, ValueChanged<bool> on, {String? badge}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                    if (badge != null) StitchPill(badge, color: c.successOn, background: c.successTint.withValues(alpha: .5)),
                  ],
                ),
                Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          StitchToggle(value: v, onChanged: on, semanticLabel: title),
        ],
      ),
    );
    return _card([
      _cardHead(Icons.tune_rounded, l.hfScopeTitle, l.hfScopeSub),
      toggle(l.hfSkipFirst, l.hfSkipFirstBody, _spec.skipFirst, (v) => setState(() => _spec = _spec.copyWith(skipFirst: v)), badge: l.protectRecommended),
      toggle(l.hfMirror, l.hfMirrorBody, _spec.mirrorEven, (v) => setState(() => _spec = _spec.copyWith(mirrorEven: v))),
      toggle(l.commonAllPages, l.hfAllPagesSub, _allPages, (v) => setState(() => _allPages = v)),
      if (!_allPages)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextField(
            controller: _range,
            onChanged: (_) => setState(() {}),
            keyboardType: TextInputType.visiblePassword,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
            decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5', errorText: rangeError),
          ),
        ),
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
        child: Row(
          children: [
            Icon(Icons.auto_stories_outlined, size: 18, color: c.brandStrong),
            const SizedBox(width: 8),
            Text(l.hfEffectiveScope, style: PType.labelMd.copyWith(color: c.textSecondary)),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: StitchPill(scope(), color: c.brandStrong, background: c.card),
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}

/// A page with the header/footer drawn with the export's own layout rules ([hfDrawsFor], [hfBand], [hfPlace]),
/// scaled to fit. The zone being edited is outlined, so an empty zone still shows where its content will go.
///
/// [focused]: the page is shown at full width and scrolled to the band being edited (its top for a header, its
/// bottom for a footer), so the text is large enough to judge while the page width and margins stay visible.
/// The change animates; without [focused] the whole page fits.
class HeaderFooterPreview extends StatelessWidget {
  const HeaderFooterPreview({super.key, required this.pdf, required this.pageIndex, required this.spec, required this.header, required this.zone, this.focused = false});
  final PdfDocument pdf;
  final int pageIndex;
  final HeaderFooterSpec spec;
  final bool header;
  final int zone;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = pdf.pages[pageIndex];
    final size = Size(page.width, page.height);
    final draws = hfDrawsFor(spec, pageIndex + 1, pdf.pages.length);
    final family = hfPreviewFamily(spec.font);
    return LayoutBuilder(
      builder: (context, outer) {
        final fit = math.min(outer.maxWidth / size.width, outer.maxHeight / size.height);
        final wide = outer.maxWidth / size.width;
        return TweenAnimationBuilder<double>(
          tween: Tween(end: focused && wide > fit ? 1 : 0),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 380),
          curve: Curves.easeInOutCubic,
          builder: (context, t, _) {
            final k = fit + (wide - fit) * t;
            final w = size.width * k, h = size.height * k;
            return ClipRect(
              child: OverflowBox(
                minWidth: w,
                maxWidth: w,
                minHeight: h,
                maxHeight: h,
                alignment: Alignment.lerp(Alignment.center, header ? Alignment.topCenter : Alignment.bottomCenter, t)!,
                child: _page(context, c, size, draws, family, k),
              ),
            );
          },
        );
      },
    );
  }

  Widget _page(BuildContext context, PdfNovaColors c, Size size, List<HfDraw> draws, String family, double k) {
    Rect s(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
    Rect bandOf(bool h) => hfBand(size, header: h, margin: spec.margin, band: spec.bandHeight(h ? spec.header : spec.footer));
    final band = bandOf(header);
    final third = band.width / 3;
    // A little larger than the zone, so text at its edge isn't under the outline.
    final zoneRect = Rect.fromLTWH(band.left + third * zone, band.top, third, band.height).inflate(6);
    return DecoratedBox(
      decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.card(c)),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: PdfPageView(document: pdf, pageNumber: pageIndex + 1, maximumDpi: 200),
            ),
            Positioned.fromRect(
              rect: s(zoneRect),
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.brand.withValues(alpha: .06),
                    border: Border.all(color: c.brand.withValues(alpha: .7)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            if (spec.divider)
              for (final h in {for (final d in draws) d.header})
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _RulePainter(hfDividerLine(bandOf(h), header: h), k, Color(spec.color))),
                  ),
                ),
            for (final d in draws)
              Positioned.fromRect(
                rect: s(bandOf(d.header)),
                child: Align(
                  alignment: switch (d.zone) {
                    0 => Alignment.centerLeft,
                    2 => Alignment.centerRight,
                    _ => Alignment.center,
                  },
                  child: d.image != null
                      ? ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: bandOf(d.header).width * k / 3, maxHeight: spec.imageHeight * k),
                          child: Image.memory(d.image!, height: spec.imageHeight * k, fit: BoxFit.contain, gaplessPlayback: true),
                        )
                      : Text(
                          d.text!,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: TextStyle(fontFamily: family, fontWeight: spec.bold ? FontWeight.w700 : FontWeight.w400, fontSize: spec.fontSize * k, color: Color(spec.color), height: 1.1),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The header/footer divider in the preview, scaled like the page ([k] px per point).
class _RulePainter extends CustomPainter {
  _RulePainter(this.line, this.k, this.color);
  final (Offset, Offset) line;
  final double k;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
    line.$1 * k,
    line.$2 * k,
    Paint()
      ..color = color
      ..strokeWidth = math.max(.5, .5 * k),
  );
  @override
  bool shouldRepaint(_RulePainter old) => old.line != line || old.k != k || old.color != color;
}
