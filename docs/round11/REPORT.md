# Round 11 — final report (2026-10-10)

Request: `docs/round11/OWNER_REQUEST.md`. Details: `progress_text.md`, `progress_fonts.md`, `progress_scan.md`.

**1. Root cause of the original-style loss.** Edit Text never knew which font the PDF really used. A subset name
("ABCDEE+Calibri") was not resolved, and the embedded program's weight, italic flag and real glyph set were never
read. So any character missing from the subset made the whole edit fall back to the app font (Inter). The old tests
missed this because they only used standard-14 fonts made by package:pdf, never real Word / Excel / PowerPoint subsets.

**2. Existing-text font detection.** New FontResolver (`lib/core/fonts/font_resolver.dart`). It parses the embedded
program (OS/2 weight, italic, licence flags, glyphs that really have an outline), normalises the name, then tries in
order: own font → same family in full → metric twin → nearest face. Every result is tagged EXACT, MATCHED or
FALLBACK, and QA builds show it in the inspector.

**3. Family / size / weight / colour preservation** (measured on exported, reopened PDFs, 15 cases incl. Word,
Excel, PowerPoint and Arabic): family, size (±0.06 pt), weight, slant, colour and baseline (Δ 0.00) are all kept.
For Arial, Calibri, Cambria, Georgia and Times, when the subset lacks a typed character, the best possible is a
metric twin (MATCHED): same widths, embedded, so line breaks don't move. Crops: `docs/round11/text/`.

**4. Duplicate-text replacement.** The new words appear exactly once (checked with both PDFium and Syncfusion), the
old words are gone, there is no doubled ink, and the rest of the page is unchanged (< 0.3 % of pixels differ).
Scanned / OCR pages still use cover + redraw.

**5. Add Text font families.** 40 families / 309 real faces (Light–ExtraBold + italics where they exist): sans, serif,
mono, Arabic, display, handwriting, plus Office-compatible fonts (Arial → Liberation Sans, Calibri → Carlito, and so
on). Searchable picker with sections and a live preview of each font; custom TTF / OTF import.

**6. Loading / caching / embedding.** 49 faces are bundled. The other 260 download on first use (30–700 KB each),
are checked against a pinned SHA-256, and are cached so they work offline afterwards. Nothing loads at app start.
The exported PDF embeds the exact chosen face, verified by reopening (e.g. Montserrat SemiBold, Lora Italic,
Noto Naskh Arabic).

**7. Coloured planar-object detection architecture.** Edges from colour as well as brightness, also on the live
camera now (it used to send brightness only). Six segmentations, including dark, colourful and unlike-the-background
regions, not just "bright paper". Blob outlines are snapped to straight edges, the fourth side of a box can be found
freely, and outlines made of the desk out to the frame are penalised. Full-resolution re-detection and refinement
after capture, with colour edges used only inside a coloured outline. The live outline stays a thin dashed line
until the detection is ready (it no longer looks confident when it isn't). Corners you correct by hand are used exactly.

**8. Medicine / product-box real-device test results.** First real photos received 2026-10-10 (3 on disk, on a white
table; 6 more sent in chat did not arrive as files). Detection: red loyalty card ✅ found (≈ 1–2 % off);
Aciclovir tube box ❌ (its 3.2 : 1 face is over the detector's 2.4 : 1 shape limit, and its short ends are too short
to become lines: the chosen outline is the box top plus plain white table); Ibucare silver blister ❌ (foil on white,
no outline near it is even generated). Fixes for both were tried and measured but NOT shipped: they solved the box
in isolation and made other cases worse (`progress_scan.md`). Colour: the card was whitened by AUTO (crimson → bright
red, 41 % clipped); fixed (AUTO → Object when ≥ 25 % of the surface is coloured): 0 % clipped, saturation kept.
No phone was connected, so the live camera path has not been tried. Only synthetic scenes and your notebook
screenshot were measured. Synthetic corner error, still / live: blue box on wood 1.30 / 6.13 %, lotion 3.04 / 2.89 %,
cookie box 0.72 / 1.56 %, cards 0.04 / ≤ 0.54 %, kraft box with a shadow 2.65 / 3.43 %, low-contrast red carton
2.79 / 1.93 %. A small red carton (≈ 1 % of the frame) is never found. Your notebook screenshot: 20.7 %. The
original image finds the cover at ≈ 3 %, but after JPEG compression the left side snaps onto the spiral binding.
9 of the 13 benchmark scenes still miss the strict limits (1.5 % still, 3 % live). **So the scanner is NOT "done"
by your definition yet.**

**9. Colour preservation.** AUTO now picks Paper, Colour document or Object per page; you can override with Original,
Auto, Document, Color, Object, B&W or Grayscale. Object never whitens or desaturates (linear-light white balance
from neutral highlights only, a highlight shoulder, mild local contrast). Results on coloured objects with AUTO:
highlight clipping 0.0 % everywhere (was 2–38 %); colour difference ΔE00 1.2–2.6 from the camera (was 4.3–40.6);
saturation kept (kraft box 0.68 → 0.71, was 0.15). The colour-document profile keeps the page's own saturation (×1.00).

**10. Premium animation.** One faint highlight sweep plus a 1.00 → 1.015 → 1.00 breath every 9–12 s. No bouncing,
stars, spinning or glow pulse. It stays still with reduced motion, and tests pin the amplitude.

**11. Performance** (host). Fonts: nothing at startup; bundled face 6–9 ms, cached 10–46 ms, first download 0.4–2.2 s
on the emulator. Scanner capture: 1.95 → 2.16 s (detect +71 ms, refine +121 ms); export unchanged (3.27 → 3.31 s).
Live frame ≈ 100–108 ms on host JIT (master 98–104 ms); the phone runs AOT in a background isolate.

**12. flutter analyze / test.** analyze: no issues. Full suite (2026-10-10): 10 failures, all scanner benchmarks:
the 9 coloured-object scenes over the strict limits (`scanner_planar_test`) and the real light-desk photo
(`scanner_benchmark_test`: corners 1.60 % are within the 2 % limit, but a 2.3 % sliver of desk shows at the top
right, limit 0.5 %; master cropped ≈ 2 % into the page instead). Every other test passed; ~11 skipped (no real
scanner photos yet / environment-gated).

**13. Remaining PDF-engine limitations.** PDFium has no Arabic shaper: Arabic typed into a Latin-named Office subset
falls back to the app's Noto Naskh, keeping size and right edge. Its generated text layer can lose some Arabic
final / isolated forms for search, although the rendering is complete. A Tc spacing on top of varying TJ kerning
can't be reproduced. Type3 fonts and restricted-licence fonts are never re-set. Text inside Form XObjects isn't
listed. Scanner (not PDF): see 8.

**QA build:** `dist/PDF-NOVA-1.0.0-qa-arm64.apk` (rebuilt 04:22 with the card colour fix; 88.1 MB, arm64, QA flavor = Pro unlocked, Google sample ad ids). Phone QA of
this build not done: no device connected. To check on the phone: scanner (dashed outline until ready, AUTO / Object
chips, QA info icon in review), Edit Text on a Word PDF, Add Text font picker.
