# Google Play readiness (audit of 2026-09-26)

## 1. Why the manually installed APK was blocked

Evidence, from `apksigner verify --print-certs` on the APK that was installed (`dist/PDF NOVA-1.0.0-cloud-arm64.apk`,
built before this audit):

```
Signer #1 certificate DN: C=US, O=Android, CN=Android Debug
```

The build was a **release** build (not debuggable, minified), but it was **signed with the Android debug key**:
`android/key.properties` did not exist, and the Gradle script silently fell back to debug signing.

Two things combine in the dialog "Play Protect n'a jamais vu d'appli de ce développeur auparavant":

1. **Unknown developer.** The APK was sideloaded (from Google Drive), not installed from Play. Play Protect checks
   the signing certificate against apps it knows. A certificate it has never seen gets this warning, whatever the
   app does. Every brand-new app shows it when sideloaded, until it is distributed through Play.
2. **The debug certificate makes it worse.** `CN=Android Debug` is the throwaway key every Android SDK generates. It
   says nothing about who built the app, and any other debug-signed APK can claim to be an update of it. Play
   Protect treats debug-signed apps as higher risk, which is why the dialog *blocked* the app instead of only
   warning about it.

Nothing in the app's code, permissions or behaviour caused the block; Play Protect didn't report malware.

### Does it affect Play submission?
- An APK/AAB signed with the debug key is **rejected by Play Console** at upload. That's fixed: builds are now signed
  with a real upload key, and a release build without it fails (see §2).
- Apps installed **from Google Play** (including internal / closed testing) don't show the "unknown developer"
  dialog: Play knows the developer and the app.
- A properly signed APK that is still **sideloaded** can show the "never seen this developer" warning until it
  is known. To test without it, install from a Play testing track. To have a sideload build checked, submit it to
  Play Protect for analysis (Play Console → app → *Test and release* → *App integrity*, or the Play Protect appeals
  form).
- Google has announced **developer verification for sideloaded apps** (certified devices, starting September 2026
  in Brazil, Indonesia, Singapore and Thailand, then more countries). A verified Play Console account covers it.

## 2. What changed

| Area | Before | Now |
|---|---|---|
| Release signing | silent fallback to the debug key | upload key required: `android/key.properties` → `C:/Users/NazGouL/.paperly/keys/pdfnova-upload-2026.jks` (RSA 4096, alias `upload`, PKCS12). A release build without it **stops** with a message; `PDFNOVA_DEBUG_SIGNED_RELEASE=1` allows a local debug-signed test build only |
| targetSdk | `flutter.targetSdkVersion` (36 today, could drift) | **36** fixed (Android 16, required for Play submissions from 31 Aug 2026); compileSdk 37; minSdk 24 |
| ABIs | phone APK also carried x86_64 copies of ML Kit / Tesseract / Leptonica (20.6 MB) | an APK carries only the ABIs it's built for; the AAB carries arm64-v8a + x86_64 and Play delivers one per device |
| Dart symbols | inside `libapp.so` | `--split-debug-info=build/symbols` (upload the symbols to Play for crash stack traces; `build/symbols` is git-ignored) |
| `FOREGROUND_SERVICE` | merged in by WorkManager (ads SDK) | removed (`tools:node="remove"`); PDF NOVA runs no foreground service, so Play's foreground-service declaration isn't needed |
| "Open with PDF NOVA" | accepted `content://` and `file://` | `content://` only: a `file://` path from another app could point into PDF NOVA's private storage |
| `.gitignore` | keystores, key.properties | also `.env*`, wrangler `.dev.vars`, `*.pem`, `*.p12`, `*.pfx`, `*service-account*.json`, `*-credentials.json` |

**Back up now:** `C:\Users\NazGouL\.paperly\keys\pdfnova-upload-2026.jks` and `android\key.properties` (it holds the
password). Put both in a password manager or an offline copy. They are outside the project and outside git on
purpose (the F: drive dropped out once). If this upload key is ever lost, Play App Signing lets Google reset it
(support request); nothing already published is affected. Prefer your own key? Replace the two files before the
first upload; after that, keep using the same one.

## 3. Permissions

Declared in the final (merged) release manifest:

| Permission | Why PDF NOVA needs it |
|---|---|
| `INTERNET`, `ACCESS_NETWORK_STATE` | opt-in AI, cloud conversion, ads, billing; core PDF tools work offline |
| `CAMERA` | document scanner (asked when the scanner opens; `uses-feature camera required=false`) |
| `USE_BIOMETRIC` | optional Biometric app lock (Settings → Privacy & Security); the system prompt does the check, PDF NOVA stores no biometric data (normal permission, no dialog) |
| `com.android.vending.BILLING` | PDF NOVA Pro purchases |
| `com.google.android.gms.permission.AD_ID` | AdMob (declare "uses advertising ID: yes, for advertising" in Play Console) |
| `ACCESS_ADSERVICES_AD_ID`, `_ATTRIBUTION`, `_TOPICS` | Privacy Sandbox APIs of the AdMob SDK (normal permissions) |
| `WAKE_LOCK` | WorkManager, used by the ads SDK |
| `…DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | signature permission AndroidX adds for its own receivers |

Removed / never requested: `FOREGROUND_SERVICE` (removed now); `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`,
`RECORD_AUDIO` (stripped earlier); no `MANAGE_EXTERNAL_STORAGE`, no `READ_MEDIA_*`, no location, contacts or
phone permissions. Files come in through the system picker and go out through MediaStore/SAF (docs/STORAGE.md).

## 4. Security audit

| Check | Result |
|---|---|
| Debuggable | release APK/AAB not debuggable (checked with `aapt2 dump badging`) |
| Signing | APK Signature Scheme v2 with the upload key; AAB signed with the upload key; Play re-signs with the app signing key |
| Exported components | `MainActivity` (launcher, "Open with" PDFs, "Share to" PDFs). Everything else from libraries is `exported=false` or protected by system permissions (`BIND_JOB_SERVICE`, `DUMP`) |
| Incoming files | copied from `content://` into app cache; no path from the intent is trusted |
| Cleartext HTTP | `usesCleartextTraffic=false`; all endpoints are HTTPS |
| Backup | `allowBackup=false`, data extraction rules exclude app data |
| WebView (Web → PDF) | JavaScript on (pages need it), **no** JS bridge, file and content access off, the page is only printed to PDF |
| FileProviders | share_plus and printing providers: not exported, grant per share, limited to their cache folders |
| Storage | no broad storage permission; MediaStore for Documents/PDF NOVA, SAF for a picked folder |
| Secrets in the app | none. No AI, Adobe or conversion credentials in code or `--dart-define`s. `DevAiConfig` direct keys are compiled out of release builds (`kReleaseMode`) |
| Secrets in git | full history scanned (API-key patterns, private keys, passwords, keystores, env files): **nothing committed** |
| Dependencies | all direct dependencies at their latest versions (`flutter pub outdated`, 2026-09-26) |
| Backend | the app talks only to the PDF NOVA backend; provider keys (Groq, Adobe, Gotenberg) are Worker secrets. Per-IP rate limit, request-size limits, timeouts, nothing logged or stored |

**Backend gap to close before a large launch:** the backend can't yet tell the real app from a script calling the
same URL (a token inside an APK can be extracted, so it isn't a secret). The fix is **Play Integrity API**
(standard requests): the app gets an integrity token per request, the Worker verifies it with Google and only then
calls the AI/conversion provider. It needs the app on Play and a Google Cloud project linked in Play Console.

## 5. Size

| Build | Size | Notes |
|---|---|---|
| Old phone APK (arm64) | 84.3 MB | contained 20.6 MB of x86_64 libraries (emulator only) |
| **Phone APK, arm64** (`dist/PDF NOVA-1.0.0-release-arm64.apk`) | **63.3 MB** on disk | native libraries are stored uncompressed (Android maps them directly); about **35 MB** compressed |
| **App bundle** (`dist/PDF NOVA-1.0.0-release.aab`) | **87.8 MB** | includes 28.2 MB of native debug symbols and 4.9 MB of R8 mapping (kept by Play for crash reports, never downloaded) and both ABIs. A phone downloads ≈ 35 MB |

Largest parts of an arm64 install: Dart code 14.8 MB, ML Kit Latin OCR 11 MB, Flutter engine 11.7 MB, PDFium 6.4
MB, Tesseract + Leptonica (Arabic OCR) 7.9 MB, Tesseract language data 5.5 MB (2.7 MB compressed), fonts 2.9 MB.

Further savings, not done because they change behaviour:
- **ML Kit through Google Play services** (`play-services-mlkit-text-recognition`) instead of the bundled model:
  −11 MB, but the model downloads on first use and needs Play services (no OCR offline right after install, none on
  phones without Google services).
- **Tesseract/Arabic OCR as a Play Feature Delivery module**, downloaded when someone first scans Arabic: −13 MB for
  everyone else.
Google Play's limit is 200 MB compressed download for the base module, far above PDF NOVA.

## 6. Build commands

```bash
# Phone APK for testing (arm64), test ads
flutter build apk --release --target-platform android-arm64 --split-debug-info=build/symbols \
  --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev \
  --dart-define=PDFNOVA_AI_MAX_CHARS=9000 \
  --dart-define=PDFNOVA_ADMOB_REWARDED_ID=ca-app-pub-3940256099942544/5224354917 \
  --dart-define=PDFNOVA_ADMOB_INTERSTITIAL_ID=ca-app-pub-3940256099942544/1033173712   --dart-define=PDFNOVA_ADMOB_NATIVE_ID=ca-app-pub-3940256099942544/2247696110

# Play upload (AAB). Real AdMob ids: app id through Gradle, unit ids as dart-defines.
ORG_GRADLE_PROJECT_admobAppId=ca-app-pub-XXXXXXXX~YYYYYYYY \
flutter build appbundle --release --split-debug-info=build/symbols \
  --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev \
  --dart-define=PDFNOVA_AI_MAX_CHARS=9000 \
  --dart-define=PDFNOVA_ADMOB_REWARDED_ID=ca-app-pub-XXX/AAA \
  --dart-define=PDFNOVA_ADMOB_INTERSTITIAL_ID=ca-app-pub-XXX/BBB   --dart-define=PDFNOVA_ADMOB_NATIVE_ID=ca-app-pub-XXX/CCC
```
Bump `version:` in `pubspec.yaml` for every upload (the version code must grow).

## 7. What Play Console still needs (owner)

1. **Developer account** (one-time fee) and identity verification.
2. **Create the app**, enrol in **Play App Signing** (default), upload `app-release.aab` to *Internal testing*
   first. New personal developer accounts must run a **closed test with at least 12 testers for 14 days** before
   production access.
3. **Store listing**: title, short/long description, icon (`assets/branding/icon_play.png`), feature graphic,
   phone screenshots.
4. **App content**:
   - Privacy policy URL (docs/PRIVACY.md is the basis; host it and pass `PDFNOVA_PRIVACY_URL`).
   - **Data safety**: documents stay on the device; optional AI sends selected passages (not stored); optional
     cloud conversion sends the file (deleted after conversion); ads collect the advertising ID and approximate
     location through AdMob; purchases through Google Play; no account; data encrypted in transit.
   - Ads: "contains ads"; Advertising ID declaration.
   - Content rating questionnaire, target audience (not for children), News/COVID/financial: none.
5. **Monetization**: create `pdf_nova_pro_monthly`, `pdf_nova_pro_yearly`, `pdf_nova_pro_lifetime` (docs/BILLING.md),
   real AdMob app and unit ids (never test with them, docs/ADS.md), UMP consent message published in AdMob.
6. **Backend**: Play Integrity check (above) before scaling up; optional Adobe / Gotenberg credentials for cloud
   conversion (docs/CONVERSION_ARCHITECTURE.md).
