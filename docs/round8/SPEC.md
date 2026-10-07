# Round 8 — production UX / document engine / scanner / monetization / account / security / performance pass
Owner request 2026-10-07 ~05:00 (full text condensed; numbers are the owner's). Screenshots 01–17 were shown in chat:
01 scan review light · 02 Files dark (Cloud: "Configuration requise" ×4 incl. SharePoint) · 03 Settings dark (cloud chips)
· 04 scan review dark (washed colours) · 05 Android CamScanner-style quick-action notification · 06 Read Aloud "no text layer,
Run OCR" · 07 Edit PDF Arabic scan with per-word boxes · 08 Sign PDF (small page, permanent Auto-save/Date options, long note)
· 09 High-Speed Scan · 10 Edit PDF duplicate text (new text drawn over the old: "Ben" box) · 11 colour scan reference
· 12 reference "add page" filters (Aucun/Photo/Document/Noir et blanc/Monochrome) · 13 PDF to Office (big "Choose a PDF" panel)
· 14 Redact PDF (long texts, "Redact whole page" button, permanent warning) · 15 reference object controls (X top-right,
resize bottom-right, side handle) · 16/17 Header & Footer (preview, design switch bar, footer overlaps).

Owner pacing: "dont stop at 99% work until usage is over" (overrides the spec's 97 % rule) — commit after every step, keep
HANDOFF + PROGRESS current so a hard cut loses nothing; continue after the reset.

RULES: don't rebuild; don't redesign unrelated areas; keep working features; shared fixes globally; never fake a feature
(app-side + exact missing config); complete = real workflow tested end to end incl. reopened exports; keep branding/red;
reusable components; this prompt beats earlier implementations.

A. Workspace: 1 maximise page area in every page tool (less padding/toolbars/page rows/helper banners/settings before preview/
duplicate tabs/permanent Save). 2 one reusable fullscreen/document-focus mode (hide chrome, keep essentials, obvious exit,
keep zoom/page/edits). 3 compact floating page navigator ‹ 1 / 2 › (no full row, edge arrows hidden/disabled, all tools, not over
content). 4 primary Save/Apply/Export/Convert appears (slide/fade) only after a real change; failures don't activate it.
5 after a tool finishes: result → Done returns to the SAME tool, fresh session.
B. Objects: 6 one manipulation model for every overlay (text, redaction, whiteout, shape, image, signature, stamp, link,
annotation, watermark): delete corner (X or trash, one globally), opposite resize handle, rotation where it applies, drag to
move, compact bounds, handles usable at any zoom; no separate Move mode. 7 one document coordinate system: correct after
zoom/fit/orientation/resize.
C. Hints: 8 pinch hint centred floating ("Pinch with two fingers to zoom", hand animates), no layout height; after first touch →
small faded animated hand at the page's top-right, tap dismisses; follows real page bounds. 9 all tutorial texts centred,
smaller, compact, subtle animation, non-blocking. 10 "More options below": centred hint + arrow → after tap/scroll arrow-only on
the right, always subtly animated, tap scrolls to the next hidden section.
D. 11 smaller colour circles everywhere (keep tap targets), compact palette + "More colors". 12 compact icon toolbars (Crop/
Rotate/Clean/Delete…): no permanent labels (tooltip/semantics/long press), less height.
E. 13 bigger top-bar logo; remove redundant subtitle (Home/Files/Tools) where bottom nav says it; keep tool titles.
F. Files: 14 one add action, never under the bottom nav (remove the hidden big Add Document). 15 Recent: 5 first, "Show more" +10
each, no eager render. 16 remove the description under Connected cloud drives; remove SharePoint from mobile; keep Google Drive,
Dropbox, OneDrive; one-line copy.
G. 17 cloud providers really work (free, official OAuth, connect/browse/import/export/refresh/disconnect, secure tokens; report
exact config). 18 account optional; useful for Pro, sync; email/password any e-mail, Google, Microsoft, Apple where appropriate,
Facebook where appropriate; no fake OAuth (Yahoo = e-mail). 19 Pro: no ads, all AI, all premium tools/templates, no rewarded-ad
gating, real purchase/restore; never trust client-only isPro.
H. 20 Settings order: Appearance, Document & Viewer, Scanner & OCR, Storage, Cloud & Sync, Processing/Offline/Cloud processing,
Security, Account & Plan, Support & About; fewer options/descriptions: title + state + ≤1 line.
I. 21 Android quick-actions notification (like 05): Scan, Edit PDF, Sign PDF, Ask AI, X dismiss; own channel, Android 13+
permission, silent, deep links to the exact tool, disable in Settings, dismissible.
J. Scanner: 22 compact review header [‹ Retake] [1 / 1] [Done · 1]. 23 icon-only Crop/Rotate/Clean/Delete row. 24 smaller Smart
Filters (title, icons, cards, spacing), horizontal. 25 "Pinch or double tap… Hold to see original" → floating hint that collapses.
26 automatic text sharpening in document processing (no halos/noise). 27 colour scans too bright/washed: keep depth, saturation,
contrast; distinct Original/Auto/Document/Color/Grayscale/B&W. 28 fast downscaled preview for sliders. 29 detect finger/pen/clip
over the paper; high confidence → offer removal (inpaint); never silently remove handwriting/signatures; low → ask/leave.
30 on-device ML only if it really helps (hybrid OK, no marketing AI). 31 remove desk/background, perspective-flat page; document
mode: clean bounds. 32 "Make searchable with OCR" OFF by default after a scan. 33 profile + speed up capture→detect→rectify→
cleanup→filters→OCR→PDF.
K. 34 Read Aloud: OCR Text stays in Read Aloud, attaches the text to the session at once (Live Text View + playback), saving a
searchable PDF optional/secondary; reuse the OCR cache.
L. Edit PDF (highest priority): 35 helper ~40 % smaller, centred, separate hand animation, collapses after interaction (same for
Add Text). 36 bigger page. 37 floating page counter. 38 keep original font family/size/weight/italic/colour/char spacing/line
spacing/alignment/baseline/position/rotation. 39 better style detection, normalise subset names, reuse embedded font when
possible, metric-compatible fallback. 40 remove the huge edit-text popup header; compact inspector. 41 grouping: native runs,
lines/phrases/paragraphs, not one box per word. 42 CRITICAL duplicate text: new text drawn over the original (screenshot 10) —
real replacement; OCR/scanned: cover only the needed region; reopened export shows one text only. 43 Add Text: compact helper,
move/resize/delete/rotate.
M. Sign: 44 bigger page. 45 floating 1 / 1. 46 the "Image signature — not a certificate…" note: one small centred line + info
tooltip. 47 remove permanent Auto-save to vault / Include date stamp → contextual "Save to Vault" / "Add Date" while creating.
N. 48 preview first for Page Numbers, Letterhead, Header/Footer, Watermark, Stamps. 49 remove the Watermark | Page Numbers |
Header & Footer switch bar inside a specific tool. 50 Header/Footer: compact Left / Center / Right tabs side by side. 51 big
interactive preview, global pinch hint, floating page nav.
O. 52 PDF→Office & Office→PDF: compact centred [+ Choose / Upload PDF] instead of the big panel. 53 Word tool label "Choose Word
document". 54 new Excel → PDF tool on the same architecture (shared engine). 55 keep editable, high-fidelity output.
P. Redact: 56 "1 area" / "0 areas" (page info in the navigator). 57 ≤2 short lines: "Drag to mark content. Tap a box to move,
resize or delete." 58 "Redact whole page" into the top mode bar. 59 Apply only after ≥1 mark (slide/fade). 60 no permanent
warning; on Apply a dialog "Permanently remove marked content?" / "This cannot be undone after the new PDF is saved." /
Cancel · Permanently redact. 61 true redaction (not recoverable by select/copy/search/extraction).
Q. 62 every template category +1 FREE +3 PRO (really better). 63 Pro: import external design/template files (legal only).
R. 64 free: reserved ad area near the bottom of Home, Tools, Files (not over the nav); Pro never. 65 first ad after ~15 s of active
use at a safe transition; then 3 successful saved/exported documents free; then a rewarded ad resets to 3; only successes count.
66 free AI: all except AI Study and Ask PDF, each use needs TWO rewarded ads (1/2, 2/2), independent of document credits; Pro all
AI, zero ads; official ad provider only.
S. 67 security audit: Keystore, token storage, OAuth/OIDC, exported components, deep links, FileProvider exposure, temp files,
backups, network security config, WebViews, malicious PDF/Office, API auth, server rate limits, logs, hardcoded secrets,
biometric lock, dependency vulns; no passwords/client secrets/AI secrets in the APK.
T. 68 profile + optimise startup, Home, Files, Tools, Viewer, Edit, Sign, Scanner, OCR, conversion, Read Aloud (lazy, bounded
caches, virtualised pages/thumbnails, isolates, reuse OCR/text, no repeated full-res decode, dispose, cancel/progress) without
losing output quality.
U. 69 smaller visuals but safe touch targets + semantics. 70 responsive text: no awkward word breaks, not unreadably small.
V. Order: P0 shared UX (1 canvas, 2 fullscreen, 3 navigator, 4 hints, 5 object controls, 6 conditional Save) → P0 critical
(7 style preservation, 8 grouping, 9 duplicate text, 10 Read Aloud OCR, 11 true redaction, 12 scan quality/perf/background)
→ P1 tool UX (Sign, Scan review, HF/PageNumbers/Letterhead/Watermark, PDF↔Office, Files/Settings) → P1 platform (Drive,
Dropbox, OneDrive, account, notification) → P1/P2 monetisation (banner slots, 15 s ad + 3 docs, 2-ad AI gate, Pro) → P2
(templates, import, object cleanup/AI scan) → full QA + performance.
W. dart format, flutter analyze, flutter test; tests for: page navigator, conditional save/apply, fullscreen, object
move/resize/delete/rotate, edit-text style preservation, no duplicate text, OCR grouping, Read Aloud OCR session, true redaction,
scanner filters + OCR default off, cloud auth states, ad counters, AI 2-ad gate, Pro no-ads/all-AI, settings order, recent 5 +10.
Real device/E2E: light/dark desk scans, colour page, finger/pen, Edit native text, OCR edit, Arabic, Sign, Redact, PDF→Word,
Word→PDF, Excel→PDF, Header/Footer, 100+ pages, light/dark theme; exports reopened and verified.
X. Final audit of every tool (✅/🟡/🔴/☁) → docs/TOOL_STATUS.md + docs/HANDOFF.md, limitations not hidden.
FINAL REPORT (concise, 19 points): 1 canvas/fullscreen/nav; 2 Edit PDF style + duplicate text; 3 scanner; 4 Sign; 5 Read Aloud
OCR; 6 Redact; 7 HF/PageNumbers/Letterhead; 8 PDF↔Office + Excel→PDF; 9 Files/Settings; 10 cloud; 11 account; 12 ads/counters/
AI gate; 13 Pro; 14 templates/import; 15 security; 16 performance; 17 tests; 18 APK path; 19 remaining credentials/backend.
