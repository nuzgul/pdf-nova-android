# Ads and free operations

One class decides every interstitial: `MonetizationCoordinator` (`lib/core/ads/monetization_coordinator.dart`).
Rules and numbers come from `MonetizationConfig` (`lib/core/config/app_config.dart`).

## Interstitials

**Two rules make an interstitial due. Being due never shows an ad by itself; it's shown at the next safe
transition.**

1. **Session rule.** After **15 seconds of active use** in a session, one interstitial becomes due. At most
   one per session. Time in the background or with the screen locked doesn't count.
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
- switching between the four main tabs (not while the keyboard is up: the user is typing).

Never during processing, never before the result is saved, never inside the camera, an editor or a sheet. No
interstitial at all in the user's first session (onboarding shown at this launch, audit 2026-11-05); panel and
rewarded ads are unaffected.

**Before an OCR (owner 2026-10-15; gap + first session added 2026-11-05 on the owner's OK):** an OCR the user starts
first shows an interstitial, outside the two rules above (`MonetizationCoordinator.beforeOcr`), but not within the 30 s
gap after another interstitial (no back-to-back ads on repeated OCRs): Edit Text → "Make text editable with OCR" / re-run
OCR (`runOcrEdit`), the OCR and Searchable PDF tools (run and "Test page"), scan export with OCR on (just before
recognition), and the receipt reader when the PDF has no text layer. Skipped for Premium, `interstitialEnabled`
false, the first session, an ad already on screen, or within 90 s of a rewarded ad; only a preloaded ad is shown, so OCR never waits
on the network. It counts as the session's interstitial and satisfies a count ad already due; the action it belongs to
counts as having had its ad (no count ad for that save), so the tool's "Done" transition shows no second one.
Background OCR fallbacks (read aloud, conversions, text extraction) show no ad.

**Never shown:**
- to Premium users (and anything due is dropped when Premium starts mid-session);
- when `interstitialEnabled` is false;
- while another ad is on screen;
- within **90 s after a rewarded ad**;
- within **30 s of another interstitial**.

In these cases (except Premium) the due ad **waits** for a later transition instead of being lost. Any
interstitial also satisfies the session rule for that session.

**Loading:** the SDK starts right after onboarding (first run) or after the first frame (later runs), following
UMP consent. The interstitial is then preloaded; a rewarded ad is preloaded only when the user approaches a gated
action (the last free operation was just used, or the AI gate opened). A transition only shows an ad that is
already loaded; if none is ready, nothing is shown, the ad stays due, and a new preload starts.

## Free operations and rewarded ads

- A fresh install has **3 free operations**. One is used only **after** a modification succeeds. Failures,
  cancellations, "not smaller" compressions and declined consents cost nothing. Reading, searching, bookmarking,
  read-aloud and on-device AI are always free.
- With 0 left, starting a tool opens the offer sheet (`reward_unlock_sheet.dart`): watch an ad, view Premium, or
  cancel. The pending export and all edits stay open throughout. UMP consent is gathered first if needed.
- The allowance is **reset to 3** only after the **server verified** the ad (AdMob server-side verification,
  contract `docs/ads/SSV_PROTOCOL.md`, code `lib/core/ads/rewards.dart`): `RewardsApi.intent(kind)` → the kind's
  rewarded unit with `ServerSideVerificationOptions(userId, customData: nonce)` → on close, `claim(nonce)` every
  1.5 s for up to 30 s → grant only on `granted` (`CreditRepository.grantReward(nonce)`, idempotent, persisted).
  Auth: the Firebase ID token when signed in, else a Worker guest token kept in secure storage. The outcomes:
  - verified → "3 document operations unlocked", then Continue runs the export;
  - closed early → nothing granted, retry offered;
  - no ad to show (no fill, load / show error, no consent, no unit) → **free pass** (owner, 2026-10-24): granted as if
    the ad was watched (documents: allowance reset to 3; AI: unlocked), so AdMob gaps never block a user; ads the
    device itself blocks (load error 2 = network: an ad blocker) get 3 document passes + 1 AI pass a rolling day,
    then the Pro offer (audit 2026-10-24, ADS-3); another ad already on screen is no pass;
  - offline / server unreachable → "Internet connection is required to unlock this operation.", nothing granted;
  - rejected or already claimed → nothing granted; still pending after 30 s → "Check again" re-polls the same ad.
  - Dev builds (debug / profile, Google sample units, no SSV possible) grant on the SDK callback instead.
- **AI (Free):** every AI action except Ask PDF and AI Study (Pro-only) needs two rewarded ads of the AI unit
  ("Ad 1 of 2", "Ad 2 of 2"), each verified the same way; the server says when the unlock exists ("AI access
  unlocked"). Independent of document operations.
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
- Loaded through `AdProvider.loadSlotAd` like the slot (same native unit, consent and Pro rules).

## Ad ids, environments, consent

- **Every id lives in `AdConfig`** (`lib/core/config/app_config.dart`, block marked `ADMOB_REAL_IDS`; the app id is
  `realAdmobAppId` in `android/app/build.gradle.kts`, same marker, `-PadmobAppId=…` still overrides it). Account
  pub-5253905403745879 (hanoonlabs): native slot `…/4251726809`, rewarded documents `…/8866381352` (item `documents` ×3),
  rewarded AI `…/5048049137` (item `ai_step` ×1), interstitial `…/5487032836`. A `--dart-define` overrides each one.
- Environments: **dev** = debug / profile build → Google's sample units (the only place a reward may be granted on the client
  callback). **qa** = qa flavor release → the real units, always in AdMob test mode: an emulator gets test ads by
  itself, and every QA phone registers its own test id (the SDK's MD5 of ANDROID_ID, read natively) plus any
  `--dart-define=PDFNOVA_ADMOB_TEST_DEVICES=ID1,ID2` as `RequestConfiguration.testDeviceIds` (since 2026-10-09); only a
  phone whose id cannot be read gets the sample units. **production** = prod flavor
  release → real units only; a sample id is dropped even if passed by mistake (`test/core/rewards_flow_test.dart`).
- The qa flavor is Pro by default (no ads at all). `--dart-define=PDFNOVA_QA_FREE=true` builds a Free-plan QA app to
  test ads, rewards and credits.
- Google UMP runs before any ad request; ads are requested only when `canRequestAds` is true, and non-personalised
  ads follow the user's choice (the SDK reads UMP's consent string). Settings → "Ad privacy choices" opens the
  privacy options form, shown only when UMP says it is required (checked after this launch's consent update).
- Ad requests carry no keywords or content URLs: document content never reaches ad networks.
- Pro: `AdMobProvider` makes no request of any kind (interstitial, rewarded, native), whoever asks.
- Developer diagnostics never print raw ad ids, only whether each is set (plain, non-selectable text).
- `[ads] …` logs and the ad analytics events (`ad_request`, `ad_loaded`, `ad_failed`, `ad_impression`,
  `reward_started`, `reward_client_completed`, `reward_ssv_verified`, `reward_rejected`, `document_credit_used`,
  `ai_reward_progress`: names only) are printed in debug builds only; no analytics SDK is bundled.

## Tests

- `test/core/monetization_coordinator_test.dart`: 3/5/7 cadence, session rule and once per session,
  background time excluded, premium/disabled config, rewarded cooldown (the due ad waits), minimum gap,
  nothing loaded → nothing shown + preload.
- `test/core/monetization_coordinator_test.dart` (panel group): due after 3 min of use and 3 min after each one,
  background excluded, waits through critical moments, not right after a full-screen ad, never for Premium.
- `test/core/credit_repository_test.dart`: 3 on install, consume after success only, idempotent reward grants.
- `test/widget/tool_monetization_test.dart`: through the real tool flow:
  - credits consumed only after success;
  - a reward resets the allowance to 3 (dev: SDK callback), closed early grants nothing, no fill is a free pass;
  - qa/production offline: "Internet connection is required…", no ad, nothing granted;
  - the 3rd export's interstitial appears only after the document is saved and the user taps Done;
  - failed runs don't count;
  - Premium sees no ads.
- `test/core/rewards_flow_test.dart`: production never returns a sample id (dev = sample, qa = real only on a test
  device); guest / Firebase auth; SSV options set; reset to 3 only after "granted" and persisted across a restart;
  AI Ad 1 of 2 → 2 of 2 → unlock (credits untouched); offline; rejected; duplicate claim; no ad to show = free pass
  (offline still grants nothing); closed early; 30 s "verifying" then re-poll of the same ad; dev client grant; Pro makes no ad
  request; first interstitial after 15 s of active use (lock time excluded), only at a safe transition.
- `test/widget/ai_ad_gate_test.dart`: Ad 1 of 2 / 2 of 2, closed early sends nothing, no fill unlocks, Pro-only tools.
