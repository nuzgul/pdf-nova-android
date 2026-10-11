# Round 13 — owner request (2026-10-11, full text)

Screenshot (owner): an OCR-edited scanned French bank form ("RECETTE DES FINANCES AL / BÖUHAIRAye", "Objet du
virement: Règlement…" in red edit boxes): the edited / moved OCR text is drawn in clean app fonts, visibly not the scan.

---

Continue modifying the EXISTING PDF NOVA Flutter app. Use the attached screenshot as the concrete reference for the
current OCR-edit problem. There are TWO tasks:
1. FIX OCR-BASED EDITING SO THE RESULT STAYS VISUALLY IDENTICAL TO THE ORIGINAL SCANNED PAGE.
2. AUDIT AND CLEAN OLD/UNUSED SCANNER CODE, FILES AND DEPENDENCIES IF THEY ARE NO LONGER NEEDED.
Do NOT redesign unrelated features. Do NOT remove code just because it "looks old" without verifying it is unused.
Do NOT claim success based only on editor preview — verify exported/reopened PDF.

## P0 — OCR-BASED EDITING MUST LOOK LIKE ORIGINAL
Current workflow: user uploads a NON-EDITABLE / scanned PDF → PDF NOVA detects no useful text layer → user runs OCR →
OCR makes text selectable/editable → user edits or even just MOVES text → text appearance changes completely. This is
unacceptable. The OCR-generated editable boxes do not preserve the visual identity of the scanned source. Target: after
OCR, if I edit or move text, the page should look as if the original scanned text was modified naturally; I should NOT
be able to immediately see "this text was recreated by the app."

1. UNDERSTAND THE CURRENT OCR EDITING PIPELINE — audit scanned PDF/image → OCR → word/line boxes → editable object
   model → visual replacement → export PDF. Determine: what the OCR engine returns; word- or line-level boxes; whether
   font family/style is inferred; whether the app simply renders OCR text using default fonts; whether moving text
   causes a full re-render with generic style; whether the original bitmap remains beneath OCR text; whether
   replacement uses white rectangle + new text; whether the searchable-PDF layer is invisible only or also used for
   visual editing. Find the exact root cause.
2. SEPARATE SEARCHABLE OCR FROM VISUAL OCR EDITING — A. searchable PDF (invisible layer: search, copy, selection, Read
   Aloud, AI); B. visual editing (changing visible scanned text). Do not assume the invisible layer is sufficient for
   visual editing; create a proper OCR Visual Edit pipeline.
3. PRESERVE THE ORIGINAL SCAN AS THE BASE IMAGE — keep the scanned page bitmap as the visual source of truth; do NOT
   reconstruct the whole page from OCR text; OCR describes editable regions, the page stays the original scan unless a
   region is edited.
4. STYLE INFERENCE FOR OCR TEXT — per region from the pixels: OcrVisualStyle {estimatedFontFamilyClass,
   estimatedFontSize, weight, italic, textColor, backgroundColor, baseline, characterSpacing, lineHeight, alignment,
   rotation, boundingBox}; approximate from appearance using box geometry, text height, stroke thickness, serif/sans,
   bold/regular, italic/slant, foreground colour sampling, background sampling, line spacing, baseline alignment.
5. FONT MATCHING FOR SCANNED TEXT — classify Serif / Sans Serif / Condensed / Monospace / Handwritten where relevant /
   Bold / Italic; find the closest installed/bundled font (old administrative French forms may resemble Times /
   Liberation Serif / Noto Serif). Do NOT default every OCR edit to Inter/Noto Sans; use metric/visual similarity.
6. MOVING TEXT MUST NOT CHANGE ITS STYLE (very important current bug) — moving changes x/y ONLY, never font family,
   size, weight, colour, spacing, baseline, OCR grouping; the visual-style object travels with the text object.
7. EDITING TEXT — BACKGROUND RECONSTRUCTION — for an edited region: identify the exact original text region, expand the
   mask only as needed, remove original glyph pixels, reconstruct background, render the replacement in the inferred
   style, preserve surrounding lines / borders / stamps / table grid. Do NOT simply paint a large white rectangle (the
   sample has table borders, ruled lines, printed labels, noisy scanned background).
8. BACKGROUND INPAINTING — local reconstruction (pixel interpolation, texture-aware inpainting, OpenCV inpaint where
   suitable, structure-aware); for tables/forms protect nearby straight lines; never erase borders, underlines, stamps,
   neighbouring text, background texture.
9. FORM/TABLE AWARENESS — recognise text inside a table cell, box, bordered field, line, label area; preserve cell
   borders; do not destroy form geometry.
10. KEEP ORIGINAL NOISE/TEXTURE — blend replacement (antialiasing, slight blur matching, contrast, scan noise, opacity)
    subtly; do not degrade the whole page.
11. TEXT COLOR SAMPLING — not pure #000000; sample the real foreground (dark grey / faded black).
12. TEXT SIZE AND BASELINE — from box height, x-height, ascender/descender, neighbours; a changed word stays on the
    neighbours' baseline.
13. OCR GROUPING — group words by baseline, vertical overlap, spacing, style, reading direction, confidence; edit word /
    phrase / line; do not merge unrelated cells.
14. KEEP OCR METADATA — per object: original text, current text, original box, current box, style snapshot, confidence,
    source page, background patch/mask info, dirty status (so moving/editing never loses style).
15. EXPORT ARCHITECTURE — A: original page image + reconstructed edit regions + replacement text + invisible OCR layer,
    or B: new flattened visual page + regenerated invisible OCR layer; searchable text aligned after edits.
16. SEARCHABLE OCR LAYER MUST UPDATE — "Règlement" → "Paiement": search/copy returns Paiement, not the old text.
17. DO NOT DESTROY OCR WHEN SAVING — after export + reopen: natural page, new text visible, search finds new text, old
    text not searchable, neighbouring OCR intact.
18. EXACT TEST — a scanned form like the screenshot: A move only (same style/size/colour after export + reopen); B change
    one word (blends with the form); C edit text in a table cell (border preserved); D edit faded/scanned text (not
    clean app UI text).
19. HANDLE FONT UNCERTAINTY HONESTLY — no true font metadata in a scan; target VISUALLY MATCHED OCR EDITING, not fake
    exact font extraction.
20. QUALITY SCORE — optional internal styleMatchConfidence (size, family class, weight, colour, spacing, baseline); low
    confidence: closest safe match, geometry consistent, never a wildly different style silently.

## P1 — OLD SCANNER CODE AUDIT AND CLEANUP ("We currently use the Google scanner.")
21. IDENTIFY SCANNER IMPLEMENTATIONS — previous custom scanner, Google scanner integration, CameraX/custom camera,
    OpenCV scanner, legacy edge detector, old crop editor, old perspective correction, old scanner UI, unused scanner
    services, obsolete native Android code, duplicate image-processing pipeline; internal dependency map.
22. DO NOT DELETE SOMETHING STILL USED — verify by references/search/build whether needed by Google scanner
    post-processing, OCR, high-speed scan, manual crop, perspective correction, image cleanup, ID scan, book scan, batch
    scan, scan review, existing imports/tests. Only delete truly dead code.
23. REMOVE DEAD SCANNER CODE — Dart files, native Android files, obsolete Gradle dependencies, unused permissions, old
    assets, old models, dead feature flags, unused services/providers, duplicate scanner state, obsolete tests, stale
    references/comments/TODOs.
24. REMOVE UNUSED DEPENDENCIES — pubspec + Android (old camera plugin, OpenCV wrapper, ML model dependency, unused
    scanner SDK, old image-crop library) if unreferenced; then resolve/build cleanly.
25. KEEP SHARED IMAGE PROCESSING IF NEEDED — extract useful shared pieces into clean services
    (PerspectiveTransformService, ImageEnhancementService, CornerGeometryUtils); don't keep a dead scanner for one utility.
26. APK SIZE / BUILD CLEANUP — compare dependency count, APK/AAB size, build warnings, unused assets; report meaningful
    reduction; no risky tiny savings.
27. REGRESSION TESTS AFTER CLEANUP — Google scanner opens, capture, manual corner adjustment, scan review, OCR,
    searchable PDF, ID scan, book scan, batch scan, colour enhancement, no missing assets/classes.
28. PERFORMANCE — no heavy image analysis per frame/drag; style analysis cached once per OCR object; background
    reconstruction only when text actually changes; move-only lightweight.
29. DEBUG MODE ONLY — QA diagnostics: OCR object (original text, style class, chosen font, size, colour, confidence,
    original/current bounds); scanner (active implementation, removed legacy modules); nothing for production users.
30. PRIORITY ORDER — 1 diagnose OCR visual-edit pipeline, 2 fix move-only style preservation, 3 OCR style inference,
    4 background reconstruction, 5 table/form structures, 6 update searchable OCR layer, 7 validate export/reopen,
    8 audit scanner legacy code, 9 remove only proven-unused scanner code, 10 remove unused dependencies/assets,
    11 full scanner/OCR regression tests.
31. HANDOFF RULE — principal changes only ("Improved OCR visual editing to preserve scanned document appearance.",
    "Removed obsolete legacy scanner implementation and unused dependencies.").
32. FINAL TESTS — dart format ., flutter analyze, flutter test, real-device QA; OCR: export and reopen; scanner cleanup:
    fresh APK/AAB from clean state.
STRICT DEFINITION OF DONE — OCR editing not done if moving changes font/style, edited text is obvious modern app text,
table borders disappear, old OCR text stays searchable, or replacement is a white rectangle + generic font. Scanner
cleanup not done if unused legacy scanner remains, required shared code was removed, or scanner regressions appear.
FINAL REPORT (concise): 1 root cause of OCR visual-style loss, 2 move-only result, 3 font/style matching approach,
4 background reconstruction, 5 table/form preservation, 6 searchable-layer update, 7 export/reopen QA, 8 whether old
scanner code existed, 9 legacy architecture removed or retained, 10 unused dependencies/assets removed, 11 APK/AAB size
change if meaningful, 12 flutter analyze/test, 13 remaining limitation. Never say "identical" unless a visual
comparison genuinely supports it.
