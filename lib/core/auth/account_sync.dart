import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../providers.dart';
import 'account_api.dart';
import 'auth_service.dart';

/// What the PDF NOVA backend says about the signed-in account. null: signed out, or no backend in this build.
/// An error means the server could not be reached (the account itself keeps working on this device).
///
/// On sign-in (and whenever local Pro changes) this device's Play purchase is linked to the account first, so
/// the Worker can verify it with Google Play; then /v1/account/me reports the server-verified entitlement.
class AccountSync extends AsyncNotifier<AccountRemote?> {
  @override
  Future<AccountRemote?> build() async {
    final uid = ref.watch(authServiceProvider.select((s) => s is AuthSignedIn ? s.user.uid : null));
    final api = ref.watch(accountApiProvider);
    if (uid == null || !api.configured) return null;
    // Only a change of plan re-links (each Play check rewrites the cached row with a new time).
    final (localPro, productId) = ref.watch(entitlementProvider.select((e) => (e.value?.isPremium ?? false, e.value?.productId)));
    if (localPro && productId != 'debug') {
      try {
        await _linkLocalPurchase(api, productId);
      } catch (e) {
        debugPrint('[account] purchase link failed: ${e is AccountApiException ? e.code : e.runtimeType}');
      }
    }
    return api.me();
  }

  Future<void> _linkLocalPurchase(AccountApi api, String? productId) async {
    if (productId == null || defaultTargetPlatform != TargetPlatform.android || !await InAppPurchase.instance.isAvailable()) return;
    final r = await InAppPurchase.instance.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases();
    for (final p in r.pastPurchases) {
      if (p.productID == productId) {
        await api.linkPurchase(productId: productId, purchaseToken: p.verificationData.serverVerificationData);
        return;
      }
    }
  }
}

final accountSyncProvider = AsyncNotifierProvider<AccountSync, AccountRemote?>(AccountSync.new);

/// Pro granted by the account (a Play purchase made on another device that the Worker verified with Google Play).
/// An extra source for [isPremiumProvider], true only on a positive server answer: never a fallback, never cached.
final accountProProvider = Provider<bool>((ref) => ref.watch(accountSyncProvider).value?.serverPro ?? false);

/// What lets the backend check Pro itself for its Pro-only AI tasks (Ask PDF, AI Study): this device's Google Play
/// purchase (verified there with the Play Developer API), else the signed-in account's ID token (its Play-verified
/// entitlement). Empty for Free users and for the QA flavor without a purchase: the server never takes the app's word.
Future<Map<String, String>> proProofHeaders(Ref ref) async {
  if (!ref.read(isPremiumProvider)) return const {};
  final play = ref.read(entitlementServiceProvider).proofHeaders;
  if (play.isNotEmpty) return play;
  if (!ref.read(accountProProvider)) return const {};
  final token = await ref.read(authServiceProvider.notifier).idToken();
  return token == null ? const {} : {'authorization': 'Bearer $token'};
}

/// Headers for /v1/ai: Pro's proof, else (Free) the identity the rewarded ads were claimed under, so the server can
/// find this user's AI unlock (audit 2026-11-18: Free calls carried no identity).
Future<Map<String, String>> aiAuthHeaders(Ref ref) async {
  if (ref.read(isPremiumProvider)) return proProofHeaders(ref);
  return ref.read(rewardsApiProvider).identityHeaders();
}
