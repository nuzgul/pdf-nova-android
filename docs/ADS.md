# Ads and free operations

One class decides every interstitial: `MonetizationCoordinator` (`lib/core/ads/monetization_coordinator.dart`).
Rules and numbers come from `MonetizationConfig` (`lib/core/config/app_config.dart`).

## Interstitials

**Two rules make an interstitial due. Being due never shows an ad by itself; it's shown at the next safe
transition.**

1. **Session rule.** After **30 seconds of foreground time** in a session, one interstitial becomes due. At most
   one per session. Time spent in the background doesn't count.
2. **Count rule.** After the **3rd, 5th, 7th, 9th…** successful modification
   (`count >= 3 && (count - 3) % 2 == 0`, lifetime count), one interstitial becomes due.

**What counts as a modification:** a tool finished, its output document was written to the library, and the
database committed it (`ToolScaffold` → `recordSuccessfulExport` → `onModificationCommitted`). That covers
merge, split, extract pages, organize, crop, compress, flatten, repair, protect/unlock, metadata, redact,
watermark/page numbers/header-footer/stamps, sign, fill forms, edit/annotate, OCR/searchable PDF, conversions
(image/text/web/Office ↔ PDF, PDF → images/text), scan export, compare/tables exports, and receipt export.
**Not counted:** failed runs, cancelled runs, previews, reading, searching, sharing, "save a copy", AI answers.

**Safe transitions:**
- leaving a finished tool's success screen ("Done" or Back);
- switching between the four main tabs.

Never during processing, never before the result is saved, never inside the camera, an editor or a sheet.

**Never shown:**
- to Premium users (and anything due is dropped when Premium starts mid-session);
- when `interstitialEnabled` is false;
- while another ad is on screen;
- within **90 s after a rewarded ad**;
- within **30 s of another interstitial**.

In these cases (except Premium) the due ad **waits** for a later transition instead of being lost. Any
interstitial also satisfies the session rule for that session.

**Loading:** the SDK starts right after onboarding (first run) or after the first frame (later runs), following
UMP consent. Interstitial and rewarded ads are then preloaded. A transition only shows an ad that is already
loaded; if none is ready, nothing is shown, the ad stays due, and a new preload starts.

## Free operations and rewarded ads

- A fresh install has **3 free operations**. One is used only **after** a modification succeeds. Failures,
  cancellations, "not smaller" compressions and declined consents cost nothing. Reading, searching, bookmarking,
  read-aloud and on-device AI are always free.
- With 0 left, starting a tool opens the offer sheet (`reward_unlock_sheet.dart`): watch an ad, view Premium, or
  cancel. The pending export and all edits stay open throughout. UMP consent is gathered first if needed.
- **+2 operations** are granted only from the SDK's `onUserEarnedReward` callback, once per impression (UUID
  token; `CreditRepository.grantReward` is idempotent, so duplicate callbacks can't double-grant). The outcomes:
  - earned → "+2 unlocked", then Continue runs the export;
  - closed early → nothing granted, retry offered;
  - no fill, offline or no consent → an honest "Ad unavailable" and nothing granted.
- PDF NOVA never draws a fake ad, countdown or close button. The ad UI is Google's.
- After a rewarded ad is shown, interstitials pause for 90 s.
- Premium: no ads, no counter.

## Reserved ad slot (Free plan, round 8 #64)

An **AdMob native ad** (Google's small template, its own "Ad" label and AdChoices) in a reserved area at the
bottom of **Home, Files and Tools**, docked just above the tab bar, never over it (`lib/features/ads/ad_slot.dart`,
built by the shell). While it shows, the page ends above it: content never scrolls under the ad.

- One ad, loaded through `AdProvider.loadSlotAd` (same native unit and consent rule as the panel below) and kept for
  the session; it is folded away (not destroyed) on Settings. A theme change loads one in the new colours.
- No ad (no fill, offline, consent, no unit id) = no slot and no space, never an empty box; it retries when the
  user comes back to a slot tab, at most once a minute.
- **Premium:** never built, never requested, no space reserved.
- Phones only (the bottom-tab layout); the ≥840 dp rail layout has no slot, like the panel.
- Test: `test/widget/ad_slot_test.dart` (slot above the tab bar on the three tabs, last row above the ad, Settings
  and no-fill reserve nothing, Pro never requests).

## Compact panel ad (Free plan)

A small, dismissible **AdMob native ad** (Google's small native template: its own "Ad" label, AdChoices icon and
call-to-action) in a card docked above the tab bar (`lib/features/ads/compact_ad_panel.dart`). It is not an
interstitial and never covers the app: while it shows, the page ends above it instead of scrolling under it.

- **Timing:** one becomes due after **3 minutes of foreground use** since the last one (background time doesn't
  count), `MonetizationConfig.panelAdEvery`. It is shown only at a **calm moment**: on Settings (Home, Files and
  Tools have the reserved slot instead, never two ads) with nothing on top, the app in front, and no touch for 2 s. So never during the scanner,
  signing, the editor, a save/export, a sheet or dialog, the file picker (the app is in the background then) or a
  purchase (the Premium screen and Play's sheet are above the tabs). A panel that becomes due during any of those
  waits for the next calm moment. Also never within 60 s of an interstitial or rewarded ad.
- **Close:** a Close button outside the ad view removes it immediately (and frees the ad). Opening a tool while it
  shows removes it too: it is never left under another screen.
- **Premium:** never loaded, never shown; becoming Pro closes an open panel.
- Only loaded when consent allows ad requests and a native unit id is configured:
  `PDFNOVA_ADMOB_NATIVE_ID` in release (none → no panel; Google's test native unit in debug builds).

## Consent, privacy, test ads

- Google UMP runs before any ad request; ads are requested only when `canRequestAds` is true. The privacy
  options form is reachable from Settings when required.
- Ad requests carry no keywords or content URLs: document content never reaches ad networks.
- Debug builds use Google's official **test ad units**. Never test with production ids; register test devices in
  AdMob instead. Release builds serve ads only when
  `PDFNOVA_ADMOB_REWARDED_ID` / `PDFNOVA_ADMOB_INTERSTITIAL_ID` / `PDFNOVA_ADMOB_NATIVE_ID` are provided, and otherwise show none. They never
  serve test ads. The AdMob app id comes from the Gradle property `admobAppId`.
- `[ads] …` logs (decision, reason, load/show results) are printed in debug builds only.

## Tests

- `test/core/monetization_coordinator_test.dart`: 3/5/7 cadence, 30 s session rule and once per session,
  background time excluded, premium/disabled config, rewarded cooldown (the due ad waits), minimum gap,
  nothing loaded → nothing shown + preload.
- `test/core/monetization_coordinator_test.dart` (panel group): due after 3 min of use and 3 min after each one,
  background excluded, waits through critical moments, not right after a full-screen ad, never for Premium.
- `test/core/credit_repository_test.dart`: 3 on install, consume after success only, idempotent reward grants.
- `test/widget/tool_monetization_test.dart`: through the real tool flow:
  - credits consumed only after success;
  - reward grants +2 via the callback, closed early grants nothing, no fill is handled honestly;
  - the 3rd export's interstitial appears only after the document is saved and the user taps Done;
  - failed runs don't count;
  - Premium sees no ads.
