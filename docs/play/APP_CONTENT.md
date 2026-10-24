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

## App setup: COMPLETE (2026-10-23)
| Item | Answer |
|---|---|
| App access | Some features restricted; login "PDF NOVA account (optional)" = `kamar.benarbia@finacorp.net` (e-mail + password account, verified; password typed by the owner, not stored here); "full access incl. premium" left **unticked** (no Pro on it) |
| Target audience | 18 and over only (outside Families). Play warns 18+ can add availability limits in some regions; widen to 13–17 later if students should get it |
| Data safety | Saved (answers below) |
| Store settings | Category Productivity; contact `support@pdf-nova.com`, website `https://pdf-nova.com` |
| Store listing AI label | Icon + both feature graphics labelled "created or edited with AI" (owner: logo made with an AI tool); screenshots not labelled |

Data safety answers (they match `docs/PRIVACY.md` "Play Data safety answers"):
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

## Testing (2026-10-23)
- Tester list "PDF NOVA testers" (account-wide, 9 Google accounts) on Internal testing and Closed testing - Alpha.
- Internal testing: release 1 (1.0.0) live; opt-in https://play.google.com/apps/internaltest/4701613575939440659
- Closed testing - Alpha: all 177 countries + rest of world, feedback support@pdf-nova.com, release 1 (1.0.0) promoted;
  sent for review with the listing and app content (Publishing overview → "Modifications en cours d'examen").
  Opt-in https://play.google.com/apps/testing/com.pdfnova.android (Android: Play Store link once approved).
- Play app-signing key: SHA-1 52:F5:E2:48:1C:6B:25:2C:42:1A:5D:FB:7B:31:67:60:6B:FF:2F:A7, SHA-256
  83:32:A9:7D:23:F5:8A:99:83:67:21:94:F5:94:F3:0D:53:97:80:6B:69:A5:0C:D6:32:E6:F9:60:6B:1F:F7:C3 (in Firebase).

## Release (owner)
- **Internal testing**: Test and release → Testing → Internal testing → Create release → upload
  `C:\claude\app-pdf-nova\dist\PDF-NOVA-1.0.0-prod.aab` (138 MB, too big for Claude's browser upload; built 2026-10-23
  from 80e3b33 with package `com.pdfnova.android`, version 1.0.0 (1)). Use Google-generated app signing key. Testers:
  an e-mail list with your own Gmail. Then copy the **app-signing key SHA-1 / SHA-256** (Test and release → App
  integrity) into Firebase → app `com.pdfnova.android` (Google sign-in fails in Play builds without it).
- **Closed testing**: at least 12 testers opted in for 14 days in a row, then apply for production.
- Done 2026-10-24: Worker secrets `PLAY_PACKAGE_NAME` + `PLAY_SERVICE_ACCOUNT_JSON`; merchant account; the three Pro
  products ACTIVE (`docs/BILLING.md`: base plans `monthly` / `yearly`, one-time purchase option `lifetime`); license
  testers = "PDF NOVA testers" list. Owner: payout bank account (Profil de paiement → Mode de paiement).
