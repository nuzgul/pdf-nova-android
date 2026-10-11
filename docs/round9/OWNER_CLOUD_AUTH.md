# Sign-in providers and cloud drives — what the owner must create (round 9, items 20–23)

The app never contains a client secret or a password. Secrets you create below are typed by **you** into the console
named (Firebase / Microsoft / Meta) and nowhere else. Give me only the **public** ids marked "→ build"; I add them to the
git-ignored `config/firebase_qa.json` / `config/firebase_prod.json` (passed with `--dart-define-from-file=…`).

Fixed values used below

| What | Value |
|---|---|
| Firebase project | `pdf-nova-2e8ae` |
| Firebase auth handler (Google / Microsoft / Facebook web redirect) | `https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler` |
| Android packages | `com.pdfnova.app` (store), `com.pdfnova.app.qa` (QA); activity `com.pdfnova.app.MainActivity` for both |
| SHA-1 upload key (release + QA) | `D7:6B:6C:7C:9A:77:33:98:48:79:F1:56:E9:5E:6F:BB:17:C2:3D:6B` |
| SHA-1 debug key | `46:1F:46:25:81:EA:21:91:E1:D5:4E:DB:EF:DC:6A:5B:58:C0:75:BC` |
| Facebook key hash (base64 of the SHA-1) | upload `12tsfJp3M5hIefFW6V5vuxfCPWs=` · debug `Rh9GJYHqIZHh1U7b79xqW1jAdbw=` |
| Drive redirect URI, store app | `com.pdfnova.app.oauth://callback` |
| Drive redirect URI, QA app | `com.pdfnova.app.qa.oauth://callback` |

The drive redirects are already wired: `android/app/build.gradle.kts` sets the scheme per flavor (`appAuthRedirectScheme`),
AppAuth's `RedirectUriReceiverActivity` receives it, `CloudConfig.redirectUriFor()` sends the same string (a test checks
they match). Register **both** URIs with Dropbox and Microsoft, exactly as written (`://callback`).

When the app goes to Google Play with Play App Signing, Google re-signs it with a **Play app-signing key**: copy its SHA-1
(Play Console → Test and release → App integrity → App signing) into Firebase (`com.pdfnova.app`) and its base64 key hash
into Meta, or Google / Facebook sign-in fail in the Play-installed app.

## 1. Google sign-in — done on the console side
Firebase → Authentication → Google is enabled; both packages have both SHA-1/SHA-256; `PDFNOVA_GOOGLE_SERVER_CLIENT_ID`
(Web client id) is in both config files. Left for you: the Play app-signing SHA-1 above (at Play launch), 2-step
verification on the owner Google account. Not yet tested with a real Google account on a phone.

## 2. Microsoft sign-in ("Continue with Microsoft", Firebase)
1. https://entra.microsoft.com (an account with an Entra tenant, e.g. a free Azure account) → Applications → App
   registrations → **New registration**: name `PDF NOVA Sign-in`; supported account types **Accounts in any
   organizational directory and personal Microsoft accounts**; Redirect URI platform **Web**:
   `https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler`.
2. Certificates & secrets → **New client secret** → copy the **Value** (shown once; note the expiry date).
3. Firebase console → Authentication → Sign-in method → Add new provider → **Microsoft** → enable → paste the
   **Application (client) ID** and the **secret Value** yourself → Save.
4. Tell me → build gets `--dart-define=PDFNOVA_MICROSOFT_SIGNIN=true` (no id in the app). Until then the button says
   "Configuration required". Renew the secret in Firebase before it expires.
Work/school accounts may need publisher verification or their admin's consent; personal accounts don't.

## 3. Facebook sign-in ("Continue with Facebook", Facebook Android SDK → Firebase)
App side (done, round 9, owner OK): Firebase's browser flow refuses Facebook on Android (Facebook's terms require the
**Facebook Android SDK**), so the app logs in with the SDK (`flutter_facebook_auth` 7.2.0 → `facebook-login` 18.1.3,
vendored with a start-up patch, `third_party/flutter_facebook_auth/PATCHES.md`), asks only `public_profile` + `email`,
and signs in to Firebase with the Facebook access token. The SDK starts only when the user taps Continue with Facebook
(or signs out of a Facebook account): no init at app start, automatic app events, advertiser-id collection and
auto-init off. Without the two build ids below the button says "Configuration required".
1. https://developers.facebook.com → My Apps → **Create app** → app type **Consumer** (newer console: use case
   *Authenticate and request data from users with Facebook Login*) → name `PDF NOVA`, your contact e-mail.
2. Add the **Facebook Login** product (Facebook Login for Android; skip the quick-start code steps, the app has them).
3. App settings → Basic: Privacy Policy URL `https://pdf-nova.com/privacy`, Terms `https://pdf-nova.com/terms`,
   **User data deletion**: instructions URL (a page saying: in the app, Account → Security → Delete account; or e-mail
   support), category, icon. **Add platform → Android**: package names `com.pdfnova.app` **and** `com.pdfnova.app.qa`
   (if the console accepts only one, enter `com.pdfnova.app` and tell me: the QA app may then be refused by Meta),
   class name `com.pdfnova.app.MainActivity` for both,
   Key hashes `12tsfJp3M5hIefFW6V5vuxfCPWs=` (upload key: release + QA) and `Rh9GJYHqIZHh1U7b79xqW1jAdbw=` (debug),
   + the Play app-signing key hash at Play launch (see above). Single Sign On: off.
4. App Review → Permissions and features: `public_profile` and `email` only (standard access, no review). Nothing else.
5. Firebase console → Authentication → Sign-in method → Add new provider → **Facebook** → enable → paste the **App ID**
   and the **App secret** (Meta: App settings → Basic → App secret → Show) **yourself** → copy the **OAuth redirect URI**
   Firebase shows (`https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler`) → Save.
6. Meta: Facebook Login → Settings → **Valid OAuth Redirect URIs**: paste that URI → Save.
7. Switch the app to **Live** (top bar: App Mode Development → Live; needs the privacy policy + deletion URL above).
   In Development mode only people with a role on the app (admins, developers, testers) can log in.
8. → build (public, meant for the APK, never the App secret): **App ID** → `PDFNOVA_FACEBOOK_APP_ID`, **Client token**
   (App settings → Advanced → Security → Client token) → `PDFNOVA_FACEBOOK_CLIENT_TOKEN`. I put both in
   `config/firebase_qa.json` / `config/firebase_prod.json`; the Gradle build decodes the same dart-defines into the manifest
   (placeholders `fb<id>` app id, client token, the `fb<id>` login-return scheme), Dart reads them to enable the button.
Play Data safety and the privacy policy must mention Facebook Login (docs/PRIVACY.md, docs/PLAY_STORE_READINESS.md).
An e-mail already used with another method (e.g. Google) asks the user to sign in with that one first; the Facebook
credential is then linked to the same account (Firebase "one account per e-mail", the default).

## 4. Dropbox (connect, browse, import, save back)
1. https://www.dropbox.com/developers/apps → **Create app** → **Scoped access** → **Full Dropbox** (the browser lists your
   whole Dropbox) → name `PDF NOVA` (or any free name).
2. **Permissions** tab → tick exactly `account_info.read`, `files.metadata.read`, `files.content.read`,
   `files.content.write` → **Submit**. (Code requests exactly these: account label · list/search · download · upload.)
3. **Settings** tab → OAuth 2 → Redirect URIs: add `com.pdfnova.app.oauth://callback` and
   `com.pdfnova.app.qa.oauth://callback`. **Allow public clients (Implicit Grant & PKCE): Allow**.
4. → build: the **App key** → `PDFNOVA_DROPBOX_APP_KEY`. The App secret is not used anywhere — don't send it.
5. Development status allows a limited number of users; apply for **Production** in the same console before release.

App side (done; host tests against a fake Dropbox API): OAuth 2 code + PKCE through the system browser — AppAuth
(native) creates the verifier and the S256 `code_challenge`; the tests prove the code exchange sends that verifier, no
secret, and that a response without a verifier is refused — `token_access_type=offline` refresh token, tokens in
Android Keystore storage, refresh on expiry / 401, revoke + delete on disconnect.

## 5. OneDrive (connect, browse, import, save back)
1. https://entra.microsoft.com → App registrations → **New registration**: name `PDF NOVA OneDrive`; supported account
   types **Accounts in any organizational directory and personal Microsoft accounts** (the app uses the `common`
   authority); no redirect yet.
2. Authentication → **Add a platform → Mobile and desktop applications** → custom redirect URIs
   `com.pdfnova.app.oauth://callback` and `com.pdfnova.app.qa.oauth://callback`. (Not the "Android" platform /
   `msauth://…`: that is for MSAL, the app uses AppAuth.) Allow public client flows: **Yes**. No client secret, no
   certificate.
3. API permissions → Microsoft Graph → **Delegated**: `offline_access`, `User.Read` (account name shown after
   connecting), `Files.ReadWrite` (browse + save in the user's OneDrive). Remove `Sites.Read.All` /
   `Files.ReadWrite.All` if an older guide had you add them: SharePoint is gone from mobile and never requested.
4. → build: the **Application (client) ID** → `PDFNOVA_MS_CLIENT_ID`.

App side (done, tested with a fake Graph): code + PKCE public client, rotating refresh token, Keystore storage,
upload sessions above 4 MB. Microsoft has no per-app revoke for public clients: disconnect deletes the tokens; users can
remove the consent at https://account.live.com/consent/Manage (personal) or https://myapps.microsoft.com (work).

## Build defines (all public; never a secret)
`PDFNOVA_GOOGLE_SERVER_CLIENT_ID` (present) · `PDFNOVA_MICROSOFT_SIGNIN=true` (after §2) ·
`PDFNOVA_FACEBOOK_APP_ID` + `PDFNOVA_FACEBOOK_CLIENT_TOKEN` (after §3) · `PDFNOVA_DROPBOX_APP_KEY`
(§4) · `PDFNOVA_MS_CLIENT_ID` (§5) · optional `PDFNOVA_GOOGLE_DRIVE_SCOPE=file` (Google Drive, see docs/CLOUD_STORAGE.md).
Signing in or connecting a drive never turns Cloud Processing on.

## Not tested
No real Google, Microsoft, Facebook, Dropbox or OneDrive login was performed: none of these developer apps exist yet
(and Google needs an account on the device). Every claim above about the app side is backed by host tests with fakes.
