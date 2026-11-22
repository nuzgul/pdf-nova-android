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

/// A CSV cell: quoted when needed; a value a spreadsheet would run as a formula (= + - @ first) gets a leading
/// apostrophe, unless it is a plain number ("-1,234.00", "+33612345678"): those stay numbers (audit 2026-11-21:
/// negative amounts became text and broke sums).
String csvEscape(String v) {
  final formula = v.startsWith(RegExp(r'[=+\-@]')) && !_plainNumber.hasMatch(v);
  return RegExp(r'[",\n\r]').hasMatch(v) || formula ? '"${formula ? "'" : ''}${v.replaceAll('"', '""')}"' : v;
}

final _plainNumber = RegExp(r'^[+-]?\d+([.,]\d+)*$');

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

final _contactKw = RegExp(r'(tel|phone|fax|www\.|http|@|invoice|facture|receipt|reçu|siret|iban)', caseSensitive: false);

/// Item lines of a receipt: text followed by amounts ("Room Service Breakfast 1 40.00 40.00"), as
/// [description, qty, unit price, amount]. Totals, tax, dates and contact lines are skipped; qty and unit price are
/// filled only when the line has them.
List<List<String>> parseLineItems(String text) {
  final out = <List<String>>[];
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final l = raw.trim();
    if (l.isEmpty || _totalKw.hasMatch(l) || _subtotalKw.hasMatch(l) || _taxKw.hasMatch(l) || _date.hasMatch(l) || _contactKw.hasMatch(l)) continue;
    final amounts = _amount.allMatches(l).toList();
    if (amounts.isEmpty) continue;
    var desc = l.substring(0, amounts.first.start).replaceAll(RegExp(r'[\s$€£:]+$'), '').trim();
    var qty = '';
    final q = RegExp(r'^(.*?)\s+(\d{1,3})\s*[x×]?$').firstMatch(desc);
    if (q != null) {
      desc = q.group(1)!.trim();
      qty = q.group(2)!;
    }
    if (RegExp(r'[A-Za-zÀ-ÿ؀-ۿ]').allMatches(desc).length < 3) continue;
    final amount = amounts.last.group(1)!;
    var price = amounts.length >= 2 ? amounts[amounts.length - 2].group(1)! : (qty.isEmpty || qty == '1' ? amount : '');
    // "2 190.00 380.00": the space-grouped match is qty + unit price, not 2,190.00.
    final split = RegExp(r'^(\d{1,3}) (\d+[.,]\d{2})$').firstMatch(price);
    if (qty.isEmpty && amounts.length >= 2 && split != null) {
      qty = split.group(1)!;
      price = split.group(2)!;
    }
    out.add([desc, qty, price, amount]);
  }
  return out;
}

/// A spending category from the receipt's words, or null: travel, meals, fuel, office, utilities.
String? guessReceiptCategory(String text) {
  final t = text.toLowerCase();
  const rules = {
    'travel': r'hotel|suite|lodging|motel|airbnb|airline|flight|boarding|taxi|uber|train|sncf|hôtel|vol\b',
    'meals': r'restaurant|café|cafe|coffee|bakery|boulangerie|pizza|meal|breakfast|lunch|dinner|bistro|brasserie',
    'fuel': r'fuel|petrol|gasoline|diesel|carburant|essence|station service|gas station|parking|toll|péage',
    'office': r'office|stationery|papeterie|printer|toner|software|subscription|licen[cs]e|abonnement',
    'utilities': r'electricity|électricité|water bill|internet|telecom|mobile plan|broadband|gaz naturel',
  };
  for (final e in rules.entries) {
    if (RegExp(e.value).hasMatch(t)) return e.key;
  }
  return null;
}

const _months = {
  'jan': 1,
  'feb': 2,
  'fév': 2,
  'fev': 2,
  'mar': 3,
  'apr': 4,
  'avr': 4,
  'may': 5,
  'mai': 5,
  'jun': 6,
  'juin': 6,
  'jul': 7,
  'juil': 7,
  'aug': 8,
  'aoû': 8,
  'aou': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
  'déc': 12,
};

/// A receipt date as YYYY-MM-DD, or null when it cannot be read. Numeric dates are day-first unless the first
/// number cannot be a day-of-month order (e.g. 10/24/2026).
String? isoReceiptDate(String s) {
  String fmt(int y, int m, int d) {
    if (y < 100) y += 2000;
    return '${y.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
  }

  bool ok(int m, int d) => m >= 1 && m <= 12 && d >= 1 && d <= 31;
  final t = s.trim().toLowerCase();
  var m = RegExp(r'^(\d{4})[/.\-](\d{1,2})[/.\-](\d{1,2})$').firstMatch(t);
  if (m != null) {
    final (y, mo, d) = (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    return ok(mo, d) ? fmt(y, mo, d) : null;
  }
  m = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{2,4})$').firstMatch(t);
  if (m != null) {
    final (a, b, y) = (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (ok(b, a)) return fmt(y, b, a);
    if (ok(a, b)) return fmt(y, a, b);
    return null;
  }
  int? month(String w) => _months.entries.where((e) => w.startsWith(e.key)).firstOrNull?.value;
  m = RegExp(r'^(\d{1,2})\s+([a-zéû]+)\.?\s+(\d{2,4})$').firstMatch(t);
  if (m != null) {
    final mo = month(m[2]!);
    return mo == null ? null : fmt(int.parse(m[3]!), mo, int.parse(m[1]!));
  }
  m = RegExp(r'^([a-z]+)\.?\s+(\d{1,2}),?\s+(\d{4})$').firstMatch(t);
  if (m != null) {
    final mo = month(m[1]!);
    return mo == null ? null : fmt(int.parse(m[3]!), mo, int.parse(m[2]!));
  }
  return null;
}
