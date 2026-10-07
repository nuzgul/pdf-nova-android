import '../../core/search/search_text.dart';
import '../../l10n/generated/app_localizations.dart';
import 'tool_registry.dart';

/// Synonyms people actually type, in every shipped language, so "combine", "fusionner" or "دمج" all find Merge.
/// Localized titles/subtitles are matched too; these only add words the titles don't contain.
const Map<String, List<String>> toolKeywords = {
  'reader': ['open', 'view', 'viewer', 'read', 'lire', 'ouvrir', 'visionneuse', 'قراءة', 'عرض', 'leer', 'lesen', 'leggere'],
  'read_aloud': [
    'tts',
    'speech',
    'voice',
    'listen',
    'audio',
    'mp3',
    'audiobook',
    'livre audio',
    'hörbuch',
    'audiolibro',
    'lecture vocale',
    'écouter',
    'voix',
    'استماع',
    'صوت',
    'vorlesen',
    'escuchar',
    'ascoltare',
  ],
  'reading_mode': ['night', 'dark', 'focus', 'nuit', 'lecture', 'قراءة'],
  'scan': ['scanner', 'camera', 'photo', 'capture', 'numériser', 'caméra', 'مسح', 'ماسح', 'كاميرا', 'escanear', 'scannen', 'scansiona'],
  'high_speed_scan': ['scanner', 'batch', 'multi', 'rafale', 'lot', 'مسح', 'دفعة'],
  'id_scan': ['scanner', 'id card', 'passport', 'license', 'identity', "carte d'identité", 'passeport', 'هوية', 'بطاقة', 'جواز', 'dni', 'ausweis', "carta d'identità"],
  'receipt_scan': ['scanner', 'ticket', 'bill', 'expense', 'reçu', 'facture', 'note de frais', 'إيصال', 'فاتورة', 'recibo', 'quittung', 'ricevuta'],
  'book_scan': ['scanner', 'book', 'pages', 'livre', 'كتاب', 'libro', 'buch'],
  'image_to_pdf': ['jpg', 'jpeg', 'png', 'photo', 'picture', 'gallery', 'convert', 'image en pdf', 'galerie', 'صورة', 'صور', 'imagen', 'bild', 'immagine'],
  'create_pdf': ['template', 'cv', 'resume', 'invoice', 'letter', 'modèle', 'facture', 'قالب', 'plantilla', 'factura', 'vorlage', 'rechnung', 'modello', 'fattura'],
  'text_to_pdf': ['txt', 'note', 'write', 'texte', 'écrire', 'نص', 'texto', 'testo'],
  'web_to_pdf': ['url', 'website', 'html', 'link', 'page web', 'site', 'lien', 'موقع', 'رابط', 'webseite', 'sitio'],
  'edit_text': ['edit pdf', 'pdf editor', 'edit', 'modify', 'change text', 'typo', 'modifier', 'éditer', 'texte', 'تعديل', 'تحرير', 'editar', 'bearbeiten', 'modificare'],
  'annotate': ['highlight', 'draw', 'pen', 'comment', 'note', 'markup', 'shape', 'surligner', 'dessiner', 'annoter', 'تعليق', 'تظليل', 'رسم', 'anotar', 'markieren', 'annotare'],
  'add_image': ['insert', 'picture', 'photo', 'logo', 'insérer', 'إدراج', 'صورة', 'insertar', 'einfügen', 'inserire'],
  'whiteout': ['erase', 'remove', 'hide', 'cover', 'correction', 'effacer', 'masquer', 'مسح', 'إخفاء', 'borrar', 'löschen', 'cancellare'],
  'cert_sign': [
    'certificate',
    'digital signature',
    'pades',
    'p12',
    'pfx',
    'certificat',
    'signature numérique',
    'شهادة',
    'توقيع رقمي',
    'certificado',
    'firma digital',
    'zertifikat',
    'digitale signatur',
    'certificato',
    'firma digitale',
  ],
  'sign': ['signature', 'esign', 'autograph', 'initials', 'signer', 'parapher', 'توقيع', 'وقع', 'firmar', 'unterschreiben', 'firmare'],
  'fill_forms': ['form', 'fields', 'fill', 'acroform', 'formulaire', 'remplir', 'نموذج', 'استمارة', 'formulario', 'formular', 'modulo'],
  'insert_pages': ['add pages', 'blank page', 'append', 'ajouter des pages', 'page blanche', 'insérer', 'إضافة صفحات', 'صفحة فارغة', 'añadir páginas', 'seiten einfügen', 'aggiungere pagine'],
  'remove_blank': ['blank pages', 'empty pages', 'delete', 'pages blanches', 'vides', 'صفحات فارغة', 'páginas en blanco', 'leere seiten', 'pagine vuote'],
  'grayscale': ['black and white', 'b&w', 'gray', 'grey', 'monochrome', 'noir et blanc', 'gris', 'أبيض وأسود', 'رمادي', 'blanco y negro', 'schwarzweiß', 'bianco e nero'],
  'resize_pages': ['page size', 'a4', 'letter', 'scale', 'format', 'taille de page', 'حجم الصفحة', 'tamaño de página', 'seitengröße', 'formato pagina'],
  'extract_images': ['pictures', 'photos', 'save images', 'extraire les images', 'استخراج الصور', 'extraer imágenes', 'bilder extrahieren', 'estrarre immagini'],
  'toc': ['table of contents', 'bookmarks', 'outline', 'chapters', 'sommaire', 'signets', 'فهرس', 'إشارات مرجعية', 'índice', 'marcadores', 'inhaltsverzeichnis', 'lesezeichen', 'indice', 'segnalibri'],
  'letterhead': ['header', 'background', 'template', 'company', 'en-tête', 'papier à en-tête', 'fond', 'ترويسة', 'خلفية', 'membrete', 'fondo', 'briefkopf', 'hintergrund', 'carta intestata'],
  'pdfa': ['pdf/a', 'archive', 'archiving', 'long term', 'archivage', 'أرشفة', 'archivar', 'archivierung', 'archiviazione'],
  'find_replace': [
    'find',
    'replace',
    'search',
    'change text',
    'change words',
    'text',
    'rename',
    'rechercher',
    'remplacer',
    'بحث',
    'استبدال',
    'buscar',
    'reemplazar',
    'suchen',
    'ersetzen',
    'trova',
    'sostituisci',
  ],
  'create_form': ['fillable', 'form fields', 'checkbox', 'text field', 'créer un formulaire', 'champs', 'إنشاء نموذج', 'crear formulario', 'formular erstellen', 'creare modulo'],
  'add_links': ['link', 'hyperlink', 'url', 'website', 'email', 'mailto', 'phone', 'clickable', 'cliquable', 'lien', 'رابط', 'enlace', 'verknüpfung', 'collegamento'],
  'duplex_scan': ['double-sided', 'both sides', 'duplex', 'recto verso', 'deux faces', 'وجهين', 'doble cara', 'beidseitig', 'fronte retro'],
  'merge': ['combine', 'join', 'append', 'concatenate', 'fusionner', 'combiner', 'assembler', 'دمج', 'ضم', 'unir', 'combinar', 'zusammenführen', 'unire'],
  'split': ['separate', 'divide', 'cut', 'diviser', 'séparer', 'scinder', 'تقسيم', 'فصل', 'dividir', 'teilen', 'dividere'],
  'organize': ['reorder', 'rotate', 'delete pages', 'sort', 'move pages', 'réorganiser', 'pivoter', 'supprimer des pages', 'ترتيب', 'تدوير', 'ordenar', 'sortieren', 'riordinare'],
  'extract_pages': ['select pages', 'pull', 'extraire', 'استخراج', 'extraer', 'extrahieren', 'estrarre'],
  'crop_pages': ['trim', 'margins', 'rogner', 'recadrer', 'قص', 'recortar', 'zuschneiden', 'ritagliare'],
  'compress': ['shrink', 'reduce', 'smaller', 'optimize', 'size', 'compresser', 'réduire', 'taille', 'ضغط', 'تصغير', 'comprimir', 'komprimieren', 'comprimere'],
  'flatten': ['flat', 'lock annotations', 'aplatir', 'تسطيح', 'aplanar', 'reduzieren', 'appiattire'],
  'repair': [
    'fix',
    'broken',
    'corrupt',
    'recover',
    'reconstruct',
    'rebuild',
    'reconstruire',
    'reconstruir',
    'rekonstruieren',
    'ricostruire',
    'إعادة بناء',
    'réparer',
    'corrompu',
    'إصلاح',
    'reparar',
    'reparieren',
    'riparare',
  ],
  'pdf_to_jpg': ['image', 'jpeg', 'picture', 'export', 'convertir', 'صورة', 'imagen', 'bild'],
  'pdf_to_png': ['image', 'picture', 'export', 'convertir', 'صورة', 'imagen', 'bild'],
  'pdf_to_text': ['extract text', 'txt', 'copy text', 'extraire le texte', 'استخراج النص', 'extraer texto', 'text extrahieren'],
  'excel_to_pdf': ['excel', 'xlsx', 'xls', 'ods', 'spreadsheet', 'tableur', 'hoja de cálculo', 'tabelle', 'foglio', 'جدول', 'convert'],
  'office_to_pdf': ['word', 'docx', 'doc', 'excel', 'xlsx', 'xls', 'powerpoint', 'pptx', 'ppt', 'convert', 'convertir', 'تحويل', 'konvertieren'],
  'pdf_to_office': ['word', 'docx', 'excel', 'xlsx', 'powerpoint', 'pptx', 'convert', 'convertir', 'تحويل', 'konvertieren'],
  'protect': ['password', 'encrypt', 'lock', 'secure', 'mot de passe', 'chiffrer', 'verrouiller', 'كلمة المرور', 'تشفير', 'contraseña', 'passwort', 'password'],
  'unlock': ['password', 'decrypt', 'remove password', 'déverrouiller', 'فك', 'إلغاء القفل', 'desbloquear', 'entsperren', 'sbloccare'],
  'redact': ['censor', 'black out', 'hide', 'sensitive', 'caviarder', 'masquer', 'حجب', 'censurar', 'schwärzen', 'oscurare'],
  'metadata': ['properties', 'author', 'privacy', 'exif', 'propriétés', 'métadonnées', 'بيانات وصفية', 'metadatos', 'metadaten', 'metadati'],
  'watermark': ['brand', 'confidential', 'draft', 'filigrane', 'علامة مائية', 'marca de agua', 'wasserzeichen', 'filigrana'],
  'page_numbers': ['numbering', 'paginate', 'numéroter', 'pagination', 'ترقيم', 'numerar', 'seitenzahlen', 'numerare'],
  'header_footer': ['header', 'footer', 'logo', 'date', 'page number', 'filename', 'en-tête', 'pied de page', 'رأس', 'تذييل', 'encabezado', 'kopfzeile', 'intestazione'],
  'stamp': ['approved', 'paid', 'tampon', 'cachet', 'ختم', 'sello', 'stempel', 'timbro'],
  'ocr': ['extract text', 'recognize', 'text recognition', 'scan to text', 'reconnaissance', 'extraire le texte', 'التعرف', 'استخراج النص', 'reconocer', 'texterkennung', 'riconoscimento'],
  'searchable_pdf': ['ocr', 'search', 'recherche', 'بحث', 'buscar', 'durchsuchbar'],
  'ask_pdf': ['ai', 'chat', 'question', 'answer', 'ia', 'poser', 'réponse', 'ذكاء', 'سؤال', 'pregunta', 'frage', 'domanda'],
  'summarize': ['ai', 'summary', 'tldr', 'overview', 'ia', 'résumé', 'résumer', 'ملخص', 'تلخيص', 'resumen', 'zusammenfassung', 'riassunto'],
  'tasks': ['action items', 'to do', 'todo', 'deadline', 'due', 'obligations', 'follow up', 'tâches', 'échéance', 'à faire', 'tareas', 'plazo', 'aufgaben', 'frist', 'scadenza', 'المهام', 'موعد'],
  'compare': ['diff', 'difference', 'changes', 'versions', 'comparer', 'différences', 'مقارنة', 'comparar', 'vergleichen', 'confrontare'],
  'extract_tables': ['table', 'excel', 'csv', 'spreadsheet', 'tableau', 'جدول', 'tabla', 'tabelle', 'tabella'],
  'receipt_extract': ['receipt', 'total', 'expense', 'invoice', 'reçu', 'facture', 'dépense', 'إيصال', 'فاتورة', 'recibo', 'rechnung', 'fattura'],
  'translate': ['ai', 'language', 'traduire', 'traduction', 'langue', 'ترجمة', 'traducir', 'übersetzen', 'tradurre'],
  'study': [
    'ai',
    'flashcards',
    'flashcard',
    'quiz',
    'notes',
    'learn',
    'exam',
    'revision',
    'glossary',
    'outline',
    'mind map',
    'practice',
    'formula',
    'examen',
    'révision',
    'امتحان',
    'réviser',
    'étudier',
    'fiches',
    'دراسة',
    'اختبار',
    'estudiar',
    'lernen',
    'studiare',
  ],
  'multi_ai': ['ai', 'multiple', 'across', 'library', 'documents', 'plusieurs', 'مستندات', 'varios', 'mehrere', 'più'],
};

/// Tools matching [query], best first: phrase at a title word start → phrase in title → all words in title → keyword → other. Order is stable within a rank.
List<ToolDef> searchTools(AppLocalizations l, String query, {Iterable<ToolDef>? within}) {
  final tools = (within ?? allTools).toList();
  final tokens = queryTokens(query);
  if (tokens.isEmpty) return tools;
  final hits = <(int, int, ToolDef)>[];
  for (var i = 0; i < tools.length; i++) {
    final t = tools[i];
    final title = foldText(toolTitle(l, t.id));
    final keywords = foldText([t.id.replaceAll('_', ' '), ...?toolKeywords[t.id]].join(' | '));
    final subtitle = foldText(toolSubtitle(l, t.id));
    final about = foldText(l.toolAbout(t.id));
    if (!tokens.every((w) => title.contains(w) || keywords.contains(w) || subtitle.contains(w) || about.contains(w))) continue;
    final phrase = tokens.join(' ');
    final rank = title.startsWith(phrase) || title.contains(' $phrase')
        ? 0
        : title.contains(phrase)
        ? 1
        : tokens.every(title.contains)
        ? 2
        : keywords.contains(phrase)
        ? 3
        : tokens.every((w) => title.contains(w) || keywords.contains(w) || subtitle.contains(w))
        ? 4
        : 5; // only the full description matches
    hits.add((rank, i, t));
  }
  hits.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
  return [for (final h in hits) h.$3];
}
