# Round 22 — owner request (2026-11-13)

Pasted as one message: a generic 21-section prompt, "FABLE 5.2 EXTRA — ULTIMATE ANDROID PDF EDITING ENGINE / PDF NOVA
Android — Professional Native PDF Text Editing, Pixel-Perfect Preservation & Offline Processing". It assumes a Kotlin /
Jetpack Compose app; PDF NOVA is Flutter (PDFium through pdfrx), so the stack-specific parts were mapped to what the
app is. Condensed, section by section (the owner's wording where it sets a rule):

**The golden rule.** "WHEN I EDIT ONE LETTER, ONLY THAT LETTER SHOULD VISUALLY CHANGE. EVERYTHING ELSE MUST REMAIN
IDENTICAL WHEN THE PDF STRUCTURE AND AVAILABLE FONT RESOURCES ALLOW IT." Example: "Invoice Number: 2026-001" →
"2026-002" keeps font family, size, weight, slant, colour, character and word spacing, kerning, baseline, alignment,
line height, paragraph positions, page geometry, tables, images, vector graphics, backgrounds, annotations. "The
exported PDF — not merely the Android preview — is the ultimate measure of success."

1. Role: act as a senior Android / PDF engineering team; make Edit PDF a professional native text editor.
2. Authorization: inspect, refactor, replace algorithms, add free / open-source libraries or native code, write
   tests and fixtures, build visual comparison, optimise, integrate. "Do not repeatedly ask for approval. Do not stop
   after producing an audit … Actually implement, test, and integrate." Restrictions: no paid APIs / SDKs, no forced
   cloud, no new backend, no silent rasterisation, no destructive change to originals, no incompatible licences, no
   redesign, no regressions in other tools, no unverified claims of perfect editing.
3. First: audit the real project (engine, text extraction, fonts, selection, save, tests), find the root causes of
   font changes, shifted text, wrong sizes / colours, spacing differences, wrapping, corrupt output, preview ≠ export;
   write repeatable failing tests; then implement.
4. True native editing: understand content streams (BT/ET, Tj/TJ, Tf, Tm, Td/TD, Tc, Tw, Tz, Ts, Tr, q/Q, cm, Do),
   fonts, encodings, glyph metrics; replace the smallest safe portion; never an overlay, a white rectangle, a page
   image or a rebuilt page; a safe fallback with the limitation stated when exact editing is impossible.
5. Font preservation: TrueType, OpenType, Type 1, Type 0 / CID, embedded and subset fonts, custom encodings, Unicode
   maps; a missing glyph is detected and never silently replaced by a system font.
6. Character-level examples: one letter, a number, coloured text, bold text, a table cell, page 12 of 40.
7. Two modes: A "Precision / Layout Lock" (default: geometry, fonts, baselines kept; overflow and collisions detected;
   never silently shrink or move) and B "Controlled reflow" (optional, for longer text).
8. Touch editing: tap, long press, handles, cursor, insert, delete, undo / redo, zoom, pan, save; accurate coordinates
   at any zoom / rotation / CropBox; the preview shows what is saved.
9. Languages: English, French, Spanish, German, Italian, Arabic (shaping, bidi, mixed scripts).
10. Scanned PDFs: classify (native, image-only, OCR layer, mixed, outlined, encrypted); OCR-assisted editing kept
    distinct from native editing.
11. Offline first: no upload, no paid API, local export, temp-file hygiene, never overwrite the source unasked.
12. Integrity: images, vectors, links, bookmarks, annotations, form fields, metadata, page boxes, rotation,
    transparency, attachments kept; signed PDFs detected and the user warned; old text not merely hidden.
13. Performance: memory, CPU, large files, no ANR / OOM, visible pages only.
14. Libraries and licences: evaluate honestly; nothing AGPL / GPL without resolving obligations; prefer zero cost.
15. Automated pixel testing (mandatory): open, edit, save, reopen, render original and result, compare pixels, find
    unintended differences, check text and structure; "Zero unexpected pixel differences outside the edited character
    region"; no tolerance tricks; difference images and numbers.
16. At least 100 representative scenarios, really executed.
17. Capability levels: 1 exact native, 2 high-fidelity native, 3 controlled layout, 4 OCR-assisted, 5 unsupported;
    never downgrade silently.
18. Phases: audit → proof of concept → core engine → typography → touch UI → layout lock → complex documents →
    offline → automated validation → performance → regression → production integration.
19. Acceptance table (one row per capability; each needs a test).
20. Priorities: visual fidelity, native editing, fonts, integrity, offline, touch, compatibility, performance, UX,
    maintainability.
21. Deliverables: architecture analysis, root causes, code, new architecture, font handling, native editing, layout
    lock, touch selection, offline verification, visual difference reports, test results, performance numbers, build
    verification, supported / unsupported scenarios, limitations, APK / AAB status, further improvements — with
    evidence, nothing fabricated.

Final mandate: "INSPECT THE ANDROID CODE. REPRODUCE THE PROBLEMS. ENGINEER THE SOLUTION. TEST REAL DOCUMENTS. COMPARE
THE OUTPUTS. FIX THE DIFFERENCES. INTEGRATE THE ENGINE. VALIDATE THE FINAL APP."
