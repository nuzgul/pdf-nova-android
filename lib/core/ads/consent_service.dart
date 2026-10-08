import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Isolated Google UMP consent flow. Ads SDK is initialized only after consent info is gathered,
/// and only if [canRequestAds] is true (EEA/UK users see Google's certified consent form).
class ConsentService {
  bool _canRequestAds = false;
  bool _initialized = false;
  bool get canRequestAds => _canRequestAds;

  /// True once ads may be requested and the SDK is ready. An ad view built before that (the reserved slot on a cold
  /// start, where consent takes a few seconds) listens to it and asks again then.
  ValueListenable<bool> get adsReady => _adsReady;
  final _adsReady = ValueNotifier(false);

  Future<void> gatherAndInitialize() async {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        if (!done.isCompleted) done.complete();
      },
      (_) {
        if (!done.isCompleted) done.complete(); // offline etc.: fall back to previous consent state
      },
    );
    await done.future.timeout(const Duration(seconds: 15), onTimeout: () {});
    _canRequestAds = await ConsentInformation.instance.canRequestAds();
    if (_canRequestAds && !_initialized) {
      await MobileAds.instance.initialize();
      _initialized = true;
    }
    _adsReady.value = _canRequestAds && _initialized;
  }

  Future<bool> privacyOptionsRequired() async => await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;

  Future<void> showPrivacyOptions() async {
    final c = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) => c.complete());
    await c.future;
    _canRequestAds = await ConsentInformation.instance.canRequestAds();
    _adsReady.value = _canRequestAds && _initialized;
  }
}
