# PDF NOVA — AdMob account and configuration (2026-10-08)

Account: the owner's AdMob account (publisher `pub-3889070640803851`, status Open, payments via AdSense France).
Policy center: no issues. These ids are public (they ship inside the APK); no credentials are stored here.

| What | Id | Notes |
|---|---|---|
**Current (since 2026-10-22): hanoonlabs@gmail.com (Chrome `?authuser=2`), publisher `pub-5253905403745879`, individual.**

| What | Id | Notes |
|---|---|---|
| App (Android) | `ca-app-pub-5253905403745879~1499686366` | "PDF NOVA", created 2026-10-22 as "not on a store" → link the Play listing once live |
| Native slot Home / Files / Tools | `ca-app-pub-5253905403745879/4251726809` | `PDFNOVA_ANDROID_NATIVE_MAIN` |
| Rewarded — documents | `ca-app-pub-5253905403745879/8866381352` | `PDFNOVA_ANDROID_REWARDED_DOCUMENTS`, reward item `documents`, amount 3, SSV URL validated |
| Rewarded — AI | `ca-app-pub-5253905403745879/5048049137` | `PDFNOVA_ANDROID_REWARDED_AI`, reward item `ai_step`, amount 1, SSV URL validated |
| Interstitial | `ca-app-pub-5253905403745879/5487032836` | `PDFNOVA_ANDROID_INTERSTITIAL` (first ad after 15 s active use, safe transitions only) |
| Native compact panel (Settings) | `ca-app-pub-5253905403745879/8499086823` | `PDFNOVA_ANDROID_NATIVE_PANEL`, created 2026-10-24 so AdMob reports the panel apart from the slot |
| Interstitial before OCR | `ca-app-pub-5253905403745879/3522218621` | `PDFNOVA_ANDROID_INTERSTITIAL_OCR`, created 2026-10-24 (`beforeOcr`), reported apart from the transition interstitial |

Old (rejected, dead) mobilenweb ids: app `~9939072292`, native `/2735458983`, rewarded `/5750661254` + `/6189644950`,
interstitial `/3124497916` (all `ca-app-pub-3889070640803851`).

SSV callback (both rewarded units): `https://pdf-nova-api.paperly-api-worker.workers.dev/v1/admob/ssv` — contract in `SSV_PROTOCOL.md`.

> **2026-10-22: this account (mobilenweb, pub-3889070640803851, Organisation) was REJECTED; AdMob moved to
> hanoonlabs@gmail.com (pub-5253905403745879, individual — same publisher as the website AdSense). The ids above are
> dead; new app + unit ids will replace them once the app is on Play. See HANDOFF "What the owner must provide" §4.**

GDPR consent message (hanoonlabs, Privacy & messaging → European regulations): "PDF NOVA GDPR", **published
2026-10-22**, app PDF NOVA only (privacy URL https://pdf-nova.com/privacy set on the PDF NOVA app), languages en + fr de
es it (Arabic not offered), buttons Consent / Manage options / **Do not consent** (on for every country, CNIL).
The app's privacy-options entry point already exists (Settings → `ConsentService`). The Chrome on this PC gets 503 on
the editor's gstatic scripts when Kaspersky / the ad blocker filters it (blank page) — owner turned it off for AdMob.

## app-ads.txt
Line for the developer website's root (live since 2026-10-22): `google.com, pub-5253905403745879, DIRECT, f08c47fec0942fa0`
(was pub-3889070640803851).
It goes at `https://pdf-nova.com/app-ads.txt`: the owner will create the site pdf-nova.com (not live on 2026-10-08) and
enter it as "Website" in the Play listing. AdMob then crawls it.

## Owner steps (Google requires the account owner / a store listing)
1. Publish the app on Google Play (internal testing is enough to start), then AdMob → Apps → PDF NOVA → App settings →
   "Add" store info → link the Play listing. Until then serving stays limited ("review required").
2. AdMob → Privacy & messaging → GDPR (European regulations) → Create message → app PDF NOVA, privacy policy `https://pdf-nova.com/privacy` (once the site is live) → Publish. Without it the UMP consent form has nothing to show in the EEA/UK
   (this page loaded blank in the automation browser).
3. Create pdf-nova.com with /privacy, /terms and /app-ads.txt (the app already links /privacy and /terms); Google Play
   and the AdMob GDPR message need that public privacy policy URL.
