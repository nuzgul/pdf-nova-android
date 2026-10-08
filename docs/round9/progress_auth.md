# Round 9 — auth agent (items 20–23) progress

Owner text: `docs/round9/OWNER_REQUEST.md` items 20–23, 38. Owner setup: `docs/round9/OWNER_CLOUD_AUTH.md`.

## Findings (before changes)
- #20 Provider rows existed (round 7) but Facebook / Microsoft were HIDDEN unless `PDFNOVA_FACEBOOK_SIGNIN` /
  `PDFNOVA_MICROSOFT_SIGNIN` were set, Google hidden without `PDFNOVA_GOOGLE_SERVER_CLIENT_ID` → the owner saw missing providers.
- #20 Facebook: round 7 used Firebase `signInWithProvider(FacebookAuthProvider())`. That can NOT work on Android: the
  Firebase Android SDK (firebase-auth 24.2.0, `OAuthProvider.newBuilder`) throws "Sign in with Facebook is not supported via
  this method; the Facebook TOS dictate that you must use the Facebook Android SDK" (only allowed against the Auth emulator).
  Verified in the bytecode of the cached AAR. A real Facebook button needs the Facebook Android SDK (new dependency).
- #21 Resume → `refreshVerification()` (reload + forced ID-token refresh) already existed in `lib/app/app.dart`; untested.
- #22/#23 PKCE public clients via flutter_appauth already existed (no secret), per-flavor redirect schemes in
  `android/app/build.gradle.kts`; SharePoint client (Sites.Read.All) still built in `cloudClientsProvider`.

## Steps
- [x] 1. #20 three provider rows always visible in order (Google, Facebook, Microsoft), OR, Continue with Email; a provider
       this build can't run → inline "Configuration required", no flow. Facebook hosted flow removed (cannot work on
       Android, see Findings); `PDFNOVA_FACEBOOK_SIGNIN` gone. Tests: account_profile_sheet_test (rows order both screens,
       no Yahoo, configured fakes run Google/Microsoft flows, unconfigured taps → Configuration required, flows empty).
- [x] 2. #21 resume listener moved into AuthService (WidgetsBindingObserver; app.dart block removed) + a check at build
       (session kept from before the click). Test: account_verification_resume_test (real AuthService, fake FirebaseAuth:
       resume → reload + getIdToken(true) → profile sheet shows Verified, still signed in; verified users not reloaded).
- [ ] 3. #22/#23 redirect `scheme://callback`, exact scopes, SharePoint client dropped, tests (PKCE, no secret, manifest match)
- [ ] 4. docs: OWNER_CLOUD_AUTH.md, OWNER_SETUP.md, ACCOUNTS.md, CLOUD_SETUP.md / CLOUD_STORAGE.md redirect strings
