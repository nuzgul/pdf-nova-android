# PDF NOVA — production audit and optimization (2026-11-05)

Branch `claude/android-production-audit-release-6313df` (from master 3be104c = build 1.0.0+12). Delta audit: the app
was fully audited on 2026-10-24 (`docs/audit_2026-10-24/REPORT.md`), 2026-10-25 (`docs/APP_AUDIT_REPORT.md`) and
2026-10-26 (round 2); this pass re-checked the code (not the docs) and the 81 commits since. Request: the owner's
"Universal Android app production audit" prompt (`docs/history/owner-requests.md`, 2026-11-05).

## 1. App identity
| | |
|---|---|
| App | PDF NOVA — PDF reader, scanner, editor, OCR, Office↔PDF, AI document assistant |
| Ids | Play `com.pdfnova.android` (prod flavor), QA `com.pdfnova.app.qa`; Dart package `pdf_nova`; 1.0.0+12 |
| Stack | Flutter 3.47.7 / Dart 3.13, Riverpod 3, go_router, drift (SQLite), PDFium (pdfrx / pdfium_dart), Syncfusion PDF, ML Kit (OCR, translation, document scanner), Tesseract, CameraX (vendored) |
| Android | minSdk 24, targetSdk 36 (Play requirement since 2026-08-31), compileSdk 37, AGP 9.1.0, Kotlin 2.4.0, R8 + resource shrinking, arm64 + x86_64 |
| Backend | Cloudflare Worker `pdf-nova-api` (AI via Groq / Workers AI, conversion, Vault Sync E2EE blobs in D1, accounts, AdMob SSV, events), Firebase Auth + App Check (Play Integrity) |
| Monetization | Free with ads (AdMob: interstitial, native, rewarded with SSV) + Pro: `pdf_nova_pro_monthly` ($2.99), `pdf_nova_pro_yearly` ($19.99, 7-day trial offer), `pdf_nova_pro_lifetime` ($39.99) |
| Users | general consumers 18+, 6 languages (en, fr, ar, es, de, it) |
| Tests | 1,267 host tests (unit / widget / e2e), drift migration test, Worker 75 tests, device integration suites |

## 2. Initial assessment
Mature, well-engineered codebase; no rewrite or architectural change justified. Production is blocked by
external / owner items, not by code (see §10). Code health: `flutter analyze` clean, no unimported Dart file, every
dependency used, no TODO/placeholder screens, no leftover "paperly" branding in the app, ad sample ids gated to
dev/QA builds, no committed secrets (history searched).

## 3. Cleanup
Nothing needed removing: the 2026-10-14 and 2026-10-26 clean-ups already removed dead code, 229 unused l10n keys
and scratch files. Re-checked: unimported files 0, unused dependencies 0, test-only deps in `dependencies` 0, release
`debugPrint` silenced globally (`bootstrap.dart:140`), Kotlin has no `Log.*`. Left as is (low value, documented):
one 2-line scanner debug helper (`detectionMasks`, debug view), public helpers used only in their own file, legacy AGP
opt-out flags in `android/gradle.properties` (R8 full mode off on purpose: WorkManager/Room crash), tracked
`docs/round6/scratch` notes.

## 4. Security
OWASP MASVS review of the manifest, intent import, WebView, PDF links, vault crypto (AES-256-GCM, HKDF, Keystore-wrapped
keys), OAuth (PKCE, no client secret), app lock, logging, XML/zip parsing, and every Worker route. No Critical / High.

Fixed in this pass:
| ID | Sev | Fix |
|---|---|---|
| SEC3-1 | Medium (latent) | Worker `APP_CHECK_APP_IDS` (= the Play app's Firebase app id): when App Check is enforced, a token minted from a QA build's fixed debug token no longer passes; monitor mode logs `invalid:foreign_app`. |
| SEC3-5 | Low | `/v1/ai/*` and `/v1/events` accept only `application/json`: a web page can no longer make visitors' browsers send "simple" cross-site POSTs that spend per-IP AI allowance / the shared hourly AI budget or inflate counters. The app already sends JSON. |
| SEC3-2 | Low | Plain-text files pushed by another app ("Open with" / Share) are refused above 10 MiB before being read (was: read whole on the UI isolate up to 512 MiB → OOM). |
| SEC3-6 | Info | Each incoming file is copied into its own cache folder: two imports with the same name can't overwrite or delete each other. |

Still open (accepted / owner decisions; unchanged since the last audit unless noted):
- SEC2-2 AI part: anonymous and signed-in users share one global hourly AI budget — mitigated by per-IP caps and now
  SEC3-5; fully closed by enforcing App Check (`APP_CHECK_ENFORCE` "true") once builds ≤ 9 are rare.
- SEC3-3 (= SEC2-8, wider exposure): OOXML zip-bomb guard trusts declared sizes (256 MiB/part, 1 GiB total); another
  app can now push a crafted .docx. Worst case: the app's process is killed (no data loss). Lowering the caps risks
  refusing real decks with embedded media; revisit with a streaming inflate if it shows in vitals.
- SEC2-4: one leaked purchase token gives server-side Pro AI on any device (bind with `obfuscatedAccountId`).
- SEC2-5: no FLAG_SECURE (product decision: screenshots of documents allowed).
- SEC3-4: `BROWSABLE` on the document VIEW filters (device check needed before removing).
- SEC3-7: App Check tokens replayable for their 1 h TTL (limited-use tokens for AI once enforcing).
Residual risk is never zero: client-side Pro gates are by design (server-side AI checks Play itself).

## 5. Performance
Baseline (measured earlier, Honor BRP-NX1, Android 16, profile build, `integration_test/perf_budget_test.dart`,
2026-10-27): open 150-page PDF 131 ms, first render 37 ms, merge 2×150 pages 554 ms, peak RSS 313 MB. Scanner
(round 15, emulator A/B): shutter → corner screen 9.0 s → 4.2 s. Compress raster levels stop early (was ~80 s on a
101-page text PDF). This pass: no hot path changed. APK size: 89.3 MB arm64 release APK (§9). Not measured (no free device:
the shared emulator was in use by another project, no phone on USB): cold/warm start, a cheap 2–4 GB phone — still the
roadmap's open performance item. No new optimisation was made without a measurement showing a bottleneck.

## 6. Features and UX
Paywall: a free-trial card now says when the first charge happens ("Charged … when the trial ends unless you cancel
before in Google Play", 6 languages) — Play subscription-policy offer terms. Known open UX items (from the
2026-10-31 store capture): ES AI summary titles the quarterly report "Contrato"; truncated tool labels in es/de/it.

## 7. Product recommendations
Inventory and competitor research: `docs/research/feature-gap-2026-10.md` (Acrobat, CamScanner, WPS, Xodo, Simple
Design, iLovePDF). Its top 5 items (open Office files, layout-keeping translation, magic eraser, audio summary,
Lens-replacement pack, cited AI answers) shipped in round 20. Remaining candidates, ranked:
| # | Improvement | Value | Complexity / risk | Cost | Monetization |
|---|---|---|---|---|---|
| 1 | Auto-detect form fields on flat / scanned forms (tap to fill) | high (admin, school forms) | M, phone-only | none | Free detection, Pro AI autofill |
| 2 | Share as link / QR (expiring, password) | growth loop | M, needs R2 + abuse controls | R2 storage | Free small, Pro larger |
| 3 | Handwriting → text via AI vision | students | M, AI cost | per call | Pro / rewarded |
| 4 | Low-memory phone performance pass | retention on cheap phones | S–M, needs a device | none | indirect |
| 5 | Fix es/de/it truncations + ES summary title | store / first impression | S | none | indirect |

**Strategy: C — add nothing before launch.** The app already has more features than most competitors; the launch is
gated by the 12-tester × 14-day closed test, AdMob approval and Play listing link, not by features. Do 4 and 5 during
the closed test; consider 1 (strategy B-style, building on the existing OCR / form tools) after launch metrics.

## 8. Google Play
Verified via the Play API (read-only `tool/play/console_snapshot.py`, 2026-11-05): internal + alpha (closed) =
versionCode 12, production empty, alpha in 177 countries + rest of world; products monthly / yearly (base plans
ACTIVE, grace 7 d / 14 d) and lifetime ACTIVE; contact support@pdf-nova.com, website pdf-nova.com. Release config:
targetSdk 36 OK, Play Billing Library 8.0.0 (≥ 7 required), signing from `key.properties` (upload key SHA-1
56:50:E2…55:BF), Play App Signing on, 64-bit only, 16 KB page size ready (§9). Console UI (read in Chrome after the
merge, hanoonlabs account): policy status "no issue detected"; App content: every declaration done; pre-launch report:
none generated yet; Android vitals: "data not available" (too few users); 2 testers opted in to the closed test;
account banner: declare trader status by February 2027 (Play removes the developer's apps otherwise). Data safety,
App activity: only "App interactions" is declared.
Data safety vs real behaviour — owner decision (legal declaration, not changed):
- AI questions typed by the user (Ask PDF, chat, Study) go to the Worker → Groq / Workers AI: add App activity →
  "Other user-generated content" (collected, processed ephemerally, optional, App functionality).
- Vault Sync keeps end-to-end-encrypted copies on the server (not ephemeral; Play exempts E2EE data — note it).
- Optional: Diagnostics also collected by the developer when the user sends a support mail with the error log.
Ads policy — owner decisions (kept as the owner set them): an interstitial before EVERY user-started OCR (no gap /
cap, owner 2026-10-15) and the session interstitial after ~15 s of use (round 8). AdMob may treat "an ad before each
action" as disruptive; suggested: at least the 30 s gap for OCR repeats and a first-session exemption.

## 9. Tests and build (this pass)
- `flutter analyze`: no issues (406 s, before and after the fixes).
- Full host suite AFTER the fixes (39 min): **1201 passed / 65 skipped (`goal` quality targets + fixture-gated) / 3
  failed** — `my_designs_test` (known load flake), `show_in_folder_test`, `tool_done_restart_test`; all three files pass
  alone (8/8), so no regression. Baseline before the fixes: 1197 / 65 / 5 when the 50-min cap cut it (`round3_test`
  flakes; passes alone). Targeted after the fixes: incoming files, premium screen, round3, ooxml — 35/35.
- Worker: `npm test` 75/75; `npm audit --omit=dev` 0 vulnerabilities.
- Release build: `flutter build apk --release --flavor prod --target-platform android-arm64 --obfuscate` (prod config)
  OK in 22 min: 89.3 MB arm64 APK (Play delivers ~46 MB per device from the AAB); package com.pdfnova.android,
  versionCode 12, targetSdk 36; signed with the upload key (SHA-1 56:50:E2…55:BF); `zipalign -c -P 16` OK and all 14
  `.so` have LOAD alignment ≥ 16 KB (**16 KB page-size ready**). Merged permissions: INTERNET, ACCESS_NETWORK_STATE,
  CAMERA, POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, USE_BIOMETRIC/FINGERPRINT, BILLING, WAKE_LOCK + ads SDK ids
  (AD_ID, ADSERVICES_*) — no storage, contacts, location, audio or foreground-service permission. Not uploaded.
- Physical device: S24 FE (owner 2026-11-05: "use S24 instead of honor"; QA APK 1.0.0-qa (12) from master, `--user 0`): Open with .txt → PDF PASS, .docx → PDF PASS, 11.5 MB .txt refused with "too large" PASS, two imports of one name kept apart ("(2)", "(3)") PASS, OCR edit of a scanned PDF (recognise → edit a line → save as new PDF) PASS. Not checkable on QA (always Pro, package not on Play): paywall trial line → widget test only, check on the next Play build. Found + FIXED (branch `claude/txt-bidi-fix`, checked on the S24): text → PDF flipped every line holding Arabic to RTL, so an Arabic word in a Latin line was drawn at the line start; the first strong letter now decides and Arabic runs are shaped in place (all text → PDF exports).

## 10. Remaining blockers (GO / NO-GO)
**NO-GO for production today**, for external reasons only:
| Sev | Item | Owner |
|---|---|---|
| BLOCKER | Closed test: 12+ testers opted in for 14 days in a row (list cut to 1 tester on 2026-11-04) | owner |
| DONE | Physical-device pass on the S24 FE (imports, size cap, OCR edits); left: paywall trial line + ads flow on the next Play build | — |
| DONE | Text → PDF: Arabic inside a Latin line drawn at the line start (bidi) — fixed, checked on the S24 | — |
| HIGH | AdMob account approval + link to the Play listing (needs the app public) — until then Free users see no ads | owner / Google |
| DONE | Data safety: "Other user-generated content" added and sent for review (2026-11-05) | — |
| DONE | Google Drive switched to the `drive.file` scope by default (no verification / CASA); ships in build 14 | — |
| HIGH | Declare trader status in Play Console (deadline February 2027): owner picks trader / non-trader | owner |
| DONE | Worker deployed 2026-11-05 (SEC3-1 / SEC3-5; live 415 on text/plain); next: enforce App Check when `appcheck=ok` dominates | owner OK |
| MEDIUM | Syncfusion Community licence (LIC-1), Dropbox "Apply for production", payout bank account | owner |
| DONE | Ads: 30 s gap for OCR interstitials + no interstitial in the first session (owner OK 2026-11-05); ships in build 14 | — |
| LOW | Measured cheap-phone performance pass | later |
Engineering side: GO for the closed test — no known code blocker.
