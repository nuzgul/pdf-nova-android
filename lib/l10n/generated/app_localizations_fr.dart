// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'PDF NOVA';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages', one: '$count page');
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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count sélectionnés', one: '$count sélectionné');
    return '$_temp0';
  }

  @override
  String get profileTooltip => 'Votre PDF NOVA';

  @override
  String get profileTitle => 'Votre PDF NOVA';

  @override
  String get profilePlanFree => 'Offre gratuite';

  @override
  String get profilePlanPremium => 'PDF NOVA Pro';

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
  String get homeStorageTitle => 'Bibliothèque PDF NOVA';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers', one: '$count fichier');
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
    return '« $name » sera définitivement supprimé de PDF NOVA. Les copies enregistrées ailleurs ne sont pas concernées.';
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
  String get docDetailsLocationValue => 'Bibliothèque privée PDF NOVA (cet appareil)';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count OUTILS', one: '$count OUTIL');
    return '$_temp0';
  }

  @override
  String get toolsNoResults => 'Aucun outil ne correspond à votre recherche';

  @override
  String get toolsRecent => 'Utilisés récemment';

  @override
  String get toolDisabledNeedsBackend => 'Nécessite le service cloud PDF NOVA (non configuré)';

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
  String get toolReadAloud => 'Lecture à voix haute et audio';

  @override
  String get toolReadAloudSub => 'Écouter un PDF ou l’enregistrer en MP3';

  @override
  String get toolReadingMode => 'Mode lecture';

  @override
  String get toolReadingModeSub => 'Lecture épurée en plein écran, avec mode nuit';

  @override
  String get toolScan => 'Scanner en PDF';

  @override
  String get toolScanSub => 'Scanner des documents multipages';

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
  String get toolWhiteoutSub => 'Masquer visuellement (pas sécurisé)';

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
  String get toolRepair => 'Réparer et reconstruire un PDF';

  @override
  String get toolRepairSub => 'Réparer un PDF endommagé';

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
  String get toolOfficeToPdfSub => 'Word, Excel et PowerPoint vers PDF';

  @override
  String get toolPdfToOffice => 'PDF en Office';

  @override
  String get toolPdfToOfficeSub => 'PDF en Word, Excel ou PowerPoint modifiable';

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
  String get toolRedactSub => 'Supprimer définitivement le contenu sensible';

  @override
  String get toolMetadata => 'Supprimer les métadonnées';

  @override
  String get toolMetadataSub => 'Voir ou supprimer les propriétés du document';

  @override
  String get toolWatermark => 'Filigrane';

  @override
  String get toolWatermarkSub => 'Ajouter CONFIDENTIEL, BROUILLON ou votre texte';

  @override
  String get toolPageNumbers => 'Numéros de page';

  @override
  String get toolPageNumbersSub => 'Ajouter des numéros de page où vous voulez';

  @override
  String get toolHeaderFooter => 'En-tête et pied de page';

  @override
  String get toolHeaderFooterSub => 'Texte, logos, dates et numéros de page';

  @override
  String get toolStamp => 'Tampons';

  @override
  String get toolStampSub => 'Tampons approuvé, brouillon ou personnalisés';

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
  String get toolAskPdfSub => 'Réponses avec références de pages';

  @override
  String get toolSummarize => 'Résumer le PDF';

  @override
  String get toolSummarizeSub => 'Points clés, dates et montants avec pages';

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
  String get toolStudySub => 'Notes, fiches et quiz à partir d’un PDF';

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
  String get settingsScanQuality => 'Préréglage de qualité';

  @override
  String get scanQualityStandard => 'Standard (150 DPI)';

  @override
  String get scanQualityHigh => 'Haute (200 DPI)';

  @override
  String get scanQualityMax => 'Super HD (300 DPI)';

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
  String get settingsPrivacy => 'Confidentialité et traitement';

  @override
  String get settingsLocalFirst => 'Local d’abord';

  @override
  String get settingsCloudProcessing => 'Traitement cloud';

  @override
  String get settingsCloudProcessingSub => 'Confirmer chaque tâche IA ou cloud';

  @override
  String get settingsCloudNote => 'Traitement sur cet appareil. Le contenu n’est envoyé à PDF NOVA que si vous confirmez une tâche IA ou cloud.';

  @override
  String get settingsAutoPurge => 'Purger les fichiers temporaires';

  @override
  String get settingsAutoPurgeSub => 'Efface les temporaires après 24 h';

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
  String get settingsSmartCategoriesSub => 'D’après les noms et le texte';

  @override
  String get settingsAdPrivacy => 'Choix de confidentialité publicitaire';

  @override
  String get settingsAi => 'Préférences du copilote IA';

  @override
  String get settingsAiEngine => 'Moteur IA';

  @override
  String get settingsAiEngineCloud => 'Cloud PDF NOVA (demande avant tout envoi)';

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
  String get settingsAbout => 'À propos de PDF NOVA';

  @override
  String get settingsReading => 'Lecture';

  @override
  String get settingsKeepAwake => 'Garder l’écran allumé pendant la lecture';

  @override
  String get settingsNightReading => 'Filtre de lecture nocturne';

  @override
  String get settingsNightReadingSub => 'Assombrit l’écran, pas les fichiers';

  @override
  String settingsVersion(String version) {
    return 'PDF NOVA pour Android • v$version';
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
  String get aboutTitle => 'À propos de PDF NOVA';

  @override
  String get aboutBody => 'PDF NOVA est un espace de travail documentaire local pour lire, scanner, modifier, signer et convertir des PDF.';

  @override
  String get aboutLicenses => 'Licences open source';

  @override
  String get helpTitle => 'Aide et assistance';

  @override
  String get helpFaqOpen => 'Comment ouvrir un PDF depuis une autre application ?';

  @override
  String get helpFaqOpenA => 'Choisissez « Ouvrir avec » ou « Partager » dans n’importe quelle application et sélectionnez PDF NOVA. Le fichier est copié dans votre bibliothèque privée PDF NOVA.';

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
  String get helpFaqRedactA => 'Oui. Les pages caviardées sont reconstruites en images sans les zones marquées, puis PDF NOVA vérifie que le texte ne peut plus être extrait.';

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
  String get onbPrivacyBody => 'PDF NOVA fonctionne sur votre appareil. Rien n’est envoyé sauf si vous choisissez une fonction cloud, et on vous demandera d’abord.';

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
  String get errPermissionDenied => 'PDF NOVA n’a pas l’autorisation de faire cela.';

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
  String get errAiUnavailable => 'L’IA est indisponible. Le service PDF NOVA n’est pas configuré ou joignable.';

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
  String get permCameraBody => 'PDF NOVA utilise l’appareil photo uniquement pour scanner des documents. Les photos restent sur cet appareil.';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documents', one: '$count document');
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
  String get successSavedToLibrary => 'Enregistré dans votre bibliothèque PDF NOVA';

  @override
  String successFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers créés', one: '$count fichier créé');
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
  String get viewerEditPdf => 'Modifier';

  @override
  String get viewerAskAi => 'Demander à l’IA';

  @override
  String get passwordTitle => 'Mot de passe requis';

  @override
  String get passwordBody => 'Ce PDF est protégé. Saisissez son mot de passe pour l’ouvrir. PDF NOVA ne le conserve jamais.';

  @override
  String get passwordHint => 'Mot de passe';

  @override
  String get passwordShow => 'Afficher le mot de passe';

  @override
  String get passwordHide => 'Masquer le mot de passe';

  @override
  String get premiumAccess => 'ACCÈS PDFNOVA PRO';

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
  String get premiumUnavailable => 'Les abonnements ne sont pas encore disponibles sur cette version ou cet appareil. PDF NOVA reste entièrement utilisable gratuitement.';

  @override
  String get premiumWelcome => 'Bienvenue dans PDF NOVA Pro';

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
  String rewardWatch(int count) {
    return 'Regarder la pub • débloquer $count';
  }

  @override
  String get rewardViewPremium => 'Voir Premium';

  @override
  String get rewardFootnote => 'PDF NOVA financé par la publicité • votre document reste ouvert et inchangé';

  @override
  String get rewardLoading => 'Chargement de la publicité…';

  @override
  String get rewardLoadingBody => 'La publicité est fournie par Google. Sa durée et son bouton de fermeture dépendent de la publicité.';

  @override
  String get rewardGrantedBody => 'Merci de soutenir PDF NOVA. Votre export va maintenant continuer.';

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
  String get originalsUntouched => 'Vos fichiers d’origine ne sont jamais modifiés — PDF NOVA crée un nouveau document.';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers seront créés', one: '$count fichier sera créé');
    return '$_temp0';
  }

  @override
  String splitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Créer $count PDF', one: 'Créer $count PDF');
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
  String get organizeHint => 'Touchez pour sélectionner • appui long et glisser pour réorganiser. Les nouvelles pages se placent après la sélection.';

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
  String get imgFitImage => 'Ajuster à l’image';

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
  String get imgNone => 'Ajoutez une image depuis la galerie, l’appareil photo ou vos fichiers, puis faites-la glisser en place.';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exporter $count images', one: 'Exporter $count image');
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
  String get protectAction => 'Verrouiller et protéger';

  @override
  String get protectInfo => 'Une nouvelle copie chiffrée est créée sur cet appareil. Votre mot de passe et votre document ne sont jamais envoyés.';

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
  String get protectNoRecovery => 'PDF NOVA ne conserve jamais ce mot de passe et ne peut pas le récupérer. Gardez-le en lieu sûr.';

  @override
  String get unlockAction => 'Retirer le mot de passe';

  @override
  String get unlockInfo => 'Vous avez saisi le bon mot de passe. PDF NOVA enregistrera une copie non protégée ; l’original protégé est conservé.';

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
      'La copie nettoyée est relue et l\'écran de résultat liste toutes les propriétés qui restent. L\'original n\'est pas modifié. Le texte masqué, les commentaires et les données de formulaire ne sont pas des métadonnées : utilisez Caviarder ou Aplatir.';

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
      'L’aplatissement réduit les possibilités de modification : les champs ne peuvent plus être remplis et les annotations ne sont plus modifiables. PDF NOVA enregistre une nouvelle copie et conserve l’original.';

  @override
  String get repairAction => 'Réparer et enregistrer une copie';

  @override
  String get repairInfo =>
      'PDF NOVA relit le fichier avec un moteur PDF tolérant et écrit une nouvelle structure propre. Cela corrige de nombreux fichiers endommagés (tables de références cassées, enregistrements tronqués). Un fichier qui ne peut pas du tout être ouvert ne peut pas être réparé sur l’appareil.';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Vérifier ($count)', one: 'Vérifier ($count)');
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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages capturées seront supprimées.', one: '$count page capturée sera supprimée.');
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
  String get filterColor => 'Couleur';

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
  String get scanIdPrivacy => 'Les scans d’identité restent sur cet appareil. PDF NOVA n’envoie ni ne lit jamais les données d’identité qu’ils contiennent.';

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
      'Conserve chaque page à l’identique et ajoute une couche de texte invisible : le PDF devient interrogeable et sélectionnable. PDF NOVA vérifie le résultat avant l’enregistrement.';

  @override
  String get ocrOnDevice =>
      'Fonctionne sur cet appareil — rien n\'est envoyé. L\'anglais, le français, l\'espagnol, l\'allemand et l\'italien sont lus par le module d\'écriture latine de Google ML Kit ; l\'arabe par Tesseract.';

  @override
  String get ocrVerified => 'Recherche et sélection vérifiées';

  @override
  String ocrSummary(int recognized, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(recognized, locale: localeName, other: '$recognized pages reconnues', one: '$recognized page reconnue');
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
  String get receiptNothingFound => 'PDF NOVA n’a trouvé aucun champ de reçu. Vous pouvez les saisir et exporter quand même.';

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
  String get annHintWhiteout => 'Faites glisser pour couvrir une zone. Touchez un cache pour le déplacer, redimensionner, recolorer, dupliquer ou supprimer.';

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
  String get editExistingBody => 'Votre texte remplace celui-ci dans le PDF, avec la même police, la même taille et la même couleur.';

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
  String get editSerif => 'Empattements';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count champs à remplir', one: '$count champ à remplir');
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
  String get compareOriginal => 'Référence';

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
  String get compareIdenticalBody => 'Le texte de chaque page est identique. Les images et les couleurs ne sont pas comparées.';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count modifications', one: '$count modification');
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
  String get aiName => 'PDF NOVA Intelligence';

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
  String get aiModeLocalBodyCanEnable => 'Rien ne quitte votre téléphone. Les réponses sont des passages cités avec leurs numéros de page. Activez PDF NOVA AI pour des réponses rédigées.';

  @override
  String get aiModeCloud => 'PDF NOVA AI est activé';

  @override
  String get aiModeCloudBody =>
      'Seuls les passages utiles à votre question sont envoyés au serveur de PDF NOVA pour rédiger une réponse sourcée. Ils ne sont ni conservés ni utilisés pour l’entraînement. Désactivable à tout moment dans les Réglages.';

  @override
  String get aiEnableCloud => 'Activer PDF NOVA AI';

  @override
  String get aiConsentTitle => 'Envoyer des passages à PDF NOVA AI ?';

  @override
  String get aiConsentBody =>
      'Pour rédiger une réponse, PDF NOVA envoie les parties de votre document liées à votre question (pas le fichier entier) au serveur de PDF NOVA, qui utilise un modèle d’IA pour répondre. Rien n’est conservé une fois la réponse renvoyée, et rien n’est utilisé pour l’entraînement ou la publicité. Vous pouvez désactiver cela dans les Réglages.';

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
  String get aiTagCloud => 'PDF NOVA AI';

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
  String get webPrivacy => 'Votre téléphone télécharge la page directement. Les serveurs de PDF NOVA ne sont pas utilisés.';

  @override
  String get webLimits =>
      'La page est imprimée telle que le site l\'affiche sur ce téléphone. PDF NOVA ne contourne jamais les connexions, les paywalls ni les restrictions des sites : ces pages peuvent donc être incomplètes. Les pages construites par des scripts peuvent ne pas s\'afficher entièrement : vérifiez le résultat avant de le partager.';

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
      'La conversion Office s’effectue sur le serveur de PDF NOVA. Le fichier est envoyé via une connexion chiffrée, converti, renvoyé puis supprimé immédiatement du serveur. Il n’est jamais utilisé à d’autres fins.';

  @override
  String get convertPrivacy => 'La conversion a lieu sur le serveur de PDF NOVA après votre accord d’envoi. Tout le reste de PDF NOVA reste sur votre téléphone.';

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
  String get settingsAiFeatures => 'Traitement et IA';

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
  String get settingsAiExplain => 'Résumés, réponses et traduction';

  @override
  String get topUpgrade => 'PREMIUM';

  @override
  String get topUpgradeSemantics => 'Passer à PDF NOVA Premium';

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
  String get filterObject => 'Objet';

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
  String get errCloudNotConfigured => 'Cette fonction nécessite l\'IA cloud, qui n\'est pas encore configurée dans cette version de PDF NOVA.';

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
  String get aiTasksNone => 'Aucune tâche ni échéance explicite n\'a été trouvée.';

  @override
  String aiTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tâches trouvées', one: '$count tâche trouvée');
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
  String get aiSummaryLocalNote => 'Lu sur votre appareil : faits et phrases trouvés dans le document, avec leurs pages. Activez PDF NOVA AI pour un résumé rédigé.';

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
  String get convertCloudHigh => 'PDF NOVA Cloud · haute fidélité';

  @override
  String get convertNeedsCloud => 'Cette conversion nécessite PDF NOVA Cloud.';

  @override
  String get convertFidelityBasic =>
      'Converti sur votre téléphone : texte, titres, listes, tableaux et images sont conservés. Les polices et positions exactes peuvent différer (mise en page simple).';

  @override
  String get convertFidelityTables =>
      'Converti sur votre téléphone : les tableaux de chaque page deviennent une feuille avec de vraies cellules. Nombres, pourcentages et dates sans ambiguïté sont stockés comme valeurs ; gras, couleurs, remplissages, bordures et en-têtes fusionnés sont conservés. Le texte hors tableaux va dans une feuille « Texte ». Images et graphiques ne sont pas inclus.';

  @override
  String get convertFidelityHigh => 'Haute fidélité avec PDF NOVA Cloud (Adobe PDF Services) : le fichier est envoyé, converti puis supprimé.';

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
  String get proTitle => 'PDF NOVA Pro';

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
  String get proGet => 'Obtenir PDF NOVA Pro';

  @override
  String get proStoreSoon => 'Les achats ouvriront dès que PDF NOVA sera sur Google Play. Tout le reste fonctionne gratuitement.';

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
  String get proActive => 'Vous êtes Pro';

  @override
  String get proManage => 'Gérer l’abonnement';

  @override
  String get aiQuotaSeePro => 'Voir PDF NOVA Pro';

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
  String get toolTocSub => 'Modifier signets et chapitres';

  @override
  String get toolLetterhead => 'En-tête / arrière-plan';

  @override
  String get toolLetterheadSub => 'Ajouter un en-tête ou un fond aux pages';

  @override
  String get toolPdfA => 'Archive PDF/A';

  @override
  String get toolPdfASub => 'Enregistrer une copie PDF/A pour l’archivage';

  @override
  String get toolFindReplace => 'Rechercher et remplacer';

  @override
  String get toolFindReplaceSub => 'Remplacer des mots dans tout le PDF';

  @override
  String get toolCreateForm => 'Créer un formulaire';

  @override
  String get toolCreateFormSub => 'Champs texte, cases à cocher et signatures';

  @override
  String get toolAddLinks => 'Ajouter un lien';

  @override
  String get toolAddLinksSub => 'Lier texte ou zones à un site ou une page';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages blanches', one: '$count page blanche');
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
      one: '$count page blanche trouvée. Touchez-la pour la garder.',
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
  String get resizeInfo => 'Chaque page prend la nouvelle taille et son contenu est déplacé et mis à l’échelle. Les commentaires, liens et champs de formulaire gardent leur position d’origine.';

  @override
  String get extractImagesAction => 'Extraire les images';

  @override
  String get extractImagesInfo =>
      'Seules les images intégrées au PDF (photos, logos, pages numérisées) sont extraites, dans leur qualité d\'origine ; les doublons sont ignorés. Le texte et les dessins vectoriels ne sont pas des images : pour capturer des pages entières telles qu\'elles apparaissent, convertissez-les en JPG ou PNG.';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occurrences', one: '$count occurrence');
    String _temp1 = intl.Intl.pluralLogic(pages, locale: localeName, other: '$pages pages', one: '$pages page');
    return '$_temp0 sur $_temp1';
  }

  @override
  String findSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count occurrences sont réparties sur plusieurs morceaux de texte et ne peuvent pas être remplacées.',
      one: '$count occurrence est répartie sur plusieurs morceaux de texte et ne peut pas être remplacée.',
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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count champs', one: '$count champ');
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
      'read_aloud': 'Lit le document à voix haute avec les voix du téléphone en surlignant chaque phrase, et peut enregistrer la lecture en MP3. Choisissez la voix, la vitesse et les pages.',
      'reading_mode': 'Affiche les pages en plein écran sans barres d’outils, avec un mode nuit plus reposant pour les yeux.',
      'scan': 'Capture des documents papier avec l’appareil photo : PDF NOVA détecte les bords, redresse la page, nettoie le fond et enregistre un PDF.',
      'duplex_scan': 'Scannez tous les rectos d’une pile, retournez-la et scannez les versos. PDF NOVA remet chaque page dans l’ordre et peut ignorer les versos vides.',
      'high_speed_scan': 'Capture une page automatiquement dès qu’une nouvelle est tenue immobile sous l’appareil photo, pour scanner une pile sans toucher l’écran.',
      'id_scan': 'Scanne le recto et le verso d’une carte d’identité et les place en taille réelle sur une seule page.',
      'receipt_scan': 'Scanne les tickets longs et étroits et lit le magasin, la date, le total et la TVA pour vos notes de frais.',
      'book_scan': 'Scanne des livres ouverts, aplatit les pages courbées et peut séparer une double page en deux pages.',
      'image_to_pdf': 'Transforme des photos et images (JPG, PNG, WEBP) en un seul PDF avec l’ordre, le format et les marges de votre choix.',
      'text_to_pdf': 'Crée un PDF propre à partir d’un texte saisi ou collé.',
      'create_pdf': 'Remplit un modèle prêt à l’emploi (CV, facture, lettre, planning, rapport…) avec vos informations et exporte un PDF prêt à imprimer.',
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
      'repair': 'Répare un PDF qui ne s’ouvre pas ou s’affiche mal et reconstruit sa structure interne en gardant le plus de contenu possible.',
      'grayscale': 'Crée une copie en niveaux de gris ou en noir et blanc pur du PDF, avec un texte toujours sélectionnable.',
      'pdf_to_jpg': 'Enregistre chaque page en image JPG à la résolution de votre choix.',
      'pdf_to_png': 'Enregistre chaque page en image PNG sans perte.',
      'pdf_to_text': 'Exporte tout le texte du PDF dans un fichier TXT.',
      'extract_images': 'Enregistre les images contenues dans un PDF en fichiers séparés, sans les doublons.',
      'pdfa': 'Crée une copie PDF/A pour l’archivage à long terme, dont l’apparence restera identique dans les années à venir.',
      'office_to_pdf': 'Convertit les fichiers Word, Excel et PowerPoint (DOCX, XLSX, PPTX) en PDF sur votre téléphone.',
      'excel_to_pdf': 'Convertit les classeurs Excel (XLSX, XLS, ODS) en PDF sur votre téléphone : cellules, colonnes et feuilles mises en page.',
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
      'translate': 'Traduit le texte du document dans une autre langue, sur ce téléphone avec des modèles de langue téléchargés ou avec l’IA cloud, et l’enregistre en nouveau PDF.',
      'study': 'Crée du matériel de révision à partir d’un PDF : notes, fiches, quiz, questions d’entraînement et d’examen, glossaires, plans et plus, chacun relié à sa page.',
      'multi_ai': 'Posez une question sur plusieurs documents à la fois et obtenez une réponse qui cite le document et la page de chaque fait.',
      'cert_sign': 'Signe un PDF numériquement avec votre certificat (.p12 / .pfx). La signature prouve qui a signé et montre si le fichier a été modifié ensuite.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Ouvrir un contrat reçu par e-mail et y chercher « résiliation ».',
      'read_aloud': 'Transformer un rapport en MP3 pour vos trajets.',
      'reading_mode': 'Lire un long chapitre au lit le soir.',
      'scan': 'Scanner un contrat signé et le renvoyer en PDF.',
      'duplex_scan': 'Numériser d’un coup une pile de lettres recto verso.',
      'high_speed_scan': 'Scanner un polycopié de 20 pages en une minute.',
      'id_scan': 'Envoyer une copie de votre carte d’identité à un propriétaire.',
      'receipt_scan': 'Garder les tickets d’un déplacement professionnel pour le remboursement.',
      'book_scan': 'Scanner un chapitre d’un livre de bibliothèque.',
      'image_to_pdf': 'Réunir les photos de vos devoirs en un seul PDF.',
      'text_to_pdf': 'Transformer une note rapide en PDF à partager.',
      'create_pdf': 'Préparer une facture soignée pour un client en deux minutes.',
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
      'excel_to_pdf': 'Envoyer une liste de prix ou un budget en PDF lisible partout.',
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
      'cert_sign': 'Signer un dossier d’appel d’offres avec le certificat de votre entreprise.',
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
    return 'PDF NOVA ne peut plus écrire dans $folder. Choisissez à nouveau le dossier dans les Réglages.';
  }

  @override
  String get saveFolderAskTitle => 'Où PDF NOVA doit-il enregistrer vos fichiers ?';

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
  String get settingsSaveLocationAppOnly => 'Uniquement dans PDF NOVA';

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
      'Converti sur votre téléphone en document Word modifiable : format de page, texte avec sa police (Word remplace une police absente), taille, graisse, italique, couleur, alignement, interligne et position ; listes, colonnes de texte, tableaux (remplissages, bordures, en-têtes fusionnés), zones colorées, traits, images (avec transparence) et en-tête/pied de page. L\'espacement des caractères, les graphiques, les courbes et les logos dessinés ne sont pas reproduits.';

  @override
  String get convertFidelityLayoutPptx =>
      'Converti sur votre téléphone : une diapositive par page, au format de la page. Rectangles, traits et images deviennent des formes modifiables par-dessus une image des autres graphismes de la page (courbes, graphiques) ; tout le texte devient des zones de texte modifiables en place, avec polices, tailles, graisse et couleurs. Les pages scannées sont lues par OCR s\'il est activé.';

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
      one: '$count page ne contenait pas de texte lisible et reste une image.',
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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count outils', one: '$count outil');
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
  String get accentIndigo => 'Indigo PDF NOVA';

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
  String get settingsAppLockCredential => 'Avec le verrouillage de l’écran';

  @override
  String get settingsAppLockNotEnrolled => 'Configurez d’abord un verrouillage';

  @override
  String get settingsAppLockUnavailable => 'Indisponible sur cet appareil';

  @override
  String get appLockReason => 'Déverrouiller PDF NOVA';

  @override
  String get appLockTitle => 'PDF NOVA est verrouillé';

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
  String get signImageBody => 'Choisissez une photo ou une image de votre signature. PDF NOVA supprime les marges vides autour.';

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
  String get adPanelNote => 'Les pubs gardent PDF NOVA gratuit';

  @override
  String get settingsCloudStorage => 'Cloud et stockage';

  @override
  String get settingsVaultSync => 'PDF NOVA Vault Sync';

  @override
  String get settingsVaultSyncSub => 'Synchro chiffrée de bout en bout';

  @override
  String get settingsStorageCleaner => 'Nettoyage du stockage';

  @override
  String get settingsStorageCleanerSub => 'Cache et fichiers temporaires';

  @override
  String settingsCleanSize(String size) {
    return 'Nettoyer $size';
  }

  @override
  String get settingsNothingToClean => 'Rien à nettoyer';

  @override
  String get settingsSecurityBiometrics => 'Sécurité des documents et biométrie';

  @override
  String get settingsCryptoSignatures => 'Signatures cryptographiques';

  @override
  String get settingsScanner => 'Scanner';

  @override
  String get settingsAutoRectify => 'Redressement et perspective auto';

  @override
  String get settingsAutoRectifySub => 'Bords, perspective et recadrage';

  @override
  String get settingsScanQualitySub => 'Plus net, mais plus de mémoire';

  @override
  String get scanQualityFast => 'Rapide (120 DPI)';

  @override
  String get settingsOfflineMode => 'Mode hors ligne';

  @override
  String get settingsOfflineModeSub => 'Tout traiter sur cet appareil';

  @override
  String get offlineModeBlocked => 'Le mode hors ligne est activé. Cet outil nécessite un service cloud et ne peut donc pas fonctionner tant que le traitement reste sur cet appareil.';

  @override
  String get offlineModeOpenSettings => 'Réglages du mode hors ligne';

  @override
  String get settingsVersionBuild => 'Version et build';

  @override
  String settingsVersionValue(String version, String build) {
    return 'PDF NOVA v$version • Build $build';
  }

  @override
  String get settingsVersionUpdates => 'Les mises à jour sont distribuées par Google Play.';

  @override
  String get protectLocalTitle => 'Chiffré sur cet appareil';

  @override
  String get protectProtectedTag => 'Protégé par mot de passe';

  @override
  String get protectUnprotectedTag => 'Non protégé';

  @override
  String get protectEncryption => 'Norme de chiffrement';

  @override
  String get protectRecommended => 'Recommandé';

  @override
  String get protectAes256Sub => 'Protection la plus forte, prise en charge par les lecteurs PDF actuels.';

  @override
  String get protectAes128Sub => 'Pour les anciens lecteurs PDF (Acrobat 7 et antérieurs).';

  @override
  String get protectOpenPassword => 'Mot de passe d\'ouverture';

  @override
  String get protectOpenPasswordSub => 'Demandé à chaque ouverture du document.';

  @override
  String protectStrengthDetail(int count, int bits) {
    return '$count caractères • environ $bits bits';
  }

  @override
  String get protectRestrict => 'Restreindre la modification et la copie';

  @override
  String get protectRestrictSub => 'Choisissez ce que peuvent faire les personnes qui ouvrent le fichier.';

  @override
  String get protectPrintSub => 'Résolution d\'impression autorisée';

  @override
  String get protectPrintHigh => 'Haute résolution';

  @override
  String get protectPrintLow => 'Basse résolution';

  @override
  String get protectCopy => 'Copie et extraction du contenu';

  @override
  String get protectCopySub => 'Copier du texte et des images vers d\'autres apps. Les lecteurs d\'écran gardent toujours l\'accès.';

  @override
  String get protectAnnotations => 'Annotations et remplissage de formulaires';

  @override
  String get protectAnnotationsSub => 'Commentaires, annotations et remplissage des champs';

  @override
  String get protectAssembly => 'Réorganisation et assemblage des pages';

  @override
  String get protectAssemblySub => 'Insérer, pivoter, supprimer ou extraire des pages';

  @override
  String get protectOwnerPassword => 'Mot de passe des autorisations (facultatif)';

  @override
  String get protectOwnerPasswordHelp => 'Nécessaire pour modifier les autorisations plus tard. Sans lui, toute personne qui connaît le mot de passe d\'ouverture peut lever les restrictions.';

  @override
  String get protectOwnerSame => 'Utilisez un mot de passe différent de celui d\'ouverture, sinon toute personne qui ouvre le fichier peut lever les restrictions.';

  @override
  String get redactTabAreas => 'Texte / zone';

  @override
  String get redactTabFind => 'Rechercher';

  @override
  String get redactTabSanitize => 'Nettoyer';

  @override
  String redactOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count éléments marqués sur cette page', one: '1 élément marqué sur cette page', zero: 'Rien de marqué sur cette page');
    return '$_temp0';
  }

  @override
  String get redactWholePage => 'Caviarder la page entière';

  @override
  String get redactPiiTitle => 'Détection de données personnelles';

  @override
  String get redactPiiSub => 'Trouve les e-mails, numéros de carte, IBAN, SSN américains et numéros de téléphone par motif, sur cet appareil. Les pages numérisées nécessitent d\'abord l\'OCR.';

  @override
  String get redactPiiScan => 'Analyser le document';

  @override
  String get redactPiiNone => 'Aucune donnée personnelle détectée dans le texte de ce document.';

  @override
  String redactPiiMark(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Marquer $count éléments', one: 'Marquer 1 élément', zero: 'Choisissez quoi caviarder');
    return '$_temp0';
  }

  @override
  String redactPiiMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones marquées. Vérifiez-les sur les pages avant d’appliquer.',
      one: '$count zone marquée. Vérifiez-la sur la page avant d’appliquer.',
    );
    return '$_temp0';
  }

  @override
  String get redactPiiEmail => 'Adresses e-mail';

  @override
  String get redactPiiCard => 'Numéros de carte';

  @override
  String get redactPiiIban => 'IBAN';

  @override
  String get redactPiiSsn => 'SSN américains';

  @override
  String get redactPiiPhone => 'Numéros de téléphone';

  @override
  String get redactSanitizeSub => 'Toujours effectué lorsque vous appliquez le caviardage :';

  @override
  String get redactSanitizeMeta => 'Métadonnées supprimées';

  @override
  String get redactSanitizeMetaSub => 'Le titre, l\'auteur, l\'application de création et les dates ne sont pas copiés dans le fichier caviardé.';

  @override
  String get redactSanitizeOutline => 'Signets et pièces jointes supprimés';

  @override
  String get redactSanitizeOutlineSub => 'Le sommaire, les signets et les fichiers joints ne sont pas copiés.';

  @override
  String get redactSanitizePages => 'Contenu masqué sous les marques supprimé';

  @override
  String get redactSanitizePagesSub =>
      'Les pages marquées sont reconstruites en images : leur texte, contenu vectoriel, annotations et champs de formulaire disparaissent. Les autres pages sont copiées telles quelles.';

  @override
  String get redactSanitizeVerify => 'Résultat vérifié';

  @override
  String get redactSanitizeVerifySub =>
      'Le nouveau fichier est rouvert et contrôlé : les pages caviardées ne contiennent plus de texte et les termes recherchés ont disparu. Rien n\'est enregistré si un contrôle échoue.';

  @override
  String organizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Appliquer et exporter ($count pages)', one: 'Appliquer et exporter ($count page)');
    return '$_temp0';
  }

  @override
  String get organizeAddFiles => 'Ajouter des fichiers / fusionner';

  @override
  String get organizeInsertBlank => 'Insérer une page vierge';

  @override
  String get organizeRotateAll => 'Tout pivoter';

  @override
  String organizeSelectedOf(int count, int total) {
    return '$count sur $total sélectionnées';
  }

  @override
  String get organizeBlankPage => 'Page vierge';

  @override
  String get organizeExtractShort => 'Extraire';

  @override
  String get tocOutline => 'Sommaire du document';

  @override
  String get tocPageBookmarks => 'Signets de page';

  @override
  String get tocOpenPage => 'Ouvrir cette page';

  @override
  String get tocExpandAll => 'Tout déplier';

  @override
  String get tocCollapseAll => 'Tout replier';

  @override
  String get tocNoMatch => 'Aucune entrée ne correspond à votre recherche.';

  @override
  String tocPageChip(int page) {
    return 'P. $page';
  }

  @override
  String get tocBookmarkPage => 'Ajouter un signet à cette page dans PDF NOVA';

  @override
  String get tocNoBookmarks =>
      'Aucun signet de page pour l\'instant. Ajoutez-en pendant la lecture ou avec l\'étoile à côté d\'une entrée du sommaire. Les signets restent dans PDF NOVA ; le sommaire est enregistré dans le PDF.';

  @override
  String get tocAddToOutline => 'Ajouter au sommaire';

  @override
  String tocEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count entrées', one: '1 entrée', zero: 'Aucune entrée');
    return '$_temp0';
  }

  @override
  String get tocAddShort => 'Entrée';

  @override
  String get tocSearchHint => 'Rechercher des titres ou des signets…';

  @override
  String get extractImagesEmbeddedTitle => 'Images intégrées, pas pages entières';

  @override
  String get extractImagesWholePages => 'Convertir plutôt des pages entières en images';

  @override
  String get extractImagesZoom => 'Agrandir';

  @override
  String extractImagesPage(int page) {
    return 'Page $page';
  }

  @override
  String extractImagesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exporter $count images', one: 'Exporter 1 image', zero: 'Sélectionnez des images à exporter');
    return '$_temp0';
  }

  @override
  String extractImagesSelected(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images sélectionnées • $size', one: '1 image sélectionnée • $size');
    return '$_temp0';
  }

  @override
  String get extractImagesScanning => 'Recherche des images…';

  @override
  String extractImagesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images trouvées', one: '1 image trouvée', zero: 'Aucune image');
    return '$_temp0';
  }

  @override
  String get extractImagesNoneBody => 'Ses pages ne contiennent que du texte et des dessins vectoriels. Pour obtenir des images des pages, convertissez-les en JPG ou PNG.';

  @override
  String extractImagesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images', one: '$count image');
    return '$_temp0';
  }

  @override
  String get extractImagesSettings => 'Paramètres d\'export';

  @override
  String get extractImagesFormat => 'Format';

  @override
  String get extractImagesOriginal => 'Original';

  @override
  String get extractImagesSkipSmall => 'Ignorer les très petites images';

  @override
  String get extractImagesSkipSmallSub => 'Espaceurs, puces et icônes de moins de 100 px';

  @override
  String extractImagesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count masquées', one: '$count masquée');
    return '$_temp0';
  }

  @override
  String get designScope => 'Appliquer à';

  @override
  String get designSkipFirst => 'Toutes sauf la couverture';

  @override
  String get designFirstOnly => 'Première page seulement';

  @override
  String get designCustomRange => 'Plage personnalisée';

  @override
  String get designType => 'Type';

  @override
  String get designTypeText => 'Texte';

  @override
  String get designTypeLogo => 'Logo';

  @override
  String get designPickLogo => 'Choisir une image de logo';

  @override
  String get designPickLogoSub => 'Un PNG avec transparence donne le meilleur résultat';

  @override
  String get designStampPresets => 'Tampons';

  @override
  String get designNewStamp => 'Texte du nouveau tampon';

  @override
  String get designLayout => 'Disposition';

  @override
  String get designSingle => 'Unique';

  @override
  String get designTiled => 'En mosaïque';

  @override
  String get designOrientation => 'Orientation';

  @override
  String get designDiagonal => 'Diagonale';

  @override
  String get designHorizontal => 'Horizontale';

  @override
  String get designTilt => 'Inclinaison';

  @override
  String get letterheadSource => 'Papier à en-tête ou arrière-plan';

  @override
  String get letterheadPdfSub => 'Première page d\'un PDF, placée derrière chaque page';

  @override
  String get letterheadImageSub => 'Une image (PNG ou JPEG), placée derrière chaque page';

  @override
  String get compareActive => 'Comparaison en cours';

  @override
  String get compareSwap => 'Inverser';

  @override
  String get compareExport => 'Exporter le rapport (PDF / résumé)';

  @override
  String comparePageCounts(int a, int b) {
    return 'Nombre de pages différent : $a contre $b';
  }

  @override
  String get compareListView => 'Liste';

  @override
  String get comparePageMap => 'Carte des pages';

  @override
  String get compareFilterAll => 'Toutes';

  @override
  String get compareFilterAdded => 'Ajouts';

  @override
  String get compareFilterRemoved => 'Suppressions';

  @override
  String get compareBoth => 'Les deux';

  @override
  String get compareOnePdfOnly => 'Dans un seul PDF';

  @override
  String get compareUnchanged => 'inchangée';

  @override
  String comparePagesAnalyzed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages analysées', one: '$count page analysée');
    return '$_temp0';
  }

  @override
  String get compareScopeTitle => 'Ce qui est comparé';

  @override
  String get compareScopeBody =>
      'Le texte de chaque page mot à mot, les pages présentes dans un seul fichier, les tailles de page et les propriétés du document. Avec « Ignorer espaces et mise en forme », les mots coupés en fin de ligne et les guillemets ou tirets typographiques ne comptent pas comme des modifications. Les images et les couleurs ne sont pas comparées.';

  @override
  String get extractTabReceipts => 'Reçus et factures';

  @override
  String get extractTabTables => 'Tableaux de données';

  @override
  String get tablesEditCell => 'Modifier la cellule';

  @override
  String get tablesHintEdit =>
      'Les tableaux sont détectés d\'après l\'alignement du texte : vérifiez-les. Touchez le titre d\'un tableau pour l\'inclure ou l\'exclure, touchez une cellule pour la corriger.';

  @override
  String get tablesAddRow => 'Ajouter une ligne';

  @override
  String get tablesOutput => 'Format de sortie';

  @override
  String get tablesCsv => 'Valeurs séparées par des virgules (.csv)';

  @override
  String get tablesCsvSub => 'Un fichier par tableau, s\'ouvre partout';

  @override
  String get tablesXlsx => 'Microsoft Excel (.xlsx)';

  @override
  String get tablesXlsxSub => 'Un classeur, une feuille par tableau ; montants enregistrés comme nombres';

  @override
  String tablesExportXlsx(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exporter $count tableaux vers Excel', one: 'Exporter 1 tableau vers Excel', zero: 'Sélectionnez des tableaux à exporter');
    return '$_temp0';
  }

  @override
  String get receiptExportXlsx => 'Exporter vers Excel (.xlsx)';

  @override
  String get receiptExtracted => 'Champs extraits';

  @override
  String receiptFieldsFound(int count, int total) {
    return '$count champs trouvés sur $total';
  }

  @override
  String get repairChecking => 'Vérification…';

  @override
  String get repairUnreadable => 'Illisible';

  @override
  String get repairHealthy => 'Aucun dommage';

  @override
  String get repairIssues => 'Problèmes détectés';

  @override
  String get repairDiagnostics => 'Contrôle de la structure';

  @override
  String get repairDiagnosticsSub => 'Ce que PDF NOVA peut lire dans ce fichier, vérifié sur cet appareil';

  @override
  String get repairHeader => 'En-tête PDF';

  @override
  String get repairEof => 'Marqueur de fin de fichier';

  @override
  String get repairEngine => 'S\'ouvre dans le moteur de réparation';

  @override
  String get repairStrict => 'Analyseur strict';

  @override
  String get repairMissing => 'Absent';

  @override
  String get repairFound => 'Présent';

  @override
  String get repairFailed => 'Échec';

  @override
  String get repairOk => 'Lisible';

  @override
  String get repairCantTitle => 'Ce fichier ne peut pas être réparé ici';

  @override
  String get repairCantBody =>
      'Le moteur de PDF NOVA ne parvient pas du tout à l\'ouvrir : il n\'y a rien à reconstruire. Le fichier est peut-être tronqué, n\'est pas un PDF ou est trop endommagé pour une réparation sur l\'appareil. Essayez d\'en obtenir une nouvelle copie.';

  @override
  String get repairHealthyTitle => 'Ce PDF semble sain';

  @override
  String get repairHealthyBody => 'Aucun dommage structurel n\'a été trouvé. Le reconstruire quand même réécrit sa structure, ce qui peut aider les apps qui refusent encore de l\'ouvrir.';

  @override
  String get repairMode => 'Mode de reconstruction';

  @override
  String get repairRebuild => 'Reconstruire la structure';

  @override
  String get repairRebuildSub => 'Réécrit la table des références et l’arborescence des pages dans un nouveau fichier. Conserve le texte, les images et la qualité vectorielle.';

  @override
  String get repairRaster => 'Reconstruire les pages en images';

  @override
  String get repairRasterSub =>
      'Redessine chaque page encore affichable sous forme d\'image. Pour un contenu graphique très endommagé ; le texte n\'est plus sélectionnable et les pages en échec sont ignorées.';

  @override
  String get repairText => 'Récupérer le texte seulement';

  @override
  String get repairTextSub => 'Récupère le texte lisible dans un nouveau PDF simple. La mise en page et les images sont perdues.';

  @override
  String get repairVerifying => 'Vérification du fichier réparé…';

  @override
  String get repairLocal => 'Réparé sur cet appareil ; le fichier n\'est jamais envoyé. L\'original reste intact.';

  @override
  String get webAddress => 'Adresse web';

  @override
  String get webLayout => 'Mise en page';

  @override
  String get webOrientation => 'Orientation';

  @override
  String get webPortrait => 'Portrait';

  @override
  String get webLandscape => 'Paysage';

  @override
  String get webMargins => 'Marges';

  @override
  String get webMarginsSub => 'Environ 1,3 cm autour de la page ; désactivé pour aller jusqu\'aux bords';

  @override
  String get webStampSource => 'Ajouter l\'adresse source et la date';

  @override
  String get webStampSourceSub => 'Petite ligne en bas de chaque page';

  @override
  String get webPrivacyTitle => 'Chargée par votre téléphone';

  @override
  String get webLimitsTitle => 'Ce qui est capturé';

  @override
  String get convertTabFromPdf => 'PDF vers autres formats';

  @override
  String get convertTabToPdf => 'Documents vers PDF';

  @override
  String convertAccepted(String formats) {
    return 'Acceptés : $formats';
  }

  @override
  String get convertOfficeFormats => 'Formats Office';

  @override
  String get convertWord => 'Word (.docx)';

  @override
  String get convertWordSub => 'Texte et mise en page, modifiables dans Word';

  @override
  String get convertExcel => 'Excel (.xlsx)';

  @override
  String get convertExcelSub => 'Tableaux et texte en cellules de tableur';

  @override
  String get convertPowerPoint => 'PowerPoint (.pptx)';

  @override
  String get convertPowerPointSub => 'Chaque page en diapositive';

  @override
  String get convertOtherTools => 'Autres conversions';

  @override
  String get convertImages => 'Images (JPG / PNG)';

  @override
  String get convertImagesSub => 'Chaque page en image';

  @override
  String get convertCsv => 'Tableaux vers CSV / Excel';

  @override
  String get convertCsvSub => 'Tableaux détectés, modifiables avant l\'export';

  @override
  String get convertPickFirst => 'Choisissez d\'abord un PDF';

  @override
  String get readPlaying => 'Lecture';

  @override
  String get readPaused => 'En pause';

  @override
  String readMinutesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Environ $count min restantes sur cette page',
      one: 'Environ 1 min restante sur cette page',
      zero: 'Moins d’une minute restante sur cette page',
    );
    return '$_temp0';
  }

  @override
  String readSleepAt(String time) {
    return 'S\'arrête à $time';
  }

  @override
  String get readTapHint => 'Touchez une phrase de la page pour lire à partir de là';

  @override
  String get readVoice => 'Voix';

  @override
  String get readNoVoices => 'Aucune voix trouvée pour cette langue. Installez-en une dans Paramètres Android → Synthèse vocale.';

  @override
  String get readVoiceSpeed => 'Voix et vitesse';

  @override
  String get readPitch => 'Hauteur';

  @override
  String get readVoiceDefault => 'Voix par défaut';

  @override
  String get readSleepOff => 'Pas de minuterie';

  @override
  String readSleepMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get formsTabFill => 'Remplir';

  @override
  String get formsTabBuild => 'Créateur de formulaire';

  @override
  String formsCompleted(int done, int total) {
    return '$done champs remplis sur $total';
  }

  @override
  String get formsJumpEmpty => 'Champ vide suivant';

  @override
  String get formsSignTitle => 'Signer ce document';

  @override
  String get formsSignSub => 'Les champs de signature se signent dans Signer un PDF (signature dessinée, saisie ou en image)';

  @override
  String get formFieldDropdown => 'Liste déroulante';

  @override
  String get formDropdownOptions => 'Choix de la liste';

  @override
  String get formDropdownOptionsHint => 'Oui, Non, Peut-être';

  @override
  String get formRename => 'Renommer';

  @override
  String get studyReading => 'Lecture…';

  @override
  String get studyTextReady => 'Texte prêt';

  @override
  String get studyHowMany => 'Combien';

  @override
  String get studyShuffle => 'Mélanger';

  @override
  String get studyExportAnki => 'Paquet Anki (CSV)';

  @override
  String get studyExportPdf => 'Exporter en PDF';

  @override
  String studyCardsRated(int done, int total) {
    return '$done cartes évaluées sur $total';
  }

  @override
  String studyMastery(int percent) {
    return 'Maîtrise $percent %';
  }

  @override
  String get studyHard => 'Difficile';

  @override
  String get studyGood => 'Bien';

  @override
  String get studyMastered => 'Maîtrisée';

  @override
  String get translateSingle => 'Un document';

  @override
  String get translateAcross => 'Plusieurs documents';

  @override
  String get translateWhat => 'Que traduire';

  @override
  String get translateFromAuto => 'Source : détectée';

  @override
  String get translateOnly => 'Traduction';

  @override
  String get translateSideBySide => 'Côte à côte';

  @override
  String get translateOriginal => 'Original';

  @override
  String get translateSaveBilingual => 'Enregistrer un PDF bilingue';

  @override
  String get translateLayoutNote => 'Les PDF enregistrés contiennent uniquement le texte ; la mise en page d\'origine n\'est pas conservée.';

  @override
  String get findWholeWord => 'Mot entier';

  @override
  String get replaceCaseAsTyped => 'Tel que saisi';

  @override
  String get replaceCaseMatch => 'Garder la casse';

  @override
  String get replaceCaseUpper => 'MAJUSCULES';

  @override
  String get replaceCaseTitle => 'Majuscule Initiale';

  @override
  String get findOptions => 'Paramètres de recherche';

  @override
  String get findPagePreview => 'Aperçu de la page';

  @override
  String get findPrev => 'Résultat précédent';

  @override
  String get findNext => 'Résultat suivant';

  @override
  String findMatchOf(int n, int total) {
    return 'Résultat $n sur $total';
  }

  @override
  String get findShowOriginal => 'Original surligné';

  @override
  String get findShowReplaced => 'Aperçu remplacé';

  @override
  String get replaceScope => 'Portée du remplacement';

  @override
  String get replaceScopeAll => 'Remplacer tous les résultats';

  @override
  String get replaceScopeCurrent => 'Remplacer ce résultat seulement';

  @override
  String get replaceScopePages => 'Pages choisies seulement';

  @override
  String get replaceScopePagesSub => 'Plage personnalisée, ex. 1-5, 12';

  @override
  String get findByPage => 'Occurrences par page';

  @override
  String findPageMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count résultats', one: '$count résultat');
    return '$_temp0';
  }

  @override
  String replaceConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Remplacer $count occurrences ?', one: 'Remplacer $count occurrence ?');
    return '$_temp0';
  }

  @override
  String replaceConfirmBody(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Sur $pages pages d\'une nouvelle copie. L\'original reste inchangé.',
      one: 'Sur $pages page d\'une nouvelle copie. L\'original reste inchangé.',
    );
    return '$_temp0';
  }

  @override
  String get replaceConfirmAction => 'Remplacer';

  @override
  String replaceActionAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Tout remplacer ($count occurrences)', one: 'Remplacer 1 occurrence', zero: 'Rien à remplacer');
    return '$_temp0';
  }

  @override
  String get replaceActionCurrent => 'Remplacer ce résultat';

  @override
  String replaceActionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Remplacer $count occurrences', one: 'Remplacer 1 occurrence', zero: 'Aucun résultat sur ces pages');
    return '$_temp0';
  }

  @override
  String get insertNew => 'Nouveau';

  @override
  String insertResult(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages insérées • $total pages au total', one: '1 page insérée • $total pages au total');
    return '$_temp0';
  }

  @override
  String get insertResultScan => 'Les pages que vous numérisez sont insérées ici.';

  @override
  String insertActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Insérer $count pages', one: 'Insérer 1 page', zero: 'Insérer des pages');
    return '$_temp0';
  }

  @override
  String get insertImages => 'Photos';

  @override
  String get insertChooseImages => 'Choisir des photos';

  @override
  String insertImagesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count photos sélectionnées', one: '$count photo sélectionnée');
    return '$_temp0';
  }

  @override
  String get insertImagesSub => 'Chaque photo devient une page A4 (JPG, PNG, WEBP ; la transparence passe sur fond blanc).';

  @override
  String get insertPlain => 'Unie';

  @override
  String get insertLined => 'Lignée';

  @override
  String get insertGrid => 'Quadrillée';

  @override
  String get insertBefore => 'Avant la page…';

  @override
  String get insertAfter => 'Après la page…';

  @override
  String get insertAtEnd => 'À la fin';

  @override
  String get insertOrder => 'Ordre obtenu';

  @override
  String blankFoundShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages blanches probables', one: '1 page blanche probable', zero: 'Aucune page blanche');
    return '$_temp0';
  }

  @override
  String get blankMarkedRemove => 'Supprimer';

  @override
  String get blankKeep => 'Garder';

  @override
  String blankInk(String percent) {
    return 'Encre $percent %';
  }

  @override
  String get blankSensitivity => 'Sensibilité de détection';

  @override
  String get blankStrict => 'Stricte';

  @override
  String get blankStrictSub => 'Seulement les pages sans aucune encre ni texte.';

  @override
  String get blankSmart => 'Intelligente';

  @override
  String get blankSmartSub => 'Ignore les poussières du scanner, les trous d\'agrafe et la légère transparence du verso.';

  @override
  String get blankAggressive => 'Agressive';

  @override
  String get blankAggressiveSub => 'Signale aussi les pages avec seulement un en-tête, une ligne de pied de page ou un numéro.';

  @override
  String get blankCandidates => 'Pages détectées';

  @override
  String get blankKeepAll => 'Tout garder';

  @override
  String get blankRemoveAll => 'Tout supprimer';

  @override
  String get blankReviewHint => 'Rien n\'est supprimé avant d\'appliquer. Touchez une page pour la garder ou la supprimer.';

  @override
  String get blankImpact => 'Résultat';

  @override
  String blankImpactBody(int removed, int total, int left) {
    return '$removed pages supprimées sur $total • $left pages restantes';
  }

  @override
  String get blankSaveRemoved => 'Enregistrer aussi les pages supprimées';

  @override
  String get blankSaveRemovedSub => 'Dans un PDF séparé, pour vos archives.';

  @override
  String get recolorPreview => 'Aperçu';

  @override
  String get recolorCompare => 'Comparer avec l\'original';

  @override
  String get recolorMode => 'Mode de conversion';

  @override
  String get recolorGraySub => 'Dégradés de gris doux pour photos, graphiques et illustrations.';

  @override
  String get recolorBwSub => 'Encre noire nette sur papier blanc. Adaptatif : le texte pâle et les signatures sont conservés.';

  @override
  String get recolorAuto => 'Document auto';

  @override
  String get recolorAutoSub => 'Blanchit le papier et fonce l\'encre en gardant les nuances de gris. Idéal pour les scans et photos de pages.';

  @override
  String get recolorFineTune => 'Réglages fins';

  @override
  String get recolorReset => 'Réinitialiser';

  @override
  String get recolorContrast => 'Contraste';

  @override
  String get recolorBrightness => 'Luminosité';

  @override
  String get recolorThreshold => 'Seuil noir et blanc';

  @override
  String get recolorLighter => 'Plus clair';

  @override
  String get recolorDarker => 'Plus foncé (garde les traces pâles)';

  @override
  String get recolorBalanced => 'Équilibré';

  @override
  String get recolorNoteTitle => 'Recherchable et prêt à imprimer';

  @override
  String get resizeOriginal => 'Taille d\'origine';

  @override
  String get resizeFrom => 'De';

  @override
  String get resizeTo => 'À';

  @override
  String get resizeCustom => 'Personnalisé';

  @override
  String get resizeWidth => 'Largeur';

  @override
  String get resizeHeight => 'Hauteur';

  @override
  String get resizeCustomRange => 'Entre 20 et 2000 mm';

  @override
  String get resizeAsPage => 'Comme chaque page';

  @override
  String get resizeScaling => 'Mise à l’échelle du contenu';

  @override
  String get resizeFit => 'Ajuster';

  @override
  String get resizeFitSub => 'Garde les proportions ; des marges blanches équilibrent le reste.';

  @override
  String get resizeFill => 'Étirer pour remplir';

  @override
  String get resizeFillSub => 'Remplit la feuille d\'un bord à l\'autre ; le contenu peut paraître étiré.';

  @override
  String get resizeCenter => 'Garder 100 % et centrer';

  @override
  String get resizeCenterSub => 'Sans mise à l\'échelle : de l\'espace est ajouté, ou les bords sont coupés.';

  @override
  String get splitMethod => 'Méthode de division';

  @override
  String get splitBookmarks => 'Aux signets de chapitre';

  @override
  String get splitNoChapters => 'Aucun chapitre où diviser';

  @override
  String get splitNoChaptersBody => 'Ce PDF a moins de deux signets de premier niveau. Ajoutez-en dans Table des matières, ou divisez par plages de pages.';

  @override
  String get splitNamePrefix => 'Nom des fichiers';

  @override
  String get splitPageMap => 'Carte des pages';

  @override
  String splitPartShort(int n) {
    return 'Partie $n';
  }

  @override
  String cropApplyN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Rogner $count pages', one: 'Rogner 1 page', zero: 'Choisissez les pages à rogner');
    return '$_temp0';
  }

  @override
  String cropConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Rogner $count pages ?', one: 'Rogner $count page ?');
    return '$_temp0';
  }

  @override
  String get cropNoContent => 'Aucun contenu trouvé sur cette page.';

  @override
  String get cropAspect => 'Proportions';

  @override
  String get cropFreeform => 'Libre';

  @override
  String get cropSquare => 'Carré 1:1';

  @override
  String get cropSnap => 'Ajuster au contenu';

  @override
  String get cropMargins => 'Marges';

  @override
  String get cropLinked => 'Liées';

  @override
  String get cropUnlinked => 'Par côté';

  @override
  String get cropTop => 'Haut';

  @override
  String get cropBottom => 'Bas';

  @override
  String get cropLeft => 'Gauche';

  @override
  String get cropRight => 'Droite';

  @override
  String get cropScope => 'Appliquer à';

  @override
  String get cropOdd => 'Pages impaires';

  @override
  String get cropEven => 'Pages paires';

  @override
  String metaExifCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos contiennent encore des données EXIF',
      one: '1 photo contient encore des données EXIF',
      zero: 'Aucune photo ne contient de données EXIF',
    );
    return '$_temp0';
  }

  @override
  String metaActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Supprimer $count éléments', one: 'Supprimer 1 élément', zero: 'Rien de sélectionné');
    return '$_temp0';
  }

  @override
  String metaFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count éléments trouvés', one: '1 élément trouvé', zero: 'Rien trouvé');
    return '$_temp0';
  }

  @override
  String get metaPresets => 'Préréglages';

  @override
  String get metaPresetAll => 'Tout supprimer';

  @override
  String get metaPresetKeepTitle => 'Garder titre et auteur';

  @override
  String get metaCreatedNote => 'La date de création d\'un PDF ne peut pas être supprimée ; si elle est cochée, elle est remise au 1er janvier 1970.';

  @override
  String get metaExif => 'Données EXIF des photos';

  @override
  String get metaExifNone => 'Aucune photo intégrée ne contient de données EXIF.';

  @override
  String metaExifStrip(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Supprimer l’EXIF de $count photos', one: 'Supprimer l’EXIF de $count photo');
    return '$_temp0';
  }

  @override
  String get metaExifStripSub => 'Modèle d\'appareil, position GPS et heure de prise de vue. Les photos sont réintégrées sans ces données ; le fichier peut grossir.';

  @override
  String get metaVerifyTitle => 'Vérifié après nettoyage';

  @override
  String editPageItems(int count) {
    return 'Sur cette page ($count)';
  }

  @override
  String get editPageItemsNone => 'Rien n\'a encore été ajouté sur cette page.';

  @override
  String get editPageItemsTip => 'Éléments de la page';

  @override
  String get annFlattenOnSave => 'Aplatir les annotations à l\'enregistrement';

  @override
  String get annFlattenOnSaveSub => 'Elles sont fondues dans la page : impossible de les modifier ou supprimer ensuite.';

  @override
  String get editUseRedact => 'Caviarder';

  @override
  String get editCoverColor => 'Couleur du cache';

  @override
  String get editSwapImage => 'Remplacer l\'image';

  @override
  String get editImageAspectHint => 'Les poignées des coins gardent les proportions.';

  @override
  String get coverWhite => 'Blanc';

  @override
  String get coverPaper => 'Papier';

  @override
  String get coverGray => 'Gris clair';

  @override
  String get coverBlack => 'Noir';

  @override
  String get linkCantOpen => 'Ce lien ne peut pas être ouvert sur ce téléphone.';

  @override
  String linkPageLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count liens sur cette page', one: '1 lien sur cette page', zero: 'Aucun lien sur cette page');
    return '$_temp0';
  }

  @override
  String get linkVisibleFrame => 'Cadre visible';

  @override
  String get linkNew => 'Nouveau';

  @override
  String get linkEdited => 'Modifié';

  @override
  String get linkExisting => 'Déjà dans le PDF';

  @override
  String get linkTest => 'Tester le lien';

  @override
  String get duplexOrderTitle => 'Comment avez-vous retourné la pile ?';

  @override
  String get duplexOrderBody => 'Les versos sont placés après leurs rectos automatiquement. Indiquez comment la pile a été retournée pour qu’ils tombent sur les bonnes feuilles.';

  @override
  String get duplexSameOrder => 'Même ordre';

  @override
  String get duplexSameOrderSub => 'Tournée comme une page de livre : la feuille 1 est dessus, versos 2, 4, 6…';

  @override
  String get duplexReverseOrder => 'Ordre inversé';

  @override
  String get duplexReverseOrderSub => 'Retournée bout à bout : la dernière feuille est dessus, versos …6, 4, 2.';

  @override
  String get duplexReviewHint => 'Rectos et versos sont intercalés. Pages dans le mauvais ordre ?';

  @override
  String get duplexFixOrder => 'Inverser les versos';

  @override
  String get duplexFixed => 'Les versos ont été remis dans l\'autre ordre.';

  @override
  String get scanSpeedCareful => 'Prudent';

  @override
  String get scanSpeedBalanced => 'Équilibré';

  @override
  String get scanSpeedFast => 'Rapide';

  @override
  String get scanIdCard => 'Carte d\'identité • 2 faces';

  @override
  String get scanIdPassport => 'Page de passeport';

  @override
  String get aiSearchAll => 'Chercher dans tous les PDF';

  @override
  String get aiSearchAllHint => 'Mot ou expression';

  @override
  String get aiSearchAllAction => 'Chercher';

  @override
  String get aiCompareDocs => 'Comparer les documents';

  @override
  String get aiConflicts => 'Trouver les contradictions';

  @override
  String get aiCommonPoints => 'Points communs';

  @override
  String get aiPromptCompare => 'Compare ces documents : liste leurs principales ressemblances et différences, en citant le document et la page pour chaque point.';

  @override
  String get aiPromptConflicts =>
      'Où ces documents se contredisent-ils ou diffèrent-ils ? Compare obligations, plafonds de responsabilité, montants, dates et délais, en indiquant quel document dit quoi.';

  @override
  String get aiPromptCommon => 'Qu\'ont ces documents en commun ? Liste les points partagés avec les références de document et de page.';

  @override
  String get aiCorpusTitle => 'Documents de cette discussion';

  @override
  String aiCorpusMeta(int docs, int pages) {
    String _temp0 = intl.Intl.pluralLogic(docs, locale: localeName, other: '$docs PDF • $pages pages', one: '1 PDF • $pages pages');
    return '$_temp0';
  }

  @override
  String get aiAddPdf => 'Ajouter un PDF';

  @override
  String get hfMarginTight => 'Serrée';

  @override
  String get hfMarginStandard => 'Standard';

  @override
  String get hfMarginSpacious => 'Large';

  @override
  String get hfDividerHeader => 'Ligne sous l\'en-tête';

  @override
  String get hfDividerFooter => 'Ligne au-dessus du pied de page';

  @override
  String get hfDividerSub => 'Un filet fin de la couleur du texte, sur chaque page qui reçoit un en-tête ou un pied de page';

  @override
  String get hfDateFormat => 'Format de date';

  @override
  String get pnTypeface => 'Police';

  @override
  String get pnMargin => 'Distance au bord';

  @override
  String get p2iJpgSub => 'Fichiers plus légers, idéal pour les photos et le partage';

  @override
  String get p2iPngSub => 'Sans perte, texte et traits nets';

  @override
  String get p2iScreenSub => 'Téléphones et écrans, fichiers les plus légers';

  @override
  String get p2iStandardSub => 'Net sur tout écran, taille équilibrée';

  @override
  String get p2iPrintSub => 'Qualité impression, fichiers lourds';

  @override
  String get p2iGray => 'Niveaux de gris';

  @override
  String get p2iGraySub => 'Images en noir et blanc, fichiers plus légers';

  @override
  String get p2iTapHint => 'Ou touchez les pages ci-dessous';

  @override
  String get p2iDestination => 'Destination';

  @override
  String get p2iDestinationSub => 'Aussi dans la bibliothèque PDF NOVA. Touchez pour changer de dossier';

  @override
  String get convertPageScope => 'Pages à convertir';

  @override
  String get convertEngine => 'Moteur de conversion';

  @override
  String get convertEngineLocalSub => 'Sur ce téléphone, rien n\'est envoyé. Les pages scannées passent par l\'OCR sur l\'appareil';

  @override
  String get convertEngineLocalNone => 'Indisponible sur cet appareil pour ce format';

  @override
  String get convertEngineCloudSub => 'Mise en page plus fidèle. Le fichier est envoyé après votre accord';

  @override
  String get convertEngineCloudNone => 'PDF NOVA Cloud n\'est pas configuré dans cette version';

  @override
  String get ocrSource => 'Source';

  @override
  String get ocrPhotos => 'Photos';

  @override
  String get ocrPhotosSub => 'Choisir des images JPG ou PNG à lire à la place';

  @override
  String ocrPhotosPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count photos sélectionnées. Touchez pour changer', one: '$count photo sélectionnée. Touchez pour changer');
    return '$_temp0';
  }

  @override
  String ocrPhotoN(int n) {
    return 'Photo $n';
  }

  @override
  String ocrTextStats(int words, int parts) {
    String _temp0 = intl.Intl.pluralLogic(parts, locale: localeName, other: '$parts pages', one: '$parts page');
    return '$words mots sur $_temp0';
  }

  @override
  String get ocrSearchHint => 'Rechercher dans le texte reconnu';

  @override
  String ocrMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count résultats', one: '1 résultat', zero: 'Aucun résultat');
    return '$_temp0';
  }

  @override
  String get aiTasksWithDeadline => 'Avec échéance';

  @override
  String get aiTasksWithAmount => 'Avec montant';

  @override
  String get aiTasksUnassigned => 'Sans responsable';

  @override
  String get aiTasksExportCsv => 'Exporter en CSV';

  @override
  String aiTasksExportCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count dates à l\'agenda (.ics)',
      one: 'Ajouter 1 date à l\'agenda (.ics)',
      zero: 'Calendrier (.ics) : aucune date',
    );
    return '$_temp0';
  }

  @override
  String get aiTasksFileName => 'Tâches';

  @override
  String get aiTaskTask => 'Tâche';

  @override
  String get aiSourcePages => 'Pages sources';

  @override
  String get aiSaveAsPdf => 'Enregistrer en PDF';

  @override
  String get aiSummaryFileName => 'Résumé';

  @override
  String studyAllDocs(int count) {
    return '$count documents';
  }

  @override
  String get studyAddPdf => 'Ajouter un PDF';

  @override
  String get studyAskAcross => 'Interroger ces documents';

  @override
  String get studyAskDoc => 'Interroger ce PDF';

  @override
  String get aiStudyThese => 'Réviser et quiz';

  @override
  String get readingPrefs => 'Préférences de lecture';

  @override
  String get readingPaper => 'Palette de papier';

  @override
  String get readingDay => 'Jour';

  @override
  String get readingSepia => 'Sépia';

  @override
  String get readingDusk => 'Crépuscule';

  @override
  String get readingOled => 'OLED';

  @override
  String get readingReflow => 'Texte recomposé';

  @override
  String get readingReflowSub => 'Affiche le texte de la page adapté à votre écran. Le PDF lui-même n\'est pas modifié';

  @override
  String get readingTextSize => 'Taille du texte';

  @override
  String get readingLineSpacing => 'Interligne';

  @override
  String get readingNoText => 'Aucun texte sur cette page (c\'est peut-être un scan). Désactivez la recomposition pour voir la page d\'origine.';

  @override
  String get translateScopePages => 'Pages';

  @override
  String get translateOutputText => 'Ceci est un texte traduit, pas une copie traduite du PDF.';

  @override
  String get editFont => 'Police';

  @override
  String get editStyle => 'Style';

  @override
  String get editChangeText => 'Modifier le texte';

  @override
  String get toolCreatePdf => 'Créer un PDF';

  @override
  String get toolCreatePdfSub => 'Des PDF professionnels à partir de modèles prêts à l’emploi';

  @override
  String get settingsBackground => 'Arrière-plan';

  @override
  String get settingsBackgroundSub => 'Écrans de l’app, pas les documents';

  @override
  String get bgStandard => 'Par défaut';

  @override
  String get bgLavender => 'Lavande';

  @override
  String get bgMist => 'Bleu brume';

  @override
  String get bgPearl => 'Perle';

  @override
  String get bgLinen => 'Lin';

  @override
  String get bgBlush => 'Rose poudré';

  @override
  String get bgGradient => 'Crépuscule';

  @override
  String get tplTitle => 'Modèles de documents';

  @override
  String get tplAllTemplates => 'Tous les modèles';

  @override
  String get tplSubtitle => 'Des mises en page prêtes à imprimer, à remplir puis exporter en PDF.';

  @override
  String get tplSearchHint => 'Rechercher CV, factures, lettres…';

  @override
  String get tplFreeFilter => 'Gratuits';

  @override
  String get tplFree => 'GRATUIT';

  @override
  String get tplNoResults => 'Aucun modèle trouvé';

  @override
  String get tplNoResultsBody => 'Essayez un autre mot ou parcourez toutes les catégories.';

  @override
  String get tplResetFilters => 'Réinitialiser les filtres';

  @override
  String get tplBlank => 'Document vierge';

  @override
  String get tplBlankSub => 'Partir d’un texte vide plutôt que d’un modèle';

  @override
  String get tplProTitle => 'Modèle Pro';

  @override
  String get tplProBody => 'Ce modèle fait partie de PDF NOVA Pro. Des modèles gratuits restent disponibles dans chaque catégorie.';

  @override
  String get tplUpgrade => 'Passer à Pro';

  @override
  String get tplFormatA4 => 'A4 · PDF vectoriel';

  @override
  String tplEditableFields(int count) {
    return '$count champs modifiables';
  }

  @override
  String get tplSampleNote => 'L’aperçu montre un exemple. Vous le remplacez champ par champ à l’étape suivante.';

  @override
  String get tplUse => 'Utiliser ce modèle';

  @override
  String get tplProIncluded => 'Inclus avec PDF NOVA Pro';

  @override
  String get tplExport => 'Exporter en PDF';

  @override
  String get tplHidePreview => 'Masquer l’aperçu';

  @override
  String get tplShowPreview => 'Afficher l’aperçu';

  @override
  String get tplHintList => 'Un élément par ligne';

  @override
  String get tplHintRows => 'Une ligne chacun : Description | Qté | Prix';

  @override
  String get tplHintFigures => 'Une ligne chacun : Libellé | Valeur';

  @override
  String get tplHintEntries => 'Une ligne vide entre les entrées ; la première ligne de chacune sert de titre';

  @override
  String get tplCatCv => 'CV';

  @override
  String get tplCatBusiness => 'Affaires';

  @override
  String get tplCatInvoice => 'Facture';

  @override
  String get tplCatLetter => 'Lettre';

  @override
  String get tplCatPlanner => 'Planning';

  @override
  String get tplCatReport => 'Rapport';

  @override
  String get tplCatForms => 'Formulaires';

  @override
  String get tplCatEducation => 'Éducation';

  @override
  String get tplCatPersonal => 'Personnel';

  @override
  String get tplCatChecklist => 'Liste de contrôle';

  @override
  String get tplInvoiceWord => 'FACTURE';

  @override
  String get tplDescription => 'Description';

  @override
  String get tplQty => 'Qté';

  @override
  String get tplPrice => 'Prix';

  @override
  String get tplAmount => 'Montant';

  @override
  String get tplSubtotal => 'Sous-total';

  @override
  String get tplTax => 'TVA';

  @override
  String get tplTotal => 'Total dû';

  @override
  String get tplPreparedFor => 'Préparé pour';

  @override
  String get filesCloudDrives => 'Stockage cloud';

  @override
  String get cloudManage => 'Gérer';

  @override
  String get cloudTitle => 'Stockage cloud';

  @override
  String get cloudSubGoogle => 'Fichiers personnels et Workspace';

  @override
  String get cloudSubDropbox => 'Dossiers et liens partagés';

  @override
  String get cloudSubOneDrive => 'Personnel et Microsoft 365';

  @override
  String get cloudSubSharePoint => 'Bibliothèques d’équipe';

  @override
  String get cloudProTitle => 'Le cloud est une fonction Pro';

  @override
  String get cloudProBody => 'Ouvrez et enregistrez vos PDF dans Google Drive, Dropbox, OneDrive et SharePoint avec PDF NOVA Pro. Votre bibliothèque locale reste gratuite.';

  @override
  String get cloudNotConfigured => 'Configuration requise';

  @override
  String cloudNotConfiguredBody(String drive) {
    return 'Cette version de PDF NOVA n’a pas de connexion $drive configurée : impossible de se connecter. Rien n’a été envoyé ; vos fichiers restent sur cet appareil.';
  }

  @override
  String cloudConnected(String drive, String account) {
    return '$drive connecté : $account';
  }

  @override
  String get cloudConnect => 'Connecter';

  @override
  String get cloudHeroTitle => 'Ouvrez et enregistrez partout';

  @override
  String get cloudHeroBody => 'Parcourez vos espaces cloud, ouvrez vos PDF et enregistrez les résultats, sans téléchargement manuel.';

  @override
  String get cloudProviders => 'Services cloud';

  @override
  String get cloudLocalFirst => 'Le local d’abord';

  @override
  String get cloudLocalFirstBody => 'Votre bibliothèque reste sur cet appareil. Un cloud n’est utilisé que pour les fichiers que vous choisissez.';

  @override
  String get tplFieldName => 'Nom complet';

  @override
  String get tplFieldJobTitle => 'Poste';

  @override
  String get tplFieldEmail => 'E-mail';

  @override
  String get tplFieldPhone => 'Téléphone';

  @override
  String get tplFieldLocation => 'Ville';

  @override
  String get tplFieldSummary => 'Synthèse';

  @override
  String get tplFieldExperience => 'Expérience';

  @override
  String get tplFieldEducation => 'Formation';

  @override
  String get tplFieldSkills => 'Compétences';

  @override
  String get tplFieldLanguages => 'Langues';

  @override
  String get tplFieldTitle => 'Titre';

  @override
  String get tplFieldCompany => 'Entreprise';

  @override
  String get tplFieldClient => 'Client';

  @override
  String get tplFieldDate => 'Date';

  @override
  String get tplFieldOverview => 'Présentation';

  @override
  String get tplFieldScope => 'Périmètre';

  @override
  String get tplFieldPricing => 'Tarifs';

  @override
  String get tplFieldCurrency => 'Symbole monétaire';

  @override
  String get tplFieldTerms => 'Conditions';

  @override
  String get tplFieldContact => 'Contact';

  @override
  String get tplFieldFrom => 'De';

  @override
  String get tplFieldBillTo => 'Facturer à';

  @override
  String get tplFieldInvoiceNo => 'N° de facture';

  @override
  String get tplFieldDueDate => 'Échéance';

  @override
  String get tplFieldItems => 'Articles';

  @override
  String get tplFieldTaxRate => 'Taux de TVA (%)';

  @override
  String get tplFieldNotes => 'Notes';

  @override
  String get tplFieldTo => 'À';

  @override
  String get tplFieldSubject => 'Objet';

  @override
  String get tplFieldBody => 'Lettre';

  @override
  String get tplFieldClosing => 'Formule de politesse';

  @override
  String get tplFieldSignature => 'Signature';

  @override
  String get tplFieldPeriod => 'Période';

  @override
  String get tplFieldGoals => 'Objectifs';

  @override
  String get tplFieldTasks => 'Tâches';

  @override
  String get tplFieldSubtitle => 'Sous-titre';

  @override
  String get tplFieldAuthor => 'Auteur';

  @override
  String get tplFieldFigures => 'Chiffres clés';

  @override
  String get tplFieldConclusion => 'Conclusion';

  @override
  String get tplFieldOrganization => 'Organisme';

  @override
  String get tplFieldIntro => 'Instructions';

  @override
  String get tplFieldFormFields => 'Champs du formulaire';

  @override
  String get tplFieldConsent => 'Consentement';

  @override
  String get tplFieldCourse => 'Matière';

  @override
  String get tplFieldGrade => 'Classe / niveau';

  @override
  String get tplFieldTeacher => 'Enseignant';

  @override
  String get tplFieldObjectives => 'Objectifs';

  @override
  String get tplFieldQuestions => 'Questions';

  @override
  String get tplFieldHighlights => 'Temps forts';

  @override
  String get tplFieldOwner => 'Responsable';

  @override
  String get tplFieldChecklist => 'Éléments de la liste';

  @override
  String get tplFieldProfile => 'Profil';

  @override
  String get settingsSecCloud => 'Stockage cloud et synchronisation';

  @override
  String get settingsCloudDrives => 'Espaces cloud connectés';

  @override
  String settingsDrivesConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count connectés', one: '1 connecté', zero: 'Aucun connecté');
    return '$_temp0';
  }

  @override
  String settingsLibraryUsage(String size, String free) {
    return 'Bibliothèque $size · $free libres sur cet appareil';
  }

  @override
  String get settingsSecSecurity => 'Sécurité et confidentialité';

  @override
  String get settingsLocalFirstBadge => 'Local d’abord';

  @override
  String get settingsOnDeviceOcr => 'OCR sur l’appareil';

  @override
  String get settingsPageFormat => 'Format de page par défaut';

  @override
  String get settingsPageFormatSub => 'Taille des PDF créés à partir de texte';

  @override
  String get settingsPageA4 => 'ISO A4 (210×297 mm)';

  @override
  String get settingsPageLetter => 'US Letter (8,5×11 po)';

  @override
  String get settingsCompressionSub => 'Niveau de départ de l’outil Compresser';

  @override
  String get settingsSecSupport => 'Assistance';

  @override
  String get settingsHelpSub => 'Guides et questions fréquentes';

  @override
  String get settingsQaBuild => 'Version QA · Pro débloqué';

  @override
  String get settingsStatLocal => 'Local';

  @override
  String get settingsStatCloudMode => 'Cloud';

  @override
  String get settingsStatProcessing => 'Traitement';

  @override
  String get toolsAllTools => 'Tous les outils';

  @override
  String get toolsNoResultsBody => 'Aucun outil ne correspond. Essayez « compresser », « fusionner » ou « scanner ».';

  @override
  String get toolsViewAll => 'Voir tous les outils';

  @override
  String get toolsSuggestTitle => 'Un outil manque ?';

  @override
  String get toolsSuggestBody => 'Dites-nous de quel outil ou flux vous avez besoin.';

  @override
  String get toolsSuggest => 'Suggérer';

  @override
  String get findRegexInvalid => 'Expression régulière invalide';

  @override
  String get findSearchParams => 'Paramètres de recherche';

  @override
  String get findRegex => 'Expression régulière';

  @override
  String get findIncludeComments => 'Inclure les commentaires';

  @override
  String get findCurrentOriginal => 'Actuel : original';

  @override
  String get findCurrentReplaced => 'Actuel : remplacé';

  @override
  String get replaceBatch => 'Traitement groupé';

  @override
  String get replaceRecommended => 'Recommandé';

  @override
  String get findBackupTitle => 'Enregistrer une nouvelle copie';

  @override
  String findCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occurrences dans les commentaires', one: '$count occurrence dans les commentaires');
    return '$_temp0';
  }

  @override
  String get findReviewEach => 'Revoir une à une';

  @override
  String get findIndexed => 'Indexé';

  @override
  String get woStudio => 'Studio de masquage';

  @override
  String get woApply => 'Appliquer et enregistrer';

  @override
  String get woLayerOnly => 'Masque visuel uniquement';

  @override
  String get woLayerBody => 'Les masques couvrent le contenu à l’écran et à l’impression, mais le texte et les données dessous ne sont pas supprimés.';

  @override
  String get woSwitchRedact => 'Passer au caviardage sécurisé';

  @override
  String get woVector => 'Vectoriel';

  @override
  String get woScan => 'Scan';

  @override
  String get woShowMasks => 'Afficher les masques';

  @override
  String get woHideMasks => 'Masquer pour comparer';

  @override
  String get woMaskingStyle => 'Style de masque';

  @override
  String get woDragToDraw => 'Faites glisser sur la page pour dessiner';

  @override
  String get woBox => 'Rectangle';

  @override
  String get woStrip => 'Bande de texte';

  @override
  String get woFreeform => 'Gomme libre';

  @override
  String get woSurface => 'Teinte du masque';

  @override
  String get woSampled => 'Échantillon';

  @override
  String get woEyedropper => 'Prélever la couleur de la page';

  @override
  String get woGrain => 'Imiter le grain du papier / du scan';

  @override
  String get woGrainSub => 'Ajoute un léger bruit pour fondre le masque dans les scans';

  @override
  String get woFeather => 'Adoucissement des bords';

  @override
  String woActive(int count) {
    return 'Masques sur la page ($count)';
  }

  @override
  String get woNewMask => 'Nouveau masque';

  @override
  String get woSelected => 'Sélectionné';

  @override
  String get woShowMask => 'Afficher le masque';

  @override
  String get woHideMask => 'Masquer (non appliqué)';

  @override
  String get woNoMasks => 'Aucun masque sur cette page. Faites glisser sur la page ou ajoutez un masque.';

  @override
  String get woZoomIn => 'Zoom avant';

  @override
  String get woZoomOut => 'Zoom arrière';

  @override
  String get woZoomFit => 'Ajuster la page';

  @override
  String get annAddNote => 'Ajouter une note à ce surlignage';

  @override
  String get annCallout => 'Bulle';

  @override
  String get annColAmber => 'Ambre';

  @override
  String get annColCoral => 'Rose corail';

  @override
  String get annColGreen => 'Vert';

  @override
  String get annColIndigo => 'Indigo';

  @override
  String get annColInk => 'Noir encre';

  @override
  String get annColLavender => 'Lavande';

  @override
  String get annColMint => 'Vert menthe';

  @override
  String get annColRed => 'Rouge';

  @override
  String get annColSky => 'Bleu ciel';

  @override
  String get annColYellow => 'Jaune fluo';

  @override
  String get annCustomColor => 'Couleur personnalisée';

  @override
  String get annErase => 'Effacer';

  @override
  String get annEraseHint => 'Touchez ou glissez sur une annotation pour la retirer. Annuler la rétablit.';

  @override
  String get annFilterAll => 'Toutes';

  @override
  String get annFilterMarks => 'Marques';

  @override
  String get annFilterNotes => 'Notes';

  @override
  String get annFlattenSave => 'Aplatir et enregistrer';

  @override
  String get annMultiply => 'Mode produit (Multiply)';

  @override
  String get annMultiplySub => 'Les traits de surligneur laissent voir le texte dessous';

  @override
  String get annPalm => 'Rejet de la paume';

  @override
  String get annPalmSub => 'Dès qu\'un stylet touche la page, seul le stylet dessine ; les doigts défilent et zooment';

  @override
  String get annSave => 'Enregistrer les annotations';

  @override
  String get annShapes => 'Formes';

  @override
  String get annStraighten => 'Redresser les formes';

  @override
  String get annStraightenSub => 'Transforme les rectangles, cercles et lignes dessinés à main levée en formes nettes';

  @override
  String get annStrokeWidth => 'Épaisseur du trait';

  @override
  String get annWidthBold => 'Trait épais';

  @override
  String get annWidthFine => 'Trait fin';

  @override
  String get annWidthHair => 'Très fin';

  @override
  String get annWidthStd => 'Trait standard';

  @override
  String annColorOf(String tool) {
    return 'Couleur : $tool';
  }

  @override
  String annOnPage(int count, int page) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count annotations sur la page $page', one: '1 annotation sur la page $page');
    return '$_temp0';
  }

  @override
  String get imgCrop => 'Recadrer';

  @override
  String imgZoom(int percent) {
    return 'Zoom : $percent %';
  }

  @override
  String get imgResetView => 'Réinitialiser la vue';

  @override
  String get imgStudio => 'Studio d’ajout d’image';

  @override
  String get imgEmbed => 'Aplatir et intégrer l’image';

  @override
  String get imgDiscard => 'Abandonner';

  @override
  String get imgDiscardTitle => 'Abandonner les images ?';

  @override
  String get imgDiscardBody => 'Les images placées seront retirées. Le PDF n’est pas modifié.';

  @override
  String imgActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images actives', one: '1 image active', zero: 'Aucune image sur cette page');
    return '$_temp0';
  }

  @override
  String get imgSnapOn => 'Magnétisme activé';

  @override
  String get imgSnapOff => 'Magnétisme désactivé';

  @override
  String get imgTapToEdit => 'Touchez une image sur la page pour la modifier.';

  @override
  String get imgSwap => 'Changer';

  @override
  String get imgCorners => 'Arrondi des coins';

  @override
  String get imgCircle => 'Cercle';

  @override
  String get imgSquare => 'Carré';

  @override
  String imgRounded(int points) {
    return 'Arrondi $points pt';
  }

  @override
  String get imgBorder => 'Bordure et contour';

  @override
  String get imgBorderNone => 'Sans bordure';

  @override
  String get imgBlend => 'Mode de fusion';

  @override
  String get imgBlendNormal => 'Normal';

  @override
  String get imgBlendMultiply => 'Produit';

  @override
  String get imgBlendDarken => 'Obscurcir';

  @override
  String get imgBlendScreen => 'Superposition claire';

  @override
  String get imgBlendOverlay => 'Incrustation';

  @override
  String get imgArrange => 'Disposition et alignement';

  @override
  String get imgToFront => 'Premier plan';

  @override
  String get imgToBack => 'Arrière-plan';

  @override
  String get imgAlignTop => 'Aligner en haut';

  @override
  String get imgAlignMiddle => 'Aligner au milieu';

  @override
  String get imgAlignBottom => 'Aligner en bas';

  @override
  String get imgCropReset => 'Image entière';

  @override
  String get linkActive => 'Actif';

  @override
  String get linkAppearance => 'Apparence à l’export';

  @override
  String get linkCanvas => 'Zones cliquables et placement';

  @override
  String get linkConfig => 'Configuration du lien';

  @override
  String get linkConfigSub => 'Destination de la zone';

  @override
  String get linkDeselect => 'Désélectionner';

  @override
  String get linkDestType => 'Type de destination';

  @override
  String get linkDiscardBody => 'Les nouveaux liens sont retirés et les liens modifiés reviennent à leur état d’origine.';

  @override
  String get linkDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get linkDrawNew => 'Dessiner une nouvelle zone';

  @override
  String get linkExternal => 'Ouvrir dans le navigateur externe';

  @override
  String get linkExternalSub => 'Tester les liens web dans votre navigateur';

  @override
  String get linkHttps => 'HTTPS';

  @override
  String get linkInteractive => 'Mode interactif';

  @override
  String get linkInternalPage => 'Page interne';

  @override
  String get linkInvalid => 'Vérifiez l’adresse';

  @override
  String get linkLookBox => 'Cadre discret';

  @override
  String get linkLookInvisible => 'Zone invisible';

  @override
  String get linkLookLine => 'Ligne discrète';

  @override
  String get linkMoveDown => 'Descendre';

  @override
  String get linkMoveUp => 'Monter';

  @override
  String get linkPageSub => 'Saut de page';

  @override
  String get linkPresentation => 'Présentation de la zone';

  @override
  String get linkPulse => 'Effet d’appui';

  @override
  String get linkPulseSub => 'Les lecteurs PDF montrent le lien enfoncé au toucher';

  @override
  String get linkReorder => 'Réordonner';

  @override
  String get linkSelectHint => 'Sélectionnez un lien ou dessinez une zone sur la page pour choisir sa destination.';

  @override
  String get linkTapToResize => 'Touchez un cadre pour le déplacer ou le redimensionner';

  @override
  String get linkTargetEmail => 'Adresse e-mail';

  @override
  String get linkTargetPage => 'Page de destination';

  @override
  String get linkTargetPhone => 'Numéro de téléphone';

  @override
  String get linkTargetUrl => 'URL de destination';

  @override
  String get linkValid => 'Adresse valide';

  @override
  String get linkWebSub => 'Site externe';

  @override
  String linkActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count liens', one: '1 lien', zero: 'Aucun lien');
    return '$_temp0';
  }

  @override
  String linkJumpTo(int page) {
    return 'Aller à la page $page';
  }

  @override
  String linkPageList(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Liens de la page $page ($count)', zero: 'Liens de la page $page');
    return '$_temp0';
  }

  @override
  String linksSaveEmbed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Enregistrer $count modifications', one: 'Enregistrer 1 modification', zero: 'Enregistrer et intégrer les liens');
    return '$_temp0';
  }

  @override
  String get batchAssembly => 'Stockage et assemblage';

  @override
  String get batchAssemblyCompact => 'Archive très compressée';

  @override
  String get batchAssemblyCompactBadge => 'Web / e-mail';

  @override
  String get batchAssemblyCompactSub => 'PDF consultable plus léger pour le partage';

  @override
  String get batchAssemblyImages => 'Enregistrer en images';

  @override
  String get batchAssemblyImagesSub => 'Une image traitée par page, sans PDF';

  @override
  String get batchAssemblyPdf => 'Assemblage PDF immédiat';

  @override
  String get batchAssemblyPdfBadge => 'Consultable';

  @override
  String get batchAssemblyPdfSub => 'Votre qualité de scan, couche de texte OCR';

  @override
  String get batchBlank => 'Retrait auto des pages blanches';

  @override
  String get batchBlankSub => 'Les pages de séparation vides sont exclues';

  @override
  String get batchBurstOff => 'Rafale auto désactivée';

  @override
  String get batchBurstOn => 'Rafale auto';

  @override
  String get batchEmpty => 'Les pages capturées apparaissent ici.';

  @override
  String get batchFeeder => 'Bande des pages';

  @override
  String get batchHandsFreeOff => 'Mains libres désactivé';

  @override
  String get batchHandsFreeOn => 'Rafale mains libres activée';

  @override
  String get batchHaptic => 'Vibration à chaque page';

  @override
  String get batchHapticSub => 'Une brève vibration à chaque prise';

  @override
  String get batchHeader => 'Alimentation rapide et capture en lot';

  @override
  String get batchPause => 'Pause';

  @override
  String get batchResume => 'Reprendre';

  @override
  String get batchSensitivity => 'Durée d’immobilité avant la prise';

  @override
  String get batchSound => 'Signal sonore';

  @override
  String get batchSoundSub => 'Un clic à chaque page';

  @override
  String get batchTelemetry => 'Cadence en direct';

  @override
  String get batchTrigger => 'Déclenchement par stabilité';

  @override
  String get duplexAutoCollate => 'Assemblage auto';

  @override
  String get duplexAutoShutter => 'Déclenchement auto à la stabilité';

  @override
  String get duplexAutoShutterSub => 'Prend la page dès que ses bords sont stables';

  @override
  String get duplexBackToFronts => 'Revenir aux rectos';

  @override
  String get duplexBacksCaps => 'Versos (pairs)';

  @override
  String get duplexEngine => 'Traitement automatique';

  @override
  String get duplexFeedOrder => 'Ordre de la pile des versos';

  @override
  String get duplexFeedOrderSub => 'La façon de retourner la pile fixe l’ordre des versos.';

  @override
  String get duplexFronts => 'Rectos (impairs)';

  @override
  String get duplexOrientationTip => 'Gardez le papier dans le même sens et retournez toute la pile une seule fois.';

  @override
  String get duplexOutput => 'Résultat';

  @override
  String get duplexPhase1 => 'Étape 1 : rectos';

  @override
  String get duplexPhase1Done => 'Étape 1 : rectos terminés';

  @override
  String get duplexPhase2 => 'Étape 2 : versos';

  @override
  String get duplexPipeline => 'Entrelacement en direct';

  @override
  String get duplexReorderInReview => 'Réordonner';

  @override
  String get duplexRotateBacks => 'Rotation auto des versos à l’envers';

  @override
  String get duplexRotateBacksSub => 'Tourne les versos de 180° (pile retournée haut-bas)';

  @override
  String get duplexSkipBlank => 'Ignorer les pages blanches';

  @override
  String get duplexSkipBlankSub => 'Retire les versos vides des feuilles recto seul';

  @override
  String get duplexStrip => 'Ordre des pages';

  @override
  String get scanAuto => 'AUTO';

  @override
  String get scanAutoEdge => 'Bords auto actifs';

  @override
  String get scanAutoOff => 'Capture auto désactivée';

  @override
  String get scanAutoOn => 'Capture auto activée';

  @override
  String get scanBookOnly => 'Livre seulement';

  @override
  String get scanDeskew => 'Redressement et perspective';

  @override
  String get scanDeskewSub => 'Redresse les prises inclinées à partir des 4 coins';

  @override
  String get scanEdgeActive => 'Détection des bords active';

  @override
  String get scanLocalOnly => 'Traité sur cet appareil';

  @override
  String get scanOnDevice => 'Sur l’appareil';

  @override
  String get scanOutputLayout => 'Mise en page';

  @override
  String get scanOutputProcessing => 'Résultat et traitement auto';

  @override
  String get scanPrintReady => 'Prêt à imprimer';

  @override
  String get scanReady => 'Prêt';

  @override
  String get scanRetakeFront => 'Reprendre le recto';

  @override
  String get scanScanned => 'Numérisé';

  @override
  String get scanScanning => 'Numérisation…';

  @override
  String get scanSeparatePages => '2 pages séparées';

  @override
  String get scanSeparatePagesSub => 'Une face par page';

  @override
  String get scanSide1 => 'Face 1 • Recto';

  @override
  String get scanSide2 => 'Face 2 • Verso';

  @override
  String get scanSingleSheet => 'Feuille unique';

  @override
  String get scanSingleSheetSub => 'Recto et verso à la taille réelle';

  @override
  String get scanSpine => 'Aplanir la reliure et les courbes';

  @override
  String get scanSpineSub => 'Redresse les lignes courbées près de la reliure';

  @override
  String get scanStabilized => 'Capture stabilisée';

  @override
  String get scanStudio => 'Studio de numérisation';

  @override
  String get scanTabBook => 'Livre ouvert';

  @override
  String get scanTabIdCard => 'Carte d’identité (2 faces)';

  @override
  String get scanTabPassport => 'Passeport';

  @override
  String get scanTipBook => 'Maintenez le livre à plat du bout des doigts sur les bords ; les deux pages sont séparées à la reliure.';

  @override
  String get scanTipId => 'Tenez le téléphone à 20–30 cm sur un fond sombre et inclinez un peu pour éviter les reflets.';

  @override
  String get scanTipReceipt => 'Lissez les longs tickets et remplissez le cadre ; le papier thermique pâle se lit mieux sans flash.';

  @override
  String get scanTipTitle => 'Besoin d’un texte net ?';

  @override
  String get scanTwoPagesSub => 'Chaque photo d’un livre ouvert donne deux pages';

  @override
  String get scanWaiting => 'En attente';

  @override
  String batchAcquired(int page) {
    return 'Page $page capturée';
  }

  @override
  String batchCached(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages capturées', one: '1 page capturée', zero: 'Aucune page');
    return '$_temp0';
  }

  @override
  String batchFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Terminer : $count pages', one: 'Terminer : 1 page', zero: 'Terminer');
    return '$_temp0';
  }

  @override
  String batchItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count éléments', one: '$count élément');
    return '$_temp0';
  }

  @override
  String batchRate(String seconds, int ppm) {
    return '$seconds s / feuille • $ppm p/min';
  }

  @override
  String duplexBacksSub(String list) {
    return 'Versos : pages $list';
  }

  @override
  String duplexCollate(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Assembler $count pages', one: 'Assembler 1 page', zero: 'Assembler le PDF');
    return '$_temp0';
  }

  @override
  String duplexCollated(int percent) {
    return '$percent % assemblé';
  }

  @override
  String duplexFrontsSub(String list) {
    return 'Rectos : pages $list';
  }

  @override
  String duplexOf(int done, int total) {
    return '$done sur $total';
  }

  @override
  String duplexRetakeN(int page) {
    return 'Reprendre $page';
  }

  @override
  String duplexScannedCount(int count) {
    return '$count numérisées';
  }

  @override
  String duplexSheets(int sheets, int pages) {
    return 'Feuilles : $sheets • Pages : $pages';
  }

  @override
  String duplexStitched(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages assemblées', one: '$count page assemblée');
    return '$_temp0';
  }

  @override
  String scanConfidence(int percent) {
    return 'Bords $percent %';
  }

  @override
  String scanPagesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages numérisées', one: '1 page numérisée', zero: 'Aucune page');
    return '$_temp0';
  }

  @override
  String scanReviewCombine(int done) {
    return 'Vérifier et combiner ($done/2)';
  }

  @override
  String get duplexStartBacks => 'Rectos finis : scanner les versos';

  @override
  String get metaAudit => 'Créer un journal d’audit (.json, SHA-256)';

  @override
  String get metaDiff => 'Différences du dictionnaire';

  @override
  String get metaDiffHeader => 'Propriétés après nettoyage';

  @override
  String get metaExifPhotos => 'Photos avec données d’appareil';

  @override
  String get metaExposureHigh => 'Exposition élevée';

  @override
  String get metaExposureLow => 'Exposition faible';

  @override
  String get metaFieldControls => 'Éléments détectés et contrôle';

  @override
  String get metaGroupDevice => 'Traces logicielles';

  @override
  String get metaGroupExif => 'Géolocalisation et EXIF';

  @override
  String get metaGroupIdentity => 'Auteur et description';

  @override
  String get metaGroupTimes => 'Horodatages';

  @override
  String get metaHideDiff => 'Masquer';

  @override
  String get metaLevel => 'Niveau de nettoyage';

  @override
  String get metaLocal => 'Nettoyé sur cet appareil. Rien n’est envoyé.';

  @override
  String get metaPreserve => 'L’original reste intact (le PDF nettoyé est une nouvelle copie)';

  @override
  String get metaPresetComplete => 'Suppression complète';

  @override
  String get metaPresetCompleteSub => 'Efface toutes les propriétés et l’EXIF des photos ; la date de création passe au 01/01/1970.';

  @override
  String get metaPresetLegal => 'Dépôt au tribunal';

  @override
  String get metaPresetLegalBadge => 'Garde le titre';

  @override
  String get metaPresetLegalSub => 'Garde titre et sujet ; retire auteur, logiciels, mots-clés, dates et EXIF.';

  @override
  String get metaPresetSelective => 'Sélectif';

  @override
  String get metaPresetSelectiveSub => 'Garde titre et auteur ; retire traces logicielles, mots-clés, dates et EXIF.';

  @override
  String get metaShowDiff => 'Afficher';

  @override
  String get metaSpoof => 'Remplacer';

  @override
  String get metaSpoofBody => 'Au lieu d’être vidée, la propriété reçoit cette valeur neutre.';

  @override
  String get metaSpoofClear => 'Supprimer plutôt';

  @override
  String get metaSpoofHint => 'ex. Document';

  @override
  String get metaSpoofHintAuthor => 'ex. Anonyme';

  @override
  String get metaWipeAll => 'Tout effacer en 1 geste';

  @override
  String metaApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Appliquer $count changements', one: 'Appliquer 1 changement', zero: 'Appliquer');
    return '$_temp0';
  }

  @override
  String metaExposure(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count éléments', one: '$count élément');
    return '$level • $_temp0';
  }

  @override
  String metaPresetCount(int count) {
    return '$count préréglages';
  }

  @override
  String metaSelectedOf(int selected, int total) {
    return '$selected / $total sélectionnés';
  }

  @override
  String metaSpoofTitle(String field) {
    return 'Remplacer : $field';
  }

  @override
  String get recolorApplyTo => 'Appliquer à :';

  @override
  String get recolorBleed => 'Suppression du transfert verso';

  @override
  String get recolorBleedSub => 'Blanchit les traces légères du verso (scans recto verso).';

  @override
  String get recolorChangeFile => 'Choisir un autre document';

  @override
  String get recolorColorBlind => 'Optimisé daltonisme';

  @override
  String get recolorColorBlindSub => 'Autres pondérations pour que le rouge et le vert des graphiques ne deviennent pas le même gris.';

  @override
  String get recolorColour => 'Couleur';

  @override
  String get recolorDarkerEnd => 'Plus sombre (encre forte)';

  @override
  String get recolorDither => 'Tramage demi-teinte';

  @override
  String get recolorDitherSub => 'Garde les demi-tons en fins points noir et blanc, pour imprimantes thermiques et fax.';

  @override
  String get recolorEstSize => 'Taille estimée';

  @override
  String get recolorFit => 'Ajuster';

  @override
  String get recolorFromColour => 'depuis la couleur';

  @override
  String get recolorGrayShort => 'Gris';

  @override
  String get recolorInk => 'Couverture d’encre';

  @override
  String get recolorInkSub => 'cette page';

  @override
  String get recolorInvert => 'Inverser (blanc sur noir)';

  @override
  String get recolorInvertSub => 'Pour la lecture de nuit';

  @override
  String get recolorLighterEnd => 'Plus clair (papier propre)';

  @override
  String get recolorOneBit => '1 bit';

  @override
  String get recolorOriginal => 'Original';

  @override
  String get recolorProof => 'Aperçu comparatif';

  @override
  String get recolorStamps => 'Garder les tampons foncés';

  @override
  String get recolorStampsSub => 'Évite que l’encre rouge ou bleue pâlisse';

  @override
  String recolorAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Toutes les pages (1–$count)', one: 'Toutes les pages ($count)');
    return '$_temp0';
  }

  @override
  String recolorApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Convertir $count pages', one: 'Convertir $count page');
    return '$_temp0';
  }

  @override
  String recolorBleedValue(int percent) {
    return '$percent % nettoyé';
  }

  @override
  String recolorCurrentPage(int page) {
    return 'Cette page ($page)';
  }

  @override
  String recolorLarger(int percent) {
    return '+$percent % plus lourd';
  }

  @override
  String recolorModesCount(int count) {
    return '$count modes';
  }

  @override
  String recolorOriginalInfo(String size) {
    return 'Original : couleur • $size';
  }

  @override
  String recolorSaved(int percent) {
    return '−$percent % gagnés';
  }

  @override
  String get aiActions => 'Actions à mener';

  @override
  String get aiActiveCorpus => 'Corpus actif';

  @override
  String get aiAddToCalendar => 'Ajouter au calendrier';

  @override
  String get aiAllTasks => 'Toutes les tâches';

  @override
  String get aiAskCopilot => 'Demander au Copilot';

  @override
  String get aiCopyText => 'Copier le texte';

  @override
  String get aiCrossDoc => 'Synthèse multi-documents';

  @override
  String get aiDirectRefs => 'Références directes :';

  @override
  String get aiDueToday => 'Aujourd’hui';

  @override
  String get aiEngineCloud => 'PDF NOVA AI (cloud)';

  @override
  String get aiEngineCloudSub => 'Les passages utiles sont envoyés';

  @override
  String get aiEngineLocal => 'Moteur sur l’appareil';

  @override
  String get aiEngineLocalSub => 'Rien ne quitte cet appareil';

  @override
  String get aiExportCsvSub => 'Colonnes : responsable, échéance, montant, page';

  @override
  String get aiExportIcal => 'Fichier calendrier (.ics)';

  @override
  String get aiExportIntegrations => 'Export et intégrations';

  @override
  String get aiExportNote => 'Exporter la note';

  @override
  String get aiExtractionDone => 'Extraction terminée';

  @override
  String get aiFigures => 'Chiffres financiers';

  @override
  String get aiFilterUpcoming => 'À venir';

  @override
  String get aiFilterUrgent => 'Urgent / en retard';

  @override
  String get aiFollowUps => 'Suites suggérées';

  @override
  String get aiFooterCloud => 'PDF NOVA AI activé • seuls les passages utiles sont envoyés';

  @override
  String get aiFooterLocal => 'Recherche sur l’appareil • rien n’est envoyé';

  @override
  String get aiGroupDue => 'Échéance';

  @override
  String get aiGroupOwner => 'Responsable';

  @override
  String get aiGroupPage => 'Page';

  @override
  String get aiGroupedView => 'Trier par';

  @override
  String get aiKeyDates => 'Dates clés et échéances';

  @override
  String get aiLenBalanced => 'Équilibré';

  @override
  String get aiLenConcise => 'Concis';

  @override
  String get aiLenDeep => 'Approfondi';

  @override
  String get aiModeBrief => 'Synthèse exécutive';

  @override
  String get aiModeBullets => 'Points clés et actions';

  @override
  String get aiNoteFileName => 'Note';

  @override
  String get aiOverdue => 'En retard';

  @override
  String get aiPin => 'Épingler';

  @override
  String get aiPinned => 'Épinglé';

  @override
  String get aiReadAloud => 'Lire à voix haute';

  @override
  String get aiReading => 'Lecture…';

  @override
  String get aiReady => 'Prêt';

  @override
  String get aiRegenerate => 'Régénérer';

  @override
  String get aiRescan => 'Relancer';

  @override
  String get aiSaveBrief => 'Enregistrer la synthèse';

  @override
  String get aiShareList => 'Partager la liste';

  @override
  String get aiShareListSub => 'En texte vers mail, chat ou votre appli de tâches';

  @override
  String get aiSummaryCaps => 'Résumé IA';

  @override
  String get aiSummaryCapsLocal => 'Résumé extrait';

  @override
  String get aiSynthesisMode => 'Mode de synthèse';

  @override
  String aiDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: 'Dans $days jours', one: 'Dans $days jour');
    return '$_temp0';
  }

  @override
  String aiExportTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exporter $count tâches (CSV)', one: 'Exporter 1 tâche (CSV)', zero: 'Exporter (CSV)');
    return '$_temp0';
  }

  @override
  String aiFromDocs(int used, int total) {
    return 'À partir de $used document(s) sur $total';
  }

  @override
  String aiTookMs(int ms) {
    return '$ms ms';
  }

  @override
  String get cropAutoSnap => 'Auto-ajust';

  @override
  String get cropWorkspace => 'Espace de travail';

  @override
  String get cropPresets => 'Formats de recadrage';

  @override
  String get cropCustomRatio => 'Ratio personnalisé';

  @override
  String get cropRatioWidth => 'Largeur';

  @override
  String get cropRatioHeight => 'Hauteur';

  @override
  String get cropTrimHeaders => 'Rogner en-têtes / pieds';

  @override
  String get cropLess => '1 mm de moins';

  @override
  String get cropMore => '1 mm de plus';

  @override
  String get cropScopeEngine => 'Portée et réglages';

  @override
  String get cropCenter => 'Centrer le cadre sur la page';

  @override
  String get cropCenterSub => 'Garde des marges égales gauche / droite et haut / bas';

  @override
  String get cropVector => 'Contenu vectoriel préservé';

  @override
  String get cropVectorBadge => 'CropBox';

  @override
  String get resizeTagOriginal => 'Chaque page garde sa taille';

  @override
  String get resizeTagA4 => 'Standard d’impression mondial';

  @override
  String get resizeTagPoster => 'Affiches et doubles pages';

  @override
  String get resizeTagPocket => 'Poche et livrets';

  @override
  String get resizeTagJournal => 'Revues et manuels';

  @override
  String get resizeTagLetter => 'Standard américain';

  @override
  String get resizeTagLegal => 'Contrats et formulaires';

  @override
  String get resizeTagMemo => 'Notes et courriers';

  @override
  String get resizeTagPlans => 'Dessins et plans';

  @override
  String get resizeSimulator => 'Simulateur de page cible';

  @override
  String get resizeAspectShift => 'Écart de proportions';

  @override
  String get resizeNoShift => 'Aucun';

  @override
  String get resizeTargetSize => 'Taille cible';

  @override
  String get resizeScaleFactor => 'Facteur d’échelle';

  @override
  String get resizeTargetFormat => 'Format standard cible';

  @override
  String get resizeFamilyIso => 'Standard ISO';

  @override
  String get resizeFamilyNa => 'Amérique du Nord';

  @override
  String get resizeFamilyArch => 'Architecture';

  @override
  String get resizeZoom => 'Zoom manuel';

  @override
  String get resizeZoomMin => '50 % (réduire)';

  @override
  String get resizeZoomMax => '200 % (agrandir)';

  @override
  String get resizeAnchor => 'Ancrage et alignement';

  @override
  String get resizeAnchorCenter => 'Ancré au centre';

  @override
  String get resizeAnchorCustom => 'Ancrage personnalisé';

  @override
  String get resizeAnchorMiddle => 'Milieu';

  @override
  String get resizeAutoCenter => 'Centrage auto';

  @override
  String get resizeAutoCenterSub => 'Espace égal de chaque côté';

  @override
  String get resizeMirror => 'Gouttière en miroir';

  @override
  String get resizeMirrorSub => 'Inverse gauche / droite sur les pages paires';

  @override
  String get resizeVector => 'Qualité vectorielle préservée';

  @override
  String resizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Redimensionner $count pages', one: 'Redimensionner $count page');
    return '$_temp0';
  }

  @override
  String resizeCurrent(String size) {
    return 'Actuel : $size';
  }

  @override
  String blankChars(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count caractères', one: '1 caractère', zero: 'aucun texte');
    return '$_temp0';
  }

  @override
  String get blankMarked => 'À supprimer';

  @override
  String get blankTag => 'VIDE';

  @override
  String get blankInspect => 'Inspecter';

  @override
  String blankSelectAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Sélectionner les $count pages vides', one: 'Sélectionner la page vide');
    return '$_temp0';
  }

  @override
  String get blankTolerance => 'Tolérance bruit / transparence';

  @override
  String get blankTolMin => '0 % (scan brut)';

  @override
  String get blankTolMid => '15 % (optimal)';

  @override
  String get blankTolMax => '40 % (forte transparence)';

  @override
  String blankShowing(int shown, int total) {
    return '$shown sur $total';
  }

  @override
  String get blankOnlyBlank => 'Vides seulement';

  @override
  String get blankAllPages => 'Toutes les pages';

  @override
  String get blankPagesCut => 'Pages retirées';

  @override
  String blankCutOf(int removed, int total) {
    return '$removed sur $total';
  }

  @override
  String get blankCleanTotal => 'Total après nettoyage';

  @override
  String get blankThreshold => 'Seuil d’encre';

  @override
  String get blankInkWord => 'encre';

  @override
  String get blankSafety => 'Sécurité des données';

  @override
  String get blankSaveCopy => 'Enregistrer une nouvelle copie';

  @override
  String get splitAddRange => 'Ajouter une plage';

  @override
  String splitEditRange(int n) {
    return 'Modifier la plage $n';
  }

  @override
  String get splitSuite => 'Opérations PDF';

  @override
  String get splitChoose => 'Choisissez les pages';

  @override
  String get splitReady => 'Prêt à diviser';

  @override
  String get splitHeadline => 'Diviser et segmenter le fichier';

  @override
  String get splitSub => 'Plages, parts égales, pages seules ou chapitres ; les pages sont copiées telles quelles, sans recompression.';

  @override
  String get splitEveryNSub => 'Découper en parts égales';

  @override
  String splitEveryPageSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers PDF', one: '$count fichier PDF');
    return '$_temp0';
  }

  @override
  String get splitBookmarksSub => 'Diviser aux chapitres';

  @override
  String get splitSelectedSub => 'Un PDF avec les pages choisies';

  @override
  String splitMapShowing(int shown, int total) {
    return '($shown sur $total)';
  }

  @override
  String splitExpand(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get splitCollapse => 'Réduire';

  @override
  String get splitTapToCut => 'Touchez une page pour y commencer une plage';

  @override
  String splitOutputs(int count) {
    return 'Fichiers de sortie ($count)';
  }

  @override
  String splitAllAllocated(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Les $count pages sont attribuées', one: 'La page est attribuée');
    return '$_temp0';
  }

  @override
  String splitAllocated(int used, int total) {
    return '$used pages sur $total';
  }

  @override
  String get splitNaming => 'Règle de nommage';

  @override
  String get splitTokenName => 'Nom';

  @override
  String get splitTokenRange => 'Plage';

  @override
  String get splitTokenDate => 'Date';

  @override
  String get splitZip => 'Créer une archive ZIP';

  @override
  String get splitZipSub => 'Regroupe tous les PDF en un seul fichier';

  @override
  String get splitLossless => 'Les pages sont copiées telles quelles : pas de recompression, l’original reste intact.';

  @override
  String insertAfterN(int page) {
    return 'Après p. $page';
  }

  @override
  String insertIndex(int index) {
    return 'À l’index $index';
  }

  @override
  String insertSelectedOf(int selected, int total) {
    return '$selected page(s) sur $total à insérer';
  }

  @override
  String get insertChoose => 'Choisir';

  @override
  String get insertChange => 'Changer';

  @override
  String get insertBlankPage => 'Page vierge';

  @override
  String get insertBlankSub => 'Unie, lignée, quadrillée';

  @override
  String get insertFromPdfTitle => 'Depuis un PDF';

  @override
  String get insertFromPdfSub => 'Pages d’un autre fichier';

  @override
  String get insertCameraScan => 'Scan caméra';

  @override
  String get insertCameraScanSub => 'Scanner de nouvelles pages';

  @override
  String get insertGallery => 'Galerie photo';

  @override
  String get insertTrack => 'Position d’insertion';

  @override
  String get insertRules => 'Règles d’intégration';

  @override
  String get insertConform => 'Adapter à la taille des pages du document';

  @override
  String get insertConformSub => 'Met les pages ajoutées à la taille de la page qu’elles suivent, proportions gardées';

  @override
  String get insertConformBlank => 'Les pages vierges prennent déjà la taille de la page précédente';

  @override
  String get tplPreviewPdf => 'Aperçu PDF';

  @override
  String get tplCurrencyHint => 'Symbole ou code, ex. TND';

  @override
  String get tplPickDate => 'Choisir une date';

  @override
  String get tplRowDescription => 'Description';

  @override
  String get tplRowLabel => 'Libellé';

  @override
  String get tplRowQty => 'Qté';

  @override
  String get tplRowRate => 'Prix';

  @override
  String get tplRowValue => 'Valeur';

  @override
  String get tplAddLine => 'Ajouter une ligne';

  @override
  String get tplAddRow => 'Ajouter une ligne';

  @override
  String get tplUpdating => 'Mise à jour';

  @override
  String get tplUpToDate => 'À jour';

  @override
  String get tplMiniPreview => 'Mini aperçu';

  @override
  String get tplValid => 'Valide';

  @override
  String get tplEmpty => 'Vide';

  @override
  String get tplSecInfo => 'Informations du document';

  @override
  String get tplSecInfoSub => 'Titres, numéros et dates';

  @override
  String get tplSecPeople => 'Expéditeur et destinataire';

  @override
  String get tplSecPeopleSub => 'Personnes, sociétés et contacts';

  @override
  String get tplSecTotals => 'Totaux et instructions';

  @override
  String get tplSecTotalsSub => 'Calculés à partir des lignes';

  @override
  String get tplSecContent => 'Contenu';

  @override
  String get tplSecContentSub => 'Texte et listes';

  @override
  String get tplTaxRate => 'Taxe';

  @override
  String tplRowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lignes', one: '$count ligne');
    return '$_temp0';
  }

  @override
  String get organizeStudio => 'Studio organiser et fusionner';

  @override
  String get organizeExtractSelected => 'Extraire la sélection';

  @override
  String get organizeInserted => 'Insérée';

  @override
  String get organizeInsertPosition => 'Position d’insertion';

  @override
  String get tocDetectNone => 'Aucun titre trouvé dans le texte de ce PDF.';

  @override
  String get tocDetectNoNew => 'Tous les titres trouvés sont déjà dans le plan.';

  @override
  String tocDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count titres ajoutés', one: '$count titre ajouté');
    return '$_temp0';
  }

  @override
  String get tocReorder => 'Glisser pour réordonner';

  @override
  String tocChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count chapitres', one: '1 chapitre', zero: 'Aucun chapitre');
    return '$_temp0';
  }

  @override
  String get tocOutlineShort => 'Plan';

  @override
  String get tocDetect => 'Détecter d’après les titres';

  @override
  String get tocDetecting => 'Lecture des titres…';

  @override
  String get protectTitle => 'Protéger le document';

  @override
  String protectStandard(String name) {
    return 'Standard $name';
  }

  @override
  String protectChars(int count) {
    return '$count caractères';
  }

  @override
  String protectEntropy(int bits) {
    return 'Entropie : $bits bits';
  }

  @override
  String get protectPrintNone => 'Non autorisée';

  @override
  String get compareSide => 'Côte à côte';

  @override
  String get compareHeat => 'Carte';

  @override
  String compareAddedN(int count) {
    return '$count ajouts';
  }

  @override
  String compareDeletedN(int count) {
    return '$count suppressions';
  }

  @override
  String compareReplacedN(int count) {
    return '$count remplacements';
  }

  @override
  String compareNextChange(int index, int total) {
    return 'Modification suivante ($index/$total)';
  }

  @override
  String get compareFilters => 'Filtres d\'inspection';

  @override
  String get compareEngine => 'Comparaison locale';

  @override
  String compareFilterAllN(int count) {
    return 'Toutes ($count)';
  }

  @override
  String compareFilterText(int count) {
    return 'Texte seul ($count)';
  }

  @override
  String compareFilterLayout(int count) {
    return 'Mise en page ($count)';
  }

  @override
  String compareFilterMeta(int count) {
    return 'Métadonnées ($count)';
  }

  @override
  String get compareLayout => 'Tailles de page';

  @override
  String get compareMetadata => 'Propriétés du document';

  @override
  String get compareNoLayout => 'Toutes les pages ont la même taille dans les deux fichiers.';

  @override
  String get compareNoMeta => 'Le titre, l’auteur et les autres propriétés sont identiques.';

  @override
  String get compareNoChangesPage => 'Aucune modification sur cette page.';

  @override
  String get compareIgnoreFmt => 'Ignorer espaces et mise en forme';

  @override
  String get compareIgnoreFmtSub => 'Évite les fausses modifications dues aux retours à la ligne';

  @override
  String get compareDistribution => 'Carte des pages';

  @override
  String compareCurrent(int page) {
    return 'Actuelle : page $page';
  }

  @override
  String get compareRemovedFrom => 'Supprimé de la référence';

  @override
  String get compareAddedIn => 'Ajouté dans la révision';

  @override
  String get compareModified => 'Valeur modifiée';

  @override
  String get compareExportPdf => 'Rapport PDF';

  @override
  String get compareExportTxt => 'Résumé texte';

  @override
  String get compareShare => 'Partager le rapport';

  @override
  String get receiptChangePage => 'Choisir la page à lire';

  @override
  String get receiptKind => 'Reçu et relevé';

  @override
  String receiptFirstPages(int count, int total) {
    return 'Pages 1–$count sur $total';
  }

  @override
  String get receiptParserReady => 'Analyse locale prête';

  @override
  String get receiptSourceText => 'Couche texte';

  @override
  String get receiptSourceOcr => 'OCR local';

  @override
  String get receiptCategory => 'Catégorie';

  @override
  String get receiptCatTravel => 'Voyage et hébergement';

  @override
  String get receiptCatMeals => 'Repas';

  @override
  String get receiptCatFuel => 'Carburant et transport';

  @override
  String get receiptCatOffice => 'Bureau et logiciels';

  @override
  String get receiptCatUtilities => 'Énergie et télécoms';

  @override
  String get receiptEditVendor => 'Modifier le fournisseur';

  @override
  String get receiptCompleteness => 'Complétude de l\'extraction';

  @override
  String get receiptLevelComplete => 'Complète';

  @override
  String get receiptLevelPartial => 'Partielle — à vérifier';

  @override
  String get receiptLevelLow => 'Faible — complétez les champs';

  @override
  String get receiptItems => 'Aperçu des lignes';

  @override
  String receiptItemsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes détectées. Touchez une cellule pour la modifier.',
      one: '$count ligne détectée. Touchez une cellule pour la modifier.',
    );
    return '$_temp0';
  }

  @override
  String get receiptNoItems => 'Aucune ligne détectée. Ajoutez des lignes pour détailler ce reçu.';

  @override
  String get receiptColDesc => 'Description';

  @override
  String get receiptColQty => 'Qté';

  @override
  String get receiptColPrice => 'Prix';

  @override
  String get receiptColAmount => 'Montant';

  @override
  String get receiptSubtotal => 'Sous-total calculé';

  @override
  String get receiptOutput => 'Format et destination';

  @override
  String get receiptXlsxSub => 'Champs et lignes en feuilles ; montants en nombres';

  @override
  String get receiptCsvSub => 'Tableaux texte lisibles partout';

  @override
  String get receiptSheets => 'Synchro Google Sheets';

  @override
  String get receiptSheetsSub => 'Nécessite un compte Google lié — indisponible dans cette version';

  @override
  String get receiptAttachImage => 'Joindre l\'image du reçu';

  @override
  String get receiptAttachImageSub => 'Enregistre la page en JPEG à côté du tableau';

  @override
  String get receiptAutoFormat => 'Formater montants et dates';

  @override
  String get receiptAutoFormatSub => 'Dates en AAAA-MM-JJ, montants en nombres';

  @override
  String tablesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tableaux trouvés', one: '1 tableau trouvé', zero: 'Aucun tableau');
    return '$_temp0';
  }

  @override
  String get tablesDeleteRow => 'Supprimer la ligne';

  @override
  String get redactUnmarkPage => 'Conserver cette page';

  @override
  String get redactTabPages => 'Pages';

  @override
  String get redactPagesHint => 'Touchez un numéro pour masquer toute la page ; touchez à nouveau pour la garder. Appui long pour l’afficher.';

  @override
  String get redactScanReady => 'Prêt';

  @override
  String redactPiiFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count trouvés', one: '1 trouvé', zero: 'Aucun');
    return '$_temp0';
  }

  @override
  String redactPiiCount(String kind, int count) {
    return '$kind ($count)';
  }

  @override
  String get redactMarked => 'marqué';

  @override
  String get redactFlatten => 'Aplatir annotations et formulaires';

  @override
  String get redactFlattenSub => 'Les commentaires et champs des autres pages sont intégrés à la page et ne sont plus modifiables';

  @override
  String redactMarksTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count zones marquées', one: '1 zone marquée', zero: 'rien de marqué');
    return '$_temp0';
  }

  @override
  String get redactPermanent => 'Suppression définitive';

  @override
  String get redactMode => 'Mode :';

  @override
  String get redactBlackout => 'Noir';

  @override
  String get redactWhiteout => 'Blanc';

  @override
  String get translateAcrossNeedTwo => 'Ajoutez au moins un autre PDF pour comparer.';

  @override
  String get translatePreview => 'Aperçu';

  @override
  String translatePagesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Traduire $count pages', one: 'Traduire $count page');
    return '$_temp0';
  }

  @override
  String translateSourceDetectedName(String language) {
    return '$language (source détectée)';
  }

  @override
  String get translateEngineReady => 'Traduction cloud prête';

  @override
  String get translateEngineOff => 'Traduction cloud désactivée';

  @override
  String get translateEncrypted => 'Chiffré en transit';

  @override
  String get translateDirection => 'Sens de traduction';

  @override
  String get translateAutoDetecting => 'Source détectée automatiquement';

  @override
  String get translateAuto => 'Auto';

  @override
  String get translateSourceDetected => 'Source détectée';

  @override
  String get translateSwap => 'Traduire vers la langue source';

  @override
  String get translateTargetLanguage => 'Langue cible';

  @override
  String get translateArchitecture => 'Traitement';

  @override
  String get translateOnDevice => 'Modèle sur l’appareil';

  @override
  String get translateOnDeviceSub => 'Privé et hors ligne : traduit sur ce téléphone.';

  @override
  String get translateCloud => 'IA cloud';

  @override
  String get translateCloudSub => 'Plus précis : traduit en ligne par l’IA de PDF NOVA.';

  @override
  String get translateHighPrecision => 'Haute précision';

  @override
  String get translateRegister => 'Domaine et registre';

  @override
  String get translateRegisterGeneral => 'Général';

  @override
  String get translateRegisterLegal => 'Juridique et contrats';

  @override
  String get translateRegisterBusiness => 'Affaires (formel)';

  @override
  String get translateRegisterAcademic => 'Académique';

  @override
  String get translateRegisterTechnical => 'Technique';

  @override
  String get translateScope => 'Portée et sortie';

  @override
  String translatePagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages choisies', one: '$count page choisie');
    return '$_temp0';
  }

  @override
  String translateAllPagesN(int count) {
    return 'Toutes (1–$count)';
  }

  @override
  String get translateCustomRange => 'Plage';

  @override
  String get translateKeepLayout => 'Conserver la mise en page';

  @override
  String get translateBilingual => 'Sortie bilingue en deux colonnes';

  @override
  String get translateBilingualSub => 'Le PDF enregistré place chaque paragraphe à côté de sa traduction';

  @override
  String get translateLock => 'Glossaire et entités verrouillés';

  @override
  String get translateLockSub => 'E-mails, liens, montants et termes ci-dessous restent tels quels';

  @override
  String get translateGlossaryHint => 'Marques, noms… (séparés par des virgules)';

  @override
  String get translateLivePreview => 'Aperçu en direct';

  @override
  String get translateSourceParagraph => 'Source';

  @override
  String translateWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count mots', one: '$count mot');
    return '$_temp0';
  }

  @override
  String get translateListenSource => 'Écouter l’original';

  @override
  String get translateListenTranslation => 'Écouter la traduction';

  @override
  String get translatePreviewHint => 'Touchez Aperçu pour traduire cette page seulement.';

  @override
  String get translateAcrossSub => 'Questions sur plusieurs documents';

  @override
  String get translateAddPdf => 'Ajouter un PDF';

  @override
  String get translateQueries => 'Questions en un geste';

  @override
  String translateConflictsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compare obligations, montants et délais entre $count documents',
      one: 'Ajoutez un autre PDF puis comparez obligations, montants et délais',
    );
    return '$_temp0';
  }

  @override
  String get aiKeyConflicts => 'Résumer les points de conflit entre ces documents';

  @override
  String get extractImagesReady => 'Prêt';

  @override
  String get extractImagesStatFound => 'Trouvées';

  @override
  String get extractImagesStatVolume => 'Taille totale';

  @override
  String get extractImagesStatQuality => 'Qualité';

  @override
  String extractImagesAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images', one: '$count image');
    return '$_temp0';
  }

  @override
  String get extractImagesHighRes => 'Haute déf.';

  @override
  String get extractImagesStandardRes => 'Standard';

  @override
  String get extractImagesLowRes => 'Basse déf.';

  @override
  String extractImagesAll(int count) {
    return 'Tous ($count)';
  }

  @override
  String extractImagesPhotos(int count) {
    return 'Photos · JPG ($count)';
  }

  @override
  String extractImagesGraphics(int count) {
    return 'Graphiques · PNG ($count)';
  }

  @override
  String extractImagesLarge(int count) {
    return 'Grandes ≥ 1 MP ($count)';
  }

  @override
  String get extractImagesPreviewAll => 'Tout voir';

  @override
  String get extractImagesLossless => 'Sans perte';

  @override
  String get extractImagesReencoded => 'Réencodé en JPG';

  @override
  String get extractImagesAllPng => 'Tout en PNG';

  @override
  String get extractImagesAllJpg => 'Tout en JPG';

  @override
  String get extractImagesPackaging => 'Emballage';

  @override
  String get extractImagesZip => 'Une archive ZIP';

  @override
  String get extractImagesZipSub => 'Un seul fichier, facile à partager ou à envoyer vers un cloud';

  @override
  String get extractImagesSeparate => 'Fichiers image séparés';

  @override
  String get extractImagesSeparateSub => 'Chaque image enregistrée séparément dans la bibliothèque et le dossier choisi';

  @override
  String get designApplyWatermark => 'Appliquer le filigrane';

  @override
  String get designApplyNumbers => 'Appliquer la numérotation';

  @override
  String get designBurnIn => 'Incruster et enregistrer';

  @override
  String get designPreviewAll => 'Tout voir';

  @override
  String get designNotInScope => 'Hors sélection';

  @override
  String get designThisPage => 'Cette page';

  @override
  String designPagesThrough(int count) {
    return 'Pages 1 à $count';
  }

  @override
  String get designStartsAtTwo => 'Commence page 2';

  @override
  String get designFirstOnlySub => 'Seulement la page de titre';

  @override
  String get designRangeExample => 'ex. 1-4, 8, 12-18';

  @override
  String get designWatermarkType => 'Type de filigrane';

  @override
  String get designTextStamp => 'Texte';

  @override
  String get designLogoImage => 'Logo / image';

  @override
  String get designScale => 'Taille et couverture';

  @override
  String get designWatermarkContent => 'Contenu du filigrane';

  @override
  String get designCustom => 'Personnalisé';

  @override
  String get designAppearance => 'Apparence et géométrie';

  @override
  String get designLiveSynced => 'Aperçu en direct';

  @override
  String get designPalette => 'Couleur';

  @override
  String get designOpacityDensity => 'Opacité';

  @override
  String get designDiagonal45 => 'Diagonale (45°)';

  @override
  String get designHorizontal0 => 'Horizontal (0°)';

  @override
  String get designTiledMatrix => 'Mosaïque';

  @override
  String get designUnderlay => 'Sous le texte (produit)';

  @override
  String get designUnderlaySub => 'Se fond dans la page : le texte dessous reste bien noir et lisible';

  @override
  String get designApplicationScope => 'Pages concernées';

  @override
  String get designVectorTitle => 'Texte vectoriel, pas des pixels';

  @override
  String get designVectorBody => 'Le filigrane est dessiné dans le PDF sous forme de texte : il reste net à tout zoom et à l’impression. Le contenu d’origine n’est pas modifié.';

  @override
  String get designLandscape => 'Paysage';

  @override
  String get designPortrait => 'Portrait';

  @override
  String get posMiddleLeft => 'Milieu gauche';

  @override
  String get posMiddleRight => 'Milieu droite';

  @override
  String get commonDecrease => 'Diminuer';

  @override
  String get commonIncrease => 'Augmenter';

  @override
  String get designActive => 'Actif';

  @override
  String get designReset => 'Réinitialiser la numérotation';

  @override
  String get designNumberingScope => 'Pages numérotées';

  @override
  String get designPositionAlign => 'Position et alignement';

  @override
  String get designPositionAlignSub => 'Touchez un emplacement pour y placer le numéro';

  @override
  String get designMarginDistance => 'Distance au bord';

  @override
  String get designMarginTight => '5 mm (serré)';

  @override
  String get designMarginStandard => 'Standard (15 mm)';

  @override
  String get designMarginSpacious => '35 mm (aéré)';

  @override
  String get designFormatStyle => 'Format et style';

  @override
  String get designFormatStyleSub => 'Motif de numéro et typographie';

  @override
  String get designNumberFormat => 'Format du numéro';

  @override
  String get designRoman => 'I, II, III (romain)';

  @override
  String get designCustomFormat => 'Perso : REF-1…';

  @override
  String designCustomFormatHelp(String n, String total) {
    return '$n est le numéro, $total le dernier';
  }

  @override
  String get designStartFrom => 'Commencer à';

  @override
  String get designStartFromSub => 'Compte sur les pages choisies';

  @override
  String get designFontInter => 'Inter (moderne)';

  @override
  String get designFontTimes => 'Times (formel)';

  @override
  String get designFontCourier => 'Courier (chasse fixe)';

  @override
  String get designSizePt => 'Taille (pt)';

  @override
  String get designInk => 'Couleur et intensité';

  @override
  String get designLiveSample => 'Aperçu de la page';

  @override
  String get designNumbersSafeTitle => 'Votre texte reste consultable';

  @override
  String get designNumbersSafe => 'Les numéros sont ajoutés par-dessus ; le texte vectoriel d’origine n’est pas modifié.';

  @override
  String get designExistingNumbers => 'Numéros de page ajoutés avec PDF NOVA';

  @override
  String get designExistingNumbersSub => 'Modifiez-les ci-dessous ; l\'application les remplace.';

  @override
  String get designForeignNumbers => 'Ce PDF semble déjà numéroté. Ces numéros restent tels quels.';

  @override
  String get designChoosePage => 'Choisir la page';

  @override
  String get designDragStamp => 'Faites glisser le tampon pour le placer';

  @override
  String get designAuditStamps => 'Tampons';

  @override
  String get designLetterheadFrame => 'En-tête et cadre';

  @override
  String designStampsAll(int count) {
    return 'Tous ($count)';
  }

  @override
  String get designStampsStatus => 'Statut et validation';

  @override
  String get designStampsLegal => 'Juridique et sécurité';

  @override
  String get designStampsFinancial => 'Finances';

  @override
  String get designStampsCustom => 'Personnalisés';

  @override
  String get designNewStampTile => 'Nouveau tampon';

  @override
  String get designStampProperties => 'Propriétés du tampon';

  @override
  String get designVectorStamp => 'Tampon vectoriel';

  @override
  String get designDynamicDate => 'Date du jour';

  @override
  String get designDateIso => 'ISO (2026-10-26)';

  @override
  String get designDateLocal => 'Format local';

  @override
  String get designVerificationId => 'Identifiant de vérification';

  @override
  String get designVerificationIdHelp => 'Imprimé sous le texte du tampon, ex. un numéro de dossier';

  @override
  String get designInkDensity => 'Densité d\'encre';

  @override
  String get designHandTilt => 'Inclinaison';

  @override
  String get designSnapTo => 'Placer à';

  @override
  String get letterheadPreset => 'Modèle d\'en-tête';

  @override
  String get letterheadAppliedAll => 'Toutes les pages';

  @override
  String get letterheadAppliedFirst => 'Première page';

  @override
  String get letterheadHeader => 'En-tête professionnel';

  @override
  String get letterheadHeaderSub => 'Bandeau de couleur, nom de votre organisation et filet';

  @override
  String get letterheadOrgHint => 'Nom de l\'organisation';

  @override
  String get letterheadTaglineHint => 'Adresse, n° d’immatriculation ou slogan (facultatif)';

  @override
  String get letterheadFrame => 'Cadre géométrique';

  @override
  String get letterheadFrameSub => 'Bordure double avec repères aux coins';

  @override
  String get letterheadWatermark => 'Filigrane de sécurité en diagonale';

  @override
  String get letterheadWatermarkSub => 'Ouvre l\'outil Filigrane';

  @override
  String get studyExportDeck => 'Exporter (Anki / PDF)';

  @override
  String get studyAiReady => 'IA prête';

  @override
  String get studyPracticeQuiz => 'Quiz';

  @override
  String get studySmartNotes => 'Notes';

  @override
  String studyGenerating(String kind) {
    return 'Création : $kind…';
  }

  @override
  String get studyNewSet => 'Nouveau jeu';

  @override
  String get studyStartHint => 'Choisissez un mode puis touchez Générer. Chaque carte renvoie à sa page.';

  @override
  String get studyKeyTopics => 'Sujets clés du PDF';

  @override
  String studyTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count sections', one: '$count section');
    return '$_temp0';
  }

  @override
  String get studyExamTitle => 'Simulation d\'examen';

  @override
  String studyExamSub(String scope) {
    return 'Questions tirées de : $scope';
  }

  @override
  String get studyMcq => 'QCM';

  @override
  String studyQuestionsN(int count) {
    return '$count questions';
  }

  @override
  String studyMockTest(int count) {
    return 'Créer un test de $count questions';
  }

  @override
  String get studyMoreModes => 'Tous les modes et la portée';

  @override
  String get studyProgress => 'Progression :';

  @override
  String studyCardOf(int n, int total) {
    return 'Carte $n sur $total';
  }

  @override
  String get studyDeckDone => 'Paquet terminé';

  @override
  String get studyReviewAgainAll => 'Revoir le paquet';

  @override
  String studyFromPage(int page) {
    return 'Page $page';
  }

  @override
  String get studyQuestion => 'Question';

  @override
  String get studyAnswer => 'Réponse';

  @override
  String get studyHardSub => 'Revient dans 3 cartes';

  @override
  String get studyGoodSub => 'Revient à la fin';

  @override
  String get studyMasteredSub => 'Retirée de la session';

  @override
  String get convertPng => 'Images PNG';

  @override
  String get convertPngSub => 'Sans perte, une image par page';

  @override
  String get convertJpeg => 'Galerie JPEG';

  @override
  String get convertJpegSub => 'Pages compressées, adaptées aux photos';

  @override
  String get convertPlainText => 'Texte brut (.txt)';

  @override
  String convertContinueTo(String target) {
    return 'Continuer : $target';
  }

  @override
  String convertTo(String target) {
    return 'Convertir en $target';
  }

  @override
  String convertPdfVersion(String version) {
    return 'PDF $version';
  }

  @override
  String get convertReadable => 'Lisible';

  @override
  String get convertChoose => 'Choisir';

  @override
  String get convertChange => 'Changer';

  @override
  String get convertOnDeviceEngine => '100 % sur l’appareil';

  @override
  String get convertEditable => 'Fichier modifiable';

  @override
  String get convertOcrBadge => 'OCR des scans';

  @override
  String get convertImagesSection => 'Images et graphiques';

  @override
  String get convertRasterize => 'Pages en images';

  @override
  String get convertArchival => 'Archivage et texte';

  @override
  String get convertComplianceData => 'Conformité et données';

  @override
  String convertPagesDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages', one: '$count page');
    return '$_temp0';
  }

  @override
  String get convertEngineConfig => 'Moteur de conversion';

  @override
  String get convertOcr => 'OCR des pages scannées';

  @override
  String get convertOcrSub => 'Les pages sans texte sont lues sur l’appareil pour rester modifiables ; désactivé, elles deviennent des images';

  @override
  String get convertOnDeviceTitle => 'Converti sur ce téléphone';

  @override
  String get repairCritical => 'Critique';

  @override
  String get repairIssueHeader => 'En-tête abîmé';

  @override
  String get repairIssueEof => 'Fin tronquée';

  @override
  String get repairIssueOpen => 'Arbre des pages illisible';

  @override
  String get repairIssueXref => 'Table de références cassée';

  @override
  String repairChecksPassed(int passed, int total) {
    return '$passed sur $total vérifications OK';
  }

  @override
  String get repairViability => 'Possibilité de reconstruction';

  @override
  String repairViabilityPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages récupérables', one: '$count page récupérable');
    return '$_temp0';
  }

  @override
  String get repairViabilityNone => 'Rien à reconstruire';

  @override
  String get repairFactVectors => 'Garde vecteurs et images';

  @override
  String get repairFactText => 'Texte sélectionnable';

  @override
  String get repairFactImages => 'Pages en images';

  @override
  String get repairFactTextOnly => 'PDF de texte brut';

  @override
  String get repairSalvage => 'Règles de récupération';

  @override
  String get repairFallback => 'Repli en images';

  @override
  String get repairFallbackSub => 'Si la reconstruction échoue, les pages sont redessinées en images';

  @override
  String get repairStripMeta => 'Supprimer les métadonnées';

  @override
  String get repairStripMetaSub => 'Retire les propriétés du document, qui font planter certains lecteurs';

  @override
  String get repairBookmarks => 'Recréer les signets';

  @override
  String get repairBookmarksSub => 'Crée un sommaire à partir des titres trouvés dans le texte';

  @override
  String get repairPreview => 'Pages lisibles';

  @override
  String get repairPagesRender => 'Rendu local';

  @override
  String repairPageRenders(int page) {
    return 'Page $page';
  }

  @override
  String get repairLocalShort => 'Sur cet appareil • rien n’est envoyé';

  @override
  String get webConvertSave => 'Convertir et enregistrer';

  @override
  String get webEngine => 'Moteur d\'impression prêt (sur le téléphone)';

  @override
  String get webHttps => 'Téléchargement HTTPS';

  @override
  String get webLoading => 'Chargement…';

  @override
  String webLoaded(String seconds) {
    return 'Chargé • $seconds s';
  }

  @override
  String get webHint => 'Saisissez ou collez une adresse web';

  @override
  String get webLivePreview => 'Aperçu en direct';

  @override
  String get webPreviewStale => 'Options modifiées : touchez Aperçu';

  @override
  String get webGuides => 'Afficher les marges';

  @override
  String get webGuidesSub => 'Trace les marges sur l\'aperçu seulement';

  @override
  String get webCaptureMode => 'Mode de capture';

  @override
  String get webReader => 'Lecture épurée';

  @override
  String get webReaderSub => 'Article seul, sans menus ni pubs';

  @override
  String get webExact => 'Page web exacte';

  @override
  String get webExactSub => 'Comme le site l’imprime';

  @override
  String get webCleansing => 'Nettoyage';

  @override
  String get webBanners => 'Masquer les bannières cookies';

  @override
  String get webBannersSub => 'Masquées dans le PDF seulement ; rien n’est accepté à votre place';

  @override
  String get webLight => 'Imprimer en couleurs claires';

  @override
  String get webLightSub => 'Fond blanc même sur les sites sombres';

  @override
  String get webExpand => 'Déplier les sections';

  @override
  String get webExpandSub => 'Ouvre les sections repliées pour imprimer leur texte';

  @override
  String get webIso => 'ISO 216 / US';

  @override
  String get webMarginWidth => 'Marges';

  @override
  String get webMarginNarrow => 'Étroites (6 mm)';

  @override
  String get webMarginNormal => 'Normales (13 mm)';

  @override
  String get webMarginNone => 'Aucune (0 mm)';

  @override
  String get formsTabFillComplete => 'Remplir';

  @override
  String get formsTabExport => 'Exporter';

  @override
  String get formsFlattenSave => 'Aplatir et enregistrer';

  @override
  String get formsReset => 'Effacer mes saisies';

  @override
  String get formsProgress => 'Progression';

  @override
  String formsProgressValue(int done, int total, int percent) {
    return '$done / $total champs ($percent %)';
  }

  @override
  String get formsValid => 'Remplissable';

  @override
  String formsFilledPending(int filled, int pending) {
    return '$filled remplis • $pending restants';
  }

  @override
  String get formsExportTitle => 'Exporter les données';

  @override
  String get formsExportSub => 'Les valeurs actuelles (y compris vos saisies non enregistrées)';

  @override
  String get formsExportCsv => 'Tableur (.csv)';

  @override
  String get formsExportCsvSub => 'Champ, page et valeur par ligne';

  @override
  String get formsExportJson => 'Fichier de données (.json)';

  @override
  String get formsExportJsonSub => 'Nom du champ → valeur, pour d’autres apps';

  @override
  String formsRemain(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count champs restants', one: '$count champ restant');
    return '$_temp0';
  }

  @override
  String formsNext(String field) {
    return 'Suivant : $field';
  }

  @override
  String get formsJump => 'Aller';

  @override
  String get formsAutofill => 'Profil de remplissage';

  @override
  String get formsOnDevice => 'Sur cet appareil';

  @override
  String get formsProfileEmpty => 'Pas encore de profil';

  @override
  String get formsProfileEmptySub => 'Enregistrez nom, e-mail, adresse… pour remplir les champs correspondants';

  @override
  String formsProfileMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Remplit $count champs vides', one: 'Remplit 1 champ vide', zero: 'Aucun champ vide correspondant');
    return '$_temp0';
  }

  @override
  String get formsApply => 'Appliquer';

  @override
  String formsAutofilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count champs remplis', one: '1 champ rempli', zero: 'Rien à remplir');
    return '$_temp0';
  }

  @override
  String get formsProfileTitle => 'Profil de remplissage';

  @override
  String get formsProfileLocal => 'Stocké uniquement sur ce téléphone. Seuls les champs vides correspondants sont remplis.';

  @override
  String get formsProfileFullName => 'Nom complet';

  @override
  String get formsProfileFirst => 'Prénom';

  @override
  String get formsProfileLast => 'Nom';

  @override
  String get formsProfileEmail => 'E-mail';

  @override
  String get formsProfilePhone => 'Téléphone';

  @override
  String get formsProfileCompany => 'Entreprise';

  @override
  String get formsProfileAddress => 'Adresse';

  @override
  String get formsProfileCity => 'Ville';

  @override
  String get formsProfilePostcode => 'Code postal';

  @override
  String get formsProfileCountry => 'Pays';

  @override
  String get formsEditable => 'Champ modifiable';

  @override
  String get formsSelected => 'Choisi';

  @override
  String get formsToolbox => 'Outils de création';

  @override
  String get formsToolboxSub => 'Ouvre l\'éditeur';

  @override
  String get formsAddText => '+ Champ texte';

  @override
  String get formsAddCheckbox => '+ Case à cocher';

  @override
  String get formsAddSignature => '+ Ligne de signature';

  @override
  String get readSleepTimer => 'Minuterie';

  @override
  String get readRemaining => 'Cette page';

  @override
  String readMinutesShort(int minutes) {
    return '~$minutes min';
  }

  @override
  String get readSyncView => 'Texte synchronisé';

  @override
  String get readPageView => 'Vue de la page';

  @override
  String get readTapToJump => 'Touchez pour aller';

  @override
  String get readAutoScrollOn => 'Défilement auto : activé';

  @override
  String get readAutoScrollOff => 'Défilement auto : désactivé';

  @override
  String readSentenceShort(int n) {
    return 'Phrase $n';
  }

  @override
  String get readDeviceVoice => 'Voix du téléphone, hors ligne';

  @override
  String get readSpeed => 'Vitesse de lecture';

  @override
  String get readPauseBetween => 'Pause entre les phrases';

  @override
  String get readEnhancements => 'Options d\'écoute';

  @override
  String get readKeepAwake => 'Garder l\'écran allumé';

  @override
  String get readKeepAwakeSub => 'Le téléphone ne se verrouille pas pendant la lecture';

  @override
  String get readSkipMargins => 'Ignorer en-têtes et pieds de page';

  @override
  String get readSkipMarginsSub => 'Les numéros de page et lignes courtes tout en haut ou en bas ne sont pas lus';

  @override
  String get readAutoScroll => 'Suivre la lecture';

  @override
  String get readAutoScrollSub => 'Garde la phrase lue à l’écran';

  @override
  String hfApplyTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Appliquer à $count pages', one: 'Appliquer à 1 page', zero: 'Appliquer');
    return '$_temp0';
  }

  @override
  String get hfReset => 'Réinitialiser';

  @override
  String hfPreviewing(int page, int total) {
    return 'Aperçu page $page sur $total';
  }

  @override
  String hfPg(int page) {
    return 'P. $page';
  }

  @override
  String get hfLiveRender => 'Rendu en direct';

  @override
  String get hfMirrorsCaption => 'Les modifications s\'affichent sur toutes les pages choisies';

  @override
  String get hfHeaderSetup => 'En-tête';

  @override
  String get hfFooterSetup => 'Pied de page';

  @override
  String get hfTokensRules => 'Variables et règles';

  @override
  String get hfHeaderSlots => 'En-tête en 3 zones';

  @override
  String get hfFooterSlots => 'Pied de page en 3 zones';

  @override
  String get hfSlotsSub => 'Texte et valeurs dynamiques, de gauche à droite';

  @override
  String get hfAutoAlign => 'Alignement auto';

  @override
  String get hfLeftSlot => 'Zone gauche';

  @override
  String get hfCenterSlot => 'Zone centrale';

  @override
  String get hfRightSlot => 'Zone droite';

  @override
  String get hfBlankSlot => 'Rien dans cette zone';

  @override
  String hfValue(String value) {
    return 'Valeur : $value';
  }

  @override
  String get hfDynamic => 'Dynamique';

  @override
  String get hfLocalized => 'Localisé';

  @override
  String get hfTypography => 'Typographie et style';

  @override
  String get hfTypographySub => 'Police, taille, graisse et filet';

  @override
  String get hfTypeSize => 'Taille';

  @override
  String get hfWeight => 'Graisse';

  @override
  String get hfRegular => 'Normal';

  @override
  String get hfInk => 'Couleur d\'encre';

  @override
  String get hfTopMargin => 'Marge du haut';

  @override
  String get hfBottomMargin => 'Marge du bas';

  @override
  String get hfTokens => 'Valeurs dynamiques';

  @override
  String get hfTokensSub => 'Touchez-en une pour l’ajouter à la zone de texte choisie';

  @override
  String get hfTokensHint => 'Les valeurs sont calculées pour chaque page à l’enregistrement.';

  @override
  String hfDateFormatSub(String date) {
    return 'Utilisé par la zone date et $date';
  }

  @override
  String get hfScopeTitle => 'Pages et exceptions';

  @override
  String get hfScopeSub => 'Où ajouter en-têtes et pieds de page';

  @override
  String get hfAllPagesSub => 'Désactivé : choisir une plage';

  @override
  String get hfEffectiveScope => 'Pages concernées :';

  @override
  String hfScopePages(String pages, int count) {
    return 'Pages $pages ($count au total)';
  }

  @override
  String get hfScopeNone => 'Aucune page';

  @override
  String get ocrRun => 'Lancer l\'OCR';

  @override
  String ocrTestPage(int page) {
    return 'Tester la page $page';
  }

  @override
  String get ocrHasTextLayer => 'Couche texte présente';

  @override
  String get ocrScanDetected => 'Page scannée (sans texte)';

  @override
  String get ocrOnDeviceEngine => 'Moteur 100 % local';

  @override
  String get ocrNoUpload => 'Rien n’est envoyé : la reconnaissance a lieu sur ce téléphone';

  @override
  String get ocrProfile => 'Profil de reconnaissance';

  @override
  String get ocrAccuracy => 'Précision maximale';

  @override
  String get ocrAccuracySub => 'Lecture à 400 DPI : petits caractères et tableaux denses ; plus lent';

  @override
  String get ocrBalanced => 'Équilibré';

  @override
  String get ocrBalancedSub => '300 DPI : le meilleur choix pour la plupart des documents';

  @override
  String get ocrSpeed => 'Brouillon rapide';

  @override
  String get ocrSpeedSub => '200 DPI : texte simple et gros caractères ; le plus rapide';

  @override
  String get ocrEnhance => 'Nettoyage du contraste';

  @override
  String get ocrEnhanceSub => 'Passe en gris et renforce les scans pâles ou colorés avant la lecture';

  @override
  String get ocrTextLayer => 'Couche texte interactive';

  @override
  String ocrConfidence(int percent) {
    return 'Confiance $percent %';
  }

  @override
  String get ocrTestHint => 'Touchez « Tester la page » pour voir ce que lit le moteur avant de traiter tout le document.';

  @override
  String get ocrCopyAll => 'Tout copier';

  @override
  String get ocrRawScan => 'Page d’origine';

  @override
  String get ocrExtracted => 'Texte extrait';

  @override
  String get ocrNothingRead => 'Aucun texte reconnu sur cette page.';

  @override
  String get ocrOutput => 'Résultat';

  @override
  String get ocrEmbedLayer => 'Ajouter une couche texte invisible';

  @override
  String get ocrExtractTxt => 'Extraire le texte (.txt)';

  @override
  String get ocrCopyToo => 'Copier aussi le texte dans le presse-papiers';

  @override
  String p2iConvertTo(String format, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Convertir en $format ($count pages)', one: 'Convertir en $format (1 page)');
    return '$_temp0';
  }

  @override
  String get p2iOnDevice => 'Traité sur cet appareil • rien n’est envoyé';

  @override
  String get p2iReady => 'Prêt';

  @override
  String get p2iReplace => 'Changer de fichier';

  @override
  String get p2iInspect => 'Aperçu rapide';

  @override
  String get p2iPngTitle => 'PNG (sans perte)';

  @override
  String get p2iResolutionSub => 'Netteté et poids';

  @override
  String get p2iArchival => 'Archivage';

  @override
  String get p2iArchivalSub => 'Détail maximal ; fichiers très lourds';

  @override
  String get p2iFidelity => 'Qualité JPG';

  @override
  String get p2iSmaller => 'Fichiers plus légers';

  @override
  String get p2iSharper => 'Plus net';

  @override
  String get p2iColor => 'Profil de couleur';

  @override
  String get p2iGrayscale => 'Niveaux de gris';

  @override
  String get p2iZip => 'Regrouper dans un .zip';

  @override
  String get p2iZipSub => 'Un seul fichier au lieu d’une image par page, facile à envoyer';

  @override
  String get p2iAssetsOnly => 'Extraire seulement les images';

  @override
  String get p2iAssetsOnlySub => 'Les photos et logos du PDF, pas les pages entières';

  @override
  String p2iSelectAll(int count) {
    return 'Tout choisir ($count)';
  }

  @override
  String p2iSelectedN(int count) {
    return 'Pages choisies ($count)';
  }

  @override
  String p2iShowAll(int count) {
    return 'Afficher les $count pages';
  }

  @override
  String readingMinutesLeft(int minutes) {
    return '~$minutes min restantes';
  }

  @override
  String get readingCleanReflow => 'Texte épuré';

  @override
  String get readingOriginalPage => 'Page d’origine';

  @override
  String get readingMargins => 'Marges';

  @override
  String readingPg(int page, int total) {
    return 'P. $page / $total';
  }

  @override
  String get studyCrossQa => 'Questions croisées';

  @override
  String get studyComparative => 'Comparatif';

  @override
  String get studyExamQuiz => 'Quiz d\'examen';

  @override
  String get studyBundle => 'Lot d\'étude actif';

  @override
  String studyDocLabel(String label) {
    return 'Doc $label';
  }

  @override
  String studyIndexed(int percent) {
    return '$percent % de texte';
  }

  @override
  String studyBundleReady(int count) {
    return 'Lu sur cet appareil : $count passages prêts à citer';
  }

  @override
  String get zoomHint => 'Pincez avec deux doigts pour zoomer';

  @override
  String get moreBelow => 'Plus d’options plus bas';

  @override
  String get savedOk => 'Enregistré avec succès';

  @override
  String get viewFile => 'Voir le fichier';

  @override
  String get unsavedTitle => 'Modifications non enregistrées';

  @override
  String get unsavedBody => 'Enregistrer vos modifications avant de partir ? Si vous les abandonnez, le document d’origine reste intact.';

  @override
  String get unsavedSave => 'Enregistrer et continuer';

  @override
  String get unsavedDiscard => 'Abandonner les modifications';

  @override
  String get searchRecent => 'Recherches récentes';

  @override
  String get searchClearHistory => 'Effacer l’historique';

  @override
  String searchRemoveItem(String item) {
    return 'Retirer $item de l’historique';
  }

  @override
  String get vaultTitle => 'PDF NOVA Vault Sync';

  @override
  String get vaultOff => 'Désactivée';

  @override
  String get vaultUpToDate => 'À jour';

  @override
  String get vaultSyncing => 'Synchronisation…';

  @override
  String get vaultOffline => 'Hors ligne';

  @override
  String get vaultFailed => 'Échec de la synchronisation';

  @override
  String get vaultRemoved => 'Retiré du coffre';

  @override
  String vaultLastSync(String time) {
    return 'Dernière synchro $time';
  }

  @override
  String get vaultNever => 'Pas encore synchronisé';

  @override
  String vaultProgress(String done, String total) {
    return '$done sur $total';
  }

  @override
  String vaultPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count modifications en attente d’envoi', one: '$count modification en attente d’envoi');
    return '$_temp0';
  }

  @override
  String vaultConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents modifiés sur deux appareils : les deux versions sont conservées',
      one: '$count document modifié sur deux appareils : les deux versions sont conservées',
    );
    return '$_temp0';
  }

  @override
  String get vaultWhat1 => 'Garde vos documents, noms, dossiers et étiquettes identiques sur tous vos téléphones et tablettes.';

  @override
  String get vaultWhat2 => 'Tout est chiffré sur cet appareil (AES-256-GCM) avant l’envoi. Le serveur ne stocke que des données chiffrées.';

  @override
  String get vaultWhat3 => 'Votre code de coffre est la clé : PDF NOVA ne peut ni lire vos documents ni récupérer un code perdu.';

  @override
  String get vaultDeviceName => 'Nom de cet appareil';

  @override
  String get vaultDeviceNameDefault => 'Mon téléphone';

  @override
  String get vaultCreate => 'Créer un coffre sur cet appareil';

  @override
  String get vaultConnect => 'Rejoindre un coffre existant';

  @override
  String get vaultCodeLabel => 'Code du coffre';

  @override
  String get vaultCodeHint => 'Collez ou saisissez le code affiché sur votre autre appareil';

  @override
  String get vaultCodeInvalid => 'Ce code est incomplet ou contient une faute de frappe.';

  @override
  String get vaultCodeWrong => 'Aucun coffre ne correspond à ce code.';

  @override
  String get vaultConnectAction => 'Rejoindre';

  @override
  String get vaultCodeTitle => 'Votre code de coffre';

  @override
  String get vaultCodeBody =>
      'Saisissez ce code sur votre autre appareil pour le connecter. Gardez-le en lieu sûr : toute personne qui l’a peut ouvrir votre coffre, et il est irrécupérable si vous le perdez.';

  @override
  String get vaultCodeSaved => 'J’ai enregistré mon code';

  @override
  String get vaultCopyCode => 'Copier le code';

  @override
  String get vaultShowCode => 'Afficher le code du coffre';

  @override
  String get vaultSyncNow => 'Synchroniser';

  @override
  String vaultUsage(int count, String size, String max) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documents', one: '1 document', zero: '0 document');
    return '$_temp0 · $size utilisés sur $max';
  }

  @override
  String get vaultDevices => 'Appareils';

  @override
  String get vaultThisDevice => 'Cet appareil';

  @override
  String vaultLastSeen(String time) {
    return 'Vu $time';
  }

  @override
  String get vaultRemoveDevice => 'Retirer l’appareil';

  @override
  String vaultRemoveDeviceBody(String name) {
    return '$name arrête de se synchroniser. Ses documents y restent.';
  }

  @override
  String get vaultTurnOff => 'Désactiver sur cet appareil';

  @override
  String get vaultTurnOffBody => 'Cet appareil quitte le coffre. Vos documents restent sur ce téléphone et dans le coffre.';

  @override
  String get vaultDelete => 'Supprimer le coffre du serveur';

  @override
  String get vaultDeleteBody => 'Tout le contenu du coffre est supprimé et tous les appareils cessent la synchronisation. Les documents de vos appareils sont conservés.';

  @override
  String get vaultConflictNote => 'Un document modifié sur deux appareils avant leur synchronisation est conservé en double : rien n’est écrasé.';

  @override
  String get vaultNotAvailable => 'Vault Sync nécessite le serveur PDF NOVA, absent de cette version.';

  @override
  String get vaultRemovedBody => 'Cet appareil a été retiré du coffre depuis un autre appareil. Configurez-le à nouveau pour synchroniser.';

  @override
  String get vaultSetUpAgain => 'Configurer à nouveau';

  @override
  String get vaultErrorFull => 'Le coffre est plein.';

  @override
  String get vaultSetupTitle => 'Configurer Vault Sync';

  @override
  String get infoWhat => 'À quoi ça sert';

  @override
  String get infoStatus => 'État actuel';

  @override
  String get infoRequired => 'Ce qu’il faut';

  @override
  String get cloudAiWhat1 => 'Résumés, réponses, traduction et aide aux révisions par l’IA.';

  @override
  String get cloudAiWhat2 => 'Seul le texte nécessaire est envoyé, après votre accord. Rien n’est conservé sur le serveur.';

  @override
  String get cloudAiReady => 'Prêt : le traitement cloud est activé.';

  @override
  String get cloudAiOfflineOn => 'En pause : le mode hors ligne est activé, rien n’est envoyé.';

  @override
  String get cloudAiMissing => 'Indisponible dans cette version : aucun serveur PDF NOVA n’est configuré.';

  @override
  String get cloudAiNeeds => 'Une connexion internet et le traitement cloud activé (mode hors ligne désactivé).';

  @override
  String get toolCertSign => 'Signature par certificat';

  @override
  String get toolCertSignSub => 'Signer avec votre certificat .p12 / .pfx';

  @override
  String certCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count certificats', one: '1 certificat', zero: 'Non configuré');
    return '$_temp0';
  }

  @override
  String get certImport => 'Importer un certificat (.p12 / .pfx)';

  @override
  String get certPassword => 'Mot de passe du certificat';

  @override
  String get certPasswordWrong => 'Mot de passe incorrect, ou ce fichier n’est pas un certificat.';

  @override
  String certIssuedTo(String name) {
    return 'Délivré à $name';
  }

  @override
  String certIssuedBy(String name) {
    return 'Délivré par $name';
  }

  @override
  String certValidRange(String from, String to) {
    return 'Valide du $from au $to';
  }

  @override
  String get certExpired => 'Expiré';

  @override
  String get certDelete => 'Supprimer le certificat';

  @override
  String get certDeleteBody => 'Le certificat est retiré de PDF NOVA. Les PDF déjà signés gardent leur signature.';

  @override
  String get certSignAction => 'Signer avec le certificat';

  @override
  String get certReason => 'Motif (facultatif)';

  @override
  String get certLocation => 'Lieu (facultatif)';

  @override
  String get certVisible => 'Afficher un cadre de signature sur la dernière page';

  @override
  String get certChoose => 'Certificat';

  @override
  String certSignedBy(String name) {
    return 'Signé numériquement par $name';
  }

  @override
  String get certWhat1 => 'Prouve qui a signé le PDF et montre s’il a été modifié ensuite (PAdES/CAdES, SHA-256).';

  @override
  String get certWhat2 => 'Différent de Signer un PDF, qui place une image de votre signature sur la page.';

  @override
  String get certNeeds =>
      'Un fichier de certificat (.p12 ou .pfx) de votre organisation ou d’une autorité de certification, et son mot de passe. Le mot de passe est demandé à chaque signature et n’est jamais enregistré.';

  @override
  String get certStoredHere => 'Les certificats importés restent dans le stockage privé de PDF NOVA sur cet appareil.';

  @override
  String get certNoneYet => 'Aucun certificat importé.';

  @override
  String get translateEngineDevice => 'Traduction sur l’appareil prête';

  @override
  String get translateStaysHere => 'Reste sur ce téléphone';

  @override
  String translateModelReady(String language) {
    return '$language : modèle prêt';
  }

  @override
  String translateModelMissing(String language) {
    return '$language : modèle non téléchargé (environ 30 Mo)';
  }

  @override
  String get translateDownloadModels => 'Télécharger les modèles';

  @override
  String translateDownloading(String language) {
    return 'Téléchargement du modèle $language…';
  }

  @override
  String get translateManageModels => 'Gérer les modèles de langue';

  @override
  String get translateModelsBody => 'Chaque modèle fait environ 30 Mo. Les modèles téléchargés sont réutilisés et fonctionnent sans internet. L’anglais est intégré.';

  @override
  String get translateModelDownloaded => 'Téléchargé';

  @override
  String get translateModelNotDownloaded => 'Non téléchargé';

  @override
  String get translateModelBuiltIn => 'Intégré';

  @override
  String get translateModelFailed => 'Le modèle n’a pas pu être téléchargé. Vérifiez votre connexion et réessayez.';

  @override
  String get translateSourceAuto => 'Détecter automatiquement';

  @override
  String get translateSourceLanguage => 'Langue source';

  @override
  String get translateCloudOnly => 'IA cloud uniquement';

  @override
  String get translateNeedSource => 'Choisissez la langue source : le texte est trop court pour la détecter.';

  @override
  String translateDeviceProgress(int done, int total) {
    return 'Traduction sur ce téléphone… $done/$total';
  }

  @override
  String get readExportMp3 => 'Exporter en MP3';

  @override
  String get readExportTitle => 'Enregistrer en fichier audio';

  @override
  String get readExportBody => 'Les pages sont lues avec la voix et la vitesse choisies, puis enregistrées en MP3 lisible partout. Tout se passe sur ce téléphone.';

  @override
  String get readExportThisPage => 'Cette page';

  @override
  String get readExportAll => 'Toutes les pages';

  @override
  String get readExportRange => 'Plage de pages';

  @override
  String get readExportGenerate => 'Créer le MP3';

  @override
  String readExportReading(int done, int total) {
    return 'Lecture du texte… $done/$total';
  }

  @override
  String readExportProgress(int done, int total) {
    return 'Création de l’audio… partie $done sur $total';
  }

  @override
  String readExportReady(String duration, String size) {
    return 'MP3 prêt · $duration · $size';
  }

  @override
  String get readExportSave => 'Enregistrer le MP3';

  @override
  String get readExportNoText => 'Ces pages n’ont pas de texte lisible.';

  @override
  String get readExportFailed => 'L’audio n’a pas pu être créé avec le moteur vocal de ce téléphone.';

  @override
  String get readPreviewPlay => 'Écouter l’aperçu';

  @override
  String get readPreviewPause => 'Mettre l’aperçu en pause';

  @override
  String get readingFontFamily => 'Police';

  @override
  String get readingDyslexic => 'Dyslexie';

  @override
  String get readingSize => 'Taille';

  @override
  String get readingLeading => 'Interligne';

  @override
  String readingMinShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get readingNotes => 'Notes';

  @override
  String readingNoteFor(int page) {
    return 'Note pour la page $page';
  }

  @override
  String get readingNoteHint => 'Écrire une note…';

  @override
  String get readingNoNotes => 'Aucune note. Les notes restent liées à leur page.';

  @override
  String get readingSaveNote => 'Enregistrer la note';

  @override
  String get readingToc => 'Table des matières';

  @override
  String get readingNightToggle => 'Lecture de nuit';

  @override
  String get readingBackToReading => 'Retour au mode lecture';

  @override
  String get readExportNote => 'La création de l’audio peut prendre environ une minute pour les longs documents.';

  @override
  String readExportSections(int done, int total) {
    return 'Création de l’audio… $done / $total sections';
  }

  @override
  String readExportEtaSec(int seconds) {
    return 'Temps estimé : ~$seconds s';
  }

  @override
  String readExportEtaMin(int minutes) {
    return 'Temps estimé : ~$minutes min';
  }

  @override
  String get readVoiceAuto => 'Système (auto)';

  @override
  String get readVoiceFemale => 'Féminine';

  @override
  String get readVoiceMale => 'Masculine';

  @override
  String homeCtaTitle(int count) {
    return 'Découvrez plus de $count outils PDF';
  }

  @override
  String get homeCtaBody => 'Tout ce qu’il faut pour vos documents : modifier, convertir, signer et plus.';

  @override
  String get homeCtaExplore => 'Voir les outils';

  @override
  String get homeCtaUpgrade => 'Passer à Pro';

  @override
  String get scanQualityTitle => 'Reprendre cette page ?';

  @override
  String get scanQualityBlurry => 'semble floue';

  @override
  String get scanQualityDark => 'trop sombre';

  @override
  String get scanQualityBright => 'trop claire';

  @override
  String get scanQualityCutOff => 'un coin est coupé';

  @override
  String get scanQualityPerspective => 'angle très prononcé';

  @override
  String get scanQualityLowConfidence => 'coins incertains';

  @override
  String get scanQualityBorder => 'le contour inclut peut-être le bureau';

  @override
  String get scanAlignPage => 'Alignez la page';

  @override
  String editFontDetected(String family, String style, String size) {
    return 'Détecté : $family · $style · $size pt';
  }

  @override
  String get editFontRegular => 'Normal';

  @override
  String get editFontLight => 'Léger';

  @override
  String get editFontThin => 'Fin';

  @override
  String get editFontExtraLight => 'Extra-léger';

  @override
  String get editFontMedium => 'Moyen';

  @override
  String get editFontSemiBold => 'Demi-gras';

  @override
  String get editFontExtraBold => 'Extra-gras';

  @override
  String get editFontBlack => 'Noir';

  @override
  String editFontSameFamily(String family) {
    return 'Même famille : $family (police complète)';
  }

  @override
  String get editFontOriginal => 'Police d’origine';

  @override
  String editFontMetric(String family) {
    return 'Compatible en métrique : $family';
  }

  @override
  String editFontSubstitute(String family) {
    return 'Remplacement : $family (la plus proche)';
  }

  @override
  String get editFontFailed => 'Aucune police disponible ne peut écrire ce texte : l’original est conservé.';

  @override
  String get editTextLonger => 'Plus long que l’original :';

  @override
  String get editFitSize => 'Ajuster';

  @override
  String get editFitExpand => 'Étendre';

  @override
  String get editFitWrap => 'Retour à la ligne';

  @override
  String get editResetStyle => 'Rétablir l’original';

  @override
  String get accentCrimson => 'Rouge PDF NOVA';

  @override
  String get ocrEditNoTextTitle => 'Aucun texte modifiable détecté';

  @override
  String get ocrEditNoTextBody => 'Cette page semble être un scan ou une image. L’OCR peut transformer ses mots en lignes modifiables ; l’original reste dessous.';

  @override
  String get ocrEditAction => 'Rendre le texte modifiable (OCR)';

  @override
  String get ocrEditRerun => 'Relancer l’OCR';

  @override
  String get ocrEditSheetTitle => 'Rendre le texte modifiable';

  @override
  String get ocrEditSheetBody => 'Le texte est reconnu sur cet appareil. Le scan reste dessous et rien ne change dans votre fichier avant l’enregistrement.';

  @override
  String get ocrEditLanguage => 'Langue';

  @override
  String get ocrEditPages => 'Pages';

  @override
  String get ocrEditScopeCurrent => 'Page actuelle';

  @override
  String get ocrEditScopeSelected => 'Pages choisies';

  @override
  String get ocrEditScopeAll => 'Document entier';

  @override
  String get ocrEditStart => 'Reconnaître le texte';

  @override
  String ocrEditProgress(int page, int total) {
    return 'Reconnaissance du texte · Page $page / $total';
  }

  @override
  String ocrEditDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes sont maintenant modifiables. Touchez-en une pour la modifier.',
      one: '$count ligne est maintenant modifiable. Touchez-la pour la modifier.',
    );
    return '$_temp0';
  }

  @override
  String get ocrEditNone => 'Aucun texte trouvé sur ces pages.';

  @override
  String get ocrEditCancelled => 'Reconnaissance annulée. Rien n’a été modifié.';

  @override
  String get ocrEditHint => 'Texte reconnu : touchez une ligne pour la modifier ou faites-la glisser.';

  @override
  String get ocrEditRecognized => 'Reconnu par OCR · style estimé d’après le scan';

  @override
  String get ocrEditBody => 'Le scan reste dessous : cette ligne est recouverte d’un fond assorti au papier et votre texte est écrit par-dessus.';

  @override
  String get cloudConnecting => 'Connexion…';

  @override
  String cloudConnectedAs(String account) {
    return 'Connecté · $account';
  }

  @override
  String get cloudSyncing => 'Synchronisation…';

  @override
  String get cloudAuthExpired => 'Authentification expirée';

  @override
  String get cloudReconnect => 'Reconnecter';

  @override
  String get cloudFailed => 'Échec de la connexion';

  @override
  String get cloudOffline => 'Hors ligne';

  @override
  String get cloudDisconnect => 'Déconnecter';

  @override
  String cloudDisconnectTitle(String drive) {
    return 'Déconnecter $drive ?';
  }

  @override
  String get cloudDisconnectBody => 'PDF NOVA retire son accès à ce compte sur cet appareil. Les fichiers déjà dans votre bibliothèque restent.';

  @override
  String cloudDisconnected(String drive) {
    return '$drive déconnecté';
  }

  @override
  String get cloudBrowse => 'Parcourir';

  @override
  String get cloudUploadFromLibrary => 'Envoyer un fichier';

  @override
  String get cloudFromDrive => 'Depuis un stockage cloud';

  @override
  String get cloudSaveTo => 'Enregistrer dans le cloud';

  @override
  String get cloudPickDrive => 'Choisir un stockage';

  @override
  String get cloudNoDrives => 'Aucun stockage cloud n’est encore connecté.';

  @override
  String cloudSearchHint(String drive) {
    return 'Rechercher dans $drive';
  }

  @override
  String get cloudSupportedOnly => 'PDF, Office et images uniquement';

  @override
  String get cloudEmptyFolder => 'Rien ici';

  @override
  String get cloudEmptyFolderBody => 'Ce dossier ne contient aucun fichier que PDF NOVA peut ouvrir.';

  @override
  String cloudDownloading(String name) {
    return 'Téléchargement de $name';
  }

  @override
  String cloudUploading(String name) {
    return 'Envoi de $name';
  }

  @override
  String cloudImported(String name) {
    return '$name ajouté à votre bibliothèque';
  }

  @override
  String get cloudSaveHere => 'Enregistrer ici';

  @override
  String get cloudPickLibrary => 'Ouvrez une bibliothèque de documents pour y enregistrer';

  @override
  String cloudSavedTo(String drive) {
    return 'Enregistré dans $drive';
  }

  @override
  String cloudConflictTitle(String name) {
    return '« $name » existe déjà';
  }

  @override
  String get cloudConflictBody => 'Un fichier portant ce nom se trouve déjà dans ce dossier.';

  @override
  String get cloudKeepBoth => 'Garder les deux';

  @override
  String get cloudReplace => 'Remplacer';

  @override
  String get cloudRootFiles => 'Mes fichiers';

  @override
  String get cloudRootSites => 'Sites';

  @override
  String get cloudLoadMore => 'Afficher plus';

  @override
  String get cloudCancelled => 'Annulé. Rien n’a été modifié.';

  @override
  String get cloudErrAuth => 'Votre connexion a expiré. Reconnectez-vous pour continuer.';

  @override
  String get cloudErrOffline => 'Vous êtes hors ligne ou le mode hors ligne est activé. Rien n’a été envoyé.';

  @override
  String get cloudErrRate => 'Le service est occupé. Réessayez dans un instant.';

  @override
  String get cloudErrNotFound => 'Cet élément n’existe plus sur le stockage.';

  @override
  String get cloudErrScope => 'PDF NOVA n’a pas l’autorisation pour cela. Reconnectez-vous et autorisez l’accès.';

  @override
  String get cloudErrUnknown => 'Un problème est survenu avec le stockage. Réessayez.';

  @override
  String get accountTitle => 'Compte PDF NOVA';

  @override
  String get accountOptionalBody => 'Facultatif. Tous les outils locaux fonctionnent sans compte. Connectez-vous pour retrouver Pro et vos préférences sur vos appareils.';

  @override
  String get accountSignIn => 'Se connecter';

  @override
  String get accountCreate => 'Créer un compte';

  @override
  String get accountContinueWithout => 'Continuer sans compte';

  @override
  String get accountConfigRequired => 'Configuration requise';

  @override
  String get accountConfigRequiredBody => 'Les comptes ne sont pas configurés dans cette version de PDF NOVA. Tous les outils locaux fonctionnent sans compte.';

  @override
  String get accountProfile => 'Profil';

  @override
  String get accountEmailUnverified => 'E-mail non vérifié';

  @override
  String get accountResendVerification => 'Renvoyer l’e-mail de vérification';

  @override
  String get accountVerificationSent => 'E-mail de vérification envoyé';

  @override
  String get accountSubscription => 'Abonnement';

  @override
  String get accountPlanPro => 'PDF NOVA Pro';

  @override
  String get accountPlanFree => 'Offre gratuite';

  @override
  String get accountProFromAccount => 'Pro restauré depuis votre compte';

  @override
  String get accountManage => 'Gérer';

  @override
  String get accountCloudDrives => 'Stockages cloud connectés';

  @override
  String get accountSync => 'Synchronisation';

  @override
  String get accountSyncBody => 'Vault Sync chiffré de bout en bout';

  @override
  String get accountSecurity => 'Sécurité';

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get accountSignedOut => 'Déconnecté. Les outils locaux continuent de fonctionner.';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Mot de passe';

  @override
  String get accountName => 'Nom (facultatif)';

  @override
  String get accountShowPassword => 'Afficher le mot de passe';

  @override
  String get accountForgotPassword => 'Mot de passe oublié ?';

  @override
  String accountResetSent(String email) {
    return 'Si un compte existe pour $email, un lien de réinitialisation est en route.';
  }

  @override
  String get accountOr => 'ou';

  @override
  String get accountContinueGoogle => 'Continuer avec Google';

  @override
  String get accountContinueMicrosoft => 'Continuer avec Microsoft';

  @override
  String get accountNoAccount => 'Pas encore de compte ? Créez-en un';

  @override
  String get accountHaveAccount => 'Déjà un compte ? Connectez-vous';

  @override
  String get accountCreated => 'Compte créé. Consultez votre boîte de réception pour vérifier votre e-mail.';

  @override
  String get accountPasswordRule => 'Au moins 8 caractères';

  @override
  String get accountEmailInvalidField => 'Saisissez une adresse e-mail valide';

  @override
  String get accountErrWrongPassword => 'E-mail ou mot de passe incorrect.';

  @override
  String get accountErrEmailInUse => 'Un compte existe déjà pour cet e-mail.';

  @override
  String get accountErrWeakPassword => 'Ce mot de passe est trop faible. Utilisez au moins 8 caractères.';

  @override
  String get accountErrInvalidEmail => 'Cette adresse e-mail n’est pas valide.';

  @override
  String get accountErrNetwork => 'Pas de connexion. Vérifiez votre réseau et réessayez.';

  @override
  String get accountErrCancelled => 'Connexion annulée.';

  @override
  String get accountErrExpired => 'Authentification expirée. Reconnectez-vous pour continuer.';

  @override
  String get accountErrNotEnabled => 'Non activé pour cette application.';

  @override
  String get accountErrDifferentProvider => 'Cet e-mail utilise déjà un autre mode de connexion. Connectez-vous d’abord avec celui-ci.';

  @override
  String get accountErrTooMany => 'Trop de tentatives. Réessayez plus tard.';

  @override
  String get accountErrUnknown => 'Un problème est survenu. Réessayez.';

  @override
  String get accountChangePassword => 'Changer le mot de passe';

  @override
  String get accountChangePasswordBody => 'Vous déconnecte aussi de vos autres appareils.';

  @override
  String get accountCurrentPassword => 'Mot de passe actuel';

  @override
  String get accountNewPassword => 'Nouveau mot de passe';

  @override
  String get accountPasswordChanged => 'Mot de passe modifié';

  @override
  String get accountSendReset => 'Envoyer un e-mail de réinitialisation';

  @override
  String get accountDelete => 'Supprimer le compte';

  @override
  String get accountDeleteBody => 'Supprime votre compte PDF NOVA et les réglages synchronisés. Les fichiers de cet appareil et vos achats Play sont conservés.';

  @override
  String get accountDeleteReauth => 'Il vous sera demandé de vous reconnecter pour confirmer.';

  @override
  String get accountDeleted => 'Compte supprimé';

  @override
  String get accountSigningIn => 'Connexion…';

  @override
  String get accountServerUnreachable => 'Impossible de joindre le serveur PDF NOVA. Votre compte fonctionne toujours sur cet appareil.';

  @override
  String get accountSignInRequired => 'Connectez-vous pour utiliser cette fonction.';

  @override
  String get vaultSignedOut => 'Connexion requise';

  @override
  String get vaultSignInTitle => 'Connectez-vous pour utiliser Vault Sync';

  @override
  String get vaultSignInBody => 'Vault Sync fonctionne avec votre compte PDF NOVA. Les documents sont chiffrés sur cet appareil avant l’envoi, et les fichiers de cet appareil restent en place.';

  @override
  String get vaultWrongAccount => 'Ce coffre appartient à un autre compte PDF NOVA. Connectez-vous avec ce compte ou désactivez Vault Sync sur cet appareil.';

  @override
  String get vaultLimitReached => 'Ce compte a déjà 3 coffres. Supprimez-en un depuis un appareil qui l’utilise, puis réessayez.';

  @override
  String get vaultPausedOffline => 'Le mode hors ligne est activé : Vault Sync est en pause et vos modifications attendent sur cet appareil.';

  @override
  String get accountEditName => 'Modifier le nom';

  @override
  String get accountNameSaved => 'Nom mis à jour';

  @override
  String get accountDeleteLocal => 'Sur cet appareil, Vault Sync est désactivé et les stockages cloud connectés sont déconnectés. Vos documents restent sur cet appareil.';

  @override
  String get cloudErrTimeout => 'Le stockage n’a pas répondu à temps. Vérifiez votre connexion et réessayez.';

  @override
  String get editLongPressMore => 'Appui long pour en sélectionner d\'autres';

  @override
  String get toolStalled => 'L\'opération prenait trop de temps et a été arrêtée. Votre fichier d\'origine n\'a pas été modifié. Réessayez, ou avec moins de pages.';

  @override
  String get scanPartlySearchableTitle => 'Certaines pages ne sont pas consultables';

  @override
  String scanOcrPartly(String pages) {
    return 'Le texte lu sur la page $pages n\'a pas pu être vérifié (une écriture manuscrite, par exemple) : il n\'a pas été ajouté. Les autres pages sont consultables.';
  }

  @override
  String get accountCheckVerification => 'Actualiser l’état de vérification';

  @override
  String get accountStillUnverified => 'Pas encore vérifiée. Ouvrez le lien de l’e-mail, puis réessayez.';

  @override
  String get accountNowVerified => 'Adresse e-mail vérifiée';

  @override
  String accountResendWait(int seconds) {
    return 'Vous pourrez renvoyer un e-mail dans $seconds s';
  }

  @override
  String get accountContinueFacebook => 'Continuer avec Facebook';

  @override
  String get accountContinueEmail => 'Continuer avec un e-mail';

  @override
  String get filesShowMore => 'Afficher plus';

  @override
  String redactAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count zones', one: '$count zone');
    return '$_temp0';
  }

  @override
  String get redactHowTo => 'Glissez pour marquer le contenu. Touchez une zone pour la déplacer, la redimensionner ou la supprimer.';

  @override
  String get redactConfirmTitle => 'Supprimer définitivement le contenu marqué ?';

  @override
  String get redactConfirmBody => 'Impossible d’annuler une fois le nouveau PDF enregistré.';

  @override
  String get redactConfirmAction => 'Caviarder définitivement';

  @override
  String get redactColor => 'Couleur de caviardage';

  @override
  String get redactConfirmApplyTitle => 'Appliquer le caviardage ?';

  @override
  String get redactConfirmMessage => 'Le caviardage supprime définitivement le contenu sélectionné et ne peut pas être annulé après l’enregistrement.';

  @override
  String get redactConfirmApply => 'Appliquer le caviardage';

  @override
  String get signNotDigitalShort => 'Signature image · sans certificat';

  @override
  String get signSaveToVault => 'Enregistrer au coffre';

  @override
  String get signAddDate => 'Ajouter la date';

  @override
  String get convertUploadPdf => 'Choisir / importer un PDF';

  @override
  String get convertChooseWord => 'Choisir un document Word';

  @override
  String get toolExcelToPdf => 'Excel en PDF';

  @override
  String get toolExcelToPdfSub => 'Tableurs en PDF sur ce téléphone';

  @override
  String get convertChooseExcel => 'Choisir un classeur Excel';

  @override
  String get docFocusEnter => 'Plein écran';

  @override
  String get docFocusExit => 'Quitter le plein écran';

  @override
  String get aiAdsTitle => 'Débloquer cette action IA';

  @override
  String get aiAdsBody => 'Offre gratuite : chaque action IA se débloque après deux courtes publicités. PDF NOVA Pro : tous les outils IA, sans publicité.';

  @override
  String aiAdsStep(int current, int total) {
    return 'Pub $current sur $total';
  }

  @override
  String get aiAdsWatch => 'Regarder la pub';

  @override
  String get aiAdsDismissedBody => 'La publicité a été fermée avant la fin : rien n’a été envoyé à PDF NOVA AI. Votre texte est conservé.';

  @override
  String get aiAdsUnavailableBody => 'Aucune publicité disponible pour le moment : rien n’a été envoyé. Votre texte est conservé. Réessayez, ou passez à Pro pour l’IA sans publicité.';

  @override
  String get aiProOnlyTitle => 'Interroger le PDF et l’étude IA sont Pro';

  @override
  String get aiProOnlyBody =>
      'PDF NOVA Pro inclut Interroger le PDF et les outils d’étude IA, sans publicité. En offre gratuite, les autres outils IA (résumés, tâches, traduction) se débloquent après deux courtes publicités.';

  @override
  String get proRowAiPro => 'Interroger le PDF et étude IA';

  @override
  String get proCellAiAds => '2 pubs chacune';

  @override
  String get settingsQuickBar => 'Notification d’actions rapides';

  @override
  String get settingsQuickBarSub => 'Scanner, modifier, signer, demander à l’IA';

  @override
  String get quickBarDenied => 'Autorisez les notifications de PDF NOVA pour afficher les actions rapides.';

  @override
  String scanObjectsFound(String objects) {
    return 'Sur la page : $objects';
  }

  @override
  String scanObjectsRemoved(String objects) {
    return 'Retiré de la page : $objects';
  }

  @override
  String get scanObjectsRemove => 'Retirer';

  @override
  String get scanObjectFinger => 'Doigt';

  @override
  String get scanObjectPen => 'Stylo';

  @override
  String get scanObjectClip => 'Trombone';

  @override
  String get errProNotVerified => 'PDF NOVA n’a pas pu confirmer votre offre Pro auprès de Google Play. Vérifiez votre connexion ou restaurez votre achat, puis réessayez.';

  @override
  String get premiumLapsedEnded => 'Votre offre Pro a pris fin (expirée, annulée ou remboursée dans Google Play). Vos documents sont intacts ; les publicités et les limites reviennent.';

  @override
  String get premiumLapsedUnconfirmed =>
      'Pro est en pause : Google Play n’a pas confirmé votre offre depuis plus de 14 jours. Connectez-vous à Internet et rouvrez PDF NOVA, ou restaurez votre achat.';

  @override
  String get premiumAwaitingPayment => 'Paiement en attente : Pro démarre dès que Google Play le confirme, même si vous fermez l’application.';

  @override
  String premiumOfflineGrace(String checked, String until) {
    return 'Dernière confirmation de Google Play le $checked. Sans connexion, Pro reste actif jusqu’au $until.';
  }

  @override
  String get myDesigns => 'Mes designs';

  @override
  String get myDesignsSub => 'Votre propre en-tête ou fond (PDF, image ou Word), utilisé comme un modèle';

  @override
  String get myDesignsImport => 'Importer un design';

  @override
  String get myDesignsImported => 'Design ajouté à Mes designs';

  @override
  String get myDesignsEmpty => 'Aucun design pour l’instant';

  @override
  String get myDesignsEmptyBody => 'Importez un PDF, une image (PNG, JPEG) ou un document Word. Il reste sur ce téléphone et devient le fond de nouveaux documents, ou un en-tête pour vos PDF.';

  @override
  String get myDesignsProTitle => 'Mes designs font partie de Pro';

  @override
  String get myDesignsProBody => 'Avec PDF NOVA Pro, importez votre propre en-tête ou fond et utilisez-le comme un modèle intégré. Les modèles gratuits restent disponibles.';

  @override
  String get myDesignsUseAs => 'Créer un document sur ce design';

  @override
  String get myDesignsRenameTitle => 'Renommer le design';

  @override
  String get myDesignsNameHint => 'Nom du design';

  @override
  String get myDesignsDeleteTitle => 'Supprimer ce design ?';

  @override
  String myDesignsDeleteBody(String name) {
    return '« $name » sera retiré de Mes designs. Les documents déjà créés avec ce design ne sont pas modifiés.';
  }

  @override
  String get letterheadMyDesignSub => 'Un design enregistré dans Mes designs, placé derrière chaque page';

  @override
  String get settingsCloudOffInOffline => 'Désactivé en mode hors ligne';

  @override
  String get settingsCertSignSub => 'Vos certificats .p12 / .pfx';

  @override
  String rewardOfferDocs(int count) {
    return 'Regardez une pub pour débloquer $count opérations sur documents de plus';
  }

  @override
  String rewardDocsUnlocked(int count) {
    return '$count opérations sur documents débloquées';
  }

  @override
  String get aiAdsUnlocked => 'Accès à l’IA débloqué';

  @override
  String get rewardOffline => 'Une connexion Internet est nécessaire pour débloquer cette opération.';

  @override
  String get rewardAdNotNow => 'Aucune pub n’est disponible pour le moment.';

  @override
  String get rewardVerifying => 'Vérification de votre pub en cours. Réessayez dans un instant : inutile de la regarder à nouveau.';

  @override
  String get rewardCheckAgain => 'Vérifier à nouveau';

  @override
  String get rewardRejected => 'Cette pub n’a pas pu être vérifiée : rien n’a été débloqué.';

  @override
  String get settingsSecAccount => 'Compte et abonnement';

  @override
  String get settingsSecAppearance => 'Apparence';

  @override
  String get settingsSecDocuments => 'Documents et lecteur';

  @override
  String get settingsSecScan => 'Scan et OCR';

  @override
  String get settingsSecStorage => 'Stockage';

  @override
  String get settingsSecNotifications => 'Notifications et actions rapides';

  @override
  String get settingsSecAbout => 'À propos';

  @override
  String get settingsAccountOptionalSub => 'Facultatif. Les outils locaux n’en ont pas besoin.';

  @override
  String get settingsManageAccount => 'Gérer le compte';

  @override
  String get settingsConnectedAccount => 'Compte connecté';

  @override
  String get settingsQuickBarBlocked => 'Les notifications sont bloquées pour PDF NOVA.';

  @override
  String get premiumRestoreFailed => 'Impossible de restaurer les achats. Réessayez.';

  @override
  String get fontLibSearch => 'Rechercher une police…';

  @override
  String get fontLibDocument => 'Polices du document';

  @override
  String get fontLibRecent => 'Utilisées récemment';

  @override
  String get fontLibSans => 'Sans empattement';

  @override
  String get fontLibSerif => 'Avec empattement';

  @override
  String get fontLibMono => 'Chasse fixe';

  @override
  String get fontLibArabic => 'Arabe';

  @override
  String get fontLibDisplay => 'Fantaisie / manuscrite';

  @override
  String get fontLibCustom => 'Personnalisées';

  @override
  String get fontLibImport => 'Importer une police';

  @override
  String fontLibCompatible(String fonts) {
    return 'Compatible avec $fonts (mêmes largeurs)';
  }

  @override
  String fontLibSimilar(String fonts) {
    return 'Proche de $fonts';
  }

  @override
  String get fontLibDownload => 'Téléchargée à la première utilisation';

  @override
  String fontLibOffline(String family) {
    return '$family n\'est pas encore téléchargée et il n\'y a pas de connexion. Connectez-vous une fois pour l\'utiliser ; elle restera ensuite disponible hors ligne.';
  }

  @override
  String fontLibIntegrity(String family) {
    return '$family n\'a pas pu être vérifiée et n\'a donc pas été utilisée. Réessayez.';
  }

  @override
  String fontLibImported(String family) {
    return 'Police ajoutée : $family';
  }

  @override
  String get fontLibImportTooLarge => 'Ce fichier de police dépasse 15 Mo.';

  @override
  String get fontLibImportInvalid => 'Ce fichier n\'est pas une police TTF ou OTF valide.';

  @override
  String get fontLibImportCollection => 'Les collections de polices (.ttc) ne sont pas prises en charge. Choisissez un seul fichier TTF ou OTF.';

  @override
  String get fontLibImportRestricted => 'La licence de cette police n\'autorise pas son incorporation dans des documents.';

  @override
  String get fontLibNoResults => 'Aucune police trouvée';

  @override
  String get fontLibMedium => 'Moyen';

  @override
  String get fontLibSemiBold => 'Demi-gras';

  @override
  String get fontLibExtraBold => 'Extra-gras';

  @override
  String get bgIce => 'Bleu glacier';

  @override
  String get bgIvory => 'Ivoire chaud';

  @override
  String get bgBeige => 'Beige doux';

  @override
  String get bgSage => 'Sauge';

  @override
  String get bgGray => 'Gris clair';

  @override
  String get accentBurgundy => 'Bordeaux';

  @override
  String get accentCoral => 'Corail';

  @override
  String get accentCyan => 'Cyan';

  @override
  String get accentTeal => 'Bleu canard';

  @override
  String get accentAmber => 'Ambre';

  @override
  String get accentGraphite => 'Graphite';

  @override
  String get colorMore => 'Plus de couleurs';

  @override
  String get colorCustom => 'Personnalisée';

  @override
  String get colorHue => 'Teinte';

  @override
  String get colorSaturation => 'Saturation';

  @override
  String get colorLightness => 'Luminosité';

  @override
  String get scanUseGoogle => 'Passer au scanner de Google';

  @override
  String get scanSwitchingToGoogle => 'Objet détecté · ouverture du scanner de Google';

  @override
  String get scanGoogleUnavailable => 'Le scanner de Google n’est pas disponible sur ce téléphone. Continuez avec PDF NOVA.';

  @override
  String get translateLayoutOnSub =>
      'Une copie de ce PDF avec la traduction à la place du texte : mêmes polices, couleurs et positions. Sur ce téléphone ; les pages numérisées restent telles quelles.';

  @override
  String get translateLayoutNeeds => 'Pour un PDF traduit sur ce téléphone : choisissez Sur l’appareil et une plage de pages ou tout le document.';

  @override
  String get translateLayoutNoText => 'Rien à traduire sur place : ces pages sont des numérisations. Désactivez « Conserver la mise en page exacte » pour traduire leur texte reconnu.';

  @override
  String translateLayoutScansKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages numérisées conservées telles quelles', one: '1 page numérisée conservée telle quelle');
    return '$_temp0';
  }

  @override
  String translateLayoutKeptOriginal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages n’ont pas pu être écrits et restent dans la langue d’origine',
      one: '1 passage n’a pas pu être écrit et reste dans la langue d’origine',
    );
    return '$_temp0';
  }

  @override
  String get scanEraser => 'Gomme magique';

  @override
  String get scanEraserHint => 'Peignez sur un doigt, une tache, un tampon ou une écriture manuscrite : le papier autour le remplace.';

  @override
  String get scanEraserBrush => 'Taille du pinceau';

  @override
  String get scanEraserUndo => 'Annuler';

  @override
  String get scanEraserClear => 'Tout effacer';

  @override
  String get scanEraserApply => 'Effacer';

  @override
  String get scanEraserNothing => 'Peignez d’abord sur ce que vous voulez retirer.';

  @override
  String get translateOnDeviceAbout =>
      'Traduit sur ce téléphone : rien n’est envoyé, et cela fonctionne hors ligne. Chaque langue a besoin de son modèle (environ 30 Mo, téléchargé une fois, supprimable dans Gérer les modèles). Nécessaire pour « Conserver la mise en page exacte ».';

  @override
  String get translateCloudAbout =>
      'Le texte choisi est envoyé au service d’IA de PDF NOVA, traduit puis renvoyé ; rien n’est conservé. Meilleur pour les textes longs, juridiques ou techniques, avec les registres (juridique, affaires, académique, technique) et le verrouillage du glossaire. Nécessite une connexion Internet.';
}
