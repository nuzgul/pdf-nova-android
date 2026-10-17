/// Contact fields read from a business-card OCR text. Only what is actually printed is filled in; nothing is
/// guessed, and nothing is saved by PDF NOVA: the UI offers "Add to contacts" (the contacts app's own form, filled in)
/// and "Copy contact" (vCard text on the clipboard).
class ContactCard {
  const ContactCard({this.name, this.title, this.company, this.phones = const [], this.emails = const [], this.websites = const [], this.address});
  final String? name, title, company, address;
  final List<String> phones, emails, websites;

  bool get isEmpty => name == null && title == null && company == null && address == null && phones.isEmpty && emails.isEmpty && websites.isEmpty;

  /// The fields for Android's "new contact" form (PlatformBridge.addContact): only what was read, at most 3 phones /
  /// e-mails (what the form takes).
  Map<String, Object> toContactFields() => {
    'name': ?name,
    'company': ?company,
    'title': ?title,
    'address': ?address,
    if (phones.isNotEmpty) 'phones': phones.take(3).toList(),
    if (emails.isNotEmpty) 'emails': emails.take(3).toList(),
    if (websites.isNotEmpty) 'websites': websites,
  };

  /// vCard 3.0, understood by Android/iOS contacts apps when pasted or shared.
  String toVCard() {
    String esc(String s) => s.replaceAll(r'\', r'\\').replaceAll(',', r'\,').replaceAll(';', r'\;').replaceAll('\n', r'\n');
    final parts = (name ?? '').trim().split(RegExp(r'\s+'));
    final last = parts.length > 1 ? parts.last : '';
    final first = parts.length > 1 ? parts.sublist(0, parts.length - 1).join(' ') : parts.first;
    return [
      'BEGIN:VCARD',
      'VERSION:3.0',
      if (name != null) ...['N:${esc(last)};${esc(first)};;;', 'FN:${esc(name!)}'] else if (company != null) 'FN:${esc(company!)}',
      if (company != null) 'ORG:${esc(company!)}',
      if (title != null) 'TITLE:${esc(title!)}',
      for (final p in phones) 'TEL;TYPE=VOICE:${esc(p)}',
      for (final e in emails) 'EMAIL;TYPE=INTERNET:${esc(e)}',
      for (final u in websites) 'URL:${esc(u)}',
      if (address != null) 'ADR;TYPE=WORK:;;${esc(address!)};;;;',
      'END:VCARD',
    ].join('\r\n');
  }
}

final _email = RegExp(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}');
final _url = RegExp(
  r'\b(?:https?://)?(?:www\.)?[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*\.(?:com|net|org|io|co|fr|tn|de|es|it|uk|eu|info|biz|dev|app|ma|dz|be|ch|ca|us)(?:/[^\s]*)?\b',
  caseSensitive: false,
);
final _phone = RegExp(r'(?:\+|00)?\(?\d[\d\s().\-/]{6,}\d');
final _fax = RegExp(r'\bfax\b|\bfx\b|télécopie', caseSensitive: false);
final _company = RegExp(
  r'\b(inc|llc|ltd|limited|sarl|sas|sa|gmbh|ag|corp|corporation|company|co\.|group|groupe|studio|agency|agence|consulting|solutions|technologies|labs?|s\.?a\.?r\.?l\.?|bv|plc|pty|srl|spa)\b\.?',
  caseSensitive: false,
);
final _title = RegExp(
  r'\b(manager|director|ceo|cto|cfo|coo|founder|co-founder|owner|engineer|developer|designer|consultant|sales|marketing|president|vice|officer|head|lead|partner|architect|analyst|advisor|associate|specialist|coordinator|assistant|attorney|lawyer|doctor|dr\.?|professor|directeur|directrice|gérant|gérante|responsable|ingénieur|ingénieure|avocat|avocate|chef|commercial|comptable|fondateur|fondatrice|président|présidente|conseiller|conseillère|gerente|ingeniero|abogado|geschäftsführer|leiter|ingegnere|avvocato)\b',
  caseSensitive: false,
);
final _street = RegExp(
  r'\b(street|st\.|avenue|ave\.?|road|rd\.?|boulevard|blvd|lane|drive|suite|floor|rue|av\.|bd|route|chemin|place|impasse|allée|calle|strasse|straße|via|piazza|cité|immeuble|bp|p\.o\. box|zip|cedex)\b',
  caseSensitive: false,
);
final _postcode = RegExp(r'\b\d{4,5}\b');
final _nameLine = RegExp(r"^[A-Za-zÀ-ÖØ-öø-ÿ][A-Za-zÀ-ÖØ-öø-ÿ.'\-]*(?:\s+[A-Za-zÀ-ÖØ-öø-ÿ][A-Za-zÀ-ÖØ-öø-ÿ.'\-]*){1,3}$");

ContactCard parseBusinessCard(String text) {
  final lines = [for (final l in text.split('\n')) l.trim()].where((l) => l.isNotEmpty).toList();
  final emails = <String>{}, websites = <String>{}, phones = <String>{};
  final used = <int>{};
  for (final (i, l) in lines.indexed) {
    final e = _email.allMatches(l).map((m) => m.group(0)!).toList();
    emails.addAll(e);
    final withoutEmail = l.replaceAll(_email, ' ');
    for (final m in _url.allMatches(withoutEmail)) {
      final u = m.group(0)!;
      if (!u.contains('.') || RegExp(r'^\d').hasMatch(u)) continue;
      websites.add(u);
    }
    if (!_fax.hasMatch(l)) {
      for (final m in _phone.allMatches(withoutEmail)) {
        final digits = m.group(0)!.replaceAll(RegExp(r'\D'), '');
        if (digits.length >= 8 && digits.length <= 15) phones.add(m.group(0)!.trim());
      }
    }
    if (e.isNotEmpty || _url.hasMatch(withoutEmail) && withoutEmail.trim().split(RegExp(r'\s+')).length <= 2 || _phone.hasMatch(l) && l.replaceAll(RegExp(r'[^A-Za-z]'), '').length < 12) used.add(i);
  }
  String? pick(bool Function(String) test) {
    for (final (i, l) in lines.indexed) {
      if (used.contains(i) || !test(l)) continue;
      used.add(i);
      return l;
    }
    return null;
  }

  final title = pick((l) => _title.hasMatch(l) && !_company.hasMatch(l) && l.length <= 60);
  final company = pick((l) => _company.hasMatch(l) && l.length <= 60);
  final address = pick((l) => (_street.hasMatch(l) || (_postcode.hasMatch(l) && RegExp('[A-Za-z]{3,}').hasMatch(l))) && l.length <= 90);
  final name = pick((l) => _nameLine.hasMatch(l) && !_title.hasMatch(l) && l.length <= 40);
  return ContactCard(name: name, title: title, company: company, phones: phones.toList(), emails: emails.toList(), websites: websites.toList(), address: address);
}
