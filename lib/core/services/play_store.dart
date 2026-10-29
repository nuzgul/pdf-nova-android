import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:in_app_review/in_app_review.dart';
import 'package:in_app_update/in_app_update.dart';

import '../ads/monetization_coordinator.dart';

/// Saved documents after which Google Play's review sheet is requested: a moment that just worked.
const reviewMilestones = {3, 12, 40};

/// Google Play's in-app review sheet after the [reviewMilestones]-th saved document. Ads are held while it is open (a
/// due interstitial shows at the next safe transition): skipping the sheet whenever one was due meant a Free user was
/// never asked (the 3rd save always makes one due). Play decides whether the sheet really appears (a few times a year).
Future<void> maybeAskForReview(MonetizationCoordinator ads, int lifetimeExports) async {
  if (!reviewMilestones.contains(lifetimeExports)) return;
  try {
    await ads.withAdsHeld(() async {
      if (await InAppReview.instance.isAvailable()) await InAppReview.instance.requestReview();
    });
  } catch (_) {
    // no Play Store on the device: nothing to ask
  }
}

/// Google Play in-app updates (prod flavor only: QA builds are not installed from Play). An update uploaded with
/// in-app update priority ≥ 4 (a critical fix) is installed at once with Play's full-screen flow; any other is
/// downloaded in the background and [onDownloaded] offers the restart.
Future<void> checkForPlayUpdate({required void Function(Future<void> Function() install) onDownloaded}) async {
  if (appFlavor != 'prod' || kDebugMode) return;
  try {
    final info = await InAppUpdate.checkForUpdate();
    if (info.installStatus == InstallStatus.downloaded) return onDownloaded(InAppUpdate.completeFlexibleUpdate); // restart was not taken last time
    if (info.updateAvailability != UpdateAvailability.updateAvailable) return;
    if (info.updatePriority >= 4 && info.immediateUpdateAllowed) {
      await InAppUpdate.performImmediateUpdate();
    } else if (info.flexibleUpdateAllowed && await InAppUpdate.startFlexibleUpdate() == AppUpdateResult.success) {
      onDownloaded(InAppUpdate.completeFlexibleUpdate);
    }
  } catch (_) {
    // Play not reachable or this install did not come from Play
  }
}
