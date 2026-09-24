# Privacy design

## Principles
1. **Local first.** Viewing, scanning, OCR, editing, signing, redaction, conversion to/from images and text,
   compare, tables, read aloud and the on-device AI search all run on the phone.
2. **No account.** Nothing identifies the user to Paperly.
3. **Nothing uploads silently.** The only features that send document content are generative AI answers and Office
   conversion. Both are disabled unless a backend is configured, and each requires an explicit consent sheet that
   says what is sent, where, and for how long. Consent can be revoked in Settings.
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
| Temporary work files | Cache `work/` | Purged on every launch (setting) and on demand |

Android backup and device-transfer are disabled (`allowBackup=false`, data-extraction rules exclude everything),
so documents and signatures never land in Google Drive backups.

## Logging and analytics
`Analytics.log` is a debug-only `debugPrint` of event names (e.g. `exportCompleted tool=merge`). No analytics SDK is
bundled. Never logged: document contents, OCR text, file names/paths, passwords, signatures, search queries,
AI prompts/answers. `PaperlyFailure.detail` carries only exception types / status codes.

## Ads
Ad requests carry no document data (`AdRequest()` with no keywords or content URLs). Personalisation follows the
user's UMP consent choice; "Ad privacy choices" in Settings reopens the consent form where required.

## Permissions
`CAMERA` (scanner, requested in context), `INTERNET` + `ACCESS_NETWORK_STATE` (ads, billing, optional cloud, web
page download). No storage permission and no `MANAGE_EXTERNAL_STORAGE`: files come in through the system picker,
"Open with" and "Share", and leave through the share sheet or the system "save a copy" dialog. `RECORD_AUDIO` and
legacy storage permissions pulled in by plugins are stripped in the manifest.

## Play Data safety answers
- **Data collected**: *App activity / In-app interactions* — no. *Files and docs* — only when the user starts a
  cloud feature: processed ephemerally, not stored, not shared, encrypted in transit, user-initiated.
- **Device or other IDs**: collected by the Google Mobile Ads SDK for advertising (per Google's SDK disclosure);
  consent via UMP.
- **Purchase history**: handled by Google Play Billing.
- **Data shared with third parties**: advertising IDs with Google (ads). Document content is never shared with ad
  networks.
- **Data deletion**: all data is local; uninstalling or "Clear storage" deletes it. Saved signatures and documents
  can be deleted individually in the app.

## Identity documents
ID-card scans stay on the device; Paperly never uploads them or extracts identity fields from them.
