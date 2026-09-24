import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter/services.dart' show rootBundle;
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import '../errors/paperly_failure.dart';

/// Pure-Dart PDF operations (Syncfusion) — always executed in a background isolate on bytes.

enum MarkPosition { topLeft, topCenter, topRight, center, bottomLeft, bottomCenter, bottomRight }

class TextDraw {
  const TextDraw({required this.text, required this.position, this.fontSize = 12, this.color = 0xFF171B26, this.opacity = 1, this.angle = 0, this.border = false, this.margin = 28, this.bold = false});
  final String text;
  final MarkPosition position;
  final double fontSize;
  final int color; // ARGB
  final double opacity;
  final double angle; // degrees, counter-clockwise
  final bool border; // stamp frame
  final double margin;
  final bool bold;
}

class Fonts {
  const Fonts(this.latin, this.arabic);
  final Uint8List latin;
  final Uint8List arabic;

  static Future<Fonts> load() async =>
      Fonts((await rootBundle.load('assets/fonts/Inter-Regular.ttf')).buffer.asUint8List(), (await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')).buffer.asUint8List());
}

final _arabic = RegExp(r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');

sf.PdfDocument _open(Uint8List bytes, String? password) {
  try {
    return sf.PdfDocument(inputBytes: bytes, password: password);
  } catch (e) {
    final s = e.toString().toLowerCase();
    if (s.contains('password')) throw PaperlyFailure(password == null ? FailureKind.encryptedPdf : FailureKind.incorrectPassword);
    throw PaperlyFailure(FailureKind.corruptPdf, detail: e.runtimeType.toString());
  }
}

Uint8List _save(sf.PdfDocument d) {
  try {
    return Uint8List.fromList(d.saveSync());
  } finally {
    d.dispose();
  }
}

enum DesignKind { watermark, pageNumbers, headerFooter, stamp }

enum NumberFormatKind { n, pageN, nOfTotal }

/// Plain data describing a page decoration (sendable to an isolate). Tokens in header/footer text:
/// {page} {total} {date} {filename}.
class DesignSpec {
  const DesignSpec({
    required this.kind,
    this.text = '',
    this.position = MarkPosition.center,
    this.fontSize = 48,
    this.color = 0xFFDC2626,
    this.opacity = .25,
    this.angle = 45,
    this.pages,
    this.numberFormat = NumberFormatKind.n,
    this.startPage = 1,
    this.startNumber = 1,
    this.pageWord = 'Page',
    this.headerText = '',
    this.footerText = '',
    this.headerPosition = MarkPosition.topCenter,
    this.footerPosition = MarkPosition.bottomCenter,
    this.fileName = '',
    this.dateText = '',
  });
  final DesignKind kind;
  final String text;
  final MarkPosition position;
  final double fontSize;
  final int color;
  final double opacity;
  final double angle;
  final Set<int>? pages; // null = all pages
  final NumberFormatKind numberFormat;
  final int startPage;
  final int startNumber;
  final String pageWord;
  final String headerText;
  final String footerText;
  final MarkPosition headerPosition;
  final MarkPosition footerPosition;
  final String fileName;
  final String dateText;
}

String _resolveTokens(String t, DesignSpec s, int page, int total) =>
    t.replaceAll('{page}', '$page').replaceAll('{total}', '$total').replaceAll('{date}', s.dateText).replaceAll('{filename}', s.fileName);

/// Marks for one page (pure; unit tested).
List<TextDraw> marksFor(DesignSpec s, int page, int total) {
  if (s.pages != null && !s.pages!.contains(page)) return const [];
  switch (s.kind) {
    case DesignKind.watermark:
      return [TextDraw(text: s.text, position: s.position, fontSize: s.fontSize, color: s.color, opacity: s.opacity, angle: s.angle, bold: true)];
    case DesignKind.stamp:
      return [TextDraw(text: s.text, position: s.position, fontSize: s.fontSize, color: s.color, opacity: s.opacity, angle: s.angle, border: true, bold: true, margin: 36)];
    case DesignKind.pageNumbers:
      if (page < s.startPage) return const [];
      final n = s.startNumber + (page - s.startPage);
      final last = s.startNumber + (total - s.startPage);
      final label = switch (s.numberFormat) {
        NumberFormatKind.n => '$n',
        NumberFormatKind.pageN => '${s.pageWord} $n',
        NumberFormatKind.nOfTotal => '$n / $last',
      };
      return [TextDraw(text: label, position: s.position, fontSize: s.fontSize, color: s.color, opacity: 1, margin: 22)];
    case DesignKind.headerFooter:
      return [
        if (s.headerText.trim().isNotEmpty) TextDraw(text: _resolveTokens(s.headerText, s, page, total), position: s.headerPosition, fontSize: s.fontSize, color: s.color, margin: 20),
        if (s.footerText.trim().isNotEmpty) TextDraw(text: _resolveTokens(s.footerText, s, page, total), position: s.footerPosition, fontSize: s.fontSize, color: s.color, margin: 20),
      ];
  }
}

/// Applies [spec] to every page in a background isolate.
Future<Uint8List> applyDesign(Uint8List pdf, Fonts fonts, DesignSpec spec, {String? password}) {
  return Isolate.run(() {
    final doc = _open(pdf, password);
    final total = doc.pages.count;
    for (var i = 0; i < total; i++) {
      final marks = marksFor(spec, i + 1, total);
      if (marks.isEmpty) continue;
      final page = doc.pages[i];
      final g = page.graphics;
      final size = page.getClientSize();
      for (final m in marks) {
        final isAr = _arabic.hasMatch(m.text);
        final font = sf.PdfTrueTypeFont(isAr ? fonts.arabic : fonts.latin, m.fontSize, style: m.bold && !isAr ? sf.PdfFontStyle.bold : sf.PdfFontStyle.regular);
        final format = sf.PdfStringFormat(
          alignment: sf.PdfTextAlignment.center,
          lineAlignment: sf.PdfVerticalAlignment.middle,
          textDirection: isAr ? sf.PdfTextDirection.rightToLeft : sf.PdfTextDirection.none,
        );
        final measured = font.measureString(m.text, format: format);
        final pad = m.border ? m.fontSize * .5 : 0.0;
        final w = measured.width + pad * 2 + 2;
        final h = measured.height + pad * 2;
        final cx = switch (m.position) {
          MarkPosition.topLeft || MarkPosition.bottomLeft => m.margin + w / 2,
          MarkPosition.topRight || MarkPosition.bottomRight => size.width - m.margin - w / 2,
          _ => size.width / 2,
        };
        final cy = switch (m.position) {
          MarkPosition.topLeft || MarkPosition.topCenter || MarkPosition.topRight => m.margin + h / 2,
          MarkPosition.bottomLeft || MarkPosition.bottomCenter || MarkPosition.bottomRight => size.height - m.margin - h / 2,
          MarkPosition.center => size.height / 2,
        };
        final color = sf.PdfColor((m.color >> 16) & 0xff, (m.color >> 8) & 0xff, m.color & 0xff);
        g.save();
        g.setTransparency(m.opacity.clamp(0.05, 1.0));
        g.translateTransform(cx, cy);
        if (m.angle != 0) g.rotateTransform(-m.angle);
        final box = Rect.fromCenter(center: Offset.zero, width: w, height: h);
        if (m.border) g.drawRectangle(pen: sf.PdfPen(color, width: 2.4), bounds: box);
        g.drawString(m.text, font, brush: sf.PdfSolidBrush(color), bounds: box, format: format);
        g.restore();
      }
    }
    return _save(doc);
  });
}

Future<Uint8List> protectPdf(Uint8List pdf, {required String userPassword, String? ownerPassword, String? currentPassword, bool allowPrint = true, bool allowCopy = true}) {
  return Isolate.run(() {
    final doc = _open(pdf, currentPassword);
    final s = doc.security;
    s.algorithm = sf.PdfEncryptionAlgorithm.aesx256Bit;
    s.userPassword = userPassword;
    s.ownerPassword = (ownerPassword == null || ownerPassword.isEmpty) ? userPassword : ownerPassword;
    s.permissions.clear();
    s.permissions.addAll([
      if (allowPrint) sf.PdfPermissionsFlags.print,
      if (allowPrint) sf.PdfPermissionsFlags.fullQualityPrint,
      if (allowCopy) sf.PdfPermissionsFlags.copyContent,
      if (allowCopy) sf.PdfPermissionsFlags.accessibilityCopyContent,
      sf.PdfPermissionsFlags.fillFields,
    ]);
    return _save(doc);
  });
}

class PdfMetadata {
  const PdfMetadata(this.fields);
  final Map<String, String> fields; // only non-empty entries
}

Future<PdfMetadata> readMetadata(Uint8List pdf, {String? password}) {
  return Isolate.run(() {
    final doc = _open(pdf, password);
    try {
      final i = doc.documentInformation;
      String safe(String Function() f) {
        try {
          return f();
        } catch (_) {
          return '';
        }
      }

      String date(DateTime Function() f) {
        try {
          final d = f();
          return d.year < 1900 ? '' : d.toIso8601String().substring(0, 16).replaceFirst('T', ' ');
        } catch (_) {
          return '';
        }
      }

      final m = {
        'title': safe(() => i.title),
        'author': safe(() => i.author),
        'subject': safe(() => i.subject),
        'keywords': safe(() => i.keywords),
        'creator': safe(() => i.creator),
        'producer': safe(() => i.producer),
        'created': date(() => i.creationDate),
        'modified': date(() => i.modificationDate),
      }..removeWhere((_, v) => v.trim().isEmpty);
      return PdfMetadata(m);
    } finally {
      doc.dispose();
    }
  });
}

Future<Uint8List> removeMetadata(Uint8List pdf, {String? password}) {
  return Isolate.run(() {
    final doc = _open(pdf, password);
    final i = doc.documentInformation;
    i.title = '';
    i.author = '';
    i.subject = '';
    i.keywords = '';
    i.creator = '';
    i.producer = '';
    i.removeModificationDate();
    return _save(doc);
  });
}

/// Flattens form fields and annotations into page content (non-editable appearance).
Future<Uint8List> flattenPdf(Uint8List pdf, {String? password}) {
  return Isolate.run(() {
    final doc = _open(pdf, password);
    try {
      doc.form.flattenAllFields();
    } catch (_) {
      // no AcroForm
    }
    for (var i = 0; i < doc.pages.count; i++) {
      doc.pages[i].annotations.flattenAllAnnotations();
    }
    return _save(doc);
  });
}

/// Lossless re-save with maximum stream compression (Compress → Light).
Future<Uint8List> recompressPdf(Uint8List pdf, {String? password, bool stripMetadata = false}) {
  return Isolate.run(() {
    final doc = _open(pdf, password);
    doc.fileStructure.incrementalUpdate = false;
    doc.compressionLevel = sf.PdfCompressionLevel.best;
    if (stripMetadata) {
      final i = doc.documentInformation;
      i.author = '';
      i.creator = '';
      i.producer = '';
      i.keywords = '';
      i.subject = '';
    }
    return _save(doc);
  });
}

enum FormFieldKind { text, checkbox, radio, combo, list }

/// Sendable description of one AcroForm field.
class FormFieldInfo {
  const FormFieldInfo({
    required this.index,
    required this.name,
    required this.kind,
    required this.page,
    this.text = '',
    this.checked = false,
    this.options = const [],
    this.selected = const [],
    this.readOnly = false,
    this.multiline = false,
  });
  final int index;
  final String name;
  final FormFieldKind kind;
  final int page; // 0-based, -1 unknown
  final String text;
  final bool checked;
  final List<String> options;
  final List<int> selected;
  final bool readOnly;
  final bool multiline;
}

/// Lists fillable fields (signature and push-button fields are skipped).
Future<List<FormFieldInfo>> readFormFields(Uint8List pdf, {String? password}) {
  return Isolate.run(() {
    final doc = _open(pdf, password);
    try {
      final out = <FormFieldInfo>[];
      final fields = doc.form.fields;
      for (var i = 0; i < fields.count; i++) {
        final f = fields[i];
        final page = f.page == null ? -1 : doc.pages.indexOf(f.page!);
        final name = f.name ?? 'Field ${i + 1}';
        switch (f) {
          case sf.PdfTextBoxField():
            out.add(FormFieldInfo(index: i, name: name, kind: FormFieldKind.text, page: page, text: f.text, readOnly: f.readOnly, multiline: f.multiline));
          case sf.PdfCheckBoxField():
            out.add(FormFieldInfo(index: i, name: name, kind: FormFieldKind.checkbox, page: page, checked: f.isChecked, readOnly: f.readOnly));
          case sf.PdfRadioButtonListField():
            out.add(
              FormFieldInfo(
                index: i,
                name: name,
                kind: FormFieldKind.radio,
                page: page,
                options: [for (var k = 0; k < f.items.count; k++) f.items[k].value],
                selected: [f.selectedIndex],
                readOnly: f.readOnly,
              ),
            );
          case sf.PdfComboBoxField():
            out.add(
              FormFieldInfo(
                index: i,
                name: name,
                kind: FormFieldKind.combo,
                page: page,
                options: [for (var k = 0; k < f.items.count; k++) f.items[k].text],
                selected: [f.selectedIndex],
                readOnly: f.readOnly,
              ),
            );
          case sf.PdfListBoxField():
            out.add(
              FormFieldInfo(
                index: i,
                name: name,
                kind: FormFieldKind.list,
                page: page,
                options: [for (var k = 0; k < f.items.count; k++) f.items[k].text],
                selected: f.selectedIndexes,
                readOnly: f.readOnly,
              ),
            );
          default:
            break;
        }
      }
      return out;
    } catch (e) {
      if (e is PaperlyFailure) rethrow;
      return const <FormFieldInfo>[]; // no AcroForm
    } finally {
      doc.dispose();
    }
  });
}

/// Writes values keyed by field index: String (text), bool (checkbox), int (radio/combo), `List<int>` (list).
Future<Uint8List> fillFormFields(Uint8List pdf, Map<int, Object> values, {String? password, bool flatten = false}) {
  return Isolate.run(() {
    final doc = _open(pdf, password);
    doc.form.setDefaultAppearance(false); // generate appearance streams so every viewer shows the values
    final fields = doc.form.fields;
    for (final e in values.entries) {
      final f = fields[e.key];
      final v = e.value;
      switch (f) {
        case sf.PdfTextBoxField() when v is String:
          f.text = v;
        case sf.PdfCheckBoxField() when v is bool:
          f.isChecked = v;
        case sf.PdfRadioButtonListField() when v is int:
          f.selectedIndex = v;
        case sf.PdfComboBoxField() when v is int:
          f.selectedIndex = v;
        case sf.PdfListBoxField() when v is List<int>:
          f.selectedIndexes = v;
        default:
          break;
      }
    }
    if (flatten) doc.form.flattenAllFields();
    return _save(doc);
  });
}
