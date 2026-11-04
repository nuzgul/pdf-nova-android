# Google Play store listing — PDF NOVA (EN, FR, ES, DE, IT, AR)

Entered in Play Console 2026-10-23 for en-US (default), fr-FR, ar, de-DE, es-ES, es-419 (same text as es-ES), it-IT:
text + feature graphic per language. Since 2026-10-31 every language has its own phone screenshots (AR: 7, no Edit
slide, see `SCREENSHOTS.md`), uploaded to every listing 2026-10-31 with `tool/play/upload_graphics.py`. Release notes: the `notes:*` blocks, pasted into each release with
`<lang>` tags. Limits: title 30, short description 80, full description 4000 characters
(`python tool/play/check_listing.py` checks them).

Only claims the app keeps today: Unlock PDF (inactive), cloud drives and Vault Sync (not yet tried with real sign-ins on
the phone) are left out on purpose. Add them once they pass phone QA. If the lifetime product is never created,
change "or a one-time purchase" in both languages.

Other listing fields: category **Productivity**; contact e-mail `support@pdf-nova.com`; website `https://pdf-nova.com`;
privacy policy `https://pdf-nova.com/privacy`. App icon `assets/branding/icon_play.png`.

Graphics (redesigned 2026-10-31, git-ignored, main checkout `C:\claude\app-pdf-nova\dist\play-store-assets\`):
`screenshots/<lang>/01_home … 08_tools.png` (1080×1920, upload in this order), `feature-graphic/feature_graphic_<lang>.png`
(1024×500), `previews/` = contact sheets only. Built from the real captures in `dist/play/raw/<lang>/<key>.png`
(all six languages: Paperly_API35 emulator, QA build, 2026-10-31) with
`python tool/play/make_graphics.py dist/play/raw dist/play-store-assets`; design system, specs and how to retake
captures: `docs/play/SCREENSHOTS.md`. Sample PDFs: `python tool/play/sample_docs.py <dir>` (fictional, all six languages).
The pre-redesign graphics and the old Xiaomi captures are kept in `dist/play/_superseded_2026-10-23/`.

## English (en-US)

### Title
<!-- title:en -->
PDF NOVA: PDF Editor & Scanner
<!-- /title:en -->

### Short description
<!-- short:en -->
Edit, scan, sign and convert PDFs on your phone. Most tools work offline.
<!-- /short:en -->

### Full description
<!-- full:en -->
PDF NOVA puts a complete PDF toolkit in your pocket. Edit the text of a PDF, scan paper documents, sign contracts, fill in forms and convert files to and from Word, Excel and PowerPoint, with more than 50 tools in one app.

Most tools run on your phone itself: your documents are not uploaded, and they work without an internet connection.

EDIT PDF
• Change existing text in its original style
• Add text, images, shapes, links and stamps
• Highlight, underline, draw and add notes
• Find and replace words in the whole document
• Watermark, page numbers, header and footer, letterhead

SCAN TO PDF
• Automatic edge detection, perspective correction and clean-up filters
• Batch, double-sided, ID card, receipt and book modes
• Text recognition (OCR) makes scans searchable, Arabic included

SIGN AND FILL
• Draw your signature once and place it on any page
• Fill in PDF forms or create your own fillable forms
• Sign with a digital certificate

CONVERT
• Word, Excel and PowerPoint to PDF, right on your phone
• PDF to Word, Excel or PowerPoint
• Images, text and web pages to PDF
• PDF to JPG, PNG or text; extract images and tables

ORGANIZE PAGES
• Merge, split, reorder, rotate, delete, extract and insert pages
• Crop, resize, compress, convert to grayscale, remove blank pages
• Table of contents, PDF/A for long-term archiving

PROTECT
• Password protection with AES-256 encryption
• True redaction: the hidden text is removed from the file, not just covered
• Remove metadata such as author and keywords
• Lock the app with your fingerprint, face or screen lock

READ
• Fast viewer with search, outline, bookmarks and thumbnails
• Reading mode and night filter
• Read Aloud with your phone's voices
• Compare two PDFs and see what changed

SMART TOOLS (optional, need internet)
• Summaries, tasks and deadlines, answers from your document with page references
• Translate documents into English, French, Arabic, Spanish, German or Italian
• Study tools: notes, flashcards, quizzes
Text is sent only when you use these tools; it is processed and not stored.

FREE AND PRO
PDF NOVA is free to download and use, with ads. Some tools use operation credits; watch a short video to get more. PDF NOVA Pro removes ads and limits and adds Ask PDF and the study tools, as a subscription or a one-time purchase.

Available in English, French, Arabic, Spanish, German and Italian.

Questions or ideas: support@pdf-nova.com
Privacy policy: https://pdf-nova.com/privacy
<!-- /full:en -->

### Release notes (first release)
<!-- notes:en -->
First release of PDF NOVA: edit, scan, sign, convert and organize your PDFs.
<!-- /notes:en -->

## Français (fr-FR)

### Titre
<!-- title:fr -->
PDF NOVA : Éditeur PDF & Scan
<!-- /title:fr -->

### Description courte
<!-- short:fr -->
Modifiez, scannez, signez et convertissez vos PDF, souvent sans connexion.
<!-- /short:fr -->

### Description complète
<!-- full:fr -->
PDF NOVA met un atelier PDF complet dans votre poche. Modifiez le texte d'un PDF, numérisez vos documents papier, signez vos contrats, remplissez des formulaires et convertissez vos fichiers depuis et vers Word, Excel et PowerPoint : plus de 50 outils dans une seule application.

La plupart des outils fonctionnent directement sur votre téléphone : vos documents ne sont pas envoyés en ligne, et tout marche sans connexion internet.

MODIFIER UN PDF
• Modifiez le texte existant dans son style d'origine
• Ajoutez du texte, des images, des formes, des liens et des tampons
• Surlignez, soulignez, dessinez et ajoutez des notes
• Rechercher et remplacer dans tout le document
• Filigrane, numéros de page, en-tête et pied de page, papier à en-tête

SCANNER EN PDF
• Détection automatique des bords, correction de perspective et filtres de nettoyage
• Modes rafale, recto verso, carte d'identité, ticket de caisse et livre
• Reconnaissance de texte (OCR) pour des scans consultables, arabe compris

SIGNER ET REMPLIR
• Dessinez votre signature une fois et placez-la sur n'importe quelle page
• Remplissez des formulaires PDF ou créez vos propres formulaires
• Signature avec un certificat numérique

CONVERTIR
• Word, Excel et PowerPoint en PDF, directement sur le téléphone
• PDF en Word, Excel ou PowerPoint
• Images, texte et pages web en PDF
• PDF en JPG, PNG ou texte ; extraction d'images et de tableaux

ORGANISER LES PAGES
• Fusionner, diviser, réordonner, pivoter, supprimer, extraire et insérer des pages
• Rogner, redimensionner, compresser, passer en niveaux de gris, supprimer les pages blanches
• Table des matières, PDF/A pour l'archivage

PROTÉGER
• Mot de passe avec chiffrement AES-256
• Caviardage réel : le texte masqué est retiré du fichier, pas seulement recouvert
• Suppression des métadonnées (auteur, mots-clés…)
• Verrouillage de l'application par empreinte, visage ou verrouillage d'écran

LIRE
• Lecteur rapide avec recherche, sommaire, signets et miniatures
• Mode lecture et filtre de nuit
• Lecture à voix haute avec les voix de votre téléphone
• Comparez deux PDF et voyez ce qui a changé

OUTILS INTELLIGENTS (facultatifs, connexion requise)
• Résumés, tâches et échéances, réponses tirées de votre document avec les numéros de page
• Traduction en anglais, français, arabe, espagnol, allemand ou italien
• Outils d'étude : fiches, cartes mémoire, quiz
Le texte n'est envoyé que lorsque vous utilisez ces outils ; il est traité puis n'est pas conservé.

GRATUIT ET PRO
PDF NOVA est gratuit, avec des publicités. Certains outils utilisent des crédits d'opération ; regardez une courte vidéo pour en obtenir davantage. PDF NOVA Pro supprime les publicités et les limites et ajoute Interroger le PDF et les outils d'étude, par abonnement ou en achat unique.

Disponible en français, anglais, arabe, espagnol, allemand et italien.

Questions ou idées : support@pdf-nova.com
Politique de confidentialité : https://pdf-nova.com/privacy
<!-- /full:fr -->

### Notes de version (première version)
<!-- notes:fr -->
Première version de PDF NOVA : modifiez, scannez, signez, convertissez et organisez vos PDF.
<!-- /notes:fr -->

## Español (es-ES, same text for es-419)

### Título
<!-- title:es -->
PDF NOVA: Editor PDF y Escáner
<!-- /title:es -->

### Descripción breve
<!-- short:es -->
Edita, escanea, firma y convierte PDF en tu móvil, casi todo sin conexión.
<!-- /short:es -->

### Descripción completa
<!-- full:es -->
PDF NOVA pone un taller PDF completo en tu bolsillo. Edita el texto de un PDF, escanea documentos en papel, firma contratos, rellena formularios y convierte archivos desde y hacia Word, Excel y PowerPoint: más de 50 herramientas en una sola app.

La mayoría de las herramientas funcionan en el propio teléfono: tus documentos no se suben a internet y todo funciona sin conexión.

EDITAR PDF
• Cambia el texto existente con su estilo original
• Añade texto, imágenes, formas, enlaces y sellos
• Resalta, subraya, dibuja y añade notas
• Busca y reemplaza en todo el documento
• Marca de agua, números de página, encabezado y pie de página, membrete

ESCANEAR A PDF
• Detección automática de bordes, corrección de perspectiva y filtros de limpieza
• Modos por lotes, doble cara, documento de identidad, ticket y libro
• Reconocimiento de texto (OCR) para escaneos con búsqueda, árabe incluido

FIRMAR Y RELLENAR
• Dibuja tu firma una vez y colócala en cualquier página
• Rellena formularios PDF o crea tus propios formularios
• Firma con un certificado digital

CONVERTIR
• Word, Excel y PowerPoint a PDF, directamente en el teléfono
• PDF a Word, Excel o PowerPoint
• Imágenes, texto y páginas web a PDF
• PDF a JPG, PNG o texto; extrae imágenes y tablas

ORGANIZAR PÁGINAS
• Une, divide, reordena, gira, elimina, extrae e inserta páginas
• Recorta, redimensiona, comprime, pasa a escala de grises, quita páginas en blanco
• Índice, PDF/A para archivo a largo plazo

PROTEGER
• Contraseña con cifrado AES-256
• Censura real: el texto oculto se elimina del archivo, no solo se tapa
• Elimina metadatos como autor y palabras clave
• Bloquea la app con tu huella, tu rostro o el bloqueo de pantalla

LEER
• Visor rápido con búsqueda, índice, marcadores y miniaturas
• Modo lectura y filtro nocturno
• Lectura en voz alta con las voces de tu teléfono
• Compara dos PDF y ve qué ha cambiado

HERRAMIENTAS INTELIGENTES (opcionales, requieren internet)
• Resúmenes, tareas y plazos, respuestas de tu documento con número de página
• Traduce documentos al inglés, francés, árabe, español, alemán o italiano
• Herramientas de estudio: apuntes, tarjetas de memoria, cuestionarios
El texto solo se envía cuando usas estas herramientas; se procesa y no se guarda.

GRATIS Y PRO
PDF NOVA es gratis, con anuncios. Algunas herramientas usan créditos de operación; mira un vídeo corto para conseguir más. PDF NOVA Pro elimina los anuncios y los límites y añade Preguntar al PDF y las herramientas de estudio, con suscripción o compra única.

Disponible en español, inglés, francés, árabe, alemán e italiano.

Preguntas o ideas: support@pdf-nova.com
Política de privacidad: https://pdf-nova.com/privacy
<!-- /full:es -->

### Notas de la versión
<!-- notes:es -->
Primera versión de PDF NOVA: edita, escanea, firma, convierte y organiza tus PDF.
<!-- /notes:es -->

## Deutsch (de-DE)

### Titel
<!-- title:de -->
PDF NOVA: PDF-Editor & Scanner
<!-- /title:de -->

### Kurzbeschreibung
<!-- short:de -->
PDFs bearbeiten, scannen, unterschreiben und umwandeln – meist ganz offline.
<!-- /short:de -->

### Vollständige Beschreibung
<!-- full:de -->
PDF NOVA ist deine komplette PDF-Werkstatt für unterwegs. Bearbeite den Text eines PDFs, scanne Papierdokumente, unterschreibe Verträge, fülle Formulare aus und wandle Dateien von und nach Word, Excel und PowerPoint um – mit über 50 Werkzeugen in einer App.

Die meisten Werkzeuge laufen direkt auf deinem Handy: Deine Dokumente werden nicht hochgeladen und alles funktioniert ohne Internetverbindung.

PDF BEARBEITEN
• Vorhandenen Text im Originalstil ändern
• Text, Bilder, Formen, Links und Stempel hinzufügen
• Markieren, unterstreichen, zeichnen und Notizen hinzufügen
• Suchen und Ersetzen im ganzen Dokument
• Wasserzeichen, Seitenzahlen, Kopf- und Fußzeile, Briefkopf

ALS PDF SCANNEN
• Automatische Kantenerkennung, Perspektivkorrektur und Bereinigungsfilter
• Stapel-, Duplex-, Ausweis-, Beleg- und Buchmodus
• Texterkennung (OCR) macht Scans durchsuchbar, auch auf Arabisch

UNTERSCHREIBEN UND AUSFÜLLEN
• Unterschrift einmal zeichnen und auf jeder Seite platzieren
• PDF-Formulare ausfüllen oder eigene ausfüllbare Formulare erstellen
• Mit einem digitalen Zertifikat signieren

UMWANDELN
• Word, Excel und PowerPoint in PDF, direkt auf dem Handy
• PDF in Word, Excel oder PowerPoint
• Bilder, Text und Webseiten in PDF
• PDF in JPG, PNG oder Text; Bilder und Tabellen extrahieren

SEITEN ORGANISIEREN
• Seiten zusammenführen, teilen, sortieren, drehen, löschen, extrahieren und einfügen
• Zuschneiden, Größe ändern, komprimieren, in Graustufen umwandeln, leere Seiten entfernen
• Inhaltsverzeichnis, PDF/A für die Langzeitarchivierung

SCHÜTZEN
• Passwortschutz mit AES-256-Verschlüsselung
• Echtes Schwärzen: Der verborgene Text wird aus der Datei entfernt, nicht nur verdeckt
• Metadaten wie Autor und Stichwörter entfernen
• App-Sperre per Fingerabdruck, Gesicht oder Displaysperre

LESEN
• Schneller Viewer mit Suche, Gliederung, Lesezeichen und Miniaturansichten
• Lesemodus und Nachtfilter
• Vorlesen mit den Stimmen deines Handys
• Zwei PDFs vergleichen und Änderungen sehen

SMARTE WERKZEUGE (optional, Internet nötig)
• Zusammenfassungen, Aufgaben und Fristen, Antworten aus deinem Dokument mit Seitenangabe
• Dokumente übersetzen: Englisch, Französisch, Arabisch, Spanisch, Deutsch oder Italienisch
• Lernwerkzeuge: Notizen, Karteikarten, Quiz
Text wird nur gesendet, wenn du diese Werkzeuge nutzt; er wird verarbeitet und nicht gespeichert.

KOSTENLOS UND PRO
PDF NOVA ist kostenlos und werbefinanziert. Manche Werkzeuge verbrauchen Aktions-Credits; mit einem kurzen Video bekommst du neue. PDF NOVA Pro entfernt Werbung und Limits und schaltet PDF fragen und die Lernwerkzeuge frei – im Abo oder als Einmalkauf.

Verfügbar auf Deutsch, Englisch, Französisch, Arabisch, Spanisch und Italienisch.

Fragen oder Ideen: support@pdf-nova.com
Datenschutzerklärung: https://pdf-nova.com/privacy
<!-- /full:de -->

### Versionshinweise
<!-- notes:de -->
Erste Version von PDF NOVA: PDFs bearbeiten, scannen, unterschreiben, umwandeln und ordnen.
<!-- /notes:de -->

## Italiano (it-IT)

### Titolo
<!-- title:it -->
PDF NOVA: Editor PDF e Scanner
<!-- /title:it -->

### Breve descrizione
<!-- short:it -->
Modifica, scansiona, firma e converti PDF sul telefono, quasi tutto offline.
<!-- /short:it -->

### Descrizione completa
<!-- full:it -->
PDF NOVA mette in tasca un laboratorio PDF completo. Modifica il testo di un PDF, scansiona documenti cartacei, firma contratti, compila moduli e converti file da e verso Word, Excel e PowerPoint: oltre 50 strumenti in un'unica app.

La maggior parte degli strumenti funziona direttamente sul telefono: i tuoi documenti non vengono caricati online e tutto funziona senza connessione.

MODIFICA PDF
• Cambia il testo esistente mantenendo lo stile originale
• Aggiungi testo, immagini, forme, link e timbri
• Evidenzia, sottolinea, disegna e aggiungi note
• Trova e sostituisci in tutto il documento
• Filigrana, numeri di pagina, intestazione e piè di pagina, carta intestata

SCANSIONA IN PDF
• Rilevamento automatico dei bordi, correzione della prospettiva e filtri di pulizia
• Modalità in serie, fronte-retro, documento d'identità, scontrino e libro
• Riconoscimento del testo (OCR) per scansioni ricercabili, arabo compreso

FIRMA E COMPILA
• Disegna la tua firma una volta e posizionala su qualsiasi pagina
• Compila moduli PDF o crea moduli compilabili
• Firma con un certificato digitale

CONVERTI
• Word, Excel e PowerPoint in PDF, direttamente sul telefono
• PDF in Word, Excel o PowerPoint
• Immagini, testo e pagine web in PDF
• PDF in JPG, PNG o testo; estrai immagini e tabelle

ORGANIZZA LE PAGINE
• Unisci, dividi, riordina, ruota, elimina, estrai e inserisci pagine
• Ritaglia, ridimensiona, comprimi, converti in scala di grigi, rimuovi pagine vuote
• Indice, PDF/A per l'archiviazione a lungo termine

PROTEGGI
• Password con crittografia AES-256
• Oscuramento reale: il testo nascosto viene rimosso dal file, non solo coperto
• Rimuovi metadati come autore e parole chiave
• Blocca l'app con impronta, volto o blocco schermo

LEGGI
• Visualizzatore veloce con ricerca, sommario, segnalibri e miniature
• Modalità lettura e filtro notte
• Lettura ad alta voce con le voci del telefono
• Confronta due PDF e vedi cosa è cambiato

STRUMENTI INTELLIGENTI (facoltativi, serve internet)
• Riassunti, attività e scadenze, risposte dal tuo documento con i numeri di pagina
• Traduci documenti in inglese, francese, arabo, spagnolo, tedesco o italiano
• Strumenti di studio: appunti, flashcard, quiz
Il testo viene inviato solo quando usi questi strumenti; viene elaborato e non conservato.

GRATIS E PRO
PDF NOVA è gratuito, con pubblicità. Alcuni strumenti usano crediti operazione; guarda un breve video per ottenerne altri. PDF NOVA Pro rimuove pubblicità e limiti e aggiunge Chiedi al PDF e gli strumenti di studio, in abbonamento o con acquisto unico.

Disponibile in italiano, inglese, francese, arabo, spagnolo e tedesco.

Domande o idee: support@pdf-nova.com
Informativa sulla privacy: https://pdf-nova.com/privacy
<!-- /full:it -->

### Note di rilascio
<!-- notes:it -->
Prima versione di PDF NOVA: modifica, scansiona, firma, converti e organizza i tuoi PDF.
<!-- /notes:it -->

## العربية (ar)

### العنوان
<!-- title:ar -->
PDF NOVA: محرر PDF وماسح ضوئي
<!-- /title:ar -->

### الوصف المختصر
<!-- short:ar -->
عدّل وامسح ووقّع وحوّل ملفات PDF على هاتفك، ومعظم الأدوات تعمل دون إنترنت.
<!-- /short:ar -->

### الوصف الكامل
<!-- full:ar -->
يضع PDF NOVA ورشة PDF كاملة في جيبك. عدّل نص ملفات PDF، وامسح مستنداتك الورقية، ووقّع العقود، واملأ النماذج، وحوّل الملفات من وإلى Word وExcel وPowerPoint، مع أكثر من 50 أداة في تطبيق واحد.

تعمل معظم الأدوات على هاتفك مباشرة: لا تُرفع مستنداتك إلى الإنترنت، وكل شيء يعمل دون اتصال.

تعديل PDF
• غيّر النص الموجود مع الحفاظ على تنسيقه الأصلي
• أضف نصوصًا وصورًا وأشكالًا وروابط وأختامًا
• ظلّل وسطّر وارسم وأضف ملاحظات
• ابحث واستبدل في المستند كله
• علامة مائية، أرقام صفحات، رأس وتذييل، ورق رسمي

المسح إلى PDF
• كشف تلقائي للحواف وتصحيح المنظور وفلاتر تنظيف
• أوضاع المسح المتتابع، والوجهين، وبطاقة الهوية، والإيصال، والكتاب
• التعرّف على النص (OCR) لجعل المسح قابلًا للبحث، بما في ذلك العربية

التوقيع والتعبئة
• ارسم توقيعك مرة واحدة وضعه في أي صفحة
• املأ نماذج PDF أو أنشئ نماذجك القابلة للتعبئة
• وقّع بشهادة رقمية

التحويل
• Word وExcel وPowerPoint إلى PDF مباشرة على هاتفك
• PDF إلى Word أو Excel أو PowerPoint
• الصور والنصوص وصفحات الويب إلى PDF
• PDF إلى JPG أو PNG أو نص؛ استخراج الصور والجداول

تنظيم الصفحات
• دمج الصفحات وتقسيمها وترتيبها وتدويرها وحذفها واستخراجها وإدراجها
• قصّ، تغيير الحجم، ضغط، تحويل إلى تدرّج رمادي، حذف الصفحات الفارغة
• جدول المحتويات، وPDF/A للأرشفة طويلة الأمد

الحماية
• كلمة مرور بتشفير AES-256
• تنقيح حقيقي: يُحذف النص المخفي من الملف ولا يُغطّى فقط
• إزالة البيانات الوصفية مثل المؤلف والكلمات المفتاحية
• قفل التطبيق بالبصمة أو الوجه أو قفل الشاشة

القراءة
• عارض سريع مع بحث وفهرس وإشارات مرجعية وصور مصغّرة
• وضع القراءة وفلتر ليلي
• القراءة بصوت عالٍ بأصوات هاتفك
• قارن بين ملفي PDF واكتشف التغييرات

أدوات ذكية (اختيارية، تحتاج إلى إنترنت)
• ملخصات، ومهام ومواعيد، وإجابات من مستندك مع أرقام الصفحات
• ترجمة المستندات إلى الإنجليزية أو الفرنسية أو العربية أو الإسبانية أو الألمانية أو الإيطالية
• أدوات الدراسة: ملاحظات، بطاقات تعليمية، اختبارات
لا يُرسل النص إلا عند استخدامك لهذه الأدوات؛ تتم معالجته ولا يُحفظ.

مجاني وPro
PDF NOVA مجاني مع إعلانات. تستخدم بعض الأدوات أرصدة عمليات؛ شاهد فيديو قصيرًا للحصول على المزيد. يزيل PDF NOVA Pro الإعلانات والحدود ويضيف «اسأل PDF» وأدوات الدراسة، باشتراك أو بشراء لمرة واحدة.

متوفر بالعربية والإنجليزية والفرنسية والإسبانية والألمانية والإيطالية.

أسئلة أو أفكار: support@pdf-nova.com
سياسة الخصوصية: https://pdf-nova.com/privacy
<!-- /full:ar -->

### ملاحظات الإصدار
<!-- notes:ar -->
الإصدار الأول من PDF NOVA: عدّل ملفات PDF وامسحها ووقّعها وحوّلها ونظّمها.
<!-- /notes:ar -->
