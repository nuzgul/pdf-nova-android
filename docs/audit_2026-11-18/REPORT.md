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

## Backlog (confirmed or plausible, not fixed yet), most important first

Medium
- Compare: `diffWords` on the UI isolate, O(edits × n) memory (up to ~256 MB per page pair) (`text_diff.dart`, `compare_screen.dart` 161-172) → `Isolate.run` + linear-space diff.
- PDF→Image keeps every page in memory and zips on the UI isolate (`pdf_to_image_screen.dart` 226-241, `pdf_tools_screens.dart` 2960).
- Find & Replace reports "1 replaced" when nothing was replaced (match spans two text objects) (`pdf_tools_screens.dart` 4511, `pdf_tools.dart` 751-761) → return the real count, fail on 0.
- Redaction search / verification ignore annotations and form values (`redaction.dart` 13-25, 117-134) — plausible privacy gap.
- Viewing a page with an OCR layer makes a later exact text save fall back to a full PDFium rewrite (`editor_workspace.dart` 1065-1072).
- "Save to device" reads the whole file (up to 512 MiB) into memory (`document_actions.dart` 65-66).
- OCR interstitial + "Done" interstitial for one action (contradicts `docs/ADS.md`) (`tool_scaffold.dart` 273/325).
- A lost reward-claim response loses the earned reward (server answers `claimed`) (`rewards.ts` 273-276, `rewards.dart` 280-299) → return the original grant on a repeat claim by the same subject.
- Camera lifecycle race can leave an undisposed controller (`scanner_screen.dart` 159-199) — plausible.

Low
- Vault pull: one DB write per field, no transaction → O(N²) watcher reloads on first sync (`vault_library.dart`).
- Storage "Clean" deletes temp files in use (vault `.part`, active scan photos) and has no try/finally (`settings_screen.dart` 1156).
- Cloud download has no size cap before the 512 MiB import check (`cloud_client_base.dart` 340-360).
- Missing DB indexes: `documents.content_hash`, `folder_id`, `bookmarks.document_id` (v3 migration).
- Remove Blank keeps rendering after leaving the screen (`pdf_tools_screens.dart` 784-787); organizer `_addFiles` has no try/catch on a corrupt file.
- Retaken scan pages leave the old full-resolution photo in temp (`scan_session.dart` 209-211).
- Inserted photos decoded at full resolution before downscale (`edit_items.dart` 891, `page_edit_canvas.dart` 1275).
- EXIF strip may drop an image's /SMask (`pdfium_edit.dart` 1087-1091); `renderView` has no pixel cap.

Latent — must be fixed before `REQUIRE_AI_UNLOCK` is ever turned on in the Worker
- Free AI calls carry no identity, so the server can't find the unlock (`account_sync.dart` 55, `ai_transports.dart` 63-67).
- One unlock = one request, but one action sends many (map-reduce summary, translate chunks, regenerate).
- Worker AI fetches have no timeout (`backend/worker/src/index.ts` 70, 122).

## Checked and found sound
Vault crypto (random GCM nonces, AAD, HKDF, Keystore-wrapped keys); incoming-file copy and `sanitizeFileName`; no
secrets or user content in logs; DB migration v1→v2 additive; credits never negative (transactional, idempotent);
Pro users make no ad requests; no interstitial in the first session; Worker SSV and rate limits; merge / split /
compress / organize / insert / redact never overwrite their input; PDFium native handles released on error paths;
the exact text engine's lexer, xref and incremental update.
