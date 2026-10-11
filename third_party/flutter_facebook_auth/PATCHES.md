# Vendored flutter_facebook_auth 7.2.0

Copied from the pub cache (`flutter_facebook_auth-7.2.0`, MIT licence in `LICENSE`; `lib/`, `ios/`, the Android
`build.gradle` (Facebook Android SDK `facebook-login:18.1.3`), `FacebookAuth.java` and `FacebookLoginResultDelegate.java`
unchanged) and wired through `dependency_overrides` in the app's `pubspec.yaml`. Two changes:

1. **`android/.../FlutterFacebookAuthPlugin.java`: the SDK starts on the first call, not at app start.** Upstream
   creates `FacebookAuth` (→ `LoginManager.getInstance()`, which requires an initialised SDK) when Flutter registers the
   plugin. With the SDK's `FacebookInitProvider` that meant initialising the Facebook SDK in every launch (app-settings /
   gatekeeper Graph requests to Meta for every user, or "GraphRequest can't be used when Facebook SDK isn't fully
   initialized" errors with `AutoInitEnabled=false`); without it, "Error registering plugin flutter_facebook_auth"
   (`FacebookSdkNotInitializedException`) in every launch and no plugin. The patch keeps `FacebookAuth` null until a
   method call, then `FacebookSdk.sdkInitialize` + `fullyInitialize` + `new FacebookAuth()`; the activity-result
   listener forwards to it once it exists. A build without an app id / client token answers `login` with `FAILED`
   and `logOut` with success (the Dart side never calls `login` there: "Configuration required").
   The app manifest removes `com.facebook.internal.FacebookInitProvider` and sets `AutoInitEnabled`,
   `AutoLogAppEventsEnabled`, `AdvertiserIDCollectionEnabled` to false.
2. **`pubspec.yaml`: Android and iOS only.** The web and macOS default packages (`flutter_facebook_auth_web`,
   `facebook_auth_desktop`) are dropped; `facebook_auth_desktop` pins `flutter_secure_storage ^10`, the app uses v11.

To re-apply on a newer upstream version: copy the package again, then port the hunks marked `PDF NOVA patch`.
