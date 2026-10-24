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
  final _gathered = Completer<void>(); // this launch's consent info is known

  /// Ads may be requested: consent allows it AND the SDK is set up (a QA phone registered as a test device first).
  bool get canRequestAds => _canRequestAds && _initialized;

  /// True once ads may be requested and the SDK is ready. An ad view built before that (the reserved slot on a cold
  /// start, where consent takes a few seconds) listens to it and asks again then.
  ValueListenable<bool> get adsReady => _adsReady;
  final _adsReady = ValueNotifier(false);

  /// One run at a time: callers arriving during a run (the rewarded sheet, the AI gate) wait for it instead of
  /// starting a second consent flow; a later call asks again (e.g. offline at launch).
  Future<void> gatherAndInitialize() => _gathering ??= _gather().whenComplete(() => _gathering = null);

  Future<void> _gather() async {
    final info = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        if (!info.isCompleted) info.complete(true);
      },
      (_) {
        if (!info.isCompleted) info.complete(false); // offline etc.: fall back to previous consent state
      },
    );
    // Only Google's answer is time-boxed. The form waits for the user, however long they read it: ads start right
    // after their choice instead of on the next launch.
    if (await info.future.timeout(const Duration(seconds: 15), onTimeout: () => false)) {
      final form = Completer<void>();
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {
        if (!form.isCompleted) form.complete();
      });
      await form.future.timeout(const Duration(minutes: 5), onTimeout: () {});
    }
    await _refresh();
    if (!_gathered.isCompleted) _gathered.complete();
  }

  /// After a consent change: re-read it and start the SDK (with this build's test devices) if ads are now allowed.
  Future<void> _refresh() async {
    _canRequestAds = await ConsentInformation.instance.canRequestAds();
    if (_canRequestAds && !_initialized) {
      await AdConfig.resolveDevice(); // qa: this phone registers itself as a test device → real units in test mode
      // Before initialize (Google's order), so no request can leave a QA phone before it is a test device.
      final testIds = AdConfig.requestTestDeviceIds;
      if (testIds.isNotEmpty) await MobileAds.instance.updateRequestConfiguration(RequestConfiguration(testDeviceIds: testIds));
      await MobileAds.instance.initialize();
      _initialized = true;
    }
    _adsReady.value = canRequestAds;
  }

  /// Whether Settings shows "Ad privacy choices" (only where a privacy options form is required). Waits for the
  /// consent info of this launch first (Settings can be built before the flow starts): asked earlier, the status
  /// would still read "unknown". Pro users never run the flow: false after a while.
  Future<bool> privacyOptionsRequired() async {
    await _gathered.future.timeout(const Duration(seconds: 30), onTimeout: () {});
    return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
  }

  Future<void> showPrivacyOptions() async {
    final c = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) => c.complete());
    await c.future;
    await _refresh();
  }
}
