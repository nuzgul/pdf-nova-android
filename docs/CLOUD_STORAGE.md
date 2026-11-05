# Cloud drives (PDF NOVA Pro)

Local files stay primary. Google Drive, Dropbox, OneDrive and SharePoint appear in **Files → Cloud drives**,
**Cloud storage** (`/cloud`), **Files → Add document → From cloud drive** and **Cloud storage → Upload a file**
(+ `saveToCloudDrive()` for any save/export sheet). Free users get the Pro offer; Pro users connect a drive.

Everything uses the providers' official OAuth flows and REST APIs. PDF NOVA never sees or stores a password, never
ships a client secret, and never shows a drive as connected without a real grant stored on the device.

## What each drive does

| | Connect | Browse | Search | Import (download → library) | Save (upload) | Disconnect |
|---|---|---|---|---|---|---|
| Google Drive | Google account sheet (Play services) | Drive v3 `files.list` | `name contains` | `files.get?alt=media` | multipart ≤ 5 MB, resumable above; conflict → keep both / replace | revoke at `oauth2.googleapis.com/revoke` + local delete |
| Dropbox | browser (Custom Tab), PKCE | `/2/files/list_folder(/continue)` | `/2/files/search_v2` | `/2/files/download` | `/2/files/upload` ≤ 150 MB (mode add / overwrite / autorename) | `/2/auth/token/revoke` + local delete |
| OneDrive | browser, PKCE | Graph `/me/drive/root/children`, `/items/{id}/children` | `/me/drive/root/search(q=…)` | `/items/{id}/content` (302 → pre-authenticated URL) | `PUT …:/{name}:/content` ≤ 4 MB, upload session (320 KiB-multiple chunks) above; `conflictBehavior` fail / rename / replace | local delete (Microsoft has no per-app revoke endpoint for public clients) |
| SharePoint | same Microsoft app, more scopes | `/sites?search=*` → `/sites/{id}/drives` → `/drives/{id}/root/children` | sites by name; inside a library: library search | same as OneDrive | same as OneDrive, into a document library | local delete |

Browser: breadcrumbs, pull to refresh, search, "PDF, Office & images only" filter, sizes and dates, download progress
with Cancel; a tapped file is imported into the library (`DocumentRepository.importFile`, source `imported`) and opened.
Save: pick the drive (when several are connected) and the folder ("Save here"), upload with progress; when the name
exists, **Keep both** or **Replace**.

### States (Files cards, Cloud storage, Settings chips)

`Configuration required` (no client ID in this build) · `Connect` · `Connecting…` · `Connected · <account>` ·
`Syncing…` (during a transfer) · `Authentication expired` → **Reconnect** · `Connection failed` → **Try again** ·
`Offline` (no network, or the app's Offline mode is on — nothing is sent). Settings counts only really connected drives.

### Tokens

- Dropbox / Microsoft: Authorization Code + PKCE with `flutter_appauth` (system browser; AppAuth creates the verifier and
  sends `code_challenge_method=S256`). The code is exchanged in Dart with the verifier, **no client secret**. Access
  tokens are refreshed with the refresh token before expiry and once on a 401; a refused refresh → `Authentication
  expired` and the stored grant is deleted.
- Google: google_sign_in 7 authorization client (Google Play services). Play services keeps and renews the grant; the
  app gets short-lived access tokens only (no refresh token on the device). On a 401 the cached token is cleared and a
  new one is asked silently; when the grant is gone → `Authentication expired`.
- Stored per drive in `flutter_secure_storage` (Android Keystore-backed): access token, refresh token, expiry, account
  label. Never in the settings DB, never logged (`OAuthTokens.toString()` prints only the account).

Code: `lib/core/cloud/` (`cloud_drives.dart` states + interface, `cloud_client_base.dart` OAuth/HTTP/errors,
`google_drive_client.dart`, `dropbox_client.dart`, `graph_client.dart`), UI `lib/features/files/cloud_storage_screen.dart`,
`lib/features/cloud/cloud_browser_screen.dart` (route `/cloud/browse?drive=<name>[&pick=1]`).
Typed errors: `authExpired, offline, rateLimited, notFound, insufficientScope, configurationRequired, conflict, cancelled, timeout, unknown`.

### Network rules (round 6, SPEC 24)

- Every request has a deadline: 30 s for API calls (also the OAuth token endpoint and Google's revoke), uploads 2 min
  plus their size at 32 KB/s, downloads fail after 60 s without a byte → **"The drive didn't answer in time"**
  (`timeout`), never an endless spinner. Transfers show progress and can be cancelled.
- 401 → the token is refreshed once and the request retried; a refused refresh → *Authentication expired*, grant deleted.
- 429 / 503 → wait `Retry-After` (seconds or HTTP date; 2 s / 4 s when absent) and retry, twice; a longer wait is
  reported at once ("The drive is busy") instead of blocking.
- OneDrive / SharePoint upload sessions: a chunk lost on the way (network drop, timeout, 5xx) is sent again (3 tries,
  1 s / 2 s apart); if it still fails, or the user cancels, the session is cancelled (`DELETE uploadUrl`) so no
  half-written file stays on the drive. Google Drive resumable and Dropbox uploads only create the file when the
  upload completes.
- Downloads land in `cache/work/cloud_dl` (purged by the temp-file policy if the app is killed mid-import) and are
  deleted once imported; a partial file is deleted on error / cancel.
- Connecting a drive never changes Offline mode / Cloud processing; with Offline mode on, nothing is sent (*Offline*).

## What you must create (nothing here is a secret)

| Value | Where it goes |
|---|---|
| Google **Web** OAuth client ID | `--dart-define=PDFNOVA_GOOGLE_SERVER_CLIENT_ID=<id>.apps.googleusercontent.com` (shared with the PDF NOVA account's Google sign-in) |
| Google **Android** OAuth clients (package + SHA-1) | only registered in Google Cloud; nothing in the app |
| Dropbox **App key** | `--dart-define=PDFNOVA_DROPBOX_APP_KEY=<app key>` (the App **secret** is never used) |
| Microsoft **Application (client) ID** | `--dart-define=PDFNOVA_MS_CLIENT_ID=<guid>` |
| Redirect URI (Dropbox + Microsoft) | `com.pdfnova.app.oauth://callback` (prod) and `com.pdfnova.app.qa.oauth://callback` (QA) — scheme already in `android/app/build.gradle.kts` (`appAuthRedirectScheme`) |
| Optional | `--dart-define=PDFNOVA_GOOGLE_DRIVE_SCOPE=readonly` to browse the whole Drive (restricted scope, see Google below); default `file` |

Missing value → that drive shows **Configuration required** and never pretends to connect.

### 1. Google Drive (Google Cloud console)

1. Create (or reuse the Firebase) project at https://console.cloud.google.com → **APIs & Services → Library → Google
   Drive API → Enable**.
2. **OAuth consent screen** (Google Auth Platform → Branding / Audience / Data access): app name PDF NOVA, support
   e-mail, privacy policy URL; **Audience: External**, publishing status **Testing**; add your Google accounts under
   **Test users** (up to 100). **Data access → Add scopes**: `.../auth/drive.readonly` (restricted) and
   `.../auth/drive.file` (non-sensitive).
3. **Clients → Create client → Android**, one per app ID and signing key:
   - `com.pdfnova.app` and `com.pdfnova.app.qa` + upload key SHA-1 `56:50:E2:D2:1B:18:00:7D:34:82:B9:02:EC:1F:73:33:4D:B0:55:BF` (Firebase creates both when the
     fingerprint is added to its Android apps; done 2026-10-12 in `pdf-nova-24819`)
   - after the first Play upload: `com.pdfnova.app` + the **Play App Signing** key SHA-1 (Play Console → Test and
     release → App integrity).
4. **Clients → Create client → Web application** (no redirect URI needed). Its client ID →
   `PDFNOVA_GOOGLE_SERVER_CLIENT_ID`. (With Firebase, use the "Web client (auto created by Google Service)".)
5. **Scope choice — default `drive.file` only since 2026-11-05 (owner's OK; was `drive.readonly` + `drive.file`):**
   - `drive.readonly` lets the browser list and import **any** file of the user's Drive. It is a **restricted** scope:
     fine for the test users of an app in Testing, but a production (public) release needs Google's OAuth verification
     **and** a restricted-scope security assessment (CASA), which takes weeks and costs money.
   - `drive.file` (always requested) is what uploads use: PDF NOVA can create files and replace files it created.
   - Default (`file`, no verification): the in-app browser only lists files PDF NOVA created / uploaded (it cannot
     browse the rest of the Drive: that would need the Google Picker, which has no Android-native API). Its header says
     so, with an "Other files" button opening the phone's file picker, where Google Drive is listed (any Drive file).
     `PDFNOVA_GOOGLE_DRIVE_SCOPE=readonly` brings back whole-Drive browsing once verification + CASA are done.
   Replacing a file PDF NOVA didn't create answers 403 → "PDF NOVA doesn't have permission" (no fake success).

### 2. Dropbox (App Console)

1. https://www.dropbox.com/developers/apps → **Create app** → *Scoped access* → *Full Dropbox* (browse everything) or
   *App folder* (only `/Apps/PDF NOVA`) → name.
2. **Permissions** tab: tick `account_info.read`, `files.metadata.read`, `files.content.read`, `files.content.write`
   → **Submit**. (Changing permissions later requires users to reconnect.)
3. **Settings** tab → OAuth 2 → **Redirect URIs**: add `com.pdfnova.app.oauth://callback` (prod) and `com.pdfnova.app.qa.oauth://callback` (QA). Allow public clients
   (PKCE) is on by default for PKCE; do **not** copy the App secret anywhere.
4. **App key** → `PDFNOVA_DROPBOX_APP_KEY`.
5. A new app is in *Development* status: up to 500 users can connect. Past that, **Apply for production** (Settings
   tab) — Dropbox reviews the app (branding, privacy policy, how the scopes are used).
   The app requests `token_access_type=offline` → a long-lived refresh token.

### 3. Microsoft OneDrive (Microsoft Entra admin center / Azure portal)

Round 9: the exact current steps are in `docs/round9/OWNER_CLOUD_AUTH.md` §5. SharePoint is no longer offered on mobile
and the app builds no SharePoint client, so only `offline_access`, `User.Read`, `Files.ReadWrite` are requested; the
SharePoint notes below are kept for the engine (`GraphClient(CloudDrive.sharePoint)`) only.

1. https://entra.microsoft.com → **App registrations → New registration**: name PDF NOVA; **Supported account
   types: "Accounts in any organizational directory and personal Microsoft accounts"** (multitenant + personal).
2. **Authentication → Add a platform → Mobile and desktop applications → Custom redirect URI**:
   `com.pdfnova.app.oauth://callback` (prod) and `com.pdfnova.app.qa.oauth://callback` (QA). **Allow public client flows: Yes.** No client secret / certificate.
   (Round 9 switched from the single-slash `:/callback` form to `://callback`, the scheme://host form both Dropbox and
   Entra accept for native apps; `CloudConfig.redirectUriFor` in `lib/core/cloud/cloud_drives.dart`.)
3. **API permissions → Add → Microsoft Graph → Delegated**: `User.Read`, `offline_access`, `Files.ReadWrite`
   (OneDrive) and, for SharePoint, `Files.ReadWrite.All` + `Sites.Read.All`. None needs admin consent by Microsoft's
   definition, **but many work/school tenants disable user consent** — then a tenant admin must click **Grant admin
   consent** (or approve the admin-consent request) before SharePoint (or even OneDrive for Business) can connect.
   Personal Microsoft accounts have no SharePoint sites (the list is empty).
4. **Overview → Application (client) ID** → `PDFNOVA_MS_CLIENT_ID`.
5. Publisher verification (Branding & properties) is recommended for multitenant apps; without it users see
   "unverified" on the consent screen and some tenants block unverified apps.

## Build

```bash
flutter build apk --flavor prod --release \
  --dart-define=PDFNOVA_GOOGLE_SERVER_CLIENT_ID=XXXX.apps.googleusercontent.com \
  --dart-define=PDFNOVA_DROPBOX_APP_KEY=xxxxxxxxxxxxxxx \
  --dart-define=PDFNOVA_MS_CLIENT_ID=00000000-0000-0000-0000-000000000000
# optional: --dart-define=PDFNOVA_GOOGLE_DRIVE_SCOPE=readonly
```
(Add the AI/account dart-defines the other docs list. QA flavor: `--flavor qa` → app ID `com.pdfnova.app.qa`, Pro
unlocked for testing, so the drives can be connected without a purchase.)

## How to verify each flow (real accounts, on a phone)

1. **No IDs** (plain build): Cloud storage → every drive says *Configuration required*; tapping explains it; nothing
   opens a browser. (Verified on the emulator, see below.)
2. **Google Drive** (test user): Connect → Google account / consent sheet → *Connected · you@gmail.com* → Browse →
   open a folder → tap a PDF → progress → it opens from the library → Cloud storage → Upload a file → choose a document →
   choose a folder → Save here → check it in drive.google.com → upload it again → *Keep both* gives "name (2).pdf",
   *Replace* updates it → Disconnect → myaccount.google.com/permissions no longer lists PDF NOVA's Drive access.
3. **Dropbox**: Connect → Dropbox login in a Custom Tab → Allow → back in the app *Connected · email* → browse / import /
   upload (Keep both → "name (1).pdf") → Disconnect → dropbox.com/account/connected_apps no longer lists it.
4. **OneDrive**: Connect → Microsoft login (personal or work) → consent → browse / import / upload, a > 4 MB PDF uses an
   upload session → Disconnect.
5. **SharePoint** (work account, consent granted): Connect → Sites list → a site → a document library → import / Save here
   (only enabled inside a library).
6. Expiry: revoke the app at the provider while connected → next browse shows *Authentication expired* → Reconnect.
7. Offline: airplane mode → browse → *Offline* message, nothing changes; Settings → Offline mode on → *Offline*.

## What was tested in this build (round 5)

- Unit tests `test/core/cloud_clients_test.dart`: every client against a local fake of the real endpoints and payloads
  (Drive v3 list/get alt=media/multipart/resumable/conflicts/403 reasons/revoke; Dropbox list_folder(+continue)/download
  with the ASCII-escaped `Dropbox-API-Arg`/upload modes/409 conflict & not_found/429/revoke; Graph root children,
  nextLink paging, 302 download without the token, small PUT with conflictBehavior, > 4 MB upload session chunks without
  the bearer token, refresh-token rotation, SharePoint sites → drives → items), token refresh on 401, refused refresh →
  grant deleted, PKCE request (client ID, redirect, scopes, `token_access_type=offline`, `select_account`) and code
  exchange **without client_secret** and with the code verifier, secure-storage round trip.
- Widget tests `test/widget/cloud_states_test.dart`: every state incl. Configuration required.
- Emulator (`integration_test/cloud_device_test.dart`, Android 15 emulator, prod debug build, 2026-10-03):
  - plain build (no client IDs): all four drives show *Configuration required* with *Learn more*; nothing connects.
  - `--dart-define=PDFNOVA_DROPBOX_APP_KEY=fakeappkey123`: Dropbox shows **Connect**, the others *Configuration
    required*. Tapping Connect sent an `ACTION_VIEW https://www.dropbox.com/…` intent to Chrome (AppAuth, seen in
    logcat). The emulator's Chrome had never been opened, so it showed its own first-run screen (Terms of Service)
    instead of the Dropbox page; it was **not** accepted, so the Dropbox authorize page itself and its query string were
    not captured on the device. Back → the drive returned to *Connect* (cancelled, no fake success).
  - The authorize request parameters (client ID, redirect URI, scopes, `token_access_type=offline`, PKCE code exchange
    without a secret) are asserted in the unit tests; `code_challenge_method=S256` is added by AppAuth-Android itself.
- **NOT tested end-to-end:** a real login, browse, import, upload or disconnect with any provider — no client IDs or
  test accounts exist yet. Those flows need the registrations above.

## What was tested in round 6

- `test/widget/cloud_flow_test.dart` — the real UI with the real **Dropbox client** over an HTTP-level fake of
  Dropbox's API (same endpoints, headers, payloads): stored grant restored → *Connected* → Browse → tap a PDF →
  downloaded with progress, imported into the library (same bytes; re-opened with Syncfusion: 2 pages, text) and
  opened → library document menu **Save to cloud drive** (the `saveToCloudDrive` wiring in
  `lib/features/files/document_actions.dart`) → folder → *Save here* → the name exists → *Keep both* (`autorename`) →
  the uploaded bytes are the library file (re-opened with Syncfusion) → browse again lists `a (1).pdf` → Disconnect
  revokes at Dropbox, the secure store is empty, the library file stays.
- `test/core/cloud_network_test.dart` — 429 + Retry-After (waits 2 s then succeeds; 120 s → reported at once),
  HTTP-date Retry-After, two retries then *busy*; a server that never answers → `timeout`; a download that stalls →
  `timeout` and no partial file; OneDrive session: chunk lost (network drop, then 500) → resent and completed; chunk
  failing 3 times → error + session cancelled; Cancel → session cancelled.
- `test/core/cloud_clients_test.dart` (25) and `test/widget/cloud_states_test.dart` (11): unchanged, green (401 →
  refresh → retry for Dropbox, Google and Graph; offline; every state).
- `test/widget/cloud_processing_mode_test.dart`: connecting a drive with Offline mode on is refused as *Offline*, no
  OAuth flow opens, Cloud processing stays off.
- Google Drive and OneDrive / SharePoint share the same base client (deadlines, retries, cancel); their own request
  shapes are covered by the fakes in `cloud_clients_test.dart`. Real accounts: still not possible (no client IDs).
