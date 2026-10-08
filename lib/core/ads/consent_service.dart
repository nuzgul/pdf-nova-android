import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/app_config.dart';

/// Isolated Google UMP consent flow. Ads SDK is initialized only after consent info is gathered,
/// and only if [canRequestAds] is true (EEA/UK users see Google's certified consent form). Personalisation follows
/// the user's choice: the SDK reads the consent string UMP stores, so a refusal gets non-personalised ads only.
class ConsentService {
  bool _canRequestAds = false;
  bool _initialized = false;
  Future<void>? _gathering;
  bool get canRequestAds => _canRequestAds;

  /// True once ads may be requested and the SDK is ready. An ad view built before that (the reserved slot on a cold
  /// start, where consent takes a few seconds) listens to it and asks again then.
  ValueListenable<bool> get adsReady => _adsReady;
  final _adsReady = ValueNotifier(false);

  Future<void> gatherAndInitialize() => _gathering = _gather();

  Future<void> _gather() async {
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
    await _refresh();
  }

  /// After a consent change: re-read it and start the SDK (with this build's test devices) if ads are now allowed.
  Future<void> _refresh() async {
    _canRequestAds = await ConsentInformation.instance.canRequestAds();
    if (_canRequestAds && !_initialized) {
      await AdConfig.resolveDevice(); // qa: this phone registers itself as a test device → real units in test mode
      await MobileAds.instance.initialize();
      final testIds = AdConfig.requestTestDeviceIds;
      if (testIds.isNotEmpty) await MobileAds.instance.updateRequestConfiguration(RequestConfiguration(testDeviceIds: testIds));
      _initialized = true;
    }
    _adsReady.value = _canRequestAds && _initialized;
  }

  /// Whether Settings shows "Ad privacy choices" (only where a privacy options form is required). Waits for the
  /// consent info of this launch first: asked earlier, the status would still read "unknown".
  Future<bool> privacyOptionsRequired() async {
    await _gathering;
    return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
  }

  Future<void> showPrivacyOptions() async {
    final c = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) => c.complete());
    await c.future;
    await _refresh();
  }
}
