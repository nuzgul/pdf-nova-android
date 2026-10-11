# PDF NOVA security review (round 6, 2026-10-03; round 8 pass 2026-10-07 in §8)

Scope: the whole repository (Flutter app `lib/`, Android `android/`, Cloudflare Worker `backend/worker`, reference
server `backend/src`, docs, tests). Method: pattern scans (ripgrep) for keys/tokens/private keys/`http://`/log calls,
reading the Android manifests (main, debug and the merged prodDebug manifest), the token and key storage code, the
Worker's auth code, plus tests that exercise the security-relevant behaviour (listed per finding). Device results are
from the **x86_64 Android emulator** (no physical phone was available).

Legend: **Fixed** (changed in this round, with the proof), **OK** (checked, nothing to change), **Open** (needs a change
outside this worker's files or an owner action — listed in "Residual risks").

## 1. Secrets, keys and tokens in the code and the APK

| Check | Result |
|---|---|
| Provider keys (Anthropic/OpenAI/Gemini/Groq), cloud secrets, private keys, AWS/GitHub/Slack tokens in the repo | **OK.** Scan for `AIza…`, `sk-ant/proj/live…`, `gsk_…`, `ghp_…`, `xox[bp]-`, `AKIA…`, `BEGIN … PRIVATE KEY`, `client_secret=…` outside build output: one hit, `backend/worker/test/play.test.ts` — a key **generated at test run time** and wrapped in a PEM template. Nothing else. |
| Play upload keystore + passwords | **OK.** `android/key.properties` and `*.jks` exist only on the build PC, are git-ignored (`.gitignore` 54-56, `android/.gitignore`) and are read by Gradle at signing time; they are never bundled. |
| Worker secrets | **OK.** `npx wrangler secret list` for `pdf-nova-api` → `[]` (no secret is set yet; `GROQ_API_KEY`, `PLAY_SERVICE_ACCOUNT_JSON`, `PLAY_PACKAGE_NAME`, Adobe/Gotenberg credentials are Worker secrets when the owner sets them, never files). `.env*` and `**/.dev.vars` are git-ignored. |
| Values compiled into the APK by design | **OK, not secrets.** Firebase Web API key / app id / project id / sender id, Google **Web** OAuth client id, Dropbox **App key**, Microsoft **client id**, the API base URL, test AdMob ids. These identify public clients; the Firebase key is restricted by package name + SHA-1 in Google Cloud; Dropbox and Microsoft use PKCE public clients (no client secret exists in the app — asserted by `test/core/cloud_clients_test.dart`: the code exchange body has no `client_secret`). `PDFNOVA_APP_TOKEN` (optional) is extractable and documented as "not authentication". |
| Developer AI key (`PDFNOVA_DEV_AI_KEY`, `lib/core/ai/ai_transports.dart`) | **OK for release / QA, Open for profile.** `DevAiConfig.key = kReleaseMode ? '' : String.fromEnvironment(...)`. Proof that a release build cannot carry it: the same constant pattern compiled with `dart compile aot-snapshot -DPDFNOVA_DEV_AI_KEY=sk-ant-PROBESECRET-123` (product mode, like `flutter build --release`, which the QA APK also is) → 0 occurrences of the value in the snapshot; the JIT/debug run of the same file sees the key (22 chars). A **profile** build (`kReleaseMode == false`) would keep it → change requested: `kDebugMode ? String.fromEnvironment(...) : ''` (file owned by the AI worker). |
| Firebase Auth emulator switch (`PDFNOVA_FIREBASE_AUTH_EMULATOR`) | **OK.** Honoured only when `!kReleaseMode` (`lib/core/auth/firebase_setup.dart`). |
| Pro bypass | **OK.** `AppConfig.qaPro = appFlavor == 'qa'` (compile-time); the qa flavor has its own application id `com.pdfnova.app.qa` and Gradle refuses to bundle it for Play (`android/app/build.gradle.kts` 109-111). Account Pro only after the Worker verified the Play purchase with Google (`accountProProvider`, `backend/worker/src/play.ts`). |

## 2. Logs

| Check | Result |
|---|---|
| Tokens, passwords, document text in app logs | **OK** in the account / cloud / vault code: errors log only exception types or HTTP status (`OAuthTokens.toString()` prints the account only — test in `cloud_clients_test.dart`; `VaultHttpError.toString()` prints the status only). |
| `lib/core/vault/vault_sync.dart` "state unreadable" log | **Fixed:** was an un-gated `debugPrint('$e')` (could print an app path); now `kDebugMode` only and the exception type only. |
| Un-gated `debugPrint` in the scanner (`scan_session.dart` 244, 268; `scanner_screen.dart` 225) | **Open (low).** They print a staging-folder path, page corner coordinates and frame sizes — no document content — but `debugPrint` also prints in release (logcat). Requested: wrap in `if (kDebugMode)`. |
| Worker logs | **OK.** `backend/worker/src/index.ts` logs method, path, status and duration only (never bodies, tokens, document text). |

## 3. Network

| Check | Result |
|---|---|
| Cleartext HTTP | **OK.** Release manifest `android:usesCleartextTraffic="false"`; only the **debug** manifest overlay allows cleartext (local test backends such as `http://10.0.2.2:8787`). Every production endpoint in `lib/` is `https://` (the `http://` hits are XML namespaces and licence URLs). |
| Timeouts / no eternal spinners (SPEC 24) on account, cloud and vault paths | **Fixed.** Drive clients: 30 s for API calls, uploads 2 min + size at 32 KB/s, 60 s idle limit inside downloads, `CloudErrorKind.timeout` with its own message; 429/503 honour `Retry-After` (≤ 30 s, twice) else "busy, try again"; OneDrive upload-session chunks retried ×3 and the session cancelled on failure or Cancel (`test/core/cloud_network_test.dart`). Account API: 20 s headers + 30 s body. Vault API: 60 s JSON / 120 s chunks, one forced ID-token refresh on 401, back-off 30 s → 15 min. |

## 4. Android surface

| Check | Result |
|---|---|
| Permissions vs use | **OK.** `CAMERA` (scanner, asked in context), `INTERNET` + `ACCESS_NETWORK_STATE` (cloud features, ads, billing), `com.android.vending.BILLING`, `AD_ID` + AdServices (Mobile Ads SDK, consent via UMP), `WAKE_LOCK` (WorkManager from the ads SDK), `USE_BIOMETRIC` / `USE_FINGERPRINT` (App lock, local_auth),
`READ_GSERVICES` (Google Play services libraries). Checked in the merged manifest of the 2026-10-03 prodDebug build
(`com.pdfnova.app`). Stripped with `tools:node="remove"`: `RECORD_AUDIO`, `READ/WRITE_EXTERNAL_STORAGE`, `FOREGROUND_SERVICE`. No storage or `MANAGE_EXTERNAL_STORAGE`. |
| Exported components (merged manifest, `com.pdfnova.app` prodDebug, 2026-10-03) | **OK.** `MainActivity` (launcher; `VIEW` restricted to `content://` PDFs; `SEND` PDFs), AppAuth `RedirectUriReceiverActivity` (OAuth redirect `com.pdfnova.app.oauth://callback`, QA `com.pdfnova.app.qa.oauth://callback` since round 9; a stolen code is useless without the PKCE verifier), Firebase `GenericIdpActivity` / `RecaptchaActivity` (Firebase's own OAuth return), and system components protected by `BIND_JOB_SERVICE` / `DUMP` / Google's revocation permission. Content providers are all `exported="false"`. |
| FileProvider paths | **OK.** Only plugin providers: share_plus (`cache/share_plus/` only) and printing; not exported, per-share `grantUriPermissions`. |
| Backup / device transfer | **OK, small Open.** `allowBackup="false"`, `fullBackupContent="false"`, `dataExtractionRules` exclude `root/file/database/sharedpref/external` for cloud backup **and** device transfer → the library, the DB, the Firebase session (shared prefs), the secure-storage blobs and the vault state never leave the device. Not listed: the device-protected `device_*` domains (nothing is stored there today) — adding them is requested as belt-and-braces. |

## 5. Data at rest on the device

| Secret | Where | Protection |
|---|---|---|
| PDF NOVA account session (Firebase refresh token) | Firebase SDK, app-private shared prefs | App sandbox + Android file-based encryption; excluded from backup; revoked by Firebase on password change / account deletion. |
| Firebase ID token (1 h) | Memory | Sent only as `Authorization: Bearer` to the Worker over HTTPS. |
| Password | Nowhere | Typed into an obscured field and sent straight to Firebase; never stored or logged. |
| Dropbox / Microsoft access + refresh tokens | `flutter_secure_storage` 11 (Android Keystore-backed encryption) | Never in the settings DB or logs; deleted on disconnect, on refused refresh and on account deletion. |
| Google Drive | Google Play services | The app gets 1 h access tokens only; no refresh token on the device. |
| Vault Sync key + device session token | `<app support>/vault/state.json`, each wrapped with an AES-256-GCM key that lives in the **Android Keystore** (`NativeExtras.kt`) | Device test: `integration_test/round2_device_test.dart` + `account_device_test.dart`. Forgotten on "Turn off" and on account deletion. |
| Temporary document copies | `cache/work/**` (managed, purged ≥ 24 h, docs/TEMP_FILE_POLICY.md) | **Fixed:** cloud downloads used `cache/cloud_dl` (not purged if the app was killed mid-import) → now `cache/work/cloud_dl`. Vault downloads were already in `work/`. Partial downloads are deleted on error/cancel. |

## 6. Accounts and the Worker

| Check | Result |
|---|---|
| ID token verification | **OK.** RS256 against Google's securetoken JWKS (cached per `Cache-Control`, unknown `kid` → at most one refetch a minute), `aud`/`iss` = project, `exp`/`iat`/`auth_time` with 60 s skew, `sub` ≤ 128 chars (`test/firebase_auth.test.ts`). |
| Auth emulator tokens (unsigned, `alg: none`) | **Fixed/guarded.** Accepted only when the Worker var `FIREBASE_AUTH_EMULATOR_HOST` is set **and** the request arrived on `localhost / 127.0.0.1 / 10.0.2.2 / [::1]` — a deployed Worker is reached through its public hostname, so it can never accept them even if the var were set by mistake (`test/vault.test.ts` "Auth emulator tokens…": public hostname → 401, var missing → 401, wrong audience → 401). |
| Vault Sync bound to the account | **Fixed.** Every vault route needs the Firebase ID token **and** the device token (`X-Vault-Token`); a vault belongs to the account that created it (`vaults.owner_uid`): other accounts get 403 even with the right vault code or a stolen device token; an account owns ≤ 3 vaults; deleting the account deletes its vaults (`test/vault.test.ts`, host E2E in `test/core/vault_sync_test.dart` against `wrangler dev` + Firebase Auth emulator). |
| Account deletion | **Fixed.** Re-authentication → `DELETE /v1/account/me` (the Worker refuses it unless the token's `auth_time` is ≤ 5 min old: `recent_login_required`; the app asks for a fresh token after re-authenticating) (entitlement, prefs, owned vaults with devices/items/chunks) → Firebase user deleted (revokes refresh tokens) → this device's vault keys/session forgotten and every cloud-drive grant revoked + deleted; documents untouched (`lib/features/account/account_security_screen.dart` `deleteAccountEverywhere`). Device run (emulator, `integration_test/account_device_test.dart`): change password → delete through the dialog with the new password → server rows gone, password refused afterwards, vault keys gone, `Local.pdf` still there. |
| Vault Sync end-to-end encryption claim | **OK — the claim is true.** The vault key is created on a device and only travels inside the vault code (device to device, never to the server). The server stores SHA-256 of a derived auth key, AES-256-GCM ciphertext chunks and encrypted metadata (name, folder, tags, hash). It cannot decrypt. It does see: the owner uid, vault id, device names, item counts and sizes, chunk counts, timestamps. |

## 7. Residual risks / open items

1. ~~Dev AI key kept in profile builds~~ — **closed**: `DevAiConfig` now reads it only under `kDebugMode`.
2. ~~Un-gated scanner `debugPrint`s in release logcat~~ — **closed** in round 8 (§8): release builds silence `debugPrint`.
3. ~~`device_*` domains missing from the backup rules~~ — **closed** in round 8 (§8).
4. No per-IP / per-account rate limiting on `/v1/vault/*` and `/v1/account/*` beyond Cloudflare's defaults; add a
   Cloudflare rate-limiting rule (dashboard) before a public launch. Vault storage is D1 (5 GB per Cloudflare account,
   1 GiB per vault, 200 MiB per document); production volume needs R2 (owner's card).
5. Firebase App Check / Play Integrity is not enforced: anyone with a Firebase account of the project can call the
   Worker's account/vault routes for **their own** uid (no cross-account access). Enable App Check before launch.
6. Losing every device **and** the vault code means the vault cannot be decrypted (by design of E2EE).
7. The Worker build with the account-bound vault is **not deployed** yet (deploy was refused by the session's
   permission policy); the live Worker still runs the previous vault code (device token only). The additive D1
   migration (`vaults.owner_uid`, account tables) is already applied.
8. ~~(round 8) A zip bomb in a DOCX/XLSX/PPTX the user picks can exhaust memory: OOXML parts are inflated in memory with
   no size cap (`ooxml.dart`, `office_layout.dart`). Local crash only (no code execution, no data leak).~~ **Closed
   2026-10-10**: `ooxmlUnzip` checks the declared part sizes before inflating (256 MB per part, 1 GB total; test in
   `test/core/ooxml_test.dart`).
9. (round 8) Android 12 and older: the recent-apps snapshot of a locked app relies on the lock gate's Flutter cover
   (drawn when the app goes inactive); Android 13+ uses `setRecentsScreenshotEnabled(false)` (§8). `FLAG_SECURE` would
   cover older versions too but also blocks the user's own screenshots, so it is not applied.
10. (round 8) Web → PDF: cookies set by captured pages stay in the app's WebView cookie store (shared with the ads
    SDK's WebViews). Privacy, not a leak to other apps.
11. (round 8) Android library vulnerabilities (Play services, Firebase, ML Kit, CameraX, AppCompat, Tesseract4Android)
    were not scanned here; Play Console's SDK Index warnings cover the Google ones at upload.

## 8. Round 8 pass (#67, 2026-10-07)

Re-checked against this baseline: the merged manifest of the 2026-10-07 `qaRelease` build, the Kotlin sources,
`lib/` and `android/` pattern scans, the app lock, and the dependency tree. Tests: `test/core/android_security_test.dart`
(source manifests + backup rules + incoming-file guard), `test/core/release_logs_test.dart`, `test/widget/app_lock_test.dart`.

| Area | Result |
|---|---|
| Backup / device transfer | **Fixed.** `data_extraction_rules.xml` also excludes `device_root`, `device_file`, `device_database`, `device_sharedpref` in both sections (whole domains, no includes); `allowBackup` / `fullBackupContent` stay `false`. Tokens (Firebase prefs, secure-storage blobs), the vault state, the DB and caches never leave the device. |
| Exported components, deep links | **OK + 1 fix.** Exported in the merged manifest: `MainActivity` (launcher; `VIEW` content:// PDFs; `SEND` PDFs), AppAuth `RedirectUriReceiverActivity` (`com.pdfnova.app[.qa].oauth`), Firebase `GenericIdpActivity` / `RecaptchaActivity`, and system-permission-protected WorkManager / ProfileInstaller / Google sign-in revocation components. No http(s) deep links or App Links. `QuickActionsReceiver` is not exported. **Fixed:** an incoming `content://` URI served by PDF NOVA's **own** providers (the share_plus / printing FileProviders, not exported) is refused (`MainActivity.isOwnProvider`): before, another app could make PDF NOVA copy and open its own cached files. Emulator (API 35, debug QA): `am start VIEW content://com.pdfnova.app.qa.flutter.share_provider/cache/probe.pdf` → nothing copied; a MediaStore `content://media/…` URI granted by the shell → still imported. `BROWSABLE` stays on the content:// `VIEW` filter: a web page cannot serve content://, and dropping it could hide PDF NOVA from a browser's "open downloaded PDF" chooser. The quick-actions extra (whitelisted tool ids) only opens a tool screen; accepted. |
| Facebook login (round 12) | **OK.** One more exported component: `com.facebook.CustomTabActivity`, `VIEW` + `BROWSABLE` on the app's own `fb<app id>` scheme only (no host, no web link; a dead `pdfnova-facebook-unset` scheme when no id is built in, never the Facebook app's own `fb`), required for the browser login return. The SDK starts only on the first Facebook call: init provider removed, AutoInit / AutoLogAppEvents / AdvertiserIDCollection off. App id + client token are public identifiers from dart-defines; the Meta App secret lives only in the Firebase console. Guarded by test/core/android_security_test.dart. |
| FileProvider | **OK.** Only plugin providers, not exported, per-URI grants: printing → `cache/share/` (unused: `Printing.sharePdf` is never called), share_plus → `cache/share_plus/` (purged by the temp-file manager). PDF NOVA declares none. |
| Network security config | **OK.** `usesCleartextTraffic="false"` in the main manifest; only the debug overlay allows http (local test backends). With `targetSdk 36` the defaults already trust system CAs only (no user-installed CAs). No `network_security_config.xml` is added: it would only restate these defaults and, once present, would silently override the debug overlay. The WebView follows the same cleartext policy. |
| WebView | **OK.** Only Web → PDF (`MainActivity.webToPdf`): URL from `parseWebUrl` (https only), JavaScript on but no JS bridge, file and content access off, no `WebChromeClient` (no permission prompts, file chooser or pop-ups), no URL override (an `intent://` link in a page cannot start an app), Safe Browsing and "never allow mixed content" are the platform defaults; the WebView is destroyed after printing. The Mobile Ads SDK's WebViews are Google's. |
| Logs | **Fixed.** Release builds call `quietReleaseLogs()` (`lib/app/bootstrap.dart`): `debugPrint` prints nothing — PDF NOVA's own logs (the scanner paths of item 2), the plugins' and FlutterError's error dumps; uncaught async errors print their type only. `developer.log` is a no-op in release (no VM service). The Kotlin code logs nothing; the printing plugin logs only "Unable to delete temporary file". |
| Hard-coded secrets | **OK.** Rescan of `lib/`, `android/`, `config/`, `third_party/`: the only hit is the Firebase **Web** API key in the git-ignored `config/firebase_*.json` (a public client identifier, restricted by package + SHA-1). No client secret, AI key or password in the APK (§1). |
| Temp files | **OK.** Unchanged (§5, docs/TEMP_FILE_POLICY.md). The printing plugin's Web → PDF temp file is deleted right after `onSuccess`, which reads it synchronously. |
| Biometric lock | **OK + 1 fix.** Locked from the first frame (settings load before `runApp`), relock after 30 s away, covered on `inactive`, no touches or screen-reader focus reach the app underneath, "Open with" / share / quick actions open under the lock screen, `persistAcrossBackgrounding` keeps the prompt. **Fixed:** with the lock on, Android 13+ takes no recent-apps snapshot (`setRecentsScreenshotEnabled(false)` through `PlatformBridge.hideInRecents`, set at start and whenever the setting changes): the Flutter cover could be drawn after the system took the snapshot. Emulator: the app starts with the lock on and the call made, no error; the recent-apps card itself still needs a look on a phone (the emulator's keyguard PIN was not typed by the agent). |
| Malicious PDF / Office | **OK, 1 residual (item 8).** PDFium chromium/7811 (May 2026) through pdfrx 2.6.5; the `xml` package resolves no external or DTD entities (no XXE, no billion laughs); PDF links open only after a confirm dialog that shows the full URL, in an external app. |
| Dependencies | **OK.** `flutter pub outdated --show-all`: direct dependencies are at their latest versions except patch releases (drift 2.35.1, go_router 18.0.2, share_plus 13.3.1, url_launcher 6.3.3, wakelock_plus 1.8.1, xml 7.1.0) and syncfusion_flutter_pdf 35 (major, held). OSV.dev batch query of all 210 hosted packages at their locked versions (ecosystem Pub): **0 known advisories** (query checked against `http 0.13.0` → GHSA-4rgh-jx4f-qfcq). Bundled natives: SQLite 3.53.4 (sqlite3 3.5.2), PDFium chromium/7811. Android libraries: item 11. |
| API auth, server rate limits | Unchanged: residual items 4, 5 and 7 (owner / Cloudflare / Firebase console work). |

## 9. Rounds 9–11 pass (2026-10-10, light)

Diff since be066e7 (115 files in `lib/` + `android/`) scanned for cleartext URLs, secrets, exported components,
WebView flags and logs: no finding. New `debugPrint`s (font library, Add Text, scanner, page numbers) are silenced in
release by `quietReleaseLogs()` (§8). Font downloads: 260 faces, all `https://`, each pinned by SHA-256 + size (cap
15 MB), a damaged cache file is fetched again; custom font import is validated before use (`parseFontFile`: size,
sfnt magic, table bounds, restricted fsType; tests in `test/core/font_library_test.dart`). Scanner / text QA
diagnostics only with `kDebugMode || appFlavor == 'qa'` (`AppConfig.qaDiagnostics`). Worker: hourly AI caps in D1 per
account / guest (else HMAC of the IP) and a global budget (`aiBudget`, rewards.ts; `AI_HOURLY_PER_USER` 30,
`AI_HOURLY_GLOBAL` 3000) — deployed 2026-10-10 (Worker version e3477ce8). Still open: residual items 4 (Cloudflare
rate-limit rule for vault / account routes), 5 (App Check), 11.

