# Ads and free operations

## Model
- Reading, searching, bookmarking, read-aloud and on-device AI search are **always free**.
- Creating a new document (scan export, merge, compress, sign, redact, convert, …) is an **operation**.
- Fresh install: **3 free operations**. A completed rewarded ad: **+2**. Paperly Pro: unlimited, no ads.
- A credit is consumed **only after the output was saved successfully**. Failures, cancellations, "not smaller"
  compressions and declined consents never consume.

## Rewarded ad (the only way to earn operations)
Flow (`features/premium/reward_unlock_sheet.dart`, triggered by `ToolScaffold` when credits = 0):
1. Offer sheet explains the trade, with "View Premium" and "Cancel". The pending export and all edits stay open.
2. UMP consent is gathered if needed; if ads can't be requested, the user gets the "unavailable" state.
3. `AdMobProvider.showRewarded()` loads/shows a Google rewarded ad. Paperly never draws a fake ad, countdown or
   close button — the ad's UI is Google's.
4. Credits are granted **only** when the SDK fired `onUserEarnedReward`; each impression has its own UUID token and
   `CreditRepository.grantReward(token)` is idempotent (RewardGrants table), so duplicate callbacks can't double-grant.
5. Outcomes: *earned* → "+2 unlocked" → Continue runs the export; *closed early* → nothing granted, retry offered;
   *no fill / offline / consent* → honest "Ad unavailable", nothing granted.

Covered by `test/core/credit_repository_test.dart` and `test/widget/tool_monetization_test.dart`.

## Interstitial
`InterstitialPolicy.shouldShowInterstitial` (pure, unit-tested) with `MonetizationConfig` defaults:
- at most **one** initial interstitial, after the user's **first successful export**,
- only at the natural break: tapping **Done** on the success screen (the file is already saved),
- max 1 per session, ≥ 60 minutes apart, never for Pro, never during a flow, never on launch.

## Unit ids
- Debug builds: Google's official **test** ad units (`AppConfig`), test AdMob app id in the manifest.
- Release builds: ids come only from `--dart-define` / `-PadmobAppId`. If they're missing, ads are **disabled**
  rather than falling back to test ids. Never test with production ids — use test devices in AdMob instead.

## Consent
`ConsentService` wraps UMP: `gatherAndInitialize()` after the first frame (never blocks startup), the SDK initializes
only when `canRequestAds`, and Settings shows "Ad privacy choices" when the privacy-options form is required.
