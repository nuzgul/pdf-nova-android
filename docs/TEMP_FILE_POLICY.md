# Temporary file policy

Implementation: `lib/core/files/temporary_file_manager.dart` · tests: `test/core/temporary_file_manager_test.dart`.

## What is temporary (may be deleted)

Only files inside the app's own cache directory (`getTemporaryDirectory()`, i.e. `/data/data/com.paperly.mobile/cache`):

| Location | Written by | Contents |
|---|---|---|
| `cache/work/**` | Paperly | Scanner photos and previews, OCR page renders, picked-image copies, one-off signatures, Office conversion inputs, large tool outputs before they're moved into the library |
| `cache/incoming/**` | Paperly | "Open with" and share copies waiting to be imported |
| `cache/file_picker/**` | file_picker plugin | The plugin's copies of picked files |
| `cache/CAP*.jpg` | camera plugin | Raw camera captures (`File.createTempFile("CAP", ".jpg", cacheDir)`) |

## What is never deleted

- The document library (`app_flutter/library`): user-imported originals, saved, exported and converted documents.
- Saved signatures (app support directory).
- The database, settings and thumbnails.
- Anything outside the four locations above, including every other cache file (engine shaders, WebView, ML models).
- User gallery photos and files in shared storage. Paperly only ever reads them through the system picker, into a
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

1. Every candidate is canonicalised and must be `isWithin` a managed root. Camera captures must sit directly in the
   cache root and match `^CAP\d*\.jpg$` exactly.
2. `discard()` ignores any path outside the managed area, so a caller mistake can't delete an original. `..`
   traversal is resolved before the check.
3. Directory listing never follows symbolic links.
4. Deletion is file by file. There is no recursive delete of a directory; empty sub-folders are removed only after
   their files are gone, and the managed roots themselves are kept.
5. A file that is in use or already gone is skipped and retried on the next sweep; the sweep never throws into the
   UI.
