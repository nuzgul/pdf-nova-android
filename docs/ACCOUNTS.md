# PDF NOVA accounts (optional)

Every local tool (scan, OCR, edit, compress, convert, sign, AI with on-device models…) works **without an account**.
The account only adds things that need a server: Pro entitlement on a new device, small preferences sync and
**Vault Sync** (docs/VAULT_SYNC.md: the vault belongs to the account). The app never forces sign-in.

## What the account can do (round 6)

| Action | Where | Notes |
|---|---|---|
| Create account (e-mail + password, name) | Profile sheet → Create account | Firebase sends the verification e-mail; "E-mail not verified · Resend" in the sheet. |
| Sign in / sign out | Profile sheet | Rows in this order (round 9 #20): **Google** (Credential Manager → Firebase), **Facebook**, **Microsoft** (Firebase hosted OAuth in a Custom Tab), OR, **Continue with Email** (e-mail + password; Yahoo users use this, there is no Yahoo button). A provider the build can't run shows "Configuration required" on tap. Facebook has no flow yet: on Android Firebase requires the Facebook SDK (owner decision, `docs/round9/OWNER_CLOUD_AUTH.md` §3). |
| Reset password | Sign-in screen → Forgot password; Security → Send reset e-mail | Firebase e-mail. |
| Manage profile | Security → **Edit name**; Change password (re-auth; signs out other devices) | |
| Pro status | Profile sheet → Subscription (Free / Pro, "Pro from your account" when only the server grants it) | Server Pro only after Google Play verification. |
| Connected clouds | Profile sheet → Cloud drives (`/cloud`) | Drives are independent of the account (their own OAuth). |
| Vault Sync | Profile sheet → Sync (`/vault`) | Needs the signed-in account. |
| **Delete account** | Security → Delete account | Confirmation dialog that says what happens + re-authentication (password, or Google / Microsoft again) → server data (`DELETE /v1/account/me`: entitlement, prefs, the account's vaults; the Worker only accepts it within 5 minutes of a sign-in) → Firebase user (revokes its refresh tokens) → on this device: vault keys + session forgotten, every cloud-drive grant revoked and deleted. **Documents are never deleted.** |
| Session restore | Automatic at start | Firebase keeps the refresh token in app-private storage (excluded from backups); the restored session is usable at once (fresh ID token accepted by the Worker). |

**Apple:** not offered on Android. Google Play does not require it (Apple's "Sign in with Apple" rule applies to iOS
apps that offer other social logins), and on Android it would be a web flow needing a paid Apple Developer account,
a Services ID, a key and a domain — no Apple button is shown rather than a button that cannot work. Firebase supports
it (`OAuthProvider('apple.com')`) if it is ever wanted.

## Architecture

```
App (Flutter)                         Firebase Authentication              Cloudflare Worker (backend/worker)
-------------                         -----------------------              ----------------------------------
FirebaseSetup.init()  -- options from --dart-define, no google-services.json
AuthService (Riverpod Notifier)  ---- e-mail+password / Google / Microsoft --> ID token (1 h) + refresh token
AccountApi  -- Authorization: Bearer <ID token> -------------------------------> verifies RS256 against Google JWKS
                                                                                 D1: account_entitlements, account_prefs
```

| Piece | File |
|---|---|
| Firebase start-up from dart-defines (+ Auth emulator for debug/profile) | `lib/core/auth/firebase_setup.dart` |
| Auth state machine + actions | `lib/core/auth/auth_service.dart` (`authServiceProvider`) |
| Google Sign-In initialiser (shared with Drive) | `lib/core/auth/google_identity.dart` |
| Backend calls (`/v1/account/*`, 401 → one forced token refresh) | `lib/core/auth/account_api.dart` |
| Pro sync: links this device's Play purchase, reads the server entitlement (`accountSyncProvider`, `accountProProvider`) | `lib/core/auth/account_sync.dart` |
| UI: profile sheet, sign-in / create-account / security screens | `lib/features/premium/profile_sheet.dart`, `lib/features/account/*` |
| Token verifier (Worker) | `backend/worker/src/firebase_auth.ts` |
| Account routes (Worker) | `backend/worker/src/account.ts`, Play check `backend/worker/src/play.ts` |
| D1 tables (same D1 database as Vault Sync, binding `VAULT_DB`) | `backend/worker/account_schema.sql` |
| Tests | `backend/worker/test/*.test.ts` (node --test), `test/core/account_sync_test.dart`, `test/widget/account_profile_sheet_test.dart`, `integration_test/account_device_test.dart` |

### States (what the UI shows)

`AuthConfigurationRequired` (build has no Firebase config → "Configuration required", no buttons that cannot work),
`AuthSignedOut`, `AuthSigningIn`, `AuthSignedIn(user)`, `AuthError(kind)` with kinds wrongPassword, emailInUse,
weakPassword, invalidEmail, network, cancelled, expired, notEnabled ("Not enabled for this app" — the provider is
switched off in the Firebase console), differentProvider, tooManyRequests, configurationRequired, unknown.

## Why Firebase Authentication

* Managed, audited identity provider: password hashing (scrypt), brute-force throttling, e-mail verification and
  reset e-mails, OAuth/OIDC with Google, Microsoft (Entra ID, personal + work accounts) and Apple — none of it is
  custom code in PDF NOVA.
* Works on Android without shipping any secret: the Firebase Web API key is an identifier, not a secret (it is
  restricted by package name + SHA-1 in Google Cloud); the Microsoft client **secret** lives only in the Firebase console.
* ID tokens are standard RS256 JWTs, so the Cloudflare Worker verifies them itself (no Admin SDK, no service account
  needed for auth).
* Free tier covers e-mail/password and social sign-in for the expected user count (no phone-auth SMS used).
* Alternatives considered: running our own OAuth/password store in the Worker (rejected: password storage,
  e-mail delivery, abuse protection are exactly what should not be hand-rolled); Auth0/Clerk (paid at scale, extra
  vendor); Supabase Auth (fine, but Google Sign-In / Play / Firebase already sit in the same Google project).

## Data stored where

| Data | Where | Notes |
|---|---|---|
| Password | Firebase only (hashed) | Never stored, logged or sent anywhere else by the app. |
| Refresh token | Firebase SDK's app-private storage on the device | Long-lived, revoked on password change / account deletion. |
| ID token | Memory; sent as `Bearer` to the Worker | Lifetime 1 hour; the SDK refreshes it (`getIdToken()`). Never logged. |
| Profile (uid, e-mail, name, providers) | Firebase | The Worker reads it from the verified token only. |
| Play purchase (product id, purchase token, status, expiry) | D1 `account_entitlements` (one row per uid, purchase token UNIQUE) | A token linked to another uid is refused (409). |
| Preferences (small JSON ≤ 16 KB) | D1 `account_prefs` | `GET/PUT /v1/account/prefs`. |
| Documents | Only through **Vault Sync**, which is bound to the account but stays end-to-end encrypted with device keys (`lib/core/vault`, docs/VAULT_SYNC.md): the server holds ciphertext it cannot read. | D1 `vaults`, `devices`, `items`, `chunks` (owner uid) |

`DELETE /v1/account/me` (called by "Delete account" before Firebase deletes the user, within 5 minutes of the
re-authentication) erases the entitlement and prefs rows and every vault the account owns.

## Security

* No plaintext password anywhere: the e-mail/password goes straight to Firebase over TLS.
* Short-lived tokens: Firebase ID tokens expire after 1 hour; the Worker checks `exp`, `iat`, `auth_time` (60 s skew),
  `aud` = project id, `iss` = `https://securetoken.google.com/<project id>`, `sub`, `alg` = RS256 and the signature
  against Google's securetoken JWKS (cached per its `Cache-Control: max-age`; an unknown `kid` triggers at most one
  refetch per minute). Unsigned emulator tokens (`alg: none`) are rejected by the deployed Worker; only `wrangler dev` with the
  `FIREBASE_AUTH_EMULATOR_HOST` var accepts them, and only for requests reaching it on localhost / 10.0.2.2.
* Refresh tokens: kept by the Firebase SDK in app-private storage, revoked by Firebase when the password or e-mail
  changes or the account is deleted. "Change password" therefore also signs the user out of their other devices.
  A one-tap "sign out of all devices" without a password change needs the Admin SDK (`revokeRefreshTokens`) and a
  service account — not implemented (would require giving the Worker a Firebase service account).
* Sensitive actions (change password, delete account) re-authenticate first (password, Google, or Microsoft).
* Cross-device Pro is granted **only** when the Worker confirmed the purchase with the Google Play Developer API.
  Without the Play service account the purchase is stored as `unverified` and grants nothing on other devices.
  The local entitlement logic (Play Billing on this device, Free operation limits, QA Pro) is unchanged; the account
  is only an additional source: `isPremiumProvider = qaPro || local Play Pro || accountProProvider`, where
  `accountProProvider` is true only after a successful `/v1/account/me` answer with `entitlement.pro == true` for the
  signed-in uid (kept in memory, never cached on disk, false while offline / signed out / without a backend URL).
  The backend URL is the existing `PDFNOVA_API_BASE_URL`.
* The Auth emulator dart-define (`PDFNOVA_FIREBASE_AUTH_EMULATOR`) is ignored by release builds.

## Setup the owner must do

### 1. Firebase project

1. https://console.firebase.google.com → Add project (e.g. `pdf-nova`); Analytics not needed.
2. Project settings → General → **Add app → Android** twice:
   * `com.pdfnova.app` (prod) and `com.pdfnova.app.qa` (QA flavor).
   * For **each** app add the SHA-1 (and SHA-256) fingerprints:
     * upload / release + QA key (since 2026-10-12, `pdfnova-upload-2026.jks`): SHA-1 `56:50:E2:D2:1B:18:00:7D:34:82:B9:02:EC:1F:73:33:4D:B0:55:BF`,
       SHA-256 `FD:92:B6:84:A4:1C:DF:6E:C9:A2:14:DB:ED:8A:55:ED:87:B8:93:44:52:8E:2D:9C:C3:8C:DC:2A:79:1D:16:04`
     * not the machine's debug key: its SHA-1 (and the old upload key's) is owned by the old project
       `pdf-nova-2e8ae`'s OAuth clients, so debug builds can't use Google sign-in / Drive.
     * after the first Play upload: Google's **app-signing key** SHA-1/SHA-256 (Play Console → Setup → App signing).
   * You do **not** need to add `google-services.json` to the project. From it (or from the app's settings page) copy:
     `api_key.current_key` → `PDFNOVA_FIREBASE_API_KEY`, `mobilesdk_app_id` → `PDFNOVA_FIREBASE_APP_ID`
     (different for prod and QA), `project_id` → `PDFNOVA_FIREBASE_PROJECT_ID`, `project_number` → `PDFNOVA_FIREBASE_SENDER_ID`.
3. Authentication → Get started → Sign-in method:
   * **Email/Password**: enable (leave "Email link" off). Templates → set the sender name "PDF NOVA".
   * **Google**: enable, choose the support e-mail. Then open Google Cloud console → APIs & Services → Credentials:
     the **Web client** that Firebase created ("Web client (auto created by Google Service)") is the
     `PDFNOVA_GOOGLE_SERVER_CLIENT_ID`. Android OAuth clients for both packages/SHA-1s are created by Firebase when the
     fingerprints are added (check they exist).
   * **Microsoft**: in https://entra.microsoft.com → App registrations → New registration: name "PDF NOVA",
     supported accounts "Accounts in any organizational directory and personal Microsoft accounts", redirect URI
     (Web) `https://<project-id>.firebaseapp.com/__/auth/handler`. Certificates & secrets → New client secret.
     Enter the **Application (client) ID** and the **secret value** in Firebase → Sign-in method → Microsoft.
     The secret is never put in the app or this repository.
   * **Apple** (optional, later): only if you want it; the app shows no Apple button until it is wired.
4. Authentication → Settings → Authorized domains: keep `<project-id>.firebaseapp.com`.
5. Google Cloud console → Credentials → the Android API key: restrict to "Android apps" with both package names and
   SHA-1s, APIs "Identity Toolkit API" + "Token Service API".

### 2. Build flags (dart-defines)

```
--dart-define=PDFNOVA_FIREBASE_API_KEY=AIza...
--dart-define=PDFNOVA_FIREBASE_APP_ID=1:123456789012:android:abc...   (prod or QA value)
--dart-define=PDFNOVA_FIREBASE_PROJECT_ID=pdf-nova
--dart-define=PDFNOVA_FIREBASE_SENDER_ID=123456789012
--dart-define=PDFNOVA_GOOGLE_SERVER_CLIENT_ID=123456789012-xxxx.apps.googleusercontent.com
```

Missing any of the four Firebase values → the profile sheet shows "Configuration required"; the Google button also
needs `PDFNOVA_GOOGLE_SERVER_CLIENT_ID`.

### 3. Worker

```
cd backend/worker
npx wrangler d1 execute pdfnova-vault --remote --file account_schema.sql   # creates account_entitlements / account_prefs
# FIREBASE_PROJECT_ID is not secret: add  "FIREBASE_PROJECT_ID": "pdf-nova"  to "vars" in wrangler.jsonc
npx wrangler secret put PLAY_SERVICE_ACCOUNT_JSON                 # whole JSON key, see below
npx wrangler secret put PLAY_PACKAGE_NAME                         # com.pdfnova.android (the Play app id since 2026-10-23)
npx wrangler deploy
```

Play service account (needed only for cross-device Pro): Google Cloud console → IAM → Service accounts → create
`play-verifier`, Keys → Add key → JSON. Play Console → Users and permissions → Invite the service account e-mail with
app permission **View financial data, orders and cancellation survey responses**. Enable the
"Google Play Android Developer API" in that Cloud project.

### 4. Verify

1. Build with the defines, open the app, tap the profile icon → "Create account" → you receive the verification e-mail.
2. Sign out → Sign in; wrong password shows "Wrong e-mail or password".
3. "Forgot password" → reset e-mail arrives.
4. Google and Microsoft buttons → the native/Custom Tab flows → signed in (the provider must be enabled, otherwise the
   app says "Not enabled for this app"; without `PDFNOVA_GOOGLE_SERVER_CLIENT_ID` / `PDFNOVA_MICROSOFT_SIGNIN=true` the
   button says "Configuration required"). Exact console steps: `docs/round9/OWNER_CLOUD_AUTH.md`.
5. Verify the e-mail link in the mail app, switch back to PDF NOVA → the profile shows the address verified at once
   (AuthService reloads the user on app resume and forces a new ID token; no sign-out).
6. `curl -H "Authorization: Bearer <ID token>" https://<worker>/v1/account/me` → JSON with your uid.
7. Buy Pro on device A while signed in, sign in on device B → Pro appears after the Worker verified the purchase.

## Exact values still needed for production

| Value | Where it goes | From |
|---|---|---|
| `PDFNOVA_FIREBASE_API_KEY`, `PDFNOVA_FIREBASE_APP_ID` (prod and QA differ), `PDFNOVA_FIREBASE_PROJECT_ID`, `PDFNOVA_FIREBASE_SENDER_ID` | app build `--dart-define` | Firebase console → Project settings → the two Android apps |
| `PDFNOVA_GOOGLE_SERVER_CLIENT_ID` | app build | Google Cloud → Credentials → "Web client (auto created by Google Service)" |
| SHA-1 + SHA-256 of the upload/QA key, the debug key and (after the first upload) the Play app-signing key | Firebase → both Android apps | values above; Play Console → App integrity |
| Email/Password + Google + Microsoft sign-in providers enabled | Firebase → Authentication | Microsoft: Entra app (any org + personal accounts), redirect `https://<project-id>.firebaseapp.com/__/auth/handler`, **client id + client secret entered only in the Firebase console** |
| `"FIREBASE_PROJECT_ID": "<project id>"` | `backend/worker/wrangler.jsonc` → `vars` (not secret) | — then `npx wrangler deploy` |
| `PLAY_SERVICE_ACCOUNT_JSON`, `PLAY_PACKAGE_NAME` (optional: cross-device Pro) | `npx wrangler secret put …` | Google Cloud service account with Play Console "View financial data" |
| D1 tables | `account_schema.sql` + `vault_account_migration.sql` | **already applied** to `pdfnova-vault` (2026-10-03) |

## Testing without real credentials

`integration_test/account_device_test.dart` runs against the **Firebase Auth emulator** (`firebase-tools`,
project `demo-pdfnova`, works offline):

```
firebase emulators:start --only auth --project demo-pdfnova       # with "auth": {"host": "0.0.0.0", "port": 9099}
flutter test integration_test/account_device_test.dart -d emulator-5554 --flavor prod \
  --dart-define=PDFNOVA_FIREBASE_API_KEY=demo-key --dart-define=PDFNOVA_FIREBASE_APP_ID=1:1:android:1 \
  --dart-define=PDFNOVA_FIREBASE_PROJECT_ID=demo-pdfnova --dart-define=PDFNOVA_FIREBASE_SENDER_ID=1 \
  --dart-define=PDFNOVA_FIREBASE_AUTH_EMULATOR=10.0.2.2:9099
```

Result 2026-10-03 (emulator-5554, Android 15 / API 35, prod debug build, firebase-tools 15.32.1): **passed** — create
account (VERIFY_EMAIL code issued) → signed-in sheet (initials, e-mail, Subscription / cloud drives / Sync / Security /
Sign out) → sign out → wrong password ("Wrong e-mail or password.") → "Forgot password?" (PASSWORD_RESET code issued)
→ sign in (same uid) → Google credential sign-in (provider `google.com`) → sign out → Split tool opens signed out.

Limits of the emulator run:
* Google: `signInWithCredential` with an unsigned fake Google ID token (only the emulator accepts it). The native
  Google account picker (Credential Manager) is **NOT** exercised; it needs `PDFNOVA_GOOGLE_SERVER_CLIENT_ID` and a
  real project with the SHA-1s registered.
* Microsoft: the app's `signInWithProvider` path was tried on the emulator: Firebase's `GenericIdpActivity` opened
  Chrome, which showed its first-run Terms screen (not accepted by the test), so the flow never completed. Microsoft
  sign-in is **untested** and can only be verified with a real Firebase project + Azure app (opt-in step:
  `--dart-define=ACCT_TRY_MICROSOFT=true`).
* (Round 5 run.) The Worker was not involved (no `PDFNOVA_API_BASE_URL`); emulator ID tokens are unsigned and the Worker rejects
  them by design. Worker checks: `npm test` (26 tests) and `wrangler dev --local` probes (no token / garbage /
  emulator token / forged RS256 token → 401; the forged one after a live fetch of Google's JWKS).

Backend tests (verifier with a locally generated RSA key + JWKS, routes over node:sqlite, Play check with a mocked
Google API, vault routes on the account): `cd backend/worker && npm test` (Node 22+) — 34/34 on 2026-10-03.

### Round 6 device run (2026-10-03, emulator-5554, Android 15, prod debug build)

Host: Firebase Auth emulator (`demo-pdfnova`, port 9099) + the Worker locally
(`npx wrangler dev --local --port 8787 --var FIREBASE_PROJECT_ID:demo-pdfnova --var FIREBASE_AUTH_EMULATOR_HOST:127.0.0.1:9099`,
local D1 with `vault_schema.sql` + `account_schema.sql`). App defines as above plus
`--dart-define=PDFNOVA_API_BASE_URL=http://10.0.2.2:8787`, both runs with `--no-uninstall`.

Final run (run 4, 16:48–16:57) **passed** both phases. Phase 1 (`All tests passed`, 1 min 47 s on device): create account (VERIFY_EMAIL issued) → signed-in sheet →
sign out → wrong password → reset e-mail (PASSWORD_RESET 0 → 1) → sign in (same uid) → Google credential (emulator
token) → local Split tool signed out → **server**: `GET /v1/account/me` from the app returns the same uid (the Worker
verified the Firebase token) → **Edit name** on the Security screen ("Ada King", re-read from Firebase) → **Change
password** (re-auth with the old one, "Password changed") → **Vault Sync**
through the real screen (create → code sheet → "I saved my vault code" → Done → "Up to date", keys wrapped by the
Android Keystore) → a second simulated device of the same account joins with the code, syncs and gets `Local.pdf`
with the same SHA-256; PDFium re-opens it: 1 page, text "Local tool, no account" → **Delete account** through the UI
(dialog lists the local effects, re-auth with the new password; the Worker requires a sign-in ≤ 5 min old) → signed out, vault keys gone from the device, `Local.pdf` still on
disk, the old password no longer signs in, the second device's next sync says *removed* (server rows gone; local D1
afterwards: 0 vaults / 0 entitlement rows for that uid) → a new account left signed in.
Phase 2 (`--dart-define=ACCT_RESTORE_CHECK=true`, after `am force-stop`, rebuilt and reinstalled with `-r`, data kept):
the account left signed in by phase 1 is restored at start (same uid, profile sheet shows "Restore Me"), its fresh
ID token is accepted by the Worker (`/v1/account/me` → same uid), then signed out. `All tests passed`.
(Run 2 failed at "Change password": a controller disposed while the dialog was still animating out — found by this
test, fixed before the final run. Run 3 failed to load: `VmServiceDisappearedException` right after boot, an
emulator flake; run 4 passed unchanged.) Screenshots: session scratchpad `r6/acct_dev/shots/acct_*.png`.

Still not testable here: the native Google account picker and the Microsoft Custom Tab flow (need the real Firebase
project + Azure app); production token verification against Google's JWKS with real tokens (covered only by the
RS256 unit tests and a live JWKS fetch with a forged token → 401).
