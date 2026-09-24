/// On-device heuristic extraction of receipt / invoice fields from OCR text. Results are suggestions the
/// user reviews and edits; nothing leaves the device.
class ReceiptFields {
  ReceiptFields({this.vendor, this.date, this.total, this.tax, this.currency, this.invoiceNumber});
  String? vendor;
  String? date; // as written on the receipt
  String? total;
  String? tax;
  String? currency;
  String? invoiceNumber;

  bool get isEmpty => [vendor, date, total, tax, currency, invoiceNumber].every((v) => v == null || v.isEmpty);

  static const headers = ['vendor', 'date', 'total', 'tax', 'currency', 'invoice_number'];
  List<String> get values => [vendor ?? '', date ?? '', total ?? '', tax ?? '', currency ?? '', invoiceNumber ?? ''];

  String toCsv() => '${headers.join(',')}\n${values.map(csvEscape).join(',')}\n';
}

String csvEscape(String v) => RegExp(r'[",\n\r]').hasMatch(v) || v.startsWith(RegExp(r'[=+\-@]')) ? '"${(v.startsWith(RegExp(r'[=+\-@]')) ? "'" : '')}${v.replaceAll('"', '""')}"' : v;

final _amount = RegExp(r'(?<![\d.,])(\d{1,3}(?:[ ,. ]\d{3})*(?:[.,]\d{2})|\d+(?:[.,]\d{2}))(?![\d])');
final _date = RegExp(
  r'\b(\d{1,2}[/.\-]\d{1,2}[/.\-]\d{2,4}|\d{4}[/.\-]\d{1,2}[/.\-]\d{1,2}|\d{1,2}\s+(?:jan|feb|fév|fev|mar|apr|avr|may|mai|jun|juin|jul|juil|aug|aoû|aou|sep|oct|nov|dec|déc)[a-zéû]*\.?\s+\d{2,4}|(?:jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\.?\s+\d{1,2},?\s+\d{4})\b',
  caseSensitive: false,
);
final _totalKw = RegExp(
  r'(grand\s*total|total\s*(?:ttc|due|à payer|a payer|amount)?|amount\s*due|balance\s*due|net\s*à\s*payer|montant\s*(?:total|ttc)?|الإجمالي|المجموع|المبلغ)',
  caseSensitive: false,
);
final _subtotalKw = RegExp(r'(sub\s*-?\s*total|sous[- ]total|total\s*ht|hors\s*taxe)', caseSensitive: false);
final _taxKw = RegExp(r'(\bvat\b|\btva\b|\btax\b|\bgst\b|\bhst\b|taxe|الضريبة|ضريبة)', caseSensitive: false);
final _invoiceKw = RegExp(r'(?:invoice|inv\.?|facture|receipt|reçu|bill|order|n[°º]|no\.?|#|رقم)\s*(?:no\.?|number|n[°º]|#)?\s*[:#]?\s*([A-Z0-9][A-Z0-9\-/]{2,})', caseSensitive: false);
final _currency = RegExp(r'(\bUSD\b|\bEUR\b|\bGBP\b|\bTND\b|\bMAD\b|\bDZD\b|\bAED\b|\bSAR\b|\bCAD\b|\bCHF\b|\bDT\b|\$|€|£|د\.ت|د\.م|ر\.س)');

const _currencyNames = {'\$': 'USD', '€': 'EUR', '£': 'GBP', 'DT': 'TND', 'د.ت': 'TND', 'د.م': 'MAD', 'ر.س': 'SAR'};

String? _lastAmount(String line) {
  final m = _amount.allMatches(line).toList();
  return m.isEmpty ? null : m.last.group(1)!.replaceAll(' ', ' ');
}

double? parseAmount(String s) {
  var t = s.replaceAll(RegExp(r'[  ]'), '');
  final lastComma = t.lastIndexOf(','), lastDot = t.lastIndexOf('.');
  if (lastComma > lastDot) {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else {
    t = t.replaceAll(',', '');
  }
  return double.tryParse(t);
}

ReceiptFields parseReceipt(String text) {
  final lines = text.split(RegExp(r'\r?\n')).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  final f = ReceiptFields();

  // Vendor: first meaningful line near the top.
  for (final l in lines.take(6)) {
    final letters = RegExp(r'[A-Za-zÀ-ÿ؀-ۿ]').allMatches(l).length;
    if (letters < 3 || _date.hasMatch(l) || _amount.hasMatch(l)) continue;
    if (RegExp(r'(receipt|invoice|facture|reçu|tel|phone|www\.|http|@|vat|tva|siret|ice)', caseSensitive: false).hasMatch(l)) continue;
    f.vendor = l;
    break;
  }

  f.date = _date.firstMatch(text)?.group(1);

  // Total: prefer keyword lines (not subtotal), last one wins (grand total is usually lowest).
  String? total;
  for (var i = 0; i < lines.length; i++) {
    final l = lines[i];
    if (_totalKw.hasMatch(l) && !_subtotalKw.hasMatch(l) && !_taxKw.hasMatch(l)) {
      total = _lastAmount(l) ?? (i + 1 < lines.length ? _lastAmount(lines[i + 1]) : null) ?? total;
    }
  }
  if (total == null) {
    // Fall back to the largest amount in the bottom half.
    double best = -1;
    for (final l in lines.skip(lines.length ~/ 2)) {
      for (final m in _amount.allMatches(l)) {
        final v = parseAmount(m.group(1)!) ?? -1;
        if (v > best) {
          best = v;
          total = m.group(1);
        }
      }
    }
  }
  f.total = total;

  for (final l in lines) {
    if (_taxKw.hasMatch(l)) {
      final a = _lastAmount(l);
      if (a != null) {
        f.tax = a;
        break;
      }
    }
  }

  // First keyword match whose value has a digit (an "INVOICE" heading above "Invoice No: 42" must not stop it).
  f.invoiceNumber = _invoiceKw.allMatches(text).map((m) => m.group(1)!).where((v) => RegExp(r'\d').hasMatch(v)).firstOrNull;

  final totalLine = lines.where((l) => f.total != null && l.contains(f.total!)).firstOrNull ?? '';
  final cur = _currency.firstMatch(totalLine) ?? _currency.firstMatch(text);
  if (cur != null) f.currency = _currencyNames[cur.group(1)] ?? cur.group(1)!.toUpperCase();
  return f;
}
