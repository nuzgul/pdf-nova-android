// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'PDF NOVA';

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
  String get profileTooltip => 'Il tuo PDF NOVA';

  @override
  String get profileTitle => 'Il tuo PDF NOVA';

  @override
  String get profilePlanFree => 'Piano gratuito';

  @override
  String get profilePlanPremium => 'PDF NOVA Pro';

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
  String get homeStorageTitle => 'Libreria PDF NOVA';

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
    return '«$name» verrà rimosso definitivamente da PDF NOVA. Le copie salvate altrove non sono interessate.';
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
  String get docDetailsLocationValue => 'Libreria privata di PDF NOVA (questo dispositivo)';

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
  String get toolDisabledNeedsBackend => 'Richiede il servizio cloud di PDF NOVA (non configurato)';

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
  String get toolReadAloud => 'Lettura ad alta voce e audio';

  @override
  String get toolReadAloudSub => 'Ascolta un PDF o salvalo in MP3';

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
  String get toolWhiteoutSub => 'Copre visivamente (non è sicuro)';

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
  String get toolRepair => 'Ripara e ricostruisci PDF';

  @override
  String get toolRepairSub => 'Ripara un PDF danneggiato';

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
  String get toolOfficeToPdfSub => 'Da Word, Excel e PowerPoint a PDF';

  @override
  String get toolPdfToOffice => 'PDF in Office';

  @override
  String get toolPdfToOfficeSub => 'PDF in Word, Excel o PowerPoint modificabili';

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
  String get toolRedactSub => 'Elimina per sempre i contenuti sensibili';

  @override
  String get toolMetadata => 'Rimuovi metadati';

  @override
  String get toolMetadataSub => 'Visualizza o rimuovi le proprietà del documento';

  @override
  String get toolWatermark => 'Filigrana';

  @override
  String get toolWatermarkSub => 'Aggiungi RISERVATO, BOZZA o il tuo testo';

  @override
  String get toolPageNumbers => 'Numeri di pagina';

  @override
  String get toolPageNumbersSub => 'Aggiungi numeri di pagina in qualsiasi posizione';

  @override
  String get toolHeaderFooter => 'Intestazione e piè di pagina';

  @override
  String get toolHeaderFooterSub => 'Testo, loghi, date e numeri di pagina';

  @override
  String get toolStamp => 'Timbri';

  @override
  String get toolStampSub => 'Timbri approvato, bozza o personalizzati';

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
  String get toolAskPdfSub => 'Risposte con riferimenti alle pagine';

  @override
  String get toolSummarize => 'Riassumi PDF';

  @override
  String get toolSummarizeSub => 'Punti chiave, date e importi con pagine';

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
  String get toolStudySub => 'Appunti, flashcard e quiz da un PDF';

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
  String get settingsScanQuality => 'Preset qualità scansione';

  @override
  String get scanQualityStandard => 'Standard (150 DPI)';

  @override
  String get scanQualityHigh => 'Alta (200 DPI)';

  @override
  String get scanQualityMax => 'Super HD (300 DPI)';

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
  String get settingsPrivacy => 'Privacy ed elaborazione';

  @override
  String get settingsLocalFirst => 'Prima locale';

  @override
  String get settingsCloudProcessing => 'Elaborazione cloud';

  @override
  String get settingsCloudProcessingSub => 'Chiedi prima di ogni attività cloud';

  @override
  String get settingsCloudNote => 'Elaborazione su questo dispositivo. Il contenuto va a PDF NOVA solo se confermi un’attività di IA o cloud.';

  @override
  String get settingsAutoPurge => 'Elimina file temporanei';

  @override
  String get settingsAutoPurgeSub => 'Elimina i temporanei dopo 24 ore';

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
  String get settingsSmartCategoriesSub => 'Da nomi dei file e testo';

  @override
  String get settingsAdPrivacy => 'Scelte di privacy per la pubblicità';

  @override
  String get settingsAi => 'Preferenze del copilota IA';

  @override
  String get settingsAiEngine => 'Motore IA';

  @override
  String get settingsAiEngineCloud => 'Cloud PDF NOVA (chiede prima di inviare)';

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
  String get settingsAbout => 'Informazioni su PDF NOVA';

  @override
  String get settingsReading => 'Lettura';

  @override
  String get settingsKeepAwake => 'Mantieni lo schermo acceso durante la lettura';

  @override
  String get settingsNightReading => 'Filtro lettura notturna';

  @override
  String get settingsNightReadingSub => 'Scurisce lo schermo, non i file';

  @override
  String settingsVersion(String version) {
    return 'PDF NOVA per Android • v$version';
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
  String get aboutTitle => 'Informazioni su PDF NOVA';

  @override
  String get aboutBody => 'PDF NOVA è uno spazio di lavoro documentale locale per leggere, scansionare, modificare, firmare e convertire PDF.';

  @override
  String get aboutLicenses => 'Licenze open source';

  @override
  String get helpTitle => 'Aiuto e assistenza';

  @override
  String get helpFaqOpen => 'Come apro un PDF da un’altra app?';

  @override
  String get helpFaqOpenA => 'Scegli «Apri con» o «Condividi» in qualsiasi app e seleziona PDF NOVA. Il file viene copiato nella tua libreria privata di PDF NOVA.';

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
  String get helpFaqRedactA => 'Sì. Le pagine oscurate vengono ricostruite come immagini senza le aree segnate, poi PDF NOVA verifica che il testo non sia più estraibile.';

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
  String get onbPrivacyBody => 'PDF NOVA funziona sul tuo dispositivo. Non viene caricato nulla a meno che tu non scelga una funzione cloud, e ti verrà chiesto prima.';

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
  String get errPermissionDenied => 'PDF NOVA non ha l’autorizzazione per farlo.';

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
  String get errAiUnavailable => 'L’IA non è disponibile. Il servizio PDF NOVA non è configurato o raggiungibile.';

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
  String get permCameraBody => 'PDF NOVA usa la fotocamera solo per scansionare documenti. Le foto restano su questo dispositivo.';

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
  String get successSavedToLibrary => 'Salvato nella tua libreria PDF NOVA';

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
  String get viewerEditPdf => 'Modifica';

  @override
  String get viewerAskAi => 'Chiedi all’IA';

  @override
  String get passwordTitle => 'Password richiesta';

  @override
  String get passwordBody => 'Questo PDF è protetto. Inserisci la password per aprirlo. PDF NOVA non la memorizza mai.';

  @override
  String get passwordHint => 'Password';

  @override
  String get passwordShow => 'Mostra password';

  @override
  String get passwordHide => 'Nascondi password';

  @override
  String get premiumAccess => 'ACCESSO PDFNOVA PRO';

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
  String get premiumUnavailable => 'Gli abbonamenti non sono ancora disponibili su questa versione o dispositivo. PDF NOVA resta completamente utilizzabile gratis.';

  @override
  String get premiumWelcome => 'Benvenuto in PDF NOVA Pro';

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
  String rewardWatch(int count) {
    return 'Guarda l’annuncio • sblocca $count';
  }

  @override
  String get rewardViewPremium => 'Vedi Premium';

  @override
  String get rewardFootnote => 'PDF NOVA supportato da annunci • il documento resta aperto e invariato';

  @override
  String get rewardLoading => 'Caricamento annuncio…';

  @override
  String get rewardLoadingBody => 'L’annuncio è fornito da Google. Durata e pulsante di chiusura dipendono dall’annuncio.';

  @override
  String get rewardGrantedBody => 'Grazie per sostenere PDF NOVA. L’esportazione ora continua.';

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
  String get originalsUntouched => 'I file originali non vengono mai modificati: PDF NOVA crea un nuovo documento.';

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
  String get organizeHint => 'Tocca per selezionare • tieni premuto e trascina per riordinare. Le nuove pagine vanno dopo la selezione.';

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
  String get imgNone => 'Aggiungi un’immagine da galleria, fotocamera o file, poi trascinala al suo posto.';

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
  String get protectAction => 'Blocca e proteggi';

  @override
  String get protectInfo => 'Viene creata una nuova copia crittografata su questo dispositivo. Password e documento non vengono mai caricati.';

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
  String get protectNoRecovery => 'PDF NOVA non memorizza mai questa password e non può recuperarla. Conservala in un posto sicuro.';

  @override
  String get unlockAction => 'Rimuovi password';

  @override
  String get unlockInfo => 'Hai inserito la password corretta. PDF NOVA salverà una copia non protetta; l’originale protetto viene conservato.';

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
      'La copia pulita viene riletta e la schermata del risultato elenca ogni proprietà rimasta. L\'originale non cambia. Testo nascosto, commenti e dati dei moduli non sono metadati: usa Oscura o Appiattisci.';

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
      'L’appiattimento riduce la modificabilità: i campi non si possono più compilare e le annotazioni non si possono modificare. PDF NOVA salva una nuova copia e conserva l’originale.';

  @override
  String get repairAction => 'Ripara e salva copia';

  @override
  String get repairInfo =>
      'PDF NOVA rilegge il file con un motore PDF tollerante e scrive una nuova struttura pulita. Questo risolve molti file danneggiati (tabelle di riferimenti rotte, salvataggi troncati). I file che non si aprono affatto non possono essere riparati sul dispositivo.';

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
  String get filterColor => 'Colore';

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
  String get scanIdPrivacy => 'Le scansioni dei documenti d’identità restano su questo dispositivo. PDF NOVA non carica né legge mai i dati d’identità.';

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
      'Mantiene ogni pagina esattamente com’è e aggiunge un livello di testo invisibile, così il PDF diventa ricercabile e selezionabile. PDF NOVA verifica il risultato prima di salvare.';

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
  String get receiptNothingFound => 'PDF NOVA non ha trovato campi dello scontrino. Puoi inserirli a mano ed esportare comunque.';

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
  String get annHintWhiteout => 'Trascina per coprire un\'area. Tocca una copertura per spostarla, ridimensionarla, cambiarne colore, duplicarla o eliminarla.';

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
  String get editExistingBody => 'Il tuo testo sostituisce questo nel PDF, con lo stesso carattere, dimensione e colore.';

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
  String get editSerif => 'Grazie';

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
  String get compareOriginal => 'Base';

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
  String get compareIdenticalBody => 'Il testo di ogni pagina coincide. Immagini e colori non vengono confrontati.';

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
  String get aiName => 'PDF NOVA Intelligence';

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
  String get aiModeLocalBodyCanEnable => 'Nulla lascia il tuo telefono. Le risposte sono passaggi citati con il numero di pagina. Attiva PDF NOVA AI per risposte scritte.';

  @override
  String get aiModeCloud => 'PDF NOVA AI è attivo';

  @override
  String get aiModeCloudBody =>
      'Solo i passaggi rilevanti per la tua domanda vengono inviati al server di PDF NOVA per scrivere una risposta con citazioni. Non vengono conservati né usati per l’addestramento. Puoi disattivarlo nelle Impostazioni.';

  @override
  String get aiEnableCloud => 'Attiva PDF NOVA AI';

  @override
  String get aiConsentTitle => 'Inviare passaggi a PDF NOVA AI?';

  @override
  String get aiConsentBody =>
      'Per scrivere le risposte, PDF NOVA invia le parti del documento pertinenti alla domanda (non l’intero file) al server di PDF NOVA, che usa un modello di IA per rispondere. Nulla viene conservato dopo la risposta e nulla viene usato per addestramento o pubblicità. Puoi disattivarlo nelle Impostazioni.';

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
  String get aiTagCloud => 'PDF NOVA AI';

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
  String get webPrivacy => 'Il tuo telefono scarica la pagina direttamente. I server di PDF NOVA non sono coinvolti.';

  @override
  String get webLimits =>
      'La pagina viene stampata come il sito la mostra a questo telefono. PDF NOVA non aggira mai accessi, paywall o restrizioni dei siti, quindi queste pagine possono risultare incomplete. Le pagine costruite da script potrebbero non essere visualizzate del tutto: controlla il risultato prima di condividerlo.';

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
      'La conversione Office avviene sul server di PDF NOVA. Il file viene inviato tramite una connessione crittografata, convertito, restituito e subito eliminato dal server. Non viene mai usato per altro.';

  @override
  String get convertPrivacy => 'La conversione avviene sul server di PDF NOVA dopo che accetti il caricamento. Tutto il resto di PDF NOVA resta sul tuo telefono.';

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
  String get settingsAiFeatures => 'Elaborazione e IA';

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
  String get settingsAiExplain => 'Riassunti, risposte e traduzione';

  @override
  String get topUpgrade => 'UPGRADE';

  @override
  String get topUpgradeSemantics => 'Passa a PDF NOVA Premium';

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
  String get filterObject => 'Oggetto';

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
  String get errCloudNotConfigured => 'Serve l\'IA cloud, che non è ancora configurata in questa versione di PDF NOVA.';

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
  String get aiTasksNone => 'Non sono state trovate attività o scadenze esplicite.';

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
  String get aiSummaryLocalNote => 'Letto sul tuo dispositivo: dati e frasi del documento, con le pagine. Attiva PDF NOVA AI per un riassunto scritto.';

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
  String get convertCloudHigh => 'PDF NOVA Cloud · alta fedeltà';

  @override
  String get convertNeedsCloud => 'Questa conversione richiede PDF NOVA Cloud.';

  @override
  String get convertFidelityBasic => 'Convertito sul telefono: testo, titoli, elenchi, tabelle e immagini vengono mantenuti. Caratteri e posizioni esatti possono variare (layout semplice).';

  @override
  String get convertFidelityTables =>
      'Convertito sul telefono: le tabelle di ogni pagina diventano un foglio con celle reali. Numeri, percentuali e date non ambigue sono salvati come valori; grassetto, colori, riempimenti, bordi e intestazioni unite sono mantenuti. Il testo fuori dalle tabelle va in un foglio «Testo». Immagini e grafici non sono inclusi.';

  @override
  String get convertFidelityHigh => 'Alta fedeltà con PDF NOVA Cloud (Adobe PDF Services): il file viene caricato, convertito e poi eliminato.';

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
  String get proTitle => 'PDF NOVA Pro';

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
  String get proGet => 'Ottieni PDF NOVA Pro';

  @override
  String get proStoreSoon => 'Gli acquisti saranno disponibili appena PDF NOVA sarà su Google Play. Tutto il resto funziona gratis.';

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
  String get proActive => 'Sei Pro';

  @override
  String get proManage => 'Gestisci abbonamento';

  @override
  String get aiQuotaSeePro => 'Scopri PDF NOVA Pro';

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
  String get toolTocSub => 'Modifica segnalibri e capitoli';

  @override
  String get toolLetterhead => 'Carta intestata / sfondo';

  @override
  String get toolLetterheadSub => 'Aggiungi carta intestata o sfondo alle pagine';

  @override
  String get toolPdfA => 'Archivio PDF/A';

  @override
  String get toolPdfASub => 'Salva una copia PDF/A per l’archiviazione';

  @override
  String get toolFindReplace => 'Trova e sostituisci';

  @override
  String get toolFindReplaceSub => 'Sostituisci parole in tutto il PDF';

  @override
  String get toolCreateForm => 'Crea modulo compilabile';

  @override
  String get toolCreateFormSub => 'Campi di testo, caselle e firme';

  @override
  String get toolAddLinks => 'Aggiungi link';

  @override
  String get toolAddLinksSub => 'Collega testo o aree a siti o pagine';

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
  String get resizeInfo => 'Ogni pagina assume la nuova dimensione e il suo contenuto viene spostato e scalato. Commenti, link e campi modulo mantengono la posizione originale.';

  @override
  String get extractImagesAction => 'Estrai immagini';

  @override
  String get extractImagesInfo =>
      'Vengono estratte solo le immagini incorporate nel PDF (foto, loghi, pagine scansionate), alla qualità originale; i duplicati vengono saltati. Testo e disegni vettoriali non sono immagini: per catturare pagine intere così come appaiono, convertile in JPG o PNG.';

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
      'read_aloud': 'Legge il documento ad alta voce con le voci del telefono evidenziando ogni frase, e può salvare la lettura in MP3. Scegli voce, velocità e pagine.',
      'reading_mode': 'Mostra le pagine a schermo intero senza barre, con una modalità notte più riposante per gli occhi.',
      'scan': 'Acquisisce documenti cartacei con la fotocamera: PDF NOVA trova i bordi, raddrizza la pagina, pulisce lo sfondo e salva un PDF.',
      'duplex_scan': 'Scansiona tutti i fronti di una pila, girala e scansiona i retri. PDF NOVA mette ogni pagina in ordine e può saltare i retri vuoti.',
      'high_speed_scan': 'Acquisisce una pagina automaticamente ogni volta che ne tieni ferma una nuova sotto la fotocamera, senza toccare lo schermo.',
      'id_scan': 'Scansiona fronte e retro di un documento d’identità e li colloca a grandezza reale su una pagina.',
      'receipt_scan': 'Scansiona scontrini lunghi e stretti e legge negozio, data, totale e imposta per le note spese.',
      'book_scan': 'Scansiona libri aperti, appiattisce le pagine curve e può dividere una doppia pagina in due.',
      'image_to_pdf': 'Trasforma foto e immagini (JPG, PNG, WEBP) in un unico PDF con ordine, formato e margini a scelta.',
      'text_to_pdf': 'Crea un PDF pulito da testo digitato o incollato.',
      'create_pdf': 'Compila un modello pronto (CV, fattura, lettera, planner, report e altro) con i tuoi dati ed esporta un PDF pronto per la stampa.',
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
      'repair': 'Ripara un PDF che non si apre o si vede male e ne ricostruisce la struttura interna conservando quanto più contenuto possibile.',
      'grayscale': 'Crea una copia del PDF in scala di grigi o in bianco e nero puro, con il testo ancora selezionabile.',
      'pdf_to_jpg': 'Salva ogni pagina come immagine JPG alla risoluzione che scegli.',
      'pdf_to_png': 'Salva ogni pagina come immagine PNG senza perdita.',
      'pdf_to_text': 'Esporta tutto il testo del PDF in un file TXT.',
      'extract_images': 'Salva le immagini contenute in un PDF come file separati, senza duplicati.',
      'pdfa': 'Crea una copia PDF/A per l’archiviazione a lungo termine, con un aspetto che resterà identico negli anni.',
      'office_to_pdf': 'Converte file Word, Excel e PowerPoint (DOCX, XLSX, PPTX) in PDF sul telefono.',
      'excel_to_pdf': 'Converte fogli Excel (XLSX, XLS, ODS) in PDF sul telefono: celle, colonne e fogli impaginati.',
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
      'translate': 'Traduce il testo del documento in un’altra lingua, su questo telefono con modelli linguistici scaricati o con l’IA cloud, e lo salva come nuovo PDF.',
      'study': 'Crea materiale di studio da un PDF: appunti, flashcard, quiz, domande di esercitazione e d’esame, glossari, schemi e altro, ciascuno collegato alla sua pagina.',
      'multi_ai': 'Fai una domanda su più documenti insieme e ottieni una risposta che indica documento e pagina di ogni informazione.',
      'cert_sign': 'Firma digitalmente un PDF con il tuo certificato (.p12 / .pfx). La firma dimostra chi ha firmato e se il file è stato modificato dopo.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Aprire un contratto ricevuto via email e cercare «recesso».',
      'read_aloud': 'Trasformare un report in MP3 per il tragitto.',
      'reading_mode': 'Leggere un lungo capitolo a letto la sera.',
      'scan': 'Scansionare un contratto firmato e rimandarlo in PDF.',
      'duplex_scan': 'Digitalizzare in una volta una pila di lettere fronte retro.',
      'high_speed_scan': 'Scansionare una dispensa di 20 pagine in un minuto.',
      'id_scan': 'Inviare una copia della carta d’identità a un padrone di casa.',
      'receipt_scan': 'Conservare gli scontrini di una trasferta per il rimborso.',
      'book_scan': 'Scansionare un capitolo di un libro della biblioteca.',
      'image_to_pdf': 'Unire le foto dei compiti in un unico PDF.',
      'text_to_pdf': 'Trasformare un appunto veloce in un PDF da condividere.',
      'create_pdf': 'Preparare una fattura ordinata per un cliente in due minuti.',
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
      'excel_to_pdf': 'Inviare un listino o un budget in un PDF che chiunque può aprire.',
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
      'cert_sign': 'Firmare un documento di gara con il certificato aziendale.',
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
    return 'PDF NOVA non può più scrivere in $folder. Scegli di nuovo la cartella nelle Impostazioni.';
  }

  @override
  String get saveFolderAskTitle => 'Dove deve salvare i file PDF NOVA?';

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
  String get settingsSaveLocationAppOnly => 'Solo in PDF NOVA';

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
      'Convertito sul telefono in un documento Word modificabile: formato pagina, testo con il suo carattere (Word sostituisce un carattere non installato), dimensione, peso, corsivo, colore, allineamento, interlinea e posizione; elenchi, colonne di testo, tabelle (riempimenti, bordi, intestazioni unite), aree colorate, linee, immagini (con trasparenza) e intestazione/piè di pagina. Spaziatura dei caratteri, grafici, curve e loghi disegnati non sono riprodotti.';

  @override
  String get convertFidelityLayoutPptx =>
      'Convertito sul telefono: una diapositiva per pagina, nel formato della pagina. Rettangoli, linee e immagini diventano forme modificabili sopra un\'immagine della restante grafica della pagina (curve, grafici); tutto il testo diventa caselle di testo modificabili al loro posto, con caratteri, dimensioni, peso e colori. Le pagine scansionate vengono lette con l\'OCR se è attivo.';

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
  String get accentIndigo => 'Indaco PDF NOVA';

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
  String get settingsAppLockCredential => 'Con il blocco schermo';

  @override
  String get settingsAppLockNotEnrolled => 'Imposta prima un blocco schermo';

  @override
  String get settingsAppLockUnavailable => 'Non disponibile sul dispositivo';

  @override
  String get appLockReason => 'Sblocca PDF NOVA';

  @override
  String get appLockTitle => 'PDF NOVA è bloccato';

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
  String get signImageBody => 'Scegli una foto o un\'immagine della tua firma. PDF NOVA rimuove i margini vuoti.';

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
  String get adPanelNote => 'Gli annunci mantengono PDF NOVA gratuito';

  @override
  String get settingsCloudStorage => 'Cloud e archiviazione';

  @override
  String get settingsVaultSync => 'PDF NOVA Vault Sync';

  @override
  String get settingsVaultSyncSub => 'Sincronizzazione cifrata end-to-end';

  @override
  String get settingsStorageCleaner => 'Pulizia archivio';

  @override
  String get settingsStorageCleanerSub => 'Cache e file temporanei';

  @override
  String settingsCleanSize(String size) {
    return 'Pulisci $size';
  }

  @override
  String get settingsNothingToClean => 'Niente da pulire';

  @override
  String get settingsSecurityBiometrics => 'Sicurezza documenti e biometria';

  @override
  String get settingsCryptoSignatures => 'Firme crittografiche';

  @override
  String get settingsScanner => 'Scanner';

  @override
  String get settingsAutoRectify => 'Raddrizzamento e prospettiva automatici';

  @override
  String get settingsAutoRectifySub => 'Bordi, prospettiva e ritaglio';

  @override
  String get settingsScanQualitySub => 'Più nitide, ma più memoria';

  @override
  String get scanQualityFast => 'Veloce (120 DPI)';

  @override
  String get settingsOfflineMode => 'Modalità offline';

  @override
  String get settingsOfflineModeSub => 'Elabora tutto su questo dispositivo';

  @override
  String get offlineModeBlocked => 'La modalità offline è attiva. Questo strumento richiede un servizio cloud, quindi non può funzionare finché l\'elaborazione resta su questo dispositivo.';

  @override
  String get offlineModeOpenSettings => 'Impostazioni modalità offline';

  @override
  String get settingsVersionBuild => 'Versione e build';

  @override
  String settingsVersionValue(String version, String build) {
    return 'PDF NOVA v$version • Build $build';
  }

  @override
  String get settingsVersionUpdates => 'Gli aggiornamenti arrivano tramite Google Play.';

  @override
  String get protectLocalTitle => 'Crittografato su questo dispositivo';

  @override
  String get protectProtectedTag => 'Protetto da password';

  @override
  String get protectUnprotectedTag => 'Non protetto';

  @override
  String get protectEncryption => 'Standard di crittografia';

  @override
  String get protectRecommended => 'Consigliato';

  @override
  String get protectAes256Sub => 'La protezione più forte, supportata dai lettori PDF attuali.';

  @override
  String get protectAes128Sub => 'Per lettori PDF meno recenti (Acrobat 7 e precedenti).';

  @override
  String get protectOpenPassword => 'Password di apertura';

  @override
  String get protectOpenPasswordSub => 'Richiesta a ogni apertura del documento.';

  @override
  String protectStrengthDetail(int count, int bits) {
    return '$count caratteri • circa $bits bit';
  }

  @override
  String get protectRestrict => 'Limita modifica e copia';

  @override
  String get protectRestrictSub => 'Scegli cosa può fare chi apre il file.';

  @override
  String get protectPrintSub => 'Risoluzione di stampa consentita';

  @override
  String get protectPrintHigh => 'Alta risoluzione';

  @override
  String get protectPrintLow => 'Bassa risoluzione';

  @override
  String get protectCopy => 'Copia ed estrazione dei contenuti';

  @override
  String get protectCopySub => 'Copiare testo e immagini in altre app. Gli screen reader mantengono sempre l’accesso.';

  @override
  String get protectAnnotations => 'Annotazioni e compilazione moduli';

  @override
  String get protectAnnotationsSub => 'Commenti, evidenziazioni e compilazione dei campi';

  @override
  String get protectAssembly => 'Riordino e assemblaggio pagine';

  @override
  String get protectAssemblySub => 'Inserire, ruotare, eliminare o estrarre pagine';

  @override
  String get protectOwnerPassword => 'Password dei permessi (facoltativa)';

  @override
  String get protectOwnerPasswordHelp => 'Serve per modificare i permessi in seguito. Senza, chiunque conosca la password di apertura può rimuovere le restrizioni.';

  @override
  String get protectOwnerSame => 'Usa una password diversa da quella di apertura, altrimenti chiunque apra il file può rimuovere le restrizioni.';

  @override
  String get redactTabAreas => 'Testo / area';

  @override
  String get redactTabFind => 'Cerca';

  @override
  String get redactTabSanitize => 'Pulisci';

  @override
  String redactOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi segnati in questa pagina',
      one: '1 elemento segnato in questa pagina',
      zero: 'Niente segnato in questa pagina',
    );
    return '$_temp0';
  }

  @override
  String get redactWholePage => 'Oscura pagina intera';

  @override
  String get redactPiiTitle => 'Rilevamento dati personali';

  @override
  String get redactPiiSub => 'Trova email, numeri di carta, IBAN, SSN statunitensi e numeri di telefono tramite schemi, su questo dispositivo. Le pagine scansionate richiedono prima l’OCR.';

  @override
  String get redactPiiScan => 'Analizza documento';

  @override
  String get redactPiiNone => 'Nessun dato personale trovato nel testo di questo documento.';

  @override
  String redactPiiMark(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Segna $count elementi', one: 'Segna 1 elemento', zero: 'Scegli cosa oscurare');
    return '$_temp0';
  }

  @override
  String redactPiiMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aree segnate. Controllale sulle pagine prima di applicare.',
      one: '1 area segnata. Controllala sulla pagina prima di applicare.',
    );
    return '$_temp0';
  }

  @override
  String get redactPiiEmail => 'Indirizzi email';

  @override
  String get redactPiiCard => 'Numeri di carta';

  @override
  String get redactPiiIban => 'IBAN';

  @override
  String get redactPiiSsn => 'SSN statunitensi';

  @override
  String get redactPiiPhone => 'Numeri di telefono';

  @override
  String get redactSanitizeSub => 'Sempre eseguito quando applichi l’oscuramento:';

  @override
  String get redactSanitizeMeta => 'Metadati rimossi';

  @override
  String get redactSanitizeMetaSub => 'Titolo, autore, app di creazione e date non vengono copiati nel file oscurato.';

  @override
  String get redactSanitizeOutline => 'Segnalibri e allegati rimossi';

  @override
  String get redactSanitizeOutlineSub => 'Indice, segnalibri e file incorporati non vengono copiati.';

  @override
  String get redactSanitizePages => 'Contenuto nascosto sotto i segni rimosso';

  @override
  String get redactSanitizePagesSub =>
      'Le pagine segnate vengono ricostruite come immagini: testo, contenuto vettoriale, annotazioni e campi modulo scompaiono. Le altre pagine vengono copiate invariate.';

  @override
  String get redactSanitizeVerify => 'Risultato verificato';

  @override
  String get redactSanitizeVerifySub =>
      'Il nuovo file viene riaperto e controllato: le pagine oscurate non contengono testo e i termini cercati sono spariti. Se un controllo fallisce non viene salvato nulla.';

  @override
  String organizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Applica modifiche ed esporta ($count pagine)', one: 'Applica modifiche ed esporta (1 pagina)');
    return '$_temp0';
  }

  @override
  String get organizeAddFiles => 'Aggiungi file / unisci';

  @override
  String get organizeInsertBlank => 'Inserisci pagina vuota';

  @override
  String get organizeRotateAll => 'Ruota tutto';

  @override
  String organizeSelectedOf(int count, int total) {
    return '$count di $total selezionate';
  }

  @override
  String get organizeBlankPage => 'Pagina vuota';

  @override
  String get organizeExtractShort => 'Estrai';

  @override
  String get tocOutline => 'Struttura del documento';

  @override
  String get tocPageBookmarks => 'Segnalibri di pagina';

  @override
  String get tocOpenPage => 'Apri questa pagina';

  @override
  String get tocExpandAll => 'Espandi tutto';

  @override
  String get tocCollapseAll => 'Comprimi tutto';

  @override
  String get tocNoMatch => 'Nessuna voce corrisponde alla ricerca.';

  @override
  String tocPageChip(int page) {
    return 'P. $page';
  }

  @override
  String get tocBookmarkPage => 'Aggiungi un segnalibro a questa pagina in PDF NOVA';

  @override
  String get tocNoBookmarks =>
      'Nessun segnalibro di pagina. Aggiungili durante la lettura o con la stella accanto a una voce della struttura. I segnalibri restano in PDF NOVA; la struttura viene salvata nel PDF.';

  @override
  String get tocAddToOutline => 'Aggiungi alla struttura';

  @override
  String tocEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count voci', one: '1 voce', zero: 'Nessuna voce');
    return '$_temp0';
  }

  @override
  String get tocAddShort => 'Voce';

  @override
  String get tocSearchHint => 'Cerca titoli o segnalibri…';

  @override
  String get extractImagesEmbeddedTitle => 'Immagini incorporate, non pagine intere';

  @override
  String get extractImagesWholePages => 'Converti invece pagine intere in immagini';

  @override
  String get extractImagesZoom => 'Ingrandisci';

  @override
  String extractImagesPage(int page) {
    return 'Pagina $page';
  }

  @override
  String extractImagesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Esporta $count immagini', one: 'Esporta 1 immagine', zero: 'Seleziona immagini da esportare');
    return '$_temp0';
  }

  @override
  String extractImagesSelected(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count immagini selezionate • $size', one: '1 immagine selezionata • $size');
    return '$_temp0';
  }

  @override
  String get extractImagesScanning => 'Ricerca immagini…';

  @override
  String extractImagesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count immagini trovate', one: '1 immagine trovata', zero: 'Nessuna immagine');
    return '$_temp0';
  }

  @override
  String get extractImagesNoneBody => 'Le sue pagine contengono solo testo e disegni vettoriali. Per ottenere immagini delle pagine, convertile in JPG o PNG.';

  @override
  String extractImagesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count immagini', one: '1 immagine');
    return '$_temp0';
  }

  @override
  String get extractImagesSettings => 'Impostazioni di esportazione';

  @override
  String get extractImagesFormat => 'Formato';

  @override
  String get extractImagesOriginal => 'Originale';

  @override
  String get extractImagesSkipSmall => 'Salta immagini minuscole';

  @override
  String get extractImagesSkipSmallSub => 'Spaziatori, elenchi puntati e icone sotto i 100 px';

  @override
  String extractImagesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count nascoste', one: '1 nascosta');
    return '$_temp0';
  }

  @override
  String get designScope => 'Applica a';

  @override
  String get designSkipFirst => 'Tutte tranne la copertina';

  @override
  String get designFirstOnly => 'Solo la prima pagina';

  @override
  String get designCustomRange => 'Intervallo personalizzato';

  @override
  String get designType => 'Tipo';

  @override
  String get designTypeText => 'Testo';

  @override
  String get designTypeLogo => 'Logo';

  @override
  String get designPickLogo => 'Scegli un\'immagine del logo';

  @override
  String get designPickLogoSub => 'Un PNG con trasparenza dà il risultato migliore';

  @override
  String get designStampPresets => 'Timbri';

  @override
  String get designNewStamp => 'Testo del nuovo timbro';

  @override
  String get designLayout => 'Disposizione';

  @override
  String get designSingle => 'Singolo';

  @override
  String get designTiled => 'Affiancato';

  @override
  String get designOrientation => 'Orientamento';

  @override
  String get designDiagonal => 'Diagonale';

  @override
  String get designHorizontal => 'Orizzontale';

  @override
  String get designTilt => 'Inclinazione';

  @override
  String get letterheadSource => 'Carta intestata o sfondo';

  @override
  String get letterheadPdfSub => 'Prima pagina di un PDF, posta dietro ogni pagina';

  @override
  String get letterheadImageSub => 'Un\'immagine (PNG o JPEG), posta dietro ogni pagina';

  @override
  String get compareActive => 'Confronto attivo';

  @override
  String get compareSwap => 'Scambia';

  @override
  String get compareExport => 'Esporta report (PDF / riepilogo)';

  @override
  String comparePageCounts(int a, int b) {
    return 'Numero di pagine diverso: $a contro $b';
  }

  @override
  String get compareListView => 'Elenco';

  @override
  String get comparePageMap => 'Mappa delle pagine';

  @override
  String get compareFilterAll => 'Tutte';

  @override
  String get compareFilterAdded => 'Aggiunte';

  @override
  String get compareFilterRemoved => 'Eliminazioni';

  @override
  String get compareBoth => 'Entrambe';

  @override
  String get compareOnePdfOnly => 'Solo in un PDF';

  @override
  String get compareUnchanged => 'invariata';

  @override
  String comparePagesAnalyzed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine analizzate', one: '1 pagina analizzata');
    return '$_temp0';
  }

  @override
  String get compareScopeTitle => 'Cosa viene confrontato';

  @override
  String get compareScopeBody =>
      'Il testo di ogni pagina parola per parola, le pagine presenti in un solo file, le dimensioni delle pagine e le proprietà del documento. Con «Ignora spazi e formattazione» le parole spezzate a fine riga e le virgolette o i trattini tipografici non contano come modifiche. Immagini e colori non vengono confrontati.';

  @override
  String get extractTabReceipts => 'Ricevute e fatture';

  @override
  String get extractTabTables => 'Tabelle di dati';

  @override
  String get tablesEditCell => 'Modifica cella';

  @override
  String get tablesHintEdit => 'Le tabelle vengono rilevate dall\'allineamento del testo: controllale. Tocca il titolo di una tabella per includerla o escluderla, tocca una cella per correggerla.';

  @override
  String get tablesAddRow => 'Aggiungi riga';

  @override
  String get tablesOutput => 'Formato di output';

  @override
  String get tablesCsv => 'Valori separati da virgola (.csv)';

  @override
  String get tablesCsvSub => 'Un file per tabella, si apre ovunque';

  @override
  String get tablesXlsx => 'Microsoft Excel (.xlsx)';

  @override
  String get tablesXlsxSub => 'Una cartella di lavoro, un foglio per tabella; importi salvati come numeri';

  @override
  String tablesExportXlsx(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Esporta $count tabelle in Excel', one: 'Esporta 1 tabella in Excel', zero: 'Seleziona tabelle da esportare');
    return '$_temp0';
  }

  @override
  String get receiptExportXlsx => 'Esporta in Excel (.xlsx)';

  @override
  String get receiptExtracted => 'Campi estratti';

  @override
  String receiptFieldsFound(int count, int total) {
    return '$count campi su $total trovati';
  }

  @override
  String get repairChecking => 'Controllo…';

  @override
  String get repairUnreadable => 'Illeggibile';

  @override
  String get repairHealthy => 'Nessun danno';

  @override
  String get repairIssues => 'Problemi rilevati';

  @override
  String get repairDiagnostics => 'Controllo della struttura';

  @override
  String get repairDiagnosticsSub => 'Ciò che PDF NOVA riesce a leggere in questo file, verificato su questo dispositivo';

  @override
  String get repairHeader => 'Intestazione PDF';

  @override
  String get repairEof => 'Marcatore di fine file';

  @override
  String get repairEngine => 'Si apre nel motore di riparazione';

  @override
  String get repairStrict => 'Parser rigoroso';

  @override
  String get repairMissing => 'Mancante';

  @override
  String get repairFound => 'Presente';

  @override
  String get repairFailed => 'Non riuscito';

  @override
  String get repairOk => 'Leggibile';

  @override
  String get repairCantTitle => 'Questo file non può essere riparato qui';

  @override
  String get repairCantBody =>
      'Il motore di PDF NOVA non riesce ad aprirlo, quindi non c’è nulla da ricostruire. Il file potrebbe essere troncato, non essere un PDF o essere troppo danneggiato per una riparazione sul dispositivo. Prova a procurarti una nuova copia.';

  @override
  String get repairHealthyTitle => 'Questo PDF sembra integro';

  @override
  String get repairHealthyBody => 'Non sono stati trovati danni strutturali. Ricostruirlo comunque ne riscrive la struttura, cosa che può aiutare le app che ancora rifiutano di aprirlo.';

  @override
  String get repairMode => 'Modalità di ricostruzione';

  @override
  String get repairRebuild => 'Ricostruisci la struttura';

  @override
  String get repairRebuildSub => 'Riscrive la tabella dei riferimenti e l’albero delle pagine in un nuovo file. Mantiene testo, immagini e qualità vettoriale.';

  @override
  String get repairRaster => 'Ricostruisci le pagine come immagini';

  @override
  String get repairRasterSub =>
      'Ridisegna come immagine ogni pagina ancora visualizzabile. Per contenuti grafici molto danneggiati; il testo non è più selezionabile e le pagine non riuscite vengono saltate.';

  @override
  String get repairText => 'Recupera solo il testo';

  @override
  String get repairTextSub => 'Recupera il testo leggibile in un nuovo PDF semplice. Impaginazione e immagini vanno perse.';

  @override
  String get repairVerifying => 'Controllo del file riparato…';

  @override
  String get repairLocal => 'Riparato su questo dispositivo; il file non viene mai caricato. L’originale resta invariato.';

  @override
  String get webAddress => 'Indirizzo web';

  @override
  String get webLayout => 'Layout della pagina';

  @override
  String get webOrientation => 'Orientamento';

  @override
  String get webPortrait => 'Verticale';

  @override
  String get webLandscape => 'Orizzontale';

  @override
  String get webMargins => 'Margini';

  @override
  String get webMarginsSub => 'Circa 1,3 cm intorno alla pagina; disattiva per arrivare ai bordi';

  @override
  String get webStampSource => 'Aggiungi indirizzo di origine e data';

  @override
  String get webStampSourceSub => 'Una piccola riga in fondo a ogni pagina';

  @override
  String get webPrivacyTitle => 'Caricata dal tuo telefono';

  @override
  String get webLimitsTitle => 'Cosa viene acquisito';

  @override
  String get convertTabFromPdf => 'Da PDF ad altri formati';

  @override
  String get convertTabToPdf => 'Da documenti a PDF';

  @override
  String convertAccepted(String formats) {
    return 'Accettati: $formats';
  }

  @override
  String get convertOfficeFormats => 'Formati Office';

  @override
  String get convertWord => 'Word (.docx)';

  @override
  String get convertWordSub => 'Testo e impaginazione, modificabili in Word';

  @override
  String get convertExcel => 'Excel (.xlsx)';

  @override
  String get convertExcelSub => 'Tabelle e testo come celle di foglio di calcolo';

  @override
  String get convertPowerPoint => 'PowerPoint (.pptx)';

  @override
  String get convertPowerPointSub => 'Ogni pagina come diapositiva';

  @override
  String get convertOtherTools => 'Altre conversioni';

  @override
  String get convertImages => 'Immagini (JPG / PNG)';

  @override
  String get convertImagesSub => 'Ogni pagina come immagine';

  @override
  String get convertCsv => 'Tabelle in CSV / Excel';

  @override
  String get convertCsvSub => 'Tabelle rilevate, modificabili prima dell\'esportazione';

  @override
  String get convertPickFirst => 'Scegli prima un PDF';

  @override
  String get readPlaying => 'In riproduzione';

  @override
  String get readPaused => 'In pausa';

  @override
  String readMinutesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Circa $count min rimanenti in questa pagina',
      one: 'Circa 1 min rimanente in questa pagina',
      zero: 'Meno di un minuto rimanente in questa pagina',
    );
    return '$_temp0';
  }

  @override
  String readSleepAt(String time) {
    return 'Si ferma alle $time';
  }

  @override
  String get readTapHint => 'Tocca una frase della pagina per leggere da lì';

  @override
  String get readVoice => 'Voce';

  @override
  String get readNoVoices => 'Nessuna voce trovata per questa lingua. Installane una in Impostazioni Android → Sintesi vocale.';

  @override
  String get readVoiceSpeed => 'Voce e velocità';

  @override
  String get readPitch => 'Tono';

  @override
  String get readVoiceDefault => 'Voce predefinita';

  @override
  String get readSleepOff => 'Nessun timer';

  @override
  String readSleepMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get formsTabFill => 'Compila';

  @override
  String get formsTabBuild => 'Crea modulo';

  @override
  String formsCompleted(int done, int total) {
    return '$done campi su $total compilati';
  }

  @override
  String get formsJumpEmpty => 'Prossimo vuoto';

  @override
  String get formsSignTitle => 'Firma questo documento';

  @override
  String get formsSignSub => 'I campi firma si firmano in Firma PDF (firma disegnata, digitata o immagine)';

  @override
  String get formFieldDropdown => 'Menu a tendina';

  @override
  String get formDropdownOptions => 'Opzioni del menu';

  @override
  String get formDropdownOptionsHint => 'Sì, No, Forse';

  @override
  String get formRename => 'Rinomina';

  @override
  String get studyReading => 'Lettura…';

  @override
  String get studyTextReady => 'Testo pronto';

  @override
  String get studyHowMany => 'Quante';

  @override
  String get studyShuffle => 'Mescola';

  @override
  String get studyExportAnki => 'Mazzo Anki (CSV)';

  @override
  String get studyExportPdf => 'Esporta PDF';

  @override
  String studyCardsRated(int done, int total) {
    return '$done di $total carte valutate';
  }

  @override
  String studyMastery(int percent) {
    return 'Padronanza $percent%';
  }

  @override
  String get studyHard => 'Difficile';

  @override
  String get studyGood => 'Bene';

  @override
  String get studyMastered => 'Padroneggiata';

  @override
  String get translateSingle => 'Un documento';

  @override
  String get translateAcross => 'Più documenti';

  @override
  String get translateWhat => 'Cosa tradurre';

  @override
  String get translateFromAuto => 'Origine: rilevata';

  @override
  String get translateOnly => 'Traduzione';

  @override
  String get translateSideBySide => 'Affiancati';

  @override
  String get translateOriginal => 'Originale';

  @override
  String get translateSaveBilingual => 'Salva PDF bilingue';

  @override
  String get translateLayoutNote => 'I PDF salvati contengono solo il testo; l\'impaginazione originale non viene mantenuta.';

  @override
  String get findWholeWord => 'Parola intera';

  @override
  String get replaceCaseAsTyped => 'Come digitato';

  @override
  String get replaceCaseMatch => 'Mantieni maiuscole';

  @override
  String get replaceCaseUpper => 'MAIUSCOLO';

  @override
  String get replaceCaseTitle => 'Iniziali Maiuscole';

  @override
  String get findOptions => 'Parametri di ricerca';

  @override
  String get findPagePreview => 'Anteprima pagina';

  @override
  String get findPrev => 'Risultato precedente';

  @override
  String get findNext => 'Risultato successivo';

  @override
  String findMatchOf(int n, int total) {
    return 'Risultato $n di $total';
  }

  @override
  String get findShowOriginal => 'Originale evidenziato';

  @override
  String get findShowReplaced => 'Anteprima sostituita';

  @override
  String get replaceScope => 'Ambito della sostituzione';

  @override
  String get replaceScopeAll => 'Sostituisci tutti i risultati';

  @override
  String get replaceScopeCurrent => 'Sostituisci solo il risultato corrente';

  @override
  String get replaceScopePages => 'Solo le pagine scelte';

  @override
  String get replaceScopePagesSub => 'Intervallo personalizzato, es. 1-5, 12';

  @override
  String get findByPage => 'Occorrenze per pagina';

  @override
  String findPageMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count risultati', one: '1 risultato');
    return '$_temp0';
  }

  @override
  String replaceConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Sostituire $count occorrenze?', one: 'Sostituire 1 occorrenza?');
    return '$_temp0';
  }

  @override
  String replaceConfirmBody(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Su $pages pagine di una nuova copia. L\'originale resta invariato.',
      one: 'Su 1 pagina di una nuova copia. L\'originale resta invariato.',
    );
    return '$_temp0';
  }

  @override
  String get replaceConfirmAction => 'Sostituisci';

  @override
  String replaceActionAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Sostituisci tutto ($count occorrenze)', one: 'Sostituisci 1 occorrenza', zero: 'Niente da sostituire');
    return '$_temp0';
  }

  @override
  String get replaceActionCurrent => 'Sostituisci questo risultato';

  @override
  String replaceActionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Sostituisci $count occorrenze', one: 'Sostituisci 1 occorrenza', zero: 'Nessun risultato in queste pagine');
    return '$_temp0';
  }

  @override
  String get insertNew => 'Nuove';

  @override
  String insertResult(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine inserite • $total pagine in totale', one: '1 pagina inserita • $total pagine in totale');
    return '$_temp0';
  }

  @override
  String get insertResultScan => 'Le pagine che scansioni vengono inserite qui.';

  @override
  String insertActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Inserisci $count pagine', one: 'Inserisci 1 pagina', zero: 'Inserisci pagine');
    return '$_temp0';
  }

  @override
  String get insertImages => 'Foto';

  @override
  String get insertChooseImages => 'Scegli foto';

  @override
  String insertImagesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count foto selezionate', one: '1 foto selezionata');
    return '$_temp0';
  }

  @override
  String get insertImagesSub => 'Ogni foto diventa una pagina A4 (JPG, PNG, WEBP; la trasparenza va su bianco).';

  @override
  String get insertPlain => 'Bianca';

  @override
  String get insertLined => 'A righe';

  @override
  String get insertGrid => 'A quadretti';

  @override
  String get insertBefore => 'Prima della pagina…';

  @override
  String get insertAfter => 'Dopo la pagina…';

  @override
  String get insertAtEnd => 'Alla fine';

  @override
  String get insertOrder => 'Ordine risultante';

  @override
  String blankFoundShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count probabili pagine bianche', one: '1 probabile pagina bianca', zero: 'Nessuna pagina bianca');
    return '$_temp0';
  }

  @override
  String get blankMarkedRemove => 'Rimuovi';

  @override
  String get blankKeep => 'Mantieni';

  @override
  String blankInk(String percent) {
    return 'Inchiostro $percent%';
  }

  @override
  String get blankSensitivity => 'Sensibilità di rilevamento';

  @override
  String get blankStrict => 'Rigorosa';

  @override
  String get blankStrictSub => 'Solo pagine senza inchiostro né testo.';

  @override
  String get blankSmart => 'Intelligente';

  @override
  String get blankSmartSub => 'Ignora polvere dello scanner, fori di graffette e leggere trasparenze del retro.';

  @override
  String get blankAggressive => 'Aggressiva';

  @override
  String get blankAggressiveSub => 'Segnala anche le pagine con solo un’intestazione, una riga a piè di pagina o un numero di pagina.';

  @override
  String get blankCandidates => 'Pagine rilevate';

  @override
  String get blankKeepAll => 'Mantieni tutte';

  @override
  String get blankRemoveAll => 'Rimuovi tutte';

  @override
  String get blankReviewHint => 'Non viene eliminato nulla finché non applichi. Tocca una pagina per mantenerla o rimuoverla.';

  @override
  String get blankImpact => 'Risultato';

  @override
  String blankImpactBody(int removed, int total, int left) {
    return '$removed pagine rimosse su $total • ne restano $left';
  }

  @override
  String get blankSaveRemoved => 'Salva anche le pagine rimosse';

  @override
  String get blankSaveRemovedSub => 'In un PDF separato, per il tuo archivio.';

  @override
  String get recolorPreview => 'Anteprima';

  @override
  String get recolorCompare => 'Confronta con l\'originale';

  @override
  String get recolorMode => 'Modalità di conversione';

  @override
  String get recolorGraySub => 'Sfumature di grigio morbide per foto, grafici e illustrazioni.';

  @override
  String get recolorBwSub => 'Inchiostro nero netto su carta bianca. Adattivo, così testi tenui e firme restano.';

  @override
  String get recolorAuto => 'Documento automatico';

  @override
  String get recolorAutoSub => 'Sbianca la carta e scurisce l\'inchiostro mantenendo i grigi. Ideale per scansioni e foto di pagine.';

  @override
  String get recolorFineTune => 'Regolazioni fini';

  @override
  String get recolorReset => 'Ripristina';

  @override
  String get recolorContrast => 'Contrasto';

  @override
  String get recolorBrightness => 'Luminosità';

  @override
  String get recolorThreshold => 'Soglia bianco e nero';

  @override
  String get recolorLighter => 'Più chiaro';

  @override
  String get recolorDarker => 'Più scuro (mantiene i segni tenui)';

  @override
  String get recolorBalanced => 'Bilanciato';

  @override
  String get recolorNoteTitle => 'Ricercabile e pronto per la stampa';

  @override
  String get resizeOriginal => 'Dimensione originale';

  @override
  String get resizeFrom => 'Da';

  @override
  String get resizeTo => 'A';

  @override
  String get resizeCustom => 'Personalizzata';

  @override
  String get resizeWidth => 'Larghezza';

  @override
  String get resizeHeight => 'Altezza';

  @override
  String get resizeCustomRange => 'Tra 20 e 2000 mm';

  @override
  String get resizeAsPage => 'Come ogni pagina';

  @override
  String get resizeScaling => 'Adattamento del contenuto';

  @override
  String get resizeFit => 'Adatta';

  @override
  String get resizeFitSub => 'Mantiene le proporzioni; margini bianchi bilanciano il resto.';

  @override
  String get resizeFill => 'Allunga per riempire';

  @override
  String get resizeFillSub => 'Riempie il foglio da bordo a bordo; il contenuto può apparire deformato.';

  @override
  String get resizeCenter => 'Mantieni 100% e centra';

  @override
  String get resizeCenterSub => 'Nessun ridimensionamento: si aggiunge spazio o i bordi vengono tagliati.';

  @override
  String get splitMethod => 'Metodo di divisione';

  @override
  String get splitBookmarks => 'Ai segnalibri dei capitoli';

  @override
  String get splitNoChapters => 'Nessun capitolo in cui dividere';

  @override
  String get splitNoChaptersBody => 'Questo PDF ha meno di due segnalibri di primo livello. Aggiungili in Sommario, oppure dividi per intervalli di pagine.';

  @override
  String get splitNamePrefix => 'Nome dei file';

  @override
  String get splitPageMap => 'Mappa delle pagine';

  @override
  String splitPartShort(int n) {
    return 'Parte $n';
  }

  @override
  String cropApplyN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Ritaglia $count pagine', one: 'Ritaglia 1 pagina', zero: 'Scegli le pagine da ritagliare');
    return '$_temp0';
  }

  @override
  String cropConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Ritagliare $count pagine?', one: 'Ritagliare 1 pagina?');
    return '$_temp0';
  }

  @override
  String get cropNoContent => 'Nessun contenuto trovato in questa pagina.';

  @override
  String get cropAspect => 'Proporzioni';

  @override
  String get cropFreeform => 'Libero';

  @override
  String get cropSquare => 'Quadrato 1:1';

  @override
  String get cropSnap => 'Adatta al contenuto';

  @override
  String get cropMargins => 'Margini';

  @override
  String get cropLinked => 'Collegati';

  @override
  String get cropUnlinked => 'Per lato';

  @override
  String get cropTop => 'Sopra';

  @override
  String get cropBottom => 'Sotto';

  @override
  String get cropLeft => 'Sinistra';

  @override
  String get cropRight => 'Destra';

  @override
  String get cropScope => 'Applica a';

  @override
  String get cropOdd => 'Pagine dispari';

  @override
  String get cropEven => 'Pagine pari';

  @override
  String metaExifCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto contengono ancora dati EXIF',
      one: '1 foto contiene ancora dati EXIF',
      zero: 'Nessuna foto contiene dati EXIF',
    );
    return '$_temp0';
  }

  @override
  String metaActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Rimuovi $count elementi', one: 'Rimuovi 1 elemento', zero: 'Nulla selezionato');
    return '$_temp0';
  }

  @override
  String metaFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count elementi trovati', one: '1 elemento trovato', zero: 'Nulla trovato');
    return '$_temp0';
  }

  @override
  String get metaPresets => 'Preimpostazioni';

  @override
  String get metaPresetAll => 'Rimuovi tutto';

  @override
  String get metaPresetKeepTitle => 'Mantieni titolo e autore';

  @override
  String get metaCreatedNote => 'La data di creazione di un PDF non si può eliminare; se selezionata viene reimpostata al 1° gennaio 1970.';

  @override
  String get metaExif => 'Dati EXIF delle foto';

  @override
  String get metaExifNone => 'Nessuna foto incorporata contiene dati EXIF.';

  @override
  String metaExifStrip(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Rimuovi EXIF da $count foto', one: 'Rimuovi EXIF da 1 foto');
    return '$_temp0';
  }

  @override
  String get metaExifStripSub => 'Modello della fotocamera, posizione GPS e ora di scatto. Le foto vengono reincorporate senza questi dati; il file può crescere.';

  @override
  String get metaVerifyTitle => 'Controllato dopo la pulizia';

  @override
  String editPageItems(int count) {
    return 'In questa pagina ($count)';
  }

  @override
  String get editPageItemsNone => 'Non è ancora stato aggiunto nulla in questa pagina.';

  @override
  String get editPageItemsTip => 'Elementi della pagina';

  @override
  String get annFlattenOnSave => 'Appiattisci le annotazioni al salvataggio';

  @override
  String get annFlattenOnSaveSub => 'Vengono fuse nella pagina: dopo non si possono modificare né rimuovere.';

  @override
  String get editUseRedact => 'Usa Oscura';

  @override
  String get editCoverColor => 'Colore della copertura';

  @override
  String get editSwapImage => 'Sostituisci immagine';

  @override
  String get editImageAspectHint => 'Le maniglie agli angoli mantengono le proporzioni.';

  @override
  String get coverWhite => 'Bianco';

  @override
  String get coverPaper => 'Carta';

  @override
  String get coverGray => 'Grigio chiaro';

  @override
  String get coverBlack => 'Nero';

  @override
  String get linkCantOpen => 'Questo link non può essere aperto su questo telefono.';

  @override
  String linkPageLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count link in questa pagina', one: '1 link in questa pagina', zero: 'Nessun link in questa pagina');
    return '$_temp0';
  }

  @override
  String get linkVisibleFrame => 'Cornice visibile';

  @override
  String get linkNew => 'Nuovo';

  @override
  String get linkEdited => 'Modificato';

  @override
  String get linkExisting => 'Già nel PDF';

  @override
  String get linkTest => 'Prova il link';

  @override
  String get duplexOrderTitle => 'Come hai girato la pila?';

  @override
  String get duplexOrderBody => 'I retro vengono messi dopo i rispettivi fronti automaticamente. Scegli come hai girato la pila perché finiscano sui fogli giusti.';

  @override
  String get duplexSameOrder => 'Stesso ordine';

  @override
  String get duplexSameOrderSub => 'Girata come una pagina di libro: il foglio 1 è sopra, retro 2, 4, 6…';

  @override
  String get duplexReverseOrder => 'Ordine inverso';

  @override
  String get duplexReverseOrderSub => 'Girata da capo a fondo: l’ultimo foglio è sopra, retro …6, 4, 2.';

  @override
  String get duplexReviewHint => 'Fronti e retro sono intercalati. Pagine nell’ordine sbagliato?';

  @override
  String get duplexFixOrder => 'Inverti i retro';

  @override
  String get duplexFixed => 'I retro sono stati messi nell’altro ordine.';

  @override
  String get scanSpeedCareful => 'Accurato';

  @override
  String get scanSpeedBalanced => 'Bilanciato';

  @override
  String get scanSpeedFast => 'Veloce';

  @override
  String get scanIdCard => 'Carta d’identità • 2 lati';

  @override
  String get scanIdPassport => 'Pagina del passaporto';

  @override
  String get aiSearchAll => 'Cerca in tutti i PDF';

  @override
  String get aiSearchAllHint => 'Parola o frase';

  @override
  String get aiSearchAllAction => 'Cerca';

  @override
  String get aiCompareDocs => 'Confronta documenti';

  @override
  String get aiConflicts => 'Trova contraddizioni';

  @override
  String get aiCommonPoints => 'Punti in comune';

  @override
  String get aiPromptCompare => 'Confronta questi documenti: elenca le principali somiglianze e differenze, citando documento e pagina per ogni punto.';

  @override
  String get aiPromptConflicts => 'Dove si contraddicono o differiscono questi documenti? Confronta obblighi, limiti di responsabilità, importi, date e scadenze, indicando quale documento dice cosa.';

  @override
  String get aiPromptCommon => 'Cosa hanno in comune questi documenti? Elenca i punti condivisi con riferimenti a documento e pagina.';

  @override
  String get aiCorpusTitle => 'Documenti di questa chat';

  @override
  String aiCorpusMeta(int docs, int pages) {
    String _temp0 = intl.Intl.pluralLogic(docs, locale: localeName, other: '$docs PDF • $pages pagine', one: '1 PDF • $pages pagine');
    return '$_temp0';
  }

  @override
  String get aiAddPdf => 'Aggiungi un PDF';

  @override
  String get hfMarginTight => 'Stretto';

  @override
  String get hfMarginStandard => 'Standard';

  @override
  String get hfMarginSpacious => 'Ampio';

  @override
  String get hfDividerHeader => 'Linea sotto l\'intestazione';

  @override
  String get hfDividerFooter => 'Linea sopra il piè di pagina';

  @override
  String get hfDividerSub => 'Una linea sottile del colore del testo su ogni pagina con intestazione o piè di pagina';

  @override
  String get hfDateFormat => 'Formato data';

  @override
  String get pnTypeface => 'Carattere';

  @override
  String get pnMargin => 'Distanza dal bordo';

  @override
  String get p2iJpgSub => 'File più leggeri, ideale per foto e condivisione';

  @override
  String get p2iPngSub => 'Senza perdita, testo e tratti nitidi';

  @override
  String get p2iScreenSub => 'Telefoni e schermi, file più leggeri';

  @override
  String get p2iStandardSub => 'Nitido su ogni schermo, dimensioni bilanciate';

  @override
  String get p2iPrintSub => 'Qualità di stampa, file grandi';

  @override
  String get p2iGray => 'Scala di grigi';

  @override
  String get p2iGraySub => 'Immagini in bianco e nero, file più leggeri';

  @override
  String get p2iTapHint => 'Oppure tocca le pagine qui sotto';

  @override
  String get p2iDestination => 'Destinazione';

  @override
  String get p2iDestinationSub => 'Anche nella libreria PDF NOVA. Tocca per cambiare cartella';

  @override
  String get convertPageScope => 'Pagine da convertire';

  @override
  String get convertEngine => 'Motore di conversione';

  @override
  String get convertEngineLocalSub => 'Su questo telefono, nulla viene caricato. Le pagine scansionate passano dall\'OCR sul dispositivo';

  @override
  String get convertEngineLocalNone => 'Non disponibile su questo dispositivo per questo formato';

  @override
  String get convertEngineCloudSub => 'Migliore fedeltà del layout. Il file viene caricato dopo il tuo consenso';

  @override
  String get convertEngineCloudNone => 'PDF NOVA Cloud non è configurato in questa build';

  @override
  String get ocrSource => 'Origine';

  @override
  String get ocrPhotos => 'Foto';

  @override
  String get ocrPhotosSub => 'Scegli immagini JPG o PNG da leggere al suo posto';

  @override
  String ocrPhotosPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count foto selezionate. Tocca per cambiare', one: '1 foto selezionata. Tocca per cambiare');
    return '$_temp0';
  }

  @override
  String ocrPhotoN(int n) {
    return 'Foto $n';
  }

  @override
  String ocrTextStats(int words, int parts) {
    String _temp0 = intl.Intl.pluralLogic(parts, locale: localeName, other: '$parts pagine', one: '1 pagina');
    return '$words parole da $_temp0';
  }

  @override
  String get ocrSearchHint => 'Cerca nel testo riconosciuto';

  @override
  String ocrMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count risultati', one: '1 risultato', zero: 'Nessun risultato');
    return '$_temp0';
  }

  @override
  String get aiTasksWithDeadline => 'Con scadenza';

  @override
  String get aiTasksWithAmount => 'Con importo';

  @override
  String get aiTasksUnassigned => 'Senza responsabile';

  @override
  String get aiTasksExportCsv => 'Esporta CSV';

  @override
  String aiTasksExportCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count date al calendario (.ics)',
      one: 'Aggiungi 1 data al calendario (.ics)',
      zero: 'Calendario (.ics): nessuna data',
    );
    return '$_temp0';
  }

  @override
  String get aiTasksFileName => 'Attività';

  @override
  String get aiTaskTask => 'Attività';

  @override
  String get aiSourcePages => 'Pagine di origine';

  @override
  String get aiSaveAsPdf => 'Salva come PDF';

  @override
  String get aiSummaryFileName => 'Riepilogo';

  @override
  String studyAllDocs(int count) {
    return '$count documenti';
  }

  @override
  String get studyAddPdf => 'Aggiungi PDF';

  @override
  String get studyAskAcross => 'Chiedi a questi';

  @override
  String get studyAskDoc => 'Chiedi a questo PDF';

  @override
  String get aiStudyThese => 'Studio e quiz';

  @override
  String get readingPrefs => 'Preferenze di lettura';

  @override
  String get readingPaper => 'Tavolozza carta';

  @override
  String get readingDay => 'Giorno';

  @override
  String get readingSepia => 'Seppia';

  @override
  String get readingDusk => 'Crepuscolo';

  @override
  String get readingOled => 'OLED';

  @override
  String get readingReflow => 'Testo riadattato';

  @override
  String get readingReflowSub => 'Mostra il testo della pagina adattato al tuo schermo. Il PDF non viene modificato';

  @override
  String get readingTextSize => 'Dimensione testo';

  @override
  String get readingLineSpacing => 'Interlinea';

  @override
  String get readingNoText => 'Nessun testo in questa pagina (potrebbe essere una scansione). Disattiva il riadattamento per vedere la pagina originale.';

  @override
  String get translateScopePages => 'Pagine';

  @override
  String get translateOutputText => 'Questo è testo tradotto, non una copia tradotta del PDF.';

  @override
  String get editFont => 'Carattere';

  @override
  String get editStyle => 'Stile';

  @override
  String get editChangeText => 'Modifica testo';

  @override
  String get toolCreatePdf => 'Crea PDF';

  @override
  String get toolCreatePdfSub => 'PDF professionali da modelli pronti';

  @override
  String get settingsBackground => 'Sfondo';

  @override
  String get settingsBackgroundSub => 'Solo schermate dell’app, non i documenti';

  @override
  String get bgStandard => 'Predefinito';

  @override
  String get bgLavender => 'Lavanda';

  @override
  String get bgMist => 'Blu nebbia';

  @override
  String get bgPearl => 'Perla';

  @override
  String get bgLinen => 'Lino';

  @override
  String get bgBlush => 'Rosa cipria';

  @override
  String get bgGradient => 'Crepuscolo';

  @override
  String get tplTitle => 'Modelli di documento';

  @override
  String get tplAllTemplates => 'Tutti i modelli';

  @override
  String get tplSubtitle => 'Layout pronti per la stampa da compilare ed esportare in PDF.';

  @override
  String get tplSearchHint => 'Cerca CV, fatture, lettere…';

  @override
  String get tplFreeFilter => 'Gratis';

  @override
  String get tplFree => 'GRATIS';

  @override
  String get tplNoResults => 'Nessun modello trovato';

  @override
  String get tplNoResultsBody => 'Prova un’altra parola o sfoglia tutte le categorie.';

  @override
  String get tplResetFilters => 'Reimposta filtri';

  @override
  String get tplBlank => 'Documento vuoto';

  @override
  String get tplBlankSub => 'Parti da un testo vuoto invece che da un modello';

  @override
  String get tplProTitle => 'Modello Pro';

  @override
  String get tplProBody => 'Questo design fa parte di PDF NOVA Pro. In ogni categoria restano disponibili modelli gratuiti.';

  @override
  String get tplUpgrade => 'Passa a Pro';

  @override
  String get tplFormatA4 => 'A4 · PDF vettoriale';

  @override
  String tplEditableFields(int count) {
    return '$count campi modificabili';
  }

  @override
  String get tplSampleNote => 'L’anteprima mostra contenuti di esempio. Li sostituisci campo per campo nel passaggio successivo.';

  @override
  String get tplUse => 'Usa modello';

  @override
  String get tplProIncluded => 'Incluso in PDF NOVA Pro';

  @override
  String get tplExport => 'Esporta PDF';

  @override
  String get tplHidePreview => 'Nascondi anteprima';

  @override
  String get tplShowPreview => 'Mostra anteprima';

  @override
  String get tplHintList => 'Una voce per riga';

  @override
  String get tplHintRows => 'Una riga ciascuna: Descrizione | Q.tà | Prezzo';

  @override
  String get tplHintFigures => 'Una riga ciascuna: Etichetta | Valore';

  @override
  String get tplHintEntries => 'Riga vuota tra le voci; la prima riga di ognuna è il suo titolo';

  @override
  String get tplCatCv => 'CV / Curriculum';

  @override
  String get tplCatBusiness => 'Business';

  @override
  String get tplCatInvoice => 'Fattura';

  @override
  String get tplCatLetter => 'Lettera';

  @override
  String get tplCatPlanner => 'Planner';

  @override
  String get tplCatReport => 'Report';

  @override
  String get tplCatForms => 'Moduli';

  @override
  String get tplCatEducation => 'Istruzione';

  @override
  String get tplCatPersonal => 'Personale';

  @override
  String get tplCatChecklist => 'Checklist';

  @override
  String get tplInvoiceWord => 'FATTURA';

  @override
  String get tplDescription => 'Descrizione';

  @override
  String get tplQty => 'Q.tà';

  @override
  String get tplPrice => 'Prezzo';

  @override
  String get tplAmount => 'Importo';

  @override
  String get tplSubtotal => 'Subtotale';

  @override
  String get tplTax => 'IVA';

  @override
  String get tplTotal => 'Totale dovuto';

  @override
  String get tplPreparedFor => 'Preparato per';

  @override
  String get filesCloudDrives => 'Archivi cloud';

  @override
  String get cloudManage => 'Gestisci';

  @override
  String get cloudTitle => 'Archivi cloud';

  @override
  String get cloudSubGoogle => 'File personali e Workspace';

  @override
  String get cloudSubDropbox => 'Cartelle e link condivisi';

  @override
  String get cloudSubOneDrive => 'Personale e Microsoft 365';

  @override
  String get cloudSubSharePoint => 'Raccolte del team';

  @override
  String get cloudProTitle => 'Il cloud è Pro';

  @override
  String get cloudProBody => 'Apri e salva PDF in Google Drive, Dropbox, OneDrive e SharePoint con PDF NOVA Pro. La libreria locale resta gratuita.';

  @override
  String get cloudNotConfigured => 'Configurazione richiesta';

  @override
  String cloudNotConfiguredBody(String drive) {
    return 'Questa versione di PDF NOVA non ha l’accesso a $drive configurato, quindi non può connettersi. Non è stato inviato nulla; i tuoi file restano su questo dispositivo.';
  }

  @override
  String cloudConnected(String drive, String account) {
    return '$drive collegato: $account';
  }

  @override
  String get cloudConnect => 'Collega';

  @override
  String get cloudHeroTitle => 'Apri e salva ovunque';

  @override
  String get cloudHeroBody => 'Sfoglia i tuoi archivi cloud, apri i PDF e salva i risultati senza scaricare a mano.';

  @override
  String get cloudProviders => 'Servizi cloud';

  @override
  String get cloudLocalFirst => 'Prima il locale';

  @override
  String get cloudLocalFirstBody => 'La tua libreria resta su questo dispositivo. Il cloud si usa solo per i file che scegli.';

  @override
  String get tplFieldName => 'Nome completo';

  @override
  String get tplFieldJobTitle => 'Ruolo';

  @override
  String get tplFieldEmail => 'E-mail';

  @override
  String get tplFieldPhone => 'Telefono';

  @override
  String get tplFieldLocation => 'Località';

  @override
  String get tplFieldSummary => 'Sintesi';

  @override
  String get tplFieldExperience => 'Esperienza';

  @override
  String get tplFieldEducation => 'Formazione';

  @override
  String get tplFieldSkills => 'Competenze';

  @override
  String get tplFieldLanguages => 'Lingue';

  @override
  String get tplFieldTitle => 'Titolo';

  @override
  String get tplFieldCompany => 'Azienda';

  @override
  String get tplFieldClient => 'Cliente';

  @override
  String get tplFieldDate => 'Data';

  @override
  String get tplFieldOverview => 'Panoramica';

  @override
  String get tplFieldScope => 'Ambito';

  @override
  String get tplFieldPricing => 'Prezzi';

  @override
  String get tplFieldCurrency => 'Simbolo valuta';

  @override
  String get tplFieldTerms => 'Condizioni';

  @override
  String get tplFieldContact => 'Contatto';

  @override
  String get tplFieldFrom => 'Da';

  @override
  String get tplFieldBillTo => 'Fatturare a';

  @override
  String get tplFieldInvoiceNo => 'N. fattura';

  @override
  String get tplFieldDueDate => 'Scadenza';

  @override
  String get tplFieldItems => 'Voci';

  @override
  String get tplFieldTaxRate => 'Aliquota IVA (%)';

  @override
  String get tplFieldNotes => 'Note';

  @override
  String get tplFieldTo => 'A';

  @override
  String get tplFieldSubject => 'Oggetto';

  @override
  String get tplFieldBody => 'Lettera';

  @override
  String get tplFieldClosing => 'Chiusura';

  @override
  String get tplFieldSignature => 'Firma';

  @override
  String get tplFieldPeriod => 'Periodo';

  @override
  String get tplFieldGoals => 'Obiettivi';

  @override
  String get tplFieldTasks => 'Attività';

  @override
  String get tplFieldSubtitle => 'Sottotitolo';

  @override
  String get tplFieldAuthor => 'Autore';

  @override
  String get tplFieldFigures => 'Dati chiave';

  @override
  String get tplFieldConclusion => 'Conclusione';

  @override
  String get tplFieldOrganization => 'Organizzazione';

  @override
  String get tplFieldIntro => 'Istruzioni';

  @override
  String get tplFieldFormFields => 'Campi del modulo';

  @override
  String get tplFieldConsent => 'Consenso';

  @override
  String get tplFieldCourse => 'Materia';

  @override
  String get tplFieldGrade => 'Classe';

  @override
  String get tplFieldTeacher => 'Docente';

  @override
  String get tplFieldObjectives => 'Obiettivi didattici';

  @override
  String get tplFieldQuestions => 'Domande';

  @override
  String get tplFieldHighlights => 'Momenti salienti';

  @override
  String get tplFieldOwner => 'Responsabile';

  @override
  String get tplFieldChecklist => 'Voci della checklist';

  @override
  String get tplFieldProfile => 'Profilo';

  @override
  String get settingsSecCloud => 'Archiviazione cloud e sincronizzazione';

  @override
  String get settingsCloudDrives => 'Archivi cloud collegati';

  @override
  String settingsDrivesConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count collegati', one: '1 collegato', zero: 'Nessuno collegato');
    return '$_temp0';
  }

  @override
  String settingsLibraryUsage(String size, String free) {
    return 'Libreria $size · $free liberi su questo dispositivo';
  }

  @override
  String get settingsSecSecurity => 'Sicurezza e privacy';

  @override
  String get settingsLocalFirstBadge => 'Prima il locale';

  @override
  String get settingsOnDeviceOcr => 'OCR sul dispositivo';

  @override
  String get settingsPageFormat => 'Formato pagina predefinito';

  @override
  String get settingsPageFormatSub => 'Dimensione dei nuovi PDF';

  @override
  String get settingsPageA4 => 'ISO A4 (210×297 mm)';

  @override
  String get settingsPageLetter => 'US Letter (8,5×11 in)';

  @override
  String get settingsCompressionSub => 'Livello iniziale dello strumento Comprimi';

  @override
  String get settingsSecSupport => 'Supporto';

  @override
  String get settingsHelpSub => 'Guide e domande frequenti';

  @override
  String get settingsQaBuild => 'Build QA · Pro sbloccato';

  @override
  String get settingsStatLocal => 'Locale';

  @override
  String get settingsStatCloudMode => 'Cloud';

  @override
  String get settingsStatProcessing => 'Elaborazione';

  @override
  String get toolsAllTools => 'Tutti gli strumenti';

  @override
  String get toolsNoResultsBody => 'Nessuno strumento corrisponde. Prova “comprimi”, “unisci” o “scansiona”.';

  @override
  String get toolsViewAll => 'Vedi tutti gli strumenti';

  @override
  String get toolsSuggestTitle => 'Non trovi uno strumento?';

  @override
  String get toolsSuggestBody => 'Dicci quale strumento o flusso ti serve.';

  @override
  String get toolsSuggest => 'Suggerisci';

  @override
  String get findRegexInvalid => 'Espressione regolare non valida';

  @override
  String get findSearchParams => 'Parametri di ricerca';

  @override
  String get findRegex => 'Espressione regolare';

  @override
  String get findIncludeComments => 'Includi commenti';

  @override
  String get findCurrentOriginal => 'Attuale: originale';

  @override
  String get findCurrentReplaced => 'Attuale: sostituito';

  @override
  String get replaceBatch => 'Elaborazione in blocco';

  @override
  String get replaceRecommended => 'Consigliato';

  @override
  String get findBackupTitle => 'Salva come nuova copia';

  @override
  String findCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count occorrenze nei commenti', one: '1 occorrenza nei commenti');
    return '$_temp0';
  }

  @override
  String get findReviewEach => 'Rivedi una per una';

  @override
  String get findIndexed => 'Indicizzato';

  @override
  String get woStudio => 'Studio di copertura';

  @override
  String get woApply => 'Applica e salva';

  @override
  String get woLayerOnly => 'Solo livello visivo';

  @override
  String get woLayerBody => 'Le maschere coprono il contenuto a schermo e in stampa, ma testo e dati sottostanti non vengono rimossi.';

  @override
  String get woSwitchRedact => 'Passa all’oscuramento sicuro';

  @override
  String get woVector => 'Vettoriale';

  @override
  String get woScan => 'Scansione';

  @override
  String get woShowMasks => 'Mostra maschere';

  @override
  String get woHideMasks => 'Nascondi per confrontare';

  @override
  String get woMaskingStyle => 'Stile maschera';

  @override
  String get woDragToDraw => 'Trascina sulla pagina per disegnare';

  @override
  String get woBox => 'Rettangolo';

  @override
  String get woStrip => 'Striscia di testo';

  @override
  String get woFreeform => 'Gomma libera';

  @override
  String get woSurface => 'Colore della maschera';

  @override
  String get woSampled => 'Campionato';

  @override
  String get woEyedropper => 'Preleva il colore della pagina';

  @override
  String get woGrain => 'Imita grana carta / scansione';

  @override
  String get woGrainSub => 'Aggiunge un rumore fine per fondere la maschera nelle scansioni';

  @override
  String get woFeather => 'Morbidezza dei bordi';

  @override
  String woActive(int count) {
    return 'Maschere nella pagina ($count)';
  }

  @override
  String get woNewMask => 'Nuova maschera';

  @override
  String get woSelected => 'Selezionata';

  @override
  String get woShowMask => 'Mostra maschera';

  @override
  String get woHideMask => 'Nascondi (non applicata)';

  @override
  String get woNoMasks => 'Nessuna maschera su questa pagina. Trascina sulla pagina o aggiungi una maschera.';

  @override
  String get woZoomIn => 'Ingrandisci';

  @override
  String get woZoomOut => 'Riduci';

  @override
  String get woZoomFit => 'Adatta pagina';

  @override
  String get annAddNote => 'Aggiungi una nota a questa evidenziazione';

  @override
  String get annCallout => 'Fumetto';

  @override
  String get annColAmber => 'Ambra';

  @override
  String get annColCoral => 'Rosa corallo';

  @override
  String get annColGreen => 'Verde';

  @override
  String get annColIndigo => 'Indaco';

  @override
  String get annColInk => 'Nero inchiostro';

  @override
  String get annColLavender => 'Lavanda';

  @override
  String get annColMint => 'Verde menta';

  @override
  String get annColRed => 'Rosso';

  @override
  String get annColSky => 'Azzurro';

  @override
  String get annColYellow => 'Giallo fluo';

  @override
  String get annCustomColor => 'Colore personalizzato';

  @override
  String get annErase => 'Cancella';

  @override
  String get annEraseHint => 'Tocca o trascina su un’annotazione per rimuoverla. Annulla la ripristina.';

  @override
  String get annFilterAll => 'Tutte';

  @override
  String get annFilterMarks => 'Segni';

  @override
  String get annFilterNotes => 'Note';

  @override
  String get annFlattenSave => 'Unisci e salva';

  @override
  String get annMultiply => 'Modalità moltiplica';

  @override
  String get annMultiplySub => 'I tratti dell’evidenziatore lasciano vedere bene il testo sotto';

  @override
  String get annPalm => 'Rifiuto del palmo';

  @override
  String get annPalmSub => 'Appena una penna tocca la pagina, disegna solo la penna; le dita scorrono e zoomano';

  @override
  String get annSave => 'Salva annotazioni';

  @override
  String get annShapes => 'Forme';

  @override
  String get annStraighten => 'Raddrizza forme';

  @override
  String get annStraightenSub => 'Trasforma rettangoli, cerchi e linee a mano libera in forme pulite';

  @override
  String get annStrokeWidth => 'Spessore del tratto';

  @override
  String get annWidthBold => 'Linea spessa';

  @override
  String get annWidthFine => 'Linea sottile';

  @override
  String get annWidthHair => 'Finissima';

  @override
  String get annWidthStd => 'Linea standard';

  @override
  String annColorOf(String tool) {
    return 'Colore $tool';
  }

  @override
  String annOnPage(int count, int page) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count annotazioni a pagina $page', one: '1 annotazione a pagina $page');
    return '$_temp0';
  }

  @override
  String get imgCrop => 'Ritaglia';

  @override
  String imgZoom(int percent) {
    return 'Zoom: $percent%';
  }

  @override
  String get imgResetView => 'Reimposta vista';

  @override
  String get imgStudio => 'Studio immagini';

  @override
  String get imgEmbed => 'Unisci e incorpora immagine';

  @override
  String get imgDiscard => 'Scarta';

  @override
  String get imgDiscardTitle => 'Scartare le immagini?';

  @override
  String get imgDiscardBody => 'Le immagini inserite verranno rimosse. Il PDF non cambia.';

  @override
  String imgActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count immagini attive', one: '1 immagine attiva', zero: 'Nessuna immagine in questa pagina');
    return '$_temp0';
  }

  @override
  String get imgSnapOn => 'Aggancio attivo';

  @override
  String get imgSnapOff => 'Aggancio disattivato';

  @override
  String get imgTapToEdit => 'Tocca un’immagine sulla pagina per modificarla.';

  @override
  String get imgSwap => 'Cambia';

  @override
  String get imgCorners => 'Arrotondamento angoli';

  @override
  String get imgCircle => 'Cerchio';

  @override
  String get imgSquare => 'Squadrato';

  @override
  String imgRounded(int points) {
    return 'Arrotondato $points pt';
  }

  @override
  String get imgBorder => 'Bordo e contorno';

  @override
  String get imgBorderNone => 'Nessun bordo';

  @override
  String get imgBlend => 'Metodo di fusione';

  @override
  String get imgBlendNormal => 'Normale';

  @override
  String get imgBlendMultiply => 'Moltiplica';

  @override
  String get imgBlendDarken => 'Scurisci';

  @override
  String get imgBlendScreen => 'Scolora';

  @override
  String get imgBlendOverlay => 'Sovrapponi';

  @override
  String get imgArrange => 'Disposizione e allineamento';

  @override
  String get imgToFront => 'Porta in primo piano';

  @override
  String get imgToBack => 'Porta in fondo';

  @override
  String get imgAlignTop => 'Allinea in alto';

  @override
  String get imgAlignMiddle => 'Allinea al centro';

  @override
  String get imgAlignBottom => 'Allinea in basso';

  @override
  String get imgCropReset => 'Immagine intera';

  @override
  String get linkActive => 'Attivo';

  @override
  String get linkAppearance => 'Aspetto nell’esportazione';

  @override
  String get linkCanvas => 'Aree cliccabili e posizione';

  @override
  String get linkConfig => 'Configurazione del link';

  @override
  String get linkConfigSub => 'Proprietà di destinazione dell’area';

  @override
  String get linkDeselect => 'Deseleziona';

  @override
  String get linkDestType => 'Tipo di destinazione';

  @override
  String get linkDiscardBody => 'I nuovi link vengono rimossi e quelli modificati tornano com’erano.';

  @override
  String get linkDiscardTitle => 'Scartare le modifiche ai link?';

  @override
  String get linkDrawNew => 'Disegna una nuova area';

  @override
  String get linkExternal => 'Apri nel browser esterno';

  @override
  String get linkExternalSub => 'Prova i link web nell’app del browser';

  @override
  String get linkHttps => 'HTTPS';

  @override
  String get linkInteractive => 'Modalità interattiva';

  @override
  String get linkInternalPage => 'Pagina interna';

  @override
  String get linkInvalid => 'Controlla l’indirizzo';

  @override
  String get linkLookBox => 'Cornice discreta';

  @override
  String get linkLookInvisible => 'Area invisibile';

  @override
  String get linkLookLine => 'Linea discreta';

  @override
  String get linkMoveDown => 'Sposta giù';

  @override
  String get linkMoveUp => 'Sposta su';

  @override
  String get linkPageSub => 'Salto di pagina';

  @override
  String get linkPresentation => 'Presentazione dell’area';

  @override
  String get linkPulse => 'Effetto pressione';

  @override
  String get linkPulseSub => 'I lettori PDF mostrano il link premuto al tocco';

  @override
  String get linkReorder => 'Riordina';

  @override
  String get linkSelectHint => 'Seleziona un link o disegna un’area sulla pagina per sceglierne la destinazione.';

  @override
  String get linkTapToResize => 'Tocca una cornice per spostarla o ridimensionarla';

  @override
  String get linkTargetEmail => 'Indirizzo email';

  @override
  String get linkTargetPage => 'Pagina di destinazione';

  @override
  String get linkTargetPhone => 'Numero di telefono';

  @override
  String get linkTargetUrl => 'URL di destinazione';

  @override
  String get linkValid => 'Indirizzo valido';

  @override
  String get linkWebSub => 'Sito esterno';

  @override
  String linkActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count link', one: '1 link', zero: 'Nessun link');
    return '$_temp0';
  }

  @override
  String linkJumpTo(int page) {
    return 'Vai a pagina $page';
  }

  @override
  String linkPageList(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Link di pagina $page ($count)', zero: 'Link di pagina $page');
    return '$_temp0';
  }

  @override
  String linksSaveEmbed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Salva $count modifiche', one: 'Salva 1 modifica', zero: 'Salva e incorpora i link');
    return '$_temp0';
  }

  @override
  String get batchAssembly => 'Archiviazione e assemblaggio';

  @override
  String get batchAssemblyCompact => 'Archivio ad alta compressione';

  @override
  String get batchAssemblyCompactBadge => 'Web / email';

  @override
  String get batchAssemblyCompactSub => 'PDF ricercabile più leggero da condividere';

  @override
  String get batchAssemblyImages => 'Salva come immagini';

  @override
  String get batchAssemblyImagesSub => 'Un’immagine elaborata per pagina, senza PDF';

  @override
  String get batchAssemblyPdf => 'Assemblaggio PDF immediato';

  @override
  String get batchAssemblyPdfBadge => 'Ricercabile';

  @override
  String get batchAssemblyPdfSub => 'La tua qualità di scansione, livello di testo OCR';

  @override
  String get batchBlank => 'Scarta i fogli bianchi';

  @override
  String get batchBlankSub => 'Le pagine separatrici vuote vengono escluse';

  @override
  String get batchBurstOff => 'Raffica automatica disattivata';

  @override
  String get batchBurstOn => 'Raffica automatica';

  @override
  String get batchEmpty => 'Le pagine acquisite appaiono qui.';

  @override
  String get batchFeeder => 'Striscia delle pagine';

  @override
  String get batchHandsFreeOff => 'Mani libere disattivato';

  @override
  String get batchHandsFreeOn => 'Raffica a mani libere attiva';

  @override
  String get batchHaptic => 'Vibrazione a ogni pagina';

  @override
  String get batchHapticSub => 'Una breve vibrazione a ogni scatto';

  @override
  String get batchHeader => 'Alimentazione rapida e acquisizione in blocco';

  @override
  String get batchPause => 'Pausa';

  @override
  String get batchResume => 'Riprendi';

  @override
  String get batchSensitivity => 'Quanto a lungo la pagina deve restare ferma';

  @override
  String get batchSound => 'Segnale acustico';

  @override
  String get batchSoundSub => 'Un clic per ogni pagina';

  @override
  String get batchTelemetry => 'Ritmo in diretta';

  @override
  String get batchTrigger => 'Scatto alla stabilità';

  @override
  String get duplexAutoCollate => 'Fascicolazione automatica';

  @override
  String get duplexAutoShutter => 'Scatto automatico alla stabilità';

  @override
  String get duplexAutoShutterSub => 'Scatta quando i bordi della pagina sono stabili';

  @override
  String get duplexBackToFronts => 'Torna ai fronti';

  @override
  String get duplexBacksCaps => 'Retri (pari)';

  @override
  String get duplexEngine => 'Elaborazione automatica';

  @override
  String get duplexFeedOrder => 'Ordine della pila dei retri';

  @override
  String get duplexFeedOrderSub => 'Come è stata girata la pila decide l’ordine dei retri.';

  @override
  String get duplexFronts => 'Fronti (dispari)';

  @override
  String get duplexOrientationTip => 'Tieni la carta nello stesso verso e gira l’intera pila una volta.';

  @override
  String get duplexOutput => 'Risultato';

  @override
  String get duplexPhase1 => 'Fase 1: fronti';

  @override
  String get duplexPhase1Done => 'Fase 1: fronti completati';

  @override
  String get duplexPhase2 => 'Fase 2: retri';

  @override
  String get duplexPipeline => 'Interfogliatura in diretta';

  @override
  String get duplexReorderInReview => 'Riordina';

  @override
  String get duplexRotateBacks => 'Ruota i retri capovolti';

  @override
  String get duplexRotateBacksSub => 'Ruota i retri di 180° (pila girata dall’alto in basso)';

  @override
  String get duplexSkipBlank => 'Salta le pagine bianche';

  @override
  String get duplexSkipBlankSub => 'Elimina i retri vuoti dei fogli stampati su un lato';

  @override
  String get duplexStrip => 'Ordine delle pagine';

  @override
  String get scanAuto => 'AUTO';

  @override
  String get scanAutoEdge => 'Bordi automatici attivi';

  @override
  String get scanAutoOff => 'Scatto automatico disattivato';

  @override
  String get scanAutoOn => 'Scatto automatico attivo';

  @override
  String get scanBookOnly => 'Solo libro';

  @override
  String get scanDeskew => 'Raddrizzamento e prospettiva';

  @override
  String get scanDeskewSub => 'Raddrizza gli scatti inclinati dai 4 angoli';

  @override
  String get scanEdgeActive => 'Rilevamento bordi attivo';

  @override
  String get scanLocalOnly => 'Elaborato su questo dispositivo';

  @override
  String get scanOnDevice => 'Sul dispositivo';

  @override
  String get scanOutputLayout => 'Layout della pagina';

  @override
  String get scanOutputProcessing => 'Risultato ed elaborazione';

  @override
  String get scanPrintReady => 'Pronto per la stampa';

  @override
  String get scanReady => 'Pronto';

  @override
  String get scanRetakeFront => 'Rifai il fronte';

  @override
  String get scanScanned => 'Acquisito';

  @override
  String get scanScanning => 'Acquisizione…';

  @override
  String get scanSeparatePages => '2 pagine separate';

  @override
  String get scanSeparatePagesSub => 'Un lato per pagina';

  @override
  String get scanSide1 => 'Lato 1 • Fronte';

  @override
  String get scanSide2 => 'Lato 2 • Retro';

  @override
  String get scanSingleSheet => 'Foglio unico';

  @override
  String get scanSingleSheetSub => 'Fronte e retro a grandezza reale';

  @override
  String get scanSpine => 'Appiattisci dorso e curvatura';

  @override
  String get scanSpineSub => 'Raddrizza le righe curve vicino alla rilegatura';

  @override
  String get scanStabilized => 'Scatto stabilizzato';

  @override
  String get scanStudio => 'Studio di scansione';

  @override
  String get scanTabBook => 'Libro aperto';

  @override
  String get scanTabIdCard => 'Carta d’identità (2 lati)';

  @override
  String get scanTabPassport => 'Passaporto';

  @override
  String get scanTipBook => 'Tieni il libro piatto con la punta delle dita sui bordi; le due pagine vengono divise alla rilegatura.';

  @override
  String get scanTipId => 'Tieni il telefono a 20–30 cm su una superficie scura e inclinalo un po’ per evitare riflessi.';

  @override
  String get scanTipReceipt => 'Stendi gli scontrini lunghi e riempi l’inquadratura; la carta termica sbiadita si legge meglio senza flash.';

  @override
  String get scanTipTitle => 'Vuoi un testo nitido?';

  @override
  String get scanTwoPagesSub => 'Ogni foto di un libro aperto diventa due pagine';

  @override
  String get scanWaiting => 'In attesa';

  @override
  String batchAcquired(int page) {
    return 'Pagina $page acquisita';
  }

  @override
  String batchCached(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine acquisite', one: '1 pagina acquisita', zero: 'Nessuna pagina');
    return '$_temp0';
  }

  @override
  String batchFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Elabora $count pagine', one: 'Elabora 1 pagina', zero: 'Termina ed elabora');
    return '$_temp0';
  }

  @override
  String batchItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count elementi', one: '1 elemento');
    return '$_temp0';
  }

  @override
  String batchRate(String seconds, int ppm) {
    return '$seconds s / foglio • $ppm ppm';
  }

  @override
  String duplexBacksSub(String list) {
    return 'Retri: pagine $list';
  }

  @override
  String duplexCollate(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Fascicola $count pagine', one: 'Fascicola 1 pagina', zero: 'Fascicola PDF');
    return '$_temp0';
  }

  @override
  String duplexCollated(int percent) {
    return '$percent% fascicolato';
  }

  @override
  String duplexFrontsSub(String list) {
    return 'Fronti: pagine $list';
  }

  @override
  String duplexOf(int done, int total) {
    return '$done di $total';
  }

  @override
  String duplexRetakeN(int page) {
    return 'Rifai $page';
  }

  @override
  String duplexScannedCount(int count) {
    return '$count acquisite';
  }

  @override
  String duplexSheets(int sheets, int pages) {
    return 'Fogli: $sheets • Pagine: $pages';
  }

  @override
  String duplexStitched(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine unite', one: '1 pagina unita');
    return '$_temp0';
  }

  @override
  String scanConfidence(int percent) {
    return 'Bordi $percent%';
  }

  @override
  String scanPagesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine acquisite', one: '1 pagina acquisita', zero: 'Nessuna pagina');
    return '$_temp0';
  }

  @override
  String scanReviewCombine(int done) {
    return 'Rivedi e combina ($done/2)';
  }

  @override
  String get duplexStartBacks => 'Fronti fatti: acquisisci i retri';

  @override
  String get metaAudit => 'Genera registro di controllo (.json, SHA-256)';

  @override
  String get metaDiff => 'Differenze del dizionario';

  @override
  String get metaDiffHeader => 'Proprietà dopo la pulizia';

  @override
  String get metaExifPhotos => 'Foto con dati della fotocamera';

  @override
  String get metaExposureHigh => 'Esposizione alta';

  @override
  String get metaExposureLow => 'Esposizione bassa';

  @override
  String get metaFieldControls => 'Elementi rilevati e controlli';

  @override
  String get metaGroupDevice => 'Tracce del software';

  @override
  String get metaGroupExif => 'Geotag ed EXIF';

  @override
  String get metaGroupIdentity => 'Autore e descrizione';

  @override
  String get metaGroupTimes => 'Date e ore';

  @override
  String get metaHideDiff => 'Nascondi';

  @override
  String get metaLevel => 'Livello di pulizia';

  @override
  String get metaLocal => 'Pulito su questo dispositivo. Nulla viene caricato.';

  @override
  String get metaPreserve => 'L’originale resta intatto (il PDF pulito è una nuova copia)';

  @override
  String get metaPresetComplete => 'Rimozione completa';

  @override
  String get metaPresetCompleteSub => 'Cancella tutte le proprietà e l’EXIF delle foto; la data di creazione diventa 1970-01-01.';

  @override
  String get metaPresetLegal => 'Deposito in tribunale';

  @override
  String get metaPresetLegalBadge => 'Mantiene titolo';

  @override
  String get metaPresetLegalSub => 'Mantiene titolo e oggetto; rimuove autore, software, parole chiave, date ed EXIF.';

  @override
  String get metaPresetSelective => 'Selettivo';

  @override
  String get metaPresetSelectiveSub => 'Mantiene titolo e autore; rimuove tracce software, parole chiave, date ed EXIF.';

  @override
  String get metaShowDiff => 'Mostra';

  @override
  String get metaSpoof => 'Sostituisci';

  @override
  String get metaSpoofBody => 'Invece di svuotarla, la proprietà riceve questo valore neutro.';

  @override
  String get metaSpoofClear => 'Rimuovi invece';

  @override
  String get metaSpoofHint => 'es. Documento';

  @override
  String get metaSpoofHintAuthor => 'es. Anonimo';

  @override
  String get metaWipeAll => 'Cancella tutti i metadati (1 tocco)';

  @override
  String metaApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Applica $count modifiche', one: 'Applica 1 modifica', zero: 'Applica modifiche');
    return '$_temp0';
  }

  @override
  String metaExposure(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count elementi', one: '1 elemento');
    return '$level • $_temp0';
  }

  @override
  String metaPresetCount(int count) {
    return '$count preimpostazioni';
  }

  @override
  String metaSelectedOf(int selected, int total) {
    return '$selected / $total selezionati';
  }

  @override
  String metaSpoofTitle(String field) {
    return 'Sostituisci $field';
  }

  @override
  String get recolorApplyTo => 'Applica a:';

  @override
  String get recolorBleed => 'Rimozione della trasparenza';

  @override
  String get recolorBleedSub => 'Sbianca le tracce leggere del retro (scansioni fronte-retro).';

  @override
  String get recolorChangeFile => 'Scegli un altro documento';

  @override
  String get recolorColorBlind => 'Ottimizzato per daltonici';

  @override
  String get recolorColorBlindSub => 'Pesi di luminanza diversi perché rosso e verde nei grafici non diventino lo stesso grigio.';

  @override
  String get recolorColour => 'Colore';

  @override
  String get recolorDarkerEnd => 'Più scuro (inchiostro marcato)';

  @override
  String get recolorDither => 'Retino mezzatinta';

  @override
  String get recolorDitherSub => 'Mantiene i mezzitoni come punti fini in bianco e nero, per stampanti termiche e fax.';

  @override
  String get recolorEstSize => 'Dimensione stimata';

  @override
  String get recolorFit => 'Adatta';

  @override
  String get recolorFromColour => 'dal colore';

  @override
  String get recolorGrayShort => 'Grigio';

  @override
  String get recolorInk => 'Copertura inchiostro';

  @override
  String get recolorInkSub => 'questa pagina';

  @override
  String get recolorInvert => 'Inverti (bianco su nero)';

  @override
  String get recolorInvertSub => 'Per la lettura notturna';

  @override
  String get recolorLighterEnd => 'Più chiaro (carta pulita)';

  @override
  String get recolorOneBit => '1 bit';

  @override
  String get recolorOriginal => 'Originale';

  @override
  String get recolorProof => 'Anteprima di confronto';

  @override
  String get recolorStamps => 'Mantieni scuri timbri e sigilli';

  @override
  String get recolorStampsSub => 'Evita che l’inchiostro rosso e blu sbiadisca';

  @override
  String recolorAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Tutte le pagine (1–$count)', one: 'Tutte le pagine (1)');
    return '$_temp0';
  }

  @override
  String recolorApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Converti $count pagine', one: 'Converti 1 pagina');
    return '$_temp0';
  }

  @override
  String recolorBleedValue(int percent) {
    return '$percent% pulito';
  }

  @override
  String recolorCurrentPage(int page) {
    return 'Questa pagina ($page)';
  }

  @override
  String recolorLarger(int percent) {
    return '+$percent% più grande';
  }

  @override
  String recolorModesCount(int count) {
    return '$count modalità';
  }

  @override
  String recolorOriginalInfo(String size) {
    return 'Originale: a colori • $size';
  }

  @override
  String recolorSaved(int percent) {
    return '−$percent% risparmiato';
  }

  @override
  String get aiActions => 'Azioni';

  @override
  String get aiActiveCorpus => 'Corpus attivo';

  @override
  String get aiAddToCalendar => 'Aggiungi al calendario';

  @override
  String get aiAllTasks => 'Tutte le attività';

  @override
  String get aiAskCopilot => 'Chiedi al Copilot';

  @override
  String get aiCopyText => 'Copia testo';

  @override
  String get aiCrossDoc => 'Sintesi tra documenti';

  @override
  String get aiDirectRefs => 'Riferimenti diretti:';

  @override
  String get aiDueToday => 'Scade oggi';

  @override
  String get aiEngineCloud => 'PDF NOVA AI (cloud)';

  @override
  String get aiEngineCloudSub => 'Vengono inviati i passaggi pertinenti';

  @override
  String get aiEngineLocal => 'Motore sul dispositivo';

  @override
  String get aiEngineLocalSub => 'Nulla lascia il dispositivo';

  @override
  String get aiExportCsvSub => 'Colonne: responsabile, scadenza, importo, pagina';

  @override
  String get aiExportIcal => 'File calendario (.ics)';

  @override
  String get aiExportIntegrations => 'Esportazione e integrazioni';

  @override
  String get aiExportNote => 'Esporta nota';

  @override
  String get aiExtractionDone => 'Estrazione completata';

  @override
  String get aiFigures => 'Cifre finanziarie';

  @override
  String get aiFilterUpcoming => 'In arrivo';

  @override
  String get aiFilterUrgent => 'Urgenti / scadute';

  @override
  String get aiFollowUps => 'Approfondimenti suggeriti';

  @override
  String get aiFooterCloud => 'PDF NOVA AI attivo • vengono inviati solo i passaggi pertinenti';

  @override
  String get aiFooterLocal => 'Ricerca sul dispositivo • nulla viene caricato';

  @override
  String get aiGroupDue => 'Scadenza';

  @override
  String get aiGroupOwner => 'Responsabile';

  @override
  String get aiGroupPage => 'Pagina';

  @override
  String get aiGroupedView => 'Ordina per';

  @override
  String get aiKeyDates => 'Date chiave e scadenze';

  @override
  String get aiLenBalanced => 'Bilanciato';

  @override
  String get aiLenConcise => 'Conciso';

  @override
  String get aiLenDeep => 'Approfondito';

  @override
  String get aiModeBrief => 'Sintesi esecutiva';

  @override
  String get aiModeBullets => 'Punti elenco e azioni';

  @override
  String get aiNoteFileName => 'Nota';

  @override
  String get aiOverdue => 'Scaduta';

  @override
  String get aiPin => 'Fissa';

  @override
  String get aiPinned => 'Fissato';

  @override
  String get aiReadAloud => 'Leggi ad alta voce';

  @override
  String get aiReading => 'Lettura…';

  @override
  String get aiReady => 'Pronto';

  @override
  String get aiRegenerate => 'Rigenera';

  @override
  String get aiRescan => 'Rianalizza';

  @override
  String get aiSaveBrief => 'Salva ed esporta sintesi';

  @override
  String get aiShareList => 'Condividi l’elenco';

  @override
  String get aiShareListSub => 'Come testo a mail, chat o app delle attività';

  @override
  String get aiSummaryCaps => 'Riepilogo IA';

  @override
  String get aiSummaryCapsLocal => 'Riepilogo estratto';

  @override
  String get aiSynthesisMode => 'Modalità di sintesi';

  @override
  String aiDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: 'Tra $days giorni', one: 'Tra 1 giorno');
    return '$_temp0';
  }

  @override
  String aiExportTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Esporta $count attività (CSV)', one: 'Esporta 1 attività (CSV)', zero: 'Esporta attività (CSV)');
    return '$_temp0';
  }

  @override
  String aiFromDocs(int used, int total) {
    return 'Da $used di $total documenti';
  }

  @override
  String aiTookMs(int ms) {
    return '$ms ms';
  }

  @override
  String get cropAutoSnap => 'Auto-Snap';

  @override
  String get cropWorkspace => 'Area di lavoro';

  @override
  String get cropPresets => 'Proporzioni di ritaglio';

  @override
  String get cropCustomRatio => 'Proporzione personalizzata';

  @override
  String get cropRatioWidth => 'Larghezza';

  @override
  String get cropRatioHeight => 'Altezza';

  @override
  String get cropTrimHeaders => 'Taglia intestazioni / piè di pagina';

  @override
  String get cropLess => '1 mm in meno';

  @override
  String get cropMore => '1 mm in più';

  @override
  String get cropScopeEngine => 'Ambito e impostazioni';

  @override
  String get cropCenter => 'Centra il riquadro nella pagina';

  @override
  String get cropCenterSub => 'Mantiene margini uguali sinistra / destra e sopra / sotto';

  @override
  String get cropVector => 'Contenuto vettoriale preservato';

  @override
  String get cropVectorBadge => 'CropBox';

  @override
  String get resizeTagOriginal => 'Ogni pagina mantiene la sua dimensione';

  @override
  String get resizeTagA4 => 'Standard di stampa globale';

  @override
  String get resizeTagPoster => 'Poster e doppie pagine';

  @override
  String get resizeTagPocket => 'Tascabile e libretti';

  @override
  String get resizeTagJournal => 'Riviste e manuali';

  @override
  String get resizeTagLetter => 'Standard USA';

  @override
  String get resizeTagLegal => 'Contratti e moduli';

  @override
  String get resizeTagMemo => 'Promemoria e lettere';

  @override
  String get resizeTagPlans => 'Disegni e planimetrie';

  @override
  String get resizeSimulator => 'Simulatore della pagina finale';

  @override
  String get resizeAspectShift => 'Variazione proporzioni';

  @override
  String get resizeNoShift => 'Nessuna';

  @override
  String get resizeTargetSize => 'Dimensione finale';

  @override
  String get resizeScaleFactor => 'Fattore di scala';

  @override
  String get resizeTargetFormat => 'Formato standard finale';

  @override
  String get resizeFamilyIso => 'Standard ISO';

  @override
  String get resizeFamilyNa => 'Nord America';

  @override
  String get resizeFamilyArch => 'Architettura';

  @override
  String get resizeZoom => 'Zoom manuale';

  @override
  String get resizeZoomMin => '50% (riduci)';

  @override
  String get resizeZoomMax => '200% (ingrandisci)';

  @override
  String get resizeAnchor => 'Ancoraggio e allineamento';

  @override
  String get resizeAnchorCenter => 'Ancorato al centro';

  @override
  String get resizeAnchorCustom => 'Ancoraggio personalizzato';

  @override
  String get resizeAnchorMiddle => 'Centro';

  @override
  String get resizeAutoCenter => 'Centratura automatica';

  @override
  String get resizeAutoCenterSub => 'Spazio uguale su ogni lato';

  @override
  String get resizeMirror => 'Margine di rilegatura alternato';

  @override
  String get resizeMirrorSub => 'Inverte sinistra / destra nelle pagine pari';

  @override
  String get resizeVector => 'Qualità vettoriale protetta';

  @override
  String resizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Ridimensiona $count pagine', one: 'Ridimensiona 1 pagina');
    return '$_temp0';
  }

  @override
  String resizeCurrent(String size) {
    return 'Attuale: $size';
  }

  @override
  String blankChars(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count caratteri', one: '1 carattere', zero: 'nessun testo');
    return '$_temp0';
  }

  @override
  String get blankMarked => 'Da eliminare';

  @override
  String get blankTag => 'VUOTA';

  @override
  String get blankInspect => 'Ispeziona';

  @override
  String blankSelectAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Seleziona tutte le $count pagine vuote', one: 'Seleziona la pagina vuota');
    return '$_temp0';
  }

  @override
  String get blankTolerance => 'Tolleranza rumore / trasparenza';

  @override
  String get blankTolMin => '0% (scansione grezza)';

  @override
  String get blankTolMid => '15% (ottimale)';

  @override
  String get blankTolMax => '40% (forte trasparenza)';

  @override
  String blankShowing(int shown, int total) {
    return '$shown di $total';
  }

  @override
  String get blankOnlyBlank => 'Solo vuote';

  @override
  String get blankAllPages => 'Tutte le pagine';

  @override
  String get blankPagesCut => 'Pagine rimosse';

  @override
  String blankCutOf(int removed, int total) {
    return '$removed di $total';
  }

  @override
  String get blankCleanTotal => 'Totale pulito';

  @override
  String get blankThreshold => 'Soglia inchiostro';

  @override
  String get blankInkWord => 'inchiostro';

  @override
  String get blankSafety => 'Sicurezza dei dati';

  @override
  String get blankSaveCopy => 'Salva come nuova copia pulita';

  @override
  String get splitAddRange => 'Aggiungi un intervallo';

  @override
  String splitEditRange(int n) {
    return 'Modifica intervallo $n';
  }

  @override
  String get splitSuite => 'Operazioni PDF';

  @override
  String get splitChoose => 'Scegli le pagine';

  @override
  String get splitReady => 'Pronto a dividere';

  @override
  String get splitHeadline => 'Dividi e segmenta il file';

  @override
  String get splitSub => 'Intervalli, parti uguali, pagine singole o capitoli; le pagine vengono copiate così come sono.';

  @override
  String get splitEveryNSub => 'Dividi in parti uguali';

  @override
  String splitEveryPageSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count file PDF', one: '1 file PDF');
    return '$_temp0';
  }

  @override
  String get splitBookmarksSub => 'Dividi ai capitoli';

  @override
  String get splitSelectedSub => 'Un PDF con le pagine scelte';

  @override
  String splitMapShowing(int shown, int total) {
    return '($shown di $total)';
  }

  @override
  String splitExpand(int count) {
    return 'Mostra tutte ($count)';
  }

  @override
  String get splitCollapse => 'Comprimi';

  @override
  String get splitTapToCut => 'Tocca una pagina per iniziare lì un intervallo';

  @override
  String splitOutputs(int count) {
    return 'File di output ($count)';
  }

  @override
  String splitAllAllocated(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Tutte le $count pagine assegnate', one: 'La pagina è assegnata');
    return '$_temp0';
  }

  @override
  String splitAllocated(int used, int total) {
    return '$used di $total pagine';
  }

  @override
  String get splitNaming => 'Regola dei nomi file';

  @override
  String get splitTokenName => 'Nome';

  @override
  String get splitTokenRange => 'Intervallo';

  @override
  String get splitTokenDate => 'Data';

  @override
  String get splitZip => 'Crea archivio ZIP';

  @override
  String get splitZipSub => 'Raccoglie tutti i PDF in un unico file';

  @override
  String get splitLossless => 'Le pagine vengono copiate così come sono: nessuna ricompressione, l’originale resta intatto.';

  @override
  String insertAfterN(int page) {
    return 'Dopo p. $page';
  }

  @override
  String insertIndex(int index) {
    return 'All’indice $index';
  }

  @override
  String insertSelectedOf(int selected, int total) {
    return '$selected di $total pagine selezionate';
  }

  @override
  String get insertChoose => 'Scegli';

  @override
  String get insertChange => 'Cambia';

  @override
  String get insertBlankPage => 'Pagina vuota';

  @override
  String get insertBlankSub => 'Bianca, a righe, a quadretti';

  @override
  String get insertFromPdfTitle => 'Da PDF';

  @override
  String get insertFromPdfSub => 'Pagine di un altro file';

  @override
  String get insertCameraScan => 'Scansione fotocamera';

  @override
  String get insertCameraScanSub => 'Acquisisci nuove pagine';

  @override
  String get insertGallery => 'Galleria foto';

  @override
  String get insertTrack => 'Posizione di inserimento';

  @override
  String get insertRules => 'Regole di integrazione';

  @override
  String get insertConform => 'Adatta alla dimensione delle pagine del documento';

  @override
  String get insertConformSub => 'Scala le nuove pagine, mantenendo le proporzioni, alla dimensione della pagina precedente';

  @override
  String get insertConformBlank => 'Le pagine vuote prendono già la dimensione della pagina precedente';

  @override
  String get tplPreviewPdf => 'Anteprima PDF';

  @override
  String get tplCurrencyHint => 'Simbolo o codice, es. TND';

  @override
  String get tplPickDate => 'Scegli una data';

  @override
  String get tplRowDescription => 'Descrizione';

  @override
  String get tplRowLabel => 'Etichetta';

  @override
  String get tplRowQty => 'Q.tà';

  @override
  String get tplRowRate => 'Prezzo';

  @override
  String get tplRowValue => 'Valore';

  @override
  String get tplAddLine => 'Aggiungi riga';

  @override
  String get tplAddRow => 'Aggiungi riga';

  @override
  String get tplUpdating => 'Aggiornamento';

  @override
  String get tplUpToDate => 'Aggiornato';

  @override
  String get tplMiniPreview => 'Mini anteprima';

  @override
  String get tplValid => 'Valido';

  @override
  String get tplEmpty => 'Vuoto';

  @override
  String get tplSecInfo => 'Informazioni documento';

  @override
  String get tplSecInfoSub => 'Titoli, numeri e date';

  @override
  String get tplSecPeople => 'Mittente e destinatario';

  @override
  String get tplSecPeopleSub => 'Persone, aziende e contatti';

  @override
  String get tplSecTotals => 'Totali e istruzioni';

  @override
  String get tplSecTotalsSub => 'Calcolati dalle righe';

  @override
  String get tplSecContent => 'Contenuto';

  @override
  String get tplSecContentSub => 'Testo ed elenchi';

  @override
  String get tplTaxRate => 'Imposta';

  @override
  String tplRowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count righe', one: '1 riga');
    return '$_temp0';
  }

  @override
  String get organizeStudio => 'Studio organizza e unisci';

  @override
  String get organizeExtractSelected => 'Estrai selezione';

  @override
  String get organizeInserted => 'Inserita';

  @override
  String get organizeInsertPosition => 'Posizione di inserimento';

  @override
  String get tocDetectNone => 'Nessun titolo trovato nel testo di questo PDF.';

  @override
  String get tocDetectNoNew => 'Tutti i titoli trovati sono già nello schema.';

  @override
  String tocDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count titoli aggiunti', one: '1 titolo aggiunto');
    return '$_temp0';
  }

  @override
  String get tocReorder => 'Trascina per riordinare';

  @override
  String tocChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count capitoli', one: '1 capitolo', zero: 'Nessun capitolo');
    return '$_temp0';
  }

  @override
  String get tocOutlineShort => 'Schema';

  @override
  String get tocDetect => 'Rileva dai titoli';

  @override
  String get tocDetecting => 'Lettura dei titoli…';

  @override
  String get protectTitle => 'Proteggi documento';

  @override
  String protectStandard(String name) {
    return 'Standard $name';
  }

  @override
  String protectChars(int count) {
    return '$count caratteri';
  }

  @override
  String protectEntropy(int bits) {
    return 'Entropia: $bits bit';
  }

  @override
  String get protectPrintNone => 'Non consentita';

  @override
  String get compareSide => 'Affiancato';

  @override
  String get compareHeat => 'Heatmap';

  @override
  String compareAddedN(int count) {
    return '$count aggiunte';
  }

  @override
  String compareDeletedN(int count) {
    return '$count eliminate';
  }

  @override
  String compareReplacedN(int count) {
    return '$count sostituite';
  }

  @override
  String compareNextChange(int index, int total) {
    return 'Modifica successiva ($index/$total)';
  }

  @override
  String get compareFilters => 'Filtri di ispezione';

  @override
  String get compareEngine => 'Confronto sul dispositivo';

  @override
  String compareFilterAllN(int count) {
    return 'Tutte ($count)';
  }

  @override
  String compareFilterText(int count) {
    return 'Solo testo ($count)';
  }

  @override
  String compareFilterLayout(int count) {
    return 'Layout ($count)';
  }

  @override
  String compareFilterMeta(int count) {
    return 'Metadati ($count)';
  }

  @override
  String get compareLayout => 'Dimensioni pagina';

  @override
  String get compareMetadata => 'Proprietà documento';

  @override
  String get compareNoLayout => 'Tutte le pagine hanno la stessa dimensione nei due file.';

  @override
  String get compareNoMeta => 'Titolo, autore e le altre proprietà coincidono.';

  @override
  String get compareNoChangesPage => 'Nessuna modifica in questa pagina.';

  @override
  String get compareIgnoreFmt => 'Ignora spazi e formattazione';

  @override
  String get compareIgnoreFmtSub => 'Evita false modifiche dovute agli a capo';

  @override
  String get compareDistribution => 'Mappa delle pagine';

  @override
  String compareCurrent(int page) {
    return 'Attuale: pagina $page';
  }

  @override
  String get compareRemovedFrom => 'Rimosso dalla base';

  @override
  String get compareAddedIn => 'Aggiunto nella revisione';

  @override
  String get compareModified => 'Valore modificato';

  @override
  String get compareExportPdf => 'Report PDF';

  @override
  String get compareExportTxt => 'Riepilogo testuale';

  @override
  String get compareShare => 'Condividi report';

  @override
  String get receiptChangePage => 'Scegli la pagina da leggere';

  @override
  String get receiptKind => 'Ricevuta e registro';

  @override
  String receiptFirstPages(int count, int total) {
    return 'Pagine 1–$count di $total';
  }

  @override
  String get receiptParserReady => 'Analisi sul dispositivo pronta';

  @override
  String get receiptSourceText => 'Livello di testo';

  @override
  String get receiptSourceOcr => 'OCR sul dispositivo';

  @override
  String get receiptCategory => 'Categoria';

  @override
  String get receiptCatTravel => 'Viaggi e alloggio';

  @override
  String get receiptCatMeals => 'Pasti';

  @override
  String get receiptCatFuel => 'Carburante e trasporti';

  @override
  String get receiptCatOffice => 'Ufficio e software';

  @override
  String get receiptCatUtilities => 'Utenze e telecomunicazioni';

  @override
  String get receiptEditVendor => 'Modifica fornitore';

  @override
  String get receiptCompleteness => 'Completezza estrazione';

  @override
  String get receiptLevelComplete => 'Completa';

  @override
  String get receiptLevelPartial => 'Parziale — da verificare';

  @override
  String get receiptLevelLow => 'Bassa — completa i campi';

  @override
  String get receiptItems => 'Anteprima voci';

  @override
  String receiptItemsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count voci rilevate. Tocca una cella per modificarla.', one: '1 voce rilevata. Tocca una cella per modificarla.');
    return '$_temp0';
  }

  @override
  String get receiptNoItems => 'Nessuna voce trovata. Aggiungi righe per dettagliare la ricevuta.';

  @override
  String get receiptColDesc => 'Descrizione';

  @override
  String get receiptColQty => 'Qtà';

  @override
  String get receiptColPrice => 'Prezzo';

  @override
  String get receiptColAmount => 'Importo';

  @override
  String get receiptSubtotal => 'Subtotale calcolato';

  @override
  String get receiptOutput => 'Formato e destinazione';

  @override
  String get receiptXlsxSub => 'Campi e voci in fogli; importi come numeri';

  @override
  String get receiptCsvSub => 'Tabelle di testo apribili ovunque';

  @override
  String get receiptSheets => 'Sincronizza con Google Sheets';

  @override
  String get receiptSheetsSub => 'Richiede un account Google collegato — non disponibile in questa versione';

  @override
  String get receiptAttachImage => 'Allega l\'immagine della ricevuta';

  @override
  String get receiptAttachImageSub => 'Salva la pagina come JPEG accanto alla tabella';

  @override
  String get receiptAutoFormat => 'Formatta importi e date';

  @override
  String get receiptAutoFormatSub => 'Date come AAAA-MM-GG, importi come numeri';

  @override
  String tablesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tabelle trovate', one: '1 tabella trovata', zero: 'Nessuna tabella');
    return '$_temp0';
  }

  @override
  String get tablesDeleteRow => 'Elimina riga';

  @override
  String get redactUnmarkPage => 'Mantieni questa pagina';

  @override
  String get redactTabPages => 'Pagine';

  @override
  String get redactPagesHint => 'Tocca un numero per oscurare tutta la pagina; toccalo di nuovo per mantenerla. Tieni premuto per vederla.';

  @override
  String get redactScanReady => 'Pronto';

  @override
  String redactPiiFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count trovati', one: '1 trovato', zero: 'Nessuno');
    return '$_temp0';
  }

  @override
  String redactPiiCount(String kind, int count) {
    return '$kind ($count)';
  }

  @override
  String get redactMarked => 'segnato';

  @override
  String get redactFlatten => 'Appiattisci annotazioni e moduli';

  @override
  String get redactFlattenSub => 'Commenti e campi delle altre pagine diventano parte della pagina e non sono più modificabili';

  @override
  String redactMarksTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count aree segnate', one: '1 area segnata', zero: 'niente segnato');
    return '$_temp0';
  }

  @override
  String get redactPermanent => 'Rimozione definitiva';

  @override
  String get redactMode => 'Modalità:';

  @override
  String get redactBlackout => 'Nero';

  @override
  String get redactWhiteout => 'Bianco';

  @override
  String get translateAcrossNeedTwo => 'Aggiungi almeno un altro PDF per confrontare.';

  @override
  String get translatePreview => 'Anteprima';

  @override
  String translatePagesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Traduci $count pagine', one: 'Traduci 1 pagina');
    return '$_temp0';
  }

  @override
  String translateSourceDetectedName(String language) {
    return '$language (origine rilevata)';
  }

  @override
  String get translateEngineReady => 'Traduzione cloud pronta';

  @override
  String get translateEngineOff => 'Traduzione cloud disattivata';

  @override
  String get translateEncrypted => 'Cifrato in transito';

  @override
  String get translateDirection => 'Direzione della lingua';

  @override
  String get translateAutoDetecting => 'Origine rilevata automaticamente';

  @override
  String get translateAuto => 'Auto';

  @override
  String get translateSourceDetected => 'Origine rilevata';

  @override
  String get translateSwap => 'Traduci nella lingua d\'origine';

  @override
  String get translateTargetLanguage => 'Lingua di destinazione';

  @override
  String get translateArchitecture => 'Elaborazione';

  @override
  String get translateOnDevice => 'Modello sul dispositivo';

  @override
  String get translateOnDeviceSub => 'Privato e offline: tradotto su questo telefono.';

  @override
  String get translateCloud => 'IA cloud';

  @override
  String get translateCloudSub => 'Più preciso: tradotto online dall’IA di PDF NOVA.';

  @override
  String get translateHighPrecision => 'Alta precisione';

  @override
  String get translateRegister => 'Ambito e registro';

  @override
  String get translateRegisterGeneral => 'Generale';

  @override
  String get translateRegisterLegal => 'Legale e contratti';

  @override
  String get translateRegisterBusiness => 'Business formale';

  @override
  String get translateRegisterAcademic => 'Accademico';

  @override
  String get translateRegisterTechnical => 'Tecnico';

  @override
  String get translateScope => 'Ambito e output';

  @override
  String translatePagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine scelte', one: '1 pagina scelta');
    return '$_temp0';
  }

  @override
  String translateAllPagesN(int count) {
    return 'Tutte (1–$count)';
  }

  @override
  String get translateCustomRange => 'Intervallo';

  @override
  String get translateKeepLayout => 'Mantieni il layout';

  @override
  String get translateBilingual => 'Output bilingue a due colonne';

  @override
  String get translateBilingualSub => 'Il PDF salvato affianca ogni paragrafo alla sua traduzione';

  @override
  String get translateLock => 'Glossario ed entità bloccati';

  @override
  String get translateLockSub => 'Email, link, importi e i termini qui sotto restano invariati';

  @override
  String get translateGlossaryHint => 'Marchi, nomi… (separati da virgole)';

  @override
  String get translateLivePreview => 'Anteprima dal vivo';

  @override
  String get translateSourceParagraph => 'Origine';

  @override
  String translateWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count parole', one: '1 parola');
    return '$_temp0';
  }

  @override
  String get translateListenSource => 'Ascolta l\'originale';

  @override
  String get translateListenTranslation => 'Ascolta la traduzione';

  @override
  String get translatePreviewHint => 'Tocca Anteprima per tradurre solo questa pagina.';

  @override
  String get translateAcrossSub => 'Domande su più documenti';

  @override
  String get translateAddPdf => 'Aggiungi PDF';

  @override
  String get translateQueries => 'Domande rapide';

  @override
  String translateConflictsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confronta obblighi, importi e scadenze in $count documenti',
      one: 'Aggiungi un altro PDF e confronta obblighi, importi e scadenze',
    );
    return '$_temp0';
  }

  @override
  String get aiKeyConflicts => 'Riassumi i punti di conflitto tra questi documenti';

  @override
  String get extractImagesReady => 'Pronto';

  @override
  String get extractImagesStatFound => 'Trovate';

  @override
  String get extractImagesStatVolume => 'Dimensione totale';

  @override
  String get extractImagesStatQuality => 'Qualità';

  @override
  String extractImagesAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count immagini', one: '1 immagine');
    return '$_temp0';
  }

  @override
  String get extractImagesHighRes => 'Alta ris.';

  @override
  String get extractImagesStandardRes => 'Standard';

  @override
  String get extractImagesLowRes => 'Bassa ris.';

  @override
  String extractImagesAll(int count) {
    return 'Tutti ($count)';
  }

  @override
  String extractImagesPhotos(int count) {
    return 'Foto · JPG ($count)';
  }

  @override
  String extractImagesGraphics(int count) {
    return 'Grafica · PNG ($count)';
  }

  @override
  String extractImagesLarge(int count) {
    return 'Grandi ≥ 1 MP ($count)';
  }

  @override
  String get extractImagesPreviewAll => 'Vedi tutte';

  @override
  String get extractImagesLossless => 'Senza perdita';

  @override
  String get extractImagesReencoded => 'Ricodificato in JPG';

  @override
  String get extractImagesAllPng => 'Tutte PNG';

  @override
  String get extractImagesAllJpg => 'Tutte JPG';

  @override
  String get extractImagesPackaging => 'Confezione';

  @override
  String get extractImagesZip => 'Un archivio ZIP';

  @override
  String get extractImagesZipSub => 'Un solo file, facile da condividere o caricare nel cloud';

  @override
  String get extractImagesSeparate => 'File immagine separati';

  @override
  String get extractImagesSeparateSub => 'Ogni immagine salvata a parte nella libreria e nella cartella scelta';

  @override
  String get designApplyWatermark => 'Applica filigrana';

  @override
  String get designApplyNumbers => 'Applica numerazione';

  @override
  String get designBurnIn => 'Imprimi e salva';

  @override
  String get designPreviewAll => 'Anteprima di tutte';

  @override
  String get designNotInScope => 'Fuori ambito';

  @override
  String get designThisPage => 'Questa pagina';

  @override
  String designPagesThrough(int count) {
    return 'Pagine da 1 a $count';
  }

  @override
  String get designStartsAtTwo => 'Inizia da pagina 2';

  @override
  String get designFirstOnlySub => 'Solo il frontespizio';

  @override
  String get designRangeExample => 'es. 1-4, 8, 12-18';

  @override
  String get designWatermarkType => 'Tipo di filigrana';

  @override
  String get designTextStamp => 'Testo';

  @override
  String get designLogoImage => 'Logo / immagine';

  @override
  String get designScale => 'Scala e copertura';

  @override
  String get designWatermarkContent => 'Contenuto';

  @override
  String get designCustom => 'Personalizzato';

  @override
  String get designAppearance => 'Aspetto e geometria';

  @override
  String get designLiveSynced => 'Anteprima dal vivo';

  @override
  String get designPalette => 'Colore';

  @override
  String get designOpacityDensity => 'Opacità';

  @override
  String get designDiagonal45 => 'Diagonale (45°)';

  @override
  String get designHorizontal0 => 'Orizzontale (0°)';

  @override
  String get designTiledMatrix => 'Ripetuto';

  @override
  String get designUnderlay => 'Dietro il testo (moltiplica)';

  @override
  String get designUnderlaySub => 'Si fonde con la pagina: il testo sotto resta scuro e leggibile';

  @override
  String get designApplicationScope => 'Pagine interessate';

  @override
  String get designVectorTitle => 'Testo vettoriale, non pixel';

  @override
  String get designVectorBody => 'La filigrana è disegnata nel PDF come testo: resta nitida a ogni zoom e stampa. Il contenuto originale non cambia.';

  @override
  String get designLandscape => 'Orizzontale';

  @override
  String get designPortrait => 'Verticale';

  @override
  String get posMiddleLeft => 'Centro sinistra';

  @override
  String get posMiddleRight => 'Centro destra';

  @override
  String get commonDecrease => 'Diminuisci';

  @override
  String get commonIncrease => 'Aumenta';

  @override
  String get designActive => 'Attivo';

  @override
  String get designReset => 'Reimposta numerazione';

  @override
  String get designNumberingScope => 'Ambito numerazione';

  @override
  String get designPositionAlign => 'Posizione e allineamento';

  @override
  String get designPositionAlignSub => 'Tocca un punto per fissare il numero';

  @override
  String get designMarginDistance => 'Distanza dal bordo';

  @override
  String get designMarginTight => '5 mm (stretto)';

  @override
  String get designMarginStandard => 'Standard (15 mm)';

  @override
  String get designMarginSpacious => '35 mm (ampio)';

  @override
  String get designFormatStyle => 'Formato e stile';

  @override
  String get designFormatStyleSub => 'Schema del numero e tipografia';

  @override
  String get designNumberFormat => 'Formato del numero';

  @override
  String get designRoman => 'I, II, III (romani)';

  @override
  String get designCustomFormat => 'Personalizzato: REF-1…';

  @override
  String designCustomFormatHelp(String n, String total) {
    return '$n è il numero, $total l’ultimo';
  }

  @override
  String get designStartFrom => 'Inizia a numerare da';

  @override
  String get designStartFromSub => 'Prosegue sulle pagine scelte';

  @override
  String get designFontInter => 'Inter (moderno)';

  @override
  String get designFontTimes => 'Times (formale)';

  @override
  String get designFontCourier => 'Courier (monospazio)';

  @override
  String get designSizePt => 'Dimensione (pt)';

  @override
  String get designInk => 'Colore e tono';

  @override
  String get designLiveSample => 'Anteprima della pagina';

  @override
  String get designNumbersSafeTitle => 'Il testo resta ricercabile';

  @override
  String get designNumbersSafe => 'I numeri vengono aggiunti sopra; il testo vettoriale originale resta invariato.';

  @override
  String get designExistingNumbers => 'Numeri di pagina aggiunti con PDF NOVA';

  @override
  String get designExistingNumbersSub => 'Modificali qui sotto; applicando vengono sostituiti.';

  @override
  String get designForeignNumbers => 'Questo PDF sembra già numerato. I numeri restano come sono.';

  @override
  String get designChoosePage => 'Scegli la pagina';

  @override
  String get designDragStamp => 'Trascina il timbro per posizionarlo';

  @override
  String get designAuditStamps => 'Timbri';

  @override
  String get designLetterheadFrame => 'Carta intestata e cornice';

  @override
  String designStampsAll(int count) {
    return 'Tutti ($count)';
  }

  @override
  String get designStampsStatus => 'Stato e approvazioni';

  @override
  String get designStampsLegal => 'Legale e sicurezza';

  @override
  String get designStampsFinancial => 'Finanziario';

  @override
  String get designStampsCustom => 'Personalizzati';

  @override
  String get designNewStampTile => 'Nuovo timbro';

  @override
  String get designStampProperties => 'Proprietà del timbro';

  @override
  String get designVectorStamp => 'Timbro vettoriale';

  @override
  String get designDynamicDate => 'Data di oggi';

  @override
  String get designDateIso => 'ISO (2026-10-26)';

  @override
  String get designDateLocal => 'Formato locale';

  @override
  String get designVerificationId => 'ID di verifica';

  @override
  String get designVerificationIdHelp => 'Stampato sotto il testo, es. un numero di pratica';

  @override
  String get designInkDensity => 'Densità';

  @override
  String get designHandTilt => 'Inclinazione';

  @override
  String get designSnapTo => 'Allinea a';

  @override
  String get letterheadPreset => 'Modello di carta intestata';

  @override
  String get letterheadAppliedAll => 'Tutte le pagine';

  @override
  String get letterheadAppliedFirst => 'Prima pagina';

  @override
  String get letterheadHeader => 'Intestazione aziendale';

  @override
  String get letterheadHeaderSub => 'Banda colorata, nome della tua organizzazione e una linea';

  @override
  String get letterheadOrgHint => 'Nome dell\'organizzazione';

  @override
  String get letterheadTaglineHint => 'Indirizzo, n. di registrazione o slogan (facoltativo)';

  @override
  String get letterheadFrame => 'Cornice geometrica';

  @override
  String get letterheadFrameSub => 'Doppio bordo con segni agli angoli';

  @override
  String get letterheadWatermark => 'Filigrana di sicurezza diagonale';

  @override
  String get letterheadWatermarkSub => 'Apre lo strumento filigrana';

  @override
  String get studyExportDeck => 'Esporta (Anki / PDF)';

  @override
  String get studyAiReady => 'IA pronta';

  @override
  String get studyPracticeQuiz => 'Quiz di pratica';

  @override
  String get studySmartNotes => 'Appunti';

  @override
  String studyGenerating(String kind) {
    return 'Creazione di $kind…';
  }

  @override
  String get studyNewSet => 'Nuovo set';

  @override
  String get studyStartHint => 'Scegli una modalità e tocca Genera. Ogni scheda rimanda alla sua pagina.';

  @override
  String get studyKeyTopics => 'Argomenti chiave del PDF';

  @override
  String studyTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count sezioni', one: '1 sezione');
    return '$_temp0';
  }

  @override
  String get studyExamTitle => 'Simulazione d’esame';

  @override
  String studyExamSub(String scope) {
    return 'Domande tratte da: $scope';
  }

  @override
  String get studyMcq => 'Scelta multipla';

  @override
  String studyQuestionsN(int count) {
    return '$count domande';
  }

  @override
  String studyMockTest(int count) {
    return 'Crea un test di $count domande';
  }

  @override
  String get studyMoreModes => 'Tutte le modalità e ambito';

  @override
  String get studyProgress => 'Avanzamento:';

  @override
  String studyCardOf(int n, int total) {
    return 'Scheda $n di $total';
  }

  @override
  String get studyDeckDone => 'Mazzo completato';

  @override
  String get studyReviewAgainAll => 'Ripassa il mazzo';

  @override
  String studyFromPage(int page) {
    return 'Da pagina $page';
  }

  @override
  String get studyQuestion => 'Domanda';

  @override
  String get studyAnswer => 'Risposta';

  @override
  String get studyHardSub => 'Torna tra 3 schede';

  @override
  String get studyGoodSub => 'Torna alla fine';

  @override
  String get studyMasteredSub => 'Esce dalla sessione';

  @override
  String get convertPng => 'Immagini PNG';

  @override
  String get convertPngSub => 'Senza perdita, un’immagine per pagina';

  @override
  String get convertJpeg => 'Galleria JPEG';

  @override
  String get convertJpegSub => 'Pagine compresse, adatte alle foto';

  @override
  String get convertPlainText => 'Testo semplice (.txt)';

  @override
  String convertContinueTo(String target) {
    return 'Continua: $target';
  }

  @override
  String convertTo(String target) {
    return 'Converti in $target';
  }

  @override
  String convertPdfVersion(String version) {
    return 'PDF $version';
  }

  @override
  String get convertReadable => 'Leggibile';

  @override
  String get convertChoose => 'Scegli';

  @override
  String get convertChange => 'Cambia';

  @override
  String get convertOnDeviceEngine => '100% sul dispositivo';

  @override
  String get convertEditable => 'File modificabile';

  @override
  String get convertOcrBadge => 'OCR per scansioni';

  @override
  String get convertImagesSection => 'Immagini e grafica';

  @override
  String get convertRasterize => 'Pagine in immagini';

  @override
  String get convertArchival => 'Archiviazione e testo';

  @override
  String get convertComplianceData => 'Conformità e dati';

  @override
  String convertPagesDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine', one: '1 pagina');
    return '$_temp0';
  }

  @override
  String get convertEngineConfig => 'Motore di conversione';

  @override
  String get convertOcr => 'OCR per pagine scansionate';

  @override
  String get convertOcrSub => 'Le pagine senza testo vengono lette sul dispositivo e restano modificabili; disattivato, diventano immagini';

  @override
  String get convertOnDeviceTitle => 'Convertito su questo telefono';

  @override
  String get repairCritical => 'Critico';

  @override
  String get repairIssueHeader => 'Intestazione danneggiata';

  @override
  String get repairIssueEof => 'Fine troncata';

  @override
  String get repairIssueOpen => 'Albero pagine illeggibile';

  @override
  String get repairIssueXref => 'Tabella dei riferimenti rotta';

  @override
  String repairChecksPassed(int passed, int total) {
    return '$passed di $total controlli OK';
  }

  @override
  String get repairViability => 'Possibilità di ricostruzione';

  @override
  String repairViabilityPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine recuperabili', one: '1 pagina recuperabile');
    return '$_temp0';
  }

  @override
  String get repairViabilityNone => 'Niente da ricostruire';

  @override
  String get repairFactVectors => 'Mantiene vettori e immagini';

  @override
  String get repairFactText => 'Testo selezionabile';

  @override
  String get repairFactImages => 'Pagine come immagini';

  @override
  String get repairFactTextOnly => 'PDF di solo testo';

  @override
  String get repairSalvage => 'Regole di recupero';

  @override
  String get repairFallback => 'Ripiego in immagini';

  @override
  String get repairFallbackSub => 'Se la ricostruzione fallisce, le pagine diventano immagini';

  @override
  String get repairStripMeta => 'Rimuovi metadati danneggiati';

  @override
  String get repairStripMetaSub => 'Rimuove le proprietà del documento che bloccano alcuni lettori';

  @override
  String get repairBookmarks => 'Rigenera segnalibri';

  @override
  String get repairBookmarksSub => 'Crea un indice dai titoli trovati nel testo';

  @override
  String get repairPreview => 'Pagine visualizzabili';

  @override
  String get repairPagesRender => 'Resa locale';

  @override
  String repairPageRenders(int page) {
    return 'Pagina $page';
  }

  @override
  String get repairLocalShort => 'Su questo dispositivo • nulla viene caricato';

  @override
  String get webConvertSave => 'Converti e salva';

  @override
  String get webEngine => 'Motore di stampa pronto (sul telefono)';

  @override
  String get webHttps => 'Download HTTPS';

  @override
  String get webLoading => 'Caricamento…';

  @override
  String webLoaded(String seconds) {
    return 'Caricato • $seconds s';
  }

  @override
  String get webHint => 'Inserisci o incolla un indirizzo web';

  @override
  String get webLivePreview => 'Anteprima dal vivo';

  @override
  String get webPreviewStale => 'Opzioni cambiate: tocca Anteprima';

  @override
  String get webGuides => 'Mostra margini di stampa';

  @override
  String get webGuidesSub => 'Disegna i margini solo nell\'anteprima';

  @override
  String get webCaptureMode => 'Modalità di acquisizione';

  @override
  String get webReader => 'Lettura pulita';

  @override
  String get webReaderSub => 'Solo articolo, senza menu né pubblicità';

  @override
  String get webExact => 'Pagina web esatta';

  @override
  String get webExactSub => 'Come la stampa il sito';

  @override
  String get webCleansing => 'Pulizia';

  @override
  String get webBanners => 'Nascondi banner dei cookie';

  @override
  String get webBannersSub => 'Solo nascosti nel PDF; nulla viene accettato per te';

  @override
  String get webLight => 'Stampa in colori chiari';

  @override
  String get webLightSub => 'Sfondo bianco anche sui siti scuri';

  @override
  String get webExpand => 'Espandi le sezioni';

  @override
  String get webExpandSub => 'Apre le sezioni chiuse per stamparne il testo';

  @override
  String get webIso => 'ISO 216 / US';

  @override
  String get webMarginWidth => 'Margini';

  @override
  String get webMarginNarrow => 'Stretti (6 mm)';

  @override
  String get webMarginNormal => 'Normali (13 mm)';

  @override
  String get webMarginNone => 'Nessuno (0 mm)';

  @override
  String get formsTabFillComplete => 'Compila';

  @override
  String get formsTabExport => 'Esporta';

  @override
  String get formsFlattenSave => 'Appiattisci e salva';

  @override
  String get formsReset => 'Cancella i dati inseriti';

  @override
  String get formsProgress => 'Avanzamento';

  @override
  String formsProgressValue(int done, int total, int percent) {
    return '$done / $total campi ($percent%)';
  }

  @override
  String get formsValid => 'Compilabile';

  @override
  String formsFilledPending(int filled, int pending) {
    return '$filled compilati • $pending da fare';
  }

  @override
  String get formsExportTitle => 'Esporta i dati del modulo';

  @override
  String get formsExportSub => 'I valori attuali (inclusi quelli non salvati)';

  @override
  String get formsExportCsv => 'Foglio di calcolo (.csv)';

  @override
  String get formsExportCsvSub => 'Campo, pagina e valore per riga';

  @override
  String get formsExportJson => 'File dati (.json)';

  @override
  String get formsExportJsonSub => 'Nome campo → valore, per altre app';

  @override
  String formsRemain(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Mancano $count campi', one: 'Manca 1 campo');
    return '$_temp0';
  }

  @override
  String formsNext(String field) {
    return 'Prossimo: $field';
  }

  @override
  String get formsJump => 'Vai';

  @override
  String get formsAutofill => 'Profilo di compilazione';

  @override
  String get formsOnDevice => 'Su questo dispositivo';

  @override
  String get formsProfileEmpty => 'Nessun profilo';

  @override
  String get formsProfileEmptySub => 'Salva nome, email, indirizzo… per compilare i campi corrispondenti';

  @override
  String formsProfileMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Compila $count campi vuoti', one: 'Compila 1 campo vuoto', zero: 'Nessun campo vuoto corrisponde');
    return '$_temp0';
  }

  @override
  String get formsApply => 'Applica';

  @override
  String formsAutofilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count campi compilati', one: '1 campo compilato', zero: 'Niente da compilare');
    return '$_temp0';
  }

  @override
  String get formsProfileTitle => 'Profilo di compilazione';

  @override
  String get formsProfileLocal => 'Salvato solo su questo telefono. Vengono compilati solo i campi vuoti corrispondenti.';

  @override
  String get formsProfileFullName => 'Nome completo';

  @override
  String get formsProfileFirst => 'Nome';

  @override
  String get formsProfileLast => 'Cognome';

  @override
  String get formsProfileEmail => 'Email';

  @override
  String get formsProfilePhone => 'Telefono';

  @override
  String get formsProfileCompany => 'Azienda';

  @override
  String get formsProfileAddress => 'Indirizzo';

  @override
  String get formsProfileCity => 'Città';

  @override
  String get formsProfilePostcode => 'CAP';

  @override
  String get formsProfileCountry => 'Paese';

  @override
  String get formsEditable => 'Campo modificabile';

  @override
  String get formsSelected => 'Scelto';

  @override
  String get formsToolbox => 'Strumenti modulo';

  @override
  String get formsToolboxSub => 'Apre l\'editor';

  @override
  String get formsAddText => '+ Campo di testo';

  @override
  String get formsAddCheckbox => '+ Casella';

  @override
  String get formsAddSignature => '+ Riga firma';

  @override
  String get readSleepTimer => 'Timer di spegnimento';

  @override
  String get readRemaining => 'Questa pagina';

  @override
  String readMinutesShort(int minutes) {
    return '~$minutes min';
  }

  @override
  String get readSyncView => 'Testo sincronizzato';

  @override
  String get readPageView => 'Vista pagina';

  @override
  String get readTapToJump => 'Tocca per saltare';

  @override
  String get readAutoScrollOn => 'Scorrimento automatico: sì';

  @override
  String get readAutoScrollOff => 'Scorrimento automatico: no';

  @override
  String readSentenceShort(int n) {
    return 'Frase $n';
  }

  @override
  String get readDeviceVoice => 'Voce del telefono, offline';

  @override
  String get readSpeed => 'Velocità di lettura';

  @override
  String get readPauseBetween => 'Pausa tra le frasi';

  @override
  String get readEnhancements => 'Opzioni di ascolto';

  @override
  String get readKeepAwake => 'Tieni lo schermo acceso';

  @override
  String get readKeepAwakeSub => 'Il telefono non si blocca durante la lettura';

  @override
  String get readSkipMargins => 'Salta intestazioni e piè di pagina';

  @override
  String get readSkipMarginsSub => 'Numeri di pagina e righe brevi in cima o in fondo non vengono letti';

  @override
  String get readAutoScroll => 'Segui la lettura';

  @override
  String get readAutoScrollSub => 'Mantiene visibile la frase letta';

  @override
  String hfApplyTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Applica a $count pagine', one: 'Applica a 1 pagina', zero: 'Applica');
    return '$_temp0';
  }

  @override
  String get hfReset => 'Ripristina';

  @override
  String hfPreviewing(int page, int total) {
    return 'Anteprima pagina $page di $total';
  }

  @override
  String hfPg(int page) {
    return 'Pag. $page';
  }

  @override
  String get hfLiveRender => 'Dal vivo';

  @override
  String get hfMirrorsCaption => 'Le modifiche appaiono subito su tutte le pagine scelte';

  @override
  String get hfHeaderSetup => 'Intestazione';

  @override
  String get hfFooterSetup => 'Piè di pagina';

  @override
  String get hfTokensRules => 'Variabili e regole';

  @override
  String get hfHeaderSlots => 'Intestazione in 3 zone';

  @override
  String get hfFooterSlots => 'Piè di pagina in 3 zone';

  @override
  String get hfSlotsSub => 'Testo e valori dinamici, da sinistra a destra';

  @override
  String get hfAutoAlign => 'Allineamento auto';

  @override
  String get hfLeftSlot => 'Zona sinistra';

  @override
  String get hfCenterSlot => 'Zona centrale';

  @override
  String get hfRightSlot => 'Zona destra';

  @override
  String get hfBlankSlot => 'Niente in questa zona';

  @override
  String hfValue(String value) {
    return 'Valore: $value';
  }

  @override
  String get hfDynamic => 'Dinamico';

  @override
  String get hfLocalized => 'Localizzato';

  @override
  String get hfTypography => 'Tipografia e stile';

  @override
  String get hfTypographySub => 'Carattere, dimensione, peso e linea';

  @override
  String get hfTypeSize => 'Dimensione';

  @override
  String get hfWeight => 'Peso';

  @override
  String get hfRegular => 'Normale';

  @override
  String get hfInk => 'Tono inchiostro';

  @override
  String get hfTopMargin => 'Margine superiore';

  @override
  String get hfBottomMargin => 'Margine inferiore';

  @override
  String get hfTokens => 'Valori dinamici';

  @override
  String get hfTokensSub => 'Toccane uno per aggiungerlo alla zona di testo scelta';

  @override
  String get hfTokensHint => 'I valori sono calcolati per ogni pagina al salvataggio.';

  @override
  String hfDateFormatSub(String date) {
    return 'Usato dalla zona data e da $date';
  }

  @override
  String get hfScopeTitle => 'Pagine ed eccezioni';

  @override
  String get hfScopeSub => 'Dove aggiungerli';

  @override
  String get hfAllPagesSub => 'Disattivato: scegli un intervallo';

  @override
  String get hfEffectiveScope => 'Pagine effettive:';

  @override
  String hfScopePages(String pages, int count) {
    return 'Pagine $pages ($count in totale)';
  }

  @override
  String get hfScopeNone => 'Nessuna pagina';

  @override
  String get ocrRun => 'Avvia OCR';

  @override
  String ocrTestPage(int page) {
    return 'Prova pagina $page';
  }

  @override
  String get ocrHasTextLayer => 'Livello di testo presente';

  @override
  String get ocrScanDetected => 'Pagina scansionata (senza testo)';

  @override
  String get ocrOnDeviceEngine => 'Motore 100% locale';

  @override
  String get ocrNoUpload => 'Niente viene caricato: il riconoscimento avviene su questo telefono';

  @override
  String get ocrProfile => 'Profilo di riconoscimento';

  @override
  String get ocrAccuracy => 'Massima precisione';

  @override
  String get ocrAccuracySub => 'Lettura a 400 DPI: testo piccolo e tabelle fitte; più lento';

  @override
  String get ocrBalanced => 'Bilanciato';

  @override
  String get ocrBalancedSub => '300 DPI: la scelta migliore per la maggior parte dei documenti';

  @override
  String get ocrSpeed => 'Bozza veloce';

  @override
  String get ocrSpeedSub => '200 DPI: testo semplice e caratteri grandi; il più rapido';

  @override
  String get ocrEnhance => 'Pulizia del contrasto';

  @override
  String get ocrEnhanceSub => 'Scala di grigi e più contrasto per scansioni chiare o colorate';

  @override
  String get ocrTextLayer => 'Livello di testo interattivo';

  @override
  String ocrConfidence(int percent) {
    return 'Affidabilità $percent%';
  }

  @override
  String get ocrTestHint => 'Tocca «Prova pagina» per vedere cosa legge il motore prima di elaborare tutto il documento.';

  @override
  String get ocrCopyAll => 'Copia tutto';

  @override
  String get ocrRawScan => 'Pagina originale';

  @override
  String get ocrExtracted => 'Testo estratto';

  @override
  String get ocrNothingRead => 'Nessun testo riconosciuto in questa pagina.';

  @override
  String get ocrOutput => 'Risultato';

  @override
  String get ocrEmbedLayer => 'Incorpora livello di testo invisibile';

  @override
  String get ocrExtractTxt => 'Estrai testo (.txt)';

  @override
  String get ocrCopyToo => 'Copia anche il testo negli appunti';

  @override
  String p2iConvertTo(String format, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Converti in $format ($count pagine)', one: 'Converti in $format (1 pagina)');
    return '$_temp0';
  }

  @override
  String get p2iOnDevice => 'Elaborato sul dispositivo • nulla viene caricato';

  @override
  String get p2iReady => 'Pronto';

  @override
  String get p2iReplace => 'Cambia file';

  @override
  String get p2iInspect => 'Anteprima rapida';

  @override
  String get p2iPngTitle => 'PNG (senza perdita)';

  @override
  String get p2iResolutionSub => 'Nitidezza e peso';

  @override
  String get p2iArchival => 'Archivio';

  @override
  String get p2iArchivalSub => 'Massimo dettaglio; file molto grandi';

  @override
  String get p2iFidelity => 'Qualità JPG';

  @override
  String get p2iSmaller => 'File più leggeri';

  @override
  String get p2iSharper => 'Più nitido';

  @override
  String get p2iColor => 'Profilo colore';

  @override
  String get p2iGrayscale => 'Scala di grigi';

  @override
  String get p2iZip => 'Raccogli in un .zip';

  @override
  String get p2iZipSub => 'Un solo file invece di un’immagine per pagina';

  @override
  String get p2iAssetsOnly => 'Estrai solo le immagini';

  @override
  String get p2iAssetsOnlySub => 'Foto e loghi del PDF, non le pagine intere';

  @override
  String p2iSelectAll(int count) {
    return 'Seleziona tutte ($count)';
  }

  @override
  String p2iSelectedN(int count) {
    return 'Pagine scelte ($count)';
  }

  @override
  String p2iShowAll(int count) {
    return 'Mostra tutte le $count pagine';
  }

  @override
  String readingMinutesLeft(int minutes) {
    return '~$minutes min rimanenti';
  }

  @override
  String get readingCleanReflow => 'Testo adattato';

  @override
  String get readingOriginalPage => 'Pagina originale';

  @override
  String get readingMargins => 'Margini';

  @override
  String readingPg(int page, int total) {
    return 'Pag. $page / $total';
  }

  @override
  String get studyCrossQa => 'Domande incrociate';

  @override
  String get studyComparative => 'Comparativo';

  @override
  String get studyExamQuiz => 'Quiz d\'esame';

  @override
  String get studyBundle => 'Pacchetto di studio';

  @override
  String studyDocLabel(String label) {
    return 'Doc $label';
  }

  @override
  String studyIndexed(int percent) {
    return '$percent% testo';
  }

  @override
  String studyBundleReady(int count) {
    return 'Letto su questo dispositivo: $count passaggi pronti da citare';
  }

  @override
  String get zoomHint => 'Pizzica con due dita per ingrandire';

  @override
  String get moreBelow => 'Altre opzioni sotto';

  @override
  String get savedOk => 'Salvato correttamente';

  @override
  String get viewFile => 'Vedi file';

  @override
  String get unsavedTitle => 'Modifiche non salvate';

  @override
  String get unsavedBody => 'Salvare le modifiche prima di uscire? Scartandole, il documento originale resta com’è.';

  @override
  String get unsavedSave => 'Salva e continua';

  @override
  String get unsavedDiscard => 'Scarta modifiche';

  @override
  String get searchRecent => 'Ricerche recenti';

  @override
  String get searchClearHistory => 'Cancella cronologia';

  @override
  String searchRemoveItem(String item) {
    return 'Rimuovi $item dalla cronologia';
  }

  @override
  String get vaultTitle => 'PDF NOVA Vault Sync';

  @override
  String get vaultOff => 'Disattivata';

  @override
  String get vaultUpToDate => 'Aggiornata';

  @override
  String get vaultSyncing => 'Sincronizzazione…';

  @override
  String get vaultOffline => 'Offline';

  @override
  String get vaultFailed => 'Sincronizzazione non riuscita';

  @override
  String get vaultRemoved => 'Rimosso dalla cassaforte';

  @override
  String vaultLastSync(String time) {
    return 'Ultima sincronizzazione $time';
  }

  @override
  String get vaultNever => 'Non ancora sincronizzato';

  @override
  String vaultProgress(String done, String total) {
    return '$done di $total';
  }

  @override
  String vaultPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count modifiche in attesa di caricamento', one: '1 modifica in attesa di caricamento');
    return '$_temp0';
  }

  @override
  String vaultConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documenti modificati su due dispositivi: entrambe le versioni sono state conservate',
      one: '1 documento modificato su due dispositivi: entrambe le versioni sono state conservate',
    );
    return '$_temp0';
  }

  @override
  String get vaultWhat1 => 'Mantiene uguali documenti, nomi, cartelle ed etichette su tutti i tuoi telefoni e tablet.';

  @override
  String get vaultWhat2 => 'Tutto viene cifrato su questo dispositivo (AES-256-GCM) prima del caricamento. Il server conserva solo dati cifrati.';

  @override
  String get vaultWhat3 => 'Il codice della cassaforte è la chiave: PDF NOVA non può leggere i tuoi documenti né recuperare un codice perso.';

  @override
  String get vaultDeviceName => 'Nome di questo dispositivo';

  @override
  String get vaultDeviceNameDefault => 'Il mio telefono';

  @override
  String get vaultCreate => 'Crea una cassaforte su questo dispositivo';

  @override
  String get vaultConnect => 'Collegati a una cassaforte esistente';

  @override
  String get vaultCodeLabel => 'Codice della cassaforte';

  @override
  String get vaultCodeHint => 'Incolla o digita il codice mostrato sull’altro dispositivo';

  @override
  String get vaultCodeInvalid => 'Questo codice è incompleto o contiene un errore.';

  @override
  String get vaultCodeWrong => 'Nessuna cassaforte corrisponde a questo codice.';

  @override
  String get vaultConnectAction => 'Collega';

  @override
  String get vaultCodeTitle => 'Il codice della tua cassaforte';

  @override
  String get vaultCodeBody =>
      'Inserisci questo codice sull’altro dispositivo per collegarlo. Conservalo in un posto sicuro: chi lo possiede può aprire la cassaforte e, se lo perdi, non si può recuperare.';

  @override
  String get vaultCodeSaved => 'Ho salvato il mio codice';

  @override
  String get vaultCopyCode => 'Copia codice';

  @override
  String get vaultShowCode => 'Mostra codice della cassaforte';

  @override
  String get vaultSyncNow => 'Sincronizza ora';

  @override
  String vaultUsage(int count, String size, String max) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documenti', one: '1 documento');
    return '$_temp0 · $size di $max usati';
  }

  @override
  String get vaultDevices => 'Dispositivi';

  @override
  String get vaultThisDevice => 'Questo dispositivo';

  @override
  String vaultLastSeen(String time) {
    return 'Ultimo accesso $time';
  }

  @override
  String get vaultRemoveDevice => 'Rimuovi dispositivo';

  @override
  String vaultRemoveDeviceBody(String name) {
    return '$name smette di sincronizzarsi. I suoi documenti restano lì.';
  }

  @override
  String get vaultTurnOff => 'Disattiva su questo dispositivo';

  @override
  String get vaultTurnOffBody => 'Questo dispositivo lascia la cassaforte. I documenti restano su questo telefono e nella cassaforte.';

  @override
  String get vaultDelete => 'Elimina la cassaforte dal server';

  @override
  String get vaultDeleteBody => 'Tutto ciò che è nella cassaforte viene eliminato e nessun dispositivo si sincronizza più. I documenti sui tuoi dispositivi restano.';

  @override
  String get vaultConflictNote => 'Un documento modificato su due dispositivi prima della sincronizzazione viene conservato due volte: nulla viene sovrascritto.';

  @override
  String get vaultNotAvailable => 'Vault Sync richiede il server PDF NOVA, assente in questa versione.';

  @override
  String get vaultRemovedBody => 'Questo dispositivo è stato rimosso dalla cassaforte da un altro dispositivo. Configuralo di nuovo per sincronizzare.';

  @override
  String get vaultSetUpAgain => 'Configura di nuovo';

  @override
  String get vaultErrorFull => 'La cassaforte è piena.';

  @override
  String get vaultSetupTitle => 'Configura Vault Sync';

  @override
  String get infoWhat => 'A cosa serve';

  @override
  String get infoStatus => 'Stato attuale';

  @override
  String get infoRequired => 'Cosa serve';

  @override
  String get cloudAiWhat1 => 'Riassunti, risposte, traduzione e aiuto allo studio con l’IA.';

  @override
  String get cloudAiWhat2 => 'Viene inviato solo il testo necessario, dopo il tuo consenso. Sul server non resta nulla.';

  @override
  String get cloudAiReady => 'Pronto: l’elaborazione cloud è attiva.';

  @override
  String get cloudAiOfflineOn => 'In pausa: la modalità offline è attiva, non viene inviato nulla.';

  @override
  String get cloudAiMissing => 'Non disponibile in questa versione: nessun server PDF NOVA configurato.';

  @override
  String get cloudAiNeeds => 'Una connessione internet e l’elaborazione cloud attiva (modalità offline disattivata).';

  @override
  String get toolCertSign => 'Firma con certificato';

  @override
  String get toolCertSignSub => 'Firma con il tuo certificato .p12 / .pfx';

  @override
  String certCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count certificati', one: '1 certificato', zero: 'Non configurato');
    return '$_temp0';
  }

  @override
  String get certImport => 'Importa certificato (.p12 / .pfx)';

  @override
  String get certPassword => 'Password del certificato';

  @override
  String get certPasswordWrong => 'Password errata, oppure il file non è un certificato.';

  @override
  String certIssuedTo(String name) {
    return 'Rilasciato a $name';
  }

  @override
  String certIssuedBy(String name) {
    return 'Rilasciato da $name';
  }

  @override
  String certValidRange(String from, String to) {
    return 'Valido dal $from al $to';
  }

  @override
  String get certExpired => 'Scaduto';

  @override
  String get certDelete => 'Elimina certificato';

  @override
  String get certDeleteBody => 'Il certificato viene rimosso da PDF NOVA. I PDF già firmati conservano la firma.';

  @override
  String get certSignAction => 'Firma con certificato';

  @override
  String get certReason => 'Motivo (facoltativo)';

  @override
  String get certLocation => 'Luogo (facoltativo)';

  @override
  String get certVisible => 'Mostra un riquadro di firma sull’ultima pagina';

  @override
  String get certChoose => 'Certificato';

  @override
  String certSignedBy(String name) {
    return 'Firmato digitalmente da $name';
  }

  @override
  String get certWhat1 => 'Dimostra chi ha firmato il PDF e se è stato modificato in seguito (PAdES/CAdES, SHA-256).';

  @override
  String get certWhat2 => 'Diverso da Firma PDF, che inserisce un’immagine della tua firma nella pagina.';

  @override
  String get certNeeds =>
      'Un file di certificato (.p12 o .pfx) della tua organizzazione o di un’autorità di certificazione, e la sua password. La password viene chiesta a ogni firma e non viene mai salvata.';

  @override
  String get certStoredHere => 'I certificati importati restano nella memoria privata di PDF NOVA su questo dispositivo.';

  @override
  String get certNoneYet => 'Nessun certificato importato.';

  @override
  String get translateEngineDevice => 'Traduzione sul dispositivo pronta';

  @override
  String get translateStaysHere => 'Resta su questo telefono';

  @override
  String translateModelReady(String language) {
    return '$language: modello pronto';
  }

  @override
  String translateModelMissing(String language) {
    return '$language: modello non scaricato (circa 30 MB)';
  }

  @override
  String get translateDownloadModels => 'Scarica i modelli';

  @override
  String translateDownloading(String language) {
    return 'Download del modello $language…';
  }

  @override
  String get translateManageModels => 'Gestisci i modelli linguistici';

  @override
  String get translateModelsBody => 'Ogni modello occupa circa 30 MB. I modelli scaricati vengono riutilizzati e funzionano senza internet. L’inglese è integrato.';

  @override
  String get translateModelDownloaded => 'Scaricato';

  @override
  String get translateModelNotDownloaded => 'Non scaricato';

  @override
  String get translateModelBuiltIn => 'Integrato';

  @override
  String get translateModelFailed => 'Impossibile scaricare il modello. Controlla la connessione e riprova.';

  @override
  String get translateSourceAuto => 'Rileva automaticamente';

  @override
  String get translateSourceLanguage => 'Lingua di origine';

  @override
  String get translateCloudOnly => 'Solo IA cloud';

  @override
  String get translateNeedSource => 'Scegli la lingua di origine: il testo è troppo breve per rilevarla.';

  @override
  String translateDeviceProgress(int done, int total) {
    return 'Traduzione su questo telefono… $done/$total';
  }

  @override
  String get readExportMp3 => 'Esporta in MP3';

  @override
  String get readExportTitle => 'Salva come file audio';

  @override
  String get readExportBody => 'Le pagine vengono lette con la voce e la velocità scelte e salvate in un MP3 riproducibile ovunque. Tutto avviene su questo telefono.';

  @override
  String get readExportThisPage => 'Questa pagina';

  @override
  String get readExportAll => 'Tutte le pagine';

  @override
  String get readExportRange => 'Intervallo di pagine';

  @override
  String get readExportGenerate => 'Crea MP3';

  @override
  String readExportReading(int done, int total) {
    return 'Lettura del testo… $done/$total';
  }

  @override
  String readExportProgress(int done, int total) {
    return 'Creazione dell’audio… parte $done di $total';
  }

  @override
  String readExportReady(String duration, String size) {
    return 'MP3 pronto · $duration · $size';
  }

  @override
  String get readExportSave => 'Salva MP3';

  @override
  String get readExportNoText => 'Queste pagine non hanno testo leggibile.';

  @override
  String get readExportFailed => 'Impossibile creare l’audio con il motore vocale di questo telefono.';

  @override
  String get readPreviewPlay => 'Ascolta l’anteprima';

  @override
  String get readPreviewPause => 'Metti in pausa l’anteprima';

  @override
  String get readingFontFamily => 'Carattere';

  @override
  String get readingDyslexic => 'Dislessia';

  @override
  String get readingSize => 'Dimensione';

  @override
  String get readingLeading => 'Interlinea';

  @override
  String readingMinShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get readingNotes => 'Note';

  @override
  String readingNoteFor(int page) {
    return 'Nota per la pagina $page';
  }

  @override
  String get readingNoteHint => 'Scrivi una nota…';

  @override
  String get readingNoNotes => 'Nessuna nota. Le note restano legate alla loro pagina.';

  @override
  String get readingSaveNote => 'Salva nota';

  @override
  String get readingToc => 'Indice';

  @override
  String get readingNightToggle => 'Lettura notturna';

  @override
  String get readingBackToReading => 'Torna alla modalità lettura';

  @override
  String get readExportNote => 'Per i documenti lunghi la creazione dell’audio può richiedere circa un minuto.';

  @override
  String readExportSections(int done, int total) {
    return 'Creazione audio… $done / $total sezioni';
  }

  @override
  String readExportEtaSec(int seconds) {
    return 'Tempo stimato: ~$seconds s';
  }

  @override
  String readExportEtaMin(int minutes) {
    return 'Tempo stimato: ~$minutes min';
  }

  @override
  String get readVoiceAuto => 'Sistema (auto)';

  @override
  String get readVoiceFemale => 'Femminile';

  @override
  String get readVoiceMale => 'Maschile';

  @override
  String homeCtaTitle(int count) {
    return 'Scopri oltre $count strumenti PDF';
  }

  @override
  String get homeCtaBody => 'Tutto ciò che serve per i tuoi documenti: modifica, converti, firma e altro.';

  @override
  String get homeCtaExplore => 'Esplora strumenti';

  @override
  String get homeCtaUpgrade => 'Passa a Pro';

  @override
  String get scanQualityTitle => 'Rifare questa pagina?';

  @override
  String get scanQualityBlurry => 'sembra sfocata';

  @override
  String get scanQualityDark => 'troppo scura';

  @override
  String get scanQualityBright => 'troppo chiara';

  @override
  String get scanQualityCutOff => 'un angolo è tagliato';

  @override
  String get scanQualityPerspective => 'angolo molto inclinato';

  @override
  String get scanQualityLowConfidence => 'angoli incerti';

  @override
  String get scanQualityBorder => 'il contorno potrebbe includere la scrivania';

  @override
  String get scanAlignPage => 'Allinea la pagina';

  @override
  String editFontDetected(String family, String style, String size) {
    return 'Rilevato: $family · $style · $size pt';
  }

  @override
  String get editFontRegular => 'Normale';

  @override
  String get editFontLight => 'Leggero';

  @override
  String get editFontThin => 'Sottile';

  @override
  String get editFontExtraLight => 'Extra leggero';

  @override
  String get editFontMedium => 'Medio';

  @override
  String get editFontSemiBold => 'Semigrassetto';

  @override
  String get editFontExtraBold => 'Extra grassetto';

  @override
  String get editFontBlack => 'Nero';

  @override
  String editFontSameFamily(String family) {
    return 'Stessa famiglia: $family (font completo)';
  }

  @override
  String get editFontOriginal => 'Carattere originale';

  @override
  String editFontMetric(String family) {
    return 'Compatibile nelle metriche: $family';
  }

  @override
  String editFontSubstitute(String family) {
    return 'Sostituto: $family (il più simile)';
  }

  @override
  String get editFontFailed => 'Nessun carattere disponibile può scrivere questo testo, quindi resta l’originale.';

  @override
  String get editTextLonger => 'Più lungo dell’originale:';

  @override
  String get editFitSize => 'Adatta';

  @override
  String get editFitExpand => 'Estendi';

  @override
  String get editFitWrap => 'A capo';

  @override
  String get editResetStyle => 'Ripristina originale';

  @override
  String get accentCrimson => 'Rosso PDF NOVA';

  @override
  String get ocrEditNoTextTitle => 'Nessun testo modificabile rilevato';

  @override
  String get ocrEditNoTextBody => 'Questa pagina sembra una scansione o un’immagine. L’OCR può trasformarne le parole in righe modificabili; l’originale resta sotto.';

  @override
  String get ocrEditAction => 'Rendi il testo modificabile con OCR';

  @override
  String get ocrEditRerun => 'Esegui di nuovo l’OCR';

  @override
  String get ocrEditSheetTitle => 'Rendi il testo modificabile';

  @override
  String get ocrEditSheetBody => 'Il testo viene riconosciuto su questo dispositivo. La scansione resta sotto e nel file non cambia nulla finché non salvi.';

  @override
  String get ocrEditLanguage => 'Lingua';

  @override
  String get ocrEditPages => 'Pagine';

  @override
  String get ocrEditScopeCurrent => 'Pagina corrente';

  @override
  String get ocrEditScopeSelected => 'Pagine selezionate';

  @override
  String get ocrEditScopeAll => 'Intero documento';

  @override
  String get ocrEditStart => 'Riconosci testo';

  @override
  String ocrEditProgress(int page, int total) {
    return 'Riconoscimento del testo · Pagina $page / $total';
  }

  @override
  String ocrEditDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe sono ora modificabili. Toccane una per modificarla.',
      one: '1 riga è ora modificabile. Toccala per modificarla.',
    );
    return '$_temp0';
  }

  @override
  String get ocrEditNone => 'Nessun testo trovato in queste pagine.';

  @override
  String get ocrEditCancelled => 'Riconoscimento annullato. Nulla è stato modificato.';

  @override
  String get ocrEditHint => 'Testo riconosciuto: tocca una riga per modificarla o trascinala per spostarla.';

  @override
  String get ocrEditRecognized => 'Riconosciuto con OCR · stile stimato dalla scansione';

  @override
  String get ocrEditBody => 'La scansione resta sotto: questa riga viene coperta con un fondo come la carta e il tuo testo viene scritto sopra.';

  @override
  String get cloudConnecting => 'Connessione…';

  @override
  String cloudConnectedAs(String account) {
    return 'Connesso · $account';
  }

  @override
  String get cloudSyncing => 'Sincronizzazione…';

  @override
  String get cloudAuthExpired => 'Autenticazione scaduta';

  @override
  String get cloudReconnect => 'Riconnetti';

  @override
  String get cloudFailed => 'Connessione non riuscita';

  @override
  String get cloudOffline => 'Offline';

  @override
  String get cloudDisconnect => 'Disconnetti';

  @override
  String cloudDisconnectTitle(String drive) {
    return 'Disconnettere $drive?';
  }

  @override
  String get cloudDisconnectBody => 'PDF NOVA rimuove il proprio accesso a questo account su questo dispositivo. I file già nella tua libreria restano.';

  @override
  String cloudDisconnected(String drive) {
    return '$drive disconnesso';
  }

  @override
  String get cloudBrowse => 'Sfoglia';

  @override
  String get cloudUploadFromLibrary => 'Carica un file';

  @override
  String get cloudFromDrive => 'Da cloud';

  @override
  String get cloudSaveTo => 'Salva su cloud';

  @override
  String get cloudPickDrive => 'Scegli un servizio';

  @override
  String get cloudNoDrives => 'Nessun servizio cloud ancora connesso.';

  @override
  String cloudSearchHint(String drive) {
    return 'Cerca in $drive';
  }

  @override
  String get cloudSupportedOnly => 'Solo PDF, Office e immagini';

  @override
  String get cloudEmptyFolder => 'Qui non c’è niente';

  @override
  String get cloudEmptyFolderBody => 'Questa cartella non contiene file che PDF NOVA può aprire.';

  @override
  String cloudDownloading(String name) {
    return 'Download di $name';
  }

  @override
  String cloudUploading(String name) {
    return 'Caricamento di $name';
  }

  @override
  String cloudImported(String name) {
    return '$name aggiunto alla libreria';
  }

  @override
  String get cloudSaveHere => 'Salva qui';

  @override
  String get cloudPickLibrary => 'Apri una raccolta documenti per salvarvi';

  @override
  String cloudSavedTo(String drive) {
    return 'Salvato su $drive';
  }

  @override
  String cloudConflictTitle(String name) {
    return '«$name» esiste già';
  }

  @override
  String get cloudConflictBody => 'In questa cartella c’è già un file con questo nome.';

  @override
  String get cloudKeepBoth => 'Mantieni entrambi';

  @override
  String get cloudReplace => 'Sostituisci';

  @override
  String get cloudRootFiles => 'I miei file';

  @override
  String get cloudRootSites => 'Siti';

  @override
  String get cloudLoadMore => 'Carica altro';

  @override
  String get cloudCancelled => 'Annullato. Nulla è stato modificato.';

  @override
  String get cloudErrAuth => 'L’accesso è scaduto. Riconnettiti per continuare.';

  @override
  String get cloudErrOffline => 'Sei offline o la modalità offline è attiva. Non è stato inviato nulla.';

  @override
  String get cloudErrRate => 'Il servizio è occupato. Riprova tra poco.';

  @override
  String get cloudErrNotFound => 'Questo elemento non esiste più.';

  @override
  String get cloudErrScope => 'PDF NOVA non ha l’autorizzazione. Riconnettiti e consenti l’accesso.';

  @override
  String get cloudErrUnknown => 'Qualcosa è andato storto con il cloud. Riprova.';

  @override
  String get accountTitle => 'Account PDF NOVA';

  @override
  String get accountOptionalBody => 'Facoltativo. Tutti gli strumenti locali funzionano senza account. Accedi per mantenere Pro e le preferenze su tutti i dispositivi.';

  @override
  String get accountSignIn => 'Accedi';

  @override
  String get accountCreate => 'Crea account';

  @override
  String get accountContinueWithout => 'Continua senza account';

  @override
  String get accountConfigRequired => 'Configurazione richiesta';

  @override
  String get accountConfigRequiredBody => 'Gli account non sono configurati in questa versione di PDF NOVA. Tutti gli strumenti locali continuano a funzionare senza.';

  @override
  String get accountProfile => 'Profilo';

  @override
  String get accountEmailUnverified => 'E-mail non verificata';

  @override
  String get accountResendVerification => 'Invia di nuovo l’e-mail di verifica';

  @override
  String get accountVerificationSent => 'E-mail di verifica inviata';

  @override
  String get accountSubscription => 'Abbonamento';

  @override
  String get accountPlanPro => 'PDF NOVA Pro';

  @override
  String get accountPlanFree => 'Piano gratuito';

  @override
  String get accountProFromAccount => 'Pro ripristinato dal tuo account';

  @override
  String get accountManage => 'Gestisci';

  @override
  String get accountCloudDrives => 'Cloud collegati';

  @override
  String get accountSync => 'Sincronizzazione';

  @override
  String get accountSyncBody => 'Vault Sync con crittografia end-to-end';

  @override
  String get accountSecurity => 'Sicurezza';

  @override
  String get accountSignOut => 'Esci';

  @override
  String get accountSignedOut => 'Disconnesso. Gli strumenti locali continuano a funzionare.';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountName => 'Nome (facoltativo)';

  @override
  String get accountShowPassword => 'Mostra password';

  @override
  String get accountForgotPassword => 'Password dimenticata?';

  @override
  String accountResetSent(String email) {
    return 'Se esiste un account per $email, riceverai un link per reimpostarla.';
  }

  @override
  String get accountOr => 'oppure';

  @override
  String get accountContinueGoogle => 'Continua con Google';

  @override
  String get accountContinueMicrosoft => 'Continua con Microsoft';

  @override
  String get accountNoAccount => 'Non hai un account? Creane uno';

  @override
  String get accountHaveAccount => 'Hai già un account? Accedi';

  @override
  String get accountCreated => 'Account creato. Controlla la posta per verificare l’e-mail.';

  @override
  String get accountPasswordRule => 'Almeno 8 caratteri';

  @override
  String get accountEmailInvalidField => 'Inserisci un indirizzo e-mail valido';

  @override
  String get accountErrWrongPassword => 'E-mail o password errata.';

  @override
  String get accountErrEmailInUse => 'Esiste già un account con questa e-mail.';

  @override
  String get accountErrWeakPassword => 'Questa password è troppo debole. Usa almeno 8 caratteri.';

  @override
  String get accountErrInvalidEmail => 'Questo indirizzo e-mail non è valido.';

  @override
  String get accountErrNetwork => 'Nessuna connessione. Controlla la rete e riprova.';

  @override
  String get accountErrCancelled => 'Accesso annullato.';

  @override
  String get accountErrExpired => 'Autenticazione scaduta. Accedi di nuovo per continuare.';

  @override
  String get accountErrNotEnabled => 'Non abilitato per questa app.';

  @override
  String get accountErrDifferentProvider => 'Questa e-mail usa già un altro metodo di accesso. Accedi prima con quello.';

  @override
  String get accountErrTooMany => 'Troppi tentativi. Riprova più tardi.';

  @override
  String get accountErrUnknown => 'Qualcosa è andato storto. Riprova.';

  @override
  String get accountChangePassword => 'Cambia password';

  @override
  String get accountChangePasswordBody => 'Esce anche dagli altri dispositivi.';

  @override
  String get accountCurrentPassword => 'Password attuale';

  @override
  String get accountNewPassword => 'Nuova password';

  @override
  String get accountPasswordChanged => 'Password modificata';

  @override
  String get accountSendReset => 'Invia e-mail di reimpostazione';

  @override
  String get accountDelete => 'Elimina account';

  @override
  String get accountDeleteBody => 'Elimina l’account PDF NOVA e le impostazioni sincronizzate. I file su questo dispositivo e gli acquisti Play restano.';

  @override
  String get accountDeleteReauth => 'Ti verrà chiesto di accedere di nuovo per confermare.';

  @override
  String get accountDeleted => 'Account eliminato';

  @override
  String get accountSigningIn => 'Accesso in corso…';

  @override
  String get accountServerUnreachable => 'Impossibile raggiungere il server PDF NOVA. Il tuo account funziona comunque su questo dispositivo.';

  @override
  String get accountSignInRequired => 'Accedi per usare questa funzione.';

  @override
  String get vaultSignedOut => 'Accesso necessario';

  @override
  String get vaultSignInTitle => 'Accedi per usare Vault Sync';

  @override
  String get vaultSignInBody =>
      'Vault Sync funziona con il tuo account PDF NOVA. I documenti vengono cifrati su questo dispositivo prima del caricamento e i file di questo dispositivo restano dove sono.';

  @override
  String get vaultWrongAccount => 'Questa cassaforte appartiene a un altro account PDF NOVA. Accedi con quell’account oppure disattiva Vault Sync su questo dispositivo.';

  @override
  String get vaultLimitReached => 'Questo account ha già 3 casseforti. Eliminane una da un dispositivo che lo usa, poi riprova.';

  @override
  String get vaultPausedOffline => 'La modalità offline è attiva: Vault Sync è in pausa e le tue modifiche attendono su questo dispositivo.';

  @override
  String get accountEditName => 'Modifica nome';

  @override
  String get accountNameSaved => 'Nome aggiornato';

  @override
  String get accountDeleteLocal => 'Su questo dispositivo, Vault Sync viene disattivato e gli archivi cloud collegati vengono disconnessi. I tuoi documenti restano su questo dispositivo.';

  @override
  String get cloudErrTimeout => 'L’archivio cloud non ha risposto in tempo. Controlla la connessione e riprova.';

  @override
  String get editLongPressMore => 'Tieni premuto per selezionarne altri';

  @override
  String get toolStalled => 'Stava impiegando troppo tempo ed è stato interrotto. Il file originale non è stato modificato. Riprova, oppure con meno pagine.';

  @override
  String get scanPartlySearchableTitle => 'Alcune pagine non sono ricercabili';

  @override
  String scanOcrPartly(String pages) {
    return 'Non è stato possibile verificare il testo letto a pagina $pages (ad esempio una scrittura a mano), quindi non è stato aggiunto. Le altre pagine sono ricercabili.';
  }

  @override
  String get accountCheckVerification => 'Aggiorna lo stato di verifica';

  @override
  String get accountStillUnverified => 'Non ancora verificata. Apri il link nell’e-mail e riprova.';

  @override
  String get accountNowVerified => 'E-mail verificata';

  @override
  String accountResendWait(int seconds) {
    return 'Potrai inviare un’altra e-mail tra $seconds s';
  }

  @override
  String get accountContinueFacebook => 'Continua con Facebook';

  @override
  String get accountContinueEmail => 'Continua con l’e-mail';

  @override
  String get filesShowMore => 'Mostra altro';

  @override
  String redactAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count aree', one: '1 area');
    return '$_temp0';
  }

  @override
  String get redactHowTo => 'Trascina per segnare il contenuto. Tocca un riquadro per spostarlo, ridimensionarlo o eliminarlo.';

  @override
  String get redactConfirmTitle => 'Rimuovere definitivamente il contenuto segnato?';

  @override
  String get redactConfirmBody => 'Non si può annullare dopo il salvataggio del nuovo PDF.';

  @override
  String get redactConfirmAction => 'Oscura definitivamente';

  @override
  String get redactColor => 'Colore di oscuramento';

  @override
  String get redactConfirmApplyTitle => 'Applicare l’oscuramento?';

  @override
  String get redactConfirmMessage => 'L’oscuramento rimuove definitivamente il contenuto selezionato e non può essere annullato dopo il salvataggio.';

  @override
  String get redactConfirmApply => 'Applica oscuramento';

  @override
  String get signNotDigitalShort => 'Firma immagine · senza certificato';

  @override
  String get signSaveToVault => 'Salva nel vault';

  @override
  String get signAddDate => 'Aggiungi data';

  @override
  String get convertUploadPdf => 'Scegli / carica PDF';

  @override
  String get convertChooseWord => 'Scegli documento Word';

  @override
  String get toolExcelToPdf => 'Excel in PDF';

  @override
  String get toolExcelToPdfSub => 'Fogli di calcolo in PDF su questo telefono';

  @override
  String get convertChooseExcel => 'Scegli foglio Excel';

  @override
  String get docFocusEnter => 'Schermo intero';

  @override
  String get docFocusExit => 'Esci da schermo intero';

  @override
  String get aiAdsTitle => 'Sblocca questa azione IA';

  @override
  String get aiAdsBody => 'Piano gratuito: ogni azione IA si sblocca dopo due brevi annunci. PDF NOVA Pro: tutti gli strumenti IA, senza annunci.';

  @override
  String aiAdsStep(int current, int total) {
    return 'Annuncio $current di $total';
  }

  @override
  String get aiAdsWatch => 'Guarda l’annuncio';

  @override
  String get aiAdsDismissedBody => 'L’annuncio è stato chiuso prima della fine, quindi nulla è stato inviato a PDF NOVA AI. Il testo che hai scritto resta.';

  @override
  String get aiAdsUnavailableBody =>
      'Al momento non è stato possibile caricare un annuncio, quindi nulla è stato inviato. Il testo che hai scritto resta. Riprova, o passa a Pro per l’IA senza annunci.';

  @override
  String get aiProOnlyTitle => 'Chiedi al PDF e lo studio IA sono Pro';

  @override
  String get aiProOnlyBody =>
      'PDF NOVA Pro include Chiedi al PDF e gli strumenti di studio IA, senza annunci. Nel piano gratuito, gli altri strumenti IA (riassunti, attività, traduzione) si sbloccano dopo due brevi annunci.';

  @override
  String get proRowAiPro => 'Chiedi al PDF e studio IA';

  @override
  String get proCellAiAds => '2 annunci ciascuna';

  @override
  String get settingsQuickBar => 'Notifica azioni rapide';

  @override
  String get settingsQuickBarSub => 'Scansiona, modifica, firma, chiedi all’IA';

  @override
  String get quickBarDenied => 'Consenti le notifiche di PDF NOVA per mostrare le azioni rapide.';

  @override
  String scanObjectsFound(String objects) {
    return 'Sulla pagina: $objects';
  }

  @override
  String scanObjectsRemoved(String objects) {
    return 'Rimosso dalla pagina: $objects';
  }

  @override
  String get scanObjectsRemove => 'Rimuovi';

  @override
  String get scanObjectFinger => 'Dito';

  @override
  String get scanObjectPen => 'Penna';

  @override
  String get scanObjectClip => 'Graffetta';

  @override
  String get errProNotVerified => 'PDF NOVA non è riuscito a confermare il tuo piano Pro con Google Play. Controlla la connessione o ripristina l’acquisto, poi riprova.';

  @override
  String get premiumLapsedEnded => 'Il tuo piano Pro è terminato (scaduto, annullato o rimborsato in Google Play). I tuoi documenti restano intatti; tornano pubblicità e limiti.';

  @override
  String get premiumLapsedUnconfirmed => 'Pro è in pausa: Google Play non conferma il tuo piano da più di 14 giorni. Connettiti a internet e riapri PDF NOVA, oppure ripristina l’acquisto.';

  @override
  String get premiumAwaitingPayment => 'Pagamento in sospeso: Pro si attiva appena Google Play lo conferma, anche se chiudi l’app.';

  @override
  String premiumOfflineGrace(String checked, String until) {
    return 'Ultima conferma di Google Play il $checked. Senza connessione, Pro resta attivo fino al $until.';
  }

  @override
  String get myDesigns => 'I miei design';

  @override
  String get myDesignsSub => 'La tua carta intestata o il tuo sfondo (PDF, immagine o Word), usati come un modello';

  @override
  String get myDesignsImport => 'Importa design';

  @override
  String get myDesignsImported => 'Design aggiunto a I miei design';

  @override
  String get myDesignsEmpty => 'Nessun design per ora';

  @override
  String get myDesignsEmptyBody => 'Importa un PDF, un’immagine (PNG, JPEG) o un documento Word. Resta su questo telefono e diventa lo sfondo di nuovi documenti o la carta intestata dei tuoi PDF.';

  @override
  String get myDesignsProTitle => 'I miei design sono Pro';

  @override
  String get myDesignsProBody => 'Con PDF NOVA Pro importi la tua carta intestata o il tuo sfondo e li usi come un modello integrato. I modelli gratuiti restano disponibili.';

  @override
  String get myDesignsUseAs => 'Crea un documento con questo design';

  @override
  String get myDesignsRenameTitle => 'Rinomina design';

  @override
  String get myDesignsNameHint => 'Nome del design';

  @override
  String get myDesignsDeleteTitle => 'Eliminare questo design?';

  @override
  String myDesignsDeleteBody(String name) {
    return '«$name» verrà rimosso da I miei design. I documenti già creati con esso non cambiano.';
  }

  @override
  String get letterheadMyDesignSub => 'Un design salvato in I miei design, posto dietro ogni pagina';

  @override
  String get settingsCloudOffInOffline => 'Disattivato in modalità offline';

  @override
  String get settingsCertSignSub => 'I tuoi certificati .p12 / .pfx';

  @override
  String rewardOfferDocs(int count) {
    return 'Guarda un annuncio per sbloccare altre $count operazioni sui documenti';
  }

  @override
  String rewardDocsUnlocked(int count) {
    return '$count operazioni sui documenti sbloccate';
  }

  @override
  String get aiAdsUnlocked => 'Accesso all’IA sbloccato';

  @override
  String get rewardOffline => 'Per sbloccare questa operazione è necessaria una connessione Internet.';

  @override
  String get rewardAdNotNow => 'Nessun annuncio disponibile al momento.';

  @override
  String get rewardVerifying => 'Stiamo ancora verificando il tuo annuncio. Riprova tra un attimo: non dovrai guardarlo di nuovo.';

  @override
  String get rewardCheckAgain => 'Verifica di nuovo';

  @override
  String get rewardRejected => 'Non è stato possibile verificare questo annuncio, quindi non è stato sbloccato nulla.';

  @override
  String get settingsSecAccount => 'Account e piano';

  @override
  String get settingsSecAppearance => 'Aspetto';

  @override
  String get settingsSecDocuments => 'Documenti e visualizzatore';

  @override
  String get settingsSecScan => 'Scansione e OCR';

  @override
  String get settingsSecStorage => 'Archiviazione';

  @override
  String get settingsSecNotifications => 'Notifiche e azioni rapide';

  @override
  String get settingsSecAbout => 'Informazioni';

  @override
  String get settingsAccountOptionalSub => 'Facoltativo. Gli strumenti locali non ne hanno bisogno.';

  @override
  String get settingsManageAccount => 'Gestisci account';

  @override
  String get settingsConnectedAccount => 'Account collegato';

  @override
  String get settingsQuickBarBlocked => 'Le notifiche sono bloccate per PDF NOVA.';

  @override
  String get premiumRestoreFailed => 'Impossibile ripristinare gli acquisti. Riprova.';

  @override
  String get fontLibSearch => 'Cerca font…';

  @override
  String get fontLibDocument => 'Font del documento';

  @override
  String get fontLibRecent => 'Usati di recente';

  @override
  String get fontLibSans => 'Sans serif';

  @override
  String get fontLibSerif => 'Serif';

  @override
  String get fontLibMono => 'Monospaziato';

  @override
  String get fontLibArabic => 'Arabo';

  @override
  String get fontLibDisplay => 'Decorativi / scrittura a mano';

  @override
  String get fontLibCustom => 'Personalizzati';

  @override
  String get fontLibImport => 'Importa font';

  @override
  String fontLibCompatible(String fonts) {
    return 'Compatibile con $fonts (stesse larghezze)';
  }

  @override
  String fontLibSimilar(String fonts) {
    return 'Simile a $fonts';
  }

  @override
  String get fontLibDownload => 'Si scarica al primo utilizzo';

  @override
  String fontLibOffline(String family) {
    return '$family non è ancora stato scaricato e non c\'è connessione. Collegati una volta per usarlo; poi resterà disponibile offline.';
  }

  @override
  String fontLibIntegrity(String family) {
    return 'Impossibile verificare $family, quindi non è stato usato. Riprova.';
  }

  @override
  String fontLibImported(String family) {
    return 'Font aggiunto: $family';
  }

  @override
  String get fontLibImportTooLarge => 'Questo file di font supera i 15 MB.';

  @override
  String get fontLibImportInvalid => 'Questo file non è un font TTF o OTF valido.';

  @override
  String get fontLibImportCollection => 'Le raccolte di font (.ttc) non sono supportate. Scegli un singolo file TTF o OTF.';

  @override
  String get fontLibImportRestricted => 'La licenza di questo font non consente di incorporarlo nei documenti.';

  @override
  String get fontLibNoResults => 'Nessun font trovato';

  @override
  String get fontLibMedium => 'Medio';

  @override
  String get fontLibSemiBold => 'Semigrassetto';

  @override
  String get fontLibExtraBold => 'Extra grassetto';

  @override
  String get bgIce => 'Blu ghiaccio';

  @override
  String get bgIvory => 'Avorio caldo';

  @override
  String get bgBeige => 'Beige tenue';

  @override
  String get bgSage => 'Salvia';

  @override
  String get bgGray => 'Grigio chiaro';

  @override
  String get accentBurgundy => 'Bordeaux';

  @override
  String get accentCoral => 'Corallo';

  @override
  String get accentCyan => 'Ciano';

  @override
  String get accentTeal => 'Verde acqua';

  @override
  String get accentAmber => 'Ambra';

  @override
  String get accentGraphite => 'Grafite';

  @override
  String get colorMore => 'Altri colori';

  @override
  String get colorCustom => 'Personalizzato';

  @override
  String get colorHue => 'Tonalità';

  @override
  String get colorSaturation => 'Saturazione';

  @override
  String get colorLightness => 'Luminosità';

  @override
  String get scanUseGoogle => 'Passa allo scanner di Google';

  @override
  String get scanSwitchingToGoogle => 'Oggetto rilevato · apertura dello scanner di Google';

  @override
  String get scanGoogleUnavailable => 'Lo scanner di Google non è disponibile su questo telefono. Continua a scansionare con PDF NOVA.';

  @override
  String get translateLayoutOnSub => 'Una copia di questo PDF con la traduzione al posto del testo: stessi caratteri, colori e posizioni. Su questo telefono; le pagine scansionate restano come sono.';

  @override
  String get translateLayoutNeeds => 'Per un PDF tradotto su questo telefono: scegli Sul dispositivo e un intervallo di pagine o l’intero documento.';

  @override
  String get translateLayoutNoText => 'Niente da tradurre sul posto: queste pagine sono scansioni. Disattiva «Mantieni il layout esatto» per tradurre il testo riconosciuto.';

  @override
  String translateLayoutScansKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagine scansionate restano come sono', one: '1 pagina scansionata resta com’è');
    return '$_temp0';
  }

  @override
  String translateLayoutKeptOriginal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaggi non sono stati scritti e restano nella lingua originale',
      one: '1 passaggio non è stato scritto e resta nella lingua originale',
    );
    return '$_temp0';
  }

  @override
  String get scanEraser => 'Gomma magica';

  @override
  String get scanEraserHint => 'Dipingi sopra un dito, una macchia, un timbro o una scrittura a mano: lo sostituisce la carta intorno.';

  @override
  String get scanEraserBrush => 'Dimensione pennello';

  @override
  String get scanEraserUndo => 'Annulla';

  @override
  String get scanEraserClear => 'Cancella tutto';

  @override
  String get scanEraserApply => 'Cancella';

  @override
  String get scanEraserNothing => 'Prima dipingi sopra ciò che vuoi rimuovere.';

  @override
  String get translateOnDeviceAbout =>
      'Tradotto su questo telefono: non viene inviato nulla e funziona offline. Ogni lingua richiede il suo modello (circa 30 MB, scaricato una volta, eliminabile in Gestisci modelli). Necessario per «Mantieni il layout esatto».';

  @override
  String get translateCloudAbout =>
      'Il testo scelto viene inviato al servizio di IA di PDF NOVA, tradotto e restituito; non viene conservato nulla. Migliore per testi lunghi, legali o tecnici, con registri (legale, business, accademico, tecnico) e blocco del glossario. Serve una connessione Internet.';
}
