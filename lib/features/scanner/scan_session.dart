import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/providers.dart';
import '../../core/scanner/edge_detect.dart';
import '../../core/scanner/scan_processing.dart';
import '../../core/settings/app_settings.dart';

enum ScanMode { document, batch, receipt, id, book, businessCard, whiteboard }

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
  const ScanPage({required this.id, required this.photoPath, required this.edit, this.autoDetected = false, this.side});
  final String id;
  final String photoPath; // original upright-able camera JPEG in the private work dir
  final ScanEdit edit;
  final bool autoDetected; // quad came from edge detection
  final String? side; // 'front' | 'back' for ID mode

  ScanPage copyWith({ScanEdit? edit, bool? autoDetected}) => ScanPage(id: id, photoPath: photoPath, edit: edit ?? this.edit, autoDetected: autoDetected ?? this.autoDetected, side: side);
}

class ScanSession {
  const ScanSession({this.mode = ScanMode.document, this.pages = const []});
  final ScanMode mode;
  final List<ScanPage> pages;
  ScanSession copyWith({ScanMode? mode, List<ScanPage>? pages}) => ScanSession(mode: mode ?? this.mode, pages: pages ?? this.pages);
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

  /// Moves [tempPhoto] into the session dir and appends (or replaces [replaceId]) a page. Returns its id.
  /// Page corners are detected in the background, or before returning with [awaitDetection].
  Future<String> addPhoto(String tempPhoto, {String? replaceId, String? side, bool awaitDetection = false}) async {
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
    } else {
      pages.add(page);
    }
    state = state.copyWith(pages: pages);
    final detecting = _detect(id, dest);
    if (awaitDetection) await detecting;
    return id;
  }

  Future<void> _detect(String id, String path) async {
    try {
      final d = await detectOnStill(await File(path).readAsBytes(), options: detectOptionsFor(state.mode));
      if (d == null) return;
      final i = state.pages.indexWhere((e) => e.id == id);
      if (i < 0 || state.pages[i].photoPath != path) return;
      final pages = [...state.pages];
      pages[i] = pages[i].copyWith(edit: pages[i].edit.copyWith(quad: d.quad), autoDetected: true);
      state = state.copyWith(pages: pages);
    } catch (_) {
      // leave full frame; the user can crop manually
    }
  }

  void updateEdit(String id, ScanEdit Function(ScanEdit) f) {
    state = state.copyWith(pages: [for (final pg in state.pages) pg.id == id ? pg.copyWith(edit: f(pg.edit)) : pg]);
  }

  void applyFilterToAll(ScanFilter f) => state = state.copyWith(
    pages: [for (final pg in state.pages) pg.copyWith(edit: pg.edit.copyWith(filter: f))],
  );

  void remove(String id) {
    final pg = state.pages.where((e) => e.id == id).firstOrNull;
    if (pg != null) File(pg.photoPath).delete().ignore();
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
      try {
        await File(pg.photoPath).delete();
      } on FileSystemException {
        // already gone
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
