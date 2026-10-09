import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/ads/ad_provider.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';

/// Google's small native template (the compact panel and the reserved ad slot). Its outer card is the template's own
/// white outline shape, which no style reaches, so the card is light in both themes: white behind the texts too, dark
/// text, PDF NOVA's red action (in dark mode a dark text background on the white card looked broken; round 10).
NativeTemplateStyle nativeAdStyle(PdfNovaColors c) => NativeTemplateStyle(
  templateType: TemplateType.small,
  mainBackgroundColor: Colors.white,
  cornerRadius: 12,
  callToActionTextStyle: NativeTemplateTextStyle(textColor: Colors.white, backgroundColor: c.brandStrong, style: NativeTemplateFontStyle.bold, size: 14),
  primaryTextStyle: NativeTemplateTextStyle(textColor: const Color(0xFF171B26), style: NativeTemplateFontStyle.bold, size: 15),
  secondaryTextStyle: NativeTemplateTextStyle(textColor: const Color(0xFF4B5263), size: 13),
  tertiaryTextStyle: NativeTemplateTextStyle(textColor: const Color(0xFF4B5263), size: 12),
);

/// True once the reserved slot holds an ad: the shell then ends the page above it, so nothing scrolls under it.
final adSlotFilledProvider = NotifierProvider<AdSlotFilled, bool>(AdSlotFilled.new);

class AdSlotFilled extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool filled) => state = filled;
}

/// Free plan (round 8 #64): the reserved ad area at the bottom of Home, Files and Tools, docked just above the tab
/// bar (never over it). One AdMob native ad (Google's template with its own "Ad" label and AdChoices), loaded through
/// [AdProvider.loadSlotAd] and kept for the session. No ad (no fill, offline, consent, no unit id) = no slot at all,
/// never an empty box. [show] false (Settings) folds it away and keeps the ad. The shell never builds it for Pro.
class AdSlot extends ConsumerStatefulWidget {
  const AdSlot({super.key, required this.show});
  final bool show;

  @override
  ConsumerState<AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends ConsumerState<AdSlot> {
  SlotAd? _ad;
  Color? _styledFor; // the theme's brand colour the ad was styled with: a theme change loads a matching ad
  DateTime _triedAt = DateTime(0);
  bool _loading = false;
  late final ValueListenable<bool> _adsReady = ref.read(consentServiceProvider).adsReady;

  @override
  void initState() {
    super.initState();
    // A cold start builds the slot before consent is gathered (its first request gets no ad): ask again as soon as
    // ads may be requested, instead of waiting for a return from Settings a minute later.
    _adsReady.addListener(_onAdsReady);
  }

  void _onAdsReady() {
    if (_adsReady.value && _ad == null && mounted) _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.pc.brandStrong != _styledFor) _load();
  }

  @override
  void didUpdateWidget(AdSlot old) {
    super.didUpdateWidget(old);
    // No ad yet (no fill, offline): try again when the user comes back to a tab with the slot, at most once a minute.
    if (_ad == null && widget.show && !old.show && DateTime.now().difference(_triedAt) > const Duration(minutes: 1)) _load();
  }

  Future<void> _load() async {
    if (_loading) return;
    _loading = true;
    final c = context.pc;
    _styledFor = c.brandStrong; // the only themed colour of the card
    _triedAt = DateTime.now();
    final readyBefore = _adsReady.value;
    final ad = await ref.read(adProviderProvider).loadSlotAd(nativeAdStyle(c));
    _loading = false;
    if (!mounted) {
      ad?.dispose();
      return;
    }
    final old = _ad;
    if (ad == null && old != null) return; // a re-style found no fill: keep the ad already shown
    if (ad == null && !readyBefore && _adsReady.value) return _load(); // consent arrived while this one was asked
    setState(() => _ad = ad);
    ref.read(adSlotFilledProvider.notifier).set(ad != null);
    if (old != null) WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose()); // once its view is gone
    if (context.pc.brandStrong != _styledFor) _load(); // the theme changed while this one loaded
  }

  @override
  void dispose() {
    _adsReady.removeListener(_onAdsReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!widget.show || ad == null) return const SizedBox.shrink();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(PSpace.gutterSm, PSpace.sm, PSpace.gutterSm, PSpace.sm),
        child: SizedBox(key: const Key('ad-slot'), height: 104, child: ad.view),
      ),
    );
  }
}
