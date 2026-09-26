// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Paperly';

  @override
  String get tagline => 'Tout ce qu’il faut pour travailler avec vos documents.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navFiles => 'Fichiers';

  @override
  String get navTools => 'Outils';

  @override
  String get navSettings => 'Réglages';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonOpen => 'Ouvrir';

  @override
  String get commonShare => 'Partager';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonRename => 'Renommer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonApply => 'Appliquer';

  @override
  String get commonCopy => 'Copier';

  @override
  String get commonCopied => 'Copié dans le presse-papiers';

  @override
  String get commonSeeAll => 'Tout voir';

  @override
  String get commonManage => 'Gérer';

  @override
  String get commonSearch => 'Rechercher';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonUndo => 'Annuler l’action';

  @override
  String get commonRedo => 'Rétablir';

  @override
  String get commonSaveToDevice => 'Enregistrer sur l’appareil';

  @override
  String get commonSavedToDevice => 'Enregistré sur votre appareil';

  @override
  String get commonAllPages => 'Toutes les pages';

  @override
  String commonPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages', one: '1 page');
    return '$_temp0';
  }

  @override
  String commonPageOf(int page, int total) {
    return 'Page $page sur $total';
  }

  @override
  String get commonNotAvailable => 'Pas encore disponible';

  @override
  String get commonRequiresNetwork => 'Connexion Internet requise';

  @override
  String get commonOnDevice => 'Sur l’appareil';

  @override
  String get commonLearnMore => 'En savoir plus';

  @override
  String get commonYes => 'Oui';

  @override
  String get commonNo => 'Non';

  @override
  String get commonOptional => 'Facultatif';

  @override
  String get commonSelectDocument => 'Choisir un document';

  @override
  String get commonImportFromDevice => 'Importer depuis l’appareil';

  @override
  String get commonNoDocumentsYet => 'Aucun document dans votre bibliothèque pour l’instant';

  @override
  String commonFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count sélectionnés', one: '1 sélectionné');
    return '$_temp0';
  }

  @override
  String get profileTooltip => 'Votre Paperly';

  @override
  String get profileTitle => 'Votre Paperly';

  @override
  String get profilePlanFree => 'Offre gratuite';

  @override
  String get profilePlanPremium => 'Paperly Pro';

  @override
  String profileCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count opérations gratuites restantes', one: '1 opération gratuite restante', zero: 'Plus aucune opération gratuite');
    return '$_temp0';
  }

  @override
  String get profileNoAccount => 'Aucun compte nécessaire. Vos documents restent sur cet appareil, sauf si vous choisissez une fonction cloud.';

  @override
  String get homeSearchHint => 'Rechercher documents, outils, scans...';

  @override
  String get homeQuickActions => 'Actions rapides';

  @override
  String get homeOnDevice => 'Sur l’appareil';

  @override
  String get qaScan => 'Scanner';

  @override
  String get qaOpenPdf => 'Ouvrir un PDF';

  @override
  String get qaSign => 'Signer';

  @override
  String get qaEdit => 'Modifier';

  @override
  String get homeAskTitle => 'Interrogez votre PDF';

  @override
  String get homeAskBody => 'Résumez des fichiers complexes, retrouvez des clauses ou posez des questions sur n’importe quel document.';

  @override
  String get homeAskActions => 'Trouver les actions à faire';

  @override
  String get homeRecent => 'Documents récents';

  @override
  String get homePopularTools => 'Outils populaires';

  @override
  String get homeUtilitySuite => 'Boîte à outils';

  @override
  String get homeStorageTitle => 'Bibliothèque Paperly';

  @override
  String homeStorageUsed(String size) {
    return '$size utilisés sur cet appareil';
  }

  @override
  String get homeEmptyTitle => 'Votre espace de travail est prêt';

  @override
  String get homeEmptyBody => 'Ouvrez un PDF ou scannez votre premier document. Tout reste sur cet appareil.';

  @override
  String get filesTitle => 'Fichiers';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers', one: '1 fichier');
    return '$_temp0';
  }

  @override
  String get filesSearchHint => 'Rechercher fichiers, dossiers, étiquettes…';

  @override
  String filesDeviceStorage(String free) {
    return 'Stockage de l’appareil ($free libres)';
  }

  @override
  String get filesLocalOnly => 'Local uniquement';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterPdfs => 'PDF';

  @override
  String get filterScans => 'Scans';

  @override
  String get filterConverted => 'Convertis';

  @override
  String get filterSigned => 'Signés';

  @override
  String get filterFavorites => 'Favoris';

  @override
  String get filesQuickFolders => 'Dossiers rapides';

  @override
  String get filesNewFolder => 'Nouveau dossier';

  @override
  String get filesFolderName => 'Nom du dossier';

  @override
  String filesFolderFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers', one: '1 fichier', zero: 'Vide');
    return '$_temp0';
  }

  @override
  String get filesRecentDocuments => 'Documents récents';

  @override
  String get filesAddDocument => 'Ajouter un document';

  @override
  String get filesListView => 'Vue en liste';

  @override
  String get filesGridView => 'Vue en grille';

  @override
  String get filesSort => 'Trier';

  @override
  String get sortRecent => 'Ouverts récemment';

  @override
  String get sortOldest => 'Plus anciens';

  @override
  String get sortNameAz => 'Nom A–Z';

  @override
  String get sortNameZa => 'Nom Z–A';

  @override
  String get sortLargest => 'Plus volumineux';

  @override
  String get sortSmallest => 'Plus légers';

  @override
  String get filesEmptyTitle => 'Aucun fichier pour l’instant';

  @override
  String get filesEmptyBody => 'Importez un PDF depuis votre appareil ou scannez un document pour commencer.';

  @override
  String get filesNoResultsTitle => 'Aucun résultat';

  @override
  String filesNoResultsBody(String query) {
    return 'Rien ne correspond à « $query ». Essayez un autre nom, une autre étiquette ou catégorie.';
  }

  @override
  String get filesAllFolders => 'Tous les fichiers';

  @override
  String get filesDeleteFolder => 'Supprimer le dossier';

  @override
  String get filesDeleteFolderBody => 'Le dossier est supprimé. Les documents qu’il contient restent dans votre bibliothèque.';

  @override
  String get docActionOpen => 'Ouvrir';

  @override
  String get docActionRename => 'Renommer';

  @override
  String get docActionFavorite => 'Ajouter aux favoris';

  @override
  String get docActionUnfavorite => 'Retirer des favoris';

  @override
  String get docActionShare => 'Partager';

  @override
  String get docActionDuplicate => 'Dupliquer';

  @override
  String get docActionMove => 'Déplacer vers un dossier';

  @override
  String get docActionTags => 'Catégorie et étiquettes';

  @override
  String get docActionDetails => 'Détails';

  @override
  String get docActionDelete => 'Supprimer';

  @override
  String get docActionSaveToDevice => 'Enregistrer une copie sur l’appareil';

  @override
  String get docRenameTitle => 'Renommer le document';

  @override
  String get docRenameHint => 'Nom du document';

  @override
  String get docDeleteTitle => 'Supprimer ce document ?';

  @override
  String docDeleteBody(String name) {
    return '« $name » sera définitivement supprimé de Paperly. Les copies enregistrées ailleurs ne sont pas concernées.';
  }

  @override
  String get docMoveTitle => 'Déplacer vers un dossier';

  @override
  String get docMoveNone => 'Aucun dossier';

  @override
  String get docDuplicated => 'Copie créée';

  @override
  String get docDetailsTitle => 'Détails du document';

  @override
  String get docDetailsName => 'Nom';

  @override
  String get docDetailsSize => 'Taille';

  @override
  String get docDetailsPages => 'Pages';

  @override
  String get docDetailsType => 'Type';

  @override
  String get docDetailsCreated => 'Ajouté';

  @override
  String get docDetailsModified => 'Modifié';

  @override
  String get docDetailsOpened => 'Dernière ouverture';

  @override
  String get docDetailsSource => 'Origine';

  @override
  String get docDetailsCategory => 'Catégorie';

  @override
  String get docDetailsTags => 'Étiquettes';

  @override
  String get docDetailsLocation => 'Stocké dans';

  @override
  String get docDetailsLocationValue => 'Bibliothèque privée Paperly (cet appareil)';

  @override
  String get docTagsTitle => 'Catégorie et étiquettes';

  @override
  String get docTagsHint => 'Ajoutez des étiquettes, séparées par des virgules';

  @override
  String get docCategoryNone => 'Sans catégorie';

  @override
  String docCategorySuggested(String category) {
    return 'Suggestion : $category';
  }

  @override
  String get tagEncrypted => 'Chiffré';

  @override
  String get tagSigned => 'Signé';

  @override
  String get tagOcr => 'OCR prêt';

  @override
  String get tagScanned => 'Scanné';

  @override
  String get tagConverted => 'Converti';

  @override
  String get tagEdited => 'Modifié';

  @override
  String get categoryReceipts => 'Reçus';

  @override
  String get categoryInvoices => 'Factures';

  @override
  String get categoryContracts => 'Contrats';

  @override
  String get categoryIdDocuments => 'Pièces d’identité';

  @override
  String get categorySchool => 'École';

  @override
  String get categoryWork => 'Travail';

  @override
  String get categoryForms => 'Formulaires';

  @override
  String get categoryBooks => 'Livres';

  @override
  String get categoryOther => 'Autre';

  @override
  String get sourceImported => 'Importé';

  @override
  String get sourceScan => 'Scan';

  @override
  String get sourceConverted => 'Converti';

  @override
  String get sourceSigned => 'Signé';

  @override
  String get sourceEdited => 'Modifié';

  @override
  String get sourceMerged => 'Fusionné';

  @override
  String get sourceSplit => 'Divisé';

  @override
  String get sourceCompressed => 'Compressé';

  @override
  String get sourceOcr => 'OCR';

  @override
  String get sourceRedacted => 'Caviardé';

  @override
  String get sourceProtected => 'Protégé';

  @override
  String get toolsTitle => 'Tous les outils';

  @override
  String toolsSubtitle(int count) {
    return '$count outils de documents, hors ligne d’abord';
  }

  @override
  String get toolsProFree => 'PRO & GRATUIT';

  @override
  String get toolsSearchHint => 'Rechercher un outil (ex. compresser, signer, ocr)';

  @override
  String toolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count OUTILS', one: '1 OUTIL');
    return '$_temp0';
  }

  @override
  String get toolsNoResults => 'Aucun outil ne correspond à votre recherche';

  @override
  String get toolsRecent => 'Utilisés récemment';

  @override
  String get toolDisabledNeedsBackend => 'Nécessite le service cloud Paperly (non configuré)';

  @override
  String get toolDisabledNotReady => 'Bientôt disponible';

  @override
  String get catRead => 'Lire';

  @override
  String get catCreate => 'Créer et capturer';

  @override
  String get catEdit => 'Modifier et annoter';

  @override
  String get catSign => 'Signer et remplir';

  @override
  String get catOrganize => 'Organiser les pages';

  @override
  String get catOptimize => 'Optimiser et réparer';

  @override
  String get catConvert => 'Conversion de fichiers';

  @override
  String get catSecurity => 'Confidentialité et sécurité';

  @override
  String get catDesign => 'Mise en page';

  @override
  String get catSmart => 'IA et OCR';

  @override
  String get chipAll => 'Tous';

  @override
  String get chipCreate => 'Créer';

  @override
  String get chipEdit => 'Modifier';

  @override
  String get chipConvert => 'Convertir';

  @override
  String get chipOptimize => 'Optimiser';

  @override
  String get chipOrganize => 'Organiser';

  @override
  String get chipSecurity => 'Sécurité';

  @override
  String get chipSmart => 'Intelligent';

  @override
  String get toolReader => 'Lecteur PDF';

  @override
  String get toolReaderSub => 'Ouvrir et lire n’importe quel PDF';

  @override
  String get toolReadAloud => 'Lecture à voix haute';

  @override
  String get toolReadAloudSub => 'Écouter un PDF avec les voix de l’appareil';

  @override
  String get toolReadingMode => 'Mode lecture';

  @override
  String get toolReadingModeSub => 'Lecture épurée en plein écran, avec mode nuit';

  @override
  String get toolScan => 'Scanner en PDF';

  @override
  String get toolScanSub => 'Scanner des documents de plusieurs pages avec l’appareil photo';

  @override
  String get toolHighSpeedScan => 'Scan rapide';

  @override
  String get toolHighSpeedScanSub => 'Capture automatique d’une pile de pages, sans toucher';

  @override
  String get toolIdScan => 'Scan de pièce d’identité';

  @override
  String get toolIdScanSub => 'Recto et verso d’une carte d’identité sur une page';

  @override
  String get toolReceiptScan => 'Scan de reçu';

  @override
  String get toolReceiptScanSub => 'Capturer des reçus et extraire les totaux';

  @override
  String get toolBookScan => 'Scan de livre';

  @override
  String get toolBookScanSub => 'Scanner des livres ouverts et séparer les doubles pages';

  @override
  String get toolImageToPdf => 'Image en PDF';

  @override
  String get toolImageToPdfSub => 'Convertir JPG, PNG, WEBP en PDF';

  @override
  String get toolTextToPdf => 'Texte en PDF';

  @override
  String get toolTextToPdfSub => 'Saisir ou coller du texte dans un PDF propre';

  @override
  String get toolWebToPdf => 'Page web en PDF';

  @override
  String get toolWebToPdfSub => 'Enregistrer une page web publique en PDF';

  @override
  String get toolEditText => 'Modifier le PDF';

  @override
  String get toolEditTextSub => 'Modifier le texte, ajouter du texte et des images';

  @override
  String get toolAnnotate => 'Annoter le PDF';

  @override
  String get toolAnnotateSub => 'Surligner, dessiner, notes, formes et tampons';

  @override
  String get toolAddImage => 'Ajouter une image';

  @override
  String get toolAddImageSub => 'Placer et redimensionner des images sur les pages';

  @override
  String get toolWhiteout => 'Masquer en blanc';

  @override
  String get toolWhiteoutSub => 'Masquer visuellement (pas un caviardage sécurisé)';

  @override
  String get toolSign => 'Signer un PDF';

  @override
  String get toolSignSub => 'Dessiner, saisir ou importer votre signature';

  @override
  String get toolFillForms => 'Remplir des formulaires';

  @override
  String get toolFillFormsSub => 'Compléter des formulaires PDF interactifs';

  @override
  String get toolMerge => 'Fusionner des PDF';

  @override
  String get toolMergeSub => 'Combiner plusieurs PDF en un seul';

  @override
  String get toolSplit => 'Diviser un PDF';

  @override
  String get toolSplitSub => 'Séparer par pages ou par plages';

  @override
  String get toolOrganize => 'Organiser les pages';

  @override
  String get toolOrganizeSub => 'Réordonner, pivoter, dupliquer ou supprimer';

  @override
  String get toolExtractPages => 'Extraire des pages';

  @override
  String get toolExtractPagesSub => 'Exporter les pages choisies dans un nouveau PDF';

  @override
  String get toolCompress => 'Compresser un PDF';

  @override
  String get toolCompressSub => 'Réduire la taille d’un PDF pour l’e-mail et l’envoi';

  @override
  String get toolFlatten => 'Aplatir le PDF';

  @override
  String get toolFlattenSub => 'Intégrer annotations et formulaires aux pages';

  @override
  String get toolRepair => 'Réparer un PDF';

  @override
  String get toolRepairSub => 'Reconstruire la structure d’un fichier endommagé';

  @override
  String get toolPdfToJpg => 'PDF en JPG';

  @override
  String get toolPdfToJpgSub => 'Exporter les pages en images JPEG';

  @override
  String get toolPdfToPng => 'PDF en PNG';

  @override
  String get toolPdfToPngSub => 'Exporter les pages en images PNG sans perte';

  @override
  String get toolPdfToText => 'PDF en texte';

  @override
  String get toolPdfToTextSub => 'Exporter la couche texte en TXT';

  @override
  String get toolOfficeToPdf => 'Office en PDF';

  @override
  String get toolOfficeToPdfSub => 'Convertir des fichiers Word, Excel et PowerPoint en PDF';

  @override
  String get toolPdfToOffice => 'PDF en Office';

  @override
  String get toolPdfToOfficeSub => 'Convertir un PDF en Word, Excel ou PowerPoint modifiable';

  @override
  String get toolProtect => 'Protéger un PDF';

  @override
  String get toolProtectSub => 'Ajouter un chiffrement AES-256 par mot de passe';

  @override
  String get toolUnlock => 'Déverrouiller un PDF';

  @override
  String get toolUnlockSub => 'Retirer la protection avec le bon mot de passe';

  @override
  String get toolRedact => 'Caviarder un PDF';

  @override
  String get toolRedactSub => 'Noircir et supprimer définitivement le contenu sensible';

  @override
  String get toolMetadata => 'Supprimer les métadonnées';

  @override
  String get toolMetadataSub => 'Voir ou supprimer auteur, titre et autres propriétés';

  @override
  String get toolWatermark => 'Filigrane';

  @override
  String get toolWatermarkSub => 'Ajouter CONFIDENTIEL, BROUILLON ou votre texte';

  @override
  String get toolPageNumbers => 'Numéros de page';

  @override
  String get toolPageNumbersSub => 'Ajouter des numéros de page personnalisés, où vous voulez';

  @override
  String get toolHeaderFooter => 'En-tête et pied de page';

  @override
  String get toolHeaderFooterSub => 'Ajouter texte, logos, dates et numéros de page en en-tête ou en pied de page';

  @override
  String get toolStamp => 'Tampons';

  @override
  String get toolStampSub => 'Apposer des tampons d’approbation, de vérification, de brouillon ou personnalisés';

  @override
  String get toolOcr => 'Texte OCR';

  @override
  String get toolOcrSub => 'Extraire du texte modifiable des scans';

  @override
  String get toolSearchable => 'PDF interrogeable';

  @override
  String get toolSearchableSub => 'Rendre les pages scannées cherchables et copiables';

  @override
  String get toolTranslate => 'Traduire';

  @override
  String get toolTranslateSub => 'Traduire le texte d’un PDF dans une autre langue';

  @override
  String get toolAskPdf => 'Interroger le PDF';

  @override
  String get toolAskPdfSub => 'Posez des questions, réponses avec références de pages';

  @override
  String get toolSummarize => 'Résumer le PDF';

  @override
  String get toolSummarizeSub => 'Phrases clés, dates et montants avec leurs pages';

  @override
  String get toolCompare => 'Comparer des PDF';

  @override
  String get toolCompareSub => 'Comparer deux PDF et voir ce qui a changé';

  @override
  String get toolExtractTables => 'Extraire des tableaux';

  @override
  String get toolExtractTablesSub => 'Exporter les tableaux d’un PDF en CSV';

  @override
  String get toolStudy => 'Outils d’étude IA';

  @override
  String get toolStudySub => 'Notes, fiches, quiz et entraînement aux examens à partir d’un PDF';

  @override
  String get toolMultiAi => 'Interroger plusieurs PDF';

  @override
  String get toolMultiAiSub => 'Poser une question sur plusieurs PDF';

  @override
  String get toolReceiptExtract => 'Extraction de reçus';

  @override
  String get toolReceiptExtractSub => 'Commerçant, date, total et taxe en CSV';

  @override
  String get badgeHd => 'HD';

  @override
  String get badgeEsign => 'E-SIGNATURE';

  @override
  String get badgeOnDevice => 'Sur l’appareil';

  @override
  String get badgeAes => 'AES-256';

  @override
  String get badgeAi => 'Copilote IA';

  @override
  String get badgeCloud => 'Cloud';

  @override
  String get badgeNew => 'NOUVEAU';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSubtitle => 'Préférences, confidentialité et traitement sur l’appareil';

  @override
  String get settingsPlanFree => 'Gratuit';

  @override
  String get settingsPlanPro => 'Membre Pro';

  @override
  String get settingsStatDocs => 'Documents';

  @override
  String get settingsStatExports => 'Exports';

  @override
  String get settingsStatCloud => 'Envois cloud';

  @override
  String get settingsStatCloudValue => 'Désactivés';

  @override
  String get settingsStatCloudOn => 'Sur accord';

  @override
  String get settingsUpgrade => 'Passer à Pro';

  @override
  String get settingsManage => 'Gérer';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsTheme => 'Thème de l’interface';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsDocuments => 'Documents et conversion';

  @override
  String get settingsViewerMode => 'Mode d’affichage par défaut';

  @override
  String get viewerContinuous => 'Défilement continu';

  @override
  String get viewerHorizontal => 'Pages horizontales';

  @override
  String get viewerSingle => 'Page unique';

  @override
  String get settingsSaveLocation => 'Emplacement d’enregistrement';

  @override
  String get settingsScanQuality => 'Qualité de capture';

  @override
  String get scanQualityStandard => 'Standard (150 DPI)';

  @override
  String get scanQualityHigh => 'Haute (200 DPI)';

  @override
  String get scanQualityMax => 'Maximale (300 DPI)';

  @override
  String get settingsCompression => 'Compression PDF par défaut';

  @override
  String get compressionLight => 'Légère';

  @override
  String get compressionBalanced => 'Équilibrée';

  @override
  String get compressionMaximum => 'Maximale';

  @override
  String get settingsOcrLanguage => 'Langue OCR';

  @override
  String get ocrAuto => 'Automatique';

  @override
  String get langEnglish => 'Anglais';

  @override
  String get langFrench => 'Français';

  @override
  String get langArabic => 'Arabe';

  @override
  String get langSpanish => 'Espagnol';

  @override
  String get langGerman => 'Allemand';

  @override
  String get langItalian => 'Italien';

  @override
  String get settingsPrivacy => 'Confidentialité et sécurité';

  @override
  String get settingsLocalFirst => 'Local d’abord';

  @override
  String get settingsCloudProcessing => 'Traitement cloud';

  @override
  String get settingsCloudProcessingSub => 'Autoriser l’IA et la conversion cloud, avec confirmation à chaque fois';

  @override
  String get settingsCloudNote =>
      'Les documents sont traités sur cet appareil. Le contenu n’est envoyé au service Paperly que lorsque vous lancez une fonction IA ou de conversion cloud et que vous confirmez.';

  @override
  String get settingsAutoPurge => 'Purger les fichiers temporaires';

  @override
  String get settingsAutoPurgeSub => 'Supprime les fichiers temporaires de Paperly de plus de 24 heures au démarrage ou à la réouverture';

  @override
  String get settingsStorage => 'Espace occupé';

  @override
  String settingsStorageSub(String size) {
    return '$size de fichiers temporaires';
  }

  @override
  String get settingsClear => 'Vider';

  @override
  String settingsCleared(String size) {
    return '$size libérés';
  }

  @override
  String get settingsSmartCategories => 'Catégories intelligentes';

  @override
  String get settingsSmartCategoriesSub => 'Suggérer des catégories sur l’appareil à partir des noms et du texte';

  @override
  String get settingsAdPrivacy => 'Choix de confidentialité publicitaire';

  @override
  String get settingsAdPrivacySub => 'Revoir votre consentement publicitaire';

  @override
  String get settingsAi => 'Préférences du copilote IA';

  @override
  String get settingsAiEngine => 'Moteur IA';

  @override
  String get settingsAiEngineCloud => 'Cloud Paperly (demande avant tout envoi)';

  @override
  String get settingsAiEngineOff => 'Non configuré — recherche de passages sur l’appareil uniquement';

  @override
  String get settingsAiRetention => 'Conservation des données';

  @override
  String get settingsAiRetentionValue => 'Aucun entraînement sur vos fichiers';

  @override
  String get settingsAiConsentReset => 'Réinitialiser le consentement IA';

  @override
  String get settingsGeneral => 'Général et mentions légales';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue du système';

  @override
  String get settingsHelp => 'Aide et assistance';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get settingsTerms => 'Conditions d’utilisation';

  @override
  String get settingsAbout => 'À propos de Paperly';

  @override
  String get settingsReading => 'Lecture';

  @override
  String get settingsKeepAwake => 'Garder l’écran allumé pendant la lecture';

  @override
  String get settingsNightReading => 'Filtre de lecture nocturne';

  @override
  String get settingsNightReadingSub => 'Assombrit les pages à l’écran ; les fichiers ne sont jamais modifiés';

  @override
  String settingsVersion(String version) {
    return 'Paperly pour Android • v$version';
  }

  @override
  String get settingsFooter => 'Architecture locale d’abord • Vos documents restent sur votre appareil';

  @override
  String get settingsPremiumState => 'Publicités et Premium';

  @override
  String get settingsPremiumActive => 'Pro actif — sans publicité, opérations illimitées';

  @override
  String get settingsDebugPremium => 'Développeur : simuler Pro';

  @override
  String get aboutTitle => 'À propos de Paperly';

  @override
  String get aboutBody => 'Paperly est un espace de travail documentaire local pour lire, scanner, modifier, signer et convertir des PDF.';

  @override
  String get aboutLicenses => 'Licences open source';

  @override
  String get helpTitle => 'Aide et assistance';

  @override
  String get helpFaqOpen => 'Comment ouvrir un PDF depuis une autre application ?';

  @override
  String get helpFaqOpenA => 'Choisissez « Ouvrir avec » ou « Partager » dans n’importe quelle application et sélectionnez Paperly. Le fichier est copié dans votre bibliothèque privée Paperly.';

  @override
  String get helpFaqCredits => 'Que sont les opérations gratuites ?';

  @override
  String get helpFaqCreditsA =>
      'Lire, rechercher et ajouter des signets est toujours gratuit. Créer un nouveau document (scan, fusion, compression…) utilise une opération gratuite. Vous en avez 3 au départ ; regardez une courte publicité pour en débloquer 2 de plus, ou passez à Pro pour un usage illimité.';

  @override
  String get helpFaqPrivacy => 'Mes documents sont-ils envoyés en ligne ?';

  @override
  String get helpFaqPrivacyA => 'Non. Tout fonctionne sur votre appareil. Seules l’IA et la conversion cloud envoient du contenu, et uniquement après votre confirmation.';

  @override
  String get helpFaqRedact => 'Le caviardage est-il définitif ?';

  @override
  String get helpFaqRedactA => 'Oui. Les pages caviardées sont reconstruites en images sans les zones marquées, puis Paperly vérifie que le texte ne peut plus être extrait.';

  @override
  String get helpContact => 'Contacter l’assistance';

  @override
  String get splashLoading => 'Préparation de votre espace de travail';

  @override
  String get onbSkip => 'Passer';

  @override
  String get onbGetStarted => 'Commencer';

  @override
  String get onbPrivacyTitle => 'Vos documents restent à vous';

  @override
  String get onbPrivacyBody => 'Paperly fonctionne sur votre appareil. Rien n’est envoyé sauf si vous choisissez une fonction cloud, et on vous demandera d’abord.';

  @override
  String get onbScanTitle => 'Scannez tout, instantanément';

  @override
  String get onbScanBody => 'Détection automatique des bords, correction de perspective, nettoyage et export de PDF nets de plusieurs pages.';

  @override
  String get onbAiTitle => 'Interrogez vos documents';

  @override
  String get onbAiBody => 'Trouvez des réponses avec les numéros de page, résumez de longs fichiers et étudiez plus efficacement.';

  @override
  String get errFileNotFound => 'Le fichier est introuvable. Il a peut-être été déplacé ou supprimé.';

  @override
  String get errPermissionDenied => 'Paperly n’a pas l’autorisation de faire cela.';

  @override
  String get errUnsupportedFile => 'Ce type de fichier n’est pas pris en charge.';

  @override
  String get errCorruptPdf => 'Ce PDF semble endommagé et n’a pas pu être ouvert.';

  @override
  String get errEncryptedPdf => 'Ce PDF est protégé par un mot de passe.';

  @override
  String get errIncorrectPassword => 'Mot de passe incorrect.';

  @override
  String get errOutOfStorage => 'Espace de stockage insuffisant sur cet appareil.';

  @override
  String get errFileTooLarge => 'Ce fichier est trop volumineux pour être traité sur cet appareil.';

  @override
  String get errProcessingFailed => 'Un problème est survenu pendant le traitement. Votre fichier d’origine n’a pas été modifié.';

  @override
  String get errConversionFailed => 'La conversion n’a pas abouti. Votre fichier d’origine n’a pas été modifié.';

  @override
  String get errOcrFailed => 'La reconnaissance du texte a échoué pour ce document.';

  @override
  String get errCameraUnavailable => 'L’appareil photo n’est pas disponible pour le moment.';

  @override
  String get errAiUnavailable => 'L’IA est indisponible. Le service Paperly n’est pas configuré ou joignable.';

  @override
  String get errAdUnavailable => 'Publicité indisponible.';

  @override
  String get errNetworkUnavailable => 'Pas de connexion Internet.';

  @override
  String get errNotSmaller => 'Ce PDF est déjà bien optimisé — la compression ne le rendrait pas plus léger. Votre fichier a été conservé tel quel.';

  @override
  String get errCancelled => 'Annulé.';

  @override
  String get errInsufficientCredits => 'Vous n’avez plus d’opérations gratuites.';

  @override
  String get errBillingUnavailable => 'Les abonnements ne sont pas disponibles sur cet appareil pour le moment.';

  @override
  String get errRedactionVerification => 'Le caviardage n’a pas pu être vérifié, rien n’a donc été enregistré.';

  @override
  String get errTitle => 'Un problème est survenu';

  @override
  String get permCameraTitle => 'Accès à l’appareil photo requis';

  @override
  String get permCameraBody => 'Paperly utilise l’appareil photo uniquement pour scanner des documents. Les photos restent sur cet appareil.';

  @override
  String get permOpenSettings => 'Ouvrir les réglages';

  @override
  String get permDeniedTitle => 'Autorisation refusée';

  @override
  String get pickerTitle => 'Choisir un document';

  @override
  String get pickerTitleMulti => 'Choisir des documents';

  @override
  String get pickerLibrary => 'Depuis votre bibliothèque';

  @override
  String pickerUseSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documents', one: '1 document');
    return 'Utiliser $_temp0';
  }

  @override
  String get processingTitle => 'Traitement…';

  @override
  String processingPage(int page, int total) {
    return 'Traitement de la page $page sur $total';
  }

  @override
  String get processingSaving => 'Enregistrement de votre document…';

  @override
  String get successTitle => 'Terminé !';

  @override
  String get successSavedToLibrary => 'Enregistré dans votre bibliothèque Paperly';

  @override
  String successFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers créés', one: '1 fichier créé');
    return '$_temp0';
  }

  @override
  String get viewerGoToPage => 'Aller à la page';

  @override
  String get viewerGo => 'Aller';

  @override
  String get viewerPages => 'Pages';

  @override
  String get viewerBookmarks => 'Signets';

  @override
  String get viewerOutline => 'Sommaire';

  @override
  String get viewerNoBookmarks => 'Aucun signet pour l’instant';

  @override
  String get viewerNoBookmarksBody => 'Touchez l’icône de signet pendant la lecture pour enregistrer une page.';

  @override
  String get viewerNoOutline => 'Ce document n’a pas de sommaire';

  @override
  String get viewerExitReading => 'Quitter le mode lecture';

  @override
  String get viewerLockOrientation => 'Verrouiller l’orientation';

  @override
  String get viewerMoreTools => 'Plus d’outils';

  @override
  String get viewerPrint => 'Imprimer';

  @override
  String get viewerOpenLink => 'Ouvrir le lien externe ?';

  @override
  String get viewerReadingProgress => 'Progression de lecture';

  @override
  String get viewerAddBookmark => 'Ajouter un signet';

  @override
  String get viewerRemoveBookmark => 'Retirer le signet';

  @override
  String get viewerMore => 'Plus d’options';

  @override
  String get viewerSearchHint => 'Rechercher dans le document';

  @override
  String get viewerNoMatches => 'Aucun résultat';

  @override
  String get viewerPrevMatch => 'Résultat précédent';

  @override
  String get viewerNextMatch => 'Résultat suivant';

  @override
  String get viewerAnnotate => 'Annoter';

  @override
  String get viewerAskAi => 'Demander à l’IA';

  @override
  String get passwordTitle => 'Mot de passe requis';

  @override
  String get passwordBody => 'Ce PDF est protégé. Saisissez son mot de passe pour l’ouvrir. Paperly ne le conserve jamais.';

  @override
  String get passwordHint => 'Mot de passe';

  @override
  String get passwordShow => 'Afficher le mot de passe';

  @override
  String get passwordHide => 'Masquer le mot de passe';

  @override
  String get premiumAccess => 'ACCÈS PAPERLY PRO';

  @override
  String get premiumHeadline => 'Faites plus avec vos documents.';

  @override
  String get premiumSub => 'Opérations illimitées, sans publicité, avec accès au copilote IA.';

  @override
  String get premiumBenefitNoAds => 'Aucune publicité, jamais';

  @override
  String get premiumBenefitNoAdsBody => 'Ni déblocage par publicité ni interstitiel — juste votre travail.';

  @override
  String get premiumBenefitUnlimited => 'Opérations illimitées';

  @override
  String get premiumBenefitUnlimitedBody => 'Scannez, fusionnez, compressez, signez, convertissez et exportez autant que vous voulez.';

  @override
  String get premiumBenefitAi => 'Copilote IA';

  @override
  String get premiumBenefitAiBody => 'Résumés, questions-réponses avec numéros de page, outils d’étude et questions sur plusieurs PDF (usage raisonnable).';

  @override
  String get premiumBenefitOcr => 'OCR et PDF interrogeables';

  @override
  String get premiumBenefitOcrBody => 'Transformez vos scans en documents interrogeables et sélectionnables, sur l’appareil.';

  @override
  String get premiumBenefitSign => 'Signatures illimitées';

  @override
  String get premiumBenefitSignBody => 'Signez, paraphez et datez autant de documents que nécessaire.';

  @override
  String get premiumYearly => 'Annuel';

  @override
  String get premiumMonthly => 'Mensuel';

  @override
  String premiumPerYear(String price) {
    return '$price / an';
  }

  @override
  String premiumPerMonth(String price) {
    return '$price / mois';
  }

  @override
  String premiumSave(int percent) {
    return 'ÉCONOMISEZ $percent %';
  }

  @override
  String get premiumCancelAnytime => 'Résiliable à tout moment dans Google Play.';

  @override
  String get premiumSubscribe => 'S’abonner';

  @override
  String get premiumProcessing => 'Traitement…';

  @override
  String get premiumContinueFree => 'Continuer avec la version gratuite';

  @override
  String get premiumRestore => 'Restaurer les achats';

  @override
  String get premiumUnavailable => 'Les abonnements ne sont pas encore disponibles sur cette version ou cet appareil. Paperly reste entièrement utilisable gratuitement.';

  @override
  String get premiumWelcome => 'Bienvenue dans Paperly Pro';

  @override
  String get premiumWelcomeBody => 'Plus de publicités et vos opérations sont illimitées.';

  @override
  String get premiumFailed => 'L’achat n’a pas abouti. Vous n’avez pas été débité.';

  @override
  String get premiumCancelled => 'Achat annulé.';

  @override
  String get premiumNothingToRestore => 'Aucun achat précédent n’a été trouvé pour ce compte Google.';

  @override
  String get rewardTitle => 'Vous avez utilisé vos opérations gratuites';

  @override
  String rewardBody(int count) {
    return 'Regardez une courte publicité pour débloquer $count opérations supplémentaires. Lire, rechercher et ajouter des signets reste gratuit.';
  }

  @override
  String rewardWatch(int count) {
    return 'Regarder la pub • débloquer $count';
  }

  @override
  String get rewardViewPremium => 'Voir Premium';

  @override
  String get rewardFootnote => 'Paperly financé par la publicité • votre document reste ouvert et inchangé';

  @override
  String get rewardLoading => 'Chargement de la publicité…';

  @override
  String get rewardLoadingBody => 'La publicité est fournie par Google. Sa durée et son bouton de fermeture dépendent de la publicité.';

  @override
  String rewardGranted(int count) {
    return '+$count opérations débloquées';
  }

  @override
  String get rewardGrantedBody => 'Merci de soutenir Paperly. Votre export va maintenant continuer.';

  @override
  String get rewardDismissed => 'Publicité fermée trop tôt';

  @override
  String get rewardDismissedBody => 'La publicité a été fermée avant la fin, aucune opération n’a donc été débloquée.';

  @override
  String get rewardUnavailableBody =>
      'Aucune publicité n’a pu être chargée pour le moment. Votre document et vos modifications sont conservés — réessayez, ou passez à Pro pour des opérations illimitées.';

  @override
  String creditHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utilise 1 opération gratuite • $count restantes',
      one: 'Utilise 1 opération gratuite • 1 restante',
      zero: 'Plus d’opérations gratuites — regardez une pub pour en débloquer',
    );
    return '$_temp0';
  }

  @override
  String get outputName => 'Nom du fichier de sortie';

  @override
  String get originalsUntouched => 'Vos fichiers d’origine ne sont jamais modifiés — Paperly crée un nouveau document.';

  @override
  String get reorderHandle => 'Glisser pour réordonner';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get selectNone => 'Effacer';

  @override
  String get pagesLabel => 'Pages';

  @override
  String mergeAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Fusionner $count fichiers', one: 'Ajoutez encore un fichier', zero: 'Fusionner des PDF');
    return '$_temp0';
  }

  @override
  String get mergeSuccess => 'PDF fusionnés';

  @override
  String get mergeFiles => 'Fichiers';

  @override
  String get mergeOrder => 'Ordre de fusion';

  @override
  String get mergeDragHint => 'Glisser pour réordonner';

  @override
  String get mergeEmpty => 'Ajoutez au moins deux PDF';

  @override
  String get mergeEmptyBody => 'Choisissez des documents dans votre bibliothèque ou importez-les depuis votre appareil.';

  @override
  String get mergeRemove => 'Retirer de la fusion';

  @override
  String get mergeAddFiles => 'Ajouter des fichiers';

  @override
  String get splitRanges => 'Plages de pages';

  @override
  String get splitEveryN => 'Toutes les N pages';

  @override
  String get splitEveryPage => 'Chaque page';

  @override
  String get splitSelected => 'Pages choisies';

  @override
  String get splitRangesLabel => 'Plages';

  @override
  String get splitRangesHelp => 'Chaque plage devient un PDF distinct';

  @override
  String get splitEveryLabel => 'Pages par fichier';

  @override
  String get splitEveryInvalid => 'Saisissez un nombre supérieur ou égal à 1';

  @override
  String get splitSelectPages => 'Sélectionnez au moins une page';

  @override
  String get splitTapPages => 'Touchez les pages pour les sélectionner';

  @override
  String splitPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers seront créés', one: '1 fichier sera créé');
    return '$_temp0';
  }

  @override
  String splitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Créer $count PDF', one: 'Créer 1 PDF');
    return '$_temp0';
  }

  @override
  String get rangeSyntax => 'Utilisez des numéros et des plages comme 1-3, 5, 8-12';

  @override
  String rangeOutOfBounds(int count) {
    return 'Les pages doivent être comprises entre 1 et $count';
  }

  @override
  String get rangeReversed => 'Une plage va du plus petit au plus grand (ex. 3-7)';

  @override
  String get organizeHint => 'Touchez pour sélectionner • appui long puis glisser pour réordonner';

  @override
  String get organizeSave => 'Enregistrer le PDF organisé';

  @override
  String organizeExtract(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Extraire $count pages', one: 'Extraire 1 page', zero: 'Sélectionnez des pages à extraire');
    return '$_temp0';
  }

  @override
  String get organizeExtractOnly => 'Exporter uniquement les pages sélectionnées';

  @override
  String get organizeKeepOne => 'Un PDF doit contenir au moins une page.';

  @override
  String get organizeRotateLeft => 'Pivoter à gauche';

  @override
  String get organizeRotateRight => 'Pivoter à droite';

  @override
  String get organizeDuplicate => 'Dupliquer';

  @override
  String imgCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images', one: '1 image', zero: 'Aucune image');
    return '$_temp0';
  }

  @override
  String get imgCreate => 'Créer le PDF';

  @override
  String get imgEmpty => 'Ajoutez des images';

  @override
  String get imgEmptyBody => 'Les images JPG, PNG et WEBP deviennent chacune une page.';

  @override
  String get imgAdd => 'Ajouter des images';

  @override
  String get imgReorderHint => 'Appui long puis glisser pour réordonner';

  @override
  String get imgPaper => 'Format du papier';

  @override
  String get imgFitImage => 'Adapter à l’image';

  @override
  String get imgOrientation => 'Orientation';

  @override
  String get imgAuto => 'Auto';

  @override
  String get imgPortrait => 'Portrait';

  @override
  String get imgLandscape => 'Paysage';

  @override
  String get imgMargin => 'Marge';

  @override
  String get imgNone => 'Aucune';

  @override
  String get imgSmall => 'Petite';

  @override
  String get imgMedium => 'Moyenne';

  @override
  String get imgLarge => 'Grande';

  @override
  String get imgFit => 'Ajustement de l’image';

  @override
  String get imgFitContain => 'Ajuster';

  @override
  String get imgFitCover => 'Remplir la page';

  @override
  String get imgFitStretch => 'Étirer';

  @override
  String get imgQuality => 'Qualité';

  @override
  String get imgQualityHigh => 'Haute';

  @override
  String get imgQualityBalanced => 'Équilibrée';

  @override
  String get imgQualitySmall => 'Fichier plus léger';

  @override
  String get p2iExport => 'Exporter les images';

  @override
  String p2iExportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exporter $count images', one: 'Exporter 1 image');
    return '$_temp0';
  }

  @override
  String get p2iFormat => 'Format';

  @override
  String get p2iPages => 'Pages';

  @override
  String p2iCurrent(int page) {
    return 'Page actuelle ($page)';
  }

  @override
  String get p2iResolution => 'Résolution';

  @override
  String get p2iScreen => 'Écran';

  @override
  String get p2iStandard => 'Standard';

  @override
  String get p2iPrint => 'Impression';

  @override
  String get compressAbout => 'Comment fonctionne la compression';

  @override
  String get compressAboutBody =>
      'Légère réorganise le fichier sans perte : le texte reste sélectionnable. Recommandée et Maximale redessinent chaque page en image optimisée — bien plus léger, mais le texte n’est plus sélectionnable ni interrogeable. Vous voyez toujours la taille finale réelle, et si un fichier ne peut pas être allégé, il reste intact.';

  @override
  String get compressAction => 'Compresser le PDF';

  @override
  String get compressSuccess => 'PDF compressé';

  @override
  String compressOriginal(String size) {
    return 'Original : $size';
  }

  @override
  String get compressMode => 'Choisir le mode de compression';

  @override
  String get compressLight => 'Légère';

  @override
  String get compressRecommended => 'Recommandée';

  @override
  String get compressMaximum => 'Maximale';

  @override
  String get compressLightBody => 'Réorganisation sans perte. Idéal pour l’impression et les documents dans lesquels vous devez encore chercher ou copier.';

  @override
  String get compressBalancedBody => 'Le meilleur équilibre pour les e-mails et les envois, sans dégradation visible à l’écran.';

  @override
  String get compressMaximumBody => 'Réduction agressive pour les limites d’envoi strictes et les connexions lentes.';

  @override
  String get compressKeepsText => 'Conserve le texte';

  @override
  String get compressRasterTag => 'Pages en images';

  @override
  String get compressLightDetail => 'Compression maximale des flux • structure reconstruite';

  @override
  String get compressBalancedDetail => 'Pages en images 150 DPI • qualité JPEG 70';

  @override
  String get compressMaximumDetail => 'Pages en images 100 DPI • qualité JPEG 50';

  @override
  String get compressRasterWarning =>
      'Le texte ne sera plus sélectionnable ni interrogeable, et les liens, signets, formulaires et la protection par mot de passe ne seront pas conservés. Votre fichier d’origine est gardé.';

  @override
  String get compressAdvanced => 'Règles de compression avancées';

  @override
  String get compressStripMetadata => 'Supprimer les métadonnées';

  @override
  String get compressStripMetadataBody => 'Retire l’auteur, le créateur et le producteur';

  @override
  String compressSavedPct(int pct) {
    return '$pct % économisés';
  }

  @override
  String compressFreed(String size, String pct) {
    return '$size libérés ($pct % de réduction)';
  }

  @override
  String get compressNewDoc => 'Nouveau document';

  @override
  String get compressReclaimed => 'Espace récupéré';

  @override
  String get protectAction => 'Protéger le PDF';

  @override
  String get protectInfo => 'Chiffre une nouvelle copie en AES-256. Toute personne qui l’ouvre aura besoin du mot de passe.';

  @override
  String get protectPassword => 'Mot de passe';

  @override
  String get protectMinLength => 'Au moins 6 caractères';

  @override
  String get protectConfirm => 'Confirmer le mot de passe';

  @override
  String get protectMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get protectWeak => 'Faible';

  @override
  String get protectFair => 'Moyen';

  @override
  String get protectStrong => 'Fort';

  @override
  String get protectAllowPrint => 'Autoriser l’impression';

  @override
  String get protectAllowCopy => 'Autoriser la copie du texte';

  @override
  String get protectNoRecovery => 'Paperly ne conserve jamais ce mot de passe et ne peut pas le récupérer. Gardez-le en lieu sûr.';

  @override
  String get unlockAction => 'Retirer le mot de passe';

  @override
  String get unlockInfo => 'Vous avez saisi le bon mot de passe. Paperly enregistrera une copie non protégée ; l’original protégé est conservé.';

  @override
  String get unlockNotProtected => 'Ce PDF n’est pas protégé par mot de passe';

  @override
  String get unlockNotProtectedBody => 'Il n’y a rien à déverrouiller.';

  @override
  String get metaAction => 'Supprimer les métadonnées';

  @override
  String get metaBefore => 'Propriétés actuelles';

  @override
  String get metaAfter => 'Propriétés après nettoyage';

  @override
  String get metaNone => 'Aucune propriété identifiante trouvée.';

  @override
  String get metaInfo =>
      'Retire le titre, l’auteur, le sujet, les mots-clés, le créateur, le producteur et la date de modification d’une nouvelle copie. Certains lecteurs exigent une date de création, elle peut donc rester.';

  @override
  String get metaTitle => 'Titre';

  @override
  String get metaAuthor => 'Auteur';

  @override
  String get metaSubject => 'Sujet';

  @override
  String get metaKeywords => 'Mots-clés';

  @override
  String get metaCreator => 'Créateur';

  @override
  String get metaProducer => 'Producteur';

  @override
  String get metaCreated => 'Créé';

  @override
  String get metaModified => 'Modifié';

  @override
  String get designApply => 'Appliquer et enregistrer une copie';

  @override
  String get designPageWord => 'Page';

  @override
  String get designPreset => 'Modèle';

  @override
  String get designCustomText => 'Texte personnalisé';

  @override
  String get designAddDate => 'Ajouter la date du jour';

  @override
  String get designColor => 'Couleur';

  @override
  String get designPosition => 'Position';

  @override
  String get designOpacity => 'Opacité';

  @override
  String get designAngle => 'Angle';

  @override
  String get designFontSize => 'Taille';

  @override
  String get designFormat => 'Format';

  @override
  String get designStartPage => 'Commencer à la page';

  @override
  String get designStartNumber => 'Premier numéro';

  @override
  String get designHeader => 'En-tête';

  @override
  String get designFooter => 'Pied de page';

  @override
  String get designTokenPage => '+ Numéro de page';

  @override
  String get designTokenTotal => '+ Nombre de pages';

  @override
  String get designTokenDate => '+ Date';

  @override
  String get designTokenFile => '+ Nom du fichier';

  @override
  String get designAlignment => 'Alignement';

  @override
  String get alignLeft => 'Gauche';

  @override
  String get alignCenter => 'Centre';

  @override
  String get alignRight => 'Droite';

  @override
  String get posTopLeft => 'En haut à gauche';

  @override
  String get posTopCenter => 'En haut au centre';

  @override
  String get posTopRight => 'En haut à droite';

  @override
  String get posCenter => 'Centre';

  @override
  String get posBottomLeft => 'En bas à gauche';

  @override
  String get posBottomCenter => 'En bas au centre';

  @override
  String get posBottomRight => 'En bas à droite';

  @override
  String get flattenAction => 'Aplatir et enregistrer une copie';

  @override
  String get flattenInfo => 'Intègre champs de formulaire, annotations et signatures à la page pour qu’ils s’affichent partout de la même façon et ne puissent plus être modifiés.';

  @override
  String get flattenWarning =>
      'L’aplatissement réduit les possibilités de modification : les champs ne peuvent plus être remplis et les annotations ne sont plus modifiables. Paperly enregistre une nouvelle copie et conserve l’original.';

  @override
  String get repairAction => 'Réparer et enregistrer une copie';

  @override
  String get repairInfo =>
      'Paperly relit le fichier avec un moteur PDF tolérant et écrit une nouvelle structure propre. Cela corrige de nombreux fichiers endommagés (tables de références cassées, enregistrements tronqués). Un fichier qui ne peut pas du tout être ouvert ne peut pas être réparé sur l’appareil.';

  @override
  String get pdfToTextAction => 'Exporter le texte';

  @override
  String get pdfToTextInfo => 'Exporte le texte du document dans un fichier .txt, page par page. Les pages scannées sont lues par OCR sur votre téléphone.';

  @override
  String get textToPdfHint => 'Saisissez ou collez votre texte…';

  @override
  String get textToPdfPaste => 'Coller';

  @override
  String get alignJustify => 'Justifier';

  @override
  String get errAlreadySearchable => 'Ce document contient déjà du texte sélectionnable sur les pages choisies — l’OCR n’est pas nécessaire.';

  @override
  String get errNoTextFound => 'Aucun texte trouvé. Essayez une autre langue ou scannez à nouveau la page avec un meilleur éclairage.';

  @override
  String get scanModeDocument => 'Document';

  @override
  String get scanModeBatch => 'Lot / Multipage';

  @override
  String get scanModeReceipt => 'Reçu';

  @override
  String get scanModeId => 'Carte d’identité';

  @override
  String get scanModeBook => 'Livre';

  @override
  String get scanModeBusinessCard => 'Carte de visite';

  @override
  String get scanModeWhiteboard => 'Tableau blanc';

  @override
  String get scanFlashAuto => 'AUTO';

  @override
  String get scanFlashOn => 'ACTIVÉ';

  @override
  String get scanFlashOff => 'DÉSACTIVÉ';

  @override
  String get scanAutoScan => 'Scan auto';

  @override
  String get scanGrid => 'Grille';

  @override
  String get scanCapture => 'Capturer la page';

  @override
  String get scanImportGallery => 'Importer depuis la galerie';

  @override
  String get scanImportInstead => 'Importer des photos à la place';

  @override
  String scanReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Vérifier ($count)', one: 'Vérifier (1)');
    return '$_temp0';
  }

  @override
  String get scanLookingForEdges => 'Visez un document';

  @override
  String get scanAlign => 'Ne bougez plus…';

  @override
  String scanDocumentDetected(int page) {
    return 'Document détecté (page $page)';
  }

  @override
  String scanHoldSteadyAuto(int page) {
    return 'Ne bougez plus • capture de la page $page';
  }

  @override
  String get scanIdFront => 'Placez le RECTO de la carte dans le cadre';

  @override
  String get scanIdBack => 'Retournez la carte : placez le VERSO dans le cadre';

  @override
  String get scanIdFrontLabel => 'Recto';

  @override
  String get scanIdBackLabel => 'Verso';

  @override
  String get scanDiscardTitle => 'Abandonner ce scan ?';

  @override
  String scanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages capturées seront supprimées.', one: '1 page capturée sera supprimée.');
    return '$_temp0';
  }

  @override
  String get scanDiscard => 'Abandonner';

  @override
  String get scanReviewTitle => 'Vérifier le scan';

  @override
  String get scanNoPages => 'Aucune page pour l’instant';

  @override
  String get scanRetake => 'Reprendre';

  @override
  String get scanSmartFilters => 'Filtres intelligents';

  @override
  String get scanAdjust => 'Ajuster';

  @override
  String get scanBrightness => 'Luminosité';

  @override
  String get scanContrast => 'Contraste';

  @override
  String get scanSharpen => 'Netteté du texte';

  @override
  String get scanReset => 'Réinitialiser';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterEnhanced => 'Amélioré';

  @override
  String get filterBw => 'Doc N&B';

  @override
  String get filterGrayscale => 'Niveaux de gris';

  @override
  String get filterColor => 'Couleur magique';

  @override
  String get scanFilterAppliedAll => 'Filtre appliqué à toutes les pages';

  @override
  String get scanCrop => 'Recadrer';

  @override
  String get scanRotate => 'Pivoter';

  @override
  String get scanCleanUp => 'Nettoyer';

  @override
  String get scanAddPage => 'Ajouter une page';

  @override
  String get scanExportPdf => 'Exporter en PDF';

  @override
  String get scanDeletePageTitle => 'Supprimer cette page ?';

  @override
  String get scanDeletePageBody => 'La photo capturée sera retirée de ce scan.';

  @override
  String get scanAutoRectified => 'Redressé automatiquement';

  @override
  String get scanPinchHint => 'Pincez ou touchez deux fois pour inspecter';

  @override
  String scanCorner(int n) {
    return 'Coin $n';
  }

  @override
  String get scanFullPage => 'Page entière';

  @override
  String get scanDetectEdges => 'Détecter les bords';

  @override
  String get scanNoEdges => 'Aucun bord de page trouvé — ajustez les coins manuellement.';

  @override
  String get scanExportTitle => 'Enregistrer le scan';

  @override
  String get scanIdLayout => 'Mise en page';

  @override
  String get scanIdOnePage => 'Les deux faces sur une page';

  @override
  String get scanIdTwoPages => 'Deux pages';

  @override
  String get scanIdPrivacy => 'Les scans d’identité restent sur cet appareil. Paperly n’envoie ni ne lit jamais les données d’identité qu’ils contiennent.';

  @override
  String get scanMakeSearchable => 'Rendre interrogeable (OCR)';

  @override
  String get scanMakeSearchableBody => 'Ajoute du texte invisible et sélectionnable pour rechercher et copier.';

  @override
  String get scanOcrNotForIdCompose => 'Non disponible pour la mise en page combinée de la carte.';

  @override
  String get scanOnDeviceNote => 'Le traitement et la reconnaissance du texte s’effectuent sur cet appareil.';

  @override
  String get scanExtractReceipt => 'Extraire commerçant, date, total et taxe';

  @override
  String get ocrRecognizing => 'Reconnaissance du texte…';

  @override
  String get ocrAddingLayer => 'Ajout de la couche de texte interrogeable…';

  @override
  String get ocrCreateSearchable => 'Créer un PDF interrogeable';

  @override
  String get ocrExtractText => 'Extraire le texte';

  @override
  String get ocrModeText => 'Extraire le texte';

  @override
  String get ocrModeSearchable => 'PDF interrogeable';

  @override
  String get ocrTextInfo => 'Reconnaît le texte de chaque page et l’enregistre dans un fichier .txt à copier, partager ou rechercher.';

  @override
  String get ocrSearchableInfo =>
      'Conserve chaque page à l’identique et ajoute une couche de texte invisible : le PDF devient interrogeable et sélectionnable. Paperly vérifie le résultat avant l’enregistrement.';

  @override
  String get ocrOnDevice =>
      'Fonctionne sur cet appareil — rien n\'est envoyé. L\'anglais, le français, l\'espagnol, l\'allemand et l\'italien sont lus par le module d\'écriture latine de Google ML Kit ; l\'arabe par Tesseract.';

  @override
  String get ocrVerified => 'Recherche et sélection vérifiées';

  @override
  String ocrSummary(int recognized, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(recognized, locale: localeName, other: '$recognized pages reconnues', one: '1 page reconnue');
    return '$_temp0 • $skipped contenaient déjà du texte';
  }

  @override
  String get ocrResult => 'Texte reconnu';

  @override
  String get receiptExportCsv => 'Exporter en CSV';

  @override
  String get receiptReading => 'Lecture du reçu…';

  @override
  String get receiptReview => 'Vérifiez les champs extraits et corrigez ce qui ne va pas. Ce sont des suggestions, pas des données vérifiées.';

  @override
  String get receiptNothingFound => 'Paperly n’a trouvé aucun champ de reçu. Vous pouvez les saisir et exporter quand même.';

  @override
  String get receiptVendor => 'Commerçant';

  @override
  String get receiptDate => 'Date';

  @override
  String get receiptTotal => 'Total';

  @override
  String get receiptTax => 'Taxe';

  @override
  String get receiptCurrency => 'Devise';

  @override
  String get receiptInvoiceNo => 'N° de facture';

  @override
  String get annHighlight => 'Surligner';

  @override
  String get annUnderline => 'Souligner';

  @override
  String get annStrike => 'Barrer';

  @override
  String get annPen => 'Stylo';

  @override
  String get annMarker => 'Marqueur';

  @override
  String get annNote => 'Note';

  @override
  String get annTextBox => 'Zone de texte';

  @override
  String get annRect => 'Rectangle';

  @override
  String get annCircle => 'Ellipse';

  @override
  String get annLine => 'Ligne';

  @override
  String get annArrow => 'Flèche';

  @override
  String get annStamp => 'Tampon';

  @override
  String get annWidth => 'Épaisseur';

  @override
  String get annHintMarkup => 'Faites glisser sur le texte pour le marquer. Sur les pages scannées, la zone parcourue est marquée.';

  @override
  String get annHintDraw => 'Dessinez avec votre doigt.';

  @override
  String get annHintTap => 'Touchez la page à l’endroit voulu.';

  @override
  String get annHintWhiteout => 'Faites glisser pour couvrir une zone de blanc.';

  @override
  String get annHintShape => 'Faites glisser sur la page pour dessiner.';

  @override
  String get editTabEditText => 'Modifier le texte';

  @override
  String get editTabAddText => 'Ajouter du texte';

  @override
  String get editTabImage => 'Image';

  @override
  String get editTabErase => 'Effacer';

  @override
  String get editTabShape => 'Forme';

  @override
  String get editTabSelect => 'Déplacer';

  @override
  String get editAddTextTitle => 'Ajouter du texte';

  @override
  String get editTextHint => 'Saisissez votre texte';

  @override
  String get editNoteTitle => 'Note adhésive';

  @override
  String get editNoteHint => 'Écrire un commentaire';

  @override
  String get editExistingTitle => 'Modifier le texte';

  @override
  String get editExistingBody => 'Les modifications remplacent ce texte dans le PDF. Les caractères absents de la police d’origine sont tracés en Inter.';

  @override
  String get editDeleteText => 'Supprimer ce texte';

  @override
  String get editExistingHint => 'Touchez un texte encadré pour le modifier, ou faites-le glisser pour le déplacer.';

  @override
  String get editLoadingText => 'Recherche du texte modifiable…';

  @override
  String get editNoTextObjects => 'Aucun texte modifiable sur cette page (c’est peut-être un scan). Utilisez plutôt Ajouter du texte.';

  @override
  String get editWhiteoutWarning => 'Le masquage en blanc ne fait que couvrir le contenu visuellement. Pour le supprimer définitivement, utilisez Caviarder.';

  @override
  String get editSave => 'Enregistrer comme nouveau PDF';

  @override
  String get editSelectionHint => 'Glissez pour déplacer. Poignées : taille et rotation.';

  @override
  String get editTypography => 'Typographie';

  @override
  String get editEditText => 'Modifier';

  @override
  String get editBold => 'Gras';

  @override
  String get editItalic => 'Italique';

  @override
  String get editSmaller => 'Plus petit';

  @override
  String get editLarger => 'Plus grand';

  @override
  String get editPrevPage => 'Page précédente';

  @override
  String get editNextPage => 'Page suivante';

  @override
  String get formsSave => 'Enregistrer le PDF rempli';

  @override
  String get formsFlatten => 'Aplatir après remplissage';

  @override
  String get formsFlattenBody => 'Les champs font partie de la page et ne peuvent plus être modifiés.';

  @override
  String get formsNoneTitle => 'Aucun champ à remplir';

  @override
  String get formsNoneBody => 'Ce PDF n’a pas de champs de formulaire. Vous pouvez tout de même y écrire avec Ajouter du texte.';

  @override
  String get formsOther => 'Autres champs';

  @override
  String get formsReadOnly => 'Champ en lecture seule';

  @override
  String formsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count champs à remplir', one: '1 champ à remplir');
    return '$_temp0';
  }

  @override
  String commonPageN(int n) {
    return 'Page $n';
  }

  @override
  String get redactInfo => 'Les zones marquées sont supprimées définitivement. Les pages marquées sont reconstruites en images, leur texte n’est donc plus sélectionnable.';

  @override
  String get redactSearchHint => 'Texte à caviarder (nom, numéro…)';

  @override
  String get redactMarkAll => 'Marquer toutes les occurrences';

  @override
  String get redactClearAll => 'Effacer toutes les marques';

  @override
  String get redactHint => 'Faites glisser sur la page pour ajouter un rectangle. Touchez-le pour le déplacer, le redimensionner ou le supprimer.';

  @override
  String get redactProcessing => 'Caviardage des pages…';

  @override
  String get redactVerifying => 'Vérification du caviardage…';

  @override
  String redactApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Appliquer $count caviardages', one: 'Appliquer 1 caviardage', zero: 'Appliquer le caviardage');
    return '$_temp0';
  }

  @override
  String redactMatches(int count, String term) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occurrences de « $term » marquées', one: '1 occurrence de « $term » marquée');
    return '$_temp0';
  }

  @override
  String redactNoMatches(String term) {
    return 'Aucun texte sélectionnable ne correspond à « $term ». Les pages scannées nécessitent d’abord l’OCR, ou marquez la zone à la main.';
  }

  @override
  String get signApply => 'Appliquer et enregistrer';

  @override
  String get signType => 'Saisir';

  @override
  String get signClear => 'Effacer';

  @override
  String get signUse => 'Placer sur la page';

  @override
  String get signTypeHint => 'Saisissez votre nom';

  @override
  String get signPadLabel => 'Zone de signature. Dessinez votre signature avec un doigt.';

  @override
  String get signInkColor => 'Couleur de l’encre';

  @override
  String get signKindSignature => 'Signature';

  @override
  String get signKindInitials => 'Paraphe';

  @override
  String get signFieldDate => 'Date';

  @override
  String get signFieldText => 'Texte';

  @override
  String get signFieldCheck => 'Coche';

  @override
  String get signDeleteSaved => 'Supprimer la signature enregistrée ?';

  @override
  String get signDeleteSavedBody => 'Elle est supprimée de cet appareil. Les documents déjà signés ne changent pas.';

  @override
  String get signAddNew => 'Nouvelle';

  @override
  String get signAddNewBody => 'Dessin, saisie ou photo';

  @override
  String get signNotDigital => 'Signature sous forme d’image — pas une signature numérique à certificat.';

  @override
  String get editDiscardTitle => 'Abandonner vos modifications ?';

  @override
  String get editDiscardBody => 'Vos modifications n’ont pas été enregistrées. Le PDF d’origine n’est jamais modifié.';

  @override
  String get readPlay => 'Lecture';

  @override
  String get readPause => 'Pause';

  @override
  String get readPrevSentence => 'Phrase précédente';

  @override
  String get readNextSentence => 'Phrase suivante';

  @override
  String get readNoText => 'Cette page n’a pas de couche texte (c’est peut-être un scan). Lancez l’OCR pour la rendre lisible.';

  @override
  String readNoVoice(String lang) {
    return 'Aucune voix « $lang » n’est installée. Ajoutez-en une dans Réglages Android → Synthèse vocale.';
  }

  @override
  String readSentenceOf(int n, int total) {
    return 'Phrase $n sur $total';
  }

  @override
  String get compareOriginal => 'Original';

  @override
  String get compareRevised => 'Révisé';

  @override
  String get compareChoose => 'Choisir un PDF';

  @override
  String get compareRun => 'Comparer';

  @override
  String get comparePagesChanged => 'Pages modifiées';

  @override
  String get compareWordsAdded => 'Mots ajoutés';

  @override
  String get compareWordsRemoved => 'Mots supprimés';

  @override
  String get compareIdentical => 'Aucune différence de texte';

  @override
  String get compareIdenticalBody => 'Le texte de chaque page est identique. Les images et la mise en page ne sont pas comparées.';

  @override
  String get compareNoTextTitle => 'Rien à comparer';

  @override
  String get compareNoTextBody => 'Au moins un des PDF n’a pas de couche texte (c’est peut-être un scan). Lancez d’abord l’OCR.';

  @override
  String get compareOnlyOriginal => 'Uniquement dans l’original';

  @override
  String get compareOnlyRevised => 'Uniquement dans la révision';

  @override
  String compareChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count modifications', one: '1 modification');
    return '$_temp0';
  }

  @override
  String get compareSemantics => 'Différences : le texte ajouté est surligné en vert, le texte supprimé est barré en rouge.';

  @override
  String tablesScanning(int n, int total) {
    return 'Recherche de tableaux… page $n sur $total';
  }

  @override
  String tablesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exporter $count tableaux en CSV', one: 'Exporter 1 tableau en CSV', zero: 'Exporter en CSV');
    return '$_temp0';
  }

  @override
  String tablesTableLabel(int page, int rows, int cols) {
    return 'Page $page · $rows lignes × $cols colonnes';
  }

  @override
  String tablesMoreRows(int count) {
    return '+$count lignes de plus dans le CSV';
  }

  @override
  String get tablesHint => 'Les tableaux sont détectés d’après l’alignement du texte. Vérifiez l’aperçu ; touchez un tableau pour l’inclure ou l’exclure.';

  @override
  String get tablesNoneTitle => 'Aucun tableau trouvé';

  @override
  String get tablesNoneBody => 'Aucune ligne ni colonne alignée n’a été détectée dans le texte de ce PDF.';

  @override
  String get tablesNoTextTitle => 'Aucun texte à analyser';

  @override
  String get tablesNoTextBody => 'Ce PDF n’a pas de couche texte (c’est peut-être un scan). Lancez d’abord l’OCR, puis réessayez.';

  @override
  String get aiTitle => 'Interrogez votre PDF';

  @override
  String get aiSubtitle => 'Rechercher, citer et résumer';

  @override
  String get aiName => 'Paperly Intelligence';

  @override
  String get aiIndexed => 'Texte indexé';

  @override
  String get aiNoTextLayer => 'Pas de couche texte';

  @override
  String aiIndexing(int n, int total) {
    return 'Lecture des pages… $n sur $total';
  }

  @override
  String get aiModeLocal => 'Recherche privée sur l’appareil';

  @override
  String get aiModeLocalBody => 'Rien ne quitte votre téléphone. Les réponses sont des passages cités du document avec leurs numéros de page — pas du texte généré par IA.';

  @override
  String get aiModeLocalBodyCanEnable => 'Rien ne quitte votre téléphone. Les réponses sont des passages cités avec leurs numéros de page. Activez Paperly AI pour des réponses rédigées.';

  @override
  String get aiModeCloud => 'Paperly AI est activé';

  @override
  String get aiModeCloudBody =>
      'Seuls les passages utiles à votre question sont envoyés au serveur de Paperly pour rédiger une réponse sourcée. Ils ne sont ni conservés ni utilisés pour l’entraînement. Désactivable à tout moment dans les Réglages.';

  @override
  String get aiEnableCloud => 'Activer Paperly AI';

  @override
  String get aiConsentTitle => 'Envoyer des passages à Paperly AI ?';

  @override
  String get aiConsentBody =>
      'Pour rédiger une réponse, Paperly envoie les parties de votre document liées à votre question (pas le fichier entier) au serveur de Paperly, qui utilise un modèle d’IA pour répondre. Rien n’est conservé une fois la réponse renvoyée, et rien n’est utilisé pour l’entraînement ou la publicité. Vous pouvez désactiver cela dans les Réglages.';

  @override
  String get aiConsentAllow => 'Autoriser';

  @override
  String get aiConsentNotNow => 'Pas maintenant';

  @override
  String get aiInsights => 'Analyses du document';

  @override
  String get aiSummarize => 'Résumer';

  @override
  String get aiKeyRisks => 'Risques clés';

  @override
  String get aiStudyCards => 'Fiches d’étude';

  @override
  String get aiTranslate => 'Traduire';

  @override
  String get aiKeySentences => 'Phrases clés';

  @override
  String get aiFindDates => 'Trouver les dates';

  @override
  String get aiFindAmounts => 'Trouver les montants';

  @override
  String get aiFindNone => 'Rien trouvé.';

  @override
  String get aiPromptSummary => 'Résume ce document en quelques paragraphes courts.';

  @override
  String get aiPromptRisks => 'Quels sont les principaux risques, obligations et échéances de ce document ?';

  @override
  String get aiPromptStudy => 'Crée des fiches d’étude (question et réponse) à partir de ce document.';

  @override
  String get aiPromptTranslate => 'Traduis le contenu essentiel de ce document.';

  @override
  String get aiInputHint => 'Posez n’importe quelle question sur ce document';

  @override
  String get aiInputHintLocal => 'Rechercher dans ce document (ex. retard de paiement)';

  @override
  String get aiSend => 'Envoyer';

  @override
  String get aiTagLocal => 'Sur l’appareil';

  @override
  String get aiTagCloud => 'Paperly AI';

  @override
  String get aiPassagesIntro => 'Passages les plus pertinents :';

  @override
  String get aiNoMatches => 'Aucun passage ne contient ces mots. Essayez d’autres termes.';

  @override
  String get aiNoTextTitle => 'Aucun texte à rechercher';

  @override
  String get aiNoTextBody => 'Aucun texte n’a pu être lu dans ce PDF, même avec l’OCR. Essayez l’OCR avec une autre langue.';

  @override
  String get aiGeneratedNote => 'Généré par IA à partir des pages citées. Vérifiez les détails importants dans le document.';

  @override
  String get aiListen => 'Écouter';

  @override
  String aiOpenPage(String label) {
    return 'Ouvrir $label';
  }

  @override
  String get webConvert => 'Enregistrer la page en PDF';

  @override
  String get webDownloading => 'Téléchargement et rendu de la page…';

  @override
  String get webInvalidUrl => 'Saisissez une adresse web, comme example.com/page';

  @override
  String get webPrivacy => 'Votre téléphone télécharge la page directement. Les serveurs de Paperly ne sont pas utilisés.';

  @override
  String get webLimits => 'Les pages qui nécessitent une connexion ou construisent leur contenu par script peuvent être incomplètes. Vérifiez le résultat avant de le partager.';

  @override
  String get convertRun => 'Convertir';

  @override
  String get convertUploading => 'Envoi et conversion…';

  @override
  String get convertChooseOffice => 'Choisir un fichier Word, Excel ou PowerPoint';

  @override
  String get convertConsentTitle => 'Envoyer ce fichier pour conversion ?';

  @override
  String get convertConsentBody =>
      'La conversion Office s’effectue sur le serveur de Paperly. Le fichier est envoyé via une connexion chiffrée, converti, renvoyé puis supprimé immédiatement du serveur. Il n’est jamais utilisé à d’autres fins.';

  @override
  String get convertPrivacy => 'La conversion a lieu sur le serveur de Paperly après votre accord d’envoi. Tout le reste de Paperly reste sur votre téléphone.';

  @override
  String get toolCropPages => 'Rogner les pages';

  @override
  String get toolCropPagesSub => 'Rogner les marges d’une ou de toutes les pages';

  @override
  String get cropApply => 'Rogner et enregistrer une copie';

  @override
  String get cropAllPages => 'Toutes les pages';

  @override
  String get cropThisPage => 'Cette page';

  @override
  String get cropInfo => 'Faites glisser le cadre ou ses coins. Le rognage masque ce qui est hors du cadre ; ce contenu reste dans le fichier.';

  @override
  String get cropReset => 'Page entière';

  @override
  String get settingsAiFeatures => 'Fonctions IA';

  @override
  String get settingsCloudAi => 'IA cloud';

  @override
  String get settingsNotConfigured => 'Non configurée';

  @override
  String get settingsConfigured => 'Connectée';

  @override
  String get settingsLocalSearch => 'Recherche locale';

  @override
  String get settingsAvailable => 'Disponible';

  @override
  String get settingsAiExplain =>
      'La recherche locale trouve les passages, dates, montants et tâches de vos documents sur cet appareil. L’IA cloud ajoute des résumés rédigés, des réponses, la traduction et les outils d’étude.';

  @override
  String get settingsCloudAiInfo =>
      'L’IA cloud n’envoie au serveur Paperly que les parties du document nécessaires à votre demande, et seulement avec votre accord. Aucun serveur Paperly n’est configuré dans cette version : les fonctions cloud s’affichent comme indisponibles. Tout ce qui fonctionne sur l’appareil reste disponible.';

  @override
  String get topUpgrade => 'PREMIUM';

  @override
  String get topUpgradeSemantics => 'Passer à Paperly Premium';

  @override
  String get shapeRoundRect => 'Arrondi';

  @override
  String get shapeTriangle => 'Triangle';

  @override
  String get shapeCheck => 'Coche';

  @override
  String get shapeCross => 'Croix';

  @override
  String get editStroke => 'Contour';

  @override
  String get editFill => 'Remplissage';

  @override
  String get editNoFill => 'Sans remplissage';

  @override
  String get editBringForward => 'Avancer';

  @override
  String get editSendBackward => 'Reculer';

  @override
  String get filterAuto => 'Auto';

  @override
  String get filterDocument => 'Document';

  @override
  String get scanCapturing => 'Capture…';

  @override
  String get scanNextSteps => 'Étapes suivantes (facultatif)';

  @override
  String get scanContactTitle => 'Coordonnées';

  @override
  String get scanCopyContact => 'Copier le contact';

  @override
  String get scanContactCopied => 'Contact copié. Collez-le dans votre application Contacts.';

  @override
  String get scanNoContactFields => 'Aucune coordonnée reconnue sur cette carte.';

  @override
  String get errCloudNotConfigured => 'Cette fonction nécessite l\'IA cloud, qui n\'est pas encore configurée dans cette version de Paperly.';

  @override
  String get toolTasks => 'Tâches et échéances';

  @override
  String get toolTasksSub => 'Lister tâches, échéances et responsables';

  @override
  String aiDocType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'invoice': 'Facture',
      'receipt': 'Reçu',
      'contract': 'Contrat',
      'cv': 'CV',
      'letter': 'Lettre',
      'report': 'Rapport',
      'bankStatement': 'Relevé bancaire',
      'specification': 'Cahier des charges',
      'meetingNotes': 'Compte rendu de réunion',
      'academic': 'Article scientifique',
      'legal': 'Document juridique',
      'other': 'Document',
    });
    return '$_temp0';
  }

  @override
  String aiField(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Titre',
      'docDate': 'Date',
      'author': 'Auteur',
      'pages': 'Pages',
      'invoiceNumber': 'N° de facture',
      'issueDate': 'Date d\'émission',
      'dueDate': 'Échéance',
      'seller': 'Vendeur',
      'buyer': 'Facturé à',
      'subtotal': 'Sous-total',
      'tax': 'Taxe',
      'total': 'Total',
      'currency': 'Devise',
      'paymentTerms': 'Conditions de paiement',
      'merchant': 'Commerçant',
      'paymentMethod': 'Moyen de paiement',
      'parties': 'Parties',
      'effectiveDate': 'Date d\'effet',
      'term': 'Durée',
      'termination': 'Résiliation',
      'governingLaw': 'Droit applicable',
      'payment': 'Paiement',
      'name': 'Nom',
      'email': 'E-mail',
      'phone': 'Téléphone',
      'role': 'Poste',
      'skills': 'Compétences',
      'education': 'Formation',
      'experience': 'Expérience',
      'sender': 'Expéditeur',
      'recipient': 'Destinataire',
      'subject': 'Objet',
      'accountHolder': 'Titulaire',
      'accountNumber': 'Compte',
      'period': 'Période',
      'openingBalance': 'Solde initial',
      'closingBalance': 'Solde final',
      'attendees': 'Participants',
      'decisions': 'Décisions',
      'abstract': 'Résumé',
      'keywords': 'Mots-clés',
      'court': 'Juridiction',
      'caseNumber': 'N° d\'affaire',
      'other': 'Champ',
    });
    return '$_temp0';
  }

  @override
  String get aiNotSpecified => 'Non précisé';

  @override
  String get aiOverview => 'Vue d\'ensemble';

  @override
  String get aiKeyFacts => 'Informations clés';

  @override
  String get aiKeyPoints => 'Points clés';

  @override
  String get aiFactFound => 'Trouvé dans le document';

  @override
  String get aiTasksNone => 'Aucune tâche ni échéance explicite n\'a été trouvée dans ce document.';

  @override
  String aiTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tâches trouvées', one: '1 tâche trouvée');
    return '$_temp0';
  }

  @override
  String get aiTaskResponsible => 'Responsable';

  @override
  String get aiTaskDeadline => 'Échéance';

  @override
  String get aiTaskAmount => 'Montant';

  @override
  String get aiTaskSource => 'Source';

  @override
  String get aiSummaryLocalNote => 'Lu sur votre appareil : faits et phrases trouvés dans le document, avec leurs pages. Activez Paperly AI pour un résumé rédigé.';

  @override
  String get aiSummaryLocalNoCloud => 'Lu sur votre appareil : faits et phrases trouvés dans le document, avec leurs pages. Un résumé rédigé nécessite l\'IA cloud, qui n\'est pas encore configurée.';

  @override
  String get aiInputHintMulti => 'Posez une question sur ces documents';

  @override
  String get settingsDevKey => 'Clé développeur (non sécurisée)';

  @override
  String get cloudConfigure => 'Configurer';

  @override
  String get cloudLearnMore => 'En savoir plus';

  @override
  String get translateNotConfigured => 'La traduction dans le cloud n\'est pas encore configurée.';

  @override
  String get translateScopeText => 'Texte';

  @override
  String get translateScopePage => 'Page';

  @override
  String get translateScopeDocument => 'Document entier';

  @override
  String get translateTo => 'Traduire en';

  @override
  String get translateAction => 'Traduire';

  @override
  String get translateHintText => 'Collez ou saisissez le texte à traduire';

  @override
  String get translateWorking => 'Traduction…';

  @override
  String get translateSaveAsPdf => 'Enregistrer en PDF';

  @override
  String get studyNotConfigured => 'Les outils d\'étude nécessitent l\'IA cloud, qui n\'est pas encore configurée.';

  @override
  String get studyNotes => 'Fiches de révision';

  @override
  String get studyFlashcards => 'Fiches';

  @override
  String get studyQuiz => 'Quiz';

  @override
  String get studyQa => 'Questions d’entraînement';

  @override
  String get studyGlossary => 'Glossaire';

  @override
  String get studyExplain => 'Expliquer simplement';

  @override
  String get studyScopePage => 'Cette page';

  @override
  String get studyScopeRange => 'Plage de pages';

  @override
  String studyPagesRange(int from, int to) {
    return 'Pages $from–$to';
  }

  @override
  String get studyGenerate => 'Générer';

  @override
  String get studyFlip => 'Touchez pour voir la réponse';

  @override
  String get studyFlipBack => 'Touchez pour voir la question';

  @override
  String get studyCorrect => 'Correct';

  @override
  String studyIncorrect(String answer) {
    return 'Pas tout à fait. La réponse est : $answer';
  }

  @override
  String studyScore(int score, int total) {
    return '$score sur $total correctes';
  }

  @override
  String get convertOnDevice => 'Sur l\'appareil';

  @override
  String get convertCloudHigh => 'Paperly Cloud · haute fidélité';

  @override
  String get convertNeedsCloud => 'Cette conversion nécessite Paperly Cloud.';

  @override
  String get convertFidelityBasic =>
      'Converti sur votre téléphone : texte, titres, listes, tableaux et images sont conservés. Les polices et positions exactes peuvent différer (mise en page simple).';

  @override
  String get convertFidelityTables => 'Converti sur votre téléphone : les tableaux du PDF deviennent des feuilles, avec les montants en nombres. Le texte hors tableaux n\'est pas inclus.';

  @override
  String get convertFidelityHigh => 'Haute fidélité avec Paperly Cloud (Adobe PDF Services) : le fichier est envoyé, converti puis supprimé.';

  @override
  String get convertUnsupported => 'Ce type de fichier ne peut pas être converti.';

  @override
  String get convertConverting => 'Conversion…';

  @override
  String get scanDetectingPage => 'Détection de la page…';

  @override
  String get scanProcessing => 'Redressement et amélioration…';

  @override
  String get scanProcessFailed => 'Impossible de traiter cette page. Ajustez les coins et réessayez.';

  @override
  String get scanHoldCompare => 'Maintenez pour voir la photo d’origine';

  @override
  String get proTitle => 'Paperly Pro';

  @override
  String get proSubtitle => 'Débloquez l’espace documentaire complet.';

  @override
  String get proBenefitNoAds => 'Aucune publicité';

  @override
  String get proBenefitOperations => 'Opérations PDF illimitées';

  @override
  String get proBenefitSigning => 'Signatures illimitées';

  @override
  String get proBenefitOcr => 'OCR et PDF avec recherche';

  @override
  String get proBenefitAi => 'Toutes les fonctions IA';

  @override
  String get proBenefitTools => 'Outils de conversion et d’édition';

  @override
  String get proPlanLifetime => 'À vie';

  @override
  String get proBestValue => 'MEILLEURE OFFRE';

  @override
  String get proLaunchOffer => 'OFFRE DE LANCEMENT';

  @override
  String proOneTime(String price) {
    return '$price en une fois';
  }

  @override
  String proPerMonthEquivalent(String price) {
    return '≈ $price / mois';
  }

  @override
  String get proGet => 'Obtenir Paperly Pro';

  @override
  String get proStoreSoon => 'Les achats ouvriront dès que Paperly sera sur Google Play. Tout le reste fonctionne gratuitement.';

  @override
  String get proUsdNote => 'Prix en dollars US ; Google Play affiche le prix dans votre devise avant le paiement.';

  @override
  String get proRenewal => 'Les formules mensuelle et annuelle se renouvellent automatiquement jusqu’à leur résiliation dans Google Play. La formule À vie est un paiement unique.';

  @override
  String get proCompareTitle => 'Gratuit ou Pro';

  @override
  String get proColFree => 'Gratuit';

  @override
  String get proColPro => 'Pro';

  @override
  String get proRowBasics => 'Ouvrir, lire, rechercher, organiser';

  @override
  String get proRowAds => 'Publicités';

  @override
  String get proRowOperations => 'Opérations PDF';

  @override
  String get proRowRewarded => 'Pubs récompensées pour en débloquer plus';

  @override
  String get proRowSigning => 'Signature';

  @override
  String get proRowOcr => 'OCR et PDF avec recherche';

  @override
  String get proRowAi => 'Fonctions IA';

  @override
  String get proRowTools => 'Conversion et édition';

  @override
  String get proRowScanner => 'Scanner et outils avancés';

  @override
  String get proCellIncluded => 'Inclus';

  @override
  String get proCellShown => 'Affichées';

  @override
  String get proCellNone => 'Aucune';

  @override
  String get proCellLimited => 'Limité';

  @override
  String get proCellUnlimited => 'Illimité';

  @override
  String get proCellRequired => 'Nécessaires';

  @override
  String get proCellNever => 'Jamais';

  @override
  String proCellPerDay(int count) {
    return '$count par jour';
  }

  @override
  String get proActive => 'Vous êtes Pro';

  @override
  String get proManage => 'Gérer l’abonnement';

  @override
  String get aiQuotaTitle => 'Actions IA gratuites épuisées pour aujourd’hui';

  @override
  String aiQuotaBody(int count) {
    return 'La version gratuite inclut $count actions IA par jour (résumés, réponses, traduction, révision). Paperly Pro supprime la limite ; sinon, réessayez demain.';
  }

  @override
  String get aiQuotaSeePro => 'Voir Paperly Pro';

  @override
  String get toolInsertPages => 'Insérer des pages';

  @override
  String get toolInsertPagesSub => 'Pages blanches, autre PDF ou scan';

  @override
  String get toolRemoveBlank => 'Supprimer les pages blanches';

  @override
  String get toolRemoveBlankSub => 'Trouver et supprimer les pages vides';

  @override
  String get toolGrayscale => 'Niveaux de gris / N&B';

  @override
  String get toolGrayscaleSub => 'Copie en gris ou en noir et blanc';

  @override
  String get toolResizePages => 'Redimensionner les pages';

  @override
  String get toolResizePagesSub => 'Adapter au A4, Letter et plus';

  @override
  String get toolExtractImages => 'Extraire les images';

  @override
  String get toolExtractImagesSub => 'Enregistrer les images d\'un PDF';

  @override
  String get toolToc => 'Table des matières';

  @override
  String get toolTocSub => 'Ajouter, renommer ou réorganiser signets et chapitres';

  @override
  String get toolLetterhead => 'En-tête / arrière-plan';

  @override
  String get toolLetterheadSub => 'Ajouter un en-tête, une image ou un arrière-plan à vos pages';

  @override
  String get toolPdfA => 'Archive PDF/A';

  @override
  String get toolPdfASub => 'Enregistrer une copie PDF/A pour l’archivage';

  @override
  String get toolFindReplace => 'Rechercher et remplacer';

  @override
  String get toolFindReplaceSub => 'Trouver des mots et les remplacer dans tout le PDF';

  @override
  String get toolCreateForm => 'Créer un formulaire';

  @override
  String get toolCreateFormSub => 'Champs texte, cases à cocher et signatures';

  @override
  String get toolAddLinks => 'Ajouter un lien';

  @override
  String get toolAddLinksSub => 'Lier du texte ou des zones à des sites, e-mails ou pages';

  @override
  String get toolDuplexScan => 'Scan recto verso';

  @override
  String get toolDuplexScanSub => 'Scannez les rectos, puis les versos, dans l\'ordre';

  @override
  String get scanModeDuplex => 'Recto verso';

  @override
  String get duplexHint => 'Scannez d\'abord tous les rectos';

  @override
  String get duplexScanBacks => 'Rectos terminés ? Touchez ici, puis retournez la pile';

  @override
  String duplexBacks(int done, int total) {
    return 'Versos $done sur $total';
  }

  @override
  String get bookTwoPages => 'Deux pages par photo';

  @override
  String get scanRemoveBlank => 'Supprimer les pages blanches';

  @override
  String get scanRemoveBlankBody => 'Ignorer les faces vides, comme le verso d\'une feuille imprimée d\'un seul côté';

  @override
  String get scanAllBlank => 'Toutes les pages semblent blanches. Désactivez « Supprimer les pages blanches » pour les garder.';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get insertAction => 'Insérer les pages';

  @override
  String get insertScanAction => 'Ouvrir le scanner';

  @override
  String get insertPosition => 'Position';

  @override
  String get insertAtStart => 'Au début';

  @override
  String insertAfterPage(int page) {
    return 'Après la page $page';
  }

  @override
  String get insertWhat => 'Que faut-il insérer ?';

  @override
  String get insertBlank => 'Blanche';

  @override
  String get insertFromPdf => 'PDF';

  @override
  String get insertScan => 'Scan';

  @override
  String insertBlankCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages blanches', one: '1 page blanche');
    return '$_temp0';
  }

  @override
  String get insertChoosePdf => 'Choisir un PDF';

  @override
  String get insertWhichPages => 'Pages à insérer (vide = toutes)';

  @override
  String get insertScanInfo =>
      'Scannez les nouvelles pages avec l\'appareil photo. À l\'export, elles sont insérées dans ce PDF à la position choisie, dans une nouvelle copie ; l\'original reste inchangé.';

  @override
  String blankAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Supprimer $count pages', one: 'Supprimer 1 page', zero: 'Supprimer les pages');
    return '$_temp0';
  }

  @override
  String get blankScanning => 'Recherche des pages blanches…';

  @override
  String get blankNone => 'Aucune page blanche trouvée';

  @override
  String blankFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages blanches trouvées. Touchez une page pour la garder.',
      one: '1 page blanche trouvée. Touchez-la pour la garder.',
    );
    return '$_temp0';
  }

  @override
  String get recolorAction => 'Convertir';

  @override
  String get recolorGray => 'Niveaux de gris';

  @override
  String get recolorBw => 'Noir et blanc';

  @override
  String get recolorInfo => 'Les pages sont redessinées à 200 dpi en gris ou en noir et blanc pur, idéal pour l\'impression. Le texte reste consultable.';

  @override
  String get resizeAction => 'Redimensionner';

  @override
  String get resizeSize => 'Format de page';

  @override
  String get resizeMargin => 'Marge';

  @override
  String get marginNone => 'Aucune';

  @override
  String get marginSmall => 'Petite (1 cm)';

  @override
  String get marginLarge => 'Grande (2 cm)';

  @override
  String get resizeInfo => 'Le contenu de chaque page est mis à l\'échelle et centré dans le nouveau format, sans déformation.';

  @override
  String get extractImagesAction => 'Extraire les images';

  @override
  String get extractImagesInfo => 'Enregistre chaque image intégrée au PDF dans son propre fichier, en qualité d\'origine. Les doublons sont ignorés.';

  @override
  String get extractImagesNone => 'Ce PDF ne contient aucune image intégrée.';

  @override
  String get tocAction => 'Enregistrer la table';

  @override
  String get tocEmpty => 'Ce PDF n\'a pas encore de table des matières. Ajoutez des entrées ci-dessous.';

  @override
  String get tocTitle => 'Titre';

  @override
  String get tocPage => 'Page';

  @override
  String get tocOutdent => 'Diminuer le retrait';

  @override
  String get tocIndent => 'Augmenter le retrait';

  @override
  String get tocMoveUp => 'Monter';

  @override
  String get tocMoveDown => 'Descendre';

  @override
  String get tocAdd => 'Ajouter une entrée';

  @override
  String tocNewEntry(int number) {
    return 'Chapitre $number';
  }

  @override
  String get letterheadAction => 'Appliquer l\'en-tête';

  @override
  String get letterheadChoosePdf => 'PDF d\'en-tête';

  @override
  String get letterheadChooseImage => '…ou une image';

  @override
  String get letterheadFirstOnly => 'Première page seulement';

  @override
  String get letterheadInfo => 'Votre en-tête est placé derrière le contenu de chaque page, comme un papier pré-imprimé.';

  @override
  String get pdfaAction => 'Créer le PDF/A';

  @override
  String get pdfaInfo =>
      'Crée une copie d\'archive PDF/A-2b : chaque page est enregistrée comme une image avec du texte invisible et consultable. Les liens, formulaires et calques ne sont pas conservés.';

  @override
  String get replaceAction => 'Tout remplacer';

  @override
  String replaceDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occurrences remplacées', one: '1 occurrence remplacée', zero: 'Rien n\'a été remplacé');
    return '$_temp0';
  }

  @override
  String get findLabel => 'Rechercher';

  @override
  String get replaceLabel => 'Remplacer par';

  @override
  String get matchCase => 'Respecter la casse';

  @override
  String get findCountAction => 'Compter les occurrences';

  @override
  String get findNone => 'Aucune occurrence trouvée';

  @override
  String findCount(int count, int pages) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occurrences', one: '1 occurrence');
    String _temp1 = intl.Intl.pluralLogic(pages, locale: localeName, other: '$pages pages', one: '1 page');
    return '$_temp0 sur $_temp1';
  }

  @override
  String findSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count occurrences sont réparties sur plusieurs morceaux de texte et ne peuvent pas être remplacées.',
      one: '1 occurrence est répartie sur plusieurs morceaux de texte et ne peut pas être remplacée.',
    );
    return '$_temp0';
  }

  @override
  String formAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Créer le formulaire ($count champs)', one: 'Créer le formulaire (1 champ)', zero: 'Créer le formulaire');
    return '$_temp0';
  }

  @override
  String formFieldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count champs', one: '1 champ');
    return '$_temp0';
  }

  @override
  String get formFieldText => 'Texte';

  @override
  String get formFieldMultiline => 'Paragraphe';

  @override
  String get formFieldCheckbox => 'Case à cocher';

  @override
  String get formFieldSignature => 'Signature';

  @override
  String get formDrawHint => 'Faites glisser sur la page pour dessiner un champ. Touchez un champ pour le déplacer, le redimensionner ou le supprimer.';

  @override
  String get linkTargetTitle => 'Lien vers';

  @override
  String get linkWebsite => 'Site web';

  @override
  String get linkEmail => 'E-mail';

  @override
  String get linkPhone => 'Téléphone';

  @override
  String get linkPage => 'Page';

  @override
  String linkToPage(int page) {
    return 'Page $page';
  }

  @override
  String linksAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Ajouter $count liens', one: 'Ajouter 1 lien', zero: 'Ajouter des liens');
    return '$_temp0';
  }

  @override
  String get linkDrawHint =>
      'Appui long ou double-tap sur du texte pour le sélectionner, ou faites glisser sur une zone. Touchez un lien pour le déplacer, le redimensionner, le modifier ou le supprimer.';

  @override
  String get toolTypicalUse => 'Exemple d’utilisation';

  @override
  String get toolOpen => 'Ouvrir l’outil';

  @override
  String toolInfoFor(String tool) {
    return 'À propos de $tool';
  }

  @override
  String toolAbout(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Ouvre n’importe quel PDF avec zoom fluide, recherche, signets et vignettes, et se souvient de l’endroit où vous vous êtes arrêté.',
      'read_aloud': 'Lit le document à voix haute avec les voix du téléphone en surlignant chaque phrase. Choisissez la voix, la vitesse et la page de départ.',
      'reading_mode': 'Affiche les pages en plein écran sans barres d’outils, avec un mode nuit plus reposant pour les yeux.',
      'scan': 'Capture des documents papier avec l’appareil photo : Paperly détecte les bords, redresse la page, nettoie le fond et enregistre un PDF.',
      'duplex_scan': 'Scannez tous les rectos d’une pile, retournez-la et scannez les versos. Paperly remet chaque page dans l’ordre et peut ignorer les versos vides.',
      'high_speed_scan': 'Capture une page automatiquement dès qu’une nouvelle est tenue immobile sous l’appareil photo, pour scanner une pile sans toucher l’écran.',
      'id_scan': 'Scanne le recto et le verso d’une carte d’identité et les place en taille réelle sur une seule page.',
      'receipt_scan': 'Scanne les tickets longs et étroits et lit le magasin, la date, le total et la TVA pour vos notes de frais.',
      'book_scan': 'Scanne des livres ouverts, aplatit les pages courbées et peut séparer une double page en deux pages.',
      'image_to_pdf': 'Transforme des photos et images (JPG, PNG, WEBP) en un seul PDF avec l’ordre, le format et les marges de votre choix.',
      'text_to_pdf': 'Crée un PDF propre à partir d’un texte saisi ou collé.',
      'web_to_pdf': 'Enregistre une page web publique en PDF avec le moteur de navigateur du téléphone.',
      'edit_text': 'Modifiez le texte existant, ajoutez du texte et placez des images directement sur les pages. Les polices sont reproduites au plus près.',
      'annotate': 'Surlignez, soulignez, dessinez et ajoutez notes, formes et tampons. Les annotations restent modifiables dans les autres lecteurs PDF.',
      'add_image': 'Place une image, un logo ou une photo sur n’importe quelle page ; déplacez-la, redimensionnez-la et faites-la pivoter.',
      'whiteout': 'Recouvre du contenu de rectangles blancs pour le masquer visuellement. Le texte dessous reste trouvable ; utilisez Caviarder pour le supprimer réellement.',
      'find_replace': 'Trouve un mot ou une expression dans le PDF et remplace chaque occurrence en gardant l’aspect du texte autour.',
      'add_links': 'Transforme un texte sélectionné ou une zone de la page en lien vers un site web, une adresse e-mail, un numéro de téléphone ou une autre page. Les liens peuvent être déplacés, redimensionnés, modifiés ou supprimés avant l’enregistrement.',
      'sign': 'Dessinez, tapez ou importez votre signature, puis placez-la sur la page et ajustez sa taille, sa position et son angle. C’est une signature image, pas une signature numérique à certificat.',
      'fill_forms': 'Remplit les champs texte, cases à cocher et listes des formulaires PDF interactifs et enregistre le formulaire complété.',
      'create_form': 'Dessine des champs texte, cases à cocher et champs de signature remplissables sur n’importe quel PDF.',
      'merge': 'Combine plusieurs PDF en un seul fichier dans l’ordre de votre choix.',
      'split': 'Divise un PDF en fichiers séparés par plages de pages, page par page ou par nombre fixe de pages.',
      'organize': 'Réorganisez, faites pivoter, dupliquez et supprimez des pages à l’aide des vignettes.',
      'extract_pages': 'Copie les pages choisies dans un nouveau PDF sans modifier l’original.',
      'crop_pages': 'Rogne les marges d’une page ou de toutes les pages.',
      'insert_pages': 'Ajoute des pages blanches, des pages d’un autre PDF ou des pages scannées à n’importe quelle position.',
      'remove_blank': 'Trouve les pages vides ou presque vides et vous laisse les vérifier avant de les supprimer.',
      'resize_pages': 'Met toutes les pages au format A4, Letter, Legal, A5 ou A3 avec la marge de votre choix.',
      'toc': 'Crée et modifie les signets (table des matières) affichés dans le panneau latéral des lecteurs PDF.',
      'compress': 'Réduit la taille du PDF en optimisant les images et la structure, et affiche la taille réelle avant et après.',
      'flatten': 'Intègre annotations et champs de formulaire à la page pour qu’ils ne puissent plus être modifiés.',
      'repair': 'Reconstruit la structure interne d’un PDF qui ne s’ouvre pas ou s’affiche mal.',
      'grayscale': 'Crée une copie en niveaux de gris ou en noir et blanc pur du PDF, avec un texte toujours sélectionnable.',
      'pdf_to_jpg': 'Enregistre chaque page en image JPG à la résolution de votre choix.',
      'pdf_to_png': 'Enregistre chaque page en image PNG sans perte.',
      'pdf_to_text': 'Exporte tout le texte du PDF dans un fichier TXT.',
      'extract_images': 'Enregistre les images contenues dans un PDF en fichiers séparés, sans les doublons.',
      'pdfa': 'Crée une copie PDF/A pour l’archivage à long terme, dont l’apparence restera identique dans les années à venir.',
      'office_to_pdf': 'Convertit les fichiers Word, Excel et PowerPoint (DOCX, XLSX, PPTX) en PDF sur votre téléphone.',
      'pdf_to_office': 'Convertit un PDF en document Word, classeur Excel ou présentation PowerPoint modifiable. Vous voyez ce qui sera conservé avant la conversion.',
      'protect': 'Chiffre le PDF avec un mot de passe (AES-256) et peut bloquer l’impression ou la copie.',
      'unlock': 'Retire le mot de passe d’un PDF que vous avez le droit d’ouvrir, avec le bon mot de passe.',
      'redact': 'Marquez des zones ou recherchez des mots, ajustez les rectangles noirs, puis supprimez définitivement le contenu dessous pour qu’il soit irrécupérable.',
      'metadata': 'Affiche et supprime les propriétés cachées du document : auteur, titre, application d’origine et dates.',
      'watermark': 'Ajoute CONFIDENTIEL, BROUILLON, COPIE ou votre propre texte sur les pages, avec la couleur, l’angle et l’opacité de votre choix.',
      'page_numbers': 'Ajoute des numéros de page dans un coin ou au centre, avec le format, la taille et le numéro de départ de votre choix.',
      'header_footer':
          'Crée des en-têtes et pieds de page avec des zones gauche, centre et droite pour du texte, des logos, des dates, le nom du fichier et les numéros de page, avec un aperçu en direct.',
      'stamp': 'Place un tampon encadré comme APPROUVÉ, REFUSÉ, VÉRIFIÉ, BROUILLON ou votre propre texte, avec la date du jour si vous le souhaitez.',
      'letterhead': 'Place votre en-tête PDF ou une image derrière chaque page, ou seulement derrière la première.',
      'ocr': 'Reconnaît le texte des pages scannées et des photos sur votre téléphone pour que vous puissiez le copier et le modifier.',
      'searchable_pdf': 'Ajoute une couche de texte invisible aux pages scannées pour pouvoir chercher et copier le texte du PDF.',
      'ask_pdf': 'Posez des questions avec vos mots et obtenez des réponses fondées uniquement sur le document, avec les pages d’origine.',
      'summarize': 'Résume le document et liste les points clés, dates et montants, chacun relié à sa page.',
      'tasks': 'Liste les tâches, obligations et échéances d’un document, avec la personne responsable et la page d’origine.',
      'compare': 'Compare deux versions d’un PDF et montre le texte ajouté, supprimé et modifié.',
      'extract_tables': 'Détecte les tableaux des pages et les exporte en CSV pour les tableurs.',
      'receipt_extract': 'Lit le commerçant, la date, le total et la TVA des tickets et les exporte en CSV.',
      'translate': 'Traduit le texte du document dans une autre langue et l’enregistre dans un nouveau PDF.',
      'study': 'Crée du matériel de révision à partir d’un PDF : notes, fiches, quiz, questions d’entraînement et d’examen, glossaires, plans et plus, chacun relié à sa page.',
      'multi_ai': 'Posez une question sur plusieurs documents à la fois et obtenez une réponse qui cite le document et la page de chaque fait.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Ouvrir un contrat reçu par e-mail et y chercher « résiliation ».',
      'read_aloud': 'Écouter un rapport pendant le trajet.',
      'reading_mode': 'Lire un long chapitre au lit le soir.',
      'scan': 'Scanner un contrat signé et le renvoyer en PDF.',
      'duplex_scan': 'Numériser d’un coup une pile de lettres recto verso.',
      'high_speed_scan': 'Scanner un polycopié de 20 pages en une minute.',
      'id_scan': 'Envoyer une copie de votre carte d’identité à un propriétaire.',
      'receipt_scan': 'Garder les tickets d’un déplacement professionnel pour le remboursement.',
      'book_scan': 'Scanner un chapitre d’un livre de bibliothèque.',
      'image_to_pdf': 'Réunir les photos de vos devoirs en un seul PDF.',
      'text_to_pdf': 'Transformer une note rapide en PDF à partager.',
      'web_to_pdf': 'Garder un article en ligne pour le lire hors connexion.',
      'edit_text': 'Corriger une faute de frappe dans une facture PDF.',
      'annotate': 'Commenter un brouillon pour un collègue.',
      'add_image': 'Ajouter le logo de votre entreprise à un devis.',
      'whiteout': 'Masquer une note manuscrite avant d’imprimer.',
      'find_replace': 'Remplacer « 2025 » par « 2026 » dans toute une liste de prix.',
      'add_links': 'Rendre cliquable l’adresse du site web d’une brochure.',
      'sign': 'Signer un bail et le renvoyer.',
      'fill_forms': 'Remplir une candidature sur votre téléphone.',
      'create_form': 'Créer un formulaire d’inscription à remplir sur téléphone.',
      'merge': 'Réunir lettre de motivation, CV et certificats en un seul fichier.',
      'split': 'Séparer les chapitres d’un manuel.',
      'organize': 'Remettre des pages scannées dans le bon ordre.',
      'extract_pages': 'Envoyer uniquement la page 3 d’un long rapport.',
      'crop_pages': 'Supprimer de grandes marges blanches avant d’imprimer.',
      'insert_pages': 'Ajouter une page signée et scannée dans un contrat.',
      'remove_blank': 'Nettoyer un scan qui contient des versos vides.',
      'resize_pages': 'Passer un document US Letter en A4 avant d’imprimer.',
      'toc': 'Ajouter des signets de chapitres à un long mémoire.',
      'compress': 'Réduire un scan pour respecter la limite des pièces jointes.',
      'flatten': 'Verrouiller un formulaire rempli avant de l’envoyer.',
      'repair': 'Récupérer un PDF dont le téléchargement a été interrompu.',
      'grayscale': 'Économiser l’encre en imprimant des diapositives en couleur.',
      'pdf_to_jpg': 'Publier une page d’un flyer sur les réseaux sociaux.',
      'pdf_to_png': 'Obtenir une image nette d’un schéma.',
      'pdf_to_text': 'Copier le texte d’un rapport dans une appli de notes.',
      'extract_images': 'Récupérer les photos de produits d’un catalogue.',
      'pdfa': 'Archiver des factures pour votre comptable.',
      'office_to_pdf': 'Transformer un CV Word en PDF avant de postuler.',
      'pdf_to_office': 'Modifier le texte d’une lettre PDF dans Word.',
      'protect': 'Protéger une fiche de paie avant de l’envoyer par e-mail.',
      'unlock': 'Retirer le mot de passe d’un relevé bancaire que vous ouvrez souvent.',
      'redact': 'Supprimer des données personnelles avant de partager un document.',
      'metadata': 'Retirer votre nom d’un fichier avant de le publier.',
      'watermark': 'Marquer une proposition comme BROUILLON.',
      'page_numbers': 'Numéroter les pages d’un livret imprimé.',
      'header_footer': 'Mettre votre logo en haut et « Page 2 sur 14 » en bas.',
      'stamp': 'Marquer une facture comme APPROUVÉE.',
      'letterhead': 'Mettre une lettre simple sur le papier à en-tête de l’entreprise.',
      'ocr': 'Copier un paragraphe d’une page de livre scannée.',
      'searchable_pdf': 'Rendre des archives scannées consultables par recherche.',
      'ask_pdf': 'Demander « Quel est le préavis ? » à propos d’un contrat.',
      'summarize': 'Saisir l’essentiel d’un rapport de 40 pages.',
      'tasks': 'Voir ce que vous devez faire, et quand, dans un bail.',
      'compare': 'Vérifier ce qui a changé dans un contrat révisé.',
      'extract_tables': 'Transférer un tableau de prix dans Excel.',
      'receipt_extract': 'Préparer une note de frais.',
      'translate': 'Lire en français un contrat rédigé en allemand.',
      'study': 'Réviser un chapitre de cours avec des fiches et un quiz d’entraînement.',
      'multi_ai': 'Comparer les prix de trois devis.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String successSavedTo(String path) {
    return 'Enregistré dans $path';
  }

  @override
  String saveFolderLost(String folder) {
    return 'Paperly ne peut plus écrire dans $folder. Choisissez à nouveau le dossier dans les Réglages.';
  }

  @override
  String get saveFolderAskTitle => 'Où Paperly doit-il enregistrer vos fichiers ?';

  @override
  String saveFolderAskBody(String folder) {
    return 'Choisissez un dossier une seule fois. Vos PDF, scans et conversions y seront enregistrés, visibles dans votre gestionnaire de fichiers. Astuce : créez un dossier nommé $folder dans Documents.';
  }

  @override
  String get saveFolderChoose => 'Choisir un dossier';

  @override
  String get saveFolderNotNow => 'Plus tard';

  @override
  String get settingsSaveLocationDocumentsBody => 'Recommandé. Visible dans Fichiers et les autres applis, trié en PDF, Scans, Word, Excel et plus.';

  @override
  String get settingsSaveLocationPick => 'Choisir un dossier…';

  @override
  String settingsSaveLocationChange(String folder) {
    return 'Changer de dossier ($folder)';
  }

  @override
  String get settingsSaveLocationPickBody => 'Enregistrer dans un dossier de votre choix, sur le téléphone ou une carte SD.';

  @override
  String get settingsSaveLocationAppOnly => 'Uniquement dans Paperly';

  @override
  String get settingsSaveLocationAppOnlyBody => 'Les fichiers restent dans la bibliothèque privée de l’appli. Utilisez Partager ou Enregistrer sur l’appareil pour en copier un.';

  @override
  String settingsSaveLocationNow(String path) {
    return 'Les nouveaux fichiers seront enregistrés dans $path';
  }

  @override
  String get commonEdit => 'Modifier';

  @override
  String get linkHighlight => 'Surligner';

  @override
  String get linkAddLink => 'Ajouter un lien';

  @override
  String linksSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Enregistrer $count modifications', one: 'Enregistrer 1 modification', zero: 'Enregistrer');
    return '$_temp0';
  }

  @override
  String get redactPreviewBanner => 'Aperçu : rien n’est encore supprimé. Ajustez les rectangles, puis touchez Appliquer pour supprimer définitivement le contenu.';

  @override
  String get redactPreviewLabel => 'Aperçu';

  @override
  String get redactDone => 'Caviardage appliqué';

  @override
  String get signAddSignature => 'Ajouter une signature';

  @override
  String get signPlacingHint => 'Glissez pour déplacer · un coin pour redimensionner · poignée du haut pour pivoter';

  @override
  String get hfContent => 'Contenu';

  @override
  String get hfBlank => 'Vide';

  @override
  String get hfText => 'Texte';

  @override
  String get hfPageNumber => 'Numéro de page';

  @override
  String get hfPageOfTotalLabel => 'Page X sur Y';

  @override
  String get hfTotalPages => 'Nombre de pages';

  @override
  String get hfDate => 'Date';

  @override
  String get hfFileName => 'Nom du fichier';

  @override
  String get hfImage => 'Image / logo';

  @override
  String hfPageOfTotal(String page, String total) {
    return 'Page $page sur $total';
  }

  @override
  String get hfTextHint => 'ex. CONFIDENTIEL ou le nom d’un projet';

  @override
  String get hfChooseImage => 'Choisir une image';

  @override
  String get hfChangeImage => 'Changer d’image';

  @override
  String get hfImageSize => 'Taille du logo';

  @override
  String get hfFont => 'Police';

  @override
  String get hfMargin => 'Marge';

  @override
  String get hfSkipFirst => 'Première page différente';

  @override
  String get hfSkipFirstBody => 'Pas d’en-tête ni de pied de page en page 1 (page de garde)';

  @override
  String get hfMirror => 'Inverser sur les pages paires';

  @override
  String get hfMirrorBody => 'Échange gauche et droite sur les pages paires, pour les livrets imprimés';

  @override
  String get convertFidelityLayoutDocx =>
      'Converti sur votre téléphone en document Word modifiable : le texte garde ses polices, tailles, graisse, couleurs et sa place sur la page ; les zones colorées, traits, bordures de tableau, images (avec transparence) et l\'en-tête/pied de page sont conservés, et les tableaux restent de vrais tableaux. Les graphiques et logos dessinés ne sont pas redessinés.';

  @override
  String get convertFidelityLayoutPptx =>
      'Converti sur votre téléphone : une diapositive par page. Images, formes et couleurs restent identiques, et tout le texte devient des zones de texte modifiables à leur place.';

  @override
  String get studyConcepts => 'Notions clés';

  @override
  String get studySummary => 'Résumé de section';

  @override
  String get studyOutline => 'Plan de révision';

  @override
  String get studyMindmap => 'Carte mentale';

  @override
  String get studyFormulas => 'Formules';

  @override
  String get studyCompare => 'Comparer des notions';

  @override
  String get studyExam => 'Mode examen';

  @override
  String get studyLikely => 'Questions d’examen probables';

  @override
  String get studyReview => 'Révision mémoire';

  @override
  String get studyAskMe => 'Interroge-moi';

  @override
  String get studyLearn => 'Apprendre';

  @override
  String get studyPractise => 'S’entraîner';

  @override
  String get studyScope => 'À partir de';

  @override
  String get studyCompareHint => 'Que comparer, ex. TCP et UDP';

  @override
  String studySource(int page) {
    return 'Source : page $page';
  }

  @override
  String get studyAskMeStart => 'Commencer les questions';

  @override
  String get studyNothingFound => 'Rien de ce type n’a été trouvé dans les pages choisies.';

  @override
  String get studyRegenerate => 'Régénérer';

  @override
  String get studySave => 'Enregistrer';

  @override
  String get studySaved => 'Série enregistrée sur cet appareil';

  @override
  String get studySavedSets => 'Séries enregistrées';

  @override
  String get studyNoSavedSets => 'Aucune série enregistrée pour ce document.';

  @override
  String get studyShowAnswer => 'Voir la réponse';

  @override
  String get studyShowAllAnswers => 'Voir toutes les réponses';

  @override
  String get studyHideAllAnswers => 'Masquer les réponses';

  @override
  String studyReviewProgress(int done, int total) {
    return '$done sur $total révisées';
  }

  @override
  String studyReviewDone(int known, int total) {
    return 'Vous en saviez $known sur $total';
  }

  @override
  String get studyReviewAgain => 'Revoir les ratées';

  @override
  String get studyGotIt => 'Je savais';

  @override
  String get studyAgain => 'À revoir';

  @override
  String studyQuestionOf(int n, int total) {
    return 'Question $n sur $total';
  }

  @override
  String get studyYourAnswer => 'Votre réponse';

  @override
  String get studyCheckAnswer => 'Vérifier ma réponse';

  @override
  String get studyVerdictCorrect => 'Correct';

  @override
  String get studyVerdictPartly => 'En partie juste';

  @override
  String get studyVerdictIncorrect => 'Pas tout à fait';

  @override
  String get studyMissing => 'Points manquants';

  @override
  String get studyModelAnswer => 'Réponse attendue';

  @override
  String get studyNextQuestion => 'Question suivante';

  @override
  String studyAskMeDone(int n) {
    return 'Terminé : $n questions répondues';
  }

  @override
  String studyAverageScore(int score) {
    return 'Score moyen : $score/100';
  }

  @override
  String get commonShowInFolder => 'Afficher dans le dossier';

  @override
  String showInFolderManual(String folder) {
    return 'Ouvrez votre app Fichiers : le fichier est dans $folder';
  }

  @override
  String get hfEnterHeaderText => 'Saisissez le texte de l\'en-tête';

  @override
  String get hfEnterFooterText => 'Saisissez le texte du pied de page';

  @override
  String get hfFontDefault => 'Par défaut';

  @override
  String hfFontCompatible(String font) {
    return 'Compatible $font';
  }

  @override
  String get hfBold => 'Gras';

  @override
  String get aiPeopleOrgs => 'Personnes et organisations';

  @override
  String get aiTimeline => 'Chronologie du document';

  @override
  String get aiKeyTerms => 'Termes et clauses clés';

  @override
  String get aiTypePerson => 'Personne';

  @override
  String get aiTypeOrganization => 'Organisation';

  @override
  String get aiTypeClause => 'Clause';

  @override
  String get aiTypeTerm => 'Terme';

  @override
  String get ocrAutoNote => 'Reconnaît seul les pages en arabe, en écriture latine ou mixtes arabe/latin.';

  @override
  String get ocrArabicNote => 'Lu avec Tesseract (arabe et anglais sur la même page).';

  @override
  String get ocrLatinNote => 'L\'anglais, le français, l\'espagnol, l\'allemand et l\'italien partagent un seul module d\'écriture latine : chacun lit les cinq.';

  @override
  String ocrPagesWithoutText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages ne contenaient pas de texte lisible et restent des images.',
      one: '1 page ne contenait pas de texte lisible et reste une image.',
    );
    return '$_temp0';
  }

  @override
  String get scanNotSearchableTitle => 'Ce PDF n\'est pas consultable';

  @override
  String get scanOcrNoText =>
      'Aucun texte n\'a été reconnu sur les pages numérisées : le scan a été enregistré sans couche de texte. Réessayez avec plus de lumière ou choisissez la langue du document.';

  @override
  String get scanOcrFailed => 'Le texte a été reconnu mais n\'a pas pu être ajouté comme couche consultable : le scan a été enregistré sans. Lancez PDF consultable dessus pour réessayer.';

  @override
  String get qaImportPdf => 'Importer un PDF';

  @override
  String get qaScanSub => 'Caméra & OCR';

  @override
  String get qaImportSub => 'Cloud & appareil';

  @override
  String get qaEditSub => 'Texte & objets';

  @override
  String get qaToolsSuite => 'Boîte à outils';

  @override
  String qaToolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count outils', one: '1 outil');
    return '$_temp0';
  }

  @override
  String get homeAiStudy => 'Étude IA';

  @override
  String get categoryTax => 'Impôts & fiscal';

  @override
  String get filesViewAll => 'Tout voir';

  @override
  String get filesAllFoldersTitle => 'Tous les dossiers';

  @override
  String get searchFolders => 'Dossiers';

  @override
  String get searchDocuments => 'Documents';

  @override
  String get settingsAccent => 'Couleur d\'accent';

  @override
  String get accentIndigo => 'Indigo Paperly';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentEmerald => 'Émeraude';

  @override
  String get accentBlue => 'Bleu';

  @override
  String get accentRose => 'Rose';

  @override
  String get settingsAppLock => 'Verrouillage biométrique';

  @override
  String get settingsAppLockSub => 'Empreinte ou visage demandés à l\'ouverture de Paperly. Le verrouillage de l\'écran sert de secours.';

  @override
  String get settingsAppLockCredential => 'Aucune empreinte ni visage enregistré : Paperly demandera le verrouillage de l\'écran (code, schéma ou mot de passe).';

  @override
  String get settingsAppLockNotEnrolled => 'Configurez une empreinte, un visage ou un verrouillage de l\'écran dans les paramètres Android pour l\'utiliser.';

  @override
  String get settingsAppLockUnavailable => 'Cet appareil n\'a ni capteur biométrique ni verrouillage de l\'écran : Paperly ne peut pas être verrouillé.';

  @override
  String get appLockReason => 'Déverrouiller Paperly';

  @override
  String get appLockTitle => 'Paperly est verrouillé';

  @override
  String get appLockBody => 'Déverrouillez avec votre empreinte, votre visage ou le verrouillage de l\'écran.';

  @override
  String get appLockUnlock => 'Déverrouiller';

  @override
  String get hfShowPage => 'Afficher toute la page';

  @override
  String get hfZoomHeader => 'Zoomer sur l\'en-tête';

  @override
  String get hfZoomFooter => 'Zoomer sur le pied de page';

  @override
  String get signVault => 'Coffre';

  @override
  String get signDrawTab => 'Dessiner';

  @override
  String get signImageTab => 'Image';

  @override
  String get signImageBody => 'Choisissez une photo ou une image de votre signature. Paperly supprime les marges vides autour.';

  @override
  String get signRemoveBackground => 'Retirer le fond blanc';

  @override
  String get signRemoveBackgroundBody => 'Le papier devient transparent ; l\'encre garde sa couleur';

  @override
  String get signChooseImage => 'Choisir une image';

  @override
  String get signAutoSave => 'Enregistrer dans le coffre';

  @override
  String get signAutoSaveBody => 'Les nouvelles signatures sont gardées pour les réutiliser d\'un geste';

  @override
  String get signDateStamp => 'Ajouter la date';

  @override
  String get signDateStampBody => 'La date du jour sous la signature';

  @override
  String get signVaultTitle => 'Signatures enregistrées';

  @override
  String get signVaultPrivate => 'Sur l\'appareil';

  @override
  String get signDefault => 'Par défaut';

  @override
  String get signSetDefault => 'Définir par défaut';

  @override
  String get adPanelNote => 'Les pubs gardent Paperly gratuit';
}
