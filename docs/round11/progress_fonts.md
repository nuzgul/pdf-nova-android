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
- [x] font_library.dart (contract above), build_library.py, manifest, previews (199 KB), library LICENSES.txt.

## Next
- picker UI, Add Text export wiring (pdfium_edit.dart addViewText entry point), licence page, tests, device checks.
