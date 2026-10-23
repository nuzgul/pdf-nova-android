# Play Console — app setup state and App content answers (PDF NOVA)

Play Console account Hanoon LABS (hanoonlabs@gmail.com, Chrome `?authuser=2`), developer id 7787377970175235963.
App created 2026-10-23: **PDF NOVA: PDF Editor & Scanner**, package **`com.pdfnova.android`** (`com.pdfnova.app` was
already taken by another developer), app id 4972606279631308871, free, default language en-US.
Nothing below is sent to Google until "Send for review" in Publishing overview.

## Done (saved in Play Console, 2026-10-23)
| Item | Answer |
|---|---|
| Create app declarations | Developer Program Policies, Play App Signing terms, US export laws: accepted (owner OK) |
| Store listing en-US + fr-FR | Draft saved: text from `STORE_LISTING.md`, icon, feature graphic, 8 screenshots per language in order |
| Privacy policy | `https://pdf-nova.com/privacy` |
| Ads | Yes, contains ads |
| Advertising ID | Yes — Advertising or marketing, Analytics, Fraud prevention / security / compliance |
| Government apps | No |
| Financial features | None |
| Health apps | None |
| Content rating (IARC, terms accepted with owner OK) | Applied: ESRB Everyone, PEGI 3, USK 0, IARC 3+, Brazil 14+ (online / AI content); interactive element "In-app purchases". Answers: no violence / sex / language / drugs / age-restricted goods, no user-to-user sharing, no location sharing, online content **yes** (AI answers, web pages), digital purchases **yes**, no loot boxes, no cash rewards, not a browser, not news / education |
| Data safety | **Fully answered, saved as draft** (table below). Play only accepts it after Target audience is set |
| Firebase | Android app `com.pdfnova.android` added to project pdf-nova-24819 with the upload key SHA-1 / SHA-256; Google created its Android OAuth client; prod config `PDFNOVA_FIREBASE_APP_ID` = `1:736557463417:android:ee316b5f4acec16d3361a8` (old id backed up in `config/firebase_prod.pre-android-id.json`) |

## To finish (in this order; App access gates Target audience, which gates Data safety)
1. **App access ("Informations de connexion")** — Google: reviewers can't create accounts or buy, and the form counts
   any sign-in or payment as restricted. Owner (decided 2026-10-23): create a **demo account** in the app (profile icon
   → Sign in → Create account, e-mail + password, then verify the e-mail; use a mailbox you control, e.g. on
   pdf-nova.com). In Play answer **Yes, some features are restricted** and add one instruction:
   - Name: `PDF NOVA account (optional)`; username: the demo e-mail; password: typed by the owner.
   - Instructions: "Every PDF tool works without an account. To test account features (Vault Sync, Pro restore across
     devices), tap the profile icon (top right) → Sign in, and use these credentials. PDF NOVA Pro (no ads, unlimited
     operations, Ask PDF, AI Study) is a paid Google Play subscription; the free plan shows ads and uses operation
     credits that a short rewarded video refills."
2. **Target audience and content**: ages **18 and over** (a document tool; keeps it out of the Families programme and
   its ad rules). Not designed to appeal to children. If students should be targeted later, add 16–17 (13+ stays
   outside Families).
3. **Data safety**: open it → Next to the last step → **Save** (all answers are already in the draft).
4. **Store listing, step 2 "Avis"**: AI-generated content question — answer for the logo/icon (owner knows how it was
   made); the screenshots are real app screens, the text was written with Claude.

Data safety answers saved in the draft (they match `docs/PRIVACY.md` "Play Data safety answers"):
   - Collects or shares required user data: **Yes**. Encrypted in transit: **Yes**. Users can request deletion:
     **Yes** — in the app (Account → Security → Delete account) and `https://pdf-nova.com/delete-account`.
   - Account creation: optional, via Google / Microsoft / e-mail+password (Firebase Authentication); account deletion
     URL as above.
   | Data type | Collected | Shared | Optional | Purposes | Notes |
   |---|---|---|---|---|---|
   | Personal info → Email address | Yes | No | Yes | Account management, App functionality | only with the optional account (Firebase) |
   | Personal info → Name | Yes | No | Yes | Account management | display name from the sign-in provider, kept by Firebase |
   | Personal info → User IDs | Yes | No | Yes | Account management, App functionality | Firebase uid |
   | Financial info → Purchase history | Yes | No | Yes | App functionality | Play purchase token stored with the account to restore Pro |
   | Files and docs | Yes, **processed ephemerally** | No | Yes | App functionality | only when the user starts AI or cloud conversion; Vault Sync copies are end-to-end encrypted |
   | Location → Approximate location | Yes | Yes | No | Advertising or marketing, Analytics, Fraud prevention | Google Mobile Ads SDK (IP address) |
   | App activity → App interactions | Yes | Yes | No | Advertising or marketing, Analytics, Fraud prevention | Google Mobile Ads SDK |
   | App info and performance → Diagnostics | Yes | Yes | No | Analytics, Fraud prevention | Google Mobile Ads SDK |
   | Device or other IDs | Yes | Yes | No | Advertising or marketing, Analytics, Fraud prevention | advertising ID, app set ID (Google Mobile Ads SDK) |
   Source for the ads rows: Google's [Mobile Ads SDK Play data disclosure](https://developers.google.com/admob/android/privacy/play-data-disclosure).
   Not collected: precise location, contacts, photos (scans stay on the device), messages, audio, health, web history.
   `docs/PRIVACY.md` says "App interactions — no": that was about PDF NOVA's own code; the ads SDK does collect them,
   so declare them here and update the privacy page wording if Google flags a mismatch.

## Release (owner)
- **Internal testing**: Test and release → Testing → Internal testing → Create release → upload
  `C:\claude\app-pdf-nova\dist\PDF-NOVA-1.0.0-prod.aab` (138 MB, too big for Claude's browser upload; built 2026-10-23
  from 80e3b33 with package `com.pdfnova.android`, version 1.0.0 (1)). Use Google-generated app signing key. Testers:
  an e-mail list with your own Gmail. Then copy the **app-signing key SHA-1 / SHA-256** (Test and release → App
  integrity) into Firebase → app `com.pdfnova.android` (Google sign-in fails in Play builds without it).
- **Closed testing**: at least 12 testers opted in for 14 days in a row, then apply for production.
- Later: Worker secret `PLAY_PACKAGE_NAME=com.pdfnova.android` (with `PLAY_SERVICE_ACCOUNT_JSON`) and the three Pro
  products (`docs/BILLING.md`) once the first AAB is uploaded.
