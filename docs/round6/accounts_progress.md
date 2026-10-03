# accounts worker — round 6 progress log

## Plan
- [x] A1 worker: Firebase Auth emulator tokens accepted only with FIREBASE_AUTH_EMULATOR_HOST var AND a local hostname (wrangler dev)
- [x] A2 worker vault: account required (Authorization: Bearer <Firebase ID token>, device token in X-Vault-Token), vaults.owner_uid, 403 wrong account
- [x] A3 worker DELETE /v1/account/me also erases the account's vaults
- [x] A4 additive D1 migration remote: vault_account_migration.sql (owner_uid) + account_schema.sql (tables were missing remotely) → 6 tables
- [x] A5 node tests (vault+account routes, emulator-token guard)
- [!] A6 wrangler deploy DENIED by the permission classifier (production deploy) → requested from orchestrator; dry-run bundles OK (56.66 KiB)
- [x] B1-B3 app VaultApi/VaultSync: account token, signedOut phase, offline-mode pause, provider wiring
- [x] B4 vault_screen: sign-in required state (+ strings)
- [x] B5 vault tests: host E2E vs wrangler dev --local + Auth emulator tokens; unit tests
- [x] C1 account: delete = Firebase user + server rows (+vaults) + local tokens (vault keys, drive grants); edit name
- [x] C2 device test (emulator-5554): create/sign-in/out/reset/edit name/delete + session restore + worker /me + vault on device
- [x] D1 cloud network: timeouts, 429 Retry-After retry, Graph chunk retry + session cleanup
- [x] D2 cloud tests: 401 refresh, 429, offline, partial upload failure, timeout; save-to-cloud from document menu
- [x] E item 5 test: Cloud Processing <=> Offline Mode; sign-in/drive/vault don't turn Cloud Processing on
- [x] F security audit + docs/SECURITY.md (+ dev AI key guard)
- [x] G docs + tool_status_accounts.md

## Log
- A1-A3,A5 done: firebase_auth.ts emulatorAllowed()+alg none only when var+local host; account.ts claimsOf exported, DELETE /me erases owned vaults;
  vault.ts: every route needs Firebase ID token (Authorization) + device token in X-Vault-Token, owner_uid, wrong_account 403,
  device_revoked 401, vault_limit 3/account, legacy vaults claimed by first account. Proof: backend/worker/test/vault.test.ts (7 tests),
  npm test 33/33 green.
- B1-B5 done: vault_api.dart (Authorization=Firebase ID token, X-Vault-Token=device; refresh once; typed errors deviceRevoked/accountRequired/wrongAccount/vaultLimit; timeouts 60/120 s),
  vault_sync.dart (signedOut phase, blocked=Offline mode pause, paused getter), vault_library.dart provider (auth token, offline-mode, re-run on sign-in/out),
  vault_screen.dart (sign-in gate, config-required, turn off while signed out, new error texts). Strings s_accounts_1.py (10 keys x 6).
  Tests: test/core/vault_account_test.dart 4/4 (mock server); test/core/vault_sync_test.dart E2E PASSED against wrangler dev --local :8787
  (FIREBASE_PROJECT_ID=demo-pdfnova + emulator var) with real Firebase Auth emulator tokens: 2 devices same account, intruder account 403,
  revoke, account deletion → removed + local docs kept.
- Remote D1: vault_account_migration.sql + account_schema.sql applied (additive). Live worker still OLD code until deploy.
- Running: wrangler dev :8787 (bg task b5npxn99q, persist r6/wr). Auth emulator :9099 left over from r5 (pid 19500) — reused; stop at end.
- C1 done: auth_service.dart updateDisplayName + network error kinds; account_security_screen.dart deleteAccountEverywhere (re-auth → server rows incl. vaults → Firebase user → vault keys forgotten → every drive disconnected; documents untouched), Edit name tile, delete dialog lists local effects; account_api.dart body timeout. analyze clean. Device proof pending (C2).
- D1 done: cloud_client_base.dart deadlines (30 s API, upload 2 min + size/32 KB/s, 60 s download idle), 429/503 Retry-After (≤30 s, 2 retries) else rateLimited, new CloudErrorKind.timeout (+ cloudErrTimeout string); graph_client.dart chunk retry ×3 (offline/timeout/5xx) + DELETE session on failure/cancel; google revoke timeout.
- D2 done: test/core/cloud_network_test.dart 7/7 (429 Retry-After, HTTP date, two retries, hang→timeout, stalled download → timeout + no partial file, chunk lost → resent, chunk keeps failing → session cancelled, cancel → session cancelled);
  test/widget/cloud_flow_test.dart 1/1: real DropboxClient over HTTP fake: restore grant → browse → import a.pdf (bytes identical, Syncfusion 2 pages + text) → opened → document menu "Save to cloud drive" → folder → Save here → conflict → Keep both (autorename) → uploaded bytes = library file (Syncfusion text) → refresh lists "a (1).pdf" → disconnect revokes + secure store empty + local doc kept.
  cloud_clients_test 25 + cloud_states_test 11 green. FOUND (not mine): PdfNovaThumbPlaceholder 44x52 overflows 5 px in document menu (surfaces.dart:475) → request.
- Device run 1 (16:11-16:26, emulator-5554): ALL PASSED phase 1 (create, verify, sign out, wrong pw, reset, sign in, Google cred, split signed out,
  server /me via local Worker, edit name, vault via screen + Keystore, device2 decrypt + PDFium text, delete via UI, device2 removed,
  restore prepared) + phase 2 restore (same uid, sheet, server /me). Shots r6/acct_dev/run1/shots. Local D1: 0 rows for deleted uid.
- After run 1: Worker DELETE /v1/account/me requires auth_time <= 300 s (node test), app forces a fresh token for it; vaultUsage plural
  (s_accounts_2.py); change-password step added to device test.
- Device run 2: FAILED at change password: my controller dispose right after showDialog (dialog still animating) → "TextEditingController
  used after being disposed". Reverted (bug found by the device test, never shipped). Run 3 pending.
- E done: test/widget/cloud_processing_mode_test.dart 2/2. F: docs/SECURITY.md written; fixes: cloud downloads → work/cloud_dl, vault log gated.
- G: ACCOUNTS/VAULT_SYNC/CLOUD_STORAGE/PRIVACY updated; tool_status_accounts.md written. Host tests 69/69 green (incl. vault E2E), node 34/34.
- Run 3: VmServiceDisappearedException at load (emulator flake right after boot). Run 4 (16:48-16:57): BOTH PHASES PASSED incl. change
  password + delete with the Worker's recent-login rule. Shots r6/acct_dev/shots. GeneratedPluginRegistrant removed by the script.
- Cleanup: wrangler dev (mine, :8787) stopped; stale r5 wrangler dev (:8799, it hot-reloaded my edits) + r5 Firebase Auth emulator (:9099,
  reused) stopped; Gradle daemon stopped; emulator killed by the script; lock released.
- Removed stale FeatureFlags.enableCloudStorage (unused, said "provider interfaces only"); settings_screen.dart class comment updated.
- FINAL: node 34/34; host 79/79 (incl. vault E2E vs local Worker + emulator tokens); format + analyze clean on all touched files.
