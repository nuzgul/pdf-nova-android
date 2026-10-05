# PDF NOVA Vault Sync

End-to-end encrypted sync of the library between a user's devices, on the user's **PDF NOVA account**. The server
stores ciphertext only. (Not the cloud drives: those are Google Drive / Dropbox / OneDrive, docs/CLOUD_STORAGE.md.)

## Account (round 6)

- Every Vault request carries two credentials: the signed-in account's Firebase ID token (`Authorization: Bearer`,
  verified by the Worker exactly like the account routes, docs/ACCOUNTS.md) and the device's session token
  (`X-Vault-Token`). An expired ID token is refreshed once and the request retried.
- A vault belongs to the account that created it (`vaults.owner_uid`). Another account gets **403 wrong_account** even
  with the right vault code or a stolen device token. A vault made before accounts existed is claimed by the first
  account that uses it. An account owns at most 3 vaults (`vault_limit`).
- Signed out (or the session ended): the vault stays set up on the device (keys + offline queue kept) but nothing is
  sent; the screen and Settings say **Sign in required** and offer Sign in (or "Configuration required" when the build
  has no Firebase config). Signing in resumes it. Signed in with another account → "This vault belongs to another
  PDF NOVA account" (turn it off on this device, documents stay).
- **Offline mode** pauses Vault Sync ("Offline", changes wait on the device) and blocks creating / joining a vault.
  Vault Sync, signing in and connecting drives never change Offline mode / Cloud processing.
- Deleting the account deletes its vaults on the server (devices, items, chunks) and forgets the vault keys on this
  device. Documents on every device stay.

## How it works

| Piece | Where |
| --- | --- |
| Keys, code, AES-GCM | `lib/core/vault/vault_crypto.dart` |
| HTTP client | `lib/core/vault/vault_api.dart` |
| Sync engine (pull / push / conflicts / retry) | `lib/core/vault/vault_sync.dart` |
| Library adapter + provider (auto sync) | `lib/core/vault/vault_library.dart` |
| Screen (set up, status, devices, code) | `lib/features/settings/vault_screen.dart` |
| Keystore wrap / unwrap | `android/.../NativeExtras.kt` (`pdfnova/keystore`) |
| Server | `backend/worker/src/vault.ts` + D1 `pdfnova-vault` (`backend/worker/vault_schema.sql`) |

**Keys.** The first device creates a vault: a random 128-bit id and a random 256-bit vault key. HKDF-SHA256 derives an
encryption key (AES-256-GCM, never leaves the device) and an auth key. The server keeps only SHA-256(auth key).
The vault code (Crockford base32, 82 characters with a checksum, also shown as a QR code) carries the id + vault key
to another device; it is shown only after the device's own lock. On the device the vault key and the session token
are stored wrapped by an AES key that lives in the Android Keystore.

**Devices.** Joining proves the auth key once; the server then issues a random session token per device (stored hashed).
Any device can remove another one (its token is revoked; its next sync reports "Removed from vault").

**Data.** Each document is split into 1 MiB chunks, each sealed with AES-256-GCM (random nonce, AAD = vault | item |
upload | index | count). Name, folder, category, tags, favourite, SHA-256 and the upload id travel as encrypted
metadata. Renames / folder moves are metadata-only commits. Deletions are tombstones.

**Is it really end-to-end?** Yes: the vault key is created on a device and only travels inside the vault code
(device to device). The server keeps SHA-256 of a derived auth key, AES-256-GCM ciphertext and encrypted metadata,
and cannot decrypt them. It does see the owner uid, vault id, device names, item sizes/versions, chunk counts and
timestamps.

**Sync.** Pull the change feed (ordered by a per-vault sequence), then push local changes. Commits use optimistic
versioning (`base_version`; 409 on a concurrent change → pull again). A document changed on two devices is kept
twice ("… (conflict <device> <date>)"), never overwritten. A document deleted elsewhere is deleted here only if it
was not changed here. Identical content already on a joining device is linked, not downloaded twice. Changes made
offline are found again by comparing the library with what was last synced (size / time, then SHA-256), so the
"offline queue" survives restarts. Failures retry with back-off (30 s → 15 min); the app also syncs after library
changes, on resume and every 10 minutes while open. Vault Sync never changes Offline mode / Cloud processing.

## Verified

- `backend/worker/test/vault.test.ts` (node --test, SQLite standing in for D1, locally signed RS256 tokens): no
  account → 401, no Firebase project → 503, owner binding, device token alone refused, other account 403 with the
  right code, revoke → `device_revoked`, chunk upload/commit/feed/download, stale version → 409, 3-vault limit,
  legacy vault claimed, account deletion erases only that account's vaults, emulator-token guard.
- `test/core/vault_account_test.dart` (scripted HTTP fake): both credentials on every request, one ID-token refresh on
  401, signed out → `signedOut` and nothing sent, Offline mode → paused and nothing sent, no network → `offline`
  with the queue, the queue survives a restart (new engine from the saved state) and uploads with progress.
- `test/core/vault_sync_test.dart` E2E (2026-10-03, **passed**) against the Worker running locally
  (`wrangler dev --local`, `FIREBASE_PROJECT_ID=demo-pdfnova`, emulator var) with **real Firebase Auth emulator ID
  tokens**: two devices of one account — encrypted upload, join with the code, download (same bytes), rename, edit,
  conflict kept twice, delete, revoke; a second account refused (403) with the code; account deletion → the device is
  removed and keeps its documents.
  `PDFNOVA_VAULT_E2E=http://127.0.0.1:8787 PDFNOVA_AUTH_EMULATOR=127.0.0.1:9099 flutter test test/core/vault_sync_test.dart`
- `integration_test/account_device_test.dart` (emulator-5554): see docs/ACCOUNTS.md (Vault Sync through the real screen
  with the Android Keystore, a second device reading the PDF back with PDFium, account deletion).
- `integration_test/round2_device_test.dart` — on the Android emulator: Keystore wrap / unwrap and reload, encrypted
  upload; the Windows host joined with the printed code and read the file (same SHA-256); a second device pass
  (`--dart-define=VAULT_JOIN=<code>`) downloaded the host's file.

## Limits / production notes

- Storage is Cloudflare D1 (free plan: 5 GB for the whole account, 2 MB per chunk row, 1 GiB per vault set by
  `VAULT_MAX_BYTES`). For production volume enable **R2** in the Cloudflare dashboard (it needs a payment method) and
  move chunk storage there; the API stays the same.
- No per-IP rate limiting on vault routes yet (Cloudflare's own protection only).
- Needs a real Firebase project for production (docs/ACCOUNTS.md); until then every build says "Configuration
  required" for Vault Sync.
- Losing every device and the vault code means the data cannot be recovered — by design.

## Deploy

```bash
cd backend/worker
npx wrangler d1 execute pdfnova-vault --remote --file vault_schema.sql            # new database
npx wrangler d1 execute pdfnova-vault --remote --file vault_account_migration.sql # existing database (applied 2026-10-03)
npx wrangler deploy                                                               # NOT yet done for the account-bound vault
```
The Worker also needs `"FIREBASE_PROJECT_ID": "<project id>"` in `vars` (wrangler.jsonc) — without it every vault and
account route answers 503 `account_not_configured`.

## Local test setup (no real accounts)

```bash
firebase emulators:start --only auth --project demo-pdfnova      # firebase.json: auth on 0.0.0.0:9099
cd backend/worker
npx wrangler d1 execute pdfnova-vault --local --persist-to <dir> --file vault_schema.sql
npx wrangler d1 execute pdfnova-vault --local --persist-to <dir> --file account_schema.sql
npx wrangler dev --local --port 8787 --persist-to <dir> --var FIREBASE_PROJECT_ID:demo-pdfnova --var FIREBASE_AUTH_EMULATOR_HOST:127.0.0.1:9099
```
`FIREBASE_AUTH_EMULATOR_HOST` makes the Worker accept the emulator's unsigned tokens, but only for requests that reach
it on localhost / 127.0.0.1 / 10.0.2.2 — never on a deployed Worker.
