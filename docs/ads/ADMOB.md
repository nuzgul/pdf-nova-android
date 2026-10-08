# PDF NOVA — AdMob account and configuration (2026-10-08)

Account: the owner's AdMob account (publisher `pub-3889070640803851`, status Open, payments via AdSense France).
Policy center: no issues. These ids are public (they ship inside the APK); no credentials are stored here.

| What | Id | Notes |
|---|---|---|
| App (Android) | `ca-app-pub-3889070640803851~9939072292` | "PDF NOVA", created 2026-10-08, not linked to a store yet → **review required** |
| Native slot Home / Files / Tools | `ca-app-pub-3889070640803851/2735458983` | `PDFNOVA_ANDROID_NATIVE_MAIN` |
| Rewarded — documents | `ca-app-pub-3889070640803851/5750661254` | `PDFNOVA_ANDROID_REWARDED_DOCUMENTS`, reward item `documents`, amount 3 |
| Rewarded — AI | `ca-app-pub-3889070640803851/6189644950` | `PDFNOVA_ANDROID_REWARDED_AI`, reward item `ai_step`, amount 1 |
| Interstitial | `ca-app-pub-3889070640803851/3124497916` | `PDFNOVA_ANDROID_INTERSTITIAL` (first ad after 15 s active use, safe transitions only) |

SSV callback (both rewarded units): `https://pdf-nova-api.paperly-api-worker.workers.dev/v1/admob/ssv` — contract in `SSV_PROTOCOL.md`.

## app-ads.txt
Line for the developer website's root: `google.com, pub-3889070640803851, DIRECT, f08c47fec0942fa0`
It must sit at the root of the domain entered as "Website" in the Play listing. `pdfnova.app` does not resolve; the live
PDF NOVA site is `https://mwt-services.fr/pdf-nova` → file at `https://mwt-services.fr/app-ads.txt` (VPS docroot
`/var/www/html/app-ads.txt`; the owner approves every VPS command). Only useful once the Play listing names that website.

## Owner steps (Google requires the account owner / a store listing)
1. Publish the app on Google Play (internal testing is enough to start), then AdMob → Apps → PDF NOVA → App settings →
   "Add" store info → link the Play listing. Until then serving stays limited ("review required").
2. AdMob → Privacy & messaging → GDPR (European regulations) → Create message → app PDF NOVA, privacy policy
   `https://mwt-services.fr/pdf-nova/privacy` → Publish. Without it the UMP consent form has nothing to show in the EEA/UK
   (this page loaded blank in the automation browser).
3. Play Console developer website = `https://mwt-services.fr` and approve uploading app-ads.txt (above).
