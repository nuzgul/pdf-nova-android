import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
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
  ScanMode.id || ScanMode.businessCard => const ScanEdit(filter: ScanFilter.color),
  // Book: page outline + perspective + shadow flattening near the spine. No page-curl dewarping.
  ScanMode.book => const ScanEdit(filter: ScanFilter.document, cleanup: true),
  _ => const ScanEdit(filter: ScanFilter.document),
};

/// Receipts are long and narrow; cards are small in the frame.
DetectOptions detectOptionsFor(ScanMode m) => switch (m) {
  ScanMode.receipt => DetectOptions.receipt,
  ScanMode.id || ScanMode.businessCard => DetectOptions.card,
  _ => DetectOptions.document,
};

/// Target resolution for output pages (long edge of an A4 page at the chosen DPI).
int longEdgeFor(ScanQuality q) => switch (q) {
  ScanQuality.standard => 1754, // 150 DPI
  ScanQuality.high => 2339, // 200 DPI
  ScanQuality.max => 3508, // 300 DPI
};

int dpiFor(ScanQuality q) => switch (q) {
  ScanQuality.standard => 150,
  ScanQuality.high => 200,
  ScanQuality.max => 300,
};

class ScanPage {
  const ScanPage({required this.id, required this.photoPath, required this.edit, this.workPath, this.autoDetected = false, this.side});
  final String id;
  final String photoPath; // full-resolution original (camera JPEG or gallery copy) in the private work dir; export uses it
  final String? workPath; // upright ≤2000 px copy for the crop screen and previews (null until prepared)
  final ScanEdit edit; // the single source of truth for the page's corners, filter and adjustments
  final bool autoDetected; // quad came from edge detection
  final String? side; // 'front' | 'back' for ID mode

  /// What the crop screen and previews show: the upright working copy once ready, else the original.
  String get viewPath => workPath ?? photoPath;

  ScanPage copyWith({ScanEdit? edit, bool? autoDetected, String? workPath}) => ScanPage(
    id: id,
    photoPath: photoPath,
    workPath: workPath ?? this.workPath,
    edit: edit ?? this.edit,
    autoDetected: autoDetected ?? this.autoDetected,
    side: side,
  );
}

class ScanSession {
  const ScanSession({this.mode = ScanMode.document, this.pages = const [], this.insertInto, this.insertAt = 0});
  final ScanMode mode;
  final List<ScanPage> pages;

  /// Scanning pages to insert into an existing PDF (Insert pages → Scan): that document's id and the position.
  final String? insertInto;
  final int insertAt;

  ScanSession copyWith({ScanMode? mode, List<ScanPage>? pages}) =>
      ScanSession(mode: mode ?? this.mode, pages: pages ?? this.pages, insertInto: insertInto, insertAt: insertAt);
}

/// Where the next back goes in a double-sided scan: straight after its front, so review and export already have the
/// reading order. Scanned sheets pile up face up, so once the pile is turned over sheet 1's back is on top and the
/// backs come in the same order as the fronts.
int duplexBackIndex(List<ScanPage> pages) {
  final fronts = pages.where((e) => e.side == 'front').toList();
  final k = pages.where((e) => e.side == 'back').length;
  return k < fronts.length ? pages.indexOf(fronts[k]) + 1 : pages.length;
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

  void setInsertTarget(String docId, int at) => state = ScanSession(mode: state.mode, pages: state.pages, insertInto: docId, insertAt: at);

  /// Moves [tempPhoto] into the session dir and appends (or replaces [replaceId]) a page. Returns its id.
  /// Page corners are detected in the background, or before returning with [awaitDetection]. [hint] is the outline
  /// the live camera showed (normalised to its frame, whose upright aspect is [hintAspect]).
  Future<String> addPhoto(String tempPhoto, {String? replaceId, String? side, bool awaitDetection = false, Quad? hint, double? hintAspect}) async {
    final id = replaceId ?? const Uuid().v4();
    final dest = p.join((await _dir()).path, '${const Uuid().v4()}.jpg');
    await File(tempPhoto).copy(dest);
    try {
      await File(tempPhoto).delete();
    } on FileSystemException {
      // camera cache; best effort
    }
    final page = ScanPage(id: id, photoPath: dest, edit: defaultEditFor(state.mode), side: side);
    final pages = [...state.pages];
    final i = pages.indexWhere((e) => e.id == id);
    if (i >= 0) {
      pages[i] = page;
    } else if (state.mode == ScanMode.duplex && side == 'back') {
      pages.insert(duplexBackIndex(pages), page);
    } else {
      pages.add(page);
    }
    state = state.copyWith(pages: pages);
    final detecting = _detect(id, dest, hint, hintAspect);
    if (awaitDetection) await detecting;
    return id;
  }

  /// Upright working copy + page corners (camera and gallery share this: [preparePhoto]).
  Future<void> _detect(String id, String path, Quad? hint, double? hintAspect) async {
    try {
      final bytes = await File(path).readAsBytes();
      final r = await preparePhoto(bytes, options: detectOptionsFor(state.mode), hint: hint, hintAspect: hintAspect);
      final work = '${p.withoutExtension(path)}_work.jpg';
      await File(work).writeAsBytes(r.workJpeg);
      if (kDebugMode) debugPrint('[scan] ${r.log.replaceAll('\n', '\n[scan] ')}');
      final i = state.pages.indexWhere((e) => e.id == id);
      if (i < 0 || state.pages[i].photoPath != path) {
        File(work).delete().ignore();
        return;
      }
      final d = r.detection;
      final pages = [...state.pages];
      pages[i] = pages[i].copyWith(workPath: work, edit: d == null ? null : pages[i].edit.withOutline(d.quad, d.bend), autoDetected: d != null);
      state = state.copyWith(pages: pages);
      if (kDebugMode) _debugImages(pages[i], hint: r.hint, raw: r.raw);
    } catch (e) {
      if (kDebugMode) debugPrint('[scan] prepare failed: $e');
      // the page keeps the full frame; the crop screen lets the user place the corners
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
      ..insert(
        i + 1,
        ScanPage(
          id: const Uuid().v4(),
          photoPath: pg.photoPath,
          workPath: pg.workPath,
          edit: e.withOutline(right.quad, right.bend),
          autoDetected: pg.autoDetected,
          side: pg.side,
        ),
      );
    state = state.copyWith(pages: pages);
  }

  void updateEdit(String id, ScanEdit Function(ScanEdit) f) {
    state = state.copyWith(pages: [for (final pg in state.pages) pg.id == id ? pg.copyWith(edit: f(pg.edit)) : pg]);
    final pg = state.pages.where((e) => e.id == id).firstOrNull;
    if (kDebugMode && pg != null) {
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
  final r = await processScan(await File(a.$1).readAsBytes(), a.$3, maxLongEdge: 1200, quality: 80);
  await out.writeAsBytes(r.jpeg);
  ref.onDispose(() => out.delete().ignore());
  return out.path;
});
