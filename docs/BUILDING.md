# Building PDF NOVA

## Toolchain (verified)
- Flutter 3.47.7 stable, Dart 3.x — `C:\flutter` (the only SDK on this PC since 2026-10-31; `android/local.properties` `flutter.sdk`)
- Android SDK platforms 36/37, build-tools, platform-tools, emulator — `F:\dev\android-sdk`
- NDK: `flutter.ndkVersion` (r28c on the build machine)
- JDK 17 (Android Studio JBR)
- AVD used for device QA: `PdfNova_API35` (x86_64, Android 15)

## First build
```bash
flutter pub get
flutter gen-l10n          # lib/l10n/app_*.arb → lib/l10n/generated
dart run build_runner build --delete-conflicting-outputs   # only after changing Drift tables
flutter run
```

## Build-time configuration (`--dart-define`)
Nothing secret is compiled in. Every value is optional; missing values switch the feature off honestly.

| Define | Effect when empty |
|---|---|
| `PDFNOVA_API_BASE_URL` | Generative AI and Office conversion stay disabled ("Needs the PDF NOVA cloud service"). On-device AI search still works. |
| `PDFNOVA_PRO_MONTHLY_ID`, `PDFNOVA_PRO_YEARLY_ID` | Premium screen shows "Subscriptions aren't available yet"; no fake prices. |
| `PDFNOVA_ADMOB_REWARDED_ID`, `PDFNOVA_ADMOB_INTERSTITIAL_ID` | Debug: Google's official **test** units. Release: ads disabled (never test ads in production). |
| `PDFNOVA_PRIVACY_URL`, `PDFNOVA_TERMS_URL`, `PDFNOVA_SUPPORT_EMAIL` | Defaults to pdfnova.app placeholders. |

Gradle property `admobAppId` (set `ORG_GRADLE_PROJECT_admobAppId=ca-app-pub-…~…` when running `flutter build`) sets the AdMob **app** id in the manifest (defaults to Google's test
app id).

Example release-like build against a staging backend with test ads:
```bash
flutter build apk --release --dart-define=PDFNOVA_API_BASE_URL=https://api-staging.example.com
```

## Known machine-specific workarounds
- **`kotlin.incremental=false`** in `android/gradle.properties`: the project (F:) and pub cache (C:) are on different
  drives; incremental Kotlin caches fail to close across roots.
- **64-bit ABIs only** (`arm64-v8a`, `x86_64`, also forced on library subprojects in `android/build.gradle.kts`):
  this machine's NDK r28c armv7 runtime crashes `ld.lld` while linking `jni`. Reinstall the NDK and remove the
  filters to ship armeabi-v7a; Play accepts 64-bit-only apps, but 32-bit-only phones are then excluded.
- **Tesseract**: `flutter_tesseract_ocr` does not build on Gradle 9 (jcenter). Its Tesseract4Android AAR is vendored
  in `android/app/libs/` and bridged over the `pdfnova/tesseract` channel in `MainActivity.kt`.
- **Web → PDF** is native (`pdfnova/web` channel): the `printing` plugin's `convertHtml` races its WebViewClient and
  can hang, so `MainActivity.webToPdf` uses an attached, invisible WebView + `android.print.PdfConvert`.

- **Release after tests**: debug/integration-test builds write a `GeneratedPluginRegistrant.java` that includes the
  dev-only `integration_test` plugin. Build release **without** `--no-pub` (or run `flutter pub get` first) so the
  registrant is regenerated, otherwise javac fails with "package dev.flutter.plugins.integration_test does not exist".

## Localization
Source strings: `lib/l10n/app_en.arb`. Translations are kept as batches in `tool/l10n/<locale>_N.json`; merge and
check keys/placeholders with:
```bash
PYTHONUTF8=1 python tool/l10n_check.py fr ar es de it && flutter gen-l10n
```
To add English strings without hand-editing JSON: `PYTHONUTF8=1 python tool/arb_add.py en < new.json`
(the `PYTHONUTF8=1` matters on Windows — without it stdin is read as cp1252 and strings get mojibake).

## Tests
```bash
flutter analyze
flutter test                                              # unit + widget
flutter test integration_test/engine_test.dart -d emulator-5554
flutter test integration_test/web_test.dart -d emulator-5554   # needs network
```
