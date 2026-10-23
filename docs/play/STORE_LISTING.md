# Google Play store listing — PDF NOVA (EN + FR)

Copy each block into Play Console → Grow users → Store presence → Main store listing (English = default language;
add French under "Manage translations"). Limits: title 30, short description 80, full description 4000 characters
(`python tool/play/check_listing.py` checks them).

Only claims the app keeps today: Unlock PDF (inactive), cloud drives and Vault Sync (not yet tried with real sign-ins on
the phone) are left out on purpose. Add them once they pass phone QA. If the lifetime product is never created,
change "or a one-time purchase" in both languages.

Other listing fields: category **Productivity**; contact e-mail `support@pdf-nova.com`; website `https://pdf-nova.com`;
privacy policy `https://pdf-nova.com/privacy`. App icon `assets/branding/icon_play.png`.

Graphics (git-ignored, in the main checkout `C:\claude\app-pdf-nova\dist\play\`): `feature_graphic_en|fr.png`
(1024×500) and `en|fr/01_home … 08_protect.png` (1080×1920, upload in this order), `preview_en|fr.png` = contact
sheets only, `raw/` = the phone screenshots they are built from. To redo them: `python tool/play/sample_docs.py <dir>`
(fictional contract / report / invoice PDFs, EN + FR) → push to the phone → capture each screen with
`adb exec-out screencap -p` into `raw/<lang>/<key>.png` → `python tool/play/make_graphics.py <dist/play>`.
Screens were taken on the Xiaomi with the QA build (shows the PRO badge, no ads).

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
