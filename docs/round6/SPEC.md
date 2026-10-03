# Round 6 — COMPLETION + QA + PERFORMANCE (user request 2026-10-03)

Order: (1) finish round 5 (running workflow r5-build), (2) rename Paperly → PDF NOVA (r5/RENAME.md, decisions made),
(3) this round. Do not redesign completed screens, do not invent features, never mark complete because only UI exists:
complete = real behaviour implemented AND tested (open real input → act → change options → save/export → reopen → verify).

1. Audit every previous request (conversation history, TODOs, code comments, tests, docs; create docs/HANDOFF.md and
   docs/TOOL_STATUS.md — they don't exist yet). Hunt "Not configured / Not available / Coming soon / Needs backend /
   Placeholder / TODO / Unsupported". Complete everything technically possible before final QA.
2. Account system finished: create, sign in, sign out, reset password, manage profile, Pro status, manage connected
   clouds, delete account, restore session securely; email/password, Google, Microsoft, Apple where appropriate. No fake
   buttons; real production auth; list exact remaining credentials. No plaintext passwords.
3. Cloud drives finished: Google Drive, Dropbox, OneDrive (+ SharePoint): connect → OAuth → browse → import → open →
   save/export back → refresh → disconnect; secure token storage; no client secrets in the APK; real states (Connect,
   Connecting…, Connected, Syncing…, Offline, Authentication expired, Connection failed); list exact missing config.
4. Vault Sync (PDF NOVA's own sync, not cloud drives): authenticated account, encrypted storage, secure keys,
   version/conflict handling, upload/download progress, offline queue, retry; never claim E2EE falsely; document backend
   requirements.
5. Keep: Cloud Processing ON ⇔ Offline Mode OFF (never both); account/cloud-drive connection must NOT force Cloud
   Processing on.
6. Verify (test, don't assume) all earlier UI/UX requests: Edit & Markup first; Tools list style; card shadows;
   background + shapes + light animation; red theme; Home CTA; horizontal arrows; discovery auto-scroll; Ask Your PDF
   carousel; "More options below"; per-tool pinch hint; Settings rows + responsive titles; compact page navigator; max PDF
   preview; unsaved-change guard; post-save Share/View popup; search history; Reading Mode design + Original Page → Back to
   Reading Mode; Read Aloud & Audio Reader, Live Text View, male/female/system voice, MP3 export; Translate offline; scanner
   improvements; OCR six languages; editable OCR fallback; Header/Footer; signatures; PDF editing; direct object
   manipulation; Select & Move; multi-select; 100+ page PDFs; conversion tools; security/privacy tools.
7. Full tool audit → docs/TOOL_STATUS.md: ✅ Production ready (only with a real test) / 🟡 limited / 🔴 broken / ☁ backend.
8. End-to-end per tool: real input file, action, options, save/export, reopen output, verify correctness.
9. Edit PDF retest: Edit Text, Add Text, Add Image, Highlight, Draw, Shapes, Line, Arrow, Link, Whiteout, Redaction,
   Annotations, Signatures, Select & Move, Multi-select, Undo, Redo, Delete, Resize, Move, Zoom, Font controls, Colours,
   Save; verify the exported PDF; existing-text style preservation; scanned → OCR fallback works.
10. Scanner retest: dark desk, light desk, shadows, perspective, rotated, Arabic, handwriting, coloured, multi-page batch;
    corners, perspective, crop, flat output, background removal, shadows, readability.
11. OCR retest: en fr ar es de it; OCR Text and Searchable PDF (search, select, copy really work in the output).
12. Conversions: PDF→Word/Excel/PowerPoint/JPG/PNG, Word/Excel/PowerPoint→PDF: layout, fonts, colours, images, tables,
    page size, editable content; never mark high fidelity complete if visibly broken.
13. AI tools with real documents: Ask PDF, Summarize, Translate, Tasks & Deadlines, Find Dates, Find Amounts, Key Risks,
    People & Organizations, Timeline, Key Terms, AI Study, Ask Across PDFs; answers grounded in the document, page refs.
14. 100+ page PDF: open speed, scrolling, thumbnails, Edit PDF, search, OCR scope, tool switching, memory, export; lazy
    rendering, virtualization, bounded cache, background work, cleanup.
15–23. Profile then optimise: startup, Home/Files/Tools scroll, viewer, editor, scanner, OCR, AI, large PDFs,
    animations; avoid rebuild storms, sync loops, UI-thread decode/OCR, invisible page renders, eager fonts, heavy
    animations; PDF: visible/nearby pages only, bounded cache, release renders, no full rerender per object move; scanner:
    low-res live, full-res final, off-UI-thread, fewer copies; OCR cache reuse across Searchable PDF / Edit Text OCR /
    Search / AI; AI: reuse extraction/chunks/indexes, progress; temp cleanup (never user files/exports/signatures/
    templates; verify Auto-purge); app size audit (duplicates, unused fonts/deps/native libs, debug files; keep OCR data);
    animations transform/opacity, reduced motion, disable on frame drops.
24. No silent failures/freezes/crashes/eternal spinners: timeouts, meaningful errors, retry, cancel, cleanup.
25. Security audit: hardcoded secrets, tokens, API keys, logs with document content, insecure HTTP, permissions, temp
    files, account tokens; no secrets in the APK.
26. dart format ., flutter analyze, flutter test; full QA on a PHYSICAL Android device (needs the user's phone over USB);
    keep QA Pro flavor separate, no permanent Pro bypass in production.
27. Don't stop early; update docs/HANDOFF.md before compaction/end.
FINAL REPORT (concise, complete): 1 previous unfinished tasks completed; 2 account; 3 Google login; 4 Microsoft login;
5 Google Drive; 6 Dropbox; 7 OneDrive/SharePoint; 8 Vault Sync; 9 broken tools found/fixed; 10 limited tools + reason;
11 100+ page test; 12 scanner/OCR/conversion/AI results; 13 bottlenecks fixed; 14 startup/memory/scroll improvements;
15 remaining external credentials/backend; 16 analyze/test status; 17 final QA status. Never claim untested work.
