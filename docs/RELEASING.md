# Releasing to Google Play

## 1. Upload key (once)
An upload key already exists: `C:/Users/NazGouL/.paperly/keys/pdfnova-upload-2026.jks` (alias `upload`), referenced by
`android/key.properties` (see docs/PLAY_STORE_READINESS.md; back both up). To use your own key instead, replace them
before the first upload. Creating one:
```bash
keytool -genkeypair -v -keystore C:\keys\paperly-upload.jks -keyalg RSA -keysize 4096 -validity 10000 -alias paperly
```
Create `android/key.properties` (git-ignored, never share):
```
storeFile=C:/keys/paperly-upload.jks
storePassword=…
keyAlias=paperly
keyPassword=…
```
Enrol in **Play App Signing**; the upload key above only signs uploads. Back up the keystore and passwords
offline — a lost upload key needs a Play support reset.

Without `key.properties` a release build stops with an error. For a local test build only, set
`PDFNOVA_DEBUG_SIGNED_RELEASE=1` (debug key: Play rejects it and Play Protect blocks it when sideloaded).

## 2. Production configuration
| Item | Where |
|---|---|
| AdMob app id | environment `ORG_GRADLE_PROJECT_admobAppId=ca-app-pub-XXXXXXXX~YYYYYYYY` when running `flutter build` |
| Rewarded / interstitial unit ids | `--dart-define=PDFNOVA_ADMOB_REWARDED_ID=…`, `PDFNOVA_ADMOB_INTERSTITIAL_ID=…` |
| Subscription products | Create `pdf_nova_pro_monthly` / `pdf_nova_pro_yearly` (or your ids) in Play Console, then `--dart-define=PDFNOVA_PRO_MONTHLY_ID=…`, `PDFNOVA_PRO_YEARLY_ID=…` |
| Backend (optional) | `--dart-define=PDFNOVA_API_BASE_URL=https://…` (see AI_ARCHITECTURE.md) |
| Legal URLs | `PDFNOVA_PRIVACY_URL`, `PDFNOVA_TERMS_URL`, `PDFNOVA_SUPPORT_EMAIL` |

Bump `version:` in `pubspec.yaml` (`1.0.0+1` → name+code) for every upload.

## 3. Build
```bash
ORG_GRADLE_PROJECT_admobAppId=ca-app-pub-XXX~YYY flutter build appbundle --release --split-debug-info=build/symbols \
  --dart-define=PDFNOVA_ADMOB_REWARDED_ID=ca-app-pub-XXX/AAA \
  --dart-define=PDFNOVA_ADMOB_INTERSTITIAL_ID=ca-app-pub-XXX/BBB \
  --dart-define=PDFNOVA_PRO_MONTHLY_ID=pdf_nova_pro_monthly \
  --dart-define=PDFNOVA_PRO_YEARLY_ID=pdf_nova_pro_yearly
```
Output: `build/app/outputs/bundle/release/app-release.aab`. An APK for sideload testing:
`flutter build apk --release --target-platform android-arm64,android-x64 …` → `build/app/outputs/flutter-apk/app-release.apk`.
Always pass `--target-platform android-arm64,android-x64` until armeabi-v7a is re-enabled (see BUILDING.md); the
`armeabi-v7a` folder from prebuilt AARs is excluded in `packaging.jniLibs` so 32-bit phones are filtered out by Play.

R8 minification and resource shrinking are on. `proguard-rules.pro` keeps the Tesseract/Leptonica JNI classes and
the printing plugin's `android.print.PdfConvert` helper; PDFium is reached over Dart FFI and Syncfusion is pure Dart,
so they need no rules. R8 runs in **compat mode** (`android.enableR8.fullMode=false`): full mode broke WorkManager's
reflective Room setup and crashed the app at launch. Always smoke-test the release APK (launch, Arabic OCR, web → PDF)
before uploading — see VISUAL_QA.md for the uiautomator-driven procedure.

## 4. Play Console checklist
- **Data safety**: see [PRIVACY.md](PRIVACY.md#play-data-safety-answers).
- **Ads**: "Contains ads" = yes. UMP consent message configured in AdMob (GDPR/UK + US states).
- **Permissions**: CAMERA (scanner), INTERNET / ACCESS_NETWORK_STATE (ads, billing, optional cloud). No storage or
  `MANAGE_EXTERNAL_STORAGE` permission — files arrive through the system picker / share / open-with.
- **Target audience**: 13+ (not designed for children; ads are not child-directed).
- **Content rating** questionnaire: utility, user-generated documents, no sharing between users.
- **App access**: no login required.
- **Store listing**: never claim "certificate-based digital signatures", "bank-grade vault", or cloud sync.
- Test tracks: internal → closed with license testers (billing test cards) → production.

## 5. Pre-release verification
```bash
flutter analyze && flutter test
flutter test integration_test/engine_test.dart -d <device>
```
Then the manual pass in [VISUAL_QA.md](VISUAL_QA.md) on a real phone and a tablet, light + dark, one RTL locale.
