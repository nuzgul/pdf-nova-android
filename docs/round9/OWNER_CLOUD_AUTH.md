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

## 3. Facebook sign-in — needs your decision first
Firebase's browser flow refuses Facebook on Android (the Firebase Android SDK requires the **Facebook Android SDK**,
per Facebook's terms), so the round 7 code could never work and was removed; the button says "Configuration required".
A real button needs: (a) your OK to add the Facebook SDK (`flutter_facebook_auth` plugin → Meta's SDK inside the APK;
Play Data safety + privacy policy must mention it; I would switch off its automatic app events and advertiser-id
collection), and (b) a Meta app:
1. https://developers.facebook.com → My Apps → **Create app** → use case *Authenticate and request data from users with
   Facebook Login* → name `PDF NOVA`.
2. App settings → Basic: Privacy Policy URL `https://pdf-nova.com/privacy`, Terms `https://pdf-nova.com/terms`, User data
   deletion instructions URL, category, icon. **Add platform → Android**: package `com.pdfnova.app`, class
   `com.pdfnova.app.MainActivity`, Key hashes `12tsfJp3M5hIefFW6V5vuxfCPWs=` and `Rh9GJYHqIZHh1U7b79xqW1jAdbw=`
   (the QA app uses the same signing keys) + the Play app-signing hash later.
3. Facebook Login → Settings → Valid OAuth Redirect URIs: `https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler`.
4. Permissions: `public_profile`, `email` (standard access, no review). Switch the app to **Live**.
5. Firebase → Authentication → Sign-in method → **Facebook**: enable, paste **App ID + App secret** yourself.
6. → build: **App ID** and **Client token** (App settings → Advanced → Security; public, meant for the APK).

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
`PDFNOVA_GOOGLE_SERVER_CLIENT_ID` (present) · `PDFNOVA_MICROSOFT_SIGNIN=true` (after §2) · `PDFNOVA_DROPBOX_APP_KEY`
(§4) · `PDFNOVA_MS_CLIENT_ID` (§5) · optional `PDFNOVA_GOOGLE_DRIVE_SCOPE=file` (Google Drive, see docs/CLOUD_STORAGE.md).
Signing in or connecting a drive never turns Cloud Processing on.

## Not tested
No real Google, Microsoft, Facebook, Dropbox or OneDrive login was performed: none of these developer apps exist yet
(and Google needs an account on the device). Every claim above about the app side is backed by host tests with fakes.
