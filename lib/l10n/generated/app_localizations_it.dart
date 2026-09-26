// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Paperly';

  @override
  String get tagline => 'Tutto ciò che serve per lavorare con i documenti.';

  @override
  String get navHome => 'Home';

  @override
  String get navFiles => 'File';

  @override
  String get navTools => 'Strumenti';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonDone => 'Fine';

  @override
  String get commonOpen => 'Apri';

  @override
  String get commonShare => 'Condividi';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonRename => 'Rinomina';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonContinue => 'Continua';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonApply => 'Applica';

  @override
  String get commonCopy => 'Copia';

  @override
  String get commonCopied => 'Copiato negli appunti';

  @override
  String get commonSeeAll => 'Vedi tutto';

  @override
  String get commonManage => 'Gestisci';

  @override
  String get commonSearch => 'Cerca';

  @override
  String get commonNext => 'Avanti';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonUndo => 'Annulla azione';

  @override
  String get commonRedo => 'Ripeti';

  @override
  String get commonSaveToDevice => 'Salva sul dispositivo';

  @override
  String get commonSavedToDevice => 'Salvato sul tuo dispositivo';

  @override
  String get commonAllPages => 'Tutte le pagine';

  @override
  String commonPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine', one: '1 pagina');
    return '$_temp0';
  }

  @override
  String commonPageOf(int page, int total) {
    return 'Pagina $page di $total';
  }

  @override
  String get commonNotAvailable => 'Non ancora disponibile';

  @override
  String get commonRequiresNetwork => 'Richiede Internet';

  @override
  String get commonOnDevice => 'Sul dispositivo';

  @override
  String get commonLearnMore => 'Scopri di più';

  @override
  String get commonYes => 'Sì';

  @override
  String get commonNo => 'No';

  @override
  String get commonOptional => 'Facoltativo';

  @override
  String get commonSelectDocument => 'Scegli un documento';

  @override
  String get commonImportFromDevice => 'Importa dal dispositivo';

  @override
  String get commonNoDocumentsYet => 'Ancora nessun documento nella tua libreria';

  @override
  String commonFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count selezionati', one: '1 selezionato');
    return '$_temp0';
  }

  @override
  String get profileTooltip => 'Il tuo Paperly';

  @override
  String get profileTitle => 'Il tuo Paperly';

  @override
  String get profilePlanFree => 'Piano gratuito';

  @override
  String get profilePlanPremium => 'Paperly Pro';

  @override
  String profileCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count operazioni gratuite rimaste', one: '1 operazione gratuita rimasta', zero: 'Nessuna operazione gratuita rimasta');
    return '$_temp0';
  }

  @override
  String get profileNoAccount => 'Nessun account necessario. I tuoi documenti restano su questo dispositivo, a meno che tu non scelga una funzione cloud.';

  @override
  String get homeSearchHint => 'Cerca documenti, strumenti, scansioni...';

  @override
  String get homeQuickActions => 'Azioni rapide';

  @override
  String get homeOnDevice => 'Sul dispositivo';

  @override
  String get qaScan => 'Scansiona';

  @override
  String get qaOpenPdf => 'Apri PDF';

  @override
  String get qaSign => 'Firma';

  @override
  String get qaEdit => 'Modifica PDF';

  @override
  String get homeAskTitle => 'Chiedi al tuo PDF';

  @override
  String get homeAskBody => 'Riassumi file complessi, trova clausole o fai domande su qualsiasi documento.';

  @override
  String get homeAskActions => 'Trova le cose da fare';

  @override
  String get homeRecent => 'Documenti recenti';

  @override
  String get homePopularTools => 'Strumenti popolari';

  @override
  String get homeUtilitySuite => 'Cassetta degli attrezzi';

  @override
  String get homeStorageTitle => 'Libreria Paperly';

  @override
  String homeStorageUsed(String size) {
    return '$size usati su questo dispositivo';
  }

  @override
  String get homeEmptyTitle => 'Il tuo spazio di lavoro è pronto';

  @override
  String get homeEmptyBody => 'Apri un PDF o scansiona il tuo primo documento. Tutto resta su questo dispositivo.';

  @override
  String get filesTitle => 'File';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count file', one: '1 file');
    return '$_temp0';
  }

  @override
  String get filesSearchHint => 'Cerca in file, cartelle, tag…';

  @override
  String filesDeviceStorage(String free) {
    return 'Memoria del dispositivo ($free liberi)';
  }

  @override
  String get filesLocalOnly => 'Solo locale';

  @override
  String get filterAll => 'Tutti';

  @override
  String get filterPdfs => 'PDF';

  @override
  String get filterScans => 'Scansioni';

  @override
  String get filterConverted => 'Convertiti';

  @override
  String get filterSigned => 'Firmati';

  @override
  String get filterFavorites => 'Preferiti';

  @override
  String get filesQuickFolders => 'Cartelle rapide';

  @override
  String get filesNewFolder => 'Nuova cartella';

  @override
  String get filesFolderName => 'Nome della cartella';

  @override
  String filesFolderFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count file', one: '1 file', zero: 'Vuota');
    return '$_temp0';
  }

  @override
  String get filesRecentDocuments => 'Documenti recenti';

  @override
  String get filesAddDocument => 'Aggiungi documento';

  @override
  String get filesListView => 'Vista elenco';

  @override
  String get filesGridView => 'Vista griglia';

  @override
  String get filesSort => 'Ordina';

  @override
  String get sortRecent => 'Aperti di recente';

  @override
  String get sortOldest => 'Meno recenti';

  @override
  String get sortNameAz => 'Nome A–Z';

  @override
  String get sortNameZa => 'Nome Z–A';

  @override
  String get sortLargest => 'Più grandi';

  @override
  String get sortSmallest => 'Più piccoli';

  @override
  String get filesEmptyTitle => 'Ancora nessun file';

  @override
  String get filesEmptyBody => 'Importa un PDF dal dispositivo o scansiona un documento per iniziare.';

  @override
  String get filesNoResultsTitle => 'Nessun risultato';

  @override
  String filesNoResultsBody(String query) {
    return 'Niente corrisponde a «$query». Prova un altro nome, tag o categoria.';
  }

  @override
  String get filesAllFolders => 'Tutti i file';

  @override
  String get filesDeleteFolder => 'Elimina cartella';

  @override
  String get filesDeleteFolderBody => 'La cartella viene rimossa. I documenti al suo interno restano nella tua libreria.';

  @override
  String get docActionOpen => 'Apri';

  @override
  String get docActionRename => 'Rinomina';

  @override
  String get docActionFavorite => 'Aggiungi ai preferiti';

  @override
  String get docActionUnfavorite => 'Rimuovi dai preferiti';

  @override
  String get docActionShare => 'Condividi';

  @override
  String get docActionDuplicate => 'Duplica';

  @override
  String get docActionMove => 'Sposta in cartella';

  @override
  String get docActionTags => 'Categoria e tag';

  @override
  String get docActionDetails => 'Dettagli';

  @override
  String get docActionDelete => 'Elimina';

  @override
  String get docActionSaveToDevice => 'Salva una copia sul dispositivo';

  @override
  String get docRenameTitle => 'Rinomina documento';

  @override
  String get docRenameHint => 'Nome del documento';

  @override
  String get docDeleteTitle => 'Eliminare questo documento?';

  @override
  String docDeleteBody(String name) {
    return '«$name» verrà rimosso definitivamente da Paperly. Le copie salvate altrove non sono interessate.';
  }

  @override
  String get docMoveTitle => 'Sposta in cartella';

  @override
  String get docMoveNone => 'Nessuna cartella';

  @override
  String get docDuplicated => 'Copia creata';

  @override
  String get docDetailsTitle => 'Dettagli del documento';

  @override
  String get docDetailsName => 'Nome';

  @override
  String get docDetailsSize => 'Dimensione';

  @override
  String get docDetailsPages => 'Pagine';

  @override
  String get docDetailsType => 'Tipo';

  @override
  String get docDetailsCreated => 'Aggiunto';

  @override
  String get docDetailsModified => 'Modificato';

  @override
  String get docDetailsOpened => 'Ultima apertura';

  @override
  String get docDetailsSource => 'Origine';

  @override
  String get docDetailsCategory => 'Categoria';

  @override
  String get docDetailsTags => 'Tag';

  @override
  String get docDetailsLocation => 'Salvato in';

  @override
  String get docDetailsLocationValue => 'Libreria privata di Paperly (questo dispositivo)';

  @override
  String get docTagsTitle => 'Categoria e tag';

  @override
  String get docTagsHint => 'Aggiungi tag separati da virgole';

  @override
  String get docCategoryNone => 'Senza categoria';

  @override
  String docCategorySuggested(String category) {
    return 'Suggerimento: $category';
  }

  @override
  String get tagEncrypted => 'Crittografato';

  @override
  String get tagSigned => 'Firmato';

  @override
  String get tagOcr => 'OCR pronto';

  @override
  String get tagScanned => 'Scansionato';

  @override
  String get tagConverted => 'Convertito';

  @override
  String get tagEdited => 'Modificato';

  @override
  String get categoryReceipts => 'Scontrini';

  @override
  String get categoryInvoices => 'Fatture';

  @override
  String get categoryContracts => 'Contratti';

  @override
  String get categoryIdDocuments => 'Documenti d’identità';

  @override
  String get categorySchool => 'Scuola';

  @override
  String get categoryWork => 'Lavoro';

  @override
  String get categoryForms => 'Moduli';

  @override
  String get categoryBooks => 'Libri';

  @override
  String get categoryOther => 'Altro';

  @override
  String get sourceImported => 'Importato';

  @override
  String get sourceScan => 'Scansione';

  @override
  String get sourceConverted => 'Convertito';

  @override
  String get sourceSigned => 'Firmato';

  @override
  String get sourceEdited => 'Modificato';

  @override
  String get sourceMerged => 'Unito';

  @override
  String get sourceSplit => 'Diviso';

  @override
  String get sourceCompressed => 'Compresso';

  @override
  String get sourceOcr => 'OCR';

  @override
  String get sourceRedacted => 'Oscurato';

  @override
  String get sourceProtected => 'Protetto';

  @override
  String get toolsTitle => 'Tutti gli strumenti';

  @override
  String toolsSubtitle(int count) {
    return '$count strumenti per documenti, prima offline';
  }

  @override
  String get toolsProFree => 'PRO E GRATIS';

  @override
  String get toolsSearchHint => 'Cerca strumenti (es. comprimi, firma, ocr)';

  @override
  String toolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count STRUMENTI', one: '1 STRUMENTO');
    return '$_temp0';
  }

  @override
  String get toolsNoResults => 'Nessuno strumento corrisponde alla ricerca';

  @override
  String get toolsRecent => 'Usati di recente';

  @override
  String get toolDisabledNeedsBackend => 'Richiede il servizio cloud di Paperly (non configurato)';

  @override
  String get toolDisabledNotReady => 'Prossimamente';

  @override
  String get catRead => 'Leggi';

  @override
  String get catCreate => 'Crea e acquisisci';

  @override
  String get catEdit => 'Modifica e annota';

  @override
  String get catSign => 'Firma e compila';

  @override
  String get catOrganize => 'Organizza pagine';

  @override
  String get catOptimize => 'Ottimizza e ripara';

  @override
  String get catConvert => 'Conversione file';

  @override
  String get catSecurity => 'Privacy e sicurezza';

  @override
  String get catDesign => 'Impaginazione';

  @override
  String get catSmart => 'IA e OCR';

  @override
  String get chipAll => 'Tutti';

  @override
  String get chipCreate => 'Crea';

  @override
  String get chipEdit => 'Modifica';

  @override
  String get chipConvert => 'Converti';

  @override
  String get chipOptimize => 'Ottimizza';

  @override
  String get chipOrganize => 'Organizza';

  @override
  String get chipSecurity => 'Sicurezza';

  @override
  String get chipSmart => 'Smart';

  @override
  String get toolReader => 'Lettore PDF';

  @override
  String get toolReaderSub => 'Apri e leggi qualsiasi PDF';

  @override
  String get toolReadAloud => 'Lettura ad alta voce';

  @override
  String get toolReadAloudSub => 'Ascolta un PDF con le voci del dispositivo';

  @override
  String get toolReadingMode => 'Modalità lettura';

  @override
  String get toolReadingModeSub => 'Lettura pulita a schermo intero, con modalità notte';

  @override
  String get toolScan => 'Scansiona in PDF';

  @override
  String get toolScanSub => 'Scansiona documenti di più pagine con la fotocamera';

  @override
  String get toolHighSpeedScan => 'Scansione rapida';

  @override
  String get toolHighSpeedScanSub => 'Acquisizione automatica di una pila di pagine, a mani libere';

  @override
  String get toolIdScan => 'Scansione documento d’identità';

  @override
  String get toolIdScanSub => 'Entrambi i lati di un documento d’identità su una pagina';

  @override
  String get toolReceiptScan => 'Scansione scontrino';

  @override
  String get toolReceiptScanSub => 'Acquisisci scontrini ed estrai i totali';

  @override
  String get toolBookScan => 'Scansione libro';

  @override
  String get toolBookScanSub => 'Scansiona libri aperti e dividi le pagine affiancate';

  @override
  String get toolImageToPdf => 'Immagine in PDF';

  @override
  String get toolImageToPdfSub => 'Converti JPG, PNG, WEBP in PDF';

  @override
  String get toolTextToPdf => 'Testo in PDF';

  @override
  String get toolTextToPdfSub => 'Scrivi o incolla testo in un PDF pulito';

  @override
  String get toolWebToPdf => 'Pagina web in PDF';

  @override
  String get toolWebToPdfSub => 'Salva una pagina web pubblica in PDF';

  @override
  String get toolEditText => 'Modifica PDF';

  @override
  String get toolEditTextSub => 'Modifica testo, aggiungi testo e immagini';

  @override
  String get toolAnnotate => 'Annota PDF';

  @override
  String get toolAnnotateSub => 'Evidenzia, disegna, note, forme e timbri';

  @override
  String get toolAddImage => 'Aggiungi immagine';

  @override
  String get toolAddImageSub => 'Posiziona e ridimensiona immagini sulle pagine';

  @override
  String get toolWhiteout => 'Bianchetto';

  @override
  String get toolWhiteoutSub => 'Copre visivamente il contenuto (non è un oscuramento sicuro)';

  @override
  String get toolSign => 'Firma PDF';

  @override
  String get toolSignSub => 'Disegna, scrivi o importa la tua firma';

  @override
  String get toolFillForms => 'Compila moduli';

  @override
  String get toolFillFormsSub => 'Completa moduli PDF interattivi';

  @override
  String get toolMerge => 'Unisci PDF';

  @override
  String get toolMergeSub => 'Combina più PDF in uno';

  @override
  String get toolSplit => 'Dividi PDF';

  @override
  String get toolSplitSub => 'Separa per pagine o intervalli';

  @override
  String get toolOrganize => 'Organizza pagine';

  @override
  String get toolOrganizeSub => 'Riordina, ruota, duplica o elimina';

  @override
  String get toolExtractPages => 'Estrai pagine';

  @override
  String get toolExtractPagesSub => 'Esporta le pagine scelte in un nuovo PDF';

  @override
  String get toolCompress => 'Comprimi PDF';

  @override
  String get toolCompressSub => 'Rendi un PDF più leggero per email e caricamenti';

  @override
  String get toolFlatten => 'Appiattisci PDF';

  @override
  String get toolFlattenSub => 'Incorpora annotazioni e moduli nelle pagine';

  @override
  String get toolRepair => 'Ripara PDF';

  @override
  String get toolRepairSub => 'Ricostruisci la struttura di un file danneggiato';

  @override
  String get toolPdfToJpg => 'PDF in JPG';

  @override
  String get toolPdfToJpgSub => 'Esporta le pagine come immagini JPEG';

  @override
  String get toolPdfToPng => 'PDF in PNG';

  @override
  String get toolPdfToPngSub => 'Esporta le pagine come PNG senza perdita';

  @override
  String get toolPdfToText => 'PDF in testo';

  @override
  String get toolPdfToTextSub => 'Esporta il livello di testo come TXT';

  @override
  String get toolOfficeToPdf => 'Office in PDF';

  @override
  String get toolOfficeToPdfSub => 'Converti file Word, Excel e PowerPoint in PDF';

  @override
  String get toolPdfToOffice => 'PDF in Office';

  @override
  String get toolPdfToOfficeSub => 'Converti un PDF in Word, Excel o PowerPoint modificabili';

  @override
  String get toolProtect => 'Proteggi PDF';

  @override
  String get toolProtectSub => 'Aggiungi crittografia AES-256 con password';

  @override
  String get toolUnlock => 'Sblocca PDF';

  @override
  String get toolUnlockSub => 'Rimuovi la protezione con la password corretta';

  @override
  String get toolRedact => 'Oscura PDF';

  @override
  String get toolRedactSub => 'Oscura ed elimina per sempre i contenuti sensibili';

  @override
  String get toolMetadata => 'Rimuovi metadati';

  @override
  String get toolMetadataSub => 'Visualizza o rimuovi autore, titolo e altre proprietà';

  @override
  String get toolWatermark => 'Filigrana';

  @override
  String get toolWatermarkSub => 'Aggiungi RISERVATO, BOZZA o il tuo testo';

  @override
  String get toolPageNumbers => 'Numeri di pagina';

  @override
  String get toolPageNumbersSub => 'Aggiungi numeri di pagina personalizzati in qualsiasi posizione';

  @override
  String get toolHeaderFooter => 'Intestazione e piè di pagina';

  @override
  String get toolHeaderFooterSub => 'Aggiungi testo, loghi, date e numeri di pagina a intestazioni o piè di pagina';

  @override
  String get toolStamp => 'Timbri';

  @override
  String get toolStampSub => 'Applica timbri di approvazione, revisione, bozza o personalizzati al PDF';

  @override
  String get toolOcr => 'Testo OCR';

  @override
  String get toolOcrSub => 'Estrai testo modificabile dalle scansioni';

  @override
  String get toolSearchable => 'PDF ricercabile';

  @override
  String get toolSearchableSub => 'Rendi le pagine scansionate ricercabili e copiabili';

  @override
  String get toolTranslate => 'Traduci';

  @override
  String get toolTranslateSub => 'Traduci il testo di un PDF in un’altra lingua';

  @override
  String get toolAskPdf => 'Chiedi al PDF';

  @override
  String get toolAskPdfSub => 'Fai domande e ottieni risposte con riferimenti alle pagine';

  @override
  String get toolSummarize => 'Riassumi PDF';

  @override
  String get toolSummarizeSub => 'Frasi chiave, date e importi con le loro pagine';

  @override
  String get toolCompare => 'Confronta PDF';

  @override
  String get toolCompareSub => 'Confronta due PDF e scopri cosa è cambiato';

  @override
  String get toolExtractTables => 'Estrai tabelle';

  @override
  String get toolExtractTablesSub => 'Esporta le tabelle di un PDF in CSV';

  @override
  String get toolStudy => 'Strumenti di studio IA';

  @override
  String get toolStudySub => 'Appunti, flashcard, quiz ed esercitazioni d’esame da un PDF';

  @override
  String get toolMultiAi => 'Chiedi a più PDF';

  @override
  String get toolMultiAiSub => 'Fai una domanda su più PDF';

  @override
  String get toolReceiptExtract => 'Estrazione scontrini';

  @override
  String get toolReceiptExtractSub => 'Esercente, data, totale e imposta in CSV';

  @override
  String get badgeHd => 'HD';

  @override
  String get badgeEsign => 'FIRMA';

  @override
  String get badgeOnDevice => 'Sul dispositivo';

  @override
  String get badgeAes => 'AES-256';

  @override
  String get badgeAi => 'Copilota IA';

  @override
  String get badgeCloud => 'Cloud';

  @override
  String get badgeNew => 'NUOVO';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsSubtitle => 'Preferenze, privacy ed elaborazione sul dispositivo';

  @override
  String get settingsPlanFree => 'Gratis';

  @override
  String get settingsPlanPro => 'Membro Pro';

  @override
  String get settingsStatDocs => 'Documenti';

  @override
  String get settingsStatExports => 'Esportazioni';

  @override
  String get settingsStatCloud => 'Caricamenti cloud';

  @override
  String get settingsStatCloudValue => 'Disattivati';

  @override
  String get settingsStatCloudOn => 'Su consenso';

  @override
  String get settingsUpgrade => 'Passa a Pro';

  @override
  String get settingsManage => 'Gestisci';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsTheme => 'Tema dell’interfaccia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get settingsDocuments => 'Documenti e conversione';

  @override
  String get settingsViewerMode => 'Modalità di visualizzazione';

  @override
  String get viewerContinuous => 'Scorrimento continuo';

  @override
  String get viewerHorizontal => 'Pagine orizzontali';

  @override
  String get viewerSingle => 'Pagina singola';

  @override
  String get settingsSaveLocation => 'Posizione di salvataggio';

  @override
  String get settingsScanQuality => 'Qualità di acquisizione';

  @override
  String get scanQualityStandard => 'Standard (150 DPI)';

  @override
  String get scanQualityHigh => 'Alta (200 DPI)';

  @override
  String get scanQualityMax => 'Massima (300 DPI)';

  @override
  String get settingsCompression => 'Compressione PDF predefinita';

  @override
  String get compressionLight => 'Leggera';

  @override
  String get compressionBalanced => 'Bilanciata';

  @override
  String get compressionMaximum => 'Massima';

  @override
  String get settingsOcrLanguage => 'Lingua OCR';

  @override
  String get ocrAuto => 'Automatica';

  @override
  String get langEnglish => 'Inglese';

  @override
  String get langFrench => 'Francese';

  @override
  String get langArabic => 'Arabo';

  @override
  String get langSpanish => 'Spagnolo';

  @override
  String get langGerman => 'Tedesco';

  @override
  String get langItalian => 'Italiano';

  @override
  String get settingsPrivacy => 'Privacy e sicurezza';

  @override
  String get settingsLocalFirst => 'Prima locale';

  @override
  String get settingsCloudProcessing => 'Elaborazione cloud';

  @override
  String get settingsCloudProcessingSub => 'Consenti IA e conversione cloud, chiedendo ogni volta';

  @override
  String get settingsCloudNote =>
      'I documenti vengono elaborati su questo dispositivo. Il contenuto viene inviato al servizio Paperly solo quando avvii una funzione di IA o di conversione cloud e confermi.';

  @override
  String get settingsAutoPurge => 'Elimina file temporanei';

  @override
  String get settingsAutoPurgeSub => 'Rimuove i file temporanei di Paperly più vecchi di 24 ore all’avvio o alla riapertura';

  @override
  String get settingsStorage => 'Spazio occupato';

  @override
  String settingsStorageSub(String size) {
    return '$size di file temporanei';
  }

  @override
  String get settingsClear => 'Svuota';

  @override
  String settingsCleared(String size) {
    return 'Liberati $size';
  }

  @override
  String get settingsSmartCategories => 'Categorie intelligenti';

  @override
  String get settingsSmartCategoriesSub => 'Suggerisce categorie sul dispositivo da nomi e testo';

  @override
  String get settingsAdPrivacy => 'Scelte di privacy per la pubblicità';

  @override
  String get settingsAdPrivacySub => 'Rivedi il consenso pubblicitario';

  @override
  String get settingsAi => 'Preferenze del copilota IA';

  @override
  String get settingsAiEngine => 'Motore IA';

  @override
  String get settingsAiEngineCloud => 'Cloud Paperly (chiede prima di inviare)';

  @override
  String get settingsAiEngineOff => 'Non configurato — solo ricerca di passaggi sul dispositivo';

  @override
  String get settingsAiRetention => 'Conservazione dei dati';

  @override
  String get settingsAiRetentionValue => 'Nessun addestramento sui tuoi file';

  @override
  String get settingsAiConsentReset => 'Reimposta il consenso IA';

  @override
  String get settingsGeneral => 'Generale e note legali';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageSystem => 'Lingua di sistema';

  @override
  String get settingsHelp => 'Aiuto e assistenza';

  @override
  String get settingsPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get settingsTerms => 'Termini di servizio';

  @override
  String get settingsAbout => 'Informazioni su Paperly';

  @override
  String get settingsReading => 'Lettura';

  @override
  String get settingsKeepAwake => 'Mantieni lo schermo acceso durante la lettura';

  @override
  String get settingsNightReading => 'Filtro lettura notturna';

  @override
  String get settingsNightReadingSub => 'Scurisce le pagine sullo schermo; i file non vengono mai modificati';

  @override
  String settingsVersion(String version) {
    return 'Paperly per Android • v$version';
  }

  @override
  String get settingsFooter => 'Architettura prima locale • I tuoi documenti restano sul tuo dispositivo';

  @override
  String get settingsPremiumState => 'Pubblicità e Premium';

  @override
  String get settingsPremiumActive => 'Pro attivo — niente pubblicità, operazioni illimitate';

  @override
  String get settingsDebugPremium => 'Sviluppatore: simula Pro';

  @override
  String get aboutTitle => 'Informazioni su Paperly';

  @override
  String get aboutBody => 'Paperly è uno spazio di lavoro documentale locale per leggere, scansionare, modificare, firmare e convertire PDF.';

  @override
  String get aboutLicenses => 'Licenze open source';

  @override
  String get helpTitle => 'Aiuto e assistenza';

  @override
  String get helpFaqOpen => 'Come apro un PDF da un’altra app?';

  @override
  String get helpFaqOpenA => 'Scegli «Apri con» o «Condividi» in qualsiasi app e seleziona Paperly. Il file viene copiato nella tua libreria privata di Paperly.';

  @override
  String get helpFaqCredits => 'Cosa sono le operazioni gratuite?';

  @override
  String get helpFaqCreditsA =>
      'Leggere, cercare e aggiungere segnalibri è sempre gratis. Creare un nuovo documento (scansione, unione, compressione…) usa un’operazione gratuita. Ne hai 3 all’inizio; guarda un breve annuncio per sbloccarne altre 2 o passa a Pro per un uso illimitato.';

  @override
  String get helpFaqPrivacy => 'I miei documenti vengono caricati?';

  @override
  String get helpFaqPrivacyA => 'No. Tutto funziona sul tuo dispositivo. Solo l’IA e la conversione cloud inviano contenuti, e solo dopo la tua conferma.';

  @override
  String get helpFaqRedact => 'L’oscuramento è definitivo?';

  @override
  String get helpFaqRedactA => 'Sì. Le pagine oscurate vengono ricostruite come immagini senza le aree segnate, poi Paperly verifica che il testo non sia più estraibile.';

  @override
  String get helpContact => 'Contatta l’assistenza';

  @override
  String get splashLoading => 'Preparazione del tuo spazio di lavoro';

  @override
  String get onbSkip => 'Salta';

  @override
  String get onbGetStarted => 'Inizia';

  @override
  String get onbPrivacyTitle => 'I tuoi documenti restano tuoi';

  @override
  String get onbPrivacyBody => 'Paperly funziona sul tuo dispositivo. Non viene caricato nulla a meno che tu non scelga una funzione cloud, e ti verrà chiesto prima.';

  @override
  String get onbScanTitle => 'Scansiona tutto, subito';

  @override
  String get onbScanBody => 'Rileva i bordi, corregge la prospettiva, pulisce ed esporta PDF nitidi di più pagine.';

  @override
  String get onbAiTitle => 'Interroga i tuoi documenti';

  @override
  String get onbAiBody => 'Trova risposte con il numero di pagina, riassumi file lunghi e studia meglio.';

  @override
  String get errFileNotFound => 'Impossibile trovare il file. Potrebbe essere stato spostato o eliminato.';

  @override
  String get errPermissionDenied => 'Paperly non ha l’autorizzazione per farlo.';

  @override
  String get errUnsupportedFile => 'Questo tipo di file non è supportato.';

  @override
  String get errCorruptPdf => 'Questo PDF sembra danneggiato e non è stato possibile aprirlo.';

  @override
  String get errEncryptedPdf => 'Questo PDF è protetto da password.';

  @override
  String get errIncorrectPassword => 'Password errata.';

  @override
  String get errOutOfStorage => 'Spazio di archiviazione insufficiente su questo dispositivo.';

  @override
  String get errFileTooLarge => 'Il file è troppo grande per essere elaborato su questo dispositivo.';

  @override
  String get errProcessingFailed => 'Qualcosa è andato storto durante l’elaborazione. Il file originale non è stato modificato.';

  @override
  String get errConversionFailed => 'La conversione non è stata completata. Il file originale non è stato modificato.';

  @override
  String get errOcrFailed => 'Il riconoscimento del testo non è riuscito per questo documento.';

  @override
  String get errCameraUnavailable => 'La fotocamera non è disponibile al momento.';

  @override
  String get errAiUnavailable => 'L’IA non è disponibile. Il servizio Paperly non è configurato o raggiungibile.';

  @override
  String get errAdUnavailable => 'Annuncio non disponibile.';

  @override
  String get errNetworkUnavailable => 'Nessuna connessione a Internet.';

  @override
  String get errNotSmaller => 'Questo PDF è già ben ottimizzato: la compressione non lo renderebbe più piccolo. Il file è stato mantenuto così com’è.';

  @override
  String get errCancelled => 'Annullato.';

  @override
  String get errInsufficientCredits => 'Hai esaurito le operazioni gratuite.';

  @override
  String get errBillingUnavailable => 'Gli abbonamenti non sono disponibili su questo dispositivo al momento.';

  @override
  String get errRedactionVerification => 'Non è stato possibile verificare l’oscuramento, quindi non è stato salvato nulla.';

  @override
  String get errTitle => 'Qualcosa è andato storto';

  @override
  String get permCameraTitle => 'Serve l’accesso alla fotocamera';

  @override
  String get permCameraBody => 'Paperly usa la fotocamera solo per scansionare documenti. Le foto restano su questo dispositivo.';

  @override
  String get permOpenSettings => 'Apri impostazioni';

  @override
  String get permDeniedTitle => 'Autorizzazione negata';

  @override
  String get pickerTitle => 'Scegli un documento';

  @override
  String get pickerTitleMulti => 'Scegli i documenti';

  @override
  String get pickerLibrary => 'Dalla tua libreria';

  @override
  String pickerUseSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documenti', one: '1 documento');
    return 'Usa $_temp0';
  }

  @override
  String get processingTitle => 'Elaborazione…';

  @override
  String processingPage(int page, int total) {
    return 'Elaborazione della pagina $page di $total';
  }

  @override
  String get processingSaving => 'Salvataggio del documento…';

  @override
  String get successTitle => 'Fatto!';

  @override
  String get successSavedToLibrary => 'Salvato nella tua libreria Paperly';

  @override
  String successFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count file creati', one: '1 file creato');
    return '$_temp0';
  }

  @override
  String get viewerGoToPage => 'Vai alla pagina';

  @override
  String get viewerGo => 'Vai';

  @override
  String get viewerPages => 'Pagine';

  @override
  String get viewerBookmarks => 'Segnalibri';

  @override
  String get viewerOutline => 'Indice';

  @override
  String get viewerNoBookmarks => 'Ancora nessun segnalibro';

  @override
  String get viewerNoBookmarksBody => 'Tocca l’icona del segnalibro mentre leggi per salvare una pagina.';

  @override
  String get viewerNoOutline => 'Questo documento non ha un indice';

  @override
  String get viewerExitReading => 'Esci dalla modalità lettura';

  @override
  String get viewerLockOrientation => 'Blocca orientamento';

  @override
  String get viewerMoreTools => 'Altri strumenti';

  @override
  String get viewerPrint => 'Stampa';

  @override
  String get viewerOpenLink => 'Aprire il link esterno?';

  @override
  String get viewerReadingProgress => 'Avanzamento lettura';

  @override
  String get viewerAddBookmark => 'Aggiungi segnalibro';

  @override
  String get viewerRemoveBookmark => 'Rimuovi segnalibro';

  @override
  String get viewerMore => 'Altre opzioni';

  @override
  String get viewerSearchHint => 'Cerca nel documento';

  @override
  String get viewerNoMatches => 'Nessun risultato';

  @override
  String get viewerPrevMatch => 'Risultato precedente';

  @override
  String get viewerNextMatch => 'Risultato successivo';

  @override
  String get viewerAnnotate => 'Annota';

  @override
  String get viewerAskAi => 'Chiedi all’IA';

  @override
  String get passwordTitle => 'Password richiesta';

  @override
  String get passwordBody => 'Questo PDF è protetto. Inserisci la password per aprirlo. Paperly non la memorizza mai.';

  @override
  String get passwordHint => 'Password';

  @override
  String get passwordShow => 'Mostra password';

  @override
  String get passwordHide => 'Nascondi password';

  @override
  String get premiumAccess => 'ACCESSO PAPERLY PRO';

  @override
  String get premiumHeadline => 'Fai di più con i tuoi documenti.';

  @override
  String get premiumSub => 'Operazioni illimitate, nessuna pubblicità e accesso al copilota IA.';

  @override
  String get premiumBenefitNoAds => 'Mai pubblicità';

  @override
  String get premiumBenefitNoAdsBody => 'Niente sblocchi con annunci né interstitial: solo il tuo lavoro.';

  @override
  String get premiumBenefitUnlimited => 'Operazioni illimitate';

  @override
  String get premiumBenefitUnlimitedBody => 'Scansiona, unisci, comprimi, firma, converti ed esporta quanto vuoi.';

  @override
  String get premiumBenefitAi => 'Copilota IA';

  @override
  String get premiumBenefitAiBody => 'Riassunti, domande con riferimenti di pagina, strumenti di studio e domande su più PDF (con limiti di uso corretto).';

  @override
  String get premiumBenefitOcr => 'OCR e PDF ricercabili';

  @override
  String get premiumBenefitOcrBody => 'Trasforma le scansioni in documenti ricercabili e selezionabili, sul dispositivo.';

  @override
  String get premiumBenefitSign => 'Firme illimitate';

  @override
  String get premiumBenefitSignBody => 'Firma, sigla e data tutti i documenti che ti servono.';

  @override
  String get premiumYearly => 'Annuale';

  @override
  String get premiumMonthly => 'Mensile';

  @override
  String premiumPerYear(String price) {
    return '$price / anno';
  }

  @override
  String premiumPerMonth(String price) {
    return '$price / mese';
  }

  @override
  String premiumSave(int percent) {
    return 'RISPARMIA IL $percent%';
  }

  @override
  String get premiumCancelAnytime => 'Disdici quando vuoi su Google Play.';

  @override
  String get premiumSubscribe => 'Abbonati';

  @override
  String get premiumProcessing => 'Elaborazione…';

  @override
  String get premiumContinueFree => 'Continua con la versione gratuita';

  @override
  String get premiumRestore => 'Ripristina acquisti';

  @override
  String get premiumUnavailable => 'Gli abbonamenti non sono ancora disponibili su questa versione o dispositivo. Paperly resta completamente utilizzabile gratis.';

  @override
  String get premiumWelcome => 'Benvenuto in Paperly Pro';

  @override
  String get premiumWelcomeBody => 'Niente più pubblicità e operazioni illimitate.';

  @override
  String get premiumFailed => 'L’acquisto non è andato a buon fine. Non ti è stato addebitato nulla.';

  @override
  String get premiumCancelled => 'Acquisto annullato.';

  @override
  String get premiumNothingToRestore => 'Nessun acquisto precedente trovato per questo account Google.';

  @override
  String get rewardTitle => 'Hai usato le operazioni gratuite';

  @override
  String rewardBody(int count) {
    return 'Guarda un breve annuncio per sbloccare altre $count operazioni sui documenti. Leggere, cercare e aggiungere segnalibri resta gratis.';
  }

  @override
  String rewardWatch(int count) {
    return 'Guarda l’annuncio • sblocca $count';
  }

  @override
  String get rewardViewPremium => 'Vedi Premium';

  @override
  String get rewardFootnote => 'Paperly supportato da annunci • il documento resta aperto e invariato';

  @override
  String get rewardLoading => 'Caricamento annuncio…';

  @override
  String get rewardLoadingBody => 'L’annuncio è fornito da Google. Durata e pulsante di chiusura dipendono dall’annuncio.';

  @override
  String rewardGranted(int count) {
    return '+$count operazioni sbloccate';
  }

  @override
  String get rewardGrantedBody => 'Grazie per sostenere Paperly. L’esportazione ora continua.';

  @override
  String get rewardDismissed => 'Annuncio chiuso in anticipo';

  @override
  String get rewardDismissedBody => 'L’annuncio è stato chiuso prima della fine, quindi non sono state sbloccate operazioni.';

  @override
  String get rewardUnavailableBody => 'Al momento non è stato possibile caricare un annuncio. Il documento e le modifiche vengono conservati: riprova o passa a Pro per operazioni illimitate.';

  @override
  String creditHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usa 1 operazione gratuita • ne restano $count',
      one: 'Usa 1 operazione gratuita • ne resta 1',
      zero: 'Nessuna operazione gratuita: guarda un annuncio per sbloccarne altre',
    );
    return '$_temp0';
  }

  @override
  String get outputName => 'Nome del file di output';

  @override
  String get originalsUntouched => 'I file originali non vengono mai modificati: Paperly crea un nuovo documento.';

  @override
  String get reorderHandle => 'Trascina per riordinare';

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String get selectNone => 'Deseleziona';

  @override
  String get pagesLabel => 'Pagine';

  @override
  String mergeAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Unisci $count file', one: 'Aggiungi un altro file', zero: 'Unisci PDF');
    return '$_temp0';
  }

  @override
  String get mergeSuccess => 'PDF uniti';

  @override
  String get mergeFiles => 'File';

  @override
  String get mergeOrder => 'Ordine di unione';

  @override
  String get mergeDragHint => 'Trascina per riordinare';

  @override
  String get mergeEmpty => 'Aggiungi almeno due PDF';

  @override
  String get mergeEmptyBody => 'Scegli documenti dalla libreria o importali dal dispositivo.';

  @override
  String get mergeRemove => 'Rimuovi dall’unione';

  @override
  String get mergeAddFiles => 'Aggiungi file';

  @override
  String get splitRanges => 'Intervalli di pagine';

  @override
  String get splitEveryN => 'Ogni N pagine';

  @override
  String get splitEveryPage => 'Ogni pagina';

  @override
  String get splitSelected => 'Pagine selezionate';

  @override
  String get splitRangesLabel => 'Intervalli';

  @override
  String get splitRangesHelp => 'Ogni intervallo diventa un PDF separato';

  @override
  String get splitEveryLabel => 'Pagine per file';

  @override
  String get splitEveryInvalid => 'Inserisci un numero maggiore o uguale a 1';

  @override
  String get splitSelectPages => 'Seleziona almeno una pagina';

  @override
  String get splitTapPages => 'Tocca le pagine per selezionarle';

  @override
  String splitPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Verranno creati $count file', one: 'Verrà creato 1 file');
    return '$_temp0';
  }

  @override
  String splitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Crea $count PDF', one: 'Crea 1 PDF');
    return '$_temp0';
  }

  @override
  String get rangeSyntax => 'Usa numeri e intervalli come 1-3, 5, 8-12';

  @override
  String rangeOutOfBounds(int count) {
    return 'Le pagine devono essere comprese tra 1 e $count';
  }

  @override
  String get rangeReversed => 'Un intervallo va dal più piccolo al più grande (es. 3-7)';

  @override
  String get organizeHint => 'Tocca per selezionare • tieni premuto e trascina per riordinare';

  @override
  String get organizeSave => 'Salva il PDF organizzato';

  @override
  String organizeExtract(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Estrai $count pagine', one: 'Estrai 1 pagina', zero: 'Seleziona le pagine da estrarre');
    return '$_temp0';
  }

  @override
  String get organizeExtractOnly => 'Esporta solo le pagine selezionate';

  @override
  String get organizeKeepOne => 'Un PDF deve avere almeno una pagina.';

  @override
  String get organizeRotateLeft => 'Ruota a sinistra';

  @override
  String get organizeRotateRight => 'Ruota a destra';

  @override
  String get organizeDuplicate => 'Duplica';

  @override
  String imgCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count immagini', one: '1 immagine', zero: 'Nessuna immagine');
    return '$_temp0';
  }

  @override
  String get imgCreate => 'Crea PDF';

  @override
  String get imgEmpty => 'Aggiungi immagini';

  @override
  String get imgEmptyBody => 'Ogni immagine JPG, PNG o WEBP diventa una pagina.';

  @override
  String get imgAdd => 'Aggiungi immagini';

  @override
  String get imgReorderHint => 'Tieni premuto e trascina per riordinare';

  @override
  String get imgPaper => 'Formato carta';

  @override
  String get imgFitImage => 'Adatta all’immagine';

  @override
  String get imgOrientation => 'Orientamento';

  @override
  String get imgAuto => 'Automatico';

  @override
  String get imgPortrait => 'Verticale';

  @override
  String get imgLandscape => 'Orizzontale';

  @override
  String get imgMargin => 'Margine';

  @override
  String get imgNone => 'Nessuno';

  @override
  String get imgSmall => 'Piccolo';

  @override
  String get imgMedium => 'Medio';

  @override
  String get imgLarge => 'Grande';

  @override
  String get imgFit => 'Adattamento immagine';

  @override
  String get imgFitContain => 'Adatta';

  @override
  String get imgFitCover => 'Riempi la pagina';

  @override
  String get imgFitStretch => 'Estendi';

  @override
  String get imgQuality => 'Qualità';

  @override
  String get imgQualityHigh => 'Alta';

  @override
  String get imgQualityBalanced => 'Bilanciata';

  @override
  String get imgQualitySmall => 'File più piccolo';

  @override
  String get p2iExport => 'Esporta immagini';

  @override
  String p2iExportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Esporta $count immagini', one: 'Esporta 1 immagine');
    return '$_temp0';
  }

  @override
  String get p2iFormat => 'Formato';

  @override
  String get p2iPages => 'Pagine';

  @override
  String p2iCurrent(int page) {
    return 'Pagina corrente ($page)';
  }

  @override
  String get p2iResolution => 'Risoluzione';

  @override
  String get p2iScreen => 'Schermo';

  @override
  String get p2iStandard => 'Standard';

  @override
  String get p2iPrint => 'Stampa';

  @override
  String get compressAbout => 'Come funziona la compressione';

  @override
  String get compressAboutBody =>
      'Leggera riorganizza il file senza perdita, quindi il testo resta selezionabile. Consigliata e Massima ridisegnano ogni pagina come immagine ottimizzata: molto più piccola, ma il testo non è più selezionabile né ricercabile. Vedi sempre la dimensione finale reale e, se un file non può essere ridotto, resta intatto.';

  @override
  String get compressAction => 'Comprimi PDF';

  @override
  String get compressSuccess => 'PDF compresso';

  @override
  String compressOriginal(String size) {
    return 'Originale: $size';
  }

  @override
  String get compressMode => 'Scegli la modalità di compressione';

  @override
  String get compressLight => 'Leggera';

  @override
  String get compressRecommended => 'Consigliata';

  @override
  String get compressMaximum => 'Massima';

  @override
  String get compressLightBody => 'Riorganizzazione senza perdita. Ideale per la stampa e per documenti in cui devi ancora cercare o copiare.';

  @override
  String get compressBalancedBody => 'Il miglior equilibrio per email e caricamenti, senza peggioramenti visibili sullo schermo.';

  @override
  String get compressMaximumBody => 'Riduzione aggressiva per limiti di caricamento rigidi e connessioni lente.';

  @override
  String get compressKeepsText => 'Mantiene il testo';

  @override
  String get compressRasterTag => 'Pagine come immagini';

  @override
  String get compressLightDetail => 'Compressione massima dei flussi • struttura ricostruita';

  @override
  String get compressBalancedDetail => 'Pagine a 150 DPI • qualità JPEG 70';

  @override
  String get compressMaximumDetail => 'Pagine a 100 DPI • qualità JPEG 50';

  @override
  String get compressRasterWarning =>
      'Il testo non sarà più selezionabile né ricercabile, e link, segnalibri, moduli e protezione con password non verranno conservati. Il file originale viene mantenuto.';

  @override
  String get compressAdvanced => 'Regole di compressione avanzate';

  @override
  String get compressStripMetadata => 'Rimuovi metadati';

  @override
  String get compressStripMetadataBody => 'Elimina le informazioni su autore, creatore e produttore';

  @override
  String compressSavedPct(int pct) {
    return '$pct% risparmiato';
  }

  @override
  String compressFreed(String size, String pct) {
    return '$size liberati (riduzione del $pct%)';
  }

  @override
  String get compressNewDoc => 'Nuovo documento';

  @override
  String get compressReclaimed => 'Spazio recuperato';

  @override
  String get protectAction => 'Proteggi PDF';

  @override
  String get protectInfo => 'Crittografa una nuova copia con AES-256. Chi la apre avrà bisogno della password.';

  @override
  String get protectPassword => 'Password';

  @override
  String get protectMinLength => 'Almeno 6 caratteri';

  @override
  String get protectConfirm => 'Conferma password';

  @override
  String get protectMismatch => 'Le password non corrispondono';

  @override
  String get protectWeak => 'Debole';

  @override
  String get protectFair => 'Discreta';

  @override
  String get protectStrong => 'Forte';

  @override
  String get protectAllowPrint => 'Consenti la stampa';

  @override
  String get protectAllowCopy => 'Consenti la copia del testo';

  @override
  String get protectNoRecovery => 'Paperly non memorizza mai questa password e non può recuperarla. Conservala in un posto sicuro.';

  @override
  String get unlockAction => 'Rimuovi password';

  @override
  String get unlockInfo => 'Hai inserito la password corretta. Paperly salverà una copia non protetta; l’originale protetto viene conservato.';

  @override
  String get unlockNotProtected => 'Questo PDF non è protetto da password';

  @override
  String get unlockNotProtectedBody => 'Non c’è nulla da sbloccare.';

  @override
  String get metaAction => 'Rimuovi metadati';

  @override
  String get metaBefore => 'Proprietà attuali';

  @override
  String get metaAfter => 'Proprietà dopo la pulizia';

  @override
  String get metaNone => 'Nessuna proprietà identificativa trovata.';

  @override
  String get metaInfo =>
      'Rimuove titolo, autore, oggetto, parole chiave, creatore, produttore e data di modifica da una nuova copia. Alcuni lettori richiedono la data di creazione, quindi potrebbe restare.';

  @override
  String get metaTitle => 'Titolo';

  @override
  String get metaAuthor => 'Autore';

  @override
  String get metaSubject => 'Oggetto';

  @override
  String get metaKeywords => 'Parole chiave';

  @override
  String get metaCreator => 'Creatore';

  @override
  String get metaProducer => 'Produttore';

  @override
  String get metaCreated => 'Creato';

  @override
  String get metaModified => 'Modificato';

  @override
  String get designApply => 'Applica e salva copia';

  @override
  String get designPageWord => 'Pagina';

  @override
  String get designPreset => 'Modello';

  @override
  String get designCustomText => 'Testo personalizzato';

  @override
  String get designAddDate => 'Aggiungi la data di oggi';

  @override
  String get designColor => 'Colore';

  @override
  String get designPosition => 'Posizione';

  @override
  String get designOpacity => 'Opacità';

  @override
  String get designAngle => 'Angolo';

  @override
  String get designFontSize => 'Dimensione';

  @override
  String get designFormat => 'Formato';

  @override
  String get designStartPage => 'Inizia dalla pagina';

  @override
  String get designStartNumber => 'Primo numero';

  @override
  String get designHeader => 'Intestazione';

  @override
  String get designFooter => 'Piè di pagina';

  @override
  String get designTokenPage => '+ Numero di pagina';

  @override
  String get designTokenTotal => '+ Totale pagine';

  @override
  String get designTokenDate => '+ Data';

  @override
  String get designTokenFile => '+ Nome file';

  @override
  String get designAlignment => 'Allineamento';

  @override
  String get alignLeft => 'Sinistra';

  @override
  String get alignCenter => 'Centro';

  @override
  String get alignRight => 'Destra';

  @override
  String get posTopLeft => 'In alto a sinistra';

  @override
  String get posTopCenter => 'In alto al centro';

  @override
  String get posTopRight => 'In alto a destra';

  @override
  String get posCenter => 'Centro';

  @override
  String get posBottomLeft => 'In basso a sinistra';

  @override
  String get posBottomCenter => 'In basso al centro';

  @override
  String get posBottomRight => 'In basso a destra';

  @override
  String get flattenAction => 'Appiattisci e salva copia';

  @override
  String get flattenInfo => 'Incorpora campi dei moduli, annotazioni e firme nella pagina, così appaiono uguali ovunque e non possono essere modificati.';

  @override
  String get flattenWarning =>
      'L’appiattimento riduce la modificabilità: i campi non si possono più compilare e le annotazioni non si possono modificare. Paperly salva una nuova copia e conserva l’originale.';

  @override
  String get repairAction => 'Ripara e salva copia';

  @override
  String get repairInfo =>
      'Paperly rilegge il file con un motore PDF tollerante e scrive una nuova struttura pulita. Questo risolve molti file danneggiati (tabelle di riferimenti rotte, salvataggi troncati). I file che non si aprono affatto non possono essere riparati sul dispositivo.';

  @override
  String get pdfToTextAction => 'Esporta testo';

  @override
  String get pdfToTextInfo => 'Esporta il testo del documento in un file .txt, pagina per pagina. Le pagine scansionate vengono lette con l’OCR sul telefono.';

  @override
  String get textToPdfHint => 'Scrivi o incolla il testo…';

  @override
  String get textToPdfPaste => 'Incolla';

  @override
  String get alignJustify => 'Giustifica';

  @override
  String get errAlreadySearchable => 'Questo documento ha già testo selezionabile nelle pagine scelte: non serve l’OCR.';

  @override
  String get errNoTextFound => 'Nessun testo trovato. Prova un’altra lingua o scansiona di nuovo la pagina con una luce migliore.';

  @override
  String get scanModeDocument => 'Documento';

  @override
  String get scanModeBatch => 'Batch / Più pagine';

  @override
  String get scanModeReceipt => 'Scontrino';

  @override
  String get scanModeId => 'Carta d’identità';

  @override
  String get scanModeBook => 'Libro';

  @override
  String get scanModeBusinessCard => 'Biglietto da visita';

  @override
  String get scanModeWhiteboard => 'Lavagna';

  @override
  String get scanFlashAuto => 'AUTO';

  @override
  String get scanFlashOn => 'ON';

  @override
  String get scanFlashOff => 'OFF';

  @override
  String get scanAutoScan => 'Scansione automatica';

  @override
  String get scanGrid => 'Griglia';

  @override
  String get scanCapture => 'Acquisisci pagina';

  @override
  String get scanImportGallery => 'Importa dalla galleria';

  @override
  String get scanImportInstead => 'Importa invece delle foto';

  @override
  String scanReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Rivedi ($count)', one: 'Rivedi (1)');
    return '$_temp0';
  }

  @override
  String get scanLookingForEdges => 'Inquadra un documento';

  @override
  String get scanAlign => 'Tieni fermo…';

  @override
  String scanDocumentDetected(int page) {
    return 'Documento rilevato (pagina $page)';
  }

  @override
  String scanHoldSteadyAuto(int page) {
    return 'Tieni fermo • acquisizione della pagina $page';
  }

  @override
  String get scanIdFront => 'Posiziona il FRONTE della carta nel riquadro';

  @override
  String get scanIdBack => 'Ora gira la carta: posiziona il RETRO nel riquadro';

  @override
  String get scanIdFrontLabel => 'Fronte';

  @override
  String get scanIdBackLabel => 'Retro';

  @override
  String get scanDiscardTitle => 'Scartare questa scansione?';

  @override
  String scanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Verranno eliminate $count pagine acquisite.', one: 'Verrà eliminata 1 pagina acquisita.');
    return '$_temp0';
  }

  @override
  String get scanDiscard => 'Scarta';

  @override
  String get scanReviewTitle => 'Rivedi scansione';

  @override
  String get scanNoPages => 'Ancora nessuna pagina';

  @override
  String get scanRetake => 'Riscatta';

  @override
  String get scanSmartFilters => 'Filtri intelligenti';

  @override
  String get scanAdjust => 'Regola';

  @override
  String get scanBrightness => 'Luminosità';

  @override
  String get scanContrast => 'Contrasto';

  @override
  String get scanSharpen => 'Nitidezza testo';

  @override
  String get scanReset => 'Reimposta';

  @override
  String get filterOriginal => 'Originale';

  @override
  String get filterEnhanced => 'Migliorato';

  @override
  String get filterBw => 'Doc B/N';

  @override
  String get filterGrayscale => 'Scala di grigi';

  @override
  String get filterColor => 'Colore magico';

  @override
  String get scanFilterAppliedAll => 'Filtro applicato a tutte le pagine';

  @override
  String get scanCrop => 'Ritaglia';

  @override
  String get scanRotate => 'Ruota';

  @override
  String get scanCleanUp => 'Pulisci';

  @override
  String get scanAddPage => 'Aggiungi pagina';

  @override
  String get scanExportPdf => 'Esporta in PDF';

  @override
  String get scanDeletePageTitle => 'Eliminare questa pagina?';

  @override
  String get scanDeletePageBody => 'La foto acquisita verrà rimossa da questa scansione.';

  @override
  String get scanAutoRectified => 'Raddrizzata automaticamente';

  @override
  String get scanPinchHint => 'Pizzica o tocca due volte per ingrandire';

  @override
  String scanCorner(int n) {
    return 'Angolo $n';
  }

  @override
  String get scanFullPage => 'Pagina intera';

  @override
  String get scanDetectEdges => 'Rileva bordi';

  @override
  String get scanNoEdges => 'Nessun bordo trovato: regola gli angoli manualmente.';

  @override
  String get scanExportTitle => 'Salva scansione';

  @override
  String get scanIdLayout => 'Layout';

  @override
  String get scanIdOnePage => 'Entrambi i lati su una pagina';

  @override
  String get scanIdTwoPages => 'Due pagine';

  @override
  String get scanIdPrivacy => 'Le scansioni dei documenti d’identità restano su questo dispositivo. Paperly non carica né legge mai i dati d’identità.';

  @override
  String get scanMakeSearchable => 'Rendi ricercabile (OCR)';

  @override
  String get scanMakeSearchableBody => 'Aggiunge testo nascosto e selezionabile per cercare e copiare.';

  @override
  String get scanOcrNotForIdCompose => 'Non disponibile per il layout combinato del documento.';

  @override
  String get scanOnDeviceNote => 'Elaborazione e riconoscimento del testo avvengono su questo dispositivo.';

  @override
  String get scanExtractReceipt => 'Estrai esercente, data, totale e imposta';

  @override
  String get ocrRecognizing => 'Riconoscimento del testo…';

  @override
  String get ocrAddingLayer => 'Aggiunta del livello di testo ricercabile…';

  @override
  String get ocrCreateSearchable => 'Crea PDF ricercabile';

  @override
  String get ocrExtractText => 'Estrai testo';

  @override
  String get ocrModeText => 'Estrai testo';

  @override
  String get ocrModeSearchable => 'PDF ricercabile';

  @override
  String get ocrTextInfo => 'Riconosce il testo di ogni pagina e lo salva in un file .txt da copiare, condividere o cercare.';

  @override
  String get ocrSearchableInfo =>
      'Mantiene ogni pagina esattamente com’è e aggiunge un livello di testo invisibile, così il PDF diventa ricercabile e selezionabile. Paperly verifica il risultato prima di salvare.';

  @override
  String get ocrOnDevice =>
      'Funziona su questo dispositivo — non viene caricato nulla. Inglese, francese, spagnolo, tedesco e italiano sono letti dal riconoscitore di scrittura latina di Google ML Kit; l\'arabo da Tesseract.';

  @override
  String get ocrVerified => 'Ricerca e selezione verificate';

  @override
  String ocrSummary(int recognized, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(recognized, locale: localeName, other: '$recognized pagine riconosciute', one: '1 pagina riconosciuta');
    return '$_temp0 • $skipped avevano già testo';
  }

  @override
  String get ocrResult => 'Testo riconosciuto';

  @override
  String get receiptExportCsv => 'Esporta CSV';

  @override
  String get receiptReading => 'Lettura dello scontrino…';

  @override
  String get receiptReview => 'Controlla i campi estratti e correggi ciò che non va. Sono suggerimenti, non dati verificati.';

  @override
  String get receiptNothingFound => 'Paperly non ha trovato campi dello scontrino. Puoi inserirli a mano ed esportare comunque.';

  @override
  String get receiptVendor => 'Esercente';

  @override
  String get receiptDate => 'Data';

  @override
  String get receiptTotal => 'Totale';

  @override
  String get receiptTax => 'Imposta';

  @override
  String get receiptCurrency => 'Valuta';

  @override
  String get receiptInvoiceNo => 'Numero fattura';

  @override
  String get annHighlight => 'Evidenzia';

  @override
  String get annUnderline => 'Sottolinea';

  @override
  String get annStrike => 'Barrato';

  @override
  String get annPen => 'Penna';

  @override
  String get annMarker => 'Evidenziatore';

  @override
  String get annNote => 'Nota';

  @override
  String get annTextBox => 'Casella di testo';

  @override
  String get annRect => 'Rettangolo';

  @override
  String get annCircle => 'Ellisse';

  @override
  String get annLine => 'Linea';

  @override
  String get annArrow => 'Freccia';

  @override
  String get annStamp => 'Timbro';

  @override
  String get annWidth => 'Spessore';

  @override
  String get annHintMarkup => 'Trascina sul testo per segnarlo. Nelle pagine scansionate viene segnata l’area trascinata.';

  @override
  String get annHintDraw => 'Disegna con il dito.';

  @override
  String get annHintTap => 'Tocca la pagina dove vuoi posizionarlo.';

  @override
  String get annHintWhiteout => 'Trascina per coprire un’area di bianco.';

  @override
  String get annHintShape => 'Trascina sulla pagina per disegnare.';

  @override
  String get editTabEditText => 'Modifica testo';

  @override
  String get editTabAddText => 'Aggiungi testo';

  @override
  String get editTabImage => 'Immagine';

  @override
  String get editTabErase => 'Cancella';

  @override
  String get editTabShape => 'Forma';

  @override
  String get editTabSelect => 'Sposta';

  @override
  String get editAddTextTitle => 'Aggiungi testo';

  @override
  String get editTextHint => 'Scrivi il testo';

  @override
  String get editNoteTitle => 'Nota adesiva';

  @override
  String get editNoteHint => 'Scrivi un commento';

  @override
  String get editExistingTitle => 'Modifica testo';

  @override
  String get editExistingBody => 'Le modifiche sostituiscono questo testo nel PDF. I caratteri non inclusi nel font originale vengono disegnati in Inter.';

  @override
  String get editDeleteText => 'Elimina questo testo';

  @override
  String get editExistingHint => 'Tocca un testo incorniciato per modificarlo o trascinalo per spostarlo.';

  @override
  String get editLoadingText => 'Ricerca del testo modificabile…';

  @override
  String get editNoTextObjects => 'Nessun testo modificabile in questa pagina (potrebbe essere una scansione). Usa invece Aggiungi testo.';

  @override
  String get editWhiteoutWarning => 'Il bianchetto copre il contenuto solo visivamente. Per rimuoverlo davvero, usa Oscura.';

  @override
  String get editSave => 'Salva come nuovo PDF';

  @override
  String get editSelectionHint => 'Trascina per spostare. Maniglie: dimensione e rotazione.';

  @override
  String get editTypography => 'Tipografia';

  @override
  String get editEditText => 'Modifica';

  @override
  String get editBold => 'Grassetto';

  @override
  String get editItalic => 'Corsivo';

  @override
  String get editSmaller => 'Più piccolo';

  @override
  String get editLarger => 'Più grande';

  @override
  String get editPrevPage => 'Pagina precedente';

  @override
  String get editNextPage => 'Pagina successiva';

  @override
  String get formsSave => 'Salva PDF compilato';

  @override
  String get formsFlatten => 'Appiattisci dopo la compilazione';

  @override
  String get formsFlattenBody => 'I campi diventano parte della pagina e non si possono più modificare.';

  @override
  String get formsNoneTitle => 'Nessun campo compilabile';

  @override
  String get formsNoneBody => 'Questo PDF non ha campi modulo. Puoi comunque scriverci sopra con Aggiungi testo.';

  @override
  String get formsOther => 'Altri campi';

  @override
  String get formsReadOnly => 'Campo di sola lettura';

  @override
  String formsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count campi compilabili', one: '1 campo compilabile');
    return '$_temp0';
  }

  @override
  String commonPageN(int n) {
    return 'Pagina $n';
  }

  @override
  String get redactInfo => 'Le aree segnate vengono rimosse definitivamente. Le pagine con segni vengono ricostruite come immagini, quindi il loro testo non è più selezionabile.';

  @override
  String get redactSearchHint => 'Testo da oscurare (nome, numero…)';

  @override
  String get redactMarkAll => 'Segna tutte le occorrenze';

  @override
  String get redactClearAll => 'Cancella tutti i segni';

  @override
  String get redactHint => 'Trascina sulla pagina per aggiungere un riquadro. Toccalo per spostarlo, ridimensionarlo o eliminarlo.';

  @override
  String get redactProcessing => 'Oscuramento delle pagine…';

  @override
  String get redactVerifying => 'Verifica dell’oscuramento…';

  @override
  String redactApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Applica $count oscuramenti', one: 'Applica 1 oscuramento', zero: 'Applica oscuramento');
    return '$_temp0';
  }

  @override
  String redactMatches(int count, String term) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occorrenze di «$term» segnate', one: '1 occorrenza di «$term» segnata');
    return '$_temp0';
  }

  @override
  String redactNoMatches(String term) {
    return 'Nessun testo selezionabile corrisponde a «$term». Le pagine scansionate richiedono prima l’OCR, oppure segna l’area a mano.';
  }

  @override
  String get signApply => 'Applica e salva';

  @override
  String get signType => 'Scrivi';

  @override
  String get signClear => 'Cancella';

  @override
  String get signUse => 'Posiziona sulla pagina';

  @override
  String get signTypeHint => 'Scrivi il tuo nome';

  @override
  String get signPadLabel => 'Area firma. Disegna la tua firma con un dito.';

  @override
  String get signInkColor => 'Colore inchiostro';

  @override
  String get signKindSignature => 'Firma';

  @override
  String get signKindInitials => 'Sigla';

  @override
  String get signFieldDate => 'Data';

  @override
  String get signFieldText => 'Testo';

  @override
  String get signFieldCheck => 'Segno di spunta';

  @override
  String get signDeleteSaved => 'Eliminare la firma salvata?';

  @override
  String get signDeleteSavedBody => 'Viene rimossa da questo dispositivo. I documenti già firmati non cambiano.';

  @override
  String get signAddNew => 'Aggiungi nuova';

  @override
  String get signAddNewBody => 'Disegno, testo o foto';

  @override
  String get signNotDigital => 'Firma come immagine, non una firma digitale basata su certificato.';

  @override
  String get editDiscardTitle => 'Scartare le modifiche?';

  @override
  String get editDiscardBody => 'Le modifiche non sono state salvate. Il PDF originale non viene mai modificato.';

  @override
  String get readPlay => 'Riproduci';

  @override
  String get readPause => 'Pausa';

  @override
  String get readPrevSentence => 'Frase precedente';

  @override
  String get readNextSentence => 'Frase successiva';

  @override
  String get readNoText => 'Questa pagina non ha un livello di testo (potrebbe essere una scansione). Esegui l’OCR per renderla leggibile.';

  @override
  String readNoVoice(String lang) {
    return 'Nessuna voce installata per «$lang». Aggiungine una in Impostazioni Android → Sintesi vocale.';
  }

  @override
  String readSentenceOf(int n, int total) {
    return 'Frase $n di $total';
  }

  @override
  String get compareOriginal => 'Originale';

  @override
  String get compareRevised => 'Revisionato';

  @override
  String get compareChoose => 'Scegli un PDF';

  @override
  String get compareRun => 'Confronta';

  @override
  String get comparePagesChanged => 'Pagine modificate';

  @override
  String get compareWordsAdded => 'Parole aggiunte';

  @override
  String get compareWordsRemoved => 'Parole rimosse';

  @override
  String get compareIdentical => 'Nessuna differenza nel testo';

  @override
  String get compareIdenticalBody => 'Il testo di ogni pagina coincide. Immagini e layout non vengono confrontati.';

  @override
  String get compareNoTextTitle => 'Niente da confrontare';

  @override
  String get compareNoTextBody => 'Almeno uno dei PDF non ha un livello di testo (potrebbe essere una scansione). Esegui prima l’OCR.';

  @override
  String get compareOnlyOriginal => 'Solo nell’originale';

  @override
  String get compareOnlyRevised => 'Solo nel revisionato';

  @override
  String compareChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count modifiche', one: '1 modifica');
    return '$_temp0';
  }

  @override
  String get compareSemantics => 'Differenze: il testo aggiunto è evidenziato in verde, quello rimosso è barrato in rosso.';

  @override
  String tablesScanning(int n, int total) {
    return 'Ricerca di tabelle… pagina $n di $total';
  }

  @override
  String tablesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Esporta $count tabelle in CSV', one: 'Esporta 1 tabella in CSV', zero: 'Esporta CSV');
    return '$_temp0';
  }

  @override
  String tablesTableLabel(int page, int rows, int cols) {
    return 'Pagina $page · $rows righe × $cols colonne';
  }

  @override
  String tablesMoreRows(int count) {
    return '+$count righe in più nel CSV';
  }

  @override
  String get tablesHint => 'Le tabelle vengono rilevate dall’allineamento del testo. Controlla l’anteprima; tocca una tabella per includerla o escluderla.';

  @override
  String get tablesNoneTitle => 'Nessuna tabella trovata';

  @override
  String get tablesNoneBody => 'Nel testo di questo PDF non sono state rilevate righe e colonne allineate.';

  @override
  String get tablesNoTextTitle => 'Nessun testo da analizzare';

  @override
  String get tablesNoTextBody => 'Questo PDF non ha un livello di testo (potrebbe essere una scansione). Esegui prima l’OCR, poi riprova.';

  @override
  String get aiTitle => 'Chiedi al tuo PDF';

  @override
  String get aiSubtitle => 'Cerca, cita e riassumi';

  @override
  String get aiName => 'Paperly Intelligence';

  @override
  String get aiIndexed => 'Testo indicizzato';

  @override
  String get aiNoTextLayer => 'Nessun livello di testo';

  @override
  String aiIndexing(int n, int total) {
    return 'Lettura delle pagine… $n di $total';
  }

  @override
  String get aiModeLocal => 'Ricerca privata sul dispositivo';

  @override
  String get aiModeLocalBody => 'Nulla lascia il tuo telefono. Le risposte sono passaggi citati dal documento con il numero di pagina, non testo generato dall’IA.';

  @override
  String get aiModeLocalBodyCanEnable => 'Nulla lascia il tuo telefono. Le risposte sono passaggi citati con il numero di pagina. Attiva Paperly AI per risposte scritte.';

  @override
  String get aiModeCloud => 'Paperly AI è attivo';

  @override
  String get aiModeCloudBody =>
      'Solo i passaggi rilevanti per la tua domanda vengono inviati al server di Paperly per scrivere una risposta con citazioni. Non vengono conservati né usati per l’addestramento. Puoi disattivarlo nelle Impostazioni.';

  @override
  String get aiEnableCloud => 'Attiva Paperly AI';

  @override
  String get aiConsentTitle => 'Inviare passaggi a Paperly AI?';

  @override
  String get aiConsentBody =>
      'Per scrivere le risposte, Paperly invia le parti del documento pertinenti alla domanda (non l’intero file) al server di Paperly, che usa un modello di IA per rispondere. Nulla viene conservato dopo la risposta e nulla viene usato per addestramento o pubblicità. Puoi disattivarlo nelle Impostazioni.';

  @override
  String get aiConsentAllow => 'Consenti';

  @override
  String get aiConsentNotNow => 'Non ora';

  @override
  String get aiInsights => 'Approfondimenti sul documento';

  @override
  String get aiSummarize => 'Riassumi';

  @override
  String get aiKeyRisks => 'Rischi principali';

  @override
  String get aiStudyCards => 'Schede di studio';

  @override
  String get aiTranslate => 'Traduci';

  @override
  String get aiKeySentences => 'Frasi chiave';

  @override
  String get aiFindDates => 'Trova date';

  @override
  String get aiFindAmounts => 'Trova importi';

  @override
  String get aiFindNone => 'Nessun risultato.';

  @override
  String get aiPromptSummary => 'Riassumi questo documento in pochi paragrafi brevi.';

  @override
  String get aiPromptRisks => 'Quali sono i principali rischi, obblighi e scadenze di questo documento?';

  @override
  String get aiPromptStudy => 'Crea schede di studio (domanda e risposta) da questo documento.';

  @override
  String get aiPromptTranslate => 'Traduci il contenuto essenziale di questo documento.';

  @override
  String get aiInputHint => 'Chiedi qualsiasi cosa su questo documento';

  @override
  String get aiInputHintLocal => 'Cerca in questo documento (es. pagamento in ritardo)';

  @override
  String get aiSend => 'Invia';

  @override
  String get aiTagLocal => 'Sul dispositivo';

  @override
  String get aiTagCloud => 'Paperly AI';

  @override
  String get aiPassagesIntro => 'Passaggi più pertinenti:';

  @override
  String get aiNoMatches => 'Nessun passaggio contiene queste parole. Prova altri termini.';

  @override
  String get aiNoTextTitle => 'Nessun testo da cercare';

  @override
  String get aiNoTextBody => 'Non è stato possibile leggere testo da questo PDF, nemmeno con l’OCR. Prova l’OCR con un’altra lingua.';

  @override
  String get aiGeneratedNote => 'Generato dall’IA dalle pagine citate. Verifica i dettagli importanti nel documento.';

  @override
  String get aiListen => 'Ascolta';

  @override
  String aiOpenPage(String label) {
    return 'Apri $label';
  }

  @override
  String get webConvert => 'Salva la pagina in PDF';

  @override
  String get webDownloading => 'Download e rendering della pagina…';

  @override
  String get webInvalidUrl => 'Inserisci un indirizzo web, come example.com/pagina';

  @override
  String get webPrivacy => 'Il tuo telefono scarica la pagina direttamente. I server di Paperly non sono coinvolti.';

  @override
  String get webLimits => 'Le pagine che richiedono l’accesso o creano il contenuto con script potrebbero non essere complete. Controlla il risultato prima di condividerlo.';

  @override
  String get convertRun => 'Converti';

  @override
  String get convertUploading => 'Caricamento e conversione…';

  @override
  String get convertChooseOffice => 'Scegli un file Word, Excel o PowerPoint';

  @override
  String get convertConsentTitle => 'Caricare questo file per la conversione?';

  @override
  String get convertConsentBody =>
      'La conversione Office avviene sul server di Paperly. Il file viene inviato tramite una connessione crittografata, convertito, restituito e subito eliminato dal server. Non viene mai usato per altro.';

  @override
  String get convertPrivacy => 'La conversione avviene sul server di Paperly dopo che accetti il caricamento. Tutto il resto di Paperly resta sul tuo telefono.';

  @override
  String get toolCropPages => 'Ritaglia pagine';

  @override
  String get toolCropPagesSub => 'Rifila i margini di una o di tutte le pagine';

  @override
  String get cropApply => 'Ritaglia e salva copia';

  @override
  String get cropAllPages => 'Tutte le pagine';

  @override
  String get cropThisPage => 'Questa pagina';

  @override
  String get cropInfo => 'Trascina la cornice o i suoi angoli. Il ritaglio nasconde ciò che è fuori dalla cornice; quel contenuto resta nel file.';

  @override
  String get cropReset => 'Pagina intera';

  @override
  String get settingsAiFeatures => 'Funzioni IA';

  @override
  String get settingsCloudAi => 'IA cloud';

  @override
  String get settingsNotConfigured => 'Non configurata';

  @override
  String get settingsConfigured => 'Connessa';

  @override
  String get settingsLocalSearch => 'Ricerca locale';

  @override
  String get settingsAvailable => 'Disponibile';

  @override
  String get settingsAiExplain =>
      'La ricerca locale trova passaggi, date, importi e attività nei tuoi documenti su questo dispositivo. L’IA cloud aggiunge riassunti scritti, risposte, traduzione e strumenti di studio.';

  @override
  String get settingsCloudAiInfo =>
      'L’IA cloud invia al server Paperly solo le parti del documento necessarie alla tua richiesta, e solo con il tuo consenso. Questa versione non ha un server Paperly configurato, quindi le funzioni cloud risultano non disponibili. Tutto ciò che funziona sul dispositivo resta disponibile.';

  @override
  String get topUpgrade => 'UPGRADE';

  @override
  String get topUpgradeSemantics => 'Passa a Paperly Premium';

  @override
  String get shapeRoundRect => 'Arrotondato';

  @override
  String get shapeTriangle => 'Triangolo';

  @override
  String get shapeCheck => 'Spunta';

  @override
  String get shapeCross => 'Croce';

  @override
  String get editStroke => 'Contorno';

  @override
  String get editFill => 'Riempimento';

  @override
  String get editNoFill => 'Nessun riempimento';

  @override
  String get editBringForward => 'Porta avanti';

  @override
  String get editSendBackward => 'Porta indietro';

  @override
  String get filterAuto => 'Auto';

  @override
  String get filterDocument => 'Documento';

  @override
  String get scanCapturing => 'Acquisizione…';

  @override
  String get scanNextSteps => 'Passaggi successivi facoltativi';

  @override
  String get scanContactTitle => 'Dati di contatto';

  @override
  String get scanCopyContact => 'Copia contatto';

  @override
  String get scanContactCopied => 'Contatto copiato. Incollalo nell\'app Contatti.';

  @override
  String get scanNoContactFields => 'Nessun dato di contatto riconosciuto su questo biglietto.';

  @override
  String get errCloudNotConfigured => 'Serve l\'IA cloud, che non è ancora configurata in questa versione di Paperly.';

  @override
  String get toolTasks => 'Attività e scadenze';

  @override
  String get toolTasksSub => 'Elenca attività, scadenze e responsabili';

  @override
  String aiDocType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'invoice': 'Fattura',
      'receipt': 'Ricevuta',
      'contract': 'Contratto',
      'cv': 'Curriculum',
      'letter': 'Lettera',
      'report': 'Relazione',
      'bankStatement': 'Estratto conto',
      'specification': 'Specifica',
      'meetingNotes': 'Verbale di riunione',
      'academic': 'Articolo accademico',
      'legal': 'Documento legale',
      'other': 'Documento',
    });
    return '$_temp0';
  }

  @override
  String aiField(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Titolo',
      'docDate': 'Data',
      'author': 'Autore',
      'pages': 'Pagine',
      'invoiceNumber': 'N. fattura',
      'issueDate': 'Data di emissione',
      'dueDate': 'Scadenza',
      'seller': 'Venditore',
      'buyer': 'Intestata a',
      'subtotal': 'Subtotale',
      'tax': 'Imposta',
      'total': 'Totale',
      'currency': 'Valuta',
      'paymentTerms': 'Termini di pagamento',
      'merchant': 'Esercente',
      'paymentMethod': 'Metodo di pagamento',
      'parties': 'Parti',
      'effectiveDate': 'Decorrenza',
      'term': 'Durata',
      'termination': 'Recesso',
      'governingLaw': 'Legge applicabile',
      'payment': 'Pagamento',
      'name': 'Nome',
      'email': 'Email',
      'phone': 'Telefono',
      'role': 'Ruolo',
      'skills': 'Competenze',
      'education': 'Formazione',
      'experience': 'Esperienza',
      'sender': 'Mittente',
      'recipient': 'Destinatario',
      'subject': 'Oggetto',
      'accountHolder': 'Intestatario',
      'accountNumber': 'Conto',
      'period': 'Periodo',
      'openingBalance': 'Saldo iniziale',
      'closingBalance': 'Saldo finale',
      'attendees': 'Partecipanti',
      'decisions': 'Decisioni',
      'abstract': 'Abstract',
      'keywords': 'Parole chiave',
      'court': 'Tribunale',
      'caseNumber': 'N. di ruolo',
      'other': 'Campo',
    });
    return '$_temp0';
  }

  @override
  String get aiNotSpecified => 'Non specificato';

  @override
  String get aiOverview => 'Panoramica';

  @override
  String get aiKeyFacts => 'Dati principali';

  @override
  String get aiKeyPoints => 'Punti chiave';

  @override
  String get aiFactFound => 'Trovato nel documento';

  @override
  String get aiTasksNone => 'In questo documento non sono state trovate attività o scadenze esplicite.';

  @override
  String aiTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count attività trovate', one: '1 attività trovata');
    return '$_temp0';
  }

  @override
  String get aiTaskResponsible => 'Responsabile';

  @override
  String get aiTaskDeadline => 'Scadenza';

  @override
  String get aiTaskAmount => 'Importo';

  @override
  String get aiTaskSource => 'Fonte';

  @override
  String get aiSummaryLocalNote => 'Letto sul tuo dispositivo: dati e frasi del documento, con le pagine. Attiva Paperly AI per un riassunto scritto.';

  @override
  String get aiSummaryLocalNoCloud => 'Letto sul tuo dispositivo: dati e frasi del documento, con le pagine. Un riassunto scritto richiede l\'IA cloud, non ancora configurata.';

  @override
  String get aiInputHintMulti => 'Chiedi su questi documenti';

  @override
  String get settingsDevKey => 'Chiave sviluppatore (non sicura)';

  @override
  String get cloudConfigure => 'Configura';

  @override
  String get cloudLearnMore => 'Scopri di più';

  @override
  String get translateNotConfigured => 'La traduzione cloud non è ancora configurata.';

  @override
  String get translateScopeText => 'Testo';

  @override
  String get translateScopePage => 'Pagina';

  @override
  String get translateScopeDocument => 'Intero documento';

  @override
  String get translateTo => 'Traduci in';

  @override
  String get translateAction => 'Traduci';

  @override
  String get translateHintText => 'Incolla o scrivi il testo da tradurre';

  @override
  String get translateWorking => 'Traduzione in corso…';

  @override
  String get translateSaveAsPdf => 'Salva come PDF';

  @override
  String get studyNotConfigured => 'Gli strumenti di studio richiedono l\'IA cloud, non ancora configurata.';

  @override
  String get studyNotes => 'Appunti di studio';

  @override
  String get studyFlashcards => 'Flashcard';

  @override
  String get studyQuiz => 'Quiz';

  @override
  String get studyQa => 'Domande di esercitazione';

  @override
  String get studyGlossary => 'Glossario';

  @override
  String get studyExplain => 'Spiega in modo semplice';

  @override
  String get studyScopePage => 'Questa pagina';

  @override
  String get studyScopeRange => 'Intervallo di pagine';

  @override
  String studyPagesRange(int from, int to) {
    return 'Pagine $from–$to';
  }

  @override
  String get studyGenerate => 'Genera';

  @override
  String get studyFlip => 'Tocca per la risposta';

  @override
  String get studyFlipBack => 'Tocca per la domanda';

  @override
  String get studyCorrect => 'Corretto';

  @override
  String studyIncorrect(String answer) {
    return 'Non proprio. La risposta è: $answer';
  }

  @override
  String studyScore(int score, int total) {
    return '$score su $total corrette';
  }

  @override
  String get convertOnDevice => 'Sul dispositivo';

  @override
  String get convertCloudHigh => 'Paperly Cloud · alta fedeltà';

  @override
  String get convertNeedsCloud => 'Questa conversione richiede Paperly Cloud.';

  @override
  String get convertFidelityBasic => 'Convertito sul telefono: testo, titoli, elenchi, tabelle e immagini vengono mantenuti. Caratteri e posizioni esatti possono variare (layout semplice).';

  @override
  String get convertFidelityTables => 'Convertito sul telefono: le tabelle del PDF diventano fogli, con gli importi come numeri. Il testo fuori dalle tabelle non è incluso.';

  @override
  String get convertFidelityHigh => 'Alta fedeltà con Paperly Cloud (Adobe PDF Services): il file viene caricato, convertito e poi eliminato.';

  @override
  String get convertUnsupported => 'Questo tipo di file non può essere convertito.';

  @override
  String get convertConverting => 'Conversione in corso…';

  @override
  String get scanDetectingPage => 'Rilevamento della pagina…';

  @override
  String get scanProcessing => 'Raddrizzamento e miglioramento…';

  @override
  String get scanProcessFailed => 'Impossibile elaborare questa pagina. Regola gli angoli e riprova.';

  @override
  String get scanHoldCompare => 'Tieni premuto per vedere la foto originale';

  @override
  String get proTitle => 'Paperly Pro';

  @override
  String get proSubtitle => 'Sblocca lo spazio di lavoro completo per i documenti.';

  @override
  String get proBenefitNoAds => 'Nessuna pubblicità';

  @override
  String get proBenefitOperations => 'Operazioni PDF illimitate';

  @override
  String get proBenefitSigning => 'Firme illimitate';

  @override
  String get proBenefitOcr => 'OCR e PDF ricercabili';

  @override
  String get proBenefitAi => 'Tutte le funzioni IA';

  @override
  String get proBenefitTools => 'Strumenti di conversione e modifica';

  @override
  String get proPlanLifetime => 'A vita';

  @override
  String get proBestValue => 'MIGLIOR VALORE';

  @override
  String get proLaunchOffer => 'OFFERTA DI LANCIO';

  @override
  String proOneTime(String price) {
    return '$price una tantum';
  }

  @override
  String proPerMonthEquivalent(String price) {
    return '≈ $price / mese';
  }

  @override
  String get proGet => 'Ottieni Paperly Pro';

  @override
  String get proStoreSoon => 'Gli acquisti saranno disponibili appena Paperly sarà su Google Play. Tutto il resto funziona gratis.';

  @override
  String get proUsdNote => 'Prezzi in dollari USA; Google Play mostra il prezzo nella tua valuta prima del pagamento.';

  @override
  String get proRenewal => 'I piani mensile e annuale si rinnovano automaticamente finché non li annulli su Google Play. A vita è un pagamento unico.';

  @override
  String get proCompareTitle => 'Gratis o Pro';

  @override
  String get proColFree => 'Gratis';

  @override
  String get proColPro => 'Pro';

  @override
  String get proRowBasics => 'Aprire, leggere, cercare, organizzare';

  @override
  String get proRowAds => 'Pubblicità';

  @override
  String get proRowOperations => 'Operazioni PDF';

  @override
  String get proRowRewarded => 'Annunci con premio per sbloccarne altre';

  @override
  String get proRowSigning => 'Firma';

  @override
  String get proRowOcr => 'OCR e PDF ricercabili';

  @override
  String get proRowAi => 'Funzioni IA';

  @override
  String get proRowTools => 'Conversione e modifica';

  @override
  String get proRowScanner => 'Scanner e strumenti avanzati';

  @override
  String get proCellIncluded => 'Incluso';

  @override
  String get proCellShown => 'Sì';

  @override
  String get proCellNone => 'Nessuna';

  @override
  String get proCellLimited => 'Limitato';

  @override
  String get proCellUnlimited => 'Illimitato';

  @override
  String get proCellRequired => 'Necessari';

  @override
  String get proCellNever => 'Mai';

  @override
  String proCellPerDay(int count) {
    return '$count al giorno';
  }

  @override
  String get proActive => 'Sei Pro';

  @override
  String get proManage => 'Gestisci abbonamento';

  @override
  String get aiQuotaTitle => 'Hai usato le azioni IA gratuite di oggi';

  @override
  String aiQuotaBody(int count) {
    return 'La versione gratuita include $count azioni IA al giorno (riassunti, risposte, traduzioni, studio). Paperly Pro rimuove il limite, oppure riprova domani.';
  }

  @override
  String get aiQuotaSeePro => 'Scopri Paperly Pro';

  @override
  String get toolInsertPages => 'Inserisci pagine';

  @override
  String get toolInsertPagesSub => 'Pagine vuote, un altro PDF o una scansione';

  @override
  String get toolRemoveBlank => 'Rimuovi pagine vuote';

  @override
  String get toolRemoveBlankSub => 'Trova ed elimina le pagine vuote';

  @override
  String get toolGrayscale => 'Scala di grigi / B/N';

  @override
  String get toolGrayscaleSub => 'Copia in grigio o in bianco e nero';

  @override
  String get toolResizePages => 'Ridimensiona pagine';

  @override
  String get toolResizePagesSub => 'Adatta ad A4, Letter e altri';

  @override
  String get toolExtractImages => 'Estrai immagini';

  @override
  String get toolExtractImagesSub => 'Salva le immagini di un PDF';

  @override
  String get toolToc => 'Sommario';

  @override
  String get toolTocSub => 'Aggiungi, rinomina o riordina segnalibri e capitoli';

  @override
  String get toolLetterhead => 'Carta intestata / sfondo';

  @override
  String get toolLetterheadSub => 'Aggiungi carta intestata, un’immagine o uno sfondo alle pagine';

  @override
  String get toolPdfA => 'Archivio PDF/A';

  @override
  String get toolPdfASub => 'Salva una copia PDF/A per l’archiviazione';

  @override
  String get toolFindReplace => 'Trova e sostituisci';

  @override
  String get toolFindReplaceSub => 'Trova parole e sostituiscile in tutto il PDF';

  @override
  String get toolCreateForm => 'Crea modulo compilabile';

  @override
  String get toolCreateFormSub => 'Campi di testo, caselle e firme';

  @override
  String get toolAddLinks => 'Aggiungi link';

  @override
  String get toolAddLinksSub => 'Collega testo o aree a siti, email o pagine';

  @override
  String get toolDuplexScan => 'Scansione fronte-retro';

  @override
  String get toolDuplexScanSub => 'Scansiona prima i fronti, poi i retri, in ordine';

  @override
  String get scanModeDuplex => 'Fronte-retro';

  @override
  String get duplexHint => 'Scansiona prima tutti i fronti';

  @override
  String get duplexScanBacks => 'Fronti finiti? Tocca qui e capovolgi la pila';

  @override
  String duplexBacks(int done, int total) {
    return 'Retri $done di $total';
  }

  @override
  String get bookTwoPages => 'Due pagine per foto';

  @override
  String get scanRemoveBlank => 'Rimuovi pagine vuote';

  @override
  String get scanRemoveBlankBody => 'Salta i lati vuoti, come il retro di un foglio stampato su un solo lato';

  @override
  String get scanAllBlank => 'Tutte le pagine sembrano vuote. Disattiva «Rimuovi pagine vuote» per tenerle.';

  @override
  String get commonAdd => 'Aggiungi';

  @override
  String get insertAction => 'Inserisci pagine';

  @override
  String get insertScanAction => 'Apri lo scanner';

  @override
  String get insertPosition => 'Posizione';

  @override
  String get insertAtStart => 'All\'inizio';

  @override
  String insertAfterPage(int page) {
    return 'Dopo la pagina $page';
  }

  @override
  String get insertWhat => 'Cosa inserire';

  @override
  String get insertBlank => 'Vuota';

  @override
  String get insertFromPdf => 'PDF';

  @override
  String get insertScan => 'Scansione';

  @override
  String insertBlankCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine vuote', one: '1 pagina vuota');
    return '$_temp0';
  }

  @override
  String get insertChoosePdf => 'Scegli un PDF';

  @override
  String get insertWhichPages => 'Pagine da inserire (vuoto = tutte)';

  @override
  String get insertScanInfo =>
      'Scansiona le nuove pagine con la fotocamera. All\'esportazione vengono inserite in questo PDF nella posizione scelta, in una nuova copia; l\'originale resta invariato.';

  @override
  String blankAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Rimuovi $count pagine', one: 'Rimuovi 1 pagina', zero: 'Rimuovi pagine');
    return '$_temp0';
  }

  @override
  String get blankScanning => 'Ricerca delle pagine vuote…';

  @override
  String get blankNone => 'Nessuna pagina vuota trovata';

  @override
  String blankFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Trovate $count pagine vuote. Tocca una pagina per tenerla.', one: 'Trovata 1 pagina vuota. Toccala per tenerla.');
    return '$_temp0';
  }

  @override
  String get recolorAction => 'Converti';

  @override
  String get recolorGray => 'Scala di grigi';

  @override
  String get recolorBw => 'Bianco e nero';

  @override
  String get recolorInfo => 'Le pagine vengono ridisegnate a 200 dpi in grigio o in bianco e nero puro, ideale per la stampa. Il testo resta ricercabile.';

  @override
  String get resizeAction => 'Ridimensiona';

  @override
  String get resizeSize => 'Formato pagina';

  @override
  String get resizeMargin => 'Margine';

  @override
  String get marginNone => 'Nessuno';

  @override
  String get marginSmall => 'Piccolo (1 cm)';

  @override
  String get marginLarge => 'Grande (2 cm)';

  @override
  String get resizeInfo => 'Il contenuto di ogni pagina viene scalato al nuovo formato e centrato, senza deformazioni.';

  @override
  String get extractImagesAction => 'Estrai immagini';

  @override
  String get extractImagesInfo => 'Salva ogni immagine incorporata nel PDF come file a sé, nella qualità originale. I duplicati vengono saltati.';

  @override
  String get extractImagesNone => 'Questo PDF non contiene immagini incorporate.';

  @override
  String get tocAction => 'Salva sommario';

  @override
  String get tocEmpty => 'Questo PDF non ha ancora un sommario. Aggiungi le voci qui sotto.';

  @override
  String get tocTitle => 'Titolo';

  @override
  String get tocPage => 'Pagina';

  @override
  String get tocOutdent => 'Riduci rientro';

  @override
  String get tocIndent => 'Aumenta rientro';

  @override
  String get tocMoveUp => 'Sposta su';

  @override
  String get tocMoveDown => 'Sposta giù';

  @override
  String get tocAdd => 'Aggiungi voce';

  @override
  String tocNewEntry(int number) {
    return 'Capitolo $number';
  }

  @override
  String get letterheadAction => 'Applica carta intestata';

  @override
  String get letterheadChoosePdf => 'PDF della carta intestata';

  @override
  String get letterheadChooseImage => '…o un\'immagine';

  @override
  String get letterheadFirstOnly => 'Solo la prima pagina';

  @override
  String get letterheadInfo => 'La tua carta intestata viene posta dietro il contenuto di ogni pagina, come carta prestampata.';

  @override
  String get pdfaAction => 'Crea PDF/A';

  @override
  String get pdfaInfo => 'Crea una copia d\'archivio PDF/A-2b: ogni pagina è salvata come immagine con testo invisibile e ricercabile. Link, moduli e livelli non vengono conservati.';

  @override
  String get replaceAction => 'Sostituisci tutto';

  @override
  String replaceDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occorrenze sostituite', one: '1 occorrenza sostituita', zero: 'Nulla è stato sostituito');
    return '$_temp0';
  }

  @override
  String get findLabel => 'Trova';

  @override
  String get replaceLabel => 'Sostituisci con';

  @override
  String get matchCase => 'Maiuscole/minuscole';

  @override
  String get findCountAction => 'Conta occorrenze';

  @override
  String get findNone => 'Nessuna occorrenza trovata';

  @override
  String findCount(int count, int pages) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occorrenze', one: '1 occorrenza');
    String _temp1 = intl.Intl.pluralLogic(pages, locale: localeName, other: '$pages pagine', one: '1 pagina');
    return '$_temp0 su $_temp1';
  }

  @override
  String findSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count occorrenze sono divise su più pezzi di testo e non possono essere sostituite.',
      one: '1 occorrenza è divisa su più pezzi di testo e non può essere sostituita.',
    );
    return '$_temp0';
  }

  @override
  String formAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Crea modulo ($count campi)', one: 'Crea modulo (1 campo)', zero: 'Crea modulo');
    return '$_temp0';
  }

  @override
  String formFieldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count campi', one: '1 campo');
    return '$_temp0';
  }

  @override
  String get formFieldText => 'Testo';

  @override
  String get formFieldMultiline => 'Paragrafo';

  @override
  String get formFieldCheckbox => 'Casella';

  @override
  String get formFieldSignature => 'Firma';

  @override
  String get formDrawHint => 'Trascina sulla pagina per disegnare un campo. Tocca un campo per spostarlo, ridimensionarlo o eliminarlo.';

  @override
  String get linkTargetTitle => 'Collega a';

  @override
  String get linkWebsite => 'Sito web';

  @override
  String get linkEmail => 'Email';

  @override
  String get linkPhone => 'Telefono';

  @override
  String get linkPage => 'Pagina';

  @override
  String linkToPage(int page) {
    return 'Pagina $page';
  }

  @override
  String linksAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Aggiungi $count link', one: 'Aggiungi 1 link', zero: 'Aggiungi link');
    return '$_temp0';
  }

  @override
  String get linkDrawHint => 'Tieni premuto o tocca due volte il testo per selezionarlo, oppure trascina su un’area. Tocca un link per spostarlo, ridimensionarlo, modificarlo o eliminarlo.';

  @override
  String get toolTypicalUse => 'Uso tipico';

  @override
  String get toolOpen => 'Apri strumento';

  @override
  String toolInfoFor(String tool) {
    return 'Informazioni su $tool';
  }

  @override
  String toolAbout(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Apre qualsiasi PDF con zoom fluido, ricerca, segnalibri e miniature, e ricorda dove eri arrivato.',
      'read_aloud': 'Legge il documento ad alta voce con le voci del telefono ed evidenzia ogni frase. Scegli voce, velocità e pagina di partenza.',
      'reading_mode': 'Mostra le pagine a schermo intero senza barre, con una modalità notte più riposante per gli occhi.',
      'scan': 'Acquisisce documenti cartacei con la fotocamera: Paperly trova i bordi, raddrizza la pagina, pulisce lo sfondo e salva un PDF.',
      'duplex_scan': 'Scansiona tutti i fronti di una pila, girala e scansiona i retri. Paperly mette ogni pagina in ordine e può saltare i retri vuoti.',
      'high_speed_scan': 'Acquisisce una pagina automaticamente ogni volta che ne tieni ferma una nuova sotto la fotocamera, senza toccare lo schermo.',
      'id_scan': 'Scansiona fronte e retro di un documento d’identità e li colloca a grandezza reale su una pagina.',
      'receipt_scan': 'Scansiona scontrini lunghi e stretti e legge negozio, data, totale e imposta per le note spese.',
      'book_scan': 'Scansiona libri aperti, appiattisce le pagine curve e può dividere una doppia pagina in due.',
      'image_to_pdf': 'Trasforma foto e immagini (JPG, PNG, WEBP) in un unico PDF con ordine, formato e margini a scelta.',
      'text_to_pdf': 'Crea un PDF pulito da testo digitato o incollato.',
      'web_to_pdf': 'Salva una pagina web pubblica come PDF con il motore del browser del telefono.',
      'edit_text': 'Modifica il testo esistente, aggiungi nuovo testo e inserisci immagini direttamente sulle pagine. I caratteri vengono riprodotti il più fedelmente possibile.',
      'annotate': 'Evidenzia, sottolinea, disegna e aggiungi note, forme e timbri. Le annotazioni restano modificabili in altri lettori PDF.',
      'add_image': 'Inserisce un’immagine, un logo o una foto in qualsiasi pagina; spostala, ridimensionala e ruotala.',
      'whiteout': 'Copre i contenuti con riquadri bianchi per nasconderli alla vista. Il testo sotto resta trovabile; usa Oscura per eliminarlo davvero.',
      'find_replace': 'Trova una parola o frase nel PDF e sostituisce ogni occorrenza mantenendo l’aspetto del testo circostante.',
      'add_links': 'Trasforma il testo selezionato o un’area della pagina in un link a un sito web, un indirizzo email, un numero di telefono o un’altra pagina. I link si possono spostare, ridimensionare, modificare o eliminare prima di salvare.',
      'sign': 'Disegna, digita o importa la tua firma, poi posizionala sulla pagina e regolane dimensione, posizione e angolo. È una firma immagine, non una firma digitale con certificato.',
      'fill_forms': 'Compila campi di testo, caselle e menu dei moduli PDF interattivi e salva il modulo completato.',
      'create_form': 'Disegna campi di testo, caselle e campi firma compilabili su qualsiasi PDF.',
      'merge': 'Unisce più PDF in un unico file nell’ordine che scegli.',
      'split': 'Divide un PDF in file separati per intervalli di pagine, pagina per pagina o per numero fisso di pagine.',
      'organize': 'Riordina, ruota, duplica ed elimina pagine con le miniature.',
      'extract_pages': 'Copia le pagine scelte in un nuovo PDF senza modificare l’originale.',
      'crop_pages': 'Ritaglia i margini di una pagina o di tutte.',
      'insert_pages': 'Aggiunge pagine vuote, pagine di un altro PDF o pagine appena scansionate in qualsiasi posizione.',
      'remove_blank': 'Trova le pagine vuote o quasi vuote e ti permette di controllarle prima di eliminarle.',
      'resize_pages': 'Adatta tutte le pagine ad A4, Letter, Legal, A5 o A3 con il margine che scegli.',
      'toc': 'Crea e modifica i segnalibri (sommario) che i lettori PDF mostrano nel pannello laterale.',
      'compress': 'Riduce il PDF ottimizzando immagini e struttura, e mostra la dimensione reale prima e dopo.',
      'flatten': 'Incorpora annotazioni e campi modulo nella pagina, così non si possono più modificare.',
      'repair': 'Ricostruisce la struttura interna di un PDF che non si apre o viene mostrato male.',
      'grayscale': 'Crea una copia del PDF in scala di grigi o in bianco e nero puro, con il testo ancora selezionabile.',
      'pdf_to_jpg': 'Salva ogni pagina come immagine JPG alla risoluzione che scegli.',
      'pdf_to_png': 'Salva ogni pagina come immagine PNG senza perdita.',
      'pdf_to_text': 'Esporta tutto il testo del PDF in un file TXT.',
      'extract_images': 'Salva le immagini contenute in un PDF come file separati, senza duplicati.',
      'pdfa': 'Crea una copia PDF/A per l’archiviazione a lungo termine, con un aspetto che resterà identico negli anni.',
      'office_to_pdf': 'Converte file Word, Excel e PowerPoint (DOCX, XLSX, PPTX) in PDF sul telefono.',
      'pdf_to_office': 'Converte un PDF in un documento Word, un foglio Excel o una presentazione PowerPoint modificabili. Prima di convertire vedi cosa verrà mantenuto.',
      'protect': 'Cifra il PDF con una password (AES-256) e può bloccare stampa o copia.',
      'unlock': 'Rimuove la password da un PDF che puoi aprire, usando la password corretta.',
      'redact': 'Segna aree o cerca parole, regola i riquadri neri, poi elimina per sempre il contenuto sottostante, senza possibilità di recupero.',
      'metadata': 'Mostra e rimuove le proprietà nascoste del documento come autore, titolo, app di origine e date.',
      'watermark': 'Aggiunge RISERVATO, BOZZA, COPIA o il tuo testo sulle pagine, con colore, angolo e opacità a scelta.',
      'page_numbers': 'Aggiunge i numeri di pagina in un angolo o al centro, con formato, dimensione e numero iniziale a scelta.',
      'header_footer': 'Crea intestazioni e piè di pagina con zone sinistra, centro e destra per testo, loghi, date, nome file e numeri di pagina, con anteprima dal vivo.',
      'stamp': 'Inserisce un timbro incorniciato come APPROVATO, RESPINTO, VERIFICATO, BOZZA o il tuo testo, se vuoi con la data di oggi.',
      'letterhead': 'Posiziona la tua carta intestata in PDF o un’immagine dietro ogni pagina, o solo dietro la prima.',
      'ocr': 'Riconosce il testo di pagine scansionate e foto sul telefono, così puoi copiarlo e modificarlo.',
      'searchable_pdf': 'Aggiunge un livello di testo invisibile alle pagine scansionate per poter cercare e copiare il testo del PDF.',
      'ask_pdf': 'Fai domande con parole tue e ottieni risposte basate solo sul documento, con le pagine di provenienza.',
      'summarize': 'Riassume il documento ed elenca punti chiave, date e importi, ciascuno collegato alla sua pagina.',
      'tasks': 'Elenca attività, obblighi e scadenze di un documento, con il responsabile e la pagina di provenienza.',
      'compare': 'Confronta due versioni di un PDF e mostra il testo aggiunto, rimosso e modificato.',
      'extract_tables': 'Rileva le tabelle nelle pagine e le esporta in CSV per i fogli di calcolo.',
      'receipt_extract': 'Legge esercente, data, totale e imposta dagli scontrini e li esporta in CSV.',
      'translate': 'Traduce il testo del documento in un’altra lingua e lo salva come nuovo PDF.',
      'study': 'Crea materiale di studio da un PDF: appunti, flashcard, quiz, domande di esercitazione e d’esame, glossari, schemi e altro, ciascuno collegato alla sua pagina.',
      'multi_ai': 'Fai una domanda su più documenti insieme e ottieni una risposta che indica documento e pagina di ogni informazione.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Aprire un contratto ricevuto via email e cercare «recesso».',
      'read_aloud': 'Ascoltare una relazione durante il tragitto.',
      'reading_mode': 'Leggere un lungo capitolo a letto la sera.',
      'scan': 'Scansionare un contratto firmato e rimandarlo in PDF.',
      'duplex_scan': 'Digitalizzare in una volta una pila di lettere fronte retro.',
      'high_speed_scan': 'Scansionare una dispensa di 20 pagine in un minuto.',
      'id_scan': 'Inviare una copia della carta d’identità a un padrone di casa.',
      'receipt_scan': 'Conservare gli scontrini di una trasferta per il rimborso.',
      'book_scan': 'Scansionare un capitolo di un libro della biblioteca.',
      'image_to_pdf': 'Unire le foto dei compiti in un unico PDF.',
      'text_to_pdf': 'Trasformare un appunto veloce in un PDF da condividere.',
      'web_to_pdf': 'Salvare un articolo online da leggere offline.',
      'edit_text': 'Correggere un refuso in una fattura PDF.',
      'annotate': 'Commentare una bozza per un collega.',
      'add_image': 'Aggiungere il logo aziendale a un preventivo.',
      'whiteout': 'Nascondere una nota scritta a mano prima di stampare.',
      'find_replace': 'Sostituire «2025» con «2026» in tutto un listino prezzi.',
      'add_links': 'Rendere cliccabile l’indirizzo web di una brochure.',
      'sign': 'Firmare un contratto d’affitto e rimandarlo.',
      'fill_forms': 'Compilare una candidatura dal telefono.',
      'create_form': 'Creare un modulo d’iscrizione da compilare sullo smartphone.',
      'merge': 'Unire lettera di presentazione, CV e certificati in un file.',
      'split': 'Separare i capitoli di un manuale.',
      'organize': 'Rimettere in ordine le pagine scansionate.',
      'extract_pages': 'Inviare solo la pagina 3 di una lunga relazione.',
      'crop_pages': 'Togliere ampi margini bianchi prima di stampare.',
      'insert_pages': 'Aggiungere a un contratto una pagina firmata e scansionata.',
      'remove_blank': 'Ripulire una scansione con retri vuoti.',
      'resize_pages': 'Portare un documento US Letter in A4 prima di stampare.',
      'toc': 'Aggiungere segnalibri dei capitoli a una lunga tesi.',
      'compress': 'Ridurre una scansione per rispettare il limite degli allegati email.',
      'flatten': 'Bloccare un modulo compilato prima di inviarlo.',
      'repair': 'Recuperare un PDF il cui download si è interrotto.',
      'grayscale': 'Risparmiare inchiostro stampando slide a colori.',
      'pdf_to_jpg': 'Pubblicare una pagina di un volantino sui social.',
      'pdf_to_png': 'Ottenere un’immagine nitida di un diagramma.',
      'pdf_to_text': 'Copiare il testo di una relazione in un’app di note.',
      'extract_images': 'Recuperare le foto dei prodotti da un catalogo.',
      'pdfa': 'Archiviare le fatture per il commercialista.',
      'office_to_pdf': 'Trasformare un CV Word in PDF prima di candidarsi.',
      'pdf_to_office': 'Modificare in Word il testo di una lettera PDF.',
      'protect': 'Proteggere una busta paga prima di inviarla via email.',
      'unlock': 'Rimuovere la password da un estratto conto che apri spesso.',
      'redact': 'Eliminare i dati personali prima di condividere un documento.',
      'metadata': 'Togliere il tuo nome da un file prima di pubblicarlo.',
      'watermark': 'Segnare una proposta come BOZZA.',
      'page_numbers': 'Numerare le pagine di un opuscolo stampato.',
      'header_footer': 'Mettere il logo in alto e «Pagina 2 di 14» in basso.',
      'stamp': 'Segnare una fattura come APPROVATA.',
      'letterhead': 'Mettere una lettera semplice su carta intestata aziendale.',
      'ocr': 'Copiare un paragrafo da una pagina di libro scansionata.',
      'searchable_pdf': 'Rendere ricercabile un archivio scansionato.',
      'ask_pdf': 'Chiedere «Qual è il preavviso?» su un contratto.',
      'summarize': 'Cogliere l’essenziale di una relazione di 40 pagine.',
      'tasks': 'Vedere cosa devi fare, e entro quando, in un contratto d’affitto.',
      'compare': 'Verificare cosa è cambiato in un contratto rivisto.',
      'extract_tables': 'Portare una tabella prezzi in Excel.',
      'receipt_extract': 'Preparare una nota spese.',
      'translate': 'Leggere in italiano un contratto scritto in tedesco.',
      'study': 'Ripassare un capitolo del corso con flashcard e un quiz di esercitazione.',
      'multi_ai': 'Confrontare i prezzi di tre preventivi.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String successSavedTo(String path) {
    return 'Salvato in $path';
  }

  @override
  String saveFolderLost(String folder) {
    return 'Paperly non può più scrivere in $folder. Scegli di nuovo la cartella nelle Impostazioni.';
  }

  @override
  String get saveFolderAskTitle => 'Dove deve salvare i file Paperly?';

  @override
  String saveFolderAskBody(String folder) {
    return 'Scegli una cartella una sola volta. PDF, scansioni e conversioni verranno salvati lì, visibili nel gestore file. Consiglio: crea una cartella chiamata $folder in Documents.';
  }

  @override
  String get saveFolderChoose => 'Scegli cartella';

  @override
  String get saveFolderNotNow => 'Non ora';

  @override
  String get settingsSaveLocationDocumentsBody => 'Consigliato. Visibile in File e nelle altre app, ordinato in PDF, Scans, Word, Excel e altro.';

  @override
  String get settingsSaveLocationPick => 'Scegli una cartella…';

  @override
  String settingsSaveLocationChange(String folder) {
    return 'Cambia cartella ($folder)';
  }

  @override
  String get settingsSaveLocationPickBody => 'Salva in una cartella a tua scelta, sul telefono o su una scheda SD.';

  @override
  String get settingsSaveLocationAppOnly => 'Solo in Paperly';

  @override
  String get settingsSaveLocationAppOnlyBody => 'I file restano nella libreria privata dell’app. Usa Condividi o Salva sul dispositivo per copiarne uno.';

  @override
  String settingsSaveLocationNow(String path) {
    return 'I nuovi file verranno salvati in $path';
  }

  @override
  String get commonEdit => 'Modifica';

  @override
  String get linkHighlight => 'Evidenzia';

  @override
  String get linkAddLink => 'Aggiungi link';

  @override
  String linksSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Salva $count modifiche', one: 'Salva 1 modifica', zero: 'Salva');
    return '$_temp0';
  }

  @override
  String get redactPreviewBanner => 'Anteprima: non è stato ancora rimosso nulla. Regola i riquadri, poi tocca Applica per eliminare il contenuto per sempre.';

  @override
  String get redactPreviewLabel => 'Anteprima';

  @override
  String get redactDone => 'Oscuramento applicato';

  @override
  String get signAddSignature => 'Aggiungi firma';

  @override
  String get signPlacingHint => 'Trascina per spostare · un angolo per ridimensionare · la maniglia in alto ruota';

  @override
  String get hfContent => 'Contenuto';

  @override
  String get hfBlank => 'Vuoto';

  @override
  String get hfText => 'Testo';

  @override
  String get hfPageNumber => 'Numero di pagina';

  @override
  String get hfPageOfTotalLabel => 'Pagina X di Y';

  @override
  String get hfTotalPages => 'Totale pagine';

  @override
  String get hfDate => 'Data';

  @override
  String get hfFileName => 'Nome file';

  @override
  String get hfImage => 'Immagine / logo';

  @override
  String hfPageOfTotal(String page, String total) {
    return 'Pagina $page di $total';
  }

  @override
  String get hfTextHint => 'es. RISERVATO o il nome di un progetto';

  @override
  String get hfChooseImage => 'Scegli immagine';

  @override
  String get hfChangeImage => 'Cambia immagine';

  @override
  String get hfImageSize => 'Dimensione logo';

  @override
  String get hfFont => 'Carattere';

  @override
  String get hfMargin => 'Margine';

  @override
  String get hfSkipFirst => 'Prima pagina diversa';

  @override
  String get hfSkipFirstBody => 'Nessuna intestazione o piè di pagina a pagina 1 (copertina)';

  @override
  String get hfMirror => 'Rifletti sulle pagine pari';

  @override
  String get hfMirrorBody => 'Scambia sinistra e destra sulle pagine pari, per opuscoli stampati';

  @override
  String get convertFidelityLayoutDocx =>
      'Convertito sul telefono in un documento Word modificabile: il testo mantiene caratteri, dimensioni, spessore, colori e posizione nella pagina; aree colorate, linee, bordi delle tabelle, immagini (con trasparenza) e intestazione/piè di pagina vengono mantenuti e le tabelle restano tabelle vere. Grafici e loghi disegnati non vengono ridisegnati.';

  @override
  String get convertFidelityLayoutPptx =>
      'Convertito sul telefono: una slide per pagina. Immagini, forme e colori restano invariati e tutto il testo diventa caselle di testo modificabili al loro posto.';

  @override
  String get studyConcepts => 'Concetti chiave';

  @override
  String get studySummary => 'Riassunto della sezione';

  @override
  String get studyOutline => 'Schema di studio';

  @override
  String get studyMindmap => 'Mappa mentale';

  @override
  String get studyFormulas => 'Formule';

  @override
  String get studyCompare => 'Confronta concetti';

  @override
  String get studyExam => 'Modalità esame';

  @override
  String get studyLikely => 'Possibili domande d’esame';

  @override
  String get studyReview => 'Ripasso per la memoria';

  @override
  String get studyAskMe => 'Interrogami';

  @override
  String get studyLearn => 'Impara';

  @override
  String get studyPractise => 'Esercitati';

  @override
  String get studyScope => 'Da';

  @override
  String get studyCompareHint => 'Cosa confrontare, es. TCP e UDP';

  @override
  String studySource(int page) {
    return 'Fonte: pagina $page';
  }

  @override
  String get studyAskMeStart => 'Inizia le domande';

  @override
  String get studyNothingFound => 'Nelle pagine scelte non è stato trovato nulla di questo tipo.';

  @override
  String get studyRegenerate => 'Rigenera';

  @override
  String get studySave => 'Salva serie';

  @override
  String get studySaved => 'Serie salvata su questo dispositivo';

  @override
  String get studySavedSets => 'Serie salvate';

  @override
  String get studyNoSavedSets => 'Nessuna serie salvata per questo documento.';

  @override
  String get studyShowAnswer => 'Mostra risposta';

  @override
  String get studyShowAllAnswers => 'Mostra tutte le risposte';

  @override
  String get studyHideAllAnswers => 'Nascondi risposte';

  @override
  String studyReviewProgress(int done, int total) {
    return '$done di $total ripassate';
  }

  @override
  String studyReviewDone(int known, int total) {
    return 'Ne sapevi $known su $total';
  }

  @override
  String get studyReviewAgain => 'Ripassa quelle sbagliate';

  @override
  String get studyGotIt => 'Lo sapevo';

  @override
  String get studyAgain => 'Di nuovo';

  @override
  String studyQuestionOf(int n, int total) {
    return 'Domanda $n di $total';
  }

  @override
  String get studyYourAnswer => 'La tua risposta';

  @override
  String get studyCheckAnswer => 'Controlla la risposta';

  @override
  String get studyVerdictCorrect => 'Corretto';

  @override
  String get studyVerdictPartly => 'In parte';

  @override
  String get studyVerdictIncorrect => 'Non proprio';

  @override
  String get studyMissing => 'Punti mancanti';

  @override
  String get studyModelAnswer => 'Risposta attesa';

  @override
  String get studyNextQuestion => 'Domanda successiva';

  @override
  String studyAskMeDone(int n) {
    return 'Fatto: $n domande risposte';
  }

  @override
  String studyAverageScore(int score) {
    return 'Punteggio medio: $score/100';
  }

  @override
  String get commonShowInFolder => 'Mostra nella cartella';

  @override
  String showInFolderManual(String folder) {
    return 'Apri l\'app File: il file è in $folder';
  }

  @override
  String get hfEnterHeaderText => 'Inserisci il testo dell\'intestazione';

  @override
  String get hfEnterFooterText => 'Inserisci il testo del piè di pagina';

  @override
  String get hfFontDefault => 'Predefinito';

  @override
  String hfFontCompatible(String font) {
    return 'Compatibile con $font';
  }

  @override
  String get hfBold => 'Grassetto';

  @override
  String get aiPeopleOrgs => 'Persone e organizzazioni';

  @override
  String get aiTimeline => 'Cronologia del documento';

  @override
  String get aiKeyTerms => 'Termini e clausole chiave';

  @override
  String get aiTypePerson => 'Persona';

  @override
  String get aiTypeOrganization => 'Organizzazione';

  @override
  String get aiTypeClause => 'Clausola';

  @override
  String get aiTypeTerm => 'Termine';

  @override
  String get ocrAutoNote => 'Riconosce da solo pagine in arabo, in scrittura latina o miste arabo/latino.';

  @override
  String get ocrArabicNote => 'Letto con Tesseract (arabo e inglese nella stessa pagina).';

  @override
  String get ocrLatinNote => 'Inglese, francese, spagnolo, tedesco e italiano condividono un unico riconoscitore di scrittura latina: ognuno legge tutte e cinque.';

  @override
  String ocrPagesWithoutText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine non contenevano testo leggibile e restano immagini.',
      one: '1 pagina non conteneva testo leggibile e resta un\'immagine.',
    );
    return '$_temp0';
  }

  @override
  String get scanNotSearchableTitle => 'Questo PDF non è ricercabile';

  @override
  String get scanOcrNoText =>
      'Nessun testo è stato riconosciuto nelle pagine scansionate, quindi la scansione è stata salvata senza livello di testo. Riprova con più luce o scegli la lingua del documento.';

  @override
  String get scanOcrFailed =>
      'Il testo è stato riconosciuto ma non è stato possibile aggiungerlo come livello ricercabile, quindi la scansione è stata salvata senza. Usa PDF ricercabile su di essa per riprovare.';

  @override
  String get qaImportPdf => 'Importa PDF';

  @override
  String get qaScanSub => 'Fotocamera e OCR';

  @override
  String get qaImportSub => 'Cloud e dispositivo';

  @override
  String get qaEditSub => 'Testo e oggetti';

  @override
  String get qaToolsSuite => 'Strumenti';

  @override
  String qaToolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count strumenti', one: '1 strumento');
    return '$_temp0';
  }

  @override
  String get homeAiStudy => 'Studio IA';

  @override
  String get categoryTax => 'Tasse e fisco';

  @override
  String get filesViewAll => 'Vedi tutto';

  @override
  String get filesAllFoldersTitle => 'Tutte le cartelle';

  @override
  String get searchFolders => 'Cartelle';

  @override
  String get searchDocuments => 'Documenti';

  @override
  String get settingsAccent => 'Colore di accento';

  @override
  String get accentIndigo => 'Indaco Paperly';

  @override
  String get accentViolet => 'Viola';

  @override
  String get accentEmerald => 'Smeraldo';

  @override
  String get accentBlue => 'Blu';

  @override
  String get accentRose => 'Rosa';

  @override
  String get settingsAppLock => 'Blocco biometrico';

  @override
  String get settingsAppLockSub => 'Richiede impronta o volto all\'apertura di Paperly. Il blocco schermo funge da riserva.';

  @override
  String get settingsAppLockCredential => 'Nessuna impronta o volto configurato: Paperly chiederà il blocco schermo (PIN, sequenza o password).';

  @override
  String get settingsAppLockNotEnrolled => 'Configura un\'impronta, un volto o un blocco schermo nelle impostazioni di Android per usarlo.';

  @override
  String get settingsAppLockUnavailable => 'Questo dispositivo non ha sensore biometrico né blocco schermo, quindi Paperly non può essere bloccato.';

  @override
  String get appLockReason => 'Sblocca Paperly';

  @override
  String get appLockTitle => 'Paperly è bloccato';

  @override
  String get appLockBody => 'Sblocca con impronta, volto o blocco schermo.';

  @override
  String get appLockUnlock => 'Sblocca';

  @override
  String get hfShowPage => 'Mostra l\'intera pagina';

  @override
  String get hfZoomHeader => 'Ingrandisci l\'intestazione';

  @override
  String get hfZoomFooter => 'Ingrandisci il piè di pagina';

  @override
  String get signVault => 'Archivio';

  @override
  String get signDrawTab => 'Disegna';

  @override
  String get signImageTab => 'Immagine';

  @override
  String get signImageBody => 'Scegli una foto o un\'immagine della tua firma. Paperly rimuove i margini vuoti.';

  @override
  String get signRemoveBackground => 'Rimuovi lo sfondo bianco';

  @override
  String get signRemoveBackgroundBody => 'La carta diventa trasparente; l\'inchiostro mantiene il suo colore';

  @override
  String get signChooseImage => 'Scegli immagine';

  @override
  String get signAutoSave => 'Salva nell\'archivio';

  @override
  String get signAutoSaveBody => 'Le nuove firme restano riutilizzabili con un tocco';

  @override
  String get signDateStamp => 'Aggiungi la data';

  @override
  String get signDateStampBody => 'La data di oggi sotto la firma';

  @override
  String get signVaultTitle => 'Firme salvate';

  @override
  String get signVaultPrivate => 'Sul dispositivo';

  @override
  String get signDefault => 'Predefinita';

  @override
  String get signSetDefault => 'Imposta predefinita';

  @override
  String get adPanelNote => 'Gli annunci mantengono Paperly gratuito';
}
