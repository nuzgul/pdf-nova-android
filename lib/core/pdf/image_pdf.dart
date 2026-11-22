import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../errors/pdf_nova_failure.dart';

enum PaperSize { a4, letter, legal, a5, fitImage }

enum PageOrientation { auto, portrait, landscape }

enum ImageFit { contain, cover, fill }

class ImagePdfOptions {
  const ImagePdfOptions({this.paper = PaperSize.a4, this.orientation = PageOrientation.auto, this.marginPt = 24, this.fit = ImageFit.contain, this.jpegQuality = 85, this.maxLongEdgePx = 3000});
  final PaperSize paper;
  final PageOrientation orientation;
  final double marginPt;
  final ImageFit fit;
  final int jpegQuality; // 100 = keep original encoding when possible
  final int maxLongEdgePx;
}

class ImageInput {
  const ImageInput(this.path, {this.quarterTurns = 0, this.crop});
  final String path;
  final int quarterTurns;
  final ({double left, double top, double right, double bottom})? crop; // fractions 0..1
}

PdfPageFormat _format(PaperSize s) => switch (s) {
  PaperSize.a4 => PdfPageFormat.a4,
  PaperSize.letter => PdfPageFormat.letter,
  PaperSize.legal => PdfPageFormat.legal,
  PaperSize.a5 => PdfPageFormat.a5,
  PaperSize.fitImage => PdfPageFormat.a4,
};

/// Most pixels an image may claim to be decoded in Dart: above any phone camera (200 MP). The size a file states in
/// its header is read before anything is allocated, so a few-KB file claiming 65,000 × 65,000 pixels is refused
/// instead of taking 6 GB (round 23 fuzz corpus: JPEG / GIF dimension bombs).
const maxDecodePixels = 210000000;

/// [img.decodeImage] behind a header check (see [maxDecodePixels]); null when the bytes are no image it can read.
/// Every Dart-side image decode in the app goes through here.
img.Image? decodeImageChecked(Uint8List bytes) {
  const tooLarge = PdfNovaFailure(FailureKind.fileTooLarge, detail: 'image dimensions');
  final size = imageHeaderSize(bytes);
  if (size != null && size.$1 * size.$2 > maxDecodePixels) throw tooLarge;
  final decoder = img.findDecoderForData(bytes);
  if (decoder == null) return null;
  if (size == null) {
    // Formats [imageHeaderSize] doesn't read (TIFF, ICO, PSD …): their decoder's own header read.
    final info = decoder.startDecode(bytes);
    if (info == null || info.width <= 0 || info.height <= 0) return null;
    if (info.width * info.height > maxDecodePixels) throw tooLarge;
  }
  return decoder.decode(bytes);
}

/// (width, height) a JPEG, PNG, GIF, BMP or WebP file states in its header, read from the bytes without allocating —
/// the image package's own header read (`startDecode`) already allocates for the size it finds (a JPEG claiming
/// 65,000 × 65,000 took gigabytes there). Null for other formats or a header cut short.
(int, int)? imageHeaderSize(Uint8List b) {
  int be16(int i) => b[i] << 8 | b[i + 1];
  int le16(int i) => b[i] | b[i + 1] << 8;
  int be32(int i) => be16(i) << 16 | be16(i + 2);
  int le32(int i) => le16(i) | le16(i + 2) << 16;
  bool at(int i, List<int> sig) => b.length >= i + sig.length && [for (var k = 0; k < sig.length; k++) b[i + k] == sig[k]].every((x) => x);
  if (at(0, const [0x89, 0x50, 0x4E, 0x47]) && b.length >= 24) return (be32(16), be32(20)); // PNG: IHDR
  if (at(0, const [0x47, 0x49, 0x46]) && b.length >= 10) return (le16(6), le16(8)); // GIF: logical screen
  if (at(0, const [0x42, 0x4D]) && b.length >= 26) return (le32(18).toSigned(32).abs(), le32(22).toSigned(32).abs()); // BMP
  if (at(0, const [0x52, 0x49, 0x46, 0x46]) && at(8, const [0x57, 0x45, 0x42, 0x50]) && b.length >= 30) {
    if (at(12, const [0x56, 0x50, 0x38, 0x58])) return (1 + (le16(24) | b[26] << 16), 1 + (le16(27) | b[29] << 16)); // VP8X
    if (at(12, const [0x56, 0x50, 0x38, 0x4C])) return (1 + (le32(21) & 0x3FFF), 1 + (le32(21) >> 14 & 0x3FFF)); // VP8L
    if (at(12, const [0x56, 0x50, 0x38, 0x20])) return (le16(26) & 0x3FFF, le16(28) & 0x3FFF); // VP8
    return null;
  }
  if (at(0, const [0xFF, 0xD8])) {
    // JPEG: walk the segments to the first start-of-frame (SOF0–SOF15 except DHT / JPG / DAC).
    for (var i = 2; i + 9 < b.length;) {
      if (b[i] != 0xFF) return null;
      final m = b[i + 1];
      if (m == 0xFF || m == 0x01 || (m >= 0xD0 && m <= 0xD8)) {
        i += m == 0xFF ? 1 : 2;
        continue;
      }
      if (m >= 0xC0 && m <= 0xCF && m != 0xC4 && m != 0xC8 && m != 0xCC) return (be16(i + 7), be16(i + 5));
      i += 2 + be16(i + 2);
    }
  }
  return null;
}

/// Decodes, orients (EXIF), rotates, crops, downsizes and re-encodes one image to JPEG. Isolate-safe.
({Uint8List jpeg, int width, int height}) prepareJpeg(
  Uint8List bytes, {
  int quarterTurns = 0,
  ({double left, double top, double right, double bottom})? crop,
  int quality = 85,
  int maxLongEdgePx = 3000,
}) {
  var im = decodeImageChecked(bytes);
  if (im == null) throw const PdfNovaFailure(FailureKind.unsupportedFile);
  im = img.bakeOrientation(im);
  if (crop != null) {
    final x = (crop.left * im.width).round();
    final y = (crop.top * im.height).round();
    final w = ((crop.right - crop.left) * im.width).round().clamp(1, im.width - x);
    final h = ((crop.bottom - crop.top) * im.height).round().clamp(1, im.height - y);
    im = img.copyCrop(im, x: x, y: y, width: w, height: h);
  }
  if (quarterTurns % 4 != 0) im = img.copyRotate(im, angle: 90 * (quarterTurns % 4));
  final longEdge = im.width > im.height ? im.width : im.height;
  if (longEdge > maxLongEdgePx) {
    im = im.width >= im.height
        ? img.copyResize(im, width: maxLongEdgePx, interpolation: img.Interpolation.average)
        : img.copyResize(im, height: maxLongEdgePx, interpolation: img.Interpolation.average);
  }
  // Transparent areas on white paper: dropping the alpha channel kept the stored colour, black for most PNG logos and
  // signatures (audit 2026-11-21).
  if (im.hasAlpha) {
    final flat = img.Image(width: im.width, height: im.height)..clear(img.ColorRgb8(255, 255, 255));
    im = img.compositeImage(flat, im);
  }
  return (jpeg: img.encodeJpg(im, quality: quality), width: im.width, height: im.height);
}

/// Builds a PDF with one image per page. Runs page preparation in a background isolate.
Future<Uint8List> imagesToPdf(List<ImageInput> inputs, ImagePdfOptions o, {void Function(int done, int total)? onProgress}) async {
  final pages = <(Uint8List, int, int)>[];
  for (final (i, input) in inputs.indexed) {
    final raw = await File(input.path).readAsBytes();
    final r = await Isolate.run(() => prepareJpeg(raw, quarterTurns: input.quarterTurns, crop: input.crop, quality: o.jpegQuality, maxLongEdgePx: o.maxLongEdgePx));
    pages.add((r.jpeg, r.width, r.height));
    onProgress?.call(i + 1, inputs.length + 1);
  }
  final out = await Isolate.run(() {
    final doc = pw.Document(compress: true);
    for (final (jpeg, w, h) in pages) {
      final landscapeImg = w > h;
      PdfPageFormat f;
      if (o.paper == PaperSize.fitImage) {
        // 150 DPI equivalent keeps text-sized content legible at 100% zoom.
        f = PdfPageFormat(w * 72 / 150 + o.marginPt * 2, h * 72 / 150 + o.marginPt * 2);
      } else {
        f = _format(o.paper);
        final wantLandscape = switch (o.orientation) {
          PageOrientation.auto => landscapeImg,
          PageOrientation.portrait => false,
          PageOrientation.landscape => true,
        };
        f = wantLandscape ? f.landscape : f.portrait;
      }
      final image = pw.MemoryImage(jpeg);
      doc.addPage(
        pw.Page(
          pageFormat: f,
          margin: pw.EdgeInsets.all(o.marginPt),
          build: (_) => pw.SizedBox.expand(
            child: pw.Image(
              image,
              fit: switch (o.fit) {
                ImageFit.contain => pw.BoxFit.contain,
                ImageFit.cover => pw.BoxFit.cover,
                ImageFit.fill => pw.BoxFit.fill,
              },
            ),
          ),
        ),
      );
    }
    return doc.save();
  });
  onProgress?.call(inputs.length + 1, inputs.length + 1);
  return out;
}
