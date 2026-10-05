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

/// Decodes, orients (EXIF), rotates, crops, downsizes and re-encodes one image to JPEG. Isolate-safe.
({Uint8List jpeg, int width, int height}) prepareJpeg(
  Uint8List bytes, {
  int quarterTurns = 0,
  ({double left, double top, double right, double bottom})? crop,
  int quality = 85,
  int maxLongEdgePx = 3000,
}) {
  var im = img.decodeImage(bytes);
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
  return (jpeg: img.encodeJpg(im.numChannels == 4 ? im.convert(numChannels: 3) : im, quality: quality), width: im.width, height: im.height);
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
