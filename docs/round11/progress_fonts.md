# Round 11 — agent "fonts" (P1 items 10–16, font parts of 28 / 30 / 31)

## Contract for agent "text" (FontResolver) — `lib/core/fonts/font_library.dart`
One source of truth for every face the app can write into a PDF. Load is lazy (nothing at app start).

```dart
final lib = FontLibrary.instance;          // tests: FontLibrary(bundle:, storage:, fetch:, manifest:)
await lib.load();                          // manifest + imported fonts + recent list + cache index, once

lib.families                               // List<FontFamilyInfo>: catalog (40 families) then imported (CUSTOM)
lib.family('Montserrat')                   // exact identity only; PDF names are normalised first:
lib.family('ABCDEE+Montserrat-SemiBold')   //   → Montserrat (never a substitute)
lib.compatibleFamily('ABCDEE+Arial-BoldMT')// metric-compatible: Arial/Helvetica → Liberation Sans, Calibri → Carlito,
                                           //   Cambria → Caladea, Georgia → Gelasio, Times → Liberation Serif,
                                           //   Courier New → Liberation Mono (Arimo / Tinos / Cousine list the same)
lib.similarFamily('Verdana')               // look-alike only, NOT metric-compatible (Verdana/Tahoma → Open Sans …)
lib.search('mont', category: FontCategory.sans)
lib.recent / await lib.markUsed('Lora')
lib.setDocumentFonts(['ABCDEE+Arial-BoldMT', 'Calibri']) ; lib.documentFonts   // fed by the editor

FontFamilyInfo f = lib.family('Lora')!;
f.category (sans|serif|mono|arabic|display|handwriting|custom), f.licence ('OFL-1.1'|'UFL-1.0'|''), f.copyright,
f.compatible, f.similar, f.faces, f.weights(italic: false), f.hasItalic
FontFaceInfo face = f.face(weight: 600, italic: true); // nearest REAL face (slant first, then weight); never synthesised
face.weight, face.italic, face.psName, face.bundled, lib.isAvailable(face)   // available = bundled / imported / cached

Uint8List? bytes = await lib.faceBytes('Lora', weight: 700, italic: true);   // null: unknown family / offline & not cached
Uint8List bytes = await lib.loadFace(face, onProgress: (p) {});            // throws FontLoadException(offline|integrity|unavailable)
String family = await lib.flutterFamily(face);   // FontLoader registration of the SAME bytes; use TextStyle(fontFamily: family,
                                                 // fontWeight: FontWeight.values[face.weight ~/ 100 - 1], fontStyle: italic)
lib.registeredFamily(face)                        // sync name once registered (build methods), else null
bool fontCoversText(Uint8List font, String text)  // cmap check (format 4 / 12), e.g. before using a subset face
FontFileInfo parseFontFile(Uint8List)             // safe TTF/OTF validation (throws FontImportException)
await lib.importFont(bytes)                       // → FontFamilyInfo under CUSTOM, stored in app support
```
Exact vs MATCHED for the resolver: `family(name)` hit = same family (EXACT when the face is the same design; the bundled
Liberation / Carlito … are subsets of the full fonts), `compatibleFamily(name)` = MATCHED (metric-compatible),
`similarFamily` = FALLBACK-quality look-alike. Faces for the Office core fonts are bundled (offline).

## Catalog (assets/fonts/library_manifest.json, built by `PYTHONUTF8=1 python tool/fonts/build_library.py`)
40 families, 309 real static faces (weights 300–800, italics where the family has them): 49 bundled (already in the APK:
assets/fonts, hf/, nova/), 260 downloadable (61.6 MB if ALL were fetched; one face is 30–700 KB).
- Sans: Inter, Roboto, Open Sans, Lato, Montserrat, Poppins, Nunito, Source Sans 3, Work Sans, Noto Sans, Ubuntu, Raleway
- Document-compatible: Liberation Sans + Arimo (= Arial/Helvetica), Carlito (= Calibri), Liberation Serif + Tinos
  (= Times), Gelasio (= Georgia), Caladea (= Cambria), Liberation Mono + Cousine (= Courier New)
- Verdana / Tahoma / Trebuchet: no metric-compatible open font exists → listed honestly as "similar": Open Sans
  (Verdana, Tahoma), Noto Sans (Tahoma, Segoe UI), Ubuntu (Trebuchet MS). DejaVu Sans skipped (Bitstream Vera licence,
  not on the pinned sources, and still not metric-compatible).
- Serif: Noto Serif, Source Serif 4, Merriweather, Lora, Libre Baskerville (+ the compatible ones)
- Mono: Roboto Mono, Source Code Pro, Noto Sans Mono (+ Liberation Mono, Cousine)
- Arabic: Noto Naskh Arabic, Noto Sans Arabic, Noto Kufi Arabic, Amiri, Cairo, Tajawal — every face checked by the tool
  to map all 89 presentation forms U+FE82–FEFC the app's shaper (arabic_shape.dart) emits.
- Display / handwriting: Playfair Display, Caveat, Dancing Script, Pacifico, Great Vibes
Sources: static TTF from google/fonts pinned at commit 51303ca9e8ac; variable-only families → Google's own static
instance per weight (fonts.gstatic.com, versioned URL). The tool checks every face: no fvar, OS/2 weight + italic flag
as listed, Basic Latin (or Arabic forms), fsType not restricted, renamed PS names (novaPsName) unique.
Licences: OFL-1.1 for all but Ubuntu (UFL-1.0: free use, redistribution and embedding of the unmodified font allowed;
we download it unmodified). Preview subsets are renamed "NovaPreview<n>" (no Reserved Font Name on a modified font).

## Done
- [x] font_library.dart (contract above), build_library.py, manifest, previews (199 KB), library LICENSES.txt. (cbe2a05)
- [x] Export (owner #15) (bd3c806): `TextItem.family` + `weight`; `applyEdits` → `libraryFaceBytes` (FontLibrary bytes,
  cmap coverage check: text the face cannot draw keeps Inter / Noto Naskh instead of empty boxes) → new Add Text entry
  point in pdfium_edit.dart: `PdfiumPage.addViewText(..., fontBytes:, fontKey:, anchor:)` — embeds the face under its
  Nova PS name (whole program), never fake bold / slant, shapes RTL to presentation forms in visual order (this also
  fixes the old Add Text Arabic, which was written unshaped), places centred / right runs on the measured width and
  returns it (underline). editText / existing-text replacement untouched. The canvas previews a TextItem in
  `FontLibrary.flutterFamily(face)` = the same bytes (unique FontLoader family per face, face's own weight / slant);
  baseline from the face's ascent / descent like Flutter's 1.25 line.
- [x] Picker (owner #10, 12, 13, 16) (8211e72): `lib/features/pdf_editor/font_picker.dart` — Search fonts…, DOCUMENT
  FONTS (fonts of the pages Edit Text read, mapped to the same / compatible / similar family), RECENTLY USED, SANS SERIF,
  SERIF, MONOSPACE, ARABIC, DISPLAY / HANDWRITING, CUSTOM + Import font. Rows preview their face ("The quick brown fox" /
  "نص تجريبي") from the preview subset, loaded when the row is built (placeholder meanwhile); weight chips = real faces
  only, Italic only with an italic face; cloud icon → progress ring → check. Editor: focus-bar font chip
  (Key addTextFont, shows the family in its face) and a font chip in the Add Text tool panel (Key addTextToolFont);
  Bold / Italic buttons switch to the family's real faces (disabled when none); boxes refit to the measured width; new
  text defaults to library Inter. l10n: tool/l10n/*_r11fonts.json (21 keys + 3 weight names).
- [x] Licence page entry (68a6bfc) — LicenseRegistry closure, lazy (runs only when the licence page opens).
- [x] Import (owner #16): FileType.any + content validation (`parseFontFile`: size ≤ 15 MB, sfnt magic 0x00010000 / 'true'
  / 'OTTO', 'ttcf' refused, table records in bounds, cmap/head/hhea/hmtx/maxp/name + glyf&loca or CFF/CFF2, head magic,
  unitsPerEm, Unicode cmap format 4/12 in bounds, readable name, OS/2 fsType "restricted licence" refused). Stored in
  app support (`fonts/custom/<sha256>.ttf|otf`, `custom.json`); a name already in the catalog becomes "Name 2".
  Limit: CFF-outline OTFs import and preview, and PDFium embeds them (FontFile2 is all FPDFText_LoadFont writes); PDFium
  and pdf.js render them, strict readers may not — TTF / TrueType-outline OTF is the safe choice.

## Evidence
- Host `flutter test test/core/font_library_test.dart` (15 green): catalog / search / category / compatible + similar /
  document fonts / nearest real face / recents; every bundled asset matches its pinned SHA-256; REAL HTTP download from a
  local server (39 ms), progress, atomic cache, offline from cache; truncated cache → re-download; tampered bytes →
  `FontLoadError.integrity`, nothing cached; offline + not cached → `FontLoadError.offline`; import validation (random,
  short, > 15 MB, ttcf, half file, table out of bounds, numTables 0, no cmap, bad head magic, restricted fsType);
  EXPORT → reopen with PDFium: embedded PS name = novaPsName(face) and program size = face size for Montserrat SemiBold,
  Lora Italic, Roboto Mono (downloaded through the pinned-URL path from test/fixtures/fonts), Noto Naskh Arabic,
  Liberation Serif Bold, an imported TTF; render NCC vs a package:pdf reference in the same face: Montserrat SemiBold .98,
  Lora Italic .95, Roboto Mono .96, Noto Naskh Arabic .93, Liberation Serif Bold .94; control SemiBold vs Regular .27;
  centred / right runs on the box; Arabic in a Latin family falls back to Naskh.
- `test/widget/font_picker_test.dart`: sections, compatible note, six real weights + Italic, search, select (bundled),
  SemiBold downloaded + cached + applied.
- Emulator (Paperly_API35, debug build, `integration_test/round11_fonts_device_test.dart`): REAL downloads —
  Montserrat 600 (gstatic) 2.2 s, Lora 400i 0.4 s, Roboto Mono 0.7 s, Poppins 700 (google/fonts GitHub) 1.5 s, Caveat
  1.3 s, Noto Sans Arabic 700 1.2 s; bundled faces 6–9 ms; export of 9 families 572 ms; reopened: all 9 embedded with
  the face's PS name + whole program; page render docs/round11/fonts/r11_fonts_export.png (Arabic joined, RTL);
  offline reload of every downloaded face from the cache 10–46 ms.

- Emulator, real editor UI (same test, 2nd case): Add Text → font chip → picker (512 ms) → search "Lora" → Lora →
  Italic (both downloaded) → canvas shows Lora Italic → Save as new PDF → reopened: NvLoraItali, whole program
  (docs/round11/fonts/r11_font_picker*.png, r11_font_lora_canvas.png).

## Open / for others
- `test/widget/edit_sign_layout_test.dart` "Edit Text inspector … compact" fails since 44f4439 (text agent's QA
  diagnostics line makes the inspector sheet 528 px > 400 in debug test runs); passes at 8211e72. Not a fonts change.
- Not done: per-weight previews in the weight row (labels only); DejaVu Sans (licence / not metric-compatible).

## Performance (item 28)
- App start: zero — nothing references FontLibrary before the editor; the licence closure is lazy.
- Editor open: catalog JSON parse in the background (288 ms debug/JIT on the emulator, includes creating the cache dir).
- Picker open (tap → sections built, incl. sheet animation): 532 ms debug on the emulator; previews load per visible row.
- First download 0.4–2.2 s per face on the emulator's network; cached load 10–46 ms; bundled 6–9 ms.
- APK: +314 KB raw / ≈155 KB deflated (manifest 99 KB, 40 preview subsets 199 KB, licences 17 KB); no new font file
  bundled (the 49 bundled faces were already in the APK).

## Notes
- Copy / search text of shaped Arabic: PDFium's ToUnicode maps some joined forms back to their Persian twins
  (e.g. medial yeh → ی), as for every shaped write (editText too); the rendering is correct.
