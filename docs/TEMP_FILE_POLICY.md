# Temporary file policy

Implementation: `lib/core/files/temporary_file_manager.dart` · tests: `test/core/temporary_file_manager_test.dart`.

## What is temporary (may be deleted)

Only files inside the app's own cache directory (`getTemporaryDirectory()`, i.e. `/data/data/com.pdfnova.app/cache`):

| Location | Written by | Contents |
|---|---|---|
| `cache/work/**` | PDF NOVA | Scanner photos and previews, OCR page renders, picked-image copies, one-off signatures, Office conversion inputs, large tool outputs before they're moved into the library |
| `cache/incoming/**` | PDF NOVA | "Open with" and share copies waiting to be imported |
| `cache/file_picker/**` | file_picker plugin | The plugin's copies of picked files |
| `cache/share_plus/**` | share_plus plugin | Its copy of the files last shared (the plugin only empties the folder at the *next* share, so before round 6 the last shared documents stayed in the cache indefinitely) |
| `cache/CAP*.jpg` | camera plugin | Raw camera captures (`File.createTempFile("CAP", ".jpg", cacheDir)`) |
| `cache/printing*pdf` | printing plugin | Web page → PDF output (`createTempFile("printing", "pdf")`), deleted by the plugin on success, left behind when a conversion fails |

## What is never deleted

- The document library (`app_flutter/library`): user-imported originals, saved, exported and converted documents.
- Saved signatures (app support directory).
- The database, settings and thumbnails (`cache/thumbs`, first-page PNGs: one per document — a new version of a
  document replaces its old thumbnail; Settings → Storage → *Clear* empties the folder, they are re-rendered on demand).
- Offline OCR data (`files/tessdata`), certificates, Vault Sync state, AI Study sets, the autofill profile (app support).
- In-memory caches only, never files: the OCR page cache (400 pages, per session) and the AI corpus cache.
- Anything outside the four locations above, including every other cache file (engine shaders, WebView, ML models).
- User gallery photos and files in shared storage. PDF NOVA only ever reads them through the system picker, into a
  private copy; only that copy is temporary.

## When cleanup runs

| Trigger | Deletes | Governed by |
|---|---|---|
| App start | Managed files last modified ≥ 24 h ago | Settings → *Auto-purge temporary files* (on by default) |
| App resumes from background (at most once an hour) | Same as above | Same toggle |
| Right after a pick is imported | The picker plugin's copy of those files | Always (the data is already copied) |
| Settings → Storage → *Clear* | Every managed temp file, whatever its age | The user |

The 24-hour window means a task in progress, or one the user comes back to, never loses its inputs when the app is
backgrounded.

## Safety rules (enforced in code, covered by tests)

1. Every candidate is canonicalised and must be `isWithin` a managed root. Camera captures and printing leftovers must
   sit directly in the cache root and match `^(CAP\d*\.jpg|printing\d*pdf)$` exactly.
2. `discard()` ignores any path outside the managed area, so a caller mistake can't delete an original. `..`
   traversal is resolved before the check.
3. Directory listing never follows symbolic links.
4. Deletion is file by file. There is no recursive delete of a directory; empty sub-folders are removed only after
   their files are gone, and the managed roots themselves are kept.
5. A file that is in use or already gone is skipped and retried on the next sweep; the sweep never throws into the
   UI.

## Audit (round 6, 2026-10-03)

Every writer of temporary or cached data was checked against this policy: `DocumentRepository.workDir()` users
(scanner, scan session/debug, OCR and receipt renders, Edit Text OCR, cloud downloads `work/cloud_dl`, Office and web
conversions, insert/conform/metadata checks, image → PDF, Read Aloud MP3, one-off signatures), MainActivity's
`cache/incoming`, file_picker, the CameraX captures, share_plus, the printing plugin, `ThumbnailCache`, and the OCR /
AI caches (memory only). Leaks found and fixed: share_plus copies, printing leftovers, one thumbnail per document
*version*. Proof: `test/core/temp_purge_audit_test.dart` — Auto-purge (24 h) and *Clear* on a folder where the library
and every kind of user data sit next to the temp folders: only temporary files go; documents (files and database
rows), exports, signatures, study sets, the autofill profile, certificates, the vault, offline OCR data, thumbnails and
other plugins' caches stay; `..` and the library path are refused by `discard`.
