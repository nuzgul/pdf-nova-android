# Round 24 — owner request (2026-11-21)

Pasted as one message: "MASTER PROMPT — FABLE 5.2 EXTRA / PDF NOVA ANDROID — ULTIMATE PROFESSIONAL PDF EDITING ENGINE"
(native text editing, scanned document editing, pixel-perfect layout preservation, advanced image editing, offline
first). A follow-up of round 22's prompt with scanned-text and image editing added. It again assumes a Kotlin / Compose
app; PDF NOVA is Flutter (PDFium through pdfrx), so the stack-specific parts map to what the app is.

Condensed, section by section (the owner's wording where it sets a rule):

0. Model routing: use Fable / Opus / Sonnet and effort levels by task; do not claim a switch that was not verified; no
   extra paid credits.
1. Role: an elite PDF / Android engineering team. "Do not build another ordinary PDF annotation app. I want real
   editing of existing document content."
2. Full permission to inspect, refactor, replace weak implementations, add free commercially compatible libraries,
   native code, tests, builds, device tests. Boundaries: no paid SDK / AI API, no required cloud, no incompatible
   licence, no unrelated redesign, no pricing changes, no removed tools, no silent rasterisation or degradation, no
   change to original files without explicit user action; keep a rollback path.
3. Golden rule: "Invoice Number: 2026-001" → "2026-002": "the only intended visible change must be the final
   character". The exported, reopened PDF is the reference. When exact replacement is impossible: detect it, never
   silently damage the document.
4. First: audit the editor (renderer, parser, extraction, fonts, overlays, OCR, images, annotations, save, undo,
   tests), find the real causes of defects, write a diagnosis with reproduction tests, then fix. "Do not rebuild
   components that are already reliable."
5. Engine A — precision native text editing: modify content streams (BT/ET, Tj/TJ, Tf, Tm, Td/TD, Tc, Tw, Tz, Ts, Tr,
   q/Q, cm), the smallest safe region; Form XObjects safely; no whole-page reconstruction.
6. Font preservation (TrueType, OpenType, Type 1, Type 0 / CID, subsets, custom encodings, ToUnicode, ligatures,
   complex scripts); a missing glyph is detected, subset extension investigated, never a silent substitution with an
   Android system font; measure widths, baselines, positions, visual differences.
7. Two modes: A Precision / Layout Lock (default: no reflow, no repositioning, no automatic resizing, overlaps
   detected, controlled alternatives) and B Controlled Reflow (longer changes, shown in the preview).
8. Natural editing: tap / long-press / handles / cursor between characters / insert / delete / copy-paste / select all
   / undo / redo / save; accurate at every zoom, rotation, keyboard; keep the design system, improve an existing
   full-screen editor rather than replace it.
9. Engine B — scanned documents: detect native / image-only / OCR-layer / mixed; offline OCR (EN FR ES DE IT AR) with
   word, line, baseline and rotation positions; replacement text matching the scan's look; never claim pixel-perfect
   typography the data does not support.
10. Scanned text removal: accurate masks, edge-aware reconstruction, keep paper texture, rules, signatures, stamps,
    neighbours; no rectangular patches or ghosts; detect unreliable regions; never invent content.
11. Engine C — images: select, replace, remove, add, move, resize, rotate, crop, keep aspect, undo; native image
    objects edited as objects, scan regions as pixels; no resampling of the whole document.
12. Integrity and save: keep bookmarks, links, annotations, forms, layers, metadata, attachments; Save As, overwrite
    only with confirmation, progress, recovery, reopen verification, SAF; signed-PDF warning; visual removal is not
    redaction.
13. Offline first: local processing, no hidden telemetry with document content.
14. Library evaluation (PdfRenderer, PDFium, PDFBox-Android, HarfBuzz, OpenCV, OCR, custom content-stream code) for
    capability, size, memory, licence — "do not add a library merely because it appears powerful".
15. Performance: no ANRs, no full-document rasterisation, low-memory devices, large PDFs, lifecycle.
16. Visual regression (mandatory): edit → export → reopen → render both → pixel diff → zero unexpected changed pixels
    outside the intended glyph region for supported native edits; heatmaps; structural checks; never widen
    tolerances to hide defects.
17. Test matrix (native, scanned, Android experience) — never report a test passed that did not run.
18–20. Phases audit → architecture → native → scanned → images → UX → save → visual tests → optimisation →
    regression → build → final review; iterate reproduce → diagnose → design → implement → test → compare → fix.
21. Deliverables: architecture analysis, root causes, code, comparison results, diff images, pass / fail table,
    performance, build verification, supported / unsupported cases, limits, integration status, models used.
