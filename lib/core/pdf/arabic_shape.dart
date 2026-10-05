// Arabic contextual shaping to Unicode presentation forms (U+FB50–U+FDFF, U+FE70–U+FEFF) for text drawn through
// PDFium, which has no OpenType shaper: a font's cmap maps each presentation form straight to the joined glyph.
//
// The substitution tables below are copied from package:pdf 3.13.1, lib/src/pdf/font/arabic.dart
// (Copyright (C) 2017, David PHAM-VAN <dev.nfet.net@gmail.com>, Apache License 2.0, http://www.apache.org/licenses/LICENSE-2.0).
// The joining logic is written here instead of reused because package:pdf's `convert` reverses the letters of each
// word for its own layout engine; [shapeArabic] keeps reading order so `visualOrder` (pdfium_edit.dart) can apply
// the bidi reversal afterwards, as it does for unshaped text.

/// Letter → [isolated, final, initial, medial]; two entries for letters that only join to the preceding letter,
/// one for letters that never join.
const Map<int, List<int>> _forms = {
  0x0640: [0x0640, 0x0640, 0x0640, 0x0640], // ARABIC TATWEEL
  0x0621: [0x0621], // ARABIC LETTER HAMZA
  0x0622: [0x0622, 0xFE82], // ARABIC LETTER ALEF WITH MADDA ABOVE
  0x0623: [0x0623, 0xFE84], // ARABIC LETTER ALEF WITH HAMZA ABOVE
  0x0624: [0x0624, 0xFE86], // ARABIC LETTER WAW WITH HAMZA ABOVE
  0x0625: [0x0625, 0xFE88], // ARABIC LETTER ALEF WITH HAMZA BELOW
  0x0626: [0x0626, 0xFE8A, 0xFE8B, 0xFE8C], // ARABIC LETTER YEH WITH HAMZA ABOVE
  0x0627: [0x0627, 0xFE8E], // ARABIC LETTER ALEF
  0x0628: [0x0628, 0xFE90, 0xFE91, 0xFE92], // ARABIC LETTER BEH
  0x0629: [0x0629, 0xFE94], // ARABIC LETTER TEH MARBUTA
  0x062A: [0x062A, 0xFE96, 0xFE97, 0xFE98], // ARABIC LETTER TEH
  0x062B: [0x062B, 0xFE9A, 0xFE9B, 0xFE9C], // ARABIC LETTER THEH
  0x062C: [0x062C, 0xFE9E, 0xFE9F, 0xFEA0], // ARABIC LETTER JEEM
  0x062D: [0x062D, 0xFEA2, 0xFEA3, 0xFEA4], // ARABIC LETTER HAH
  0x062E: [0x062E, 0xFEA6, 0xFEA7, 0xFEA8], // ARABIC LETTER KHAH
  0x062F: [0x062F, 0xFEAA], // ARABIC LETTER DAL
  0x0630: [0x0630, 0xFEAC], // ARABIC LETTER THAL
  0x0631: [0x0631, 0xFEAE], // ARABIC LETTER REH
  0x0632: [0x0632, 0xFEB0], // ARABIC LETTER ZAIN
  0x0633: [0x0633, 0xFEB2, 0xFEB3, 0xFEB4], // ARABIC LETTER SEEN
  0x0634: [0x0634, 0xFEB6, 0xFEB7, 0xFEB8], // ARABIC LETTER SHEEN
  0x0635: [0x0635, 0xFEBA, 0xFEBB, 0xFEBC], // ARABIC LETTER SAD
  0x0636: [0x0636, 0xFEBE, 0xFEBF, 0xFEC0], // ARABIC LETTER DAD
  0x0637: [0x0637, 0xFEC2, 0xFEC3, 0xFEC4], // ARABIC LETTER TAH
  0x0638: [0x0638, 0xFEC6, 0xFEC7, 0xFEC8], // ARABIC LETTER ZAH
  0x0639: [0x0639, 0xFECA, 0xFECB, 0xFECC], // ARABIC LETTER AIN
  0x063A: [0x063A, 0xFECE, 0xFECF, 0xFED0], // ARABIC LETTER GHAIN
  0x0641: [0x0641, 0xFED2, 0xFED3, 0xFED4], // ARABIC LETTER FEH
  0x0642: [0x0642, 0xFED6, 0xFED7, 0xFED8], // ARABIC LETTER QAF
  0x0643: [0x0643, 0xFEDA, 0xFEDB, 0xFEDC], // ARABIC LETTER KAF
  0x0644: [0x0644, 0xFEDE, 0xFEDF, 0xFEE0], // ARABIC LETTER LAM
  0x0645: [0x0645, 0xFEE2, 0xFEE3, 0xFEE4], // ARABIC LETTER MEEM
  0x0646: [0x0646, 0xFEE6, 0xFEE7, 0xFEE8], // ARABIC LETTER NOON
  0x0647: [0x0647, 0xFEEA, 0xFEEB, 0xFEEC], // ARABIC LETTER HEH
  0x0648: [0x0648, 0xFEEE], // ARABIC LETTER WAW
  0x0649: [0x0649, 0xFEF0, 0xFBE8, 0xFBE9], // ARABIC LETTER ALEF MAKSURA
  0x064A: [0x064A, 0xFEF2, 0xFEF3, 0xFEF4], // ARABIC LETTER YEH
  0x0671: [0xFB50, 0xFB51], // ARABIC LETTER ALEF WASLA
  0x0677: [0xFBDD], // ARABIC LETTER U WITH HAMZA ABOVE
  0x0679: [0xFB66, 0xFB67, 0xFB68, 0xFB69], // ARABIC LETTER TTEH
  0x067A: [0xFB5E, 0xFB5F, 0xFB60, 0xFB61], // ARABIC LETTER TTEHEH
  0x067B: [0xFB52, 0xFB53, 0xFB54, 0xFB55], // ARABIC LETTER BEEH
  0x067E: [0xFB56, 0xFB57, 0xFB58, 0xFB59], // ARABIC LETTER PEH
  0x067F: [0xFB62, 0xFB63, 0xFB64, 0xFB65], // ARABIC LETTER TEHEH
  0x0680: [0xFB5A, 0xFB5B, 0xFB5C, 0xFB5D], // ARABIC LETTER BEHEH
  0x0683: [0xFB76, 0xFB77, 0xFB78, 0xFB79], // ARABIC LETTER NYEH
  0x0684: [0xFB72, 0xFB73, 0xFB74, 0xFB75], // ARABIC LETTER DYEH
  0x0686: [0xFB7A, 0xFB7B, 0xFB7C, 0xFB7D], // ARABIC LETTER TCHEH
  0x0687: [0xFB7E, 0xFB7F, 0xFB80, 0xFB81], // ARABIC LETTER TCHEHEH
  0x0688: [0xFB88, 0xFB89], // ARABIC LETTER DDAL
  0x068C: [0xFB84, 0xFB85], // ARABIC LETTER DAHAL
  0x068D: [0xFB82, 0xFB83], // ARABIC LETTER DDAHAL
  0x068E: [0xFB86, 0xFB87], // ARABIC LETTER DUL
  0x0691: [0xFB8C, 0xFB8D], // ARABIC LETTER RREH
  0x0698: [0xFB8A, 0xFB8B], // ARABIC LETTER JEH
  0x06A4: [0xFB6A, 0xFB6B, 0xFB6C, 0xFB6D], // ARABIC LETTER VEH
  0x06A6: [0xFB6E, 0xFB6F, 0xFB70, 0xFB71], // ARABIC LETTER PEHEH
  0x06A9: [0xFB8E, 0xFB8F, 0xFB90, 0xFB91], // ARABIC LETTER KEHEH
  0x06AD: [0xFBD3, 0xFBD4, 0xFBD5, 0xFBD6], // ARABIC LETTER NG
  0x06AF: [0xFB92, 0xFB93, 0xFB94, 0xFB95], // ARABIC LETTER GAF
  0x06B1: [0xFB9A, 0xFB9B, 0xFB9C, 0xFB9D], // ARABIC LETTER NGOEH
  0x06B3: [0xFB96, 0xFB97, 0xFB98, 0xFB99], // ARABIC LETTER GUEH
  0x06BA: [0xFB9E, 0xFB9F], // ARABIC LETTER NOON GHUNNA
  0x06BB: [0xFBA0, 0xFBA1, 0xFBA2, 0xFBA3], // ARABIC LETTER RNOON
  0x06BE: [0xFBAA, 0xFBAB, 0xFBAC, 0xFBAD], // ARABIC LETTER HEH DOACHASHMEE
  0x06C0: [0xFBA4, 0xFBA5], // ARABIC LETTER HEH WITH YEH ABOVE
  0x06C1: [0xFBA6, 0xFBA7, 0xFBA8, 0xFBA9], // ARABIC LETTER HEH GOAL
  0x06C5: [0xFBE0, 0xFBE1], // ARABIC LETTER KIRGHIZ OE
  0x06C6: [0xFBD9, 0xFBDA], // ARABIC LETTER OE
  0x06C7: [0xFBD7, 0xFBD8], // ARABIC LETTER U
  0x06C8: [0xFBDB, 0xFBDC], // ARABIC LETTER YU
  0x06C9: [0xFBE2, 0xFBE3], // ARABIC LETTER KIRGHIZ YU
  0x06CB: [0xFBDE, 0xFBDF], // ARABIC LETTER VE
  0x06CC: [0xFBFC, 0xFBFD, 0xFBFE, 0xFBFF], // ARABIC LETTER FARSI YEH
  0x06D0: [0xFBE4, 0xFBE5, 0xFBE6, 0xFBE7], //ARABIC LETTER E
  0x06D2: [0xFBAE, 0xFBAF], // ARABIC LETTER YEH BARREE
  0x06D3: [0xFBB0, 0xFBB1], // ARABIC LETTER YEH BARREE WITH HAMZA ABOVE
};

// LAM + ALEF variants → ligature (isolated / final form).
const Map<int, int> _lamAlefIsolated = {0x0622: 0xFEF5, 0x0623: 0xFEF7, 0x0625: 0xFEF9, 0x0627: 0xFEFB};
const Map<int, int> _lamAlefFinal = {0x0622: 0xFEF6, 0x0623: 0xFEF8, 0x0625: 0xFEFA, 0x0627: 0xFEFC};

/// Combining marks (harakat, shadda, sukun, dagger alif, Quranic marks) sit on the previous letter and don't break joining.
bool isArabicMark(int c) => (c >= 0x064B && c <= 0x065F) || c == 0x0670 || (c >= 0x06D6 && c <= 0x06ED);

bool _joinsNext(int c) => (_forms[c]?.length ?? 0) == 4; // has initial/medial forms: connects to the letter after it
bool _joinsPrev(int c) => (_forms[c]?.length ?? 0) >= 2; // has a final form: connects to the letter before it

/// [text] (reading order) with every Arabic letter replaced by its contextual presentation form and LAM-ALEF pairs
/// by their ligature. Marks, digits, Latin and punctuation pass through unchanged. Idempotent on shaped text.
String shapeArabic(String text) {
  final r = text.runes.toList();
  final out = <int>[];
  int neighbour(int from, int step) {
    for (var j = from; j >= 0 && j < r.length; j += step) {
      if (!isArabicMark(r[j])) return r[j];
    }
    return -1;
  }

  for (var i = 0; i < r.length; i++) {
    final c = r[i];
    final f = _forms[c];
    if (f == null) {
      out.add(c);
      continue;
    }
    final prev = neighbour(i - 1, -1), next = neighbour(i + 1, 1);
    final linkPrev = prev != -1 && _joinsNext(prev) && _joinsPrev(c);
    if (c == 0x0644 && _lamAlefIsolated.containsKey(next)) {
      out.add(linkPrev ? _lamAlefFinal[next]! : _lamAlefIsolated[next]!);
      // Marks between LAM and ALEF follow the ligature; the ALEF itself is consumed.
      for (i++; r[i] != next; i++) {
        out.add(r[i]);
      }
      continue;
    }
    final linkNext = next != -1 && _joinsNext(c) && _joinsPrev(next);
    final form = linkPrev && linkNext ? 3 : (linkPrev ? 1 : (linkNext ? 2 : 0));
    out.add(f[form < f.length ? form : (form == 3 ? 1 : 0)]);
  }
  return String.fromCharCodes(out);
}

Map<int, List<int>>? _base;

/// Inverse of [shapeArabic]: presentation forms back to base letters (a ligature to its two letters), for comparing
/// what PDFium extracts with what was meant to be written.
String unshapeArabic(String text) {
  final base = _base ??= {
    for (final e in _forms.entries)
      for (final p in e.value) p: [e.key],
    for (final e in _lamAlefIsolated.entries) e.value: [0x0644, e.key],
    for (final e in _lamAlefFinal.entries) e.value: [0x0644, e.key],
  };
  return String.fromCharCodes([
    for (final c in text.runes) ...(base[c] ?? [c]),
  ]);
}
