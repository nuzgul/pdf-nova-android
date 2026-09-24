import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Isolated Google UMP consent flow. Ads SDK is initialized only after consent info is gathered,
/// and only if [canRequestAds] is true (EEA/UK users see Google's certified consent form).
class ConsentService {
  bool _canRequestAds = false;
  bool _initialized = false;
  bool get canRequestAds => _canRequestAds;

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
  }

  Future<bool> privacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;

  Future<void> showPrivacyOptions() async {
    final c = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) => c.complete());
    await c.future;
    _canRequestAds = await ConsentInformation.instance.canRequestAds();
  }
}
