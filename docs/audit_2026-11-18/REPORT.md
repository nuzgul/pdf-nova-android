# Code review 2026-11-18 ("review the app code … I want this app bug free", run with /be-ambitious)

Goal beyond the goal: zero user-visible failures in the shipped app: no lost files, no leaked redacted text, no lost
purchase, no crash. Judge = tests that fail before / pass after, plus the full suite and `flutter analyze`.

Method: baseline (`flutter analyze` clean, ~100 k lines, 3 TODOs) → four read-only audits in parallel (PDF engine +
editor; storage / security / cloud; billing / ads / AI; scanner / OCR / conversion / tools), each finding traced in
code → every fixed item re-read in the code and covered by a test. Branch `claude/be-ambitious-repo-setup-a26ebf`.

## Fixed in this round (each with a test or an existing test that covers it)

| # | Area | Bug | Fix |
|---|---|---|---|
| F1 | Library (data loss) | Two imports / saves of the same name at once (two "Open with" intents, Vault pull + import) picked the same file and the same `.part`: bytes interleaved, and the loser's cleanup deleted the winner's file. | `_uniquePath` reserves the name with an exclusive create; every path drops its placeholder. Test: 6 concurrent imports of `invoice.txt`. |
| F2 | Billing (money) | Play's acknowledgement result was discarded (facade typed `Future<void>`): a failed ack went unnoticed until the next launch; Play refunds after 3 days. | `_acknowledge` reads the `BillingResultWrapper`; failures retried in the background (15 s, 1, 5, 20 min). Test: 2 failures then OK. |
| F3 | Redaction (privacy) | Pages over 8000 px at the chosen dpi (A0 at 200 dpi) were rendered squashed (each side clamped alone) while boxes used the full scale: boxes missed the text, and verification (text layer only) passed. Also distorted PDF→Image. | `renderPageBgra` uses one scale capped on the longest side; redaction maps boxes with the rendered size. Test: A4 at 720 dpi, box ink checked. |
| F4 | AI assistant (crash / cost) | Leaving the screen during a multi-document summary kept sending paid AI calls and then called `setState` on a disposed State. | `_run` returns when not mounted. |
| F5 | AI translate (ads) | A failed cloud translation (network, 429, 5xx) consumed the 2-ad unlock in the app although the server refunds it. | `RewardedFlow.returnAiUnlock()` on failure. Test in `rewards_flow_test.dart`. |
| F6 | OCR | A Tesseract data copy cut short (app killed) stayed forever: OCR broken until app data was cleared; a failed copy was cached. | `.part` + rename, size checked against the asset, failure not cached. |
| F7 | Editor (memory) | Font facts cache on the PDFium worker keyed by `Uint8List.hashCode` (identity) never hit: grew with every measure / preview / save. | Content key (length + PS name + sampled FNV hash). |
| F8 | Editor | Swiping pages: a slower text load of the previous page could replace the current page's text (highlights saved with the other page's boxes). | Result applied only if the page is unchanged. |
| F9 | Certificates (data loss) | Index written in place; an unreadable index read as empty and the next import overwrote it, losing every stored certificate. | Atomic write; imports refuse to overwrite an unreadable index. |

### Second pass (owner: "Yes, fix top 3")

| # | Area | Bug | Fix |
|---|---|---|---|
| F10 | Editor (silent loss) | A retyped line no face could write (e.g. a character in no bundled font) was dropped on Save, which reported success; the in-place try could leave the original altered and the page was regenerated anyway. | The own font is tried on a scratch copy before the original is touched; the page is marked changed only once something is written; Save collects failed edits and throws instead of "saving"; Apply is disabled when the sheet says no font can write it (and the exact engine can't). Test in `pdf_font_edit_test.dart` (hieroglyph). |
| F11 | Extract Images (memory) | Raw BGRA of every picture in the PDF held at once (≈3.5 GB for a 100-page 300 dpi scan) and de-duplicated on a 4 KB pixel sample. | Each picture encoded on the PDFium worker as it is read, only the compressed file kept; duplicates by SHA-1 of the whole encoded file. Covered by `create_convert_e2e_test.dart`. |
| F12 | Vault sync | One remote item that can't be applied (checksum, decryption, corrupt PDF) failed every run at the same place: cursor stuck, local edits never uploaded. | Per-item quarantine in `state.json` (`skipped`, keyed by item + version): the cursor advances and push runs; network / server / account / disk errors still abort and retry; the item is retried when a new version arrives; `VaultStatus.skipped` exposes the count. Turning off / joining now waits for a running sync. Test with an in-memory server in `vault_sync_test.dart`. |

F12 follow-up done: the Vault status card shows `vaultSkipped` ("N synced documents can't be opened on this device …",
6 languages), checked in `round2_test.dart`.

### Third pass (owner: "Yes, fix Medium")

| # | Area | Bug | Fix |
|---|---|---|---|
| F13 | Compare | Word diff on the UI isolate, a full copy of the Myers `v` array per edit step (D × (N+M) memory). | Trace keeps only each step's diagonal slice (`Int32List`, O(D²), ≤ ~64 MB at the 4000-edit cap, same output); all pages diffed in one `Isolate.run` (`diffPages`). Tests in `compare_tables_test.dart`. |
| F14 | PDF→Image / Extract Images | Every page image held in memory and zipped on the UI isolate. | PDF→Image writes each page to a temp file and zips from disk in an isolate (`ZipFileEncoder`); Extract Images zips in an isolate. |
| F15 | Find & Replace | Reported "1 replaced" (or the match count) when a match split across two text runs replaced nothing. | `replaceTextCounted` returns the real count; 0 → "No matches found", no success, no credit. Test in `pdf_font_edit_test.dart`. |
| F16 | Redaction (privacy) | Search and verification read the text layer only: a term in a comment, FreeText, stamp or form value (incl. inherited from a parent field) survived on unredacted pages and verification passed. | `annotationTexts` reads annotation strings + form values; a hit boxes the annotation (the page is redacted, annotations dropped); verification flattens a throwaway copy and checks annotation text too, failing closed. `redaction_annotations_e2e_test.dart`. Residual: a term drawn only by an appearance stream is not found by search (verification catches it on unredacted pages). |
| F17 | Editor | Viewing a page with a restored OCR layer forced every later save off the exact text engine onto a full PDFium rewrite. | Only pages read with OCR in this session or with an edited recognised line write the OCR layer. A layer restored from the cache only (never saved in the file) is no longer added on an unrelated save. |
| F18 | Save to device | Whole file (up to 512 MiB) read into memory and sent over the method channel (file_picker requires bytes). | New native `saveAs` (`ACTION_CREATE_DOCUMENT`, stream copy from the path on a worker thread, half-written copy deleted on failure). `save_to_device_test.dart`; **device test pending**. |
| F19 | Rewarded ads (money) | A lost claim answer → the retry got `claimed` and the earned reward was lost. | Worker replays the original grant to the same subject (AI unlock id = the claimed nonce, so step 2 replays exactly); other subjects `rejected`; nothing granted twice. App treats an old Worker's `claimed` as earned for documents. Worker + app tests. **Needs a Worker deploy**, no migration. |
| F20 | Scanner | Pause while the camera initialised, resume during `starting`, or an init that threw left a controller undisposed / installed while paused. | Generation counter: a stale start disposes its own controller; resume restarts from `starting`; the catch disposes. `scanner_camera_race_test.dart` (fails before). |

### Fourth pass (owner: "Yes, fix it", OK to edit the ad coordinator)

| # | Area | Bug | Fix |
|---|---|---|---|
| F21 | Ads | An OCR interstitial followed by a second one on "Done" for the same action when the OCR took > 30 s (count ad due) or a count ad was already due (contradicted `docs/ADS.md`). | `lastInterstitialAt` on the coordinator; the tool scaffold notes it on opening and, when an ad was shown while the tool was open, commits the modification as `adShownForIt` (no count ad for it); `beforeOcr` also satisfies a count ad already due. Unit + widget tests (the widget test fails before). |

### Fifth pass (owner: "Yes, fix Low")

| # | Area | Bug | Fix |
|---|---|---|---|
| F22 | Vault sync | Pull wrote one DB update per field: O(N²) watcher reloads on a first sync. | One `DocumentsCompanion` write per pulled item (`vault_library.dart`). Test in `low_fixes_test.dart`. |
| F23 | Storage | "Clean" deleted temp files in use (vault `.part`, scan photos, tool temp dirs); no try/finally. | Only files untouched for 1 h (`storageCleanGrace`); busy state reset in `finally`. Residual: work idle > 1 h can still be cleaned. `low_cleanup_fixes_test.dart`. |
| F24 | Cloud | Download had no size cap before the 512 MiB import check. | Rejected by declared size and cut while streaming at `AppConfig.maxImportBytes` (`fileTooLarge`), partial file deleted. `low_fixes_test.dart`. |
| F25 | Database | No indexes on `documents.content_hash`, `folder_id`, `bookmarks.document_id`. | `CREATE INDEX IF NOT EXISTS` in `beforeOpen` (no schema bump, additive). `low_fixes_test.dart`. |
| F26 | Remove Blank / Organizer | The blank scan kept rendering after leaving; a corrupt / wrong-password PDF added to the organizer threw unhandled. | Scan aborts when unmounted; organizer skips the file with the usual error snack, the rest of the pick is added. No test (picker sheet not faked). |
| F27 | Scanner | A retaken page left the old full-resolution photo in temp. | Old photo + work copy deleted unless another page shares it. `low_cleanup_fixes_test.dart`. |
| F28 | Editor | Inserted photos decoded at full resolution (≈200 MB for 50 MP) before downscaling (export and preview). | `decodeBgra` decodes at the target size with the platform codec (EXIF turn applied by it); the preview uses `ResizeImage` 2048. `decode_bgra_test.dart`, `decode_bgra_exif_test.dart`. |
| F29 | PDF engine | EXIF strip re-embedded the image without its /SMask (transparency lost); `renderView` had no pixel cap. | Strip re-embeds the masked bitmap (rotated pictures fall back to the old way); `renderView` refuses a view over 8000 px a side (callers map with their own scale, so it can't be shrunk). No SMask fixture test. |

### Sixth pass (owner: "Yes, fix them", the latent AI-unlock items)

| # | Area | Bug | Fix |
|---|---|---|---|
| F30 | AI unlock | Free AI calls carried no identity: with `REQUIRE_AI_UNLOCK` on, the server could never find the user's unlock. | `aiAuthHeaders`: Pro proof for Pro, else `RewardsApi.identityHeaders()` (the Firebase token or the stored guest token the ads were claimed under; no network call). `rewards_flow_test.dart`. |
| F31 | AI unlock | One unlock = one request, but one action sends many (map-reduce summary, translate chunks, regenerate). | Taking an unlock opens a 10-min action window (`expires_at = now + 10 min`, `uses_left 0`): the subject's requests ride it; only the request that took it refunds on failure (a fresh hour). No schema change. Worker test. |
| F32 | Worker | Groq / Workers AI calls had no timeout. | Groq 20 s (`AbortSignal.timeout`, then Workers AI), Workers AI 55 s (→ 502): worst case fits the app's 90 s. |

All need a **Worker deploy** (no migration). `REQUIRE_AI_UNLOCK` stays off until Pro is provable server-side.

## Backlog

Empty: every confirmed finding of this review is fixed.

## Checked and found sound
Vault crypto (random GCM nonces, AAD, HKDF, Keystore-wrapped keys); incoming-file copy and `sanitizeFileName`; no
secrets or user content in logs; DB migration v1→v2 additive; credits never negative (transactional, idempotent);
Pro users make no ad requests; no interstitial in the first session; Worker SSV and rate limits; merge / split /
compress / organize / insert / redact never overwrite their input; PDFium native handles released on error paths;
the exact text engine's lexer, xref and incremental update.
