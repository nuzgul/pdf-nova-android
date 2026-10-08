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
- [x] 3. #22/#23 redirect `com.pdfnova.app[.qa].oauth://callback` (scheme://host, accepted by Dropbox + Entra; the
       Android scheme per flavor is unchanged), `cloudClientsProvider` builds no SharePoint client (Sites.Read.All never
       requested). Tests (cloud_clients_test, 48/48 with network/flow/states): Dropbox scopes exactly
       account_info.read files.metadata.read files.content.read files.content.write + token_access_type=offline;
       OneDrive exactly offline_access User.Read Files.ReadWrite on /common; no client_secret/app_secret in lib/;
       redirect per flavor == build.gradle.kts appAuthRedirectScheme; response without PKCE verifier refused;
       refresh paths (existing). S256 challenge itself is generated natively by AppAuth (not host-testable).
- [x] 4. docs: round9/OWNER_CLOUD_AUTH.md (new), round7/OWNER_SETUP.md (§1–3 → pointer), ACCOUNTS.md, CLOUD_STORAGE.md.
       Not mine, stale, for the orchestrator: HANDOFF "What the owner must provide" items 4–5 (`:/callback`,
       Sites.Read.All) and SECURITY.md line 47 (`:/callback`). CLOUD_SETUP.md is the AI backend doc: nothing to change.

## Remaining / blocked
- Facebook: owner decision to add the Facebook Android SDK (`flutter_facebook_auth`) + Meta App ID / client token.
- No real OAuth login possible yet (no Dropbox / Entra / Meta apps exist; Google not tried with a real account).
