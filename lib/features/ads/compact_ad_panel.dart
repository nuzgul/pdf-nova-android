import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/ads/monetization_coordinator.dart' show adsLog;
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';

/// True while the panel is on screen: the shell then stops drawing content under the dock, so the ad sits in its
/// own space and never covers what the user is reading.
final compactAdVisible = ValueNotifier<bool>(false);

DateTime _lastTouch = DateTime.now();

/// The shell reports every touch: the panel only appears after the user has left the screen alone for a moment.
void noteUserActivity() => _lastTouch = DateTime.now();

/// Free plan only: a compact, dismissible AdMob native ad (Google's small native template, with its own "Ad" label
/// and AdChoices) docked above the tab bar. It becomes due after [MonetizationConfig.panelAdEvery] of use and
/// appears only at a calm moment on a main tab: never over a tool, the scanner, signing, the editor, a save or
/// export in progress, a sheet or dialog, the file picker or a purchase (those all sit above the tabs or send
/// the app to the background), and never while the user is touching the screen. Close removes it at once.
class CompactAdPanel extends ConsumerStatefulWidget {
  const CompactAdPanel({super.key});
  @override
  ConsumerState<CompactAdPanel> createState() => _CompactAdPanelState();
}

class _CompactAdPanelState extends ConsumerState<CompactAdPanel> {
  Timer? _timer;
  NativeAd? _ad;
  bool _loading = false;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ad?.dispose();
    compactAdVisible.value = false;
    super.dispose();
  }

  /// On a main tab with nothing above it, the app in front, and no touch for 2 seconds.
  bool get _calm =>
      mounted &&
      (ModalRoute.of(context)?.isCurrent ?? false) &&
      TickerMode.valuesOf(context).enabled &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
      DateTime.now().difference(_lastTouch) > const Duration(seconds: 2);

  void _tick() {
    if (_visible || _loading || !mounted) return;
    final id = AppConfig.nativeUnitId;
    if (id == null || !ref.read(consentServiceProvider).canRequestAds) return;
    final blocked = ref.read(monetizationCoordinatorProvider).panelBlockedReason(calm: _calm);
    if (blocked != null) return;
    _loading = true;
    final c = context.pc;
    NativeAd(
      adUnitId: id,
      request: const AdRequest(), // no keywords / content URLs: document content never reaches ad networks
      nativeAdOptions: NativeAdOptions(adChoicesPlacement: AdChoicesPlacement.topRightCorner),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: c.card,
        cornerRadius: 12,
        callToActionTextStyle: NativeTemplateTextStyle(textColor: Colors.white, backgroundColor: c.brandStrong, style: NativeTemplateFontStyle.bold, size: 14),
        primaryTextStyle: NativeTemplateTextStyle(textColor: c.textPrimary, style: NativeTemplateFontStyle.bold, size: 15),
        secondaryTextStyle: NativeTemplateTextStyle(textColor: c.textSecondary, size: 13),
        tertiaryTextStyle: NativeTemplateTextStyle(textColor: c.textSecondary, size: 12),
      ),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          _loading = false;
          // Still calm and still Free? Otherwise drop it: it's never shown late over something else.
          if (!mounted || ref.read(monetizationCoordinatorProvider).panelBlockedReason(calm: _calm) != null) {
            ad.dispose();
            return;
          }
          ref.read(monetizationCoordinatorProvider).onPanelShown();
          setState(() {
            _ad = ad as NativeAd;
            _visible = true;
          });
          compactAdVisible.value = true;
        },
        onAdFailedToLoad: (ad, e) {
          _loading = false;
          adsLog('panel ad failed to load (code ${e.code})');
          ad.dispose();
          if (mounted) ref.read(monetizationCoordinatorProvider).onPanelUnavailable();
        },
      ),
    ).load();
  }

  void _close() {
    setState(() => _visible = false);
    compactAdVisible.value = false;
    final ad = _ad;
    _ad = null;
    // Dispose after the slide-out, when the platform view is gone.
    Future.delayed(PMotion.slow, () => ad?.dispose());
  }

  @override
  Widget build(BuildContext context) {
    // Pro started, or something opened on top of the tabs: the panel goes away (it is never left under a route).
    ref.listen(isPremiumProvider, (_, premium) {
      if (premium && _visible) _close();
    });
    if (_visible && !(ModalRoute.of(context)?.isCurrent ?? true)) WidgetsBinding.instance.addPostFrameCallback((_) => mounted && _visible ? _close() : null);
    final l = context.l10n;
    final c = context.pc;
    final ad = _ad;
    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PMotion.slow,
      curve: PMotion.curve,
      alignment: Alignment.bottomCenter,
      child: !_visible || ad == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.gutterSm, 0, PSpace.gutterSm, PSpace.sm),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 2, 4, 8),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(PRadius.card),
                  border: Border.all(color: c.border),
                  boxShadow: PShadow.modal(c),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.favorite_outline_rounded, size: 14, color: c.textTertiary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l.adPanelNote,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelSm.copyWith(color: c.textTertiary),
                          ),
                        ),
                        TextButton.icon(
                          key: const Key('ad-panel-close'),
                          onPressed: _close,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: Text(l.commonClose),
                          style: TextButton.styleFrom(foregroundColor: c.textSecondary, minimumSize: const Size(48, 40)),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: SizedBox(height: 104, child: AdWidget(ad: ad)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
