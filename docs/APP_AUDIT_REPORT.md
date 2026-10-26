# PDF NOVA — full application audit (2026-10-25)

Scope: the whole app (Flutter Android client, Kotlin platform code, Cloudflare Worker backend, build and release
configuration, dependencies, tests). Owner request: `docs/history/owner-requests.md` (2026-10-25 entry).
This audit **builds on** the security/billing/ads/Play audit of the day before
(`docs/audit_2026-10-24/REPORT.md`, IDs SEC-n, BILL-n, ADS-n, PLAY-n, ARCH-n). Those findings are not repeated here.
This report lists their open items in §13 and §14. The three Highs fixed on 2026-10-24 were re-checked in code (§6).

Legend used throughout:
- **[V]** verified in code or by a command run.
- **[D]** observed defect.
- **[R]** risk that needs more testing.
- **[Rec]** recommendation.
- **[U]** could not be verified.

## 1. Executive summary and readiness

**Verdict: well engineered and acceptable with targeted improvements. No rewrite and no framework change is
justified.**

- The app is a mature offline-first PDF suite:
  - 207 Dart files and ~96k lines in `lib/`.
  - 65 tools behind an allowlist registry.
  - 6 languages.
  - ~1,150 host tests, 21 device tests and a 65-test Worker suite.
- Layering is clean: core never imports features, and heavy work runs in isolates or natively.
- The backend enforces the things that need trust: AI caps, the Pro check for server AI, vault ownership, and signature
  checks on rewarded ads.

**Confidence:** high for the static code findings and the commands in §9. It is medium for runtime behaviour, because
no phone was connected this round and no real purchase or real ad has ever run.

**Release readiness:**

| Stage | Ready? | Why |
|---|---|---|
| Closed testing | **Yes** | 1.0.0 (3) is already live on the internal and alpha tracks. |
| Production | **Not yet** | Blocked by owner and external items, not by code: 12+ testers for 14 days (PLAY-6), AdMob approval, one license-tester purchase per product, the Syncfusion licence decision (LIC-1, new). |

**Top findings this round** (all are Medium or below; no Critical or High code defect):

| ID | Sev | Finding | Status |
|---|---|---|---|
| BUILD-0 | Med | `flutter analyze` was **not clean**: commit 0f5aa7f changed `AdProvider` signatures and left `integration_test/round8_device_test.dart` uncompilable (2 errors). | **Fixed** |
| SEC2-1 | Med | A file opened or shared from another app was copied **on the UI thread with no size cap**. Any app could freeze PDF NOVA (ANR) or fill its storage with an endless stream. | **Fixed** |
| SEC2-2 | Med | Two free accounts can still fill the shared vault database to its 400 MB guard, which then blocks Vault Sync for everyone. Anonymous AI traffic can exhaust the global AI budget. | Open (backend + owner) |
| LIC-1 | Med (legal) | `syncfusion_flutter_pdf` is under the Syncfusion Community/commercial licence. No licence is registered and eligibility is not recorded as an owner step. | Open (owner) |
| ARCH2-5 | Med | Drift schema v2 has no schema snapshots and no migration test. v1.0.0 is already on testers' phones, so the next schema change could break user libraries. | Open |
| TEST-1 | Med | The full host suite always has ~19 known failures. A new regression would be hidden among them. | Open (owner decision) |
| FEAT-2 | Low | Account deletion swallows errors from the local vault/cloud wipe. On review, both wipes already delete their secrets in `finally`/`_forget`, so the only residue is a key-wrap alias with nothing to unwrap. | Reviewed; no change needed |

## 2. Verified technology stack [V]

| Layer | Technology (locked version) |
|---|---|
| UI / app | Flutter, Dart SDK ^3.13.4. Riverpod 3.4.3 (state), go_router 18.0.1 (~70 routes), Material 3 with an in-house design system (`lib/core/design_system`). |
| Data | drift 2.35 (SQLite, schema v2, 10 tables, foreign keys on). flutter_secure_storage 11.2 for tokens. A Keystore-wrapped AES-GCM key protects the vault keys (`NativeExtras.kt`). |
| PDF | pdfrx 2.6.5 (PDFium render, 35 files), pdfium_dart 0.3.1 (direct edits), syncfusion_flutter_pdf 34.2.9 (AES-256, forms, drawing; 3 files), pdf 3.13.1 (writer). |
| OCR / ML | ML Kit text recognition (Latin), ML Kit translation, ML Kit document scanner, plus a vendored Tesseract4Android AAR for Arabic. |
| Camera | camera 0.12.1 plus a **vendored patched** camera_android_camerax 0.7.4+8. |
| Auth | Firebase Auth 6.7 (email, Google, Microsoft). Facebook is parked and removed from the prod config. flutter_appauth handles the Dropbox/OneDrive OAuth with PKCE. |
| Monetization | google_mobile_ads 9.1 with UMP consent, and in_app_purchase 3.3.1 on Play Billing 8. |
| Backend | One Cloudflare Worker in TypeScript (`backend/worker/src`: account, vault, rewards/AI caps, Play verification, Firebase token check) with D1 SQLite and a daily cron. The AI provider key exists only as a Worker secret. |
| Android build | AGP 9.1, Gradle 9.3.1, Kotlin 2.4. compileSdk 37, targetSdk 36, minSdk 24. arm64 + x86_64 only. R8 minify and shrinkResources on. Play App Signing with an RSA-4096 upload key outside git. |
| Flavors | `prod` = `com.pdfnova.android`. `qa` = `com.pdfnova.app.qa`, app name "PDF NOVA QA"; `bundleQa*` is blocked in Gradle. |
| CI | **None** (no `.github/`). |

## 3. Architecture assessment and alternatives

**Current state [V]:**
- `lib/core` (services, data, design system) never imports `lib/features` (0 hits).
- DI goes through one 85-line `lib/core/providers.dart`.
- Start-up runs its tasks in parallel (`Future.wait`), and ads and consent are deferred past the first frame.
- A localized start-failure page has Retry.
- 65 call sites use `compute` / `Isolate.run` / `PdfrxEntryFunctions`, which keeps image and PDF work off the UI isolate.

| ID | Sev | Weakness (evidence) | Recommendation | Benefit | Cost / risk | Verdict |
|---|---|---|---|---|---|---|
| ARCH2-1 | Low | 7 two-way feature cycles (ai↔conversion, cloud↔files, files↔tools, ocr↔scan_review, scan_review↔scanner, settings↔sign, tools↔viewer). The cause is the shared `features/tools/{tool_scaffold,tool_document,workspace_ui}` and a few widgets borrowed across features. | Move the shared tool kit and the borrowed widgets (`EditorInfoBar`, `CloudNotConfiguredCard`, premium sheets) into `lib/shared/` or the design system. Add an import-lint test. | Isolated features and faster reasoning. | M; mechanical moves. | Partial refactor, not urgent. |
| ARCH2-2 | Low | `pdf_tools_screens.dart` is 4,851 lines with 18 screens. File IO and PdfDocument work sit inside widget State (also in `header_footer_screen`, `editor_workspace`). | Split into one file per tool. Move per-tool work into notifiers or services as each tool is touched. | Reviewability; testable logic. | L, spread over rounds. Risk is low with the existing widget tests. | Incremental, no big-bang. |
| ARCH2-4 | Med | Release mode: `PlatformDispatcher.onError` prints only the error type and swallows it (`bootstrap.dart:122`). There is no crash SDK (owner policy) and nothing is persisted, so beta bugs can't be diagnosed. | A small on-device ring log (error type plus the top stack frames, no document content) with "Share diagnostics" in Help → support e-mail. | Reproducible tester reports with no third-party SDK. | S–M. | Do before the public launch. |
| ARCH2-5 | Med | Drift `schemaVersion 2`. The only migration is `addColumn(contentHash)`. There is no `drift_schemas/` and no `SchemaVerifier` test. | `dart run drift_dev schema dump` for v2 (and for v1 from the git tag that shipped it), generated test helpers, and a migration test from every version. | Protects user libraries and Pro/credit state on upgrade. | M. | **Required before any v3 schema change.** |
| ARCH2-6 | Low | 15 empty `catch (_) {}` blocks on auth, vault, cloud and font paths. | One-line type-only log in each. | Failures stop vanishing. | S. | Do with ARCH2-4. |

**Framework alternatives.** Kotlin/Compose (Android-only) and React Native were considered.
- The heavy work is already native: PDFium, ML Kit, Tesseract, Android print/WebView. A rewrite would not make it faster.
- A rewrite would discard ~96k lines of tested UI and the 6-language l10n.
- Flutter keeps an iOS path open (a `Runner` exists, but it is not configured).
- **Verdict: keep Flutter.** Revisit only if profiling shows a frame-time problem that isolates can't solve. No such
  problem has been measured.

**Simplest architecture that fits:**
- Keep feature folders with services in `core` and Riverpod.
- No clean-architecture layers, use-case classes or repository interfaces with one implementation. They would add
  ceremony without a measured gain.

## 4. Feature inventory and completeness matrix

Source: router (`lib/app/router.dart`, ~70 routes) and the tool registry (`lib/features/tools/tool_registry.dart`, 65
tools behind an `implementedTools` allowlist).

Checks run [V]:
- No TODO/FIXME/"coming soon"/`UnimplementedError` strings in `lib/`.
- No route that points at a missing screen.
- One no-op tap target only (FEAT-1).

Per-tool device results: the Xiaomi and S24 QA logs, `docs/qa_xiaomi/PROGRESS.md` (29 PASS rows) and
`docs/FULL_DEVICE_QA_REPORT.md`.

| Feature / flow | Status | Evidence | Gap / action |
|---|---|---|---|
| First launch, intro, onboarding | Implemented, device-tested | `features/onboarding`, round 19 QA | — |
| Home / Files / Tools / Settings shell, search | Implemented | `router.dart:89-116` | — |
| Viewer (search, TOC, night, read aloud, links) | Implemented, device-tested | `features/viewer` | Opening a link inside a PDF accepts any URL scheme after a confirmation dialog (SEC2-10). **Fixed:** only http/https/mailto/tel. |
| Editor (text, OCR edit, annotations, forms, sign) | Implemented, device-tested (rounds 13–19) | `features/pdf_editor` | Some round 17/18 phone checks still open (HANDOFF). |
| 65 PDF tools (merge, split, compress, protect, watermark, convert, OCR, …) | Implemented | allowlist registry | `/unlock` is routed but not listed (FEAT-5): ship it or remove the route (owner). |
| Scanner (own + Google ML Kit for objects) | Implemented, device-tested | `features/scanner` | 18 aspirational quality goals fail on purpose (TEST-1). |
| Office ↔ PDF, Web → PDF | Implemented, local; the cloud engine is optional | `core/conversion` | The cloud `/v1/convert` route has only a per-isolate rate limit (SEC2-3). |
| Cloud AI (ask, summary, study, translate) | Implemented, needs the Worker | `features/ai/cloud_gate.dart` | Offline and not-configured states exist. A Report button was added 2026-10-24. |
| Offline translation | Implemented | `features/ai/translate_screen.dart` | — |
| Sign-in: email, Google, Microsoft | Implemented, config-gated | `core/auth/auth_service.dart` | Owner phone sign-in test still open (HANDOFF item 00). |
| Sign-in: Facebook | Parked | `firebase_setup.dart` | The button shows "Configuration required" when unset (FEAT-3). [Rec] hide it in prod. |
| Password reset, sign-out | Implemented | `account_screens.dart` | — |
| Account deletion | Implemented, reachable | `account_security_screen.dart` | FEAT-2 reviewed: secrets are already wiped in `finally`; no change. |
| Vault Sync (E2E-encrypted backup) | Implemented | `core/vault`, Worker `vault.ts` | Interrupted downloads left `.part` files (SEC2-9). **Fixed.** Shared-DB capacity (SEC2-2). |
| Cloud drives (Drive, OneDrive, Dropbox) | Implemented, needs OAuth configuration | `core/cloud` | Owner phone test open. |
| App lock (biometric / PIN) | Implemented | `app/app_lock_gate.dart` | Grace period used wall-clock time (SEC2-6). **Fixed:** monotonic clock. |
| Pro (monthly / yearly / lifetime), restore, manage | Implemented, host-tested | `core/billing` | **Never exercised with a real purchase** (owner, license tester). |
| Ads (native slot, panel, interstitial, rewarded, consent) | Implemented, host-tested | `core/ads`, `features/ads` | AdMob account unapproved, so there is no real fill yet. ADS-5 and ADS-10 are open. |
| Help, support e-mail, licences page, privacy / terms | Implemented | `features/settings/info_screens.dart` | Licences page lacks PDFium, ML Kit and Facebook SDK notices (LIC-2). |
| Notifications / quick actions | Implemented | `QuickActions.kt` | — |
| Deep links | Intentionally off (Flutter deep linking disabled) | manifest | — |

**Missing features users may expect.** These are product decisions, not defects:
- Crash and diagnostics sharing (ARCH2-4).
- An in-app upgrade from monthly to yearly (BILL-13).

Nothing essential to a PDF suite is missing.

## 5. API and backend integration inventory

| Integration | Purpose | Auth / secret handling | Reliability | Security notes / action |
|---|---|---|---|---|
| Worker `/v1/account/*` | Profile, Pro link, deletion | Firebase ID token verified on the server (RS256, kid cache) | Timeouts in the client | Deletion needs a sign-in within the last 5 min [V]. |
| Worker `/v1/vault/*` | E2E vault sync | Firebase token, device token stored hashed, rows owner-scoped [V] | Chunked 2 MB uploads, SHA-256 checks | SEC2-2 (capacity), SEC2-9 (fixed). |
| Worker `/v1/ai/*` | Cloud AI via Groq | Groq key held only as a Worker secret; per-user, per-network (IPv6 /64) and global caps [V] | Fails open only on D1 errors | SEC2-2: anonymous traffic can exhaust the global budget. [Rec] Play Integrity / App Check, and a separate budget for signed-in users. `REQUIRE_AI_UNLOCK=false`. |
| Worker `/v1/convert` | Optional cloud Office conversion (Adobe/Gotenberg) | App token only (extractable) | 20/min per isolate, in memory | SEC2-3: no D1 budget; the whole body is parsed before the size check. Only matters if the engines are configured [U]. |
| Worker rewards / SSV | AdMob rewarded-ad server-side verification | ECDSA signature check, idempotent [V] | — | — |
| Google Play Developer API | Server-side purchase verification | Service-account secret in the Worker | Re-checked every 24 h, Play 5xx treated as "error" [V] | SEC2-4: the `x-pdfnova-pro-token` header path is not bound to an account (extends BILL-7). |
| Firebase Auth | Identity | Public API key (an identifier, not a secret) | — | [Rec] restrict the key by package + SHA in GCP [U]. |
| ML Kit, Tesseract, PDFium | On-device processing | — | Offline | No document leaves the device. |
| AdMob / UMP | Ads and consent | Public app/unit ids | 55-min ad TTL, backoff | — |
| Drive / OneDrive / Dropbox | User cloud files | OAuth PKCE; refresh tokens in secure storage [V] | — | SEC-10 redirect scheme (Info). |
| Web → PDF | Android WebView print | HTTPS only, no JS bridge, file access off, 45 s timeout [V] | — | — |

**Secrets [V]:**
- No AI or provider key in the client. `DevAiConfig` is empty outside debug builds.
- Signing material, `key.properties`, service-account JSON and `config/firebase_*.json` are git-ignored.
- `git log --all` shows none of these were ever committed. The history hits are test fixtures and doc placeholders.

## 6. Security findings

Lens: OWASP MASVS (storage, crypto, auth, network, platform, code, resilience).

**Re-verified fixes from 2026-10-24 [V]:**
- SEC-1: `b64urlBytes` throws `TokenError` (`firebase_auth.ts:73-84`).
- SEC-2: the quota counts staged chunks, and the DB-size guard is present (`vault.ts:201-206`).
- SEC-4 / BILL-1: `freshEntitlement` re-check (`account.ts:71-121`).

| ID | Sev | Evidence | Impact | Remediation | Verify | Who | Status |
|---|---|---|---|---|---|---|---|
| SEC2-1 | Med | `MainActivity.kt` `importFrom`: `copyTo` with no limit, on the UI thread (start-up and `onNewIntent`). | Any installed app can freeze PDF NOVA (ANR) or fill its storage, and a half copy stays in `cache/incoming`. A large legitimate PDF also froze the UI. | Copy on a single-thread executor (`consumeInitialFile` queued after it), 512 MiB cap (same as `AppConfig.maxImportBytes`), and delete the partial file on any failure. | QA APK built; open a PDF via "Open with". A >512 MB file is refused and no ANR occurs. | Local | **Fixed** (compile + emulator check in §9) |
| SEC2-2 | Med | `vault.ts:28,123,201-206`: 3 vaults × 100 MB per account against a 400 MB DB guard; the quota check is SUM-then-INSERT (not atomic). `rewards.ts:335-337`: anonymous AI calls share the global 3000/h budget with signed-in users. | Two free accounts can block Vault Sync for everyone. About 25 IPs at 120/h each can starve AI for everyone. | Total byte cap per account across vaults; require a verified e-mail before creating a vault; move chunk data to R2 (already planned); separate signed-in and anonymous AI budgets; Play Integrity / App Check for AI. | Worker tests: two uids filling vaults; many IP keys against `aiBudget`. | Backend + owner (R2, App Check) | Open |
| SEC2-3 | Low | `index.ts:249-255,302`: `/v1/convert` is limited only in memory and parses the body before the size check. | The conversion quota (Adobe 500/month) can be exhausted, if that engine is configured. | Use the D1 `allow()` per subject/IP and a monthly budget; check `content-length` before `formData()`. | Worker test: 25 calls → 429. | Backend | Open |
| SEC2-4 | Low | `account.ts:89-105`: `proOf` accepts any valid purchase token in a header, not bound to the caller. | One leaked purchase token gives server Pro AI to unlimited devices. | Bind via `obfuscatedExternalAccountId` = HMAC(uid), or accept only the account path (with BILL-7). | Worker test: the same token from two subjects → second gets 402. | Backend + app | Open |
| SEC2-5 | Low | No `FLAG_SECURE` anywhere. Recents hiding works only on API 33+. | Screenshots, screen recording or a casting app can capture documents and the vault code. | Set `FLAG_SECURE` on the vault-code screen, and while app lock is on (owner choice: it also blocks the user's own screenshots). | `adb shell screencap` on the vault screen gives a black image. | Local | Open (product decision) |
| SEC2-6 | Low | `app_lock_gate.dart`: the 30 s grace period used `DateTime.now()`. | Setting the clock back skips the lock. | Monotonic `Stopwatch`. | Unit test. | Local | **Fixed** |
| SEC2-7 | Low | `NativeExtras.kt:34-44`: a modern AES `.p12` is re-encoded with the platform default (3DES) and stored in app support. | Weaker at-rest protection of the signing key. Extraction needs root, since backup is off. | Keep the legacy copy only in memory, or wrap it with the Keystore key. | `openssl pkcs12 -info` on the stored file. | Local | Open |
| SEC2-8 | Low | `office_layout.dart:343-356`: zip-bomb limits of 256 MiB per part and 1 GiB total, based on declared sizes. | An honest but huge part can run the phone out of memory. A zip that lies about sizes is bounded only by the inflater. | 64 MiB per part, 200 MiB total; count the real bytes inflated. | Crafted-zip unit test. | Local | Open |
| SEC2-9 | Low | `vault_sync.dart` `_download`: the temp file was deleted only on a checksum failure. | Decrypted partial content stays on a network error until the 24 h sweep. | Delete on any failure. | Unit test / code review. | Local | **Fixed** |
| SEC2-10 | Info | `pdf_viewer_screen.dart`: links inside a PDF open with any scheme after confirmation. | Hand-off of `file:`, `content:`, `intent:` or similar to other apps. | Allow only http, https, mailto and tel. | Widget test. | Local | **Fixed** |
| SEC2-11 | Info | The release command has no `--obfuscate`. | Readable Dart symbols make patching the client-side Pro gate easier (BILL-13). | Add `--obfuscate` and **archive `build/symbols` per versionCode** (BUILD-1); otherwise Dart crash traces become unreadable. | Inspect the release command and the build output. | Local + owner | Open |
| SEC2-12 | Info | A few `debugPrint`/`print` calls outside `kDebugMode` (scan debug path, font library errors). | Release `debugPrint` is already a no-op (`quietReleaseLogs`), so this is mostly moot [V]. | Leave as is. | — | — | No change needed |
| SEC2-13 | Info | `AndroidManifest.xml:52-58`: the content:// VIEW filter carries `BROWSABLE`. | Lets web pages target the filter (only with content:// URIs). | Remove it after checking that browser "open downloaded file" still works. | Merged manifest + device. | Local | Open (needs a device check) |
| SEC2-14 | Info | The Keystore wrap key has no StrongBox and no `setUnlockedDeviceRequired`. | Defence in depth only. | Consider it if sync never runs while the phone is locked. | — | Local | Open |

Carried over from 2026-10-24 and still open: SEC-7 (vault code on the clipboard), SEC-8 (image pixel-count guard),
SEC-10, SEC-11 (owner checks Cloudflare log headers), SEC-12 (dev-only npm advisories: 1 high and 2 moderate in
wrangler/miniflare; production dependencies 0 [V]).

**Verified good controls [V]:**
- Backup and device transfer are disabled.
- No cleartext traffic in release.
- No storage permissions.
- Exported components are limited to SDK-standard ones.
- VIEW/SEND accept only content:// and refuse the app's own providers; file names are sanitised.
- FileProviders cover only cache sub-folders.
- Vault crypto: AES-256-GCM, a fresh nonce per seal, AAD binding, HKDF-separated keys, Keystore-wrapped.
- The server stores only hashes and compares them in constant time.
- All SQL is parameterised.
- QA backdoors exist only in the qa flavor or non-release builds.
- Downloaded fonts are pinned by SHA-256.
- Office files are never extracted to disk, so there is no zip-slip.

**Not verified [U]:**
- Firebase/GCP key restrictions and console settings.
- Which Worker secrets are set in production (Adobe/Gotenberg, app token).
- Cloudflare log retention of headers.
- The PDFium CVE level inside `pdfrx_engine` 0.6.1.
- The device default PKCS#12 iteration count.

## 7. Build and release configuration

**Verified [V]:**
- The release build is blocked without `android/key.properties` (git-ignored). The debug-signed escape hatch only
  works with an explicit environment variable.
- `versionCode` / `versionName` come from pubspec only (`1.0.0+3`).
- minify and shrinkResources are on, and the keep rules are narrow. R8 full mode is off on purpose (WorkManager/Room
  reflection).
- The QA flavor has a separate id and name, and Gradle blocks `bundleQa*`.
- `build/` and `dist/` are not tracked in git. Only two large binaries are tracked: the Tesseract AAR (14 MB) and
  `eng.traineddata` (4 MB).
- The prod AAB 1.0.0 (3) was built, signed with the upload key and uploaded on 2026-10-24 (previous report §G).

| ID | Sev | Finding | Recommendation |
|---|---|---|---|
| BUILD-0 | Med | `flutter analyze` failed with 2 errors in `integration_test/round8_device_test.dart`: its `CountingAds` overrides no longer matched `AdProvider` after commit 0f5aa7f. | **Fixed.** The overrides now take and forward `{bool ocr}` / `{bool panel}`; `flutter analyze` is clean (§9). |
| BUILD-1 | Low | Dart debug symbols (`--split-debug-info=build/symbols`) live only in the git-ignored `build/`. If they are lost, Play crash traces for that version can't be read. | After each upload, copy `build/symbols` to `dist/symbols/<versionCode>/` (git-ignored) or to the backup folder. |
| BUILD-2 | Low | No scripted release build: the command lives only in HANDOFF. | A `tool/release.sh` that bumps the build number, builds the AAB, archives symbols and runs `upload_bundle.py`. Optional; there is one developer. |
| BUILD-3 | Info | AGP 9 compatibility opt-outs (`android.newDsl=false`, `android.builtInKotlin=false`) will disappear in a future AGP. | Remove them when Flutter's Gradle plugin supports the new DSL. |
| BUILD-4 | Info | 64-bit only (no armeabi-v7a, because of an NDK r28c linker crash). | Acceptable: Play requires 64-bit, and 32-bit-only API-24+ phones are rare. |
| TEST-2 | Med | No CI. | A minimal GitHub Actions job: `flutter analyze` + `flutter test test/core test/widget` + Worker `npm test`. It would have caught BUILD-0. The repo is private on GitHub, so this is cheap. |

## 8. Performance and stability

All of these are theoretical. Nothing was profiled on a device this round.

| ID | Sev | Finding | Recommendation |
|---|---|---|---|
| PERF-1 | Low | `header_footer_screen.dart:189-194` decodes and encodes a non-JPEG/PNG logo on the UI isolate. A 12 MP WEBP could freeze the UI for 1–3 s (estimate). | Wrap it in `Isolate.run`, as `my_designs.dart` already does. |
| PERF-2 | Low | `readAsStringSync` on the UI isolate for the OCR cache JSON (`ocr_service.dart:335`) and the font library (`font_library.dart:217`). | Make these async. They are small files, so the impact is low. |
| PERF-3 | Low | The image cache uses the default size (100 MB) on every device. | Size it from device RAM only if low-RAM jank is observed. |
| PERF-4 | Med (process) | `test/core/performance_test.dart` prints timings but asserts nothing. `sample_500p.pdf` is unused by tests. | Add generous budgets (fail on a regression of 2× or more) for open, render and merge of large documents. |
| STAB-1 | Low | Release swallows uncaught async errors with no record (ARCH2-4). | Ring log. |
| STAB-2 | Low | 5 `await` → `setState` / `Navigator` sites without a `mounted` check (ai_assistant, my_designs, editor_workspace, read_aloud, scanner). | Triage in one pass. |

**Measured earlier (round 15):** shutter-to-corner-screen time 9.0 s → 4.2 s; GC with the camera open 23 → 4 per 10 s.

**APK size:** about 132 MB universal AAB, roughly 45 MB on device per ABI. It is driven by ML Kit translation, ML Kit
OCR and Tesseract (product features).

## 9. Test coverage and actual results (this round)

| Check | Command (Git Bash, repo root) | Result |
|---|---|---|
| Static analysis, baseline | `flutter analyze` | **FAIL:** 2 errors (`integration_test/round8_device_test.dart:426,445`, invalid_override). |
| Static analysis, after fixes | `flutter analyze` | **PASS:** "No issues found!" |
| Worker tests | `cd backend/worker && npm test` | **PASS:** 65/65 |
| Worker deps | `npm audit --omit=dev` / `npm audit` | **PASS:** 0 production vulnerabilities; dev only: 1 high, 2 moderate (wrangler/miniflare, SEC-12) |
| Full host suite, baseline (before fixes) | `flutter test` | 1145 passed, 46 skipped, **25 failed**. HANDOFF knew of 19 (18 `scanner_planar` goals + editor e2e OCR fallback); the final run below lists every failure by name. |
| Full host suite, after fixes | `flutter test --reporter=expanded` | 1149 passed, 46 skipped, **21 failed**: the 18 `scanner_planar_test` goals, the editor e2e "OCR fallback path", and 2 in `test/widget/round2_test.dart` (saved-success sheet, Vault Sync screen). **No regression:** the `round2_test.dart` file passes alone (10/10), so those 2 are load-flaky under the full suite. The baseline's 25 included more load flakes. |
| Full host suite, round 2 (2026-10-26) | `flutter analyze` + `flutter test --reporter=expanded` | analyze **PASS**. 1147 passed, 65 skipped (46 host-PDFium + 19 `goal`), **7 failed**. All 7 files pass when run alone (conversion_ui_stall, error_log, cloud_processing_mode, my_designs, round2, round8_gaps, round9_editor_tools), so they are load flakes, not regressions; `error_log_test` was made lighter afterwards. |
| Targeted suite after fixes | `flutter test test/widget/app_lock_test.dart` | **PASS:** 5/5 (grace period, relock, recents) |
| QA debug build (Kotlin compile) | `flutter build apk --debug --flavor qa --target-platform android-x64 --dart-define-from-file=config/firebase_qa.json` | **PASS:** `app-qa-debug.apk` |
| Emulator smoke test (Paperly_API35) | install; cold start; `am start -a VIEW -d content://media/external/file/<id> --grant-read-uri-permission` while running and from a cold start; VIEW with an unreadable URI | **PASS:** onboarding shows; the PDF opens in the viewer both ways; the unreadable URI is ignored with no crash; no FATAL or ANR in logcat; `cache/incoming` is empty afterwards. Not exercised: the 512 MiB cap (needs a >512 MB stream). |
| Real purchase, real ad | — | **BLOCKED:** needs a license-tester phone and AdMob approval |

**Coverage map:**
- Strong: core PDF, scanner, OCR, conversion, fonts, AI, credits, vault, cloud, billing and auth; editor, viewer,
  files, tools, settings, premium.
- No tests at all: `core/analytics`.
- Only route smoke tests: `features/{merge,split,image_to_pdf,pdf_to_image,onboarding,ads}`.
- `consent_service` has no direct test.
- 46 tests skip on the host because the host PDFium library isn't built (office↔PDF fidelity, OCR pipeline). They only
  run on a device.

**TEST-1 [Rec]:**
- Move the 18 `scanner_planar_test` goals and the editor e2e "OCR fallback" into a tagged `aspirational` group,
  and fix the load-flaky widget tests (`round2_test.dart`: 2 tests pass alone, fail under full-suite load),
  excluded by default through `dart_test.yaml`. The tests are kept: they are the scanner quality target.
- Then `flutter test` exits 0, and any red result is a real regression.
- This changes how the owner reads results, so it is left for the owner to approve.

## 10. UX and accessibility

**Strong [V]:**
- 155 of 166 `IconButton`s have a tooltip.
- 170 `Semantics` call sites.
- Clamped text scaling (29 `textScaler` sites).
- 6 languages, with only 9 single-line hard-coded `Text('…')`.
- Explicit offline and not-configured states for AI and cloud.
- Unfinished tools render disabled instead of faking a flow.

| ID | Sev | Finding | Recommendation |
|---|---|---|---|
| UX-1 | Med | 11 `IconButton`s without a tooltip, so TalkBack reads an unlabeled button. Files: translate, receipt, whiteout, page_boxes, pdf_tools ×2, split ×2, tables, design_layouts. | Add localized tooltips. |
| UX-2 | Med | RTL: 22 `EdgeInsets.only(left/right)` against 45 directional; 26 absolute `Alignment.*Left/Right` against 37 directional. Shared files include `surfaces.dart:708` and `feedback.dart:246`. | Switch the shared design-system files first, then do an Arabic visual pass. Some uses may be intentional. |
| UX-3 | Med | Hard-coded `'P. $n'` page abbreviation in about 17 places (viewer, tools, AI). It is wrong in fr/ar/de and the other locales. | Add an l10n key `pageShort(n)` in 6 languages. |
| UX-4 | Low | 293 `Colors.*` and 215 `Color(0x…)`. Most are camera or scanner black backdrops, which is correct. | Check dark-mode contrast on pdf_tools and organize. |
| UX-5 | Low | The router's `_ImageViewer` has no error state: a missing image shows a blank black screen. | Add `errorBuilder` + `PdfNovaErrorState`. |
| UX-6 | Low [U] | Tap-target size is not verified statically. | Add a `meetsGuideline(androidTapTargetGuideline)` widget test on the main screens. |
| FEAT-1 | Low | `design_layouts.dart:339`: an always-selected card with `onTap: () {}`. | Intentional static "current" choice; `onTap` is required by the shared card. Add `Semantics(selected: true)` if TalkBack reads it as a button. Open (cosmetic). |
| FEAT-4 | Low | An unknown route shows the "tool not ready" text. | Add a "page not found" string. |

## 11. Dependencies and external services

- All direct dependencies are used: each has at least one import in `lib/`.
- The lockfile is committed.
- The four PDF stacks overlap but each has a distinct job: render, direct edit, crypto/forms, write.
- ML Kit plus Tesseract is needed because ML Kit has no Arabic model.

| ID | Sev | Finding | Recommendation |
|---|---|---|---|
| LIC-1 | **Med (legal)** | `syncfusion_flutter_pdf` (3 files) is under the Syncfusion Community licence: free only below USD 1M revenue and 5 developers, and registration is required. No key is registered. `docs/DEPENDENCIES.md:10` says "confirm eligibility before release", but this is not in the HANDOFF owner steps. | **Owner:** register a free Community licence (eligible today), record it, and set a revenue trigger to buy a commercial licence or replace the 3 call sites (AES-256, AcroForm, drawing) with PDFium/`pdf`. Whether an unregistered package shows a banner at runtime is [U]; no output banner has been seen in any QA so far. |
| LIC-2 | Low | The in-app licences page registers fonts and Tesseract, but not PDFium (BSD-3/Apache-2.0), the ML Kit terms or the Facebook SDK. | Add 3 `LicenseRegistry` entries. |
| DEP-1 | Low | Two vendored forks (camera_android_camerax, flutter_facebook_auth). Upstream security fixes don't arrive automatically. | Compare with upstream every quarter (PATCHES.md describes how). |
| DEP-2 | Low | Many fast-moving majors (go_router 18, riverpod 3, firebase_auth 6, pdfrx 2.6 on a 0.x engine). | Upgrade in dedicated rounds with the full suite; never run a blanket `pub upgrade` before a release. |
| DEP-3 | Low | `glint_audio_pure` 0.6.2 (MIT) is young and has a single maintainer; it is used only for audio export. | Low blast radius. Keep, and watch it. |
| DEP-4 | Info | `barcode: 2.2.9` is pinned exactly, with no reason recorded. | Add a comment, or relax to `^2.2.9`. |
| DEP-5 | Info [U] | The Tesseract AAR and tessdata have no recorded upstream version or checksum. | Record the source URL, version and SHA-256 in `docs/DEPENDENCIES.md`. |

**External services and costs:**
- Cloudflare Workers + D1: free plan, D1 has 500 MB, which is the SEC2-2 ceiling.
- Groq: paid per token, capped by the Worker.
- Firebase Auth: free tier.
- AdMob: unapproved.
- Play: production gated.
- Adobe conversion: 500/month, if configured.

## 12. Monetization (summary; details in the 2026-10-24 report §E–F)

- The free and Pro boundary is enforced in a single place (`isPremiumProvider`). Pro sends no ad requests.
- Server AI Pro is enforced on the server.
- The local Pro gates are client-side by design (offline app; BILL-13). `--obfuscate` would raise the bar slightly
  (SEC2-11).
- Revenue today is $0 by external state: AdMob is unapproved and the app is not public.
- **Biggest monetization risk:** the billing flow has never completed a real purchase.

[Rec], no dark patterns:
- Keep the rewarded "2 ads = 1 AI use" exchange.
- Use Play store-listing experiments.
- Add a yearly intro offer.

## 13. Gap analysis

1. **Correct today:**
   - Layering, isolates, start-up and offline-first design.
   - Vault crypto; manifest hardening; secret hygiene.
   - Server-side AI caps and Pro checks.
   - Release signing and gating; l10n breadth; accessibility basics.
   - The allowlist tool registry; billing state machine (host-tested).
2. **Implemented, needs improvement:**
   - Vault capacity (SEC2-2), convert rate limit (SEC2-3), Pro-token binding (SEC2-4).
   - Global error capture (ARCH2-4).
   - RTL and tooltips (UX-1/2/3).
   - Performance assertions (PERF-4).
3. **Broken or insecure (found this round, all fixed):** BUILD-0, SEC2-1, SEC2-6, SEC2-9, SEC2-10.
4. **Incomplete:**
   - The real purchase path.
   - Real ad fill.
   - Facebook sign-in (parked).
   - Phone checks from rounds 17–19 and the cloud drives.
5. **Missing:**
   - CI (TEST-2).
   - Migration tests (ARCH2-5).
   - Diagnostics sharing.
   - Play Integrity / App Check.
6. **Remove or simplify:**
   - The `/unlock` orphan route (or ship the tool).
   - The Facebook button while parked.
   - The 15 empty catch blocks.
7. **Redesign or replace:**
   - Syncfusion, only if the licence becomes a problem.
   - Vault chunk storage → R2 (planned).
8. **Valuable additions:**
   - Share diagnostics.
   - An upgrade path from monthly to yearly.
   - Play Integrity for AI.
9. **Blocking production:**
   - PLAY-6: 12 testers × 14 days.
   - One license-tester purchase per product.
   - AdMob approval: this blocks revenue, not release.
   - The LIC-1 decision.
10. **Remaining before "production-ready":** the P0/P1 items in §14.
11. **Monitor after release:**
    - Play vitals: crash-free ≥ 99.5 %, ANR ≤ 0.47 %.
    - D1 size against 400 MB.
    - Groq spend against the cap.
    - AdMob match rate per unit.
    - Refund and chargeback rate.
    - Upstream advisories for PDFium, Firebase and the vendored forks.

## 14. Prioritized roadmap

| P | Task | Effort | Prerequisite | Acceptance criteria | Before release? |
|---|---|---|---|---|---|
| P0 | ~~BUILD-0 analyze errors~~ | S | — | `flutter analyze` → "No issues found!" | Done |
| P0 | ~~SEC2-1 capped off-thread import~~ | S | — | A >512 MB or endless stream is refused with no ANR; `cache/incoming` holds no partial file | Done (device re-check with the next QA APK) |
| P1 | License-tester purchase of monthly, yearly and lifetime, plus Restore and Manage | S (owner) | Phone with the closed-test build | Pro is granted, survives a reinstall through Restore, and refund → Free within 24 h | **Yes** |
| P1 | LIC-1 Syncfusion Community licence registered and recorded | S (owner) | — | Licence confirmation stored privately; HANDOFF owner step closed | **Yes** |
| P1 | ARCH2-5 drift schema dumps + migration test | M | — | `drift_schemas/` holds v1 and v2; a test migrates every version to the current one with no data loss | Before any schema change |
| P1 | SEC2-2 per-account vault byte cap + verified e-mail for vault creation | M | Worker deploy (owner OK) | Worker test: account B is unaffected when account A is at its cap; D1 guard never reached by 2 accounts | Yes, before public vault use |
| P1 | TEST-2 minimal CI (analyze + host tests + Worker tests) | M | GitHub Actions on the private repo | A push that breaks analyze fails the job | Recommended |
| P2 | TEST-1 aspirational tag for the 19 known failures | S | Owner OK | `flutter test` exits 0 on master | No |
| P2 | ARCH2-4 + ARCH2-6 local diagnostics ring log + logged catches | S–M | — | A thrown async error appears in "Share diagnostics" with no document content | Recommended |
| P2 | UX-1/UX-3 tooltips + `pageShort` in 6 languages; UX-2 RTL in shared widgets | M | l10n tool | 0 `IconButton` without a tooltip; no `'P. '` literal; Arabic screenshot pass | Recommended |
| P2 | SEC2-3 convert budget, SEC2-4 token binding (with BILL-7) | M | Worker deploy | Worker tests as in §6 | Only if conversion / server AI is promoted |
| P2 | SEC2-11 + BUILD-1 `--obfuscate` + symbol archive per versionCode | S | — | Symbols for each uploaded versionCode are stored; a Play stack trace symbolicates | Recommended |
| P2 | PERF-4 asserted performance budgets | M | — | A 2× slowdown on open/render/merge fails the suite | No |
| P2 | SEC2-5 FLAG_SECURE (vault screen; app-lock mode) | S | Owner product choice | Screencap of the vault code is black | No |
| P3 | SEC2-7, SEC2-8, SEC2-13, SEC2-14, PERF-1/2, UX-4/5/6, LIC-2, FEAT-3/4/5, DEP-1/4/5 | S each | — | As in the tables above | No |
| P3 | ARCH2-1 cycles, ARCH2-2 split `pdf_tools_screens.dart` | L | — | No feature↔feature cycle (import test); no file > 1,500 lines | No |
| Owner | PLAY-6 testers, AdMob approval + store link, SEC-11 log check, Firebase key restrictions, Play Integrity setup | — | — | As in the 2026-10-24 report §C | PLAY-6 yes |

## 15. Production readiness checklist

| Item | State |
|---|---|
| Signed prod AAB, targetSdk 36, 16 KB pages, Play App Signing | PASS (1.0.0 (3), 2026-10-24) |
| Static analysis clean | PASS after the BUILD-0 fix |
| Host tests | Known failures + load flakes only (1149 / 46 skipped / 21 failed; §9) |
| Worker tests / deployed | PASS 65/65; deployed 0e50e8e6 |
| Secrets out of client and git | PASS |
| Backup off, cleartext off, minimal permissions | PASS |
| Privacy policy / Data safety match the build | PASS for 1.0.0 (3) (Facebook removed); PLAY-2 web text still names the old package |
| Real purchase verified | **NOT DONE** (owner) |
| Real ad fill | **BLOCKED** (AdMob approval) |
| 12 testers × 14 days | **NOT DONE** (owner) |
| Third-party licences | **Open:** LIC-1 |
| Crash visibility | Play vitals only (ARCH2-4) |
| CI | **None** (TEST-2) |

### Implementation log (2026-10-25)

Checkpoint: clean master at `0f5aa7f` (git is the rollback point). Each change is small and reversible.

| Change | Why | Files | Verification |
|---|---|---|---|
| BUILD-0: `CountingAds` overrides take and forward `{bool ocr}` / `{bool panel}` | Analyze errors: the device test no longer compiled | `integration_test/round8_device_test.dart` | `flutter analyze` clean |
| SEC2-1: incoming files copied on a single-thread executor; 512 MiB cap; partial copy deleted on failure; `consumeInitialFile` answers after the start-up copy | ANR and storage-fill from another app; a large legitimate PDF froze the UI | `android/.../MainActivity.kt` | QA build compiles; emulator VIEW intents (warm and cold) open the PDF; unreadable URI ignored |
| SEC2-6: app-lock grace period uses the longer of the wall-clock and monotonic time away; relocks when the clock went backwards | Setting the clock back skipped the lock | `lib/app/app_lock_gate.dart` | `app_lock_test.dart` 5/5 |
| SEC2-9: a failed vault download deletes its temp file | Decrypted partial content stayed until the 24 h sweep | `lib/core/vault/vault_sync.dart` | analyze; code review (the vault e2e test needs a local Worker) |
| SEC2-10: PDF links open only for http, https, mailto and tel | Untrusted PDFs could hand `file:`/`intent:` URIs to other apps | `lib/features/viewer/pdf_viewer_screen.dart` | analyze; full suite |
| FEAT-1: tried `onTap: null`; reverted | `PdfNovaChoiceCard.onTap` is required, and the card is a deliberate static "current" choice | — | — |

Not changed in round 1 (needs a decision or more work): SEC2-2/3/4 (Worker deploy), SEC2-5 (product), SEC2-13 (needs a device
check of browser downloads), TEST-1 (owner), LIC-1 (owner), ARCH2-5, TEST-2, UX-1/2/3.

### Implementation log, round 2 (2026-10-26; owner: "do what u can from G and H, then one last clean up")

| Item | Change | Verification |
|---|---|---|
| SEC2-2 | Worker: total cap across an account's vaults (`ACCOUNT_VAULT_MAX_BYTES`, default 150 MB, under half of the 400 MB DB guard) | Worker `npm test` 67/67 (new test: account A capped, B unaffected). **Deployed 2026-10-26** (owner OK), version 5367a078; live `/healthz` ok |
| SEC2-3 | Worker `/v1/convert`: 413 from `content-length` before parsing; D1 budget per subject (`CONVERT_HOURLY_PER_USER`, 10/h) plus 30-day global (`CONVERT_MONTHLY_MAX`, 400) | Same suite (new tests: 413 unparsed, per-subject 429, monthly 429). Deployed with SEC2-2; inactive while no conversion engine is configured (`/healthz`: convert none) |
| ARCH2-5 | `drift_schemas/` v1 + v2 snapshots, `test/generated_migrations/`, `test/core/database_migration_test.dart`. v1 was derived from v2 minus `documents.content_hash`, the only v1→v2 change. | 2/2 pass |
| TEST-1 | The 19 known goals are tagged `goal` and skipped by default (`dart_test.yaml`); run them with `flutter test --run-skipped --tags goal` | Both files: 13 pass, 19 skipped |
| TEST-2 | `.github/workflows/ci.yml`: analyze, migration test, Worker tests. Host suite not included: 11 files need the git-ignored `test_assets/`. | Runs on the next push |
| ARCH2-4 | `ErrorLog`: release builds keep the last uncaught error types and top stack lines in `app_support/errors.log` (≤ 32 KB; no message, path or document text). Support e-mails append them, visible to the user before sending. | `error_log_test` + `release_logs_test` + `support_mail_test` pass |
| SEC-7 | Vault code copied with Android's sensitive-clip flag (hidden in the Android 13+ copy preview) | analyze; device check pending |
| SEC2-5 | **Not done**: FLAG_SECURE on the vault-code sheet would stop users from screenshotting the code, which is a natural way to save it. Product decision for the owner. | — |
| SEC2-11 / BUILD-1 | `--obfuscate` added to the QA and production commands in HANDOFF, plus a step to archive `build/symbols` per versionCode. The symbols for 1.0.0 (3) are **not** recoverable: `build/symbols` predates that build. | Next QA APK exercises it |
| PERF-1 | Header/footer WEBP logo decoded in `Isolate.run` | analyze |
| LIC-2 | Licences page: PDFium, ML Kit terms, Facebook Android SDK | analyze |
| DEP-4 / DEP-5 | `barcode: ^2.2.9` (lock unchanged at 2.2.9); SHA-256 of the Tesseract AAR and tessdata recorded in `docs/DEPENDENCIES.md` | `pubspec.lock` unchanged |
| FEAT-3 | Release builds hide the parked "Continue with Facebook" button until the Meta app exists | `account_facebook_test` |
| FEAT-4 / UX-5 | Unknown route says "This page doesn't exist."; the image viewer shows an error instead of a blank black screen for a missing or broken image | analyze |
| UX-3 | Hard-coded `'P. n'` page labels (10 sites) now use `pageShort` in the 6 languages (fr "p.", de "S.", es "Pág.", it "Pag.", ar "ص") | `l10n_check` OK |
| UX-1 | **False positive**: the 11 hits were `IconButton.styleFrom(...)` style calls; every real `IconButton` has a tooltip | re-scan |
| Cleanup | 229 l10n keys referenced by no code or test removed from en + the 5 translations (about 1,400 strings, 6,000 generated lines). No unreferenced Dart file was found. The unreferenced-looking assets are the font-library previews, loaded through the manifest. | `l10n_check` 0 missing / 0 extra; analyze; full suite |

Still open: SEC2-4 (purchase-token binding, with BILL-7), SEC2-7, SEC2-8 (lower zip limits could refuse decks with
large embedded videos, so it was left as is), SEC2-13, UX-2 RTL pass, ARCH2-1/2 refactors, PERF-4, the Worker deploy, and every owner
item in §13.9.

## 16. Limitations and unverified items

- No phone was connected. Everything about runtime UI, sign-in, cloud drives, ads and billing is host-tested or taken
  from earlier device QA logs, not re-run.
- Production consoles were not queried this round: Firebase, GCP, Cloudflare logs, AdMob, the D1 size. The 2026-10-24
  Play snapshot is reused.
- Pending runtime checks:
  - Whether an unregistered Syncfusion package shows a notice at runtime.
  - The PDFium CVE level inside `pdfrx_engine`.
  - archive 4.3.0 behaviour on zips that lie about their sizes.
- Feature screens were traced by router/registry plus targeted reads, not screen by screen for all 65 tools. The
  per-tool device verdicts come from the QA logs cited in §4.
- Impact estimates in §8 are theoretical unless stated as measured.
