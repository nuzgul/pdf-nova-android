# Round 11 — agent "text" (P0 items 1–9, text parts of 29 / 30 / 31)

Owner's complaint: edited existing text visibly differs from its neighbours (family, size, weight, colour, spacing,
baseline) and old text may stay visible. Round 8 had tests for this; they passed because they only used package:pdf
pages with the standard-14 fonts. This round measured the real thing — Word / Excel / PowerPoint PDFs with embedded
ArialMT / Calibri / Cambria / Georgia / TimesNewRoman subsets (test_assets/conversion/*.ref.pdf) — on the EXPORTED
file, reopened with PDFium and Syncfusion.

## 1. Audit — how Edit Text works today (code references)

**A. Content-stream editing.** Yes, for true PDF text. `PdfiumPage.editText` (lib/core/pdf/pdfium_edit.dart) either
re-sets the object in place (`FPDFText_SetText` on the existing text object, same font resource, same matrix) or
appends new text object(s) (`FPDFPageObj_CreateTextObj` + `FPDFText_SetText`, matrix copied from the original) and the
caller (`applyEdits`, lib/features/pdf_editor/edit_items.dart) removes the original object and its twins /
line members (`FPDFPage_RemoveObject`). `FPDFPage_GenerateContent` then rewrites the page's content stream.

**B. Cover + redraw.** Only for scanned / OCR pages: `applyRecognized` paints a patch in the sampled paper colour over
the recognised line's box and writes the new words over it (the scan image itself is never changed). True text is
never covered.

**C. Overlay.** Only in the editor preview (page_edit_canvas.dart `_existingOverlay`): a white box hides the
original words and the replacement is drawn with Flutter text in the resolved family. Nothing of this is exported.

**D. What PDFium exposes (all already bound through pdfium_dart and used in `_textStyle` / `_fontFacts` /
`_TextIndex`):** `FPDFTextObj_GetFont`, `FPDFFont_GetBaseFontName` (subset prefix included), `FPDFFont_GetWeight`
(a StemV estimate, see E3), `FPDFFont_GetItalicAngle`, `FPDFFont_GetFlags`, `FPDFFont_GetIsEmbedded`,
`FPDFFont_GetFontData` (the embedded program bytes), `FPDFFont_GetAscent/Descent`, `FPDFFont_GetGlyphWidth`,
`FPDFTextObj_GetFontSize`, `FPDFPageObj_GetMatrix` (text matrix: size × scale, rotation, skew, origin),
`FPDFPageObj_GetFillColor` / `GetStrokeColor` / `GetStrokeWidth`, `FPDFTextObj_GetTextRenderMode`,
`FPDFText_GetCharOrigin` / `GetLooseCharBox` per character (baseline and glyph boxes; letter / word spacing is
inferred from the origins because PDFium does not expose Tc / Tw), `FPDFText_LoadFont` (embed a TrueType program),
`FPDFText_LoadStandardFont`. Not exposed: Tc / Tw / Tz as values, the font dictionary's Subtype / Encoding / ToUnicode,
kerning arrays as such. `PdfFontDescriptor` (lib/core/pdf/pdf_fonts.dart) carries all of it; it is the owner's
`PdfTextStyle` (alias + the named getters postScriptName / normalizedFamily / fontSize / fontWeight / opacity /
fillColorHex / rotation; alignment and line pitch sit beside it in `SourceTextStyle`).

**E. Why the replacement looked different — measured root causes** (test/e2e/r11_text_audit_test.dart, kept as the
measuring harness):

1. **Candidate order preferred a NON-embedded standard-14 face over the bundled twin.** For an embedded ArialMT /
   TimesNewRoman / CourierNew subset lacking a typed character, `_candidates` tried standard Helvetica / Times /
   Courier (not embedded) before Liberation Sans / Serif / Mono. A non-embedded font is drawn with whatever the viewer
   substitutes: PDFium (PDF NOVA, Chrome, Drive on Android) uses its internal Foxit Sans — a Helvetica clone that is
   visibly not Arial (R, G, a, t, 1) — and other readers something else. The most visible "different font" case.
2. **Subset coverage was judged from the page, not from the program.** The object's own font was reused only when
   every new character was already drawn with it on that page. Word embeds the characters of the whole document, so
   a character used on another page forced a substitute face for the whole run.
3. **Weight came from PDFium's StemV heuristic.** Word writes StemV 40–52 for regular Arial / Calibri / Cambria:
   `FPDFFont_GetWeight` returns 200–300, the inspector labelled every regular Word run "Light".
4. **"Fit size" was the default**: a longer replacement was scaled down (to 85 %) — a visibly smaller run.
5. **Justified lines exploded into one object per glyph.** Word justifies with Tw; PDFium's `FPDFPage_GenerateContent`
   drops Tc / Tw (measured: the regenerated stream has no Tc/Tw operator; TJ kerning arrays ARE kept), so the
   existing workaround split every spaced object into single-glyph objects: 42 → 207 objects on the Word fixture after
   one edit, and the next edit of that file sees glyph soup.
6. **A text object with no colour operator** (the PDF default black) made `FPDFPageObj_GetFillColor` report nothing;
   the zeroed buffer gave a transparent replacement.
7. **Right-to-left lines were anchored on their left edge**, so a shorter / longer Arabic replacement moved its right
   edge (the pptx heading moved by 83 pt).
8. **Shaped Arabic verification failed on PDFium's own ToUnicode** (see Engine limits): "جدول" could not be written at
   all, the inspector said "no font can write this".
9. (device) `PdfFontPack.ready()` returned the shared pack while a page's families were still loading → an edit
   applied right after opening fell through to the nearest face / Inter.

## 2. What changed (owner, round 11)

- **lib/core/fonts/font_resolver.dart (new)** — `SfntFacts.parse` reads the embedded program (OS/2 usWeightClass,
  fsSelection italic, fsType, and the set of unicodes that really have an outline: cmap formats 4 / 12 + loca; a
  subsetter's synthetic cmap — package:pdf numbers glyphs from 0 — is detected and ignored). `resolveWeight`: name
  token → OS/2 weight → ForceBold flag → StemV only tells bold from regular. `planFaces` is the FontResolver: own
  program (EXACT) → same non-embedded standard family (EXACT) → full face of the same family from the FontLibrary
  (agent "fonts"; only faces that need no download) or the bundled registry (EXACT, notice "same family") → metric
  twin (MATCHED: Arial/Helvetica → Liberation Sans, Calibri → Carlito, Cambria → Caladea, Georgia → Gelasio, Times →
  Liberation Serif, Courier → Liberation Mono) → nearest bundled face of the class (FALLBACK) → standard-14 (FALLBACK,
  viewer-dependent) → Inter / Noto Naskh (FALLBACK, never silently). Every step carries a `reason` for QA.
- **pdfium_edit.dart** — `_candidates` maps the plan to PDFium faces; own-font coverage = page characters OR the
  program's cmap/glyf; `_fontFacts` parses the program once per font and keeps a process-wide cache
  (`_factsCache`, item 28); fill colour defaults to opaque black when PDFium reports none; `_verify` also demands ink
  (a font whose /Widths cover a character its program lacks extracts fine and draws nothing); word-spaced lines
  (Tc ≈ 0) are split per WORD, not per glyph (`_glyphObjects`, `_preserveSpacing`); shaped Arabic verification
  tolerates PDFium's ToUnicode losses (subsequence ≥ 60 %, order kept); lam-alef compared in either order.
- **pdf_fonts.dart** — `PdfTextStyle` alias + getters; `FontResolution.reason` / `.label` (EXACT / MATCHED /
  FALLBACK); `FontNotice.sameFamily`; `PdfFontPack.ready()` waits for an in-flight load; `libraryProvider` hook
  (default: `FontLibrary.instance`, available faces only) and `faces` index for the resolver.
- **bundled_fonts.dart** — "SemiBold" / "ExtraLight" read as one token (was 700 / 300 → the second token won); a Nova
  PostScript name cut to the original length ("NvLiberationSa") resolves back to its family.
- **edit_items.dart** — `TextObjectEdit.fit` defaults to Expand (exact size); right-to-left lines keep their right
  edge (`withParagraphStyle`).
- **editor_workspace.dart (inspector)** — Detected line: family · weight as the PDF has it (Thin … Black, e.g.
  "Calibri · Regular · 10 pt · #000000") · size to 0.1 pt · colour hex; "Same family: X (full font)" note; Fit is
  preselected only when the natural width would run into the next run on the same line, else Expand; QA / debug
  builds (`kDebugMode || appFlavor == 'qa'`) get a `textDiagnostics` line: PDF font (subset / embedded KB), normalized
  family, match EXACT/MATCHED/FALLBACK + reason, size (Tf), weight, colour, Tc/Tw/Tz, baseline + rotation, bounds.
- l10n: editFontThin / ExtraLight / Medium / SemiBold / ExtraBold / Black / SameFamily (en + fr ar es de it).

## 3. Measured on the exported, reopened files (test/e2e/edit_text_round11_test.dart, crops in docs/round11/text/)

See docs/round11/text/RESULTS.md (written by the test with R11_CROPS=1). Every case: family / size (±0.06 pt) /
weight / slant / colour / baseline (Δ 0.00) kept, the new words once (PDFium and Syncfusion), the old words gone where
the line was, ink in the box not doubled, the rest of the page unchanged (< 0.3 % of pixels at 100 dpi).

| case | PDF font | resolution | written as |
|---|---|---|---|
| Word Arial regular, typed letters in the subset | ArialMT (embedded) | EXACT, re-set in place | ArialMT |
| Word Arial regular, "Zq" not in the subset | ArialMT | MATCHED Liberation Sans 400 | NvLiberationSa |
| Word Arial bold / bold italic #C00000 | Arial-BoldMT / -BoldItalicMT | MATCHED Liberation Sans 700 / 700 italic | NvLiberationSansBol… |
| Word Times New Roman regular / italic | TimesNewRomanPSMT / PS-ItalicMT | EXACT / MATCHED Liberation Serif italic | |
| Word Calibri 9.96 pt in / out of subset | Calibri | EXACT / MATCHED Carlito | Calibri / NvCarlitoRegula |
| Word Georgia 12.96 / Georgia-Bold 24 pt #1F3A68 centred | Georgia / Georgia-Bold | MATCHED Gelasio 400 / 700, centre kept | |
| Word Cambria (header, two-column body) | Cambria | MATCHED Caladea | |
| Word justified paragraph (Tw 0.50) | Calibri | EXACT, per-word objects, words where they were | |
| Excel Calibri cell / white 18 pt bold heading | Calibri / Calibri-Bold | EXACT / EXACT (#FFFFFF kept) | |
| package:pdf "ABCDEE+ArialMT" subset, 3582 → 4917 / "Zq" | Liberation Sans as ArialMT | EXACT in place / MATCHED Liberation Sans | |
| Montserrat Italic 10.5 #242424, Lato Bold 8.5, Roboto 24 | embedded subsets | EXACT (bundled full face of the same family) | |
| Noto Naskh digits | NotoNaskhArabic | EXACT (full Naskh) right edge kept | |
| PowerPoint Arabic in an ABCDEE+ArialMT subset | ArialMT | FALLBACK Noto Naskh (engine limit), size + right edge kept | |
| hand-written page without colour operator | Helvetica | EXACT, opaque black | |

Grouping (item 8): the Excel table's five bold labels on one baseline stay five units; the two-column newsletter has no
unit crossing the gutter; words / glyphs of one line in one style ≤ 0.9 em apart are one unit (unchanged rule);
justified lines no longer come back as single glyphs after an edit.

## 4. Engine limits (honest)

- **Metric twins are the ceiling for Arial / Calibri / Cambria / Georgia / Times** when the subset lacks a typed
  character: no open full face of those fonts exists; Liberation Sans / Carlito / Caladea / Gelasio / Liberation Serif
  share the advance widths (line breaks and boxes stay) and are embedded, so every viewer shows the same thing. The
  inspector says "Metric-compatible: …", QA diagnostics say MATCHED + reason.
- **Arabic in a Latin-named subset (Arial / Calibri from Office)**: PDFium has no shaper and Office's ToUnicode maps
  the shaped glyphs to base letters, so a re-set Arabic run goes to the app's Noto Naskh (FALLBACK, shaped by
  arabic_shape.dart). Size and the right edge are kept.
- **PDFium's generated ToUnicode for a font loaded with `FPDFText_LoadFont` loses some Arabic final / isolated forms
  on text extraction** (waw in "جدول", ra and teh marbuta in "فاتورة", ain final …) although every glyph is drawn.
  Measured with the full Noto Naskh and with a de-duplicated cmap (worse). Consequence: the exported text layer of a
  re-set Arabic run may miss those letters for search; rendering is complete. The OCR text layer is unaffected (it uses
  assets/fonts/ArabicTextLayer.ttf). Verification of shaped runs therefore accepts a subsequence (≥ 60 %, order kept).
- **Tc + TJ kerning in the same object**: `FPDFPage_GenerateContent` keeps TJ kerning but drops Tc / Tw; a constant Tc
  is inferred and reproduced per glyph, a Tc on top of varying kerning is not inferable and is lost on that page.
- **Type3 fonts, fonts with a restricted-licence fsType, programs PDFium cannot re-encode**: never re-set; the twin /
  nearest / Inter chain applies and the notice says so.
- **Text inside Form XObjects** is not listed by Edit Text (top-level objects only) — unchanged.
- Fallback faces are embedded under their Nova PostScript name ("NvCarlitoRegula"): another tool shows that name; the
  family still resolves on re-edit.

## 5. Tests

- test/core/font_resolver_test.dart (11): identity names the owner listed, weight rule, sfnt facts on the bundled
  TTFs, plan order (own → twin → nearest → standard → Inter; library beats twin; Naskh digits; restricted licence).
- test/e2e/edit_text_round11_test.dart (15 cases above; `R11_CROPS=1` writes docs/round11/text/*.png + RESULTS.md).
- test/e2e/r11_text_audit_test.dart: the measuring harness (prints, no assertions) incl. what GenerateContent keeps.
- Kept green: pdf_font_edit_test, edit_style_e2e_test, editor_e2e_test, edit_existing_inspector_test (updated for the
  Expand default and the colour hex), edit_text_preview_test, ocr_edit_test, editable_ocr_test, editor_model_test,
  bundled_fonts_test, round8_gaps_test, focused_edit_test.
- integration_test/round11_text_device_test.dart: emulator, real app + inspector + Save as new PDF, reopened.

## 6. Also found and fixed on the way
- **Spaces became boxes** when a line was re-set in place in a CID subset that has no space glyph (package:pdf sets
  words as separate objects, so PDF NOVA's own PDFs): PDFium's `FPDFText_SetText` wrote glyph 0 for every space and
  text extraction could not see it (the crop did). Such a line is now written one object per word in its own font,
  the words spaced as the original (`_wordGap`, from the words' pen origins); test asserts a blank gap.
- The QA diagnostics sit behind an info icon in the "Detected" row (dialog) so the inspector sheet stays under 400 px
  (edit_sign_layout_test).
- `PdfFontPack.ready()` waits at most 3 s for a warm() in flight (a stuck one must not block an edit).
- test/widget/ocr_edit_test.dart: the first measure also loads the library catalog → tries 40 → 200 like its sibling.

## 7. Status
- Host: font_resolver_test 11/11, edit_text_round11_test 15/15, pdf_font_edit_test, edit_style_e2e_test,
  editor_e2e_test, edit_existing_inspector_test, edit_text_preview_test, ocr_edit_test, editable_ocr_test,
  editor_model_test, bundled_fonts_test, round8_gaps_test, focused_edit_test, edit_sign_layout_test, a11y_audit_test,
  compact_toolbars_test, font_library_test: all green (118 + 40); flutter analyze clean on the touched files.
- Device: integration_test/round11_text_device_test.dart on emulator-5554 (see the end of this file).
- Commits: 44f4439 (resolver, model, inspector, tests, crops), + the per-word / RTL / diagnostics-icon commit.
