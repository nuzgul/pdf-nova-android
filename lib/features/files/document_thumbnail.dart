import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';

/// First-page thumbnails rendered once at low DPI and cached as PNG on disk.
/// Renders are serialized so a long list never opens dozens of PDFs at once.
class ThumbnailCache {
  ThumbnailCache._();
  static final instance = ThumbnailCache._();

  Future<void> _tail = Future.value();
  final _inflight = <String, Future<File?>>{};

  Future<Directory> _dir() async => Directory(p.join((await getApplicationCacheDirectory()).path, 'thumbs')).create(recursive: true);

  /// `<document>_<version>`: a new version of a document replaces its old thumbnail (one per document on disk).
  static String _doc(String path) => sha1.convert(path.codeUnits).toString();
  static String _key(String path, int size, DateTime modified) => '${_doc(path)}_${sha1.convert('$size|${modified.millisecondsSinceEpoch}'.codeUnits)}';
  static final _legacy = RegExp(r'^[0-9a-f]{40}\.png$'); // before one-per-document naming

  final _resolved = <String, File>{};

  /// Synchronous hit for already-rendered thumbnails (no placeholder flash on rebuild).
  File? peek(String path, {required int sizeBytes, required DateTime modified}) => _resolved[_key(path, sizeBytes, modified)];

  Future<File?> get(String path, {required int sizeBytes, required DateTime modified, int widthPx = 180}) {
    final key = _key(path, sizeBytes, modified);
    // Block body: `=> _inflight.remove(key)` returned this very future to whenComplete, which then waited for itself
    // and never completed (a thumbnail only appeared when its row was rebuilt from scratch).
    return _inflight[key] ??= _get(key, path, widthPx).whenComplete(() {
      _inflight.remove(key);
    });
  }

  Future<File?> _get(String key, String path, int widthPx) async {
    final out = File(p.join((await _dir()).path, '$key.png'));
    if (await out.exists()) return _resolved[key] = out;
    final c = Completer<File?>();
    _tail = _tail.then((_) async {
      try {
        final f = await _render(path, out, widthPx);
        if (f != null) _resolved[key] = f;
        c.complete(f);
      } catch (_) {
        c.complete(null);
      }
    });
    return c.future;
  }

  Future<File?> _render(String path, File out, int widthPx) async {
    // Older thumbnails of this document (and old-style names) go: the folder stays one thumbnail per document.
    final prefix = '${_doc(path)}_';
    _resolved.removeWhere((k, _) => k.startsWith(prefix));
    try {
      await for (final e in out.parent.list(followLinks: false)) {
        final name = p.basename(e.path);
        if (e is File && name != p.basename(out.path) && (name.startsWith(prefix) || _legacy.hasMatch(name))) await e.delete();
      }
    } on FileSystemException {
      // best effort
    }
    final doc = await PdfDocument.openFile(path, passwordProvider: () => null);
    try {
      if (doc.pages.isEmpty) return null;
      final page = doc.pages.first;
      final w = widthPx;
      final h = (w * page.height / page.width).round().clamp(1, w * 3);
      final img = await page.render(fullWidth: w.toDouble(), fullHeight: h.toDouble(), backgroundColor: 0xffffffff, annotationRenderingMode: PdfAnnotationRenderingMode.annotationAndForms);
      if (img == null) return null;
      try {
        final ui.Image image = await img.createImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        if (bytes == null) return null;
        await out.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
        return out;
      } finally {
        img.dispose();
      }
    } finally {
      await doc.dispose();
    }
  }

  Future<int> sizeBytes() async {
    var total = 0;
    try {
      await for (final e in (await _dir()).list(recursive: true)) {
        if (e is File) total += await e.length();
      }
    } catch (_) {
      // cleared meanwhile, or no cache folder on this platform: best effort, the size is only informative
    }
    return total;
  }

  Future<void> clear() async {
    _resolved.clear();
    final d = await _dir();
    if (await d.exists()) await d.delete(recursive: true);
  }
}

class DocumentThumbnail extends StatefulWidget {
  const DocumentThumbnail({super.key, required this.doc});
  final Document doc;
  @override
  State<DocumentThumbnail> createState() => _DocumentThumbnailState();
}

class _DocumentThumbnailState extends State<DocumentThumbnail> {
  File? _file;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(DocumentThumbnail old) {
    super.didUpdateWidget(old);
    final d = widget.doc, o = old.doc;
    if (d.path != o.path || d.sizeBytes != o.sizeBytes || d.modifiedAt != o.modifiedAt) _load();
  }

  void _load() {
    final d = widget.doc;
    if (d.mimeType != 'application/pdf' || d.encrypted) return;
    _file = ThumbnailCache.instance.peek(d.path, sizeBytes: d.sizeBytes, modified: d.modifiedAt);
    if (_file != null) return;
    ThumbnailCache.instance.get(d.path, sizeBytes: d.sizeBytes, modified: d.modifiedAt).then((f) {
      if (mounted && f != null) setState(() => _file = f);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final doc = widget.doc;
    if (doc.mimeType.startsWith('image/')) {
      return Image.file(
        File(doc.path),
        fit: BoxFit.cover,
        cacheWidth: 180,
        errorBuilder: (_, _, _) => const PdfNovaThumbPlaceholder(label: 'IMG'),
      );
    }
    if (doc.mimeType != 'application/pdf') {
      final ext = p.extension(doc.path).replaceFirst('.', '').toUpperCase();
      return PdfNovaThumbPlaceholder(label: ext.isEmpty || ext.length > 4 ? 'FILE' : ext, accent: c.success);
    }
    if (doc.encrypted) {
      return Stack(
        fit: StackFit.expand,
        children: [
          const PdfNovaThumbPlaceholder(),
          Center(child: Icon(Icons.lock_outline_rounded, color: c.textTertiary, size: 22)),
        ],
      );
    }
    final f = _file;
    if (f == null) return const PdfNovaThumbPlaceholder();
    return ColoredBox(
      color: Colors.white,
      child: Image.file(f, fit: BoxFit.cover, alignment: Alignment.topCenter, gaplessPlayback: true, excludeFromSemantics: true),
    );
  }
}
