import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

const _red = 0xFFDC2626, _gray = 0xFF6B7280, _indigo = 0xFF4F46E5, _green = 0xFF059669, _ink = 0xFF171B26;

/// Watermark / Page numbers / Header & Footer / Stamps — one screen, live preview on page 1.
class DesignScreen extends ConsumerStatefulWidget {
  const DesignScreen({super.key, required this.docId, required this.kind});
  final String docId;
  final DesignKind kind;
  @override
  ConsumerState<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends ConsumerState<DesignScreen> {
  late String _text = switch (widget.kind) {
    DesignKind.watermark => 'CONFIDENTIAL',
    DesignKind.stamp => 'APPROVED',
    _ => '',
  };
  late final _custom = TextEditingController();
  late MarkPosition _position = switch (widget.kind) {
    DesignKind.watermark => MarkPosition.center,
    DesignKind.stamp => MarkPosition.topRight,
    _ => MarkPosition.bottomCenter,
  };
  late double _opacity = widget.kind == DesignKind.watermark ? .22 : .9;
  late double _angle = switch (widget.kind) {
    DesignKind.watermark => 45,
    DesignKind.stamp => 12,
    _ => 0,
  };
  late double _fontSize = switch (widget.kind) {
    DesignKind.watermark => 64,
    DesignKind.stamp => 26,
    _ => 10,
  };
  late int _color = switch (widget.kind) {
    DesignKind.watermark => _red,
    DesignKind.stamp => _green,
    _ => _ink,
  };
  NumberFormatKind _format = NumberFormatKind.n;
  final _startPage = TextEditingController(text: '1');
  final _startNumber = TextEditingController(text: '1');
  final _range = TextEditingController();
  bool _allPages = true;
  final _header = TextEditingController();
  final _footer = TextEditingController(text: '{page} / {total}');
  bool _stampDate = true;

  @override
  void dispose() {
    for (final c in [_custom, _startPage, _startNumber, _range, _header, _footer]) {
      c.dispose();
    }
    super.dispose();
  }

  String _date() => DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());

  String get _effectiveText {
    final t = _custom.text.trim().isNotEmpty ? _custom.text.trim() : _text;
    return widget.kind == DesignKind.stamp && _stampDate ? '$t • ${_date()}' : t;
  }

  DesignSpec _spec(String fileName, Set<int>? pages) => DesignSpec(
    kind: widget.kind,
    text: _effectiveText,
    position: _position,
    fontSize: _fontSize,
    color: _color,
    opacity: _opacity,
    angle: _angle,
    pages: pages,
    numberFormat: _format,
    startPage: int.tryParse(_startPage.text) ?? 1,
    startNumber: int.tryParse(_startNumber.text) ?? 1,
    pageWord: context.l10n.designPageWord,
    headerText: _header.text,
    footerText: _footer.text,
    headerPosition: switch (_position) {
      MarkPosition.bottomLeft || MarkPosition.topLeft => MarkPosition.topLeft,
      MarkPosition.bottomRight || MarkPosition.topRight => MarkPosition.topRight,
      _ => MarkPosition.topCenter,
    },
    footerPosition: switch (_position) {
      MarkPosition.bottomLeft || MarkPosition.topLeft => MarkPosition.bottomLeft,
      MarkPosition.bottomRight || MarkPosition.topRight => MarkPosition.bottomRight,
      _ => MarkPosition.bottomCenter,
    },
    fileName: fileName,
    dateText: _date(),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final title = switch (widget.kind) {
      DesignKind.watermark => l.toolWatermark,
      DesignKind.pageNumbers => l.toolPageNumbers,
      DesignKind.headerFooter => l.toolHeaderFooter,
      DesignKind.stamp => l.toolStamp,
    };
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
          final valid =
              (_allPages || pages != null) &&
              switch (widget.kind) {
                DesignKind.watermark || DesignKind.stamp => _effectiveText.trim().isNotEmpty,
                DesignKind.headerFooter => _header.text.trim().isNotEmpty || _footer.text.trim().isNotEmpty,
                DesignKind.pageNumbers => (int.tryParse(_startPage.text) ?? 0) >= 1 && (int.tryParse(_startPage.text) ?? 0) <= count && int.tryParse(_startNumber.text) != null,
              };
          final spec = _spec(doc.displayName, pages);
          return ToolScaffold(
            toolId: switch (widget.kind) {
              DesignKind.watermark => 'watermark',
              DesignKind.pageNumbers => 'page_numbers',
              DesignKind.headerFooter => 'header_footer',
              DesignKind.stamp => 'stamp',
            },
            title: title,
            subtitle: Text(
              doc.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.bodySm.copyWith(color: c.textSecondary),
            ),
            actionLabel: l.designApply,
            actionIcon: Icons.check_rounded,
            canRun: valid,
            run: (progress) async {
              progress.indeterminate(null);
              final fonts = await Fonts.load();
              final bytes = await applyDesign(await File(doc.path).readAsBytes(), fonts, spec, password: password);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} ${title.toLowerCase()}.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            body: ListView(
              padding: const EdgeInsets.all(PSpace.margin),
              children: [
                _Preview(pdf: pdf, spec: spec),
                const SizedBox(height: PSpace.lg),
                ..._controls(l, c, count),
                const SizedBox(height: PSpace.md),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.commonAllPages), value: _allPages, onChanged: (v) => setState(() => _allPages = v)),
                if (!_allPages)
                  TextField(
                    controller: _range,
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.visiblePassword,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
                    decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5', errorText: rangeError),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _controls(AppLocalizations l, PaperlyColors c, int count) {
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: PSpace.md, bottom: 8),
      child: Text(t, style: PType.labelLg.copyWith(color: c.textSecondary)),
    );
    Widget chips<T>(List<(T, String)> opts, T value, ValueChanged<T> on) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final (v, t) in opts) PaperlyFilterChip(label: t, selected: v == value, onTap: () => on(v))],
    );
    Widget colors(List<int> palette) => Wrap(
      spacing: 12,
      children: [
        for (final col in palette)
          Semantics(
            button: true,
            selected: col == _color,
            label: '#${(col & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
            child: GestureDetector(
              onTap: () => setState(() => _color = col),
              child: AnimatedContainer(
                duration: PMotion.fast,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Color(col),
                  shape: BoxShape.circle,
                  border: Border.all(color: col == _color ? c.brand : Colors.transparent, width: 3),
                ),
                child: col == _color ? const Icon(Icons.check_rounded, color: Colors.white) : null,
              ),
            ),
          ),
      ],
    );
    final positions6 = [
      (MarkPosition.topLeft, l.posTopLeft),
      (MarkPosition.topCenter, l.posTopCenter),
      (MarkPosition.topRight, l.posTopRight),
      (MarkPosition.bottomLeft, l.posBottomLeft),
      (MarkPosition.bottomCenter, l.posBottomCenter),
      (MarkPosition.bottomRight, l.posBottomRight),
    ];
    switch (widget.kind) {
      case DesignKind.watermark:
      case DesignKind.stamp:
        final presets = widget.kind == DesignKind.watermark ? const ['CONFIDENTIAL', 'DRAFT', 'COPY', 'SAMPLE'] : const ['APPROVED', 'REJECTED', 'DRAFT', 'CONFIDENTIAL', 'REVIEWED'];
        return [
          label(l.designPreset),
          chips<String>(
            [for (final t in presets) (t, t)],
            _custom.text.isEmpty ? _text : '',
            (v) => setState(() {
              _text = v;
              _custom.clear();
              if (widget.kind == DesignKind.stamp) _color = v == 'APPROVED' || v == 'REVIEWED' ? _green : (v == 'REJECTED' || v == 'CONFIDENTIAL' ? _red : _indigo);
            }),
          ),
          const SizedBox(height: PSpace.sm),
          TextField(
            controller: _custom,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l.designCustomText),
          ),
          if (widget.kind == DesignKind.stamp) SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.designAddDate), value: _stampDate, onChanged: (v) => setState(() => _stampDate = v)),
          label(l.designColor),
          colors(const [_red, _green, _indigo, _gray, _ink]),
          label(l.designPosition),
          chips<MarkPosition>(
            widget.kind == DesignKind.watermark
                ? [(MarkPosition.center, l.posCenter), (MarkPosition.topCenter, l.posTopCenter), (MarkPosition.bottomCenter, l.posBottomCenter)]
                : [...positions6, (MarkPosition.center, l.posCenter)],
            _position,
            (v) => setState(() => _position = v),
          ),
          label('${l.designOpacity}: ${(_opacity * 100).round()}%'),
          Slider(value: _opacity, min: .05, max: 1, onChanged: (v) => setState(() => _opacity = v)),
          label('${l.designAngle}: ${_angle.round()}°'),
          Slider(value: _angle, min: -90, max: 90, divisions: 36, onChanged: (v) => setState(() => _angle = v)),
          label('${l.designFontSize}: ${_fontSize.round()} pt'),
          Slider(value: _fontSize, min: 12, max: 120, onChanged: (v) => setState(() => _fontSize = v)),
        ];
      case DesignKind.pageNumbers:
        return [
          label(l.designFormat),
          chips<NumberFormatKind>(
            [(NumberFormatKind.n, '1'), (NumberFormatKind.pageN, '${l.designPageWord} 1'), (NumberFormatKind.nOfTotal, '1 / $count')],
            _format,
            (v) => setState(() => _format = v),
          ),
          label(l.designPosition),
          chips<MarkPosition>(positions6, _position, (v) => setState(() => _position = v)),
          const SizedBox(height: PSpace.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _startPage,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.designStartPage),
                ),
              ),
              const SizedBox(width: PSpace.md),
              Expanded(
                child: TextField(
                  controller: _startNumber,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.designStartNumber),
                ),
              ),
            ],
          ),
          label('${l.designFontSize}: ${_fontSize.round()} pt'),
          Slider(value: _fontSize, min: 7, max: 24, onChanged: (v) => setState(() => _fontSize = v)),
        ];
      case DesignKind.headerFooter:
        return [
          TextField(
            controller: _header,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l.designHeader, hintText: '{filename}'),
          ),
          const SizedBox(height: PSpace.md),
          TextField(
            controller: _footer,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l.designFooter, hintText: '{page} / {total}'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (token, name) in [('{page}', l.designTokenPage), ('{total}', l.designTokenTotal), ('{date}', l.designTokenDate), ('{filename}', l.designTokenFile)])
                ActionChip(label: Text(name), onPressed: () => setState(() => _footer.text = '${_footer.text}${_footer.text.isEmpty ? '' : ' '}$token')),
            ],
          ),
          label(l.designAlignment),
          chips<MarkPosition>(
            [(MarkPosition.bottomLeft, l.alignLeft), (MarkPosition.bottomCenter, l.alignCenter), (MarkPosition.bottomRight, l.alignRight)],
            switch (_position) {
              MarkPosition.bottomLeft || MarkPosition.topLeft => MarkPosition.bottomLeft,
              MarkPosition.bottomRight || MarkPosition.topRight => MarkPosition.bottomRight,
              _ => MarkPosition.bottomCenter,
            },
            (v) => setState(() => _position = v),
          ),
          label('${l.designFontSize}: ${_fontSize.round()} pt'),
          Slider(value: _fontSize, min: 7, max: 20, onChanged: (v) => setState(() => _fontSize = v)),
        ];
    }
  }
}

/// Approximate on-screen preview (same positioning rules as the exporter, scaled to the page).
class _Preview extends StatelessWidget {
  const _Preview({required this.pdf, required this.spec});
  final PdfDocument pdf;
  final DesignSpec spec;

  @override
  Widget build(BuildContext context) {
    final page = pdf.pages.first;
    final marks = marksFor(spec, spec.pages?.isEmpty ?? true ? 1 : spec.pages!.reduce((a, b) => a < b ? a : b), pdf.pages.length);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 360),
        child: AspectRatio(
          aspectRatio: page.width / page.height,
          child: LayoutBuilder(
            builder: (context, box) {
              final k = box.maxWidth / page.width; // px per pt
              return Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(PRadius.sm), boxShadow: PShadow.card(context.pc)),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(child: PdfPageView(document: pdf, pageNumber: 1, maximumDpi: 72)),
                    for (final m in marks)
                      Align(
                        alignment: switch (m.position) {
                          MarkPosition.topLeft => Alignment.topLeft,
                          MarkPosition.topCenter => Alignment.topCenter,
                          MarkPosition.topRight => Alignment.topRight,
                          MarkPosition.center => Alignment.center,
                          MarkPosition.bottomLeft => Alignment.bottomLeft,
                          MarkPosition.bottomCenter => Alignment.bottomCenter,
                          MarkPosition.bottomRight => Alignment.bottomRight,
                        },
                        child: Padding(
                          padding: EdgeInsets.all(m.margin * k),
                          child: Transform.rotate(
                            angle: -m.angle * 3.14159 / 180,
                            child: Opacity(
                              opacity: m.opacity.clamp(.05, 1),
                              child: Container(
                                padding: m.border ? EdgeInsets.all(m.fontSize * .5 * k) : EdgeInsets.zero,
                                decoration: m.border
                                    ? BoxDecoration(
                                        border: Border.all(color: Color(m.color), width: 2.4 * k),
                                      )
                                    : null,
                                child: Text(
                                  m.text,
                                  style: TextStyle(fontFamily: 'Inter', fontSize: m.fontSize * k, color: Color(m.color), fontWeight: m.bold ? FontWeight.w700 : FontWeight.w400),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
