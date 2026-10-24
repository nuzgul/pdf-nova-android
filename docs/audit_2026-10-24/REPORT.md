# PDF NOVA — full audit, 2026-10-24 (branch `claude/app-audit-optimization-df8878`)

Request: `OWNER_REQUEST.md` (full text). Method: verified backup → 5 parallel read-only audits (billing, ads, security,
Play/release, architecture) → fixes in 5 committed stages → targeted tests per stage → full regression + release build.
Nothing was published or changed in a console. The Worker was deployed after the owner's OK (2026-10-24, version 0e50e8e6).

## A. Executive summary
- **Before:** a mature, well-layered Flutter app (200 files / 96k lines, analyze clean, ~1130 host tests) whose server
  had two High holes (AI caps bypassable with a junk token; one free account could fill the shared D1 database and
  break every write), a refunded Lifetime kept account Pro forever, Restore could grant Pro for an unpaid order, the
  consent form killed ads for a whole session if read > 15 s, and the prod build ships a Facebook button that the
  privacy policy / Data safety do not disclose.
- **After (code):** all High/Medium code findings fixed except the ones listed as open below; Worker 65/65 tests,
  app targeted suites green (results in §G). **Release readiness:** code-side ready for the next closed-test build
  (Worker fixes are live); production is blocked by owner items (12+ testers × 14 days, AdMob approval, the
  Facebook decision, a real test purchase).
- **Architecture:** appropriate; no rewrite or framework migration justified. **Security:** Highs fixed and live (Worker
  0e50e8e6). **Monetization:** ads earn $0 today (AdMob account unapproved, app not public); billing works in code
  but no real purchase has been made yet.

## B. Architecture verdict
Flutter + Riverpod 3 + go_router + drift fits the product (offline-first PDF suite; heavy work on device). Layering is
clean (core never imports features; DI through `lib/core/providers.dart`; DB overridable in 35 tests). Weak spots, none
blocking: `pdf_tools_screens.dart` 4,851 lines (split per screen), 7 two-way feature imports around `features/tools`,
no CI, no drift schema snapshot / migration test (schema v2; add before v3), release errors invisible except Play
vitals (no crash SDK by policy). Improved this round: start-up failure no longer hangs on the splash; release logs the
type of framework errors.

## C. Findings and remediation (status = after this round)
IDs: BILL billing · ADS ads · SEC security · PLAY Play/release · ARCH architecture. "Host" = automated test on the PC.

| ID | Finding | Sev | Action taken | Verification | Status |
|---|---|---|---|---|---|
| SEC-1 | Bearer token with a non-base64 signature threw a DOMException past `TokenError`; `aiBudget` failed open → per-user and global AI caps skipped (Groq bill) | High | `b64urlBytes` throws `TokenError`; `aiBudget` treats an unreadable token as anonymous, fails open only on D1 errors | Worker test "unreadable token counts as anonymous" | Fixed, deployed |
| SEC-2 | Vault quota ignored staged (never-committed) uploads; 1 GiB/vault × 3 > D1 free-plan 500 MB; a full D1 breaks accounts, rewards, purchases for everyone | High | Quota counts all stored chunks; uploads refused when D1 `size_after` ≥ `VAULT_DB_MAX_BYTES` (400 MB); default vault quota 100 MB; daily cron purges abandoned uploads | Worker test (quota, DB guard, purge) | Fixed, deployed |
| BILL-1 / SEC-4 | Account entitlement written once at link time: a refunded Lifetime / revoked sub stayed Pro on every device; renewals not picked up | High | `freshEntitlement`: re-asks Play when the answer is > 24 h old or the period ended; Play outage keeps the row | Worker tests (refund → rejected, outage → kept, renewal → extended) | Fixed, deployed |
| PLAY-1 | Prod AAB 1.0.0 (2) carries the Facebook app id + client token (from `config/firebase_prod.json`) → "Continue with Facebook" visible, but privacy policy, Data safety and HANDOFF say Facebook is parked / not used | High (policy) | Owner "do all of that": the two Facebook keys moved out of `config/firebase_prod.json` into the git-ignored `config/firebase_prod.facebook-parked.json` (restore when the Meta app is live and disclosed) | 1.0.0 (3) manifest: ApplicationId `fb`, ClientToken empty (placeholders) | Fixed (1.0.0 (3)) |
| ADS-1 | Consent form inside a 15 s timeout → EEA/UK users reading longer got no ads all session | Med | Only the info request is time-boxed; the form is awaited; concurrent runs share one | Ads widget/unit suites | Fixed |
| ADS-2 | Test devices registered after `MobileAds.initialize`; requests allowed before init (QA phone could request a real unit untagged) | Med | Request configuration before init; `canRequestAds` requires init | Ads suites | Fixed |
| ADS-3 | "No ad → free pass" (owner choice 2026-10-24) also triggers for ad-blocker / DNS-blocking users: unlimited free operations | Med (revenue) | Owner "do all of that": a load that fails with a network error (device blocks Google's ad servers) gets 3 document + 1 AI passes a rolling day; AdMob with nothing to serve stays unlimited; busy = no pass | `rewards_flow_test` (2 new tests) | Fixed |
| ADS-4 | Preloaded ads never expired (Google: 1 h) → stale ad fails to show → free pass / lost impression | Med | 55 min TTL on rewarded + interstitial, reload | analyze; SDK path not unit-testable | Fixed (device check pending) |
| ADS-5 | Interstitial opens instantly under the finger after a tab tap / Done | Med (policy) | None (needs UX decision + device check) | — | Open |
| ADS-7 | No backoff after a failed interstitial load; late loads leaked | Low | 1 min backoff; late loads disposed | analyze | Fixed |
| ADS-8 | No production measurement: analytics are debug-only; one native unit for two placements, one interstitial unit for three rules | Med | Separate AdMob units per placement (owner "do what u recommend"): native panel `/8499086823` and interstitial before OCR `/3522218621` created in AdMob and wired (`AdIds.panelId` / `ocrInterstitialId`, fallback to the shared unit); no new SDK | `monetization_coordinator_test` (OCR uses its own unit), ads suites 58 pass | Fixed in code (ships in the next build) |
| ADS-9 | Pro-through-account user on a new device could see consent / an ad before the server answered | Low | Start waits ≤ 5 s for the account check when signed in | `app_start_ads_test` | Fixed |
| ADS-10 | Panel Close button sits on the AdChoices corner; slot ad 8 dp above the tab dock | Low | None (needs a visual check on the phone) | — | Open |
| ADS-11 | "Ad privacy choices" could stay hidden all session (status read before consent info) | Low | Waits for this launch's consent info | `ad_privacy_row_test` | Fixed |
| ADS-13 | SSV parsed fields after the signature; reward nonce lost if the app dies mid-ad | Low | Only the signed part is parsed (server). Nonce persistence open | Worker suite | Partly fixed |
| ADS-14 | `-PadmobAppId=` could put the test app id in a prod build; unused `rewardedEnabled`; stale comment | Info | None | — | Open |
| BILL-2 | Manage subscription opened `package=com.pdfnova.app` (another developer's app) | Med | `com.pdfnova.android` | analyze | Fixed |
| BILL-3 | Restore used the plugin's `restorePurchases`, which marks every purchase "restored" — an unpaid pending one became Pro | Med | Restore = `refresh()` (settled purchases only) | `entitlement_state_test` | Fixed |
| BILL-4 | Restore error left the paywall on "Processing…", unhandled async error | Med | try/catch → `failed` | `entitlement_state_test` | Fixed |
| BILL-5 | Paywall offered plans to users Pro through their account (pay twice) | Med | Active card when `isPremiumProvider` | `premium_screen_test` | Fixed |
| BILL-6 | Play returning no products showed "Purchases open as soon as PDF NOVA is on Google Play" (now false) with no retry | Low | Honest text (6 languages) + Try again | `premium_screen_test` | Fixed |
| BILL-7 | Purchases not bound to the account (`obfuscatedAccountId`) | Low | None | — | Open |
| BILL-8 | Lifetime subject to the 14-day offline grace | Low | Declined: the existing anti-tamper test requires it | — | Won't fix (by design) |
| BILL-9 | Paywall showed Restore to guests (owner rule round 19: signed-in only) | Low | Hidden for guests | `premium_screen_test` | Fixed |
| BILL-10 | A Play 5xx fell through to the products check → "rejected"; a failed re-link downgraded a verified row | Low | 5xx/429 = error; error never downgrades | Worker test | Fixed, deployed |
| BILL-11 | `PLAY_PACKAGE_NAME` secret value cannot be read back (docs disagreed) | ? | Docs fixed; owner re-set the secret 2026-10-24 (`wrangler secret put`, 19-character value = com.pdfnova.android) | Live: fake purchase token on /v1/ai/study → 402 "pro required" (gate active, token not trusted); the service account gets 400 "Invalid Value" for com.pdfnova.android (package accessible) vs 401 for com.pdfnova.app. End-to-end with a real token still needs a license-tester purchase | Fixed (real-purchase check pending) |
| BILL-12 | `completePurchase` attempted on pending purchases | Info | Skipped | `entitlement_state_test` | Fixed |
| BILL-13 | Local Pro gates are client-side (offline app, by design); no in-app monthly → yearly/lifetime upgrade | Info | None | — | Open (product) |
| SEC-3 | AI caps per subject only: fresh guest tokens (10/h/IP) and IPv6 /64 rotation multiplied them | Med | Extra per-network cap (120/h); IPv6 keyed by /64 everywhere | Worker tests | Fixed, deployed; `REQUIRE_AI_UNLOCK` + App Check still open |
| SEC-5 | Account deletion left rewarded-ad rows keyed by the uid | Low | Deleted too | Worker test | Fixed, deployed |
| SEC-6 | Guest tokens never expired | Low | 30 days (app renews on 401) | Worker test | Fixed, deployed |
| SEC-7 | Vault code copied to the clipboard as plain text | Low | None (needs native `EXTRA_IS_SENSITIVE`) | — | Open |
| SEC-8 | No pixel-count guard before decoding user images (OOM crash, local only) | Low | None | — | Open |
| SEC-9 | SSV read parameters after the signature | Info | Fixed with ADS-13 | Worker suite | Fixed, deployed |
| SEC-10 | Prod OAuth redirect scheme still `com.pdfnova.app.oauth` (PKCE makes it safe) | Info | None (needs Entra/Dropbox redirect changes) | — | Open |
| SEC-11 | Workers logs may keep request headers (tokens) | Info | None | Check one log entry in Cloudflare | Open — owner check |
| SEC-12 | `npm audit`: 4 high in dev tooling (wrangler's sharp / undici) | Low | `npm audit fix` → 1 high + 2 moderate left (undici inside miniflare); production deps: 0 | `npm audit` | Partly fixed |
| PLAY-2 | Privacy policy §1 names package `com.pdfnova.app` | Med | None (web repo) | — | Open — web |
| PLAY-3 | No in-app reporting of AI output (Play AI-generated content policy) | Med | "Report" on AI answers / summaries / study sets → e-mail to support with the answer | analyze + `support_mail_test` | Fixed (device check pending) |
| PLAY-4 | CameraX declares `android.hardware.camera.any` required → camera-less devices excluded | Med | Declared not required with `tools:replace` (a plain `required="false"` lost the merge — caught by inspecting the first build) | Packaged prodRelease manifest: `required="false"` | Fixed |
| PLAY-5 | Upload script cannot stage a rollout or halt it | Med | `--fraction`, `--halt` | Argument checks run; not run against production | Fixed (unexercised) |
| PLAY-6 | Production access needs ≥ 12 testers opted in 14 days in a row; 11 today | Med | None | — | Open — owner |
| PLAY-7 | Zero-tap sign-in restoration (Restore Credentials) required from April 2027 | Med (future) | None | — | Open (plan before 2027-04) |
| PLAY-8 | Listing claims certificate signing (phone-untested) and PDF/A archiving (not a certified validator); screenshots from the Pro QA build | Low | None | — | Open — owner wording |
| PLAY-9/10 | Doc drift (RELEASING / PLAY_STORE_READINESS / PRIVACY); Data safety rows cite only AdMob's disclosure | Low | None | — | Open |
| ARCH-1 | A start-up exception left the user on the splash forever | Med | Localized "PDF NOVA couldn't start" page with Try again | analyze | Fixed (device check pending) |
| ARCH-2 | Release builds silently drop framework errors | Med | Error type printed in release | analyze | Fixed |
| ARCH-4/5/6/7 | God file, feature cycles, no CI, no migration test | Med/Low | None | — | Open (§H) |

## D. Google Play Console (verified via the Play Developer API, read-only: `tool/play/console_snapshot.py`)
| Setting | Verified state | Recommended | Done this round | Remaining manual action |
|---|---|---|---|---|
| App id / signing | `com.pdfnova.android`, Play App Signing, upload key RSA 4096 (outside git) | keep | — | — |
| Tracks | internal + alpha (closed) = versionCode 2 "1.0.0", completed; alpha 177 countries + rest of world; production empty | closed test → production with staged rollout | rollout tooling | ≥ 12 testers × 14 days, then apply for production |
| Listings | en-US, fr-FR, ar, de-DE, es-ES, es-419, it-IT; titles ≤ 30 | keep; soften cert-sign / PDF/A claims; Free-build screenshots | — | owner wording |
| Contact | support@pdf-nova.com, https://pdf-nova.com | keep | — | — |
| Products | `pdf_nova_pro_monthly` (P1M, grace P7D) ACTIVE, `pdf_nova_pro_yearly` (P1Y, grace P14D) ACTIVE, `pdf_nova_pro_lifetime` option `lifetime` ACTIVE | keep | — | one license-tester purchase of each |
| Target SDK / 16 KB | targetSdk 36 (required since 2026-08-31); all 28 `.so` 16 KB-aligned | keep | — | — |
| Data safety / privacy | ads + Advertising ID declared; Facebook (Meta) not declared but in the prod build | match the build | — | **PLAY-1 decision** |
| Android vitals | not readable (service account lacks the reporting scope) | read in Console | — | owner |
| AdMob link | impossible until the app is public | link after production | — | owner |

## E. Advertising
AdMob (google_mobile_ads 9.1), UMP consent, 4 real units in the hanoonlabs account (unapproved → no fill), SSV on the
Worker. Placements: native slot (Home/Files/Tools), compact native panel (timed), interstitial (session rule, count
rule, before every OCR), rewarded (3 operations; 2 ads = 1 AI use). Pro: no request at all (single `_mayRequest` gate).
Improved: consent timing, test-device order, ad expiry, failure backoff, leaks, Pro-via-account at start, privacy row.
Gaps: no placement-level measurement (separate units needed), free-pass abuse (owner decision), tab-tap interstitial
timing, AdChoices placement. Revenue today: $0 — not a code problem.

## F. Pro and billing
Play Billing 8 via in_app_purchase; products above; source of truth = Play (cached 14 days offline), plus the account's
server-verified entitlement (now re-checked daily). Pending → "awaiting payment", acknowledged only when paid; restore
now reads settled purchases; refunds / expiry → Free (content kept). **Not yet tested with a real (license-tester)
purchase** — that test also proves the `PLAY_PACKAGE_NAME` secret.

## G. Testing results (commands run this round, Git Bash, worktree root)
| Check | Command | Result |
|---|---|---|
| Static analysis (baseline + final) | `flutter analyze` | PASS — "No issues found!" both times |
| Worker tests | `cd backend/worker && npm test` | PASS — 65/65 (56 before; 9 new regression tests) |
| Worker bundle | `npx wrangler deploy --dry-run` | PASS — 78 KiB |
| Worker deploy (owner OK) | `npm test && npx wrangler deploy` | PASS — 65/65, version 0e50e8e6, cron `23 3 * * *` |
| Live checks | `GET /healthz`; `GET /v1/account/me` with a real-kid token and signature "A" | PASS — `{"ok":true,…}`; 401 invalid_token (before the fix: 502 / AI caps skipped) |
| Worker dependencies | `npm audit --omit=dev` / `npm audit` | PASS — 0 prod; dev 4 high → 1 high + 2 moderate (undici in miniflare) |
| Billing suites | `flutter test test/core/entitlement_state_test.dart test/widget/premium_screen_test.dart test/core/billing_test.dart test/widget/round19_test.dart` | PASS — 41 |
| Ads suites | `flutter test test/widget/app_start_ads_test.dart test/widget/ad_slot_test.dart test/widget/ai_ad_gate_test.dart test/widget/tool_monetization_test.dart test/widget/ad_privacy_row_test.dart test/core/monetization_coordinator_test.dart test/core/rewards_flow_test.dart` | PASS — 56 |
| Full host suite | `flutter test` | 1084 passed / 47 skipped / 48 failed — the worktree lacked the git-ignored `test_assets/` and `test/fixtures/test_signer*.p12` |
| Failing files rerun with those fixtures | `flutter test` on the 10 files | 99 passed / 19 failed = the 18 known `scanner_planar_test` goals + the known editor e2e "OCR fallback path" (both listed in HANDOFF before this round). **No failure in a changed area** |
| Play configuration | `python tool/play/console_snapshot.py` | PASS (read-only); vitals BLOCKED (service account lacks the reporting scope) |
| Live D1 size / tables | `npx wrangler d1 info pdfnova-vault` | BLOCKED — production read refused by the session's permission policy; owner can run it |
| Release bundle | production command in `docs/HANDOFF.md` (`flutter build appbundle --release --flavor prod --target-platform android-arm64,android-x64 …`) | PASS — `build/app/outputs/bundle/prodRelease/app-prod-release.aab` (132 MB, from ae5fa5c): package com.pdfnova.android, 1.0.0 (2), min 24 / target 36, signed CN=PDF NOVA SHA-1 56:50:E2…55:BF (upload key), 28 native libs (arm64 + x86_64), camera.any optional. Validation only: versionCode 2 is already on Play, the next upload needs +3 |
| Manifest security test | `flutter test test/**/android_security_test.dart` | PASS — 5 |
| Device / emulator | — | NOT TESTED this round (Report button, start-failure page, consent timing, ad expiry need the next QA APK on the phone) |
| Real purchase / real ad | — | BLOCKED — needs a license tester on a phone / AdMob approval |

## H. Revenue roadmap (ranked; all hypotheses until measured)
1. **AdMob approval + store link** (owner; impact: ads go from $0 to live; cost: none; measure: AdMob report).
2. **Production access** (12+ testers × 14 days) then staged rollout 1 % → 10 % → 100 % with `--fraction`.
3. **One license-tester purchase per product** (proves billing end to end; zero cost).
4. **Separate ad units per placement** (`native_slot`, `native_panel`, `interstitial_flow`, `interstitial_ocr`): AdMob then
   reports requests / match rate / eCPM per placement with no new SDK. Small code change once units exist.
5. **Free-pass cap** once ads fill (ADS-3): protects rewarded revenue and Pro conversion from ad-blocker users.
6. **Paywall / listing experiments without code**: Play Console store-listing experiments; subscription offers (e.g. a
   yearly intro price) — one variable at a time, primary metric = Pro conversion, guardrail = 7-day retention.
7. **Retention**: Play vitals crash-free ≥ 99.5 % gate on each rollout step; fix ADS-5/10 to avoid accidental-click flags.
Baseline today: 0 installs outside testers, $0 ad revenue, 0 purchases — every number after launch is new data.

## I. Files changed (5 commits on top of f9f45f6)
- `backend/worker/src/{firebase_auth,rewards,account,play,vault,limits,index}.ts`, `wrangler.jsonc` (cron), tests — SEC/BILL fixes.
- `lib/core/billing/entitlement_service.dart`, `lib/features/premium/premium_screen.dart`, l10n `proStoreSoon` — BILL fixes.
- `lib/core/ads/{consent_service,ad_provider}.dart`, `lib/app/app.dart` — ADS fixes.
- `lib/app/bootstrap.dart`, `lib/core/utilities/support_mail.dart`, `lib/features/ai/{ai_assistant_screen,ai_layouts,study_screen}.dart`,
  3 new strings × 6 languages (`tool/l10n/*_audit.json`), `AndroidManifest.xml` — ARCH-1/2, PLAY-3/4.
- `tool/play/upload_bundle.py` (staged rollout / halt), `tool/play/console_snapshot.py` (new, read-only snapshot), `docs/ACCOUNTS.md`.
- `android/app/src/main/AndroidManifest.xml` second commit: `tools:replace` for camera.any. Docs: this folder, HANDOFF, owner-requests.

## J. Recovery and deployment
- Backup: `C:\Users\NazGouL\backups\pdf-nova\2026-10-24-audit\` — `pdf-nova-all-refs.bundle` (all refs, verified),
  `private-config\` (git-ignored build values; private), `RESTORE.txt` (commands). Rollback of this branch:
  `git reset --hard f9f45f6`.
- Worker: deployed 2026-10-24 (0e50e8e6). Roll back if needed: `npx wrangler rollback` in `backend/worker`.
- Next closed-test build: bump `version:` in pubspec to `1.0.0+3`, production command in `docs/HANDOFF.md`, then
  `python tool/play/upload_bundle.py dist/<aab> alpha docs/play/release_notes/<notes>.json`.

## Follow-up the same day (owner: "REMAINING WORK and Your decisions do all of that")
- Worker deployed (0e50e8e6) and checked live. Branch fast-forwarded into master and pushed (`7b56e17`, then the docs).
- Facebook out of the prod build (PLAY-1); blocked-ad free passes capped (ADS-3).
- Version 1.0.0+3: `dist/PDF-NOVA-1.0.0-3-prod.aab` (versionCode 3, upload-key signature), uploaded with
  `tool/play/upload_bundle.py` to internal (live) and alpha (closed test, Google review); notes in 6 languages
  (`docs/play/release_notes/1.0.0-3.json`). Emulator smoke test of the QA build passed.
- AdMob (hanoonlabs, checked in Chrome): account "pas encore approuvé", payment profile complete, store link waits
  for the public app — nothing more can be done until Google approves.
- Not possible from here: license-tester purchases (no phone connected; the emulator has no Play Store), a 12th tester
  (needs a real person's e-mail), re-setting `PLAY_PACKAGE_NAME` (secret writes refused by the permission policy).

## K. Final status
| Workstream | Status | Why |
|---|---|---|
| Architecture | PASS | Assessed; analyze clean; no migration justified; ARCH-1/2 fixed; ARCH-4/5/6/7 open (maintainability, not defects) |
| Security | PASS | Both Highs + the refund hole fixed, Worker tests 65/65, deployed 2026-10-24 (0e50e8e6) and the token fix checked live; SEC-7/8/10/11 open (Low/Info) |
| Core functionality | PASS (host + emulator smoke) | Full suite: only the 19 known failures; QA 1.0.0 (3) on the emulator: cold start, onboarding, Home, profile sheet, no app error in logcat; no phone run |
| Advertising | BLOCKED | Integration fixes host-tested; real ads cannot fill until AdMob approves the account and the app is public |
| Pro billing | BLOCKED | Purchase / restore / refund logic host-tested and server re-check in place; no real license-tester purchase yet |
| Google Play configuration | BLOCKED | Verified via API: listings, products OK; 1.0.0 (3) uploaded to internal (live) and closed testing (Google review); Facebook removed from the prod build; still needs a 12th tester (PLAY-6) |
| Release build | PASS | Signed prod AAB built and inspected (§G) |
