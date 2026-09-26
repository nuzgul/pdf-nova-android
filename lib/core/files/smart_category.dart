/// On-device keyword categorisation (Settings → Smart categories). Looks at the file name and, when available,
/// the first page's text; returns a key from `documentCategories` or null. Nothing leaves the device.
String? suggestCategory(String fileName, [String firstPageText = '']) {
  final name = fileName.toLowerCase();
  final text = firstPageText.length > 4000 ? firstPageText.substring(0, 4000).toLowerCase() : firstPageText.toLowerCase();
  // Ordered: more specific categories first. A file-name hit counts triple.
  const rules = <String, List<String>>{
    'id_documents': [
      'passport',
      'passeport',
      'identity card',
      'id card',
      "carte d'identité",
      'carte d’identité',
      'cin',
      'permis de conduire',
      'driving licence',
      "driver's license",
      'جواز',
      'بطاقة التعريف',
      'بطاقة الهوية',
    ],
    'invoices': ['invoice', 'facture', 'bill to', 'amount due', 'montant dû', 'فاتورة'],
    // Tax papers, not the tax lines every invoice has ("TVA", "VAT", "matricule fiscal" are not enough).
    'tax': [
      'tax return',
      'income tax',
      'irs',
      'impôt',
      'impôts',
      "avis d'imposition",
      'avis d’imposition',
      'déclaration fiscale',
      'déclaration de revenus',
      'declaración de la renta',
      'hacienda',
      'steuererklärung',
      'einkommensteuer',
      'finanzamt',
      'dichiarazione dei redditi',
      'agenzia delle entrate',
      'التصريح الجبائي',
      'الضريبة على الدخل',
    ],
    'receipts': ['receipt', 'reçu', 'ticket de caisse', 'thank you for your purchase', 'merci de votre visite', 'إيصال', 'وصل'],
    'contracts': ['contract', 'contrat', 'agreement', 'accord', 'terms and conditions', 'hereby', 'parties', 'عقد', 'اتفاقية'],
    'forms': ['form', 'formulaire', 'application', 'demande', 'please fill', 'veuillez remplir', 'استمارة', 'طلب'],
    'school': ['homework', 'exam', 'lesson', 'course', 'syllabus', 'devoir', 'examen', 'cours', 'leçon', 'école', 'درس', 'امتحان'],
    'books': ['chapter', 'chapitre', 'isbn', 'table of contents', 'sommaire', 'كتاب', 'فصل'],
    'work': ['report', 'rapport', 'meeting', 'réunion', 'resume', 'curriculum', 'cv', 'proposal', 'quotation', 'devis', 'تقرير'],
  };
  bool hit(String hay, String k) => RegExp(r'(^|[^\p{L}])' + RegExp.escape(k) + r'($|[^\p{L}])', unicode: true).hasMatch(hay);
  String? best;
  var bestScore = 0;
  for (final e in rules.entries) {
    var score = 0;
    for (final k in e.value) {
      if (hit(name, k)) score += 3;
      if (text.isNotEmpty && hit(text, k)) score += 1;
    }
    if (score > bestScore) {
      best = e.key;
      bestScore = score;
    }
  }
  return bestScore >= 2 ? best : null; // one weak body mention is not enough
}
