# PDF NOVA mobile — project history (read after HANDOFF.md)

Short timeline of everything done so far. Current state and next steps: `docs/HANDOFF.md`.
Full text of every owner request: `docs/history/owner-requests.md` (large, search it, don't read it whole).
Engineering notes and every past gotcha: `docs/history/engineering-notes.md`.

## Timeline
| Date | Work | Where it is documented |
|---|---|---|
| 09-24 | Built the app from the owner's spec (sections 1–111) and Stitch project 3398896760604376403: viewer, scanner, OCR, all PDF tools, editor, sign, forms, redaction, read aloud, compare, AI, credits/ads/premium. 6 languages. | engineering-notes.md |
| 09-24/25 | Audit + fix pass, 95 items in 10 phases. | `history/AUDIT_FIXES_until_2026-10-05.md` |
| 09-25 | Free cloud AI (Cloudflare Worker → Groq, Workers AI fallback). Auto-OCR when a PDF has no text layer. CamScanner-style scanner (auto corners, movable corners, flat result). Premium screen + Google Play Billing, animated upgrade button, new logo. "ads" trigger saved (Play/AdMob go-live checklist). | docs/BILLING.md, docs/SCANNER_FIX_AUDIT.md |
| 09-25 | 11 offline PDF tools (insert, remove blank, gray/B&W, resize, extract images, TOC, letterhead, PDF/A, find & replace, create form, links), duplex scan. | engineering-notes.md |
| 09-25/26 | Focused UX + feature-quality pass (30 items): tool info sheets, animated splash name, visible storage folders, sign pad, 3-zone header/footer, PDF→Word/PowerPoint with layout, AI Study. | docs/STORAGE.md |
| 09-26 | Release / Play pass: upload keystore, targetSdk 36, 14-item screenshot request. | docs/PLAY_STORE_READINESS.md |
| 09-27 | OCR in 6 languages (Arabic fixed), biometric lock, sign vault, responsive text. Stitch UI refresh phases 1–4 (tool screens, editor focused mode, templates, tools grid). | design_reference/phase1–3 |
| 09-27 → 10-01 | Renamed to **PDF NOVA**, owner's logo. **Stitch v2 full redesign** — Stitch screens are the design source of truth. QA flavor with Pro unlocked. | design_reference/v2/PROGRESS.md |
| 10-01 | Round 2: real Vault Sync (E2EE, Cloudflare D1), certificate signing, on-device translate, MP3 export. Round 3: one-time hints, editor selection bar. | docs/VAULT_SYNC.md, PROGRESS.md |
| 10-02 → 10-03 | Round 4: scanner quality, PDF↔Office fidelity, keep original fonts when editing text. | HANDOFF.md "Rounds", docs/SCANNER_ARCHITECTURE.md, docs/CONVERSION_ARCHITECTURE.md |
| 10-03 | Round 5 (24 items): crimson theme, surfaces + ambient motion, auto-scroll, real cloud drives (Google Drive/Dropbox/OneDrive), optional accounts (Firebase), Edit Text OCR fallback. Package/app id renamed to `pdf_nova` / `com.pdfnova.app`. | HANDOFF.md |
| 10-03 | **Round 6** (completion + QA + performance, 27 items) — paused by the owner at 19:07 after a QA APK; finished 10-07 (report + status report; Firebase project pdf-nova-2e8ae created). | `docs/round6/`, HANDOFF.md "When the owner says proceed" |
| 10-07 → 10-08 | Rounds 7–8: auth + cloud providers app side, production UX / engine / scanner / monetization pass (70 items), AdMob production ids + SSV; project moved to the C: SSD. | `docs/round7/`, `docs/round8/`, `docs/ads/` |
| 10-08 → 10-09 | **Round 9** (38 items): one page canvas for every tool (side page navigation, top-right full screen, "1 / 1"), Save/Apply only after a real change, editable PDF NOVA page numbers, Header & Footer auto-change fix, Redact toolbar colour + modal, object controls, palm rejection default, logo +30 %, intro 2.75 s, provider rows + email refresh, Dropbox/OneDrive PKCE audit, quick actions default on + new icon, Settings order + 2-line rule, richer background. Facebook SDK approved then parked. | `docs/round9/REPORT.md` |
| 10-11 | **Round 13**: OCR edits on scanned pages keep the scan's look (letters moved as pixels, new words in the inferred style + ink + softness, borders kept, paper grain restored, search layer follows; patch on the scan's own pixel grid). Scanner legacy audit: no proven-dead code, nothing removed (owner: keep our scanner). No APK. | `docs/round13/` |
| 10-12 | **Round 14**: Google's ML Kit scanner takes over for objects (owner's choice: automatic + a "Google" button right of the shutter); the live check (aimed object, AUTO's object rule) never fired on documents or bare desks in tests; automatic only when Play services has the module ready. No APK for the owner. | `docs/round14/` |
| 10-12 | **Round 17**: OCR edit changes only what the user changed (owner screenshot: "Aciclovir opalia" → "opaliaa" retyped the whole line in one generic style and erased the small text nested in its OCR box). Word-level minimal diff with per-word styles (italic from slant), added endings keep the scanned word, nested-line protection, untouched pixels saved as scanned. Host-tested (pixel diff = 0 outside the change); phone test open. | `docs/round17/` |
| 10-12 | **Round 16**: OCR edits on scans keep the scan's look in the editor as well as the file (owner screenshot: a flat white box + crisp app font over the selected line). Root causes: the canvas's paper box + Flutter text, the flat patch kept for rotated pages, overlapping OCR boxes taking the neighbours' letters (and misreading the style), a one-row float-noise stretch of the patch, a faint inpaint ghost. The editor now draws Save's own pieces (paper + letters layer, live while dragging); fixture like the owner's form, upright and turned. No APK. | `docs/round16/` |
| 10-12 | **Round 15**: faster scanning (camera photo capped at ~12 MP, native photo decoding, dropped camera frames no longer copied; emulator 9 MP photo 9.0 → 4.2 s after the shutter) + clean-up audit (no unused dependencies or dead files; APK size is features). No APK for the owner. | `docs/round15/` |
| 10-15 | **Round 19**: rotated OCR edit "610" → "6100" (white on blue, reading up the page: digits sized as capitals, weight matched on digits, line ground carried under new letters past a sticker), full-screen intro (cover, edge to edge), viewer main action Edit PDF, Restore Purchases signed-in only, Night reading under Keep awake, legal links in the app language. Also: interstitial before every user-started OCR. Phone test open. | `docs/round19/` |
| 11-13 | **Round 22**: exact native text edits — a retyped letter changes only that letter in the exported PDF (own Dart engine patches the one text operator in the content stream and saves incrementally; PDFium's page regeneration, which moved thousands of pixels elsewhere, is no longer used for plain retypes); 149 pixel-measured scenarios, `docs/round22/REPORT.md`. Merged to master 2026-11-13; device test and hands-on pass on the Redmi Note 13 (23 ms per save, 817 ms on 150 pages). |

## Owner preferences learned in chat (keep following them)
- Don't rebuild the app or remove working features; Stitch screens are the design truth — don't add your own design ideas.
- Long tasks: no step-by-step progress messages; one final report. APK only when the owner asks (rounds 13–14:
  "don't build the apk"; "dont build it for me if u wanna build for emulator go ahead", 2026-10-12).
- Deliver APKs directly in chat (not Google Drive — changed 2026-09-25).
- Free services over paid ones (Groq free chosen; Gemini free tier rejected for privacy terms).
- "pause" = save progress in the repo + build APK; "proceed" = continue from HANDOFF.md.
- Standing product rules (Unlock PDF inactive, no fake features, no production ad ids in tests…): HANDOFF.md "Standing rules".
- Docs: HANDOFF / TOOL_STATUS record principal changes only, never micro UI tweaks (2026-10-11, CLAUDE.md "Docs").
