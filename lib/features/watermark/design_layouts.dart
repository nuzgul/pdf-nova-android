part of 'design_screen.dart';

/// The three Stitch layouts of [DesignScreen]: watermark, page numbers, stamps.
extension _DesignLayouts on _DesignScreenState {
  AppLocalizations get _l => context.l10n;
  PdfNovaColors get _c => context.pc;

  Widget _card(List<Widget> children, {Color? color}) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: color ?? _c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: color == null ? PShadow.card(_c) : null),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );

  Widget _cardHead(String title, {String? subtitle, Widget? trailing}) {
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: PType.titleMd.copyWith(color: _c.textPrimary)),
        if (subtitle != null) Text(subtitle, style: PType.bodySm.copyWith(color: _c.textSecondary)),
      ],
    );
    // A narrow card (small phone, large text) puts [trailing] under the title (round 8 #70).
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: trailing == null ? head : PdfNovaEndOrBelow(minWidth: 260, crossAxisAlignment: CrossAxisAlignment.start, trailing: trailing, child: head),
    );
  }

  Widget _fieldLabel(String t) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 8),
    child: Text(t, style: PType.labelMd.copyWith(color: _c.textSecondary)),
  );

  // The app's one compact colour row: small dots, full-size tap targets, More colours (owner, round 9 #13).
  Widget _palette(List<int> colors) => colorSwatches(context, _color, (v) => _edit(() => _color = v), palette: colors);

  Widget _slider(String name, String value, double v, double min, double max, ValueChanged<double> on, {int? divisions}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: PType.titleSm.copyWith(color: _c.textPrimary, fontWeight: FontWeight.w500),
              ),
            ),
            StitchPill(value),
          ],
        ),
      ),
      Slider(value: v.clamp(min, max), min: min, max: max, divisions: divisions, onChanged: on),
    ],
  );

  Widget _hScroll(List<Widget> children) => PdfNovaScrollCue(
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [for (final w in children) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: w)],
      ),
    ),
  );

  /// Radio rows: all pages / all but the cover / first page / a range (+ "this page" for stamps).
  List<Widget> _scopeRows(int count, String? rangeError, {bool current = false, bool first = true}) {
    final rows = [
      if (current) (_Scope.current, _l.designThisPage, _l.commonPageOf(_page + 1, count)),
      (_Scope.all, _l.commonAllPages, _l.designPagesThrough(count)),
      (_Scope.skipFirst, _l.designSkipFirst, _l.designStartsAtTwo),
      if (first) (_Scope.firstOnly, _l.designFirstOnly, _l.designFirstOnlySub),
      (_Scope.custom, _l.designCustomRange, _l.designRangeExample),
    ];
    return [
      for (final (s, t, sub) in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: _scope == s ? _c.brandTint.withValues(alpha: .6) : _c.container,
            borderRadius: BorderRadius.circular(PRadius.card),
            child: InkWell(
              borderRadius: BorderRadius.circular(PRadius.card),
              onTap: () => _change(() => _scope = s),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t, style: PType.titleSm.copyWith(color: _scope == s ? _c.brandStrong : _c.textPrimary)),
                          Text(sub, style: PType.bodySm.copyWith(color: _scope == s ? _c.brandStrong : _c.textSecondary)),
                        ],
                      ),
                    ),
                    Icon(_scope == s ? Icons.check_circle_outline_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: _scope == s ? _c.brandStrong : _c.outlineVariant),
                  ],
                ),
              ),
            ),
          ),
        ),
      if (_scope == _Scope.custom)
        TextField(
          controller: _range,
          onChanged: (_) => _change(() {}),
          keyboardType: TextInputType.visiblePassword,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
          decoration: InputDecoration(hintText: '1-3, 5', errorText: rangeError),
        ),
    ];
  }

  // ------------------------------------------------------------------------------------------------- watermark

  List<Widget> _watermarkLayout(Document doc, PdfDocument pdf, DesignSpec spec, int selected, String? rangeError) {
    final l = _l;
    final c = _c;
    final count = pdf.pages.length;
    const presets = ['CONFIDENTIAL', 'DRAFT', 'TOP SECRET', 'SAMPLE', 'COPY'];
    // Compact icon toolbar: the name is the tooltip / long press and the screen-reader label (owner, round 8 #12).
    Widget orientation(IconData icon, String label, bool on, VoidCallback tap) => Semantics(
      selected: on,
      child: PdfNovaIconButton(icon: icon, tooltip: label, size: 40, filled: on, tinted: !on, onPressed: tap),
    );
    // The tool's own settings first, right under the page: no file name or page line repeated (owner, round 9 #3 / #8).
    return [
      PdfNovaSegmented<bool>(
        value: _logoMode,
        onChanged: (v) => _update(() => _logoMode = v),
        segments: [(value: false, label: l.designTextStamp, icon: Icons.title_rounded), (value: true, label: l.designLogoImage, icon: Icons.image_outlined)],
      ),
      const SizedBox(height: 12),
      if (_usesLogo)
        _card([
          _cardHead(l.designTypeLogo),
          PdfNovaChoiceCard(title: _logoName ?? l.designPickLogo, subtitle: l.designPickLogoSub, icon: Icons.add_photo_alternate_outlined, selected: _logo != null, onTap: _pickLogo),
          _slider(l.designScale, '${(_logoScale * 100).round()}%', _logoScale, .1, .9, (v) => _change(() => _logoScale = v)),
        ])
      else
        _card([
          _cardHead(
            l.designWatermarkContent,
            trailing: _custom.text.trim().isEmpty
                ? null
                : Text(
                    l.designCustom,
                    style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                  ),
          ),
          TextField(
            controller: _custom,
            onChanged: (_) => _change(() {}),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: _text.isEmpty ? l.designCustomText : _text,
              suffixIcon: _custom.text.isEmpty ? null : IconButton(tooltip: l.commonDelete, icon: const Icon(Icons.close_rounded, size: 18), onPressed: () => _change(_custom.clear)),
            ),
          ),
          const SizedBox(height: 10),
          _hScroll([
            for (final t in presets)
              PdfNovaFilterChip(
                label: t,
                selected: _custom.text.isEmpty && _text == t,
                onTap: () => _change(() {
                  _text = t;
                  _custom.clear();
                }),
              ),
          ]),
        ]),
      const SizedBox(height: PSpace.md),
      _card([
        _cardHead(
          l.designAppearance,
          trailing: Text(l.designLiveSynced, style: PType.labelSm.copyWith(color: c.textTertiary)),
        ),
        if (!_usesLogo) ...[
          Text(l.designPalette, style: PType.labelMd.copyWith(color: c.textSecondary)),
          const SizedBox(height: 8),
          _palette(const [_indigo, _red, _green, _ink, _gray, _amber]),
        ],
        _slider(l.designOpacityDensity, '${(_opacity * 100).round()}%', _opacity, .05, 1, (v) => _change(() => _opacity = v)),
        if (!_usesLogo) _slider(l.designScale, '${(_fontSize / 120 * 100).round()}%', _fontSize, 12, 120, (v) => _change(() => _fontSize = v)),
        _fieldLabel(l.designOrientation),
        Row(
          children: [
            orientation(
              Icons.north_east_rounded,
              l.designDiagonal45,
              !_tiled && _angle == 45,
              () => _change(() {
                _tiled = false;
                _angle = 45;
              }),
            ),
            orientation(
              Icons.east_rounded,
              l.designHorizontal0,
              !_tiled && _angle == 0,
              () => _change(() {
                _tiled = false;
                _angle = 0;
              }),
            ),
            orientation(Icons.grid_view_rounded, l.designTiledMatrix, _tiled, () => _change(() => _tiled = true)),
          ],
        ),
        _slider(l.designAngle, '${_angle.round()}°', _angle, -90, 90, (v) => _change(() => _angle = v), divisions: 36),
        if (!_tiled) ...[
          _fieldLabel(l.designPosition),
          _hScroll([
            for (final (pos, t) in [(MarkPosition.center, l.posCenter), (MarkPosition.topCenter, l.posTopCenter), (MarkPosition.bottomCenter, l.posBottomCenter)])
              PdfNovaFilterChip(
                label: t,
                selected: _at == null && _position == pos,
                onTap: () => _change(() {
                  _at = null; // back from where it was dragged
                  _position = pos;
                }),
              ),
          ]),
        ],
        const SizedBox(height: 12),
        StitchTile(
          icon: Icons.layers_outlined,
          title: l.designUnderlay,
          subtitle: l.designUnderlaySub,
          onTap: () => _change(() => _underlay = !_underlay),
          trailing: ExcludeSemantics(
            child: StitchToggle(value: _underlay, onChanged: (v) => _change(() => _underlay = v), semanticLabel: l.designUnderlay),
          ),
        ),
      ]),
      const SizedBox(height: PSpace.md),
      _card([
        _cardHead(
          l.designApplicationScope,
          trailing: PdfNovaRollingText(
            l.translatePagesSelected(selected),
            value: selected,
            style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
          ),
        ),
        ..._scopeRows(count, rangeError),
      ]),
      const SizedBox(height: PSpace.md),
      PdfNovaNoteCard(title: l.designVectorTitle, body: l.designVectorBody, icon: Icons.verified_outlined),
    ];
  }

  // ---------------------------------------------------------------------------------------------- page numbers

  List<Widget> _numbersLayout(Document doc, PdfDocument pdf, DesignSpec spec, int selected, String? rangeError) {
    final l = _l;
    final c = _c;
    final count = pdf.pages.length;
    int mm(double pt) => (pt / 72 * 25.4).round();
    String posName(MarkPosition p) => switch (p) {
      MarkPosition.topLeft => l.posTopLeft,
      MarkPosition.topCenter => l.posTopCenter,
      MarkPosition.topRight => l.posTopRight,
      MarkPosition.middleLeft => l.posMiddleLeft,
      MarkPosition.middleRight => l.posMiddleRight,
      MarkPosition.bottomLeft => l.posBottomLeft,
      MarkPosition.bottomCenter => l.posBottomCenter,
      MarkPosition.bottomRight => l.posBottomRight,
      MarkPosition.center => l.posCenter,
    };
    Widget cell(MarkPosition? p, String code) => p == null
        ? const SizedBox(width: 44, height: 40)
        : Semantics(
            button: true,
            selected: _position == p,
            label: posName(p),
            excludeSemantics: true,
            onTap: () => _change(() => _position = p),
            child: Material(
              color: _position == p ? c.brandStrong : c.card,
              borderRadius: BorderRadius.circular(PRadius.sm),
              elevation: _position == p ? 2 : 0,
              child: InkWell(
                key: ValueKey('pn-pos-$code'),
                borderRadius: BorderRadius.circular(PRadius.sm),
                onTap: () => _change(() => _position = p),
                child: SizedBox(
                  width: 44,
                  height: 40,
                  child: Center(
                    child: Text(
                      code,
                      style: PType.labelSm.copyWith(color: _position == p ? Colors.white : c.textSecondary, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
          );
    Widget sketchLine(double w) => Container(
      width: w,
      height: 3,
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(color: c.outlineVariant.withValues(alpha: .6), borderRadius: BorderRadius.circular(2)),
    );
    final start = int.tryParse(_startNumber.text) ?? 1;
    Widget stepper(String value, VoidCallback? minus, VoidCallback? plus) => Container(
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(key: const ValueKey('stepper-minus'), tooltip: l.commonDecrease, visualDensity: VisualDensity.compact, onPressed: minus, icon: const Icon(Icons.remove_rounded, size: 18)),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 36),
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: PType.titleSm.copyWith(color: c.textPrimary),
            ),
          ),
          IconButton(key: const ValueKey('stepper-plus'), tooltip: l.commonIncrease, visualDensity: VisualDensity.compact, onPressed: plus, icon: const Icon(Icons.add_rounded, size: 18)),
        ],
      ),
    );
    return [
      // PDF NOVA numbering already in the document: shown as the numbering being edited, Apply replaces it (owner, round
      // 9 #7). Numbers another app drew: only said (#8).
      if (_existing)
        Padding(
          padding: const EdgeInsets.only(bottom: PSpace.md),
          child: PdfNovaChoiceCard(
            key: const ValueKey('pn-existing'),
            title: l.designExistingNumbers,
            subtitle: l.designExistingNumbersSub,
            icon: Icons.format_list_numbered_rounded,
            selected: true,
            onTap: () {},
          ),
        )
      else if (_foreign)
        Padding(
          padding: const EdgeInsets.only(bottom: PSpace.md),
          child: PdfNovaNoteCard(key: const ValueKey('pn-foreign'), title: l.designForeignNumbers, icon: Icons.info_outline_rounded, tone: TagTone.warning),
        ),
      _card([
        _cardHead(
          l.designPositionAlign,
          subtitle: l.designPositionAlignSub,
          trailing: StitchPill(posName(_position), icon: Icons.circle),
        ),
        Center(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [cell(MarkPosition.topLeft, 'TL'), const SizedBox(width: 40), cell(MarkPosition.topCenter, 'TC'), const SizedBox(width: 40), cell(MarkPosition.topRight, 'TR')],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    cell(MarkPosition.middleLeft, 'ML'),
                    const SizedBox(width: 12),
                    SizedBox(width: 112, child: Column(children: [sketchLine(100), sketchLine(76), sketchLine(90)])),
                    const SizedBox(width: 12),
                    cell(MarkPosition.middleRight, 'MR'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [cell(MarkPosition.bottomLeft, 'BL'), const SizedBox(width: 40), cell(MarkPosition.bottomCenter, 'BC'), const SizedBox(width: 40), cell(MarkPosition.bottomRight, 'BR')],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.designMarginDistance,
                  style: PType.titleSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w500),
                ),
              ),
              Text('${mm(_numberMargin)} mm', style: PType.titleSm.copyWith(color: c.brandStrong)),
            ],
          ),
        ),
        Slider(value: _numberMargin.clamp(14, 100), min: 14, max: 100, onChanged: (v) => _change(() => _numberMargin = v)),
        Row(
          children: [
            Expanded(
              child: PdfNovaFitText(l.designMarginTight, maxLines: 2, style: PType.labelSm.copyWith(color: c.textSecondary)),
            ),
            Text(l.designMarginStandard, style: PType.labelSm.copyWith(color: c.textSecondary)),
            Expanded(
              child: PdfNovaFitText(
                l.designMarginSpacious,
                maxLines: 2,
                textAlign: TextAlign.end,
                style: PType.labelSm.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ]),
      const SizedBox(height: PSpace.md),
      _card([
        _cardHead(
          l.designFormatStyle,
          subtitle: l.designFormatStyleSub,
          trailing: IconButton(
            tooltip: l.designReset,
            style: IconButton.styleFrom(backgroundColor: c.container),
            onPressed: () => _change(() => _defaults(DesignKind.pageNumbers)),
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
          ),
        ),
        PdfNovaCapsLabel(l.designNumberFormat),
        _hScroll([
          for (final (f, t) in [
            (NumberFormatKind.n, '1, 2, 3…'),
            (NumberFormatKind.pageNOfTotal, l.hfPageOfTotal('1', '$count')),
            (NumberFormatKind.pageN, '${l.designPageWord} 1'),
            (NumberFormatKind.nOfTotal, '1 / $count'),
            (NumberFormatKind.dashed, '— 1 —'),
            (NumberFormatKind.roman, l.designRoman),
            (NumberFormatKind.custom, l.designCustomFormat),
          ])
            PdfNovaFilterChip(label: t, selected: _format == f, onTap: () => _change(() => _format = f)),
        ]),
        if (_format == NumberFormatKind.custom) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _pattern,
            onChanged: (_) => _change(() {}),
            decoration: InputDecoration(hintText: 'REF-{n}', helperText: l.designCustomFormatHelp('{n}', '{total}'), helperMaxLines: 2),
          ),
        ],
        const SizedBox(height: 12),
        StitchTile(
          title: l.designStartFrom,
          subtitle: l.designStartFromSub,
          trailing: stepper('$start', start > 0 ? () => _change(() => _startNumber.text = '${start - 1}') : null, () => _change(() => _startNumber.text = '${start + 1}')),
        ),
        PdfNovaCapsLabel(l.pnTypeface),
        StitchDropdown<NumberFont>(
          value: _numberFont,
          filled: true,
          expanded: true,
          items: [(value: NumberFont.inter, label: l.designFontInter), (value: NumberFont.times, label: l.designFontTimes), (value: NumberFont.courier, label: l.designFontCourier)],
          onChanged: (v) => _change(() => _numberFont = v),
        ),
        PdfNovaCapsLabel(l.designFontSize),
        StitchTile(
          title: l.designSizePt,
          trailing: stepper(
            '${_fontSize.round()} pt',
            _fontSize > 7 ? () => _change(() => _fontSize = (_fontSize - 1).clamp(7, 24)) : null,
            _fontSize < 24 ? () => _change(() => _fontSize = (_fontSize + 1).clamp(7, 24)) : null,
          ),
        ),
        PdfNovaCapsLabel(l.designInk),
        Row(
          children: [
            Expanded(child: _palette(const [_ink, _gray, _indigo, _green, _red])),
            Icon(Icons.opacity_rounded, size: 18, color: c.textSecondary),
            const SizedBox(width: 4),
            Text(
              '${(_opacity * 100).round()}%',
              style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        Slider(value: _opacity.clamp(.2, 1), min: .2, max: 1, onChanged: (v) => _change(() => _opacity = v)),
      ]),
      const SizedBox(height: PSpace.md),
      _card([PdfNovaCapsLabel(l.designNumberingScope), ..._scopeRows(count, rangeError, first: false)]),
      const SizedBox(height: PSpace.md),
      PdfNovaNoteCard(title: l.designNumbersSafeTitle, body: l.designNumbersSafe, icon: Icons.info_outline_rounded),
    ];
  }

  // ------------------------------------------------------------------------------------------------------ stamps

  List<Widget> _stampLayout(Document doc, PdfDocument pdf, DesignSpec spec, int selected, String? rangeError) {
    final l = _l;
    final c = _c;
    final count = pdf.pages.length;
    final current = _custom.text.trim().isNotEmpty ? _custom.text.trim() : _text;
    final shown = [
      for (final s in _stampPresets)
        if (_group == _StampGroup.all || _group == s.group) s,
      if (_group == _StampGroup.all || _group == _StampGroup.custom)
        for (final t in _customStamps) (text: t, color: _indigo, icon: Icons.edit_note_rounded, group: _StampGroup.custom),
    ];
    Widget tile(_StampPreset s) {
      final on = current == s.text;
      void choose() => _edit(() {
        _text = s.text;
        _custom.clear();
        _color = s.color;
      });
      return Semantics(
        button: true,
        selected: on,
        label: s.text,
        onTap: choose,
        excludeSemantics: true,
        child: Material(
          color: c.card,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: choose,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PRadius.card),
                border: Border.all(color: on ? c.brandStrong : c.border, width: on ? 2 : 1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    decoration: BoxDecoration(
                      color: Color(s.color).withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Color(s.color), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Icon(s.icon, size: 16, color: Color(s.color)),
                        PdfNovaFitText(
                          s.text,
                          style: PType.labelSm.copyWith(color: Color(s.color), fontWeight: FontWeight.w800, letterSpacing: .6),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  PdfNovaFitText(s.text[0] + s.text.substring(1).toLowerCase(), style: PType.labelMd.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Future<void> newStamp() async {
      final ctrl = TextEditingController();
      final v = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.designNewStamp),
          content: TextField(controller: ctrl, autofocus: true, textCapitalization: TextCapitalization.characters, onSubmitted: (v) => Navigator.pop(ctx, v)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(l.commonSave)),
          ],
        ),
      );
      ctrl.dispose();
      final t = v?.trim().toUpperCase() ?? '';
      if (t.isEmpty || !mounted) return;
      _edit(() {
        if (!_customStamps.contains(t)) _customStamps.add(t);
        _text = t;
        _custom.clear();
        _color = _indigo;
      });
    }

    return [
      // The tabs first, right under the page: no file name, page line or hint repeated there (owner, round 9 #3 / #8).
      PdfNovaSegmented<int>(
        value: 0,
        onChanged: (v) {
          if (v == 1) context.pushReplacement('/letterhead?doc=${doc.id}');
        },
        segments: [(value: 0, label: l.designAuditStamps, icon: Icons.approval_outlined), (value: 1, label: l.designLetterheadFrame, icon: Icons.branding_watermark_outlined)],
      ),
      const SizedBox(height: 12),
      _hScroll([
        for (final (g, t) in [
          (_StampGroup.all, l.designStampsAll(_stampPresets.length + _customStamps.length)),
          (_StampGroup.status, l.designStampsStatus),
          (_StampGroup.legal, l.designStampsLegal),
          (_StampGroup.financial, l.designStampsFinancial),
          (_StampGroup.custom, l.designStampsCustom),
        ])
          PdfNovaFilterChip(label: t, selected: _group == g, onTap: () => _update(() => _group = g)),
      ]),
      const SizedBox(height: 12),
      // Tiles grow when a small phone or large text needs it (round 8 #70).
      PdfNovaGridRows(
        columns: 3,
        aspect: .95,
        children: [
          for (final s in shown) tile(s),
          Material(
            color: c.container,
            borderRadius: BorderRadius.circular(PRadius.card),
            child: InkWell(
              borderRadius: BorderRadius.circular(PRadius.card),
              onTap: newStamp,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: c.surfaceContainer,
                    child: Icon(Icons.add_rounded, color: c.brandStrong),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.designNewStampTile,
                    style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: PSpace.md),
      _card([
        _cardHead(l.designStampProperties, trailing: StitchPill(l.designVectorStamp)),
        StitchTile(
          icon: Icons.calendar_today_outlined,
          title: l.designDynamicDate,
          subtitle: _date(),
          onTap: () => _edit(() => _stampDate = !_stampDate),
          trailing: ExcludeSemantics(
            child: StitchToggle(value: _stampDate, onChanged: (v) => _edit(() => _stampDate = v), semanticLabel: l.designDynamicDate),
          ),
        ),
        if (_stampDate)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _hScroll([
              PdfNovaFilterChip(label: l.designDateIso, selected: _isoDate, onTap: () => _change(() => _isoDate = true)),
              PdfNovaFilterChip(label: l.designDateLocal, selected: !_isoDate, onTap: () => _change(() => _isoDate = false)),
            ]),
          ),
        StitchTile(
          icon: Icons.badge_outlined,
          title: l.designVerificationId,
          subtitle: _stampIdText.text,
          onTap: () => _edit(() => _stampId = !_stampId),
          trailing: ExcludeSemantics(
            child: StitchToggle(value: _stampId, onChanged: (v) => _edit(() => _stampId = v), semanticLabel: l.designVerificationId),
          ),
        ),
        if (_stampId)
          TextField(
            controller: _stampIdText,
            onChanged: (_) => _change(() {}),
            decoration: InputDecoration(hintText: '#REF-0001', helperText: l.designVerificationIdHelp),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _slider(l.designInkDensity, '${(_opacity * 100).round()}%', _opacity, .2, 1, (v) => _change(() => _opacity = v))),
            const SizedBox(width: 12),
            Expanded(child: _slider(l.designHandTilt, '${_angle.round()}°', _angle, -30, 30, (v) => _change(() => _angle = v), divisions: 60)),
          ],
        ),
        _slider(l.designFontSize, '${_fontSize.round()} pt', _fontSize, 12, 60, (v) => _change(() => _fontSize = v)),
        _fieldLabel(l.designSnapTo),
        _hScroll([
          for (final (pos, t) in [
            (MarkPosition.topLeft, l.posTopLeft),
            (MarkPosition.topRight, l.posTopRight),
            (MarkPosition.center, l.posCenter),
            (MarkPosition.bottomLeft, l.posBottomLeft),
            (MarkPosition.bottomRight, l.posBottomRight),
          ])
            PdfNovaFilterChip(
              label: t,
              selected: _at == null && _position == pos,
              onTap: () => _edit(() {
                _at = null;
                _position = pos;
              }),
            ),
        ]),
        _fieldLabel(l.designScope),
        ..._scopeRows(count, rangeError, current: true),
      ]),
    ];
  }
}
