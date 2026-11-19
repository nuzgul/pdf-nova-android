import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/providers.dart';
import '../../core/scanner/edge_detect.dart';
import '../../core/scanner/scan_processing.dart';
import '../../core/settings/app_settings.dart';

enum ScanMode { document, batch, duplex, receipt, id, book, businessCard, whiteboard }

ScanMode scanModeFrom(String? s) => ScanMode.values.where((m) => m.name == s).firstOrNull ?? ScanMode.document;

ScanEdit defaultEditFor(ScanMode m) => switch (m) {
  ScanMode.receipt => const ScanEdit(filter: ScanFilter.grayscale, cleanup: true),
  ScanMode.whiteboard => const ScanEdit(filter: ScanFilter.color, cleanup: true),
  // Round 11 #25: AUTO (ScanFilter.enhanced) picks the profile per page: paper → Document, colour document → Color,
  // a carton / card / label → Object (never whitened). Cards included: a white card is paper, a coloured one an object.
  // Book: page outline + perspective + shadow flattening near the spine. No page-curl dewarping.
  ScanMode.book => const ScanEdit(cleanup: true),
  _ => const ScanEdit(),
};

/// Receipts are long and narrow; cards are small in the frame.
DetectOptions detectOptionsFor(ScanMode m) => switch (m) {
  ScanMode.receipt => DetectOptions.receipt,
  ScanMode.id || ScanMode.businessCard => DetectOptions.card,
  _ => DetectOptions.document,
};

/// Target resolution for output pages (long edge of an A4 page at the chosen DPI).
int longEdgeFor(ScanQuality q) => switch (q) {
  ScanQuality.fast => 1403, // 120 DPI: small files, quick
  ScanQuality.standard => 1754, // 150 DPI
  ScanQuality.high => 2339, // 200 DPI
  ScanQuality.max => 3508, // 300 DPI
};

int dpiFor(ScanQuality q) => switch (q) {
  ScanQuality.fast => 120,
  ScanQuality.standard => 150,
  ScanQuality.high => 200,
  ScanQuality.max => 300,
};

class ScanPage {
  const ScanPage({required this.id, required this.photoPath, required this.edit, this.workPath, this.autoDetected = false, this.side, this.confidence});
  final String id;
  final String photoPath; // full-resolution original (camera JPEG or gallery copy) in the private work dir; export uses it
  final String? workPath; // upright ≤2000 px copy for the crop screen and previews (null until prepared)
  final ScanEdit edit; // the single source of truth for the page's corners, filter and adjustments
  final bool autoDetected; // quad came from edge detection
  final String? side; // 'front' | 'back' for ID mode
  final double? confidence; // the detector's, for the QA diagnostics (round 11 #29)

  /// What the crop screen and previews show: the upright working copy once ready, else the original.
  String get viewPath => workPath ?? photoPath;

  ScanPage copyWith({ScanEdit? edit, bool? autoDetected, String? workPath, double? confidence}) => ScanPage(
    id: id,
    photoPath: photoPath,
    workPath: workPath ?? this.workPath,
    edit: edit ?? this.edit,
    autoDetected: autoDetected ?? this.autoDetected,
    side: side,
    confidence: confidence ?? this.confidence,
  );
}

/// What the export makes of a batch (Batch scanner → Storage & assembly): a searchable PDF, a smaller PDF for
/// sharing, or the page pictures themselves.
enum ScanAssembly { pdf, compact, images }

class ScanSession {
  const ScanSession({
    this.mode = ScanMode.document,
    this.pages = const [],
    this.insertInto,
    this.insertAt = 0,
    this.duplexReverse = false,
    this.idOnePage = true,
    this.removeBlank,
    this.rotateBacks = false,
    this.flattenCurves = true,
    this.assembly = ScanAssembly.pdf,
  });
  final ScanMode mode;
  final List<ScanPage> pages;

  /// ID card: front and back on one page at true card size (else one side per page).
  final bool idOnePage;

  /// Drop empty pages on export (null: the mode's default — on for double-sided and batch scans).
  final bool? removeBlank;
  bool get skipBlank => removeBlank ?? (mode == ScanMode.duplex || mode == ScanMode.batch);

  /// Double-sided: backs are turned 180° as they are added (a stack flipped top-to-bottom comes in upside down).
  final bool rotateBacks;

  /// Keep the detected page curvature (book spine / curled pages) so it's flattened; off = straight corners only.
  final bool flattenCurves;

  final ScanAssembly assembly;

  /// Double-sided: the backs come last sheet first (the stack was flipped so its last sheet is on top).
  final bool duplexReverse;

  /// Scanning pages to insert into an existing PDF (Insert pages → Scan): that document's id and the position.
  final String? insertInto;
  final int insertAt;

  ScanSession copyWith({
    ScanMode? mode,
    List<ScanPage>? pages,
    bool? duplexReverse,
    bool? idOnePage,
    bool? removeBlank,
    bool? rotateBacks,
    bool? flattenCurves,
    ScanAssembly? assembly,
    String? insertInto,
    int? insertAt,
  }) => ScanSession(
    mode: mode ?? this.mode,
    pages: pages ?? this.pages,
    insertInto: insertInto ?? this.insertInto,
    insertAt: insertAt ?? this.insertAt,
    duplexReverse: duplexReverse ?? this.duplexReverse,
    idOnePage: idOnePage ?? this.idOnePage,
    removeBlank: removeBlank ?? this.removeBlank,
    rotateBacks: rotateBacks ?? this.rotateBacks,
    flattenCurves: flattenCurves ?? this.flattenCurves,
    assembly: assembly ?? this.assembly,
  );
}

/// Where the next back goes in a double-sided scan: straight after its front, so review and export already have the
/// reading order. Scanned sheets pile up face up, so once the pile is turned over sheet 1's back is on top and the
/// backs come in the same order as the fronts; when the stack was flipped the other way ([reverse]) the last sheet's
/// back comes first (fronts 1, 3, 5, 7 then backs 8, 6, 4, 2 → 1…8).
int duplexBackIndex(List<ScanPage> pages, {bool reverse = false}) {
  final fronts = pages.where((e) => e.side == 'front').toList();
  final k = pages.where((e) => e.side == 'back').length;
  if (k >= fronts.length) return pages.length;
  return pages.indexOf(fronts[reverse ? fronts.length - 1 - k : k]) + 1;
}

/// The pages re-interleaved with the backs taken in the opposite order (fixes a stack turned the other way).
List<ScanPage> reverseDuplexBacks(List<ScanPage> pages) {
  final backs = [
    for (final p in pages)
      if (p.side == 'back') p,
  ].reversed.toList();
  final out = <ScanPage>[];
  var b = 0;
  for (final p in pages) {
    if (p.side == 'back') continue;
    out.add(p);
    if (p.side == 'front' && b < backs.length) out.add(backs[b++]);
  }
  return [...out, ...backs.skip(b)];
}

/// In-memory scan session. Photos live in the private work dir and are deleted when the session ends.
class ScanSessionNotifier extends Notifier<ScanSession> {
  @override
  ScanSession build() => const ScanSession();

  Future<Directory> _dir() async => Directory(p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'scans')).create(recursive: true);

  void start(ScanMode mode) {
    if (state.pages.isEmpty) state = ScanSession(mode: mode);
  }

  void setMode(ScanMode m) => state = state.copyWith(mode: m);

  void setDuplexReverse(bool v) => state = state.copyWith(duplexReverse: v);

  /// Review → "Reverse back order": the backs were scanned the other way round.
  void reverseBacks() => state = state.copyWith(pages: reverseDuplexBacks(state.pages), duplexReverse: !state.duplexReverse);

  void setInsertTarget(String docId, int at) => state = state.copyWith(insertInto: docId, insertAt: at);

  /// Scanner options chosen on the capture screen (read by the export).
  void setOptions({bool? idOnePage, bool? removeBlank, bool? rotateBacks, bool? flattenCurves, ScanAssembly? assembly}) =>
      state = state.copyWith(idOnePage: idOnePage, removeBlank: removeBlank, rotateBacks: rotateBacks, flattenCurves: flattenCurves, assembly: assembly);

  /// Moves [tempPhoto] into the session dir and appends (or replaces [replaceId]) a page. Returns its id.
  /// Page corners are detected in the background, or before returning with [awaitDetection]. [hint] is the live
  /// tracker's leading outline (normalised to its frame, whose upright aspect is [hintAspect]) with its
  /// [hintConfidence]: a prior for [preparePhoto], never the answer. [detect] false: the photo is already a cropped
  /// page (Google's scanner, QA) and keeps its full frame.
  Future<String> addPhoto(String tempPhoto, {String? replaceId, String? side, bool awaitDetection = false, bool detect = true, Quad? hint, double? hintAspect, double hintConfidence = 0}) async {
    final id = replaceId ?? const Uuid().v4();
    final dest = p.join((await _dir()).path, '${const Uuid().v4()}.jpg');
    await File(tempPhoto).copy(dest);
    try {
      await File(tempPhoto).delete();
    } on FileSystemException {
      // camera cache; best effort
    }
    final base = defaultEditFor(state.mode);
    final page = ScanPage(id: id, photoPath: dest, edit: state.rotateBacks && side == 'back' && state.mode == ScanMode.duplex ? base.copyWith(turns: 2) : base, side: side);
    final pages = [...state.pages];
    final i = pages.indexWhere((e) => e.id == id);
    ScanPage? replaced;
    if (i >= 0) {
      replaced = pages[i];
      pages[i] = page;
    } else if (state.mode == ScanMode.duplex && side == 'back') {
      pages.insert(duplexBackIndex(pages, reverse: state.duplexReverse), page);
    } else {
      pages.add(page);
    }
    state = state.copyWith(pages: pages);
    // Retake: drop the old full-size photo unless another page (split spread) still uses it. No undo exists here.
    if (replaced != null && !pages.any((e) => e.photoPath == replaced!.photoPath)) {
      File(replaced.photoPath).delete().ignore();
      if (replaced.workPath != null) File(replaced.workPath!).delete().ignore();
    }
    if (!detect) return id;
    final detecting = _detect(id, dest, hint, hintAspect, hintConfidence);
    if (awaitDetection) await detecting;
    return id;
  }

  /// Upright working copy + page corners (camera and gallery share this: [preparePhoto]). Nothing found: the page
  /// keeps the full frame (its edit's default quad) and the crop editor opens on the whole photo.
  Future<void> _detect(String id, String path, Quad? hint, double? hintAspect, double hintConfidence) async {
    try {
      final sw = Stopwatch()..start();
      final work = '${p.withoutExtension(path)}_work.jpg';
      final options = detectOptionsFor(state.mode);
      // Round 15: Android decodes, turns, shrinks and saves the working copy natively; Dart only finds the page. The
      // Dart decoder stays as the fallback (another platform, or the native decoder failed).
      final decoded = await _qaForceDartDecode() ? null : await decodeScanNative(path, maxEdge: 2000, jpegOut: work);
      final r = decoded != null
          ? await prepareDecoded(decoded, options: options, hint: hint, hintAspect: hintAspect, hintConfidence: hintConfidence)
          : await preparePhoto(await File(path).readAsBytes(), options: options, hint: hint, hintAspect: hintAspect, hintConfidence: hintConfidence);
      if (decoded == null) await File(work).writeAsBytes(r.workJpeg);
      // QA timing, numbers only (release builds silence debugPrint, bootstrap.dart quietReleaseLogs).
      if (kDebugMode || appFlavor == 'qa') {
        print('[scan] prepared in ${sw.elapsedMilliseconds} ms: ${decoded != null ? 'native ${decoded.ms} ms (${decoded.parts})' : 'Dart'}, stages ${r.ms}'); // ignore: avoid_print
      }
      if (kDebugMode) debugPrint('[scan] ${r.log.replaceAll('\n', '\n[scan] ')}');
      final i = state.pages.indexWhere((e) => e.id == id);
      if (i < 0 || state.pages[i].photoPath != path) {
        File(work).delete().ignore();
        return;
      }
      // Settings → Auto-Rectify & Perspective off: keep the whole photo; the crop screen still offers "Detect edges".
      final d = ref.read(settingsProvider).autoRectify ? r.detection : null;
      final pages = [...state.pages];
      pages[i] = pages[i].copyWith(workPath: work, edit: d == null ? null : pages[i].edit.withOutline(d.quad, state.flattenCurves ? d.bend : null), autoDetected: d != null, confidence: d?.confidence);
      state = state.copyWith(pages: pages);
      if (kDebugMode) _debugImages(pages[i], hint: r.hint, raw: r.raw);
    } catch (e) {
      if (kDebugMode) debugPrint('[scan] prepare failed: $e');
      // the page keeps the full frame; the crop screen lets the user place the corners
    }
  }

  /// QA builds only (round 15 A/B timing): the file `qa_dart_decode` in the app's external files folder
  /// (`adb shell touch /sdcard/Android/data/com.pdfnova.app.qa/files/qa_dart_decode`) forces the old Dart decoder.
  Future<bool> _qaForceDartDecode() async {
    if (appFlavor != 'qa') return false;
    try {
      final dir = await getExternalStorageDirectory();
      return dir != null && File(p.join(dir.path, 'qa_dart_decode')).existsSync();
    } on Object {
      return false;
    }
  }

  /// Debug builds only: 01 original … 05 enhanced for this page in work/scan_debug/(page id).
  Future<void> _debugImages(ScanPage pg, {Quad? hint, Quad? raw}) async {
    final work = pg.workPath;
    if (work == null) return;
    final dir = p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'scan_debug', pg.id.substring(0, 8));
    await writeScanDebugImages(dir, await File(pg.photoPath).readAsBytes(), await File(work).readAsBytes(), pg.edit, hint: hint, raw: raw);
    debugPrint('[scan] stage images: $dir');
  }

  /// Book mode: the photo shows two facing pages; replace the page by its left and right halves, split at the
  /// gutter, each with its own outline (curl correction included).
  Future<void> splitSpread(String id) async {
    final pg = state.pages.where((e) => e.id == id).firstOrNull;
    if (pg == null) return;
    final e = pg.edit;
    final t = await findGutter(await File(pg.viewPath).readAsBytes(), e.quad, e.bend);
    final left = subOutline(e.quad, e.bend, 0, t), right = subOutline(e.quad, e.bend, t, 1);
    final pages = [...state.pages];
    final i = pages.indexWhere((x) => x.id == id);
    if (i < 0) return;
    pages
      ..[i] = pg.copyWith(edit: e.withOutline(left.quad, left.bend))
      ..insert(i + 1, ScanPage(id: const Uuid().v4(), photoPath: pg.photoPath, workPath: pg.workPath, edit: e.withOutline(right.quad, right.bend), autoDetected: pg.autoDetected, side: pg.side));
    state = state.copyWith(pages: pages);
  }

  void updateEdit(String id, ScanEdit Function(ScanEdit) f) {
    final before = state.pages.where((e) => e.id == id).firstOrNull?.edit;
    state = state.copyWith(pages: [for (final pg in state.pages) pg.id == id ? pg.copyWith(edit: f(pg.edit)) : pg]);
    final pg = state.pages.where((e) => e.id == id).firstOrNull;
    // Debug stage images only when the corners moved (a slider tick used to write seven 1600-px images).
    if (kDebugMode && pg != null && (before?.quad != pg.edit.quad || before?.bend != pg.edit.bend)) {
      debugPrint('[scan] page ${id.substring(0, 8)} corners now ${pg.edit.quad}');
      _debugImages(pg).ignore();
    }
  }

  void applyFilterToAll(ScanFilter f) => state = state.copyWith(
    pages: [for (final pg in state.pages) pg.copyWith(edit: pg.edit.copyWith(filter: f))],
  );

  void remove(String id) {
    final pg = state.pages.where((e) => e.id == id).firstOrNull;
    // The two pages of a split book spread share one photo: delete it only when no other page uses it.
    if (pg != null && !state.pages.any((e) => e.id != id && e.photoPath == pg.photoPath)) {
      File(pg.photoPath).delete().ignore();
      if (pg.workPath != null) File(pg.workPath!).delete().ignore();
    }
    state = state.copyWith(pages: state.pages.where((e) => e.id != id).toList());
  }

  void reorder(int from, int to) {
    final pages = [...state.pages];
    pages.insert(to, pages.removeAt(from));
    state = state.copyWith(pages: pages);
  }

  /// Ends the session and deletes its photos (scans are sensitive; nothing lingers in cache).
  Future<void> clear() async {
    for (final pg in state.pages) {
      for (final f in [pg.photoPath, ?pg.workPath]) {
        try {
          await File(f).delete();
        } on FileSystemException {
          // already gone
        }
      }
    }
    state = const ScanSession();
  }
}

final scanSessionProvider = NotifierProvider<ScanSessionNotifier, ScanSession>(ScanSessionNotifier.new);

/// Processed preview (≤1200px) for a page+edit; cached per edit key.
final scanPreviewProvider = FutureProvider.autoDispose.family<String, (String photoPath, String key, ScanEdit edit)>((ref, a) async {
  final work = await ref.read(documentRepositoryProvider).workDir();
  final out = File(p.join(work.path, 'scans', 'prev_${a.$2.hashCode.toUnsigned(32)}_${p.basenameWithoutExtension(a.$1)}.jpg'));
  if (await out.exists()) return out.path;
  final r = await processScanFile(a.$1, a.$3, maxLongEdge: 1200, quality: 80);
  await out.writeAsBytes(r.jpeg);
  ref.onDispose(() => out.delete().ignore());
  return out.path;
});
