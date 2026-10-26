part of 'scanner_screen.dart';

/// Stitch "ID & Book Scan", "Duplex Scanner" and "Batch Scanner" (design_reference/v2/id_book.png, duplex.png,
/// batch_scan.png): the camera in a card with its live status, shutter / gallery / AUTO, then the mode's own panels
/// (card sides and output layout; fronts → backs phases, interleaving and feed order; burst telemetry, feeder strip,
/// trigger sensitivity and assembly) and the review button. Other modes keep the full-screen camera.
extension _StitchScanner on _ScannerScreenState {
  bool get _stitchMode => const {ScanMode.id, ScanMode.book, ScanMode.receipt, ScanMode.duplex, ScanMode.batch}.contains(_mode);

  String _toolId() => switch (_mode) {
    ScanMode.id => 'id_scan',
    ScanMode.book => 'book_scan',
    ScanMode.receipt => 'receipt_scan',
    ScanMode.duplex => 'duplex_scan',
    _ => 'high_speed_scan',
  };

  void _switchMode(ScanMode m, {bool passport = false}) {
    _update(() {
      _mode = m;
      _passport = passport;
      if (m == ScanMode.batch || m == ScanMode.duplex) _auto = true;
    });
    ref.read(scanSessionProvider.notifier).setMode(m);
  }

  /// The camera (cover-fitted) with the ID guide, grid and the live page outline. Records the box it is shown in:
  /// the tracker only calls a page ready when its corners are inside the part of the frame that box shows.
  Widget _cameraView() {
    final cam = _cam;
    if (cam == null || !cam.value.isInitialized) {
      return const ColoredBox(
        color: Color(0xFF1B2130),
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    return LayoutBuilder(builder: (_, box) => _coverPreview(box, cam));
  }

  Widget _coverPreview(BoxConstraints box, CameraController cam) {
    _viewport = box.biggest; // read by the next analysed frame; no rebuild needed
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: cam.value.previewSize!.height,
        height: cam.value.previewSize!.width,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CameraPreview(cam),
            if (_grid) const CustomPaint(painter: _GridPainter()),
            if (_mode == ScanMode.id) CustomPaint(painter: _IdGuidePainter(aspect: _passport ? 125 / 88 : 1.586)),
            if (_det != null)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: PMotion.base,
                builder: (_, v, _) => CustomPaint(
                  painter: _QuadPainter(_det!.quad.map(_toPreview), locked: _stable, color: _stable ? const Color(0xFF34D399) : const Color(0xFF22D3EE)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Widget _chip(String text, {Color dot = const Color(0xFF34D399), Color? background, Color foreground = Colors.white, IconData? icon}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: background ?? Colors.black.withValues(alpha: .55), borderRadius: BorderRadius.circular(PRadius.pill)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Icon(icon, size: 16, color: foreground)
        else
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.labelMd.copyWith(color: foreground, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );

  /// Gallery · shutter (+ the switch to Google's scanner, round 14) · AUTO (Stitch capture row).
  Widget _captureRow(BuildContext context, int count) {
    final l = context.l10n;
    final c = context.pc;
    final session = ref.read(scanSessionProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PSpace.margin, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: count == 0
                  ? Tooltip(
                      message: l.scanImportGallery,
                      child: Material(
                        color: c.card,
                        borderRadius: BorderRadius.circular(PRadius.card),
                        elevation: 1,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(PRadius.card),
                          onTap: _importFromGallery,
                          child: SizedBox.square(dimension: 52, child: Icon(Icons.photo_library_outlined, color: c.brandStrong)),
                        ),
                      ),
                    )
                  : Semantics(
                      button: true,
                      label: l.scanReview(count),
                      child: GestureDetector(
                        onTap: _review,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 52,
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(PRadius.card),
                                border: Border.all(color: c.border, width: 2),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.file(File(session.pages.last.photoPath), fit: BoxFit.cover, cacheWidth: 160),
                            ),
                            Positioned(
                              top: -8,
                              right: -8,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                                child: Text('$count', style: PType.labelSm.copyWith(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          Expanded(
            child: Center(
              // Shutter + Google side by side; scaled down rather than overflowing on very narrow phones.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      button: true,
                      label: l.scanCapture,
                      child: GestureDetector(
                        onTap: () => _capture(),
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(color: c.card, shape: BoxShape.circle, boxShadow: PShadow.md(c)),
                          padding: const EdgeInsets.all(6),
                          child: Container(
                            decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                            child: _capturing
                                ? const Padding(
                                    padding: EdgeInsets.all(20),
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                                  )
                                : const Icon(Icons.photo_camera_outlined, color: Colors.white, size: 30),
                          ),
                        ),
                      ),
                    ),
                    if (_googleHere) ...[const SizedBox(width: 12), _GoogleSwitch(onTap: _scanWithGoogle, onCard: true)],
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: 96,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Semantics(
                button: true,
                toggled: _auto,
                label: l.scanAutoScan,
                excludeSemantics: true,
                onTap: () => _update(() => _auto = !_auto),
                child: Material(
                  color: c.card,
                  borderRadius: BorderRadius.circular(PRadius.card),
                  elevation: 1,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.card),
                    onTap: () => _update(() => _auto = !_auto),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.autorenew_rounded, size: 20, color: _auto ? c.brandStrong : c.textTertiary),
                          const SizedBox(width: 4),
                          Text(
                            l.scanAuto,
                            style: PType.labelMd.copyWith(color: _auto ? c.brandStrong : c.textTertiary, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, List<Widget> children, {EdgeInsets padding = const EdgeInsets.all(12)}) {
    final c = context.pc;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PSpace.margin),
      padding: padding,
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _toggleRow(BuildContext context, IconData icon, String title, String sub, bool value, ValueChanged<bool>? onChanged, {Color? tile, String? badge, bool checkbox = false}) {
    final c = context.pc;
    final off = onChanged == null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: tile ?? c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Icon(icon, size: 20, color: off ? c.textTertiary : c.brandStrong),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PType.titleSm.copyWith(color: off ? c.textTertiary : c.textPrimary)),
                Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          if (badge != null) ...[const SizedBox(width: 6), StitchBadge(badge, tone: StitchBadgeTone.neutral)],
          const SizedBox(width: 8),
          if (checkbox)
            Checkbox(
              value: value,
              onChanged: off ? null : (v) => onChanged(v ?? false),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              side: BorderSide(color: c.outline, width: 2),
              activeColor: c.brandStrong,
            )
          else
            StitchToggle(value: value, onChanged: off ? (_) {} : onChanged, semanticLabel: title),
        ],
      ),
    );
  }

  Widget _bottomBar(
    BuildContext context, {
    required String secondary,
    required IconData secondaryIcon,
    VoidCallback? onSecondary,
    required String primary,
    required IconData primaryIcon,
    VoidCallback? onPrimary,
  }) {
    final c = context.pc;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.canvas.withValues(alpha: .96),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 24, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 12),
          child: Row(
            children: [
              Flexible(
                child: PdfNovaSecondaryButton(label: secondary, icon: secondaryIcon, expand: false, onPressed: onSecondary),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: PdfNovaPrimaryButton(label: primary, icon: primaryIcon, onPressed: onPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Removes [id] so it can be shot again (Retake).
  void _retake(String? id) {
    if (id == null) return;
    ref.read(scanSessionProvider.notifier).remove(id);
    _update(() {});
  }

  Widget _stitchScaffold(BuildContext context, String status) {
    final l = context.l10n;
    final c = context.pc;
    final session = ref.watch(scanSessionProvider);
    final tool = allTools.where((t) => t.id == _toolId()).firstOrNull;
    final (body, bottom) = switch (_mode) {
      ScanMode.duplex => _duplexBody(context, session, status),
      ScanMode.batch => _batchBody(context, session, status),
      _ => _idBookBody(context, session, status),
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard()) {
          if (widget.replacePageId == null && !widget.fromReview) await ref.read(scanSessionProvider.notifier).clear();
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: c.canvas,
        appBar: PdfNovaFlowHeader(
          title: tool == null ? _modeLabel(_mode) : toolTitle(l, tool.id),
          overline: l.scanStudio,
          actions: [
            PdfNovaIconButton(icon: Icons.grid_on_rounded, tooltip: l.scanGrid, tinted: _grid, color: _grid ? c.brandStrong : c.textSecondary, onPressed: () => _update(() => _grid = !_grid)),
            if (tool != null)
              PdfNovaIconButton(icon: Icons.info_outline_rounded, tooltip: l.toolInfoFor(toolTitle(l, tool.id)), color: c.textSecondary, onPressed: () => showToolInfo(context, ref, tool)),
            PdfNovaProfileButton(tooltip: l.profileTooltip, onTap: () => showProfileSheet(context, ref)),
          ],
        ),
        body: body,
        bottomNavigationBar: bottom,
      ),
    );
  }

  // ------------------------------------------------------------------------------------------------ ID & book

  (Widget, Widget) _idBookBody(BuildContext context, ScanSession session, String status) {
    final l = context.l10n;
    final c = context.pc;
    final pages = session.pages;
    final front = pages.where((p) => p.side == 'front').firstOrNull, back = pages.where((p) => p.side == 'back').firstOrNull;
    final idCard = _mode == ScanMode.id && !_passport;
    final settings = ref.watch(settingsProvider);
    const dark = Color(0xFF283044);

    Widget tab(String label, IconData icon, bool on, VoidCallback? onTap) => Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(PRadius.sm),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.sm),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                children: [
                  Icon(icon, size: 18, color: on ? c.brandStrong : Colors.white.withValues(alpha: onTap == null ? .35 : .8)),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: PType.labelSm.copyWith(
                      color: on ? c.brandStrong : Colors.white.withValues(alpha: onTap == null ? .35 : .85),
                      fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    Widget side(String title, String sub, ScanPage? page, bool active) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: active ? c.brandStrong.withValues(alpha: .35) : Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(PRadius.sm)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 30,
              decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(4)),
              clipBehavior: Clip.antiAlias,
              child: page == null ? const Icon(Icons.crop_free_rounded, size: 18, color: Colors.white70) : Image.file(File(page.photoPath), fit: BoxFit.cover, cacheWidth: 120),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PType.labelSm.copyWith(color: page != null ? const Color(0xFF34D399) : Colors.white, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PType.labelSm.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final done = idCard ? [front, back].where((p) => p != null).length : pages.length;
    final body = ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Container(
          color: dark,
          padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _chip('${l.scanEdgeActive} • ${_auto ? l.scanAutoOn : l.scanAutoOff}', background: Colors.white.withValues(alpha: .12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _GlassCircle(
                    icon: switch (_flash) {
                      FlashMode.auto => Icons.flash_auto_rounded,
                      FlashMode.torch => Icons.flash_on_rounded,
                      _ => Icons.flash_off_rounded,
                    },
                    tooltip: switch (_flash) {
                      FlashMode.auto => l.scanFlashAuto,
                      FlashMode.torch => l.scanFlashOn,
                      _ => l.scanFlashOff,
                    },
                    onTap: _cycleFlash,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(PRadius.card)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    tab(l.scanTabIdCard, Icons.badge_outlined, _mode == ScanMode.id && !_passport, pages.isNotEmpty && _mode != ScanMode.id ? null : () => _switchMode(ScanMode.id)),
                    tab(l.scanTabPassport, Icons.menu_book_rounded, _mode == ScanMode.id && _passport, pages.isNotEmpty ? null : () => _switchMode(ScanMode.id, passport: true)),
                    tab(l.scanTabBook, Icons.auto_stories_outlined, _mode == ScanMode.book, pages.isNotEmpty && _mode == ScanMode.id ? null : () => _switchMode(ScanMode.book)),
                    tab(l.scanModeReceipt, Icons.receipt_long_outlined, _mode == ScanMode.receipt, pages.isNotEmpty && _mode == ScanMode.id ? null : () => _switchMode(ScanMode.receipt)),
                  ],
                ),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _cameraView(),
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: Semantics(liveRegion: true, child: _chip(status, dot: _stable ? const Color(0xFF34D399) : Colors.white)),
                  ),
                ),
                if (_capturing) Container(color: Colors.white.withValues(alpha: .25)),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: dark.withValues(alpha: .92), borderRadius: BorderRadius.circular(PRadius.card)),
                    child: idCard
                        ? Row(
                            children: [
                              side(l.scanSide1, front == null ? l.scanWaiting : l.scanScanned, front, front == null),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white54),
                              ),
                              side(l.scanSide2, back != null ? l.scanScanned : (front == null ? l.scanWaiting : l.scanScanning), back, front != null && back == null),
                            ],
                          )
                        : Row(children: [side(_modeLabel(_mode), l.scanPagesDone(pages.length), pages.lastOrNull, true)]),
                  ),
                ),
              ],
            ),
          ),
        ),
        _captureRow(context, pages.length),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
          child: Row(
            children: [
              Icon(Icons.tune_rounded, color: c.brandStrong),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.scanOutputProcessing, style: PType.titleMd.copyWith(color: c.textPrimary)),
              ),
              StitchBadge(l.scanOnDevice, tone: StitchBadgeTone.brand, pill: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (idCard) ...[
          _card(context, [
            Row(
              children: [
                Expanded(
                  child: Text(l.scanOutputLayout, style: PType.titleSm.copyWith(color: c.textPrimary)),
                ),
                Text(l.scanPrintReady, style: PType.labelSm.copyWith(color: c.textSecondary)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final (i, (one, title, sub)) in [(true, l.scanSingleSheet, l.scanSingleSheetSub), (false, l.scanSeparatePages, l.scanSeparatePagesSub)].indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: session.idOnePage == one,
                      child: Material(
                        color: c.card,
                        borderRadius: BorderRadius.circular(PRadius.card),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(PRadius.card),
                          onTap: () => ref.read(scanSessionProvider.notifier).setOptions(idOnePage: one),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(PRadius.card),
                              border: Border.all(color: session.idOnePage == one ? c.brandStrong : c.border, width: session.idOnePage == one ? 2 : 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      height: 72,
                                      decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.sm)),
                                      alignment: Alignment.center,
                                      child: one
                                          ? Column(
                                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                              children: [
                                                for (final t in [l.scanIdFrontLabel, l.scanIdBackLabel])
                                                  Container(
                                                    width: 90,
                                                    padding: const EdgeInsets.symmetric(vertical: 2),
                                                    decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(4)),
                                                    child: Text(
                                                      t.toUpperCase(),
                                                      textAlign: TextAlign.center,
                                                      style: PType.labelSm.copyWith(fontSize: 9, color: c.brandStrong, fontWeight: FontWeight.w700),
                                                    ),
                                                  ),
                                              ],
                                            )
                                          : Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                for (final t in ['P.1', 'P.2'])
                                                  Container(
                                                    width: 28,
                                                    height: 38,
                                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(3)),
                                                    child: Text(t, style: PType.labelSm.copyWith(fontSize: 9, color: c.textPrimary)),
                                                  ),
                                              ],
                                            ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: Icon(
                                        session.idOnePage == one ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                        size: 20,
                                        color: session.idOnePage == one ? c.brandStrong : c.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                                Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ]),
          const SizedBox(height: 12),
        ],
        _card(context, [
          _toggleRow(context, Icons.transform_rounded, l.scanDeskew, l.scanDeskewSub, settings.autoRectify, (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(autoRectify: v))),
          Divider(height: 1, color: c.divider),
          _toggleRow(
            context,
            Icons.menu_book_outlined,
            l.scanSpine,
            l.scanSpineSub,
            _mode == ScanMode.book && session.flattenCurves,
            _mode == ScanMode.book ? (v) => ref.read(scanSessionProvider.notifier).setOptions(flattenCurves: v) : null,
            tile: c.tertiary.withValues(alpha: .12),
            badge: _mode == ScanMode.book ? null : l.scanBookOnly,
          ),
          if (_mode == ScanMode.book) ...[
            Divider(height: 1, color: c.divider),
            _toggleRow(context, Icons.vertical_split_outlined, l.bookTwoPages, l.scanTwoPagesSub, _twoPages, (v) => _update(() => _twoPages = v)),
          ],
        ]),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: PSpace.margin),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: c.brandStrong),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.scanTipTitle, style: PType.titleSm.copyWith(color: c.brandStrong)),
                    const SizedBox(height: 2),
                    Text(switch (_mode) {
                      ScanMode.book => l.scanTipBook,
                      ScanMode.receipt => l.scanTipReceipt,
                      _ => l.scanTipId,
                    }, style: PType.bodySm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline_rounded, size: 14, color: c.textSecondary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                l.scanLocalOnly,
                textAlign: TextAlign.center,
                style: PType.labelSm.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
    final retakeId = idCard ? (back ?? front)?.id : pages.lastOrNull?.id;
    final bottom = _bottomBar(
      context,
      secondary: idCard && back == null ? l.scanRetakeFront : l.scanRetake,
      secondaryIcon: Icons.restart_alt_rounded,
      onSecondary: retakeId == null ? null : () => _retake(retakeId),
      primary: idCard ? l.scanReviewCombine(done) : l.scanReview(pages.length),
      primaryIcon: Icons.picture_as_pdf_outlined,
      onPrimary: pages.isEmpty ? null : _review,
    );
    return (body, bottom);
  }

  // ------------------------------------------------------------------------------------------------ duplex

  (Widget, Widget) _duplexBody(BuildContext context, ScanSession session, String status) {
    final l = context.l10n;
    final c = context.pc;
    final pages = session.pages;
    final fronts = pages.where((p) => p.side == 'front').length, backs = pages.where((p) => p.side == 'back').length;
    final pct = fronts == 0 ? 0 : (100 * backs / fronts).round();
    String nums(Iterable<int> v) {
      final list = v.toList();
      if (list.isEmpty) return '—';
      return list.length <= 3 ? list.join(', ') : '${list.take(3).join(', ')}…';
    }

    final odd = [for (var i = 0; i < fronts; i++) 2 * i + 1];
    final even = [for (var i = 0; i < backs; i++) session.duplexReverse ? 2 * (fronts - i) : 2 * (i + 1)];

    Widget phase(int n, bool done, bool active, String title, String sub, String trailing) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: done ? const Color(0xFF34D399).withValues(alpha: .25) : (active ? c.brandStrong : c.surfaceContainer), shape: BoxShape.circle),
          child: done
              ? const Icon(Icons.check_rounded, size: 18, color: Color(0xFF047857))
              : Text(
                  '$n',
                  style: PType.labelMd.copyWith(color: active ? Colors.white : c.textSecondary, fontWeight: FontWeight.w700),
                ),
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
        Text(
          trailing,
          style: PType.labelSm.copyWith(color: done ? c.tertiary : c.brandStrong, fontWeight: FontWeight.w600),
        ),
      ],
    );

    Widget box(String caps, String value, String? count, {bool output = false}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(color: output ? c.surfaceContainer.withValues(alpha: .6) : c.brandTint.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
        child: Column(
          children: [
            Text(
              caps.toUpperCase(),
              textAlign: TextAlign.center,
              style: PType.labelSm.copyWith(color: output ? c.brandStrong : c.textSecondary, letterSpacing: .4),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.titleSm.copyWith(color: c.brandStrong),
            ),
            if (count != null)
              Text(
                count,
                style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );

    Widget radio(bool reverse, String title, String sub, {String? badge}) {
      final on = session.duplexReverse == reverse;
      return Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? c.brandTint.withValues(alpha: .5) : c.surfaceContainer.withValues(alpha: .4),
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: on
                ? null
                : () {
                    // Backs already scanned are re-interleaved in the new order.
                    if (backs > 0) {
                      ref.read(scanSessionProvider.notifier).reverseBacks();
                    } else {
                      ref.read(scanSessionProvider.notifier).setDuplexReverse(reverse);
                    }
                  },
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: on ? c.brandStrong : c.textTertiary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                            if (badge != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill)),
                                child: Text(badge, style: PType.labelSm.copyWith(color: Colors.white, fontSize: 10)),
                              ),
                          ],
                        ),
                        Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final body = ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 16),
      children: [
        _card(context, [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.card)),
                child: Icon(Icons.layers_outlined, color: c.brandStrong),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l.scanModeDuplex, style: PType.titleSm.copyWith(color: c.textPrimary)),
                        StitchBadge(l.duplexAutoCollate, tone: StitchBadgeTone.brand),
                      ],
                    ),
                    Text(l.duplexSheets(fronts, pages.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ]),
        const SizedBox(height: 12),
        _card(context, [
          phase(1, _duplexBacks || (fronts > 0 && backs > 0), !_duplexBacks, _duplexBacks ? l.duplexPhase1Done : l.duplexPhase1, l.duplexFrontsSub(nums(odd)), l.duplexScannedCount(fronts)),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 13, top: 4, bottom: 4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(width: 2, height: 16, color: c.border),
            ),
          ),
          phase(2, fronts > 0 && backs >= fronts, _duplexBacks, l.duplexPhase2, l.duplexBacksSub(nums(even)), l.duplexOf(backs, fronts)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 20, color: c.brandStrong),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.duplexOrientationTip, style: PType.bodySm.copyWith(color: c.textPrimary)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          PdfNovaSecondaryButton(
            label: _duplexBacks ? l.duplexBackToFronts : l.duplexStartBacks,
            icon: _duplexBacks ? Icons.flip_to_front_rounded : Icons.flip_to_back_rounded,
            onPressed: pages.isEmpty ? null : () => _toggleDuplex(pages.isNotEmpty),
          ),
        ]),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .42,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _cameraView(),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _chip(l.scanAutoEdge, background: Colors.black.withValues(alpha: .55), foreground: const Color(0xFF6EE7B7)),
                  ),
                  if (_det != null) Positioned(top: 12, right: 12, child: _chip(l.scanConfidence((_det!.confidence * 100).round()), icon: Icons.center_focus_strong_outlined)),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Semantics(liveRegion: true, child: _chip(status, icon: _stable ? Icons.check_circle_outline_rounded : Icons.center_focus_weak_rounded)),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: Row(
                      children: [
                        if (_stable) _chip(l.scanStabilized, dot: Colors.white, background: Colors.transparent),
                        const Spacer(),
                        Text(
                          _capturing ? l.scanCapturing : l.scanReady,
                          style: PType.labelMd.copyWith(color: const Color(0xFF6EE7B7), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  if (_capturing) Container(color: Colors.white.withValues(alpha: .25)),
                ],
              ),
            ),
          ),
        ),
        _captureRow(context, pages.length),
        _card(context, [
          Row(
            children: [
              Expanded(
                child: Text(l.duplexPipeline.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
              ),
              Text(session.duplexReverse ? l.duplexReverseOrder : l.duplexSameOrder, style: PType.labelSm.copyWith(color: c.brandStrong)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              box(l.duplexFronts, nums(odd), fronts == 0 ? null : '$fronts'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.add_rounded, color: c.brandStrong),
              ),
              box(l.duplexBacksCaps, nums(even), backs == 0 ? null : '$backs'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.arrow_forward_rounded, color: c.textPrimary),
              ),
              box(l.duplexOutput, pages.isEmpty ? '—' : 'P.1 – P.${pages.length}', null, output: true),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(PRadius.pill),
            child: LinearProgressIndicator(value: fronts == 0 ? 0 : backs / fronts, minHeight: 8, backgroundColor: c.surfaceContainer, color: c.brandStrong),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(l.duplexStitched(pages.length), style: PType.labelSm.copyWith(color: c.textSecondary)),
              ),
              Text(
                l.duplexCollated(pct),
                style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ]),
        const SizedBox(height: 12),
        _card(context, [
          Text(l.duplexFeedOrder, style: PType.titleMd.copyWith(color: c.textPrimary)),
          Text(l.duplexFeedOrderSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
          const SizedBox(height: 10),
          radio(true, l.duplexReverseOrder, l.duplexReverseOrderSub, badge: l.replaceRecommended),
          const SizedBox(height: 8),
          radio(false, l.duplexSameOrder, l.duplexSameOrderSub),
          if (pages.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(l.duplexStrip, style: PType.titleSm.copyWith(color: c.textPrimary)),
                ),
                TextButton.icon(onPressed: _review, icon: const Icon(Icons.pan_tool_alt_outlined, size: 16), label: Text(l.duplexReorderInReview)),
              ],
            ),
            SizedBox(
              height: 96,
              child: PdfNovaScrollCue(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final (i, pg) in pages.indexed)
                      Container(
                        width: 72,
                        margin: const EdgeInsetsDirectional.only(end: 8),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: c.brandTint.withValues(alpha: .5), borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Image.file(File(pg.viewPath), fit: BoxFit.cover, width: double.infinity, cacheWidth: 140),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.pageShort('${i + 1}'),
                              style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 12),
        _card(context, [
          Text(l.duplexEngine, style: PType.titleMd.copyWith(color: c.textPrimary)),
          _toggleRow(context, Icons.shutter_speed_outlined, l.duplexAutoShutter, l.duplexAutoShutterSub, _auto, (v) => _update(() => _auto = v), tile: Colors.transparent, checkbox: true),
          _toggleRow(
            context,
            Icons.screen_rotation_alt_outlined,
            l.duplexRotateBacks,
            l.duplexRotateBacksSub,
            session.rotateBacks,
            (v) => ref.read(scanSessionProvider.notifier).setOptions(rotateBacks: v),
            tile: Colors.transparent,
            checkbox: true,
          ),
          _toggleRow(
            context,
            Icons.filter_none_rounded,
            l.duplexSkipBlank,
            l.duplexSkipBlankSub,
            session.skipBlank,
            (v) => ref.read(scanSessionProvider.notifier).setOptions(removeBlank: v),
            tile: Colors.transparent,
            checkbox: true,
          ),
        ]),
      ],
    );
    final bottom = _bottomBar(
      context,
      secondary: pages.isEmpty ? l.scanRetake : l.duplexRetakeN(pages.length),
      secondaryIcon: Icons.restart_alt_rounded,
      onSecondary: pages.isEmpty ? null : () => _retake(pages.last.id),
      primary: l.duplexCollate(pages.length),
      primaryIcon: Icons.merge_type_rounded,
      onPrimary: pages.isEmpty ? null : _review,
    );
    return (body, bottom);
  }

  // ------------------------------------------------------------------------------------------------ batch

  (Widget, Widget) _batchBody(BuildContext context, ScanSession session, String status) {
    final l = context.l10n;
    final c = context.pc;
    final pages = session.pages;
    final shots = _shots;
    final perSheet = shots.length < 2 ? null : shots.last.difference(shots.first).inMilliseconds / 1000 / (shots.length - 1);
    final justAcquired = shots.isNotEmpty && DateTime.now().difference(shots.last).inSeconds < 3;

    Widget assembly(ScanAssembly a, String title, String sub, String badge, {Color? badgeColor}) {
      final on = session.assembly == a;
      return Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? c.brandTint.withValues(alpha: .5) : Colors.transparent,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: () => ref.read(scanSessionProvider.notifier).setOptions(assembly: a),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, color: on ? c.brandStrong : c.textTertiary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(color: badgeColor ?? c.surfaceContainer, borderRadius: BorderRadius.circular(4)),
                              child: Text(badge, style: PType.labelSm.copyWith(color: c.textPrimary)),
                            ),
                          ],
                        ),
                        Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final body = ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l.batchHeader.toUpperCase(),
                    style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600, letterSpacing: .6),
                  ),
                  StitchBadge(_auto ? l.batchBurstOn : l.batchBurstOff, tone: StitchBadgeTone.brand, pill: true),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.collections_outlined, size: 18, color: c.brandStrong),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(l.batchCached(pages.length), style: PType.bodyMd.copyWith(color: c.textPrimary)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _cameraView(),
                  if (justAcquired)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _chip(l.batchAcquired(pages.length), icon: Icons.document_scanner_outlined, background: const Color(0xFF047857).withValues(alpha: .9)),
                    ),
                  Positioned(top: 12, right: 12, child: _chip(_auto ? l.batchHandsFreeOn : l.batchHandsFreeOff, dot: _auto ? const Color(0xFFEF4444) : Colors.white54)),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 0,
                    bottom: 0,
                    child: Center(child: Semantics(liveRegion: true, child: _chip(status))),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.speed_rounded, color: Color(0xFF6EE7B7)),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.batchTelemetry, style: PType.labelSm.copyWith(color: Colors.white70)),
                              Text(perSheet == null ? '—' : l.batchRate(perSheet.toStringAsFixed(1), (60 / perSheet).round()), style: PType.titleSm.copyWith(color: Colors.white)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_det != null)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: _chip(l.scanConfidence((_det!.confidence * 100).round()), icon: Icons.auto_fix_high_rounded, background: Colors.white.withValues(alpha: .92), foreground: c.textPrimary),
                    ),
                  if (_capturing) Container(color: Colors.white.withValues(alpha: .25)),
                ],
              ),
            ),
          ),
        ),
        _captureRow(context, pages.length),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
          child: Row(
            children: [
              Text(l.batchFeeder, style: PType.titleMd.copyWith(color: c.textPrimary)),
              const SizedBox(width: 8),
              StitchBadge(l.batchItems(pages.length), tone: StitchBadgeTone.brand),
              const Spacer(),
              TextButton(onPressed: pages.isEmpty ? null : _review, child: Text(l.linkReorder)),
            ],
          ),
        ),
        SizedBox(
          height: pages.isEmpty ? 56 : 132,
          child: pages.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                  child: Text(l.batchEmpty, style: PType.bodySm.copyWith(color: c.textSecondary)),
                )
              : PdfNovaScrollCue(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                    children: [
                      for (final (i, pg) in pages.indexed)
                        Container(
                          width: 96,
                          margin: const EdgeInsetsDirectional.only(end: 8),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(File(pg.viewPath), fit: BoxFit.cover, cacheWidth: 200),
                              Positioned(
                                top: 4,
                                left: 4,
                                child: Semantics(
                                  button: true,
                                  label: l.commonDelete,
                                  child: InkWell(
                                    onTap: () => _retake(pg.id),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(color: Color(0xFFDC2626), shape: BoxShape.circle),
                                      child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                              if (pg.autoDetected)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(color: Color(0xFF047857), shape: BoxShape.circle),
                                    child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                                  ),
                                ),
                              Positioned(
                                left: 4,
                                bottom: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: .6), borderRadius: BorderRadius.circular(4)),
                                  child: Text('#${i + 1}', style: PType.labelSm.copyWith(color: Colors.white)),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 12),
        _card(context, [
          Row(
            children: [
              Icon(Icons.tune_rounded, color: c.brandStrong),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.batchTrigger, style: PType.titleMd.copyWith(color: c.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(l.batchSensitivity, style: PType.labelMd.copyWith(color: c.textSecondary)),
          const SizedBox(height: 6),
          StitchSegmented<int>(
            value: _speed,
            onChanged: (v) {
              while (_speed != v) {
                _cycleSpeed();
              }
            },
            segments: [(value: 0, label: l.scanSpeedCareful, icon: null), (value: 1, label: l.scanSpeedBalanced, icon: null), (value: 2, label: l.scanSpeedFast, icon: null)],
          ),
          const SizedBox(height: 8),
          _toggleRow(context, Icons.vibration_rounded, l.batchHaptic, l.batchHapticSub, _haptics, (v) => _update(() => _haptics = v), tile: Colors.transparent),
          _toggleRow(context, Icons.volume_up_outlined, l.batchSound, l.batchSoundSub, _sound, (v) => _update(() => _sound = v), tile: Colors.transparent),
          _toggleRow(
            context,
            Icons.filter_none_rounded,
            l.batchBlank,
            l.batchBlankSub,
            session.skipBlank,
            (v) => ref.read(scanSessionProvider.notifier).setOptions(removeBlank: v),
            tile: Colors.transparent,
          ),
        ]),
        const SizedBox(height: 12),
        _card(context, [
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, color: c.brandStrong),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.batchAssembly, style: PType.titleMd.copyWith(color: c.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          assembly(ScanAssembly.pdf, l.batchAssemblyPdf, l.batchAssemblyPdfSub, l.batchAssemblyPdfBadge, badgeColor: const Color(0xFF85F8C4).withValues(alpha: .6)),
          assembly(ScanAssembly.compact, l.batchAssemblyCompact, l.batchAssemblyCompactSub, l.batchAssemblyCompactBadge),
          assembly(ScanAssembly.images, l.batchAssemblyImages, l.batchAssemblyImagesSub, 'JPG'),
        ]),
      ],
    );
    final bottom = _bottomBar(
      context,
      secondary: _auto ? l.batchPause : l.batchResume,
      secondaryIcon: _auto ? Icons.pause_rounded : Icons.play_arrow_rounded,
      onSecondary: () => _update(() => _auto = !_auto),
      primary: l.batchFinish(pages.length),
      primaryIcon: Icons.bolt_rounded,
      onPrimary: pages.isEmpty ? null : _review,
    );
    return (body, bottom);
  }
}
