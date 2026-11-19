import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';

import '../pdf/sf_ops.dart' show openSf, sfJob;

/// A signing certificate (.p12 / .pfx) imported into PDF NOVA. The file itself stays password-protected; the
/// password is never stored and is asked for each signature.
class StoredCertificate {
  const StoredCertificate({required this.id, required this.fileName, required this.subject, required this.issuer, required this.validFrom, required this.validTo, required this.path});
  final String id;
  final String fileName;
  final String subject;
  final String issuer;
  final DateTime validFrom;
  final DateTime validTo;
  final String path;

  bool get expired => DateTime.now().isAfter(validTo);

  /// "PDF NOVA Test Signer" from "CN=PDF NOVA Test Signer, O=…" (the whole name when there is no CN).
  static String commonName(String dn) {
    final m = RegExp(r'CN=([^,/]+)').firstMatch(dn);
    return (m?.group(1) ?? dn).trim();
  }

  String get name => commonName(subject);

  Map<String, Object?> toJson() => {'id': id, 'file': fileName, 'subject': subject, 'issuer': issuer, 'from': validFrom.millisecondsSinceEpoch, 'to': validTo.millisecondsSinceEpoch};

  static StoredCertificate fromJson(Map j, String dir) => StoredCertificate(
    id: j['id'] as String,
    fileName: j['file'] as String,
    subject: j['subject'] as String,
    issuer: j['issuer'] as String,
    validFrom: DateTime.fromMillisecondsSinceEpoch((j['from'] as num).toInt()),
    validTo: DateTime.fromMillisecondsSinceEpoch((j['to'] as num).toInt()),
    path: p.join(dir, '${j['id']}.p12'),
  );
}

/// Thrown when a certificate can't be opened: wrong password or not a PKCS#12 file.
class CertificateOpenError implements Exception {
  const CertificateOpenError();
}

/// Reads a .p12 / .pfx with its password; throws [CertificateOpenError] when it can't.
PdfCertificate openCertificate(List<int> bytes, String password) {
  try {
    final c = PdfCertificate(bytes, password);
    c.subjectName; // forces the parse
    return c;
  } catch (_) {
    throw const CertificateOpenError();
  }
}

/// Android: re-encodes a PBES2 / AES PKCS#12 with the classic PKCS#12 encryption (same password).
Future<Uint8List?> androidP12Legacy(Uint8List bytes, String password) async {
  if (!Platform.isAndroid) return null;
  return const MethodChannel('pdfnova/keystore').invokeMethod<Uint8List>('p12Legacy', {'data': bytes, 'password': password});
}

/// Imported certificates, in PDF NOVA's private storage (app support folder, not visible to other apps).
class CertificateStore {
  CertificateStore([Directory? dir, this.toLegacy = androidP12Legacy]) : _dir = dir;
  Directory? _dir;

  /// Re-encodes a modern (PBES2 / AES) PKCS#12 that the signing library can't read; null when unavailable.
  final Future<Uint8List?> Function(Uint8List bytes, String password)? toLegacy;

  Future<Directory> _folder() async => _dir ??= Directory(p.join((await getApplicationSupportDirectory()).path, 'certificates'));

  Future<File> _index() async => File(p.join((await _folder()).path, 'index.json'));

  Future<List<StoredCertificate>> list() async {
    final f = await _index();
    if (!await f.exists()) return const [];
    try {
      final dir = (await _folder()).path;
      return [for (final j in jsonDecode(await f.readAsString()) as List) StoredCertificate.fromJson(j as Map, dir)];
    } on FormatException {
      return const [];
    }
  }

  /// Atomic (temp file + rename): a write cut short used to leave an unreadable index, which [list] reads as empty
  /// and the next import then overwrote, losing every stored certificate.
  Future<void> _write(List<StoredCertificate> all) async {
    final f = await _index();
    await f.parent.create(recursive: true);
    final part = File('${f.path}.part');
    await part.writeAsString(jsonEncode([for (final c in all) c.toJson()]), flush: true);
    await part.rename(f.path);
  }

  /// [list] for a read-modify-write: an unreadable index throws instead of reading as empty (never overwrite it).
  Future<List<StoredCertificate>> _listForWrite() async {
    final f = await _index();
    if (!await f.exists()) return const [];
    final dir = (await _folder()).path;
    return [for (final j in jsonDecode(await f.readAsString()) as List) StoredCertificate.fromJson(j as Map, dir)];
  }

  /// Checks [bytes] with [password] and keeps a copy. Throws [CertificateOpenError].
  Future<StoredCertificate> import(Uint8List bytes, String fileName, String password) async {
    PdfCertificate cert;
    try {
      cert = openCertificate(bytes, password);
    } on CertificateOpenError {
      // Maybe a modern PKCS#12: re-encode it on the device, then read it (a wrong password still fails).
      Uint8List? legacy;
      try {
        legacy = await toLegacy?.call(bytes, password);
      } catch (_) {
        legacy = null;
      }
      if (legacy == null) rethrow;
      cert = openCertificate(legacy, password);
      bytes = legacy;
    }
    final dir = await _folder();
    await dir.create(recursive: true);
    final id = const Uuid().v4();
    final path = p.join(dir.path, '$id.p12');
    await File(path).writeAsBytes(bytes, flush: true);
    final c = StoredCertificate(id: id, fileName: fileName, subject: cert.subjectName, issuer: cert.issuerName, validFrom: cert.validFrom, validTo: cert.validTo, path: path);
    await _write([...await _listForWrite(), c]);
    return c;
  }

  Future<void> delete(String id) async {
    final all = await list();
    final c = all.where((c) => c.id == id).firstOrNull;
    if (c == null) return;
    final f = File(c.path);
    if (await f.exists()) await f.delete();
    await _write([...all.where((x) => x.id != id)]);
  }
}

/// Signs [pdf] with a certificate: a PAdES-compatible CAdES signature (SHA-256) over the whole file. With
/// [visible], a small "Digitally signed by …" box is drawn at the bottom right of the last page; otherwise the
/// signature is invisible (shown in the PDF reader's signature panel). Throws [CertificateOpenError].
Future<Uint8List> signPdfWithCertificate(
  List<int> pdf,
  List<int> pfx,
  String password, {
  String? pdfPassword,
  String? reason,
  String? location,
  bool visible = true,
  List<int>? unicodeFont,
  DateTime? at,
}) => sfJob(() async {
  // In a worker isolate with a watchdog on the open (was on the UI isolate: a large file froze the screen, a damaged
  // one could hang it).
  final cert = openCertificate(pfx, password);
  final doc = openSf(Uint8List.fromList(pdf), pdfPassword);
  try {
    final page = doc.pages[doc.pages.count - 1];
    final size = page.getClientSize();
    final bounds = visible ? Rect.fromLTWH(size.width - 230, size.height - 74, 210, 54) : Rect.zero;
    final name = StoredCertificate.commonName(cert.subjectName);
    final when = at ?? DateTime.now();
    final field = PdfSignatureField(
      page,
      'PDFNOVA_Signature_${when.millisecondsSinceEpoch}',
      bounds: bounds,
      signature: PdfSignature(
        certificate: cert,
        signedName: name,
        reason: reason == null || reason.trim().isEmpty ? null : reason.trim(),
        locationInfo: location == null || location.trim().isEmpty ? null : location.trim(),
        digestAlgorithm: DigestAlgorithm.sha256,
        cryptographicStandard: CryptographicStandard.cades,
        signedDate: when,
      ),
    );
    if (visible) {
      final g = field.appearance.normal.graphics!;
      final box = Rect.fromLTWH(0, 0, bounds.width, bounds.height);
      g.drawRectangle(pen: PdfPen(PdfColor(53, 37, 205), width: 1), brush: PdfSolidBrush(PdfColor(243, 241, 255)), bounds: box);
      final stamp = 'Digitally signed by $name\n${when.toIso8601String().substring(0, 16).replaceFirst('T', ' ')}${reason == null || reason.trim().isEmpty ? '' : '\n${reason.trim()}'}';
      // Standard Helvetica covers Western scripts; other scripts (Arabic names…) need [unicodeFont].
      final wide = stamp.runes.any((r) => r > 0xFF);
      final rtl = stamp.runes.any((r) => r >= 0x0590 && r <= 0x08FF);
      final PdfFont font = wide && unicodeFont != null ? PdfTrueTypeFont(unicodeFont, 7.5) : PdfStandardFont(PdfFontFamily.helvetica, 7.5);
      g.drawString(
        stamp,
        font,
        brush: PdfSolidBrush(PdfColor(23, 27, 38)),
        bounds: box.deflate(5),
        format: rtl ? PdfStringFormat(textDirection: PdfTextDirection.rightToLeft, alignment: PdfTextAlignment.right) : null,
      );
    }
    doc.form.fields.add(field);
    return Uint8List.fromList(await doc.save());
  } finally {
    doc.dispose();
  }
});
