# Privacy design

## Principles
1. **Local first.** Viewing, scanning, OCR, editing, signing, redaction, conversion to/from images and text,
   compare, tables, read aloud and the on-device AI search all run on the phone.
2. **Account optional.** Every local tool works signed out. The optional PDF NOVA account (Firebase Authentication,
   docs/ACCOUNTS.md) identifies the user only to the features that need a server: cross-device Pro, small preferences
   and Vault Sync. Deleting the account deletes its server data (entitlement, prefs, vaults) and never touches files
   on the device.
3. **Nothing uploads silently.** Document content leaves the device only through features the user starts: generative
   AI answers and Office conversion (each behind a consent sheet, revocable in Settings), cloud drives (only the file
   the user picks, to the drive the user connected) and Vault Sync (end-to-end encrypted on the device first; the
   server cannot read it). Offline mode stops all of them; signing in or connecting a drive never turns Cloud
   processing on.
4. **Minimum data.** AI sends only the passages that match the question (not the file). Conversion uploads only the
   file the user picked, over HTTPS; the backend deletes it after returning the result.

## What is stored on the device
| Data | Where | Notes |
|---|---|---|
| Imported / created documents | App-private `library/` | Copies; originals elsewhere are never modified |
| Library metadata, bookmarks, tags, tool history | Drift DB | Tool history stores tool ids + time only |
| Saved signatures | App-private `signatures/` + DB row | **Only if the user ticks "Save for reuse"** (off by default); deletable |
| Credits, reward tokens, cached Pro state | Drift DB | No personal data |
| AI history | Drift DB | Which feature ran on which document id — never prompts or answers |
| PDF passwords | Memory only | Never written to disk or logs |
| PDF NOVA account session | Firebase SDK, app-private storage | Refresh token only; the password is never stored |
| Cloud-drive grants | Android Keystore-backed secure storage | Deleted on Disconnect and on account deletion |
| Vault Sync key + device session | `vault/state.json`, wrapped by an Android Keystore key | Deleted on Turn off and on account deletion |
| Temporary work files | Cache `work/` | Purged on every launch (setting) and on demand |

Android backup and device-transfer are disabled (`allowBackup=false`, data-extraction rules exclude everything),
so documents and signatures never land in Google Drive backups.

## Logging and analytics
`Analytics.log` is a debug-only `debugPrint` of event names (e.g. `exportCompleted tool=merge`). No analytics SDK is
bundled. Never logged: document contents, OCR text, file names/paths, passwords, signatures, search queries,
AI prompts/answers. `PdfNovaFailure.detail` carries only exception types / status codes.

## Ads
Ad requests carry no document data (`AdRequest()` with no keywords or content URLs). Personalisation follows the
user's UMP consent choice; "Ad privacy choices" in Settings reopens the consent form where required.

## Permissions
`CAMERA` (scanner, requested in context), `INTERNET` + `ACCESS_NETWORK_STATE` (ads, billing, optional cloud, web
page download). No storage permission and no `MANAGE_EXTERNAL_STORAGE`: files come in through the system picker,
"Open with" and "Share", and leave through the share sheet or the system "save a copy" dialog. `RECORD_AUDIO` and
legacy storage permissions pulled in by plugins are stripped in the manifest.

## What the PDF NOVA server keeps (only with an account)
| Data | Table (Cloudflare D1) | Deleted |
|---|---|---|
| Firebase uid, Play product id + purchase token + verification status | `account_entitlements` | Account deletion |
| Preferences (≤ 16 KB JSON) | `account_prefs` | Account deletion |
| Vault Sync: owner uid, device names, item sizes/versions, **ciphertext** chunks and **encrypted** metadata | `vaults`, `devices`, `items`, `chunks` | "Delete vault" or account deletion |

E-mail, name and provider come from the verified ID token on each request and are not stored by PDF NOVA (Firebase
keeps the account itself).

## Play Data safety answers
- **Data collected**: *App activity / In-app interactions* — no. *Files and docs* — only when the user starts a
  cloud feature: AI / conversion processed ephemerally, not stored; Vault Sync stores end-to-end encrypted copies the
  server cannot read; encrypted in transit; user-initiated. *Personal info → Email address, User IDs* — only with the
  optional account (account management, app functionality); deletable in the app (Account → Security → Delete account).
- **Device or other IDs**: collected by the Google Mobile Ads SDK for advertising (per Google's SDK disclosure);
  consent via UMP.
- **Purchase history**: handled by Google Play Billing.
- **Data shared with third parties**: advertising IDs with Google (ads). Document content is never shared with ad
  networks.
- **Data deletion**: local data is removed by uninstalling or "Clear storage"; saved signatures and documents can be
  deleted individually in the app. Server data exists only with an account and is erased by "Delete account" (or
  "Delete vault" for Vault Sync).

## Identity documents
ID-card scans stay on the device; PDF NOVA never uploads them or extracts identity fields from them.
