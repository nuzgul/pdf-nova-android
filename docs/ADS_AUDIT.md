# Ads audit (2026-09-25)

Report: "I used PDF NOVA for a long time and exported at least four documents; no advertisement appeared."

## What the code did (before the fix pass)

| Area | Implementation | Finding |
|---|---|---|
| AdMob initialization | `ConsentService.gatherAndInitialize()` → UMP consent → `MobileAds.instance.initialize()`; called from `PdfNovaApp` after the first frame **only if onboarding was already finished at launch** (`lib/app/app.dart`). | **Root cause 3.** The first session (the one where the user finishes onboarding) never gathered consent nor initialized the SDK, so every ad request in that session was skipped (`canRequestAds() == false`). |
| Test ad IDs | `AppConfig`: debug → Google test units; release → only `--dart-define` ids, otherwise ads **disabled**. The phone test build was given the official test units. | OK. |
| Consent | UMP request on startup (see above); rewarded sheet re-gathers if needed. | OK once it runs. |
| Interstitial policy | `shouldShowInterstitial`: `maximumInterstitialsPerSession = 1`, `minimumExportsBetweenInterstitials = 1 000 000`, `initialInterstitialEnabled = true`. | **Root cause 1.** By design (old spec) the app showed **one interstitial per install, ever**, after the first export. |
| Where the interstitial ran | `ToolScaffold._finish()` → only when the user tapped the **Done** button on the success screen. | **Root cause 2.** Leaving the success screen with the back gesture/arrow, *Open*, *Share* or *Save to device* never attempted an ad. |
| Loading / caching | Interstitial loaded on demand at *Done*, 10 s timeout, no preload, no retry. | **Root cause 4.** A slow or failed load was silently dropped. |
| Callbacks | Rewarded: SDK `onUserEarnedReward` → idempotent token grant (correct). Interstitial: dismissed/failed callbacks handled. | OK. |
| Counter persistence | `CreditState` (Drift): `lifetimeExports`, `exportsSinceInterstitial`, `hasSeenInitialInterstitial`, `lastInterstitialAt`. | Persisted correctly, but only feeds the one-ad policy. |
| Premium state | `isPremiumProvider` checked in policy and gate. | OK. |
| Feature flags | `FeatureFlags.enableInterstitialAds = true`, `enableRewardedAds = true`. Not consulted by the policy. | Minor: flags were decorative. |
| Rewarded / credits | 3 free operations; at 0 the export gate shows "You've used your free operations" with *Watch ad*. The ad itself only plays after tapping *Watch ad*. | Working, but it only triggers on the 4th credit-consuming export and requires the tap. |
| Debug logging | None. | **Root cause 5.** Failures (consent not gathered, no fill, timeout) were invisible. |
| Emulator/device | Test units serve test ads on any device; no test-device registration needed. | Not a factor. |

## Root cause summary
No interstitial could appear more than once per install (policy), and even that one was lost whenever the user
left the success screen any way other than *Done*, or exported during the session in which they finished
onboarding (SDK never initialized that session). With no logs, none of this was visible.

## Fix (implemented 2026-09-25; rules in docs/ADS.md, status in history/AUDIT_FIXES_until_2026-10-05.md #38–45)
- `MonetizationCoordinator` owns every ad decision (premium, config flags, consent, cooldowns).
- SDK initialization runs whenever onboarding completes **or** at launch, then interstitials are **preloaded**.
- New schedule: 30-second session rule (shown only at a safe transition) + document-count rule 3, 5, 7, 9…
- Ads are attempted at safe transitions (success screen closed by any route, returning to a tab), never mid-task.
- Rewarded → interstitial cooldown.
- Debug-only structured logs (`[ads] …`).

Implementation notes: SDK init now also runs when onboarding completes in the same session (root cause 3);
interstitials and rewarded ads are preloaded after init and after each show (root cause 4); transitions show only
a preloaded ad; `[ads]` debug logs explain every decision (root cause 5); the old one-per-install policy and the
Done-only trigger are gone (root causes 1–2).
