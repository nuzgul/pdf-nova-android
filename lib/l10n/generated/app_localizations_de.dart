// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'PDF NOVA';

  @override
  String get tagline => 'Alles, was du für deine Dokumente brauchst.';

  @override
  String get navHome => 'Start';

  @override
  String get navFiles => 'Dateien';

  @override
  String get navTools => 'Werkzeuge';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonOpen => 'Öffnen';

  @override
  String get commonShare => 'Teilen';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonRename => 'Umbenennen';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonApply => 'Anwenden';

  @override
  String get commonCopy => 'Kopieren';

  @override
  String get commonCopied => 'In die Zwischenablage kopiert';

  @override
  String get commonSeeAll => 'Alle anzeigen';

  @override
  String get commonManage => 'Verwalten';

  @override
  String get commonSearch => 'Suchen';

  @override
  String get commonNext => 'Weiter';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonUndo => 'Rückgängig';

  @override
  String get commonRedo => 'Wiederholen';

  @override
  String get commonSaveToDevice => 'Auf dem Gerät speichern';

  @override
  String get commonSavedToDevice => 'Auf deinem Gerät gespeichert';

  @override
  String get commonAllPages => 'Alle Seiten';

  @override
  String commonPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten', one: '1 Seite');
    return '$_temp0';
  }

  @override
  String commonPageOf(int page, int total) {
    return 'Seite $page von $total';
  }

  @override
  String get commonNotAvailable => 'Noch nicht verfügbar';

  @override
  String get commonRequiresNetwork => 'Internet erforderlich';

  @override
  String get commonOnDevice => 'Auf dem Gerät';

  @override
  String get commonLearnMore => 'Mehr erfahren';

  @override
  String get commonYes => 'Ja';

  @override
  String get commonNo => 'Nein';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonSelectDocument => 'Dokument auswählen';

  @override
  String get commonImportFromDevice => 'Vom Gerät importieren';

  @override
  String get commonNoDocumentsYet => 'Noch keine Dokumente in deiner Bibliothek';

  @override
  String commonFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ausgewählt', one: '1 ausgewählt');
    return '$_temp0';
  }

  @override
  String get profileTooltip => 'Dein PDF NOVA';

  @override
  String get profileTitle => 'Dein PDF NOVA';

  @override
  String get profilePlanFree => 'Kostenloser Tarif';

  @override
  String get profilePlanPremium => 'PDF NOVA Pro';

  @override
  String profileCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Noch $count kostenlose Vorgänge', one: 'Noch 1 kostenloser Vorgang', zero: 'Keine kostenlosen Vorgänge mehr');
    return '$_temp0';
  }

  @override
  String get profileNoAccount => 'Kein Konto nötig. Deine Dokumente bleiben auf diesem Gerät, außer du wählst eine Cloud-Funktion.';

  @override
  String get homeSearchHint => 'Dokumente, Werkzeuge, Scans suchen...';

  @override
  String get homeQuickActions => 'Schnellaktionen';

  @override
  String get homeOnDevice => 'Auf dem Gerät';

  @override
  String get qaScan => 'Scannen';

  @override
  String get qaOpenPdf => 'PDF öffnen';

  @override
  String get qaSign => 'Signieren';

  @override
  String get qaEdit => 'PDF bearbeiten';

  @override
  String get homeAskTitle => 'Frag dein PDF';

  @override
  String get homeAskBody => 'Fasse komplexe Dateien zusammen, finde Klauseln oder stelle Fragen zu jedem Dokument.';

  @override
  String get homeAskActions => 'Aufgaben finden';

  @override
  String get homeRecent => 'Zuletzt verwendete Dokumente';

  @override
  String get homePopularTools => 'Beliebte Werkzeuge';

  @override
  String get homeUtilitySuite => 'Werkzeugkasten';

  @override
  String get homeStorageTitle => 'PDF NOVA-Bibliothek';

  @override
  String homeStorageUsed(String size) {
    return '$size auf diesem Gerät belegt';
  }

  @override
  String get homeEmptyTitle => 'Dein Arbeitsbereich ist bereit';

  @override
  String get homeEmptyBody => 'Öffne ein PDF oder scanne dein erstes Dokument. Alles bleibt auf diesem Gerät.';

  @override
  String get filesTitle => 'Dateien';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Dateien', one: '1 Datei');
    return '$_temp0';
  }

  @override
  String get filesSearchHint => 'Dateien, Ordner, Tags durchsuchen…';

  @override
  String filesDeviceStorage(String free) {
    return 'Gerätespeicher ($free frei)';
  }

  @override
  String get filesLocalOnly => 'Nur lokal';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterPdfs => 'PDFs';

  @override
  String get filterScans => 'Scans';

  @override
  String get filterConverted => 'Konvertiert';

  @override
  String get filterSigned => 'Signiert';

  @override
  String get filterFavorites => 'Favoriten';

  @override
  String get filesQuickFolders => 'Schnellordner';

  @override
  String get filesNewFolder => 'Neuer Ordner';

  @override
  String get filesFolderName => 'Ordnername';

  @override
  String filesFolderFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Dateien', one: '1 Datei', zero: 'Leer');
    return '$_temp0';
  }

  @override
  String get filesRecentDocuments => 'Zuletzt verwendete Dokumente';

  @override
  String get filesAddDocument => 'Dokument hinzufügen';

  @override
  String get filesListView => 'Listenansicht';

  @override
  String get filesGridView => 'Rasteransicht';

  @override
  String get filesSort => 'Sortieren';

  @override
  String get sortRecent => 'Zuletzt geöffnet';

  @override
  String get sortOldest => 'Älteste';

  @override
  String get sortNameAz => 'Name A–Z';

  @override
  String get sortNameZa => 'Name Z–A';

  @override
  String get sortLargest => 'Größte';

  @override
  String get sortSmallest => 'Kleinste';

  @override
  String get filesEmptyTitle => 'Noch keine Dateien';

  @override
  String get filesEmptyBody => 'Importiere ein PDF von deinem Gerät oder scanne ein Dokument, um loszulegen.';

  @override
  String get filesNoResultsTitle => 'Keine Treffer';

  @override
  String filesNoResultsBody(String query) {
    return 'Nichts passt zu „$query“. Versuche einen anderen Namen, Tag oder eine andere Kategorie.';
  }

  @override
  String get filesAllFolders => 'Alle Dateien';

  @override
  String get filesDeleteFolder => 'Ordner löschen';

  @override
  String get filesDeleteFolderBody => 'Der Ordner wird entfernt. Die Dokumente darin bleiben in deiner Bibliothek.';

  @override
  String get docActionOpen => 'Öffnen';

  @override
  String get docActionRename => 'Umbenennen';

  @override
  String get docActionFavorite => 'Zu Favoriten hinzufügen';

  @override
  String get docActionUnfavorite => 'Aus Favoriten entfernen';

  @override
  String get docActionShare => 'Teilen';

  @override
  String get docActionDuplicate => 'Duplizieren';

  @override
  String get docActionMove => 'In Ordner verschieben';

  @override
  String get docActionTags => 'Kategorie & Tags';

  @override
  String get docActionDetails => 'Details';

  @override
  String get docActionDelete => 'Löschen';

  @override
  String get docActionSaveToDevice => 'Kopie auf dem Gerät speichern';

  @override
  String get docRenameTitle => 'Dokument umbenennen';

  @override
  String get docRenameHint => 'Dokumentname';

  @override
  String get docDeleteTitle => 'Dieses Dokument löschen?';

  @override
  String docDeleteBody(String name) {
    return '„$name“ wird dauerhaft aus PDF NOVA entfernt. Anderswo gespeicherte Kopien sind nicht betroffen.';
  }

  @override
  String get docMoveTitle => 'In Ordner verschieben';

  @override
  String get docMoveNone => 'Kein Ordner';

  @override
  String get docDuplicated => 'Kopie erstellt';

  @override
  String get docDetailsTitle => 'Dokumentdetails';

  @override
  String get docDetailsName => 'Name';

  @override
  String get docDetailsSize => 'Größe';

  @override
  String get docDetailsPages => 'Seiten';

  @override
  String get docDetailsType => 'Typ';

  @override
  String get docDetailsCreated => 'Hinzugefügt';

  @override
  String get docDetailsModified => 'Geändert';

  @override
  String get docDetailsOpened => 'Zuletzt geöffnet';

  @override
  String get docDetailsSource => 'Quelle';

  @override
  String get docDetailsCategory => 'Kategorie';

  @override
  String get docDetailsTags => 'Tags';

  @override
  String get docDetailsLocation => 'Gespeichert in';

  @override
  String get docDetailsLocationValue => 'Private PDF NOVA-Bibliothek (dieses Gerät)';

  @override
  String get docTagsTitle => 'Kategorie & Tags';

  @override
  String get docTagsHint => 'Tags durch Kommas getrennt hinzufügen';

  @override
  String get docCategoryNone => 'Ohne Kategorie';

  @override
  String docCategorySuggested(String category) {
    return 'Vorschlag: $category';
  }

  @override
  String get tagEncrypted => 'Verschlüsselt';

  @override
  String get tagSigned => 'Signiert';

  @override
  String get tagOcr => 'OCR bereit';

  @override
  String get tagScanned => 'Gescannt';

  @override
  String get tagConverted => 'Konvertiert';

  @override
  String get tagEdited => 'Bearbeitet';

  @override
  String get categoryReceipts => 'Belege';

  @override
  String get categoryInvoices => 'Rechnungen';

  @override
  String get categoryContracts => 'Verträge';

  @override
  String get categoryIdDocuments => 'Ausweisdokumente';

  @override
  String get categorySchool => 'Schule';

  @override
  String get categoryWork => 'Arbeit';

  @override
  String get categoryForms => 'Formulare';

  @override
  String get categoryBooks => 'Bücher';

  @override
  String get categoryOther => 'Sonstiges';

  @override
  String get sourceImported => 'Importiert';

  @override
  String get sourceScan => 'Scan';

  @override
  String get sourceConverted => 'Konvertiert';

  @override
  String get sourceSigned => 'Signiert';

  @override
  String get sourceEdited => 'Bearbeitet';

  @override
  String get sourceMerged => 'Zusammengefügt';

  @override
  String get sourceSplit => 'Geteilt';

  @override
  String get sourceCompressed => 'Komprimiert';

  @override
  String get sourceOcr => 'OCR';

  @override
  String get sourceRedacted => 'Geschwärzt';

  @override
  String get sourceProtected => 'Geschützt';

  @override
  String get toolsTitle => 'Alle Werkzeuge';

  @override
  String toolsSubtitle(int count) {
    return '$count Dokumentwerkzeuge, offline zuerst';
  }

  @override
  String get toolsProFree => 'PRO & KOSTENLOS';

  @override
  String get toolsSearchHint => 'Werkzeuge suchen (z. B. komprimieren, signieren, OCR)';

  @override
  String toolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count WERKZEUGE', one: '1 WERKZEUG');
    return '$_temp0';
  }

  @override
  String get toolsNoResults => 'Kein Werkzeug passt zu deiner Suche';

  @override
  String get toolsRecent => 'Zuletzt verwendet';

  @override
  String get toolDisabledNeedsBackend => 'Erfordert den PDF NOVA-Cloud-Dienst (nicht eingerichtet)';

  @override
  String get toolDisabledNotReady => 'Demnächst';

  @override
  String get catRead => 'Lesen';

  @override
  String get catCreate => 'Erstellen & erfassen';

  @override
  String get catEdit => 'Bearbeiten & markieren';

  @override
  String get catSign => 'Signieren & ausfüllen';

  @override
  String get catOrganize => 'Seiten organisieren';

  @override
  String get catOptimize => 'Optimieren & reparieren';

  @override
  String get catConvert => 'Dateikonvertierung';

  @override
  String get catSecurity => 'Datenschutz & Sicherheit';

  @override
  String get catDesign => 'Dokumentgestaltung';

  @override
  String get catSmart => 'KI & OCR';

  @override
  String get chipAll => 'Alle';

  @override
  String get chipCreate => 'Erstellen';

  @override
  String get chipEdit => 'Bearbeiten';

  @override
  String get chipConvert => 'Konvertieren';

  @override
  String get chipOptimize => 'Optimieren';

  @override
  String get chipOrganize => 'Organisieren';

  @override
  String get chipSecurity => 'Sicherheit';

  @override
  String get chipSmart => 'Smart';

  @override
  String get toolReader => 'PDF-Reader';

  @override
  String get toolReaderSub => 'Jedes PDF öffnen und lesen';

  @override
  String get toolReadAloud => 'Vorlesen & Audio-Reader';

  @override
  String get toolReadAloudSub => 'PDF anhören oder als MP3 speichern';

  @override
  String get toolReadingMode => 'Lesemodus';

  @override
  String get toolReadingModeSub => 'Aufgeräumtes Lesen im Vollbild, mit Nachtmodus';

  @override
  String get toolScan => 'Als PDF scannen';

  @override
  String get toolScanSub => 'Mehrseitige Dokumente mit der Kamera scannen';

  @override
  String get toolHighSpeedScan => 'Schnellscan';

  @override
  String get toolHighSpeedScanSub => 'Einen Seitenstapel freihändig automatisch erfassen';

  @override
  String get toolIdScan => 'Ausweis scannen';

  @override
  String get toolIdScanSub => 'Beide Seiten eines Ausweises auf einer Seite';

  @override
  String get toolReceiptScan => 'Beleg scannen';

  @override
  String get toolReceiptScanSub => 'Belege erfassen und Summen auslesen';

  @override
  String get toolBookScan => 'Buch scannen';

  @override
  String get toolBookScanSub => 'Aufgeschlagene Bücher scannen und Doppelseiten teilen';

  @override
  String get toolImageToPdf => 'Bild zu PDF';

  @override
  String get toolImageToPdfSub => 'JPG, PNG, WEBP in PDF umwandeln';

  @override
  String get toolTextToPdf => 'Text zu PDF';

  @override
  String get toolTextToPdfSub => 'Text eintippen oder einfügen und als PDF speichern';

  @override
  String get toolWebToPdf => 'Webseite zu PDF';

  @override
  String get toolWebToPdfSub => 'Öffentliche Webseite als PDF speichern';

  @override
  String get toolEditText => 'PDF bearbeiten';

  @override
  String get toolEditTextSub => 'Text ändern, Text und Bilder hinzufügen';

  @override
  String get toolAnnotate => 'PDF kommentieren';

  @override
  String get toolAnnotateSub => 'Markieren, zeichnen, Notizen, Formen & Stempel';

  @override
  String get toolAddImage => 'Bild hinzufügen';

  @override
  String get toolAddImageSub => 'Bilder auf Seiten platzieren und skalieren';

  @override
  String get toolWhiteout => 'Abdecken';

  @override
  String get toolWhiteoutSub => 'Nur optisch abdecken (nicht sicher)';

  @override
  String get toolSign => 'PDF signieren';

  @override
  String get toolSignSub => 'Unterschrift zeichnen, tippen oder importieren';

  @override
  String get toolFillForms => 'Formulare ausfüllen';

  @override
  String get toolFillFormsSub => 'Interaktive PDF-Formulare ausfüllen';

  @override
  String get toolMerge => 'PDFs zusammenfügen';

  @override
  String get toolMergeSub => 'Mehrere PDFs zu einem kombinieren';

  @override
  String get toolSplit => 'PDF teilen';

  @override
  String get toolSplitSub => 'Nach Seiten oder Bereichen trennen';

  @override
  String get toolOrganize => 'Seiten organisieren';

  @override
  String get toolOrganizeSub => 'Neu anordnen, drehen, duplizieren oder löschen';

  @override
  String get toolExtractPages => 'Seiten extrahieren';

  @override
  String get toolExtractPagesSub => 'Ausgewählte Seiten in ein neues PDF exportieren';

  @override
  String get toolCompress => 'PDF komprimieren';

  @override
  String get toolCompressSub => 'Ein PDF für E-Mail und Upload verkleinern';

  @override
  String get toolFlatten => 'PDF reduzieren';

  @override
  String get toolFlattenSub => 'Kommentare und Formulare in die Seiten übernehmen';

  @override
  String get toolRepair => 'PDF reparieren & rekonstruieren';

  @override
  String get toolRepairSub => 'Beschädigte PDF reparieren';

  @override
  String get toolPdfToJpg => 'PDF zu JPG';

  @override
  String get toolPdfToJpgSub => 'Seiten als JPEG-Bilder exportieren';

  @override
  String get toolPdfToPng => 'PDF zu PNG';

  @override
  String get toolPdfToPngSub => 'Seiten als verlustfreie PNG-Bilder exportieren';

  @override
  String get toolPdfToText => 'PDF zu Text';

  @override
  String get toolPdfToTextSub => 'Textebene als TXT exportieren';

  @override
  String get toolOfficeToPdf => 'Office zu PDF';

  @override
  String get toolOfficeToPdfSub => 'Word, Excel und PowerPoint in PDF';

  @override
  String get toolPdfToOffice => 'PDF zu Office';

  @override
  String get toolPdfToOfficeSub => 'PDF in bearbeitbares Word, Excel oder PowerPoint';

  @override
  String get toolProtect => 'PDF schützen';

  @override
  String get toolProtectSub => 'Mit Passwort verschlüsseln (AES-256)';

  @override
  String get toolUnlock => 'PDF entsperren';

  @override
  String get toolUnlockSub => 'Schutz mit dem richtigen Passwort entfernen';

  @override
  String get toolRedact => 'PDF schwärzen';

  @override
  String get toolRedactSub => 'Sensible Inhalte dauerhaft entfernen';

  @override
  String get toolMetadata => 'Metadaten entfernen';

  @override
  String get toolMetadataSub => 'Dokumenteigenschaften ansehen oder entfernen';

  @override
  String get toolWatermark => 'Wasserzeichen';

  @override
  String get toolWatermarkSub => 'VERTRAULICH, ENTWURF oder eigenen Text hinzufügen';

  @override
  String get toolPageNumbers => 'Seitenzahlen';

  @override
  String get toolPageNumbersSub => 'Seitenzahlen an beliebiger Position';

  @override
  String get toolHeaderFooter => 'Kopf- & Fußzeile';

  @override
  String get toolHeaderFooterSub => 'Text, Logos, Datum und Seitenzahlen';

  @override
  String get toolStamp => 'Stempel';

  @override
  String get toolStampSub => 'Stempel wie Genehmigt, Entwurf oder eigene';

  @override
  String get toolOcr => 'OCR-Text';

  @override
  String get toolOcrSub => 'Bearbeitbaren Text aus Scans gewinnen';

  @override
  String get toolSearchable => 'Durchsuchbares PDF';

  @override
  String get toolSearchableSub => 'Gescannte Seiten durchsuchbar und kopierbar machen';

  @override
  String get toolTranslate => 'Übersetzen';

  @override
  String get toolTranslateSub => 'Den Text eines PDFs in eine andere Sprache übersetzen';

  @override
  String get toolAskPdf => 'PDF fragen';

  @override
  String get toolAskPdfSub => 'Antworten mit Seitenangaben';

  @override
  String get toolSummarize => 'PDF zusammenfassen';

  @override
  String get toolSummarizeSub => 'Kernpunkte, Daten und Beträge mit Seiten';

  @override
  String get toolCompare => 'PDFs vergleichen';

  @override
  String get toolCompareSub => 'Zwei PDFs vergleichen und Änderungen sehen';

  @override
  String get toolExtractTables => 'Tabellen extrahieren';

  @override
  String get toolExtractTablesSub => 'Die Tabellen eines PDFs als CSV exportieren';

  @override
  String get toolStudy => 'KI-Lernwerkzeuge';

  @override
  String get toolStudySub => 'Notizen, Karteikarten und Quiz aus einem PDF';

  @override
  String get toolMultiAi => 'Mehrere PDFs fragen';

  @override
  String get toolMultiAiSub => 'Eine Frage zu mehreren PDFs stellen';

  @override
  String get toolReceiptExtract => 'Belegdaten auslesen';

  @override
  String get toolReceiptExtractSub => 'Händler, Datum, Summe und Steuer als CSV';

  @override
  String get badgeHd => 'HD';

  @override
  String get badgeEsign => 'E-SIGNATUR';

  @override
  String get badgeOnDevice => 'Auf dem Gerät';

  @override
  String get badgeAes => 'AES-256';

  @override
  String get badgeAi => 'KI-Copilot';

  @override
  String get badgeCloud => 'Cloud';

  @override
  String get badgeNew => 'NEU';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsSubtitle => 'Präferenzen, Datenschutz und Verarbeitung auf dem Gerät';

  @override
  String get settingsPlanFree => 'Kostenlos';

  @override
  String get settingsPlanPro => 'Pro-Mitglied';

  @override
  String get settingsStatDocs => 'Dokumente';

  @override
  String get settingsStatExports => 'Exporte';

  @override
  String get settingsStatCloud => 'Cloud-Uploads';

  @override
  String get settingsStatCloudValue => 'Aus';

  @override
  String get settingsStatCloudOn => 'Nach Zustimmung';

  @override
  String get settingsUpgrade => 'Upgrade';

  @override
  String get settingsManage => 'Verwalten';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsTheme => 'Design der Oberfläche';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsDocuments => 'Dokumente & Konvertierung';

  @override
  String get settingsViewerMode => 'Standard-Ansichtsmodus';

  @override
  String get viewerContinuous => 'Fortlaufend scrollen';

  @override
  String get viewerHorizontal => 'Horizontale Seiten';

  @override
  String get viewerSingle => 'Einzelseite';

  @override
  String get settingsSaveLocation => 'Standard-Speicherort';

  @override
  String get settingsScanQuality => 'Scanqualität';

  @override
  String get scanQualityStandard => 'Standard (150 DPI)';

  @override
  String get scanQualityHigh => 'Hoch (200 DPI)';

  @override
  String get scanQualityMax => 'Super HD (300 DPI)';

  @override
  String get settingsCompression => 'Standard-PDF-Komprimierung';

  @override
  String get compressionLight => 'Leicht';

  @override
  String get compressionBalanced => 'Ausgewogen';

  @override
  String get compressionMaximum => 'Maximal';

  @override
  String get settingsOcrLanguage => 'OCR-Sprache';

  @override
  String get ocrAuto => 'Automatisch';

  @override
  String get langEnglish => 'Englisch';

  @override
  String get langFrench => 'Französisch';

  @override
  String get langArabic => 'Arabisch';

  @override
  String get langSpanish => 'Spanisch';

  @override
  String get langGerman => 'Deutsch';

  @override
  String get langItalian => 'Italienisch';

  @override
  String get settingsPrivacy => 'Datenschutz & Verarbeitung';

  @override
  String get settingsLocalFirst => 'Lokal zuerst';

  @override
  String get settingsCloudProcessing => 'Cloud-Verarbeitung';

  @override
  String get settingsCloudProcessingSub => 'Vor jeder KI- oder Cloud-Aufgabe fragen';

  @override
  String get settingsCloudNote => 'Verarbeitung auf diesem Gerät. Inhalte gehen nur an PDF NOVA, wenn du eine KI- oder Cloud-Aufgabe bestätigst.';

  @override
  String get settingsAutoPurge => 'Temporäre Dateien automatisch löschen';

  @override
  String get settingsAutoPurgeSub => 'Löscht Temporäres nach 24 Stunden';

  @override
  String get settingsStorage => 'Speicherbelegung';

  @override
  String settingsStorageSub(String size) {
    return '$size temporäre Dateien';
  }

  @override
  String get settingsClear => 'Leeren';

  @override
  String settingsCleared(String size) {
    return '$size freigegeben';
  }

  @override
  String get settingsSmartCategories => 'Intelligente Kategorien';

  @override
  String get settingsSmartCategoriesSub => 'Aus Dateinamen und Text';

  @override
  String get settingsAdPrivacy => 'Datenschutzoptionen für Werbung';

  @override
  String get settingsAi => 'KI-Copilot-Einstellungen';

  @override
  String get settingsAiEngine => 'KI-Engine';

  @override
  String get settingsAiEngineCloud => 'PDF NOVA-Cloud (fragt vor dem Senden)';

  @override
  String get settingsAiEngineOff => 'Nicht eingerichtet – nur Passagensuche auf dem Gerät';

  @override
  String get settingsAiRetention => 'Richtlinie zur Datenaufbewahrung';

  @override
  String get settingsAiRetentionValue => 'Kein Training mit deinen Dateien';

  @override
  String get settingsAiConsentReset => 'KI-Einwilligung zurücksetzen';

  @override
  String get settingsGeneral => 'Allgemein & Rechtliches';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Systemsprache';

  @override
  String get settingsHelp => 'Hilfe & Support';

  @override
  String get settingsPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get settingsTerms => 'Nutzungsbedingungen';

  @override
  String get settingsAbout => 'Über PDF NOVA';

  @override
  String get settingsReading => 'Lesen';

  @override
  String get settingsKeepAwake => 'Bildschirm beim Lesen anlassen';

  @override
  String get settingsNightReading => 'Nachtlesefilter';

  @override
  String get settingsNightReadingSub => 'Nur der Bildschirm wird dunkler';

  @override
  String settingsVersion(String version) {
    return 'PDF NOVA für Android • v$version';
  }

  @override
  String get settingsFooter => 'Lokale Architektur • Deine Dokumente bleiben auf deinem Gerät';

  @override
  String get settingsPremiumState => 'Werbung & Premium';

  @override
  String get settingsPremiumActive => 'Pro aktiv – keine Werbung, unbegrenzte Vorgänge';

  @override
  String get settingsDebugPremium => 'Entwickler: Pro simulieren';

  @override
  String get aboutTitle => 'Über PDF NOVA';

  @override
  String get aboutBody => 'PDF NOVA ist ein lokaler Dokumentenarbeitsplatz zum Lesen, Scannen, Bearbeiten, Signieren und Konvertieren von PDFs.';

  @override
  String get aboutLicenses => 'Open-Source-Lizenzen';

  @override
  String get helpTitle => 'Hilfe & Support';

  @override
  String get helpFaqOpen => 'Wie öffne ich ein PDF aus einer anderen App?';

  @override
  String get helpFaqOpenA => 'Wähle in einer beliebigen App „Öffnen mit“ oder „Teilen“ und dann PDF NOVA. Die Datei wird in deine private PDF NOVA-Bibliothek kopiert.';

  @override
  String get helpFaqCredits => 'Was sind kostenlose Vorgänge?';

  @override
  String get helpFaqCreditsA =>
      'Lesen, Suchen und Lesezeichen sind immer kostenlos. Das Erstellen eines neuen Dokuments (Scannen, Zusammenfügen, Komprimieren …) verbraucht einen kostenlosen Vorgang. Du startest mit 3; sieh dir eine kurze Werbung an, um 2 weitere freizuschalten, oder wechsle zu Pro für unbegrenzte Nutzung.';

  @override
  String get helpFaqPrivacy => 'Werden meine Dokumente hochgeladen?';

  @override
  String get helpFaqPrivacyA => 'Nein. Alles läuft auf deinem Gerät. Nur KI und Cloud-Konvertierung senden Inhalte – und nur nach deiner Bestätigung.';

  @override
  String get helpFaqRedact => 'Ist die Schwärzung dauerhaft?';

  @override
  String get helpFaqRedactA => 'Ja. Geschwärzte Seiten werden ohne die markierten Bereiche als Bilder neu aufgebaut, dann prüft PDF NOVA, dass sich der Text nicht mehr auslesen lässt.';

  @override
  String get helpContact => 'Support kontaktieren';

  @override
  String get splashLoading => 'Dein Arbeitsbereich wird vorbereitet';

  @override
  String get onbSkip => 'Überspringen';

  @override
  String get onbGetStarted => 'Los geht’s';

  @override
  String get onbPrivacyTitle => 'Deine Dokumente bleiben deine';

  @override
  String get onbPrivacyBody => 'PDF NOVA arbeitet auf deinem Gerät. Nichts wird hochgeladen, außer du wählst eine Cloud-Funktion – und du wirst vorher gefragt.';

  @override
  String get onbScanTitle => 'Alles sofort scannen';

  @override
  String get onbScanBody => 'Seitenränder automatisch erkennen, Perspektive korrigieren, bereinigen und scharfe mehrseitige PDFs exportieren.';

  @override
  String get onbAiTitle => 'Frag deine Dokumente';

  @override
  String get onbAiBody => 'Finde Antworten mit Seitenangaben, fasse lange Dateien zusammen und lerne effizienter.';

  @override
  String get errFileNotFound => 'Die Datei wurde nicht gefunden. Sie wurde eventuell verschoben oder gelöscht.';

  @override
  String get errPermissionDenied => 'PDF NOVA hat dafür keine Berechtigung.';

  @override
  String get errUnsupportedFile => 'Dieser Dateityp wird nicht unterstützt.';

  @override
  String get errCorruptPdf => 'Dieses PDF scheint beschädigt zu sein und konnte nicht geöffnet werden.';

  @override
  String get errEncryptedPdf => 'Dieses PDF ist passwortgeschützt.';

  @override
  String get errIncorrectPassword => 'Das Passwort ist falsch.';

  @override
  String get errOutOfStorage => 'Nicht genügend Speicherplatz auf diesem Gerät.';

  @override
  String get errFileTooLarge => 'Diese Datei ist zu groß, um sie auf diesem Gerät zu verarbeiten.';

  @override
  String get errProcessingFailed => 'Bei der Verarbeitung ist ein Fehler aufgetreten. Deine Originaldatei ist unverändert.';

  @override
  String get errConversionFailed => 'Die Konvertierung wurde nicht abgeschlossen. Deine Originaldatei ist unverändert.';

  @override
  String get errOcrFailed => 'Die Texterkennung ist für dieses Dokument fehlgeschlagen.';

  @override
  String get errCameraUnavailable => 'Die Kamera ist gerade nicht verfügbar.';

  @override
  String get errAiUnavailable => 'KI ist nicht verfügbar. Der PDF NOVA-Dienst ist nicht eingerichtet oder nicht erreichbar.';

  @override
  String get errAdUnavailable => 'Werbung nicht verfügbar.';

  @override
  String get errNetworkUnavailable => 'Keine Internetverbindung.';

  @override
  String get errNotSmaller => 'Dieses PDF ist bereits gut optimiert – Komprimieren würde es nicht verkleinern. Deine Datei wurde unverändert behalten.';

  @override
  String get errCancelled => 'Abgebrochen.';

  @override
  String get errInsufficientCredits => 'Du hast keine kostenlosen Vorgänge mehr.';

  @override
  String get errBillingUnavailable => 'Abos sind auf diesem Gerät gerade nicht verfügbar.';

  @override
  String get errRedactionVerification => 'Die Schwärzung konnte nicht bestätigt werden, daher wurde nichts gespeichert.';

  @override
  String get errTitle => 'Etwas ist schiefgelaufen';

  @override
  String get permCameraTitle => 'Kamerazugriff erforderlich';

  @override
  String get permCameraBody => 'PDF NOVA nutzt die Kamera nur zum Scannen von Dokumenten. Fotos bleiben auf diesem Gerät.';

  @override
  String get permOpenSettings => 'Einstellungen öffnen';

  @override
  String get permDeniedTitle => 'Berechtigung verweigert';

  @override
  String get pickerTitle => 'Dokument auswählen';

  @override
  String get pickerTitleMulti => 'Dokumente auswählen';

  @override
  String get pickerLibrary => 'Aus deiner Bibliothek';

  @override
  String pickerUseSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Dokumente verwenden', one: '1 Dokument verwenden');
    return '$_temp0';
  }

  @override
  String get processingTitle => 'Wird verarbeitet…';

  @override
  String processingPage(int page, int total) {
    return 'Seite $page von $total wird verarbeitet';
  }

  @override
  String get processingSaving => 'Dein Dokument wird gespeichert…';

  @override
  String get successTitle => 'Fertig!';

  @override
  String get successSavedToLibrary => 'In deiner PDF NOVA-Bibliothek gespeichert';

  @override
  String successFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Dateien erstellt', one: '1 Datei erstellt');
    return '$_temp0';
  }

  @override
  String get viewerGoToPage => 'Gehe zu Seite';

  @override
  String get viewerGo => 'Los';

  @override
  String get viewerPages => 'Seiten';

  @override
  String get viewerBookmarks => 'Lesezeichen';

  @override
  String get viewerOutline => 'Inhaltsverzeichnis';

  @override
  String get viewerNoBookmarks => 'Noch keine Lesezeichen';

  @override
  String get viewerNoBookmarksBody => 'Tippe beim Lesen auf das Lesezeichen-Symbol, um eine Seite zu speichern.';

  @override
  String get viewerNoOutline => 'Dieses Dokument hat kein Inhaltsverzeichnis';

  @override
  String get viewerExitReading => 'Lesemodus beenden';

  @override
  String get viewerLockOrientation => 'Ausrichtung sperren';

  @override
  String get viewerMoreTools => 'Weitere Werkzeuge';

  @override
  String get viewerPrint => 'Drucken';

  @override
  String get viewerOpenLink => 'Externen Link öffnen?';

  @override
  String get viewerReadingProgress => 'Lesefortschritt';

  @override
  String get viewerAddBookmark => 'Lesezeichen setzen';

  @override
  String get viewerRemoveBookmark => 'Lesezeichen entfernen';

  @override
  String get viewerMore => 'Weitere Optionen';

  @override
  String get viewerSearchHint => 'Im Dokument suchen';

  @override
  String get viewerNoMatches => 'Keine Treffer';

  @override
  String get viewerPrevMatch => 'Vorheriger Treffer';

  @override
  String get viewerNextMatch => 'Nächster Treffer';

  @override
  String get viewerAnnotate => 'Kommentieren';

  @override
  String get viewerEditPdf => 'Bearbeiten';

  @override
  String get viewerAskAi => 'KI fragen';

  @override
  String get passwordTitle => 'Passwort erforderlich';

  @override
  String get passwordBody => 'Dieses PDF ist geschützt. Gib das Passwort ein, um es zu öffnen. PDF NOVA speichert es nie.';

  @override
  String get passwordHint => 'Passwort';

  @override
  String get passwordShow => 'Passwort anzeigen';

  @override
  String get passwordHide => 'Passwort verbergen';

  @override
  String get premiumAccess => 'PDFNOVA PRO ZUGANG';

  @override
  String get premiumHeadline => 'Mach mehr aus deinen Dokumenten.';

  @override
  String get premiumSub => 'Unbegrenzte Dokumentvorgänge, keine Werbung und Zugang zum KI-Copiloten.';

  @override
  String get premiumBenefitNoAds => 'Nie wieder Werbung';

  @override
  String get premiumBenefitNoAdsBody => 'Keine Freischaltungen per Werbung, keine Interstitials – nur deine Arbeit.';

  @override
  String get premiumBenefitUnlimited => 'Unbegrenzte Vorgänge';

  @override
  String get premiumBenefitUnlimitedBody => 'Scannen, zusammenfügen, komprimieren, signieren, konvertieren und exportieren, so oft du willst.';

  @override
  String get premiumBenefitAi => 'KI-Copilot';

  @override
  String get premiumBenefitAiBody => 'Zusammenfassungen, Fragen mit Seitenangaben, Lernwerkzeuge und Fragen über mehrere PDFs (Fair-Use-Grenzen).';

  @override
  String get premiumBenefitOcr => 'OCR & durchsuchbare PDFs';

  @override
  String get premiumBenefitOcrBody => 'Scans auf dem Gerät in durchsuchbare, markierbare Dokumente verwandeln.';

  @override
  String get premiumBenefitSign => 'Unbegrenzt signieren';

  @override
  String get premiumBenefitSignBody => 'So viele Dokumente unterschreiben, abzeichnen und datieren, wie du brauchst.';

  @override
  String get premiumYearly => 'Jährlich';

  @override
  String get premiumMonthly => 'Monatlich';

  @override
  String premiumPerYear(String price) {
    return '$price / Jahr';
  }

  @override
  String premiumPerMonth(String price) {
    return '$price / Monat';
  }

  @override
  String premiumSave(int percent) {
    return '$percent % SPAREN';
  }

  @override
  String get premiumCancelAnytime => 'Jederzeit in Google Play kündbar.';

  @override
  String get premiumSubscribe => 'Abonnieren';

  @override
  String get premiumProcessing => 'Wird verarbeitet…';

  @override
  String get premiumContinueFree => 'Mit der kostenlosen Version fortfahren';

  @override
  String get premiumRestore => 'Käufe wiederherstellen';

  @override
  String get premiumUnavailable => 'Abos sind auf diesem Build oder Gerät noch nicht verfügbar. PDF NOVA bleibt kostenlos voll nutzbar.';

  @override
  String get premiumWelcome => 'Willkommen bei PDF NOVA Pro';

  @override
  String get premiumWelcomeBody => 'Die Werbung ist weg und deine Vorgänge sind unbegrenzt.';

  @override
  String get premiumFailed => 'Der Kauf wurde nicht abgeschlossen. Dir wurde nichts berechnet.';

  @override
  String get premiumCancelled => 'Kauf abgebrochen.';

  @override
  String get premiumNothingToRestore => 'Für dieses Google-Konto wurde kein früherer Kauf gefunden.';

  @override
  String get rewardTitle => 'Deine kostenlosen Vorgänge sind aufgebraucht';

  @override
  String rewardWatch(int count) {
    return 'Werbung ansehen • $count freischalten';
  }

  @override
  String get rewardViewPremium => 'Premium ansehen';

  @override
  String get rewardFootnote => 'Werbefinanziertes PDF NOVA • dein Dokument bleibt geöffnet und unverändert';

  @override
  String get rewardLoading => 'Werbung wird geladen…';

  @override
  String get rewardLoadingBody => 'Die Werbung stammt von Google. Dauer und Schließen-Schaltfläche werden von der Werbung bestimmt.';

  @override
  String get rewardGrantedBody => 'Danke, dass du PDF NOVA unterstützt. Dein Export wird jetzt fortgesetzt.';

  @override
  String get rewardDismissed => 'Werbung vorzeitig geschlossen';

  @override
  String get rewardDismissedBody => 'Die Werbung wurde vor dem Ende geschlossen, daher wurden keine Vorgänge freigeschaltet.';

  @override
  String get rewardUnavailableBody =>
      'Gerade konnte keine Werbung geladen werden. Dein Dokument und deine Änderungen bleiben erhalten – versuche es erneut oder wechsle zu Pro für unbegrenzte Vorgänge.';

  @override
  String creditHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verbraucht 1 kostenlosen Vorgang • noch $count',
      one: 'Verbraucht 1 kostenlosen Vorgang • noch 1',
      zero: 'Keine kostenlosen Vorgänge mehr – Werbung ansehen, um weitere freizuschalten',
    );
    return '$_temp0';
  }

  @override
  String get outputName => 'Name der Ausgabedatei';

  @override
  String get originalsUntouched => 'Deine Originaldateien werden nie verändert – PDF NOVA erstellt ein neues Dokument.';

  @override
  String get reorderHandle => 'Zum Neuordnen ziehen';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get selectNone => 'Auswahl aufheben';

  @override
  String get pagesLabel => 'Seiten';

  @override
  String mergeAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Dateien zusammenfügen', one: 'Noch eine Datei hinzufügen', zero: 'PDFs zusammenfügen');
    return '$_temp0';
  }

  @override
  String get mergeSuccess => 'PDFs zusammengefügt';

  @override
  String get mergeFiles => 'Dateien';

  @override
  String get mergeOrder => 'Reihenfolge';

  @override
  String get mergeDragHint => 'Zum Neuordnen ziehen';

  @override
  String get mergeEmpty => 'Mindestens zwei PDFs hinzufügen';

  @override
  String get mergeEmptyBody => 'Wähle Dokumente aus deiner Bibliothek oder importiere sie von deinem Gerät.';

  @override
  String get mergeRemove => 'Aus der Zusammenführung entfernen';

  @override
  String get mergeAddFiles => 'Dateien hinzufügen';

  @override
  String get splitRanges => 'Seitenbereiche';

  @override
  String get splitEveryN => 'Alle N Seiten';

  @override
  String get splitEveryPage => 'Jede Seite';

  @override
  String get splitSelected => 'Ausgewählte Seiten';

  @override
  String get splitRangesLabel => 'Bereiche';

  @override
  String get splitRangesHelp => 'Jeder Bereich wird ein eigenes PDF';

  @override
  String get splitEveryLabel => 'Seiten pro Datei';

  @override
  String get splitEveryInvalid => 'Gib eine Zahl ab 1 ein';

  @override
  String get splitSelectPages => 'Wähle mindestens eine Seite aus';

  @override
  String get splitTapPages => 'Tippe auf Seiten, um sie auszuwählen';

  @override
  String splitPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Dateien werden erstellt', one: '1 Datei wird erstellt');
    return '$_temp0';
  }

  @override
  String splitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count PDFs erstellen', one: '1 PDF erstellen');
    return '$_temp0';
  }

  @override
  String get rangeSyntax => 'Nutze Zahlen und Bereiche wie 1-3, 5, 8-12';

  @override
  String rangeOutOfBounds(int count) {
    return 'Seiten müssen zwischen 1 und $count liegen';
  }

  @override
  String get rangeReversed => 'Ein Bereich geht von klein nach groß (z. B. 3-7)';

  @override
  String get organizeHint => 'Tippen zum Auswählen • lange drücken und ziehen zum Neuordnen. Neue Seiten kommen hinter die Auswahl.';

  @override
  String get organizeSave => 'Organisiertes PDF speichern';

  @override
  String organizeExtract(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten extrahieren', one: '1 Seite extrahieren', zero: 'Seiten zum Extrahieren wählen');
    return '$_temp0';
  }

  @override
  String get organizeExtractOnly => 'Nur ausgewählte Seiten exportieren';

  @override
  String get organizeKeepOne => 'Ein PDF braucht mindestens eine Seite.';

  @override
  String get organizeRotateLeft => 'Nach links drehen';

  @override
  String get organizeRotateRight => 'Nach rechts drehen';

  @override
  String get organizeDuplicate => 'Duplizieren';

  @override
  String imgCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bilder', one: '1 Bild', zero: 'Keine Bilder');
    return '$_temp0';
  }

  @override
  String get imgCreate => 'PDF erstellen';

  @override
  String get imgEmpty => 'Bilder hinzufügen';

  @override
  String get imgEmptyBody => 'Jedes JPG-, PNG- und WEBP-Bild wird eine eigene Seite.';

  @override
  String get imgAdd => 'Bilder hinzufügen';

  @override
  String get imgReorderHint => 'Gedrückt halten und ziehen zum Neuordnen';

  @override
  String get imgPaper => 'Papierformat';

  @override
  String get imgFitImage => 'Auf Bild zoomen';

  @override
  String get imgOrientation => 'Ausrichtung';

  @override
  String get imgAuto => 'Automatisch';

  @override
  String get imgPortrait => 'Hochformat';

  @override
  String get imgLandscape => 'Querformat';

  @override
  String get imgMargin => 'Rand';

  @override
  String get imgNone => 'Füge ein Bild aus Galerie, Kamera oder Dateien hinzu und ziehe es an seinen Platz.';

  @override
  String get imgSmall => 'Klein';

  @override
  String get imgMedium => 'Mittel';

  @override
  String get imgLarge => 'Groß';

  @override
  String get imgFit => 'Bildanpassung';

  @override
  String get imgFitContain => 'Einpassen';

  @override
  String get imgFitCover => 'Seite füllen';

  @override
  String get imgFitStretch => 'Strecken';

  @override
  String get imgQuality => 'Qualität';

  @override
  String get imgQualityHigh => 'Hoch';

  @override
  String get imgQualityBalanced => 'Ausgewogen';

  @override
  String get imgQualitySmall => 'Kleinere Datei';

  @override
  String get p2iExport => 'Bilder exportieren';

  @override
  String p2iExportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bilder exportieren', one: '1 Bild exportieren');
    return '$_temp0';
  }

  @override
  String get p2iFormat => 'Format';

  @override
  String get p2iPages => 'Seiten';

  @override
  String p2iCurrent(int page) {
    return 'Aktuelle Seite ($page)';
  }

  @override
  String get p2iResolution => 'Auflösung';

  @override
  String get p2iScreen => 'Bildschirm';

  @override
  String get p2iStandard => 'Standard';

  @override
  String get p2iPrint => 'Druck';

  @override
  String get compressAbout => 'So funktioniert die Komprimierung';

  @override
  String get compressAboutBody =>
      'Leicht packt die Datei verlustfrei neu, der Text bleibt markierbar. Empfohlen und Maximal zeichnen jede Seite als optimiertes Bild neu – deutlich kleiner, aber der Text ist nicht mehr markier- oder durchsuchbar. Du siehst immer die tatsächliche Endgröße, und lässt sich eine Datei nicht verkleinern, bleibt sie unverändert.';

  @override
  String get compressAction => 'PDF komprimieren';

  @override
  String get compressSuccess => 'PDF komprimiert';

  @override
  String compressOriginal(String size) {
    return 'Original: $size';
  }

  @override
  String get compressMode => 'Komprimierungsmodus wählen';

  @override
  String get compressLight => 'Leicht';

  @override
  String get compressRecommended => 'Empfohlen';

  @override
  String get compressMaximum => 'Maximal';

  @override
  String get compressLightBody => 'Verlustfreies Neupacken. Ideal zum Drucken und für Dokumente, in denen du noch suchen oder kopieren willst.';

  @override
  String get compressBalancedBody => 'Beste Balance für E-Mail und Uploads ohne sichtbaren Qualitätsverlust am Bildschirm.';

  @override
  String get compressMaximumBody => 'Starke Verkleinerung für strenge Upload-Limits und langsame Verbindungen.';

  @override
  String get compressKeepsText => 'Behält Text';

  @override
  String get compressRasterTag => 'Seiten als Bilder';

  @override
  String get compressLightDetail => 'Maximale Stream-Komprimierung • Struktur neu aufgebaut';

  @override
  String get compressBalancedDetail => 'Seitenbilder mit 150 DPI • JPEG-Qualität 70';

  @override
  String get compressMaximumDetail => 'Seitenbilder mit 100 DPI • JPEG-Qualität 50';

  @override
  String get compressRasterWarning =>
      'Text ist danach nicht mehr markier- oder durchsuchbar, und Links, Lesezeichen, Formulare sowie Passwortschutz werden nicht übernommen. Deine Originaldatei bleibt erhalten.';

  @override
  String get compressAdvanced => 'Erweiterte Komprimierungsregeln';

  @override
  String get compressStripMetadata => 'Metadaten entfernen';

  @override
  String get compressStripMetadataBody => 'Entfernt Angaben zu Autor, Ersteller und Produzent';

  @override
  String compressSavedPct(int pct) {
    return '$pct % gespart';
  }

  @override
  String compressFreed(String size, String pct) {
    return '$size freigegeben ($pct % kleiner)';
  }

  @override
  String get compressNewDoc => 'Neues Dokument';

  @override
  String get compressReclaimed => 'Freigegebener Speicher';

  @override
  String get protectAction => 'PDF sperren & schützen';

  @override
  String get protectInfo => 'Auf diesem Gerät wird eine neue verschlüsselte Kopie erstellt. Passwort und Dokument werden nie hochgeladen.';

  @override
  String get protectPassword => 'Passwort';

  @override
  String get protectMinLength => 'Mindestens 6 Zeichen';

  @override
  String get protectConfirm => 'Passwort bestätigen';

  @override
  String get protectMismatch => 'Die Passwörter stimmen nicht überein';

  @override
  String get protectWeak => 'Schwach';

  @override
  String get protectFair => 'Mittel';

  @override
  String get protectStrong => 'Stark';

  @override
  String get protectAllowPrint => 'Drucken erlauben';

  @override
  String get protectAllowCopy => 'Kopieren von Text erlauben';

  @override
  String get protectNoRecovery => 'PDF NOVA speichert dieses Passwort nie und kann es nicht wiederherstellen. Bewahre es sicher auf.';

  @override
  String get unlockAction => 'Passwort entfernen';

  @override
  String get unlockInfo => 'Du hast das richtige Passwort eingegeben. PDF NOVA speichert eine ungeschützte Kopie; das geschützte Original bleibt erhalten.';

  @override
  String get unlockNotProtected => 'Dieses PDF ist nicht passwortgeschützt';

  @override
  String get unlockNotProtectedBody => 'Es gibt nichts zu entsperren.';

  @override
  String get metaAction => 'Metadaten entfernen';

  @override
  String get metaBefore => 'Aktuelle Eigenschaften';

  @override
  String get metaAfter => 'Eigenschaften nach der Bereinigung';

  @override
  String get metaNone => 'Keine identifizierenden Eigenschaften gefunden.';

  @override
  String get metaInfo =>
      'Die bereinigte Kopie wird erneut gelesen, und das Ergebnis zeigt jede verbliebene Eigenschaft. Das Original bleibt unverändert. Verborgener Text, Kommentare und Formulardaten sind keine Metadaten: Nutze dafür Schwärzen oder Reduzieren.';

  @override
  String get metaTitle => 'Titel';

  @override
  String get metaAuthor => 'Autor';

  @override
  String get metaSubject => 'Betreff';

  @override
  String get metaKeywords => 'Stichwörter';

  @override
  String get metaCreator => 'Ersteller';

  @override
  String get metaProducer => 'Produzent';

  @override
  String get metaCreated => 'Erstellt';

  @override
  String get metaModified => 'Geändert';

  @override
  String get designApply => 'Anwenden & Kopie speichern';

  @override
  String get designPageWord => 'Seite';

  @override
  String get designPreset => 'Vorlage';

  @override
  String get designCustomText => 'Eigener Text';

  @override
  String get designAddDate => 'Heutiges Datum hinzufügen';

  @override
  String get designColor => 'Farbe';

  @override
  String get designPosition => 'Position';

  @override
  String get designOpacity => 'Deckkraft';

  @override
  String get designAngle => 'Winkel';

  @override
  String get designFontSize => 'Größe';

  @override
  String get designFormat => 'Format';

  @override
  String get designStartPage => 'Ab Seite';

  @override
  String get designStartNumber => 'Erste Nummer';

  @override
  String get designHeader => 'Kopfzeile';

  @override
  String get designFooter => 'Fußzeile';

  @override
  String get designTokenPage => '+ Seitenzahl';

  @override
  String get designTokenTotal => '+ Seitenanzahl';

  @override
  String get designTokenDate => '+ Datum';

  @override
  String get designTokenFile => '+ Dateiname';

  @override
  String get designAlignment => 'Ausrichtung';

  @override
  String get alignLeft => 'Links';

  @override
  String get alignCenter => 'Mitte';

  @override
  String get alignRight => 'Rechts';

  @override
  String get posTopLeft => 'Oben links';

  @override
  String get posTopCenter => 'Oben mittig';

  @override
  String get posTopRight => 'Oben rechts';

  @override
  String get posCenter => 'Mitte';

  @override
  String get posBottomLeft => 'Unten links';

  @override
  String get posBottomCenter => 'Unten mittig';

  @override
  String get posBottomRight => 'Unten rechts';

  @override
  String get flattenAction => 'Reduzieren & Kopie speichern';

  @override
  String get flattenInfo => 'Übernimmt Formularfelder, Kommentare und Unterschriften in die Seite, damit sie überall gleich aussehen und nicht mehr geändert werden können.';

  @override
  String get flattenWarning =>
      'Reduzieren schränkt die Bearbeitbarkeit ein: Felder lassen sich nicht mehr ausfüllen und Kommentare nicht mehr bearbeiten. PDF NOVA speichert eine neue Kopie und behält dein Original.';

  @override
  String get repairAction => 'Reparieren & Kopie speichern';

  @override
  String get repairInfo =>
      'PDF NOVA liest die Datei mit einer toleranten PDF-Engine neu ein und schreibt eine saubere neue Struktur. Das behebt viele beschädigte Dateien (defekte Querverweistabellen, abgebrochenes Speichern). Dateien, die sich gar nicht öffnen lassen, können auf dem Gerät nicht repariert werden.';

  @override
  String get pdfToTextAction => 'Text exportieren';

  @override
  String get pdfToTextInfo => 'Exportiert den Text des Dokuments seitenweise in eine .txt-Datei. Gescannte Seiten werden auf deinem Telefon per OCR gelesen.';

  @override
  String get textToPdfHint => 'Text eintippen oder einfügen…';

  @override
  String get textToPdfPaste => 'Einfügen';

  @override
  String get alignJustify => 'Blocksatz';

  @override
  String get errAlreadySearchable => 'Dieses Dokument enthält auf den gewählten Seiten bereits markierbaren Text – OCR ist nicht nötig.';

  @override
  String get errNoTextFound => 'Kein Text gefunden. Versuche eine andere Sprache oder scanne die Seite bei besserem Licht erneut.';

  @override
  String get scanModeDocument => 'Dokument';

  @override
  String get scanModeBatch => 'Stapel / Mehrseitig';

  @override
  String get scanModeReceipt => 'Beleg';

  @override
  String get scanModeId => 'Ausweis';

  @override
  String get scanModeBook => 'Buch';

  @override
  String get scanModeBusinessCard => 'Visitenkarte';

  @override
  String get scanModeWhiteboard => 'Whiteboard';

  @override
  String get scanFlashAuto => 'AUTO';

  @override
  String get scanFlashOn => 'AN';

  @override
  String get scanFlashOff => 'AUS';

  @override
  String get scanAutoScan => 'Autoscan';

  @override
  String get scanGrid => 'Raster';

  @override
  String get scanCapture => 'Seite aufnehmen';

  @override
  String get scanImportGallery => 'Aus der Galerie importieren';

  @override
  String get scanImportInstead => 'Stattdessen Fotos importieren';

  @override
  String scanReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Prüfen ($count)', one: 'Prüfen (1)');
    return '$_temp0';
  }

  @override
  String get scanLookingForEdges => 'Auf ein Dokument richten';

  @override
  String get scanAlign => 'Ruhig halten…';

  @override
  String scanDocumentDetected(int page) {
    return 'Dokument erkannt (Seite $page)';
  }

  @override
  String scanHoldSteadyAuto(int page) {
    return 'Ruhig halten • Seite $page wird aufgenommen';
  }

  @override
  String get scanIdFront => 'VORDERSEITE der Karte in den Rahmen legen';

  @override
  String get scanIdBack => 'Karte umdrehen: RÜCKSEITE in den Rahmen legen';

  @override
  String get scanIdFrontLabel => 'Vorderseite';

  @override
  String get scanIdBackLabel => 'Rückseite';

  @override
  String get scanDiscardTitle => 'Diesen Scan verwerfen?';

  @override
  String scanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count aufgenommene Seiten werden gelöscht.', one: '1 aufgenommene Seite wird gelöscht.');
    return '$_temp0';
  }

  @override
  String get scanDiscard => 'Verwerfen';

  @override
  String get scanReviewTitle => 'Scan prüfen';

  @override
  String get scanNoPages => 'Noch keine Seiten';

  @override
  String get scanRetake => 'Neu aufnehmen';

  @override
  String get scanSmartFilters => 'Smarte Filter';

  @override
  String get scanAdjust => 'Anpassen';

  @override
  String get scanBrightness => 'Helligkeit';

  @override
  String get scanContrast => 'Kontrast';

  @override
  String get scanSharpen => 'Text schärfen';

  @override
  String get scanReset => 'Zurücksetzen';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterEnhanced => 'Verbessert';

  @override
  String get filterBw => 'S/W-Dokument';

  @override
  String get filterGrayscale => 'Graustufen';

  @override
  String get filterColor => 'Farbe';

  @override
  String get scanFilterAppliedAll => 'Filter auf alle Seiten angewendet';

  @override
  String get scanCrop => 'Zuschneiden';

  @override
  String get scanRotate => 'Drehen';

  @override
  String get scanCleanUp => 'Bereinigen';

  @override
  String get scanAddPage => 'Seite hinzufügen';

  @override
  String get scanExportPdf => 'Als PDF exportieren';

  @override
  String get scanDeletePageTitle => 'Diese Seite löschen?';

  @override
  String get scanDeletePageBody => 'Das aufgenommene Foto wird aus diesem Scan entfernt.';

  @override
  String get scanAutoRectified => 'Automatisch entzerrt';

  @override
  String get scanPinchHint => 'Zum Prüfen zoomen oder doppeltippen';

  @override
  String scanCorner(int n) {
    return 'Ecke $n';
  }

  @override
  String get scanFullPage => 'Ganze Seite';

  @override
  String get scanDetectEdges => 'Ränder erkennen';

  @override
  String get scanNoEdges => 'Keine Seitenränder gefunden – passe die Ecken manuell an.';

  @override
  String get scanExportTitle => 'Scan speichern';

  @override
  String get scanIdLayout => 'Layout';

  @override
  String get scanIdOnePage => 'Beide Seiten auf einer Seite';

  @override
  String get scanIdTwoPages => 'Zwei Seiten';

  @override
  String get scanIdPrivacy => 'Ausweisscans bleiben auf diesem Gerät. PDF NOVA lädt Ausweisdaten nie hoch und liest sie nicht aus.';

  @override
  String get scanMakeSearchable => 'Durchsuchbar machen (OCR)';

  @override
  String get scanMakeSearchableBody => 'Fügt unsichtbaren, markierbaren Text hinzu, damit du suchen und kopieren kannst.';

  @override
  String get scanOcrNotForIdCompose => 'Für das kombinierte Ausweis-Layout nicht verfügbar.';

  @override
  String get scanOnDeviceNote => 'Verarbeitung und Texterkennung laufen auf diesem Gerät.';

  @override
  String get scanExtractReceipt => 'Händler, Datum, Summe und Steuer auslesen';

  @override
  String get ocrRecognizing => 'Text wird erkannt…';

  @override
  String get ocrAddingLayer => 'Durchsuchbare Textebene wird hinzugefügt…';

  @override
  String get ocrCreateSearchable => 'Durchsuchbares PDF erstellen';

  @override
  String get ocrExtractText => 'Text auslesen';

  @override
  String get ocrModeText => 'Text auslesen';

  @override
  String get ocrModeSearchable => 'Durchsuchbares PDF';

  @override
  String get ocrTextInfo => 'Erkennt den Text jeder Seite und speichert ihn als .txt-Datei zum Kopieren, Teilen oder Durchsuchen.';

  @override
  String get ocrSearchableInfo =>
      'Behält jede Seite exakt bei und fügt eine unsichtbare Textebene hinzu, sodass das PDF durchsuchbar und markierbar wird. PDF NOVA prüft das Ergebnis vor dem Speichern.';

  @override
  String get ocrOnDevice =>
      'Läuft auf diesem Gerät — nichts wird hochgeladen. Englisch, Französisch, Spanisch, Deutsch und Italienisch liest die Latein-Schrift-Erkennung von Google ML Kit, Arabisch liest Tesseract.';

  @override
  String get ocrVerified => 'Suche & Auswahl geprüft';

  @override
  String ocrSummary(int recognized, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(recognized, locale: localeName, other: '$recognized Seiten erkannt', one: '1 Seite erkannt');
    return '$_temp0 • $skipped hatten bereits Text';
  }

  @override
  String get ocrResult => 'Erkannter Text';

  @override
  String get receiptExportCsv => 'CSV exportieren';

  @override
  String get receiptReading => 'Beleg wird gelesen…';

  @override
  String get receiptReview => 'Prüfe die ausgelesenen Felder und korrigiere Fehler. Es sind Vorschläge, keine geprüften Daten.';

  @override
  String get receiptNothingFound => 'PDF NOVA hat keine Belegfelder gefunden. Du kannst sie eintippen und trotzdem exportieren.';

  @override
  String get receiptVendor => 'Händler';

  @override
  String get receiptDate => 'Datum';

  @override
  String get receiptTotal => 'Summe';

  @override
  String get receiptTax => 'Steuer';

  @override
  String get receiptCurrency => 'Währung';

  @override
  String get receiptInvoiceNo => 'Rechnungsnummer';

  @override
  String get annHighlight => 'Markieren';

  @override
  String get annUnderline => 'Unterstreichen';

  @override
  String get annStrike => 'Durchstreichen';

  @override
  String get annPen => 'Stift';

  @override
  String get annMarker => 'Textmarker';

  @override
  String get annNote => 'Notiz';

  @override
  String get annTextBox => 'Textfeld';

  @override
  String get annRect => 'Rechteck';

  @override
  String get annCircle => 'Ellipse';

  @override
  String get annLine => 'Linie';

  @override
  String get annArrow => 'Pfeil';

  @override
  String get annStamp => 'Stempel';

  @override
  String get annWidth => 'Stärke';

  @override
  String get annHintMarkup => 'Über Text ziehen, um ihn zu markieren. Auf gescannten Seiten wird der gezogene Bereich markiert.';

  @override
  String get annHintDraw => 'Mit dem Finger zeichnen.';

  @override
  String get annHintTap => 'Tippe auf die gewünschte Stelle der Seite.';

  @override
  String get annHintWhiteout => 'Ziehen, um einen Bereich abzudecken. Tippe auf eine Abdeckung, um sie zu verschieben, in der Größe zu ändern, umzufärben, zu duplizieren oder zu löschen.';

  @override
  String get annHintShape => 'Auf der Seite ziehen, um zu zeichnen.';

  @override
  String get editTabEditText => 'Text bearbeiten';

  @override
  String get editTabAddText => 'Text hinzufügen';

  @override
  String get editTabImage => 'Bild';

  @override
  String get editTabErase => 'Radieren';

  @override
  String get editTabShape => 'Form';

  @override
  String get editTabSelect => 'Verschieben';

  @override
  String get editAddTextTitle => 'Text hinzufügen';

  @override
  String get editTextHint => 'Text eingeben';

  @override
  String get editNoteTitle => 'Haftnotiz';

  @override
  String get editNoteHint => 'Kommentar schreiben';

  @override
  String get editExistingTitle => 'Text bearbeiten';

  @override
  String get editExistingBody => 'Ihr Text ersetzt diesen im PDF, in derselben Schrift, Größe und Farbe.';

  @override
  String get editDeleteText => 'Diesen Text löschen';

  @override
  String get editExistingHint => 'Tippe auf umrahmten Text, um ihn zu ändern, oder ziehe ihn, um ihn zu verschieben.';

  @override
  String get editLoadingText => 'Bearbeitbarer Text wird gesucht…';

  @override
  String get editNoTextObjects => 'Kein bearbeitbarer Text auf dieser Seite (vielleicht ein Scan). Nutze stattdessen Text hinzufügen.';

  @override
  String get editWhiteoutWarning => 'Abdecken verdeckt Inhalte nur optisch. Zum endgültigen Entfernen nutze Schwärzen.';

  @override
  String get editSave => 'Als neues PDF speichern';

  @override
  String get editSelectionHint => 'Ziehen zum Verschieben. Griffe: Größe und Drehung.';

  @override
  String get editTypography => 'Typografie';

  @override
  String get editEditText => 'Bearbeiten';

  @override
  String get editBold => 'Fett';

  @override
  String get editItalic => 'Kursiv';

  @override
  String get editSerif => 'Serifen';

  @override
  String get editSmaller => 'Kleiner';

  @override
  String get editLarger => 'Größer';

  @override
  String get editPrevPage => 'Vorherige Seite';

  @override
  String get editNextPage => 'Nächste Seite';

  @override
  String get formsSave => 'Ausgefülltes PDF speichern';

  @override
  String get formsFlatten => 'Nach dem Ausfüllen reduzieren';

  @override
  String get formsFlattenBody => 'Felder werden Teil der Seite und können nicht mehr bearbeitet werden.';

  @override
  String get formsNoneTitle => 'Keine ausfüllbaren Felder';

  @override
  String get formsNoneBody => 'Dieses PDF hat keine Formularfelder. Du kannst trotzdem mit Text hinzufügen darauf schreiben.';

  @override
  String get formsOther => 'Weitere Felder';

  @override
  String get formsReadOnly => 'Schreibgeschütztes Feld';

  @override
  String formsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ausfüllbare Felder', one: '1 ausfüllbares Feld');
    return '$_temp0';
  }

  @override
  String commonPageN(int n) {
    return 'Seite $n';
  }

  @override
  String get redactInfo => 'Markierte Bereiche werden endgültig entfernt. Seiten mit Markierungen werden als Bilder neu aufgebaut, ihr Text ist danach nicht mehr markierbar.';

  @override
  String get redactSearchHint => 'Zu schwärzenden Text suchen (Name, Nummer…)';

  @override
  String get redactMarkAll => 'Alle Treffer markieren';

  @override
  String get redactClearAll => 'Alle Markierungen löschen';

  @override
  String get redactHint => 'Auf der Seite ziehen, um einen Kasten hinzuzufügen. Tippe darauf, um ihn zu verschieben, zu skalieren oder zu löschen.';

  @override
  String get redactProcessing => 'Seiten werden geschwärzt…';

  @override
  String get redactVerifying => 'Schwärzung wird geprüft…';

  @override
  String redactApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Schwärzungen anwenden', one: '1 Schwärzung anwenden', zero: 'Schwärzung anwenden');
    return '$_temp0';
  }

  @override
  String redactMatches(int count, String term) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Treffer für „$term“ markiert', one: '1 Treffer für „$term“ markiert');
    return '$_temp0';
  }

  @override
  String redactNoMatches(String term) {
    return 'Kein markierbarer Text passt zu „$term“. Gescannte Seiten brauchen zuerst OCR, oder markiere den Bereich von Hand.';
  }

  @override
  String get signApply => 'Anwenden & speichern';

  @override
  String get signType => 'Tippen';

  @override
  String get signClear => 'Löschen';

  @override
  String get signUse => 'Auf Seite platzieren';

  @override
  String get signTypeHint => 'Namen eingeben';

  @override
  String get signPadLabel => 'Unterschriftenfeld. Zeichne deine Unterschrift mit einem Finger.';

  @override
  String get signInkColor => 'Tintenfarbe';

  @override
  String get signKindSignature => 'Unterschrift';

  @override
  String get signKindInitials => 'Kürzel';

  @override
  String get signFieldDate => 'Datum';

  @override
  String get signFieldText => 'Text';

  @override
  String get signFieldCheck => 'Häkchen';

  @override
  String get signDeleteSaved => 'Gespeicherte Unterschrift löschen?';

  @override
  String get signDeleteSavedBody => 'Sie wird von diesem Gerät entfernt. Bereits signierte Dokumente ändern sich nicht.';

  @override
  String get signAddNew => 'Neu hinzufügen';

  @override
  String get signAddNewBody => 'Zeichnen, tippen oder Foto';

  @override
  String get signNotDigital => 'Bildunterschrift – keine zertifikatsbasierte digitale Signatur.';

  @override
  String get editDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get editDiscardBody => 'Deine Änderungen wurden nicht gespeichert. Das Original-PDF wird nie verändert.';

  @override
  String get readPlay => 'Abspielen';

  @override
  String get readPause => 'Pause';

  @override
  String get readPrevSentence => 'Vorheriger Satz';

  @override
  String get readNextSentence => 'Nächster Satz';

  @override
  String get readNoText => 'Diese Seite hat keine Textebene (vielleicht ein Scan). Führe OCR aus, um sie lesbar zu machen.';

  @override
  String readNoVoice(String lang) {
    return 'Keine Stimme für „$lang“ installiert. Füge eine unter Android-Einstellungen → Sprachausgabe hinzu.';
  }

  @override
  String readSentenceOf(int n, int total) {
    return 'Satz $n von $total';
  }

  @override
  String get compareOriginal => 'Basis';

  @override
  String get compareRevised => 'Überarbeitet';

  @override
  String get compareChoose => 'PDF auswählen';

  @override
  String get compareRun => 'Vergleichen';

  @override
  String get comparePagesChanged => 'Geänderte Seiten';

  @override
  String get compareWordsAdded => 'Hinzugefügte Wörter';

  @override
  String get compareWordsRemoved => 'Entfernte Wörter';

  @override
  String get compareIdentical => 'Keine Textunterschiede';

  @override
  String get compareIdenticalBody => 'Der Text jeder Seite stimmt überein. Bilder und Farben werden nicht verglichen.';

  @override
  String get compareNoTextTitle => 'Nichts zu vergleichen';

  @override
  String get compareNoTextBody => 'Mindestens ein PDF hat keine Textebene (vielleicht ein Scan). Führe zuerst OCR aus.';

  @override
  String get compareOnlyOriginal => 'Nur im Original';

  @override
  String get compareOnlyRevised => 'Nur in der Überarbeitung';

  @override
  String compareChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Änderungen', one: '1 Änderung');
    return '$_temp0';
  }

  @override
  String get compareSemantics => 'Unterschiede: Hinzugefügter Text ist grün markiert, entfernter Text rot durchgestrichen.';

  @override
  String tablesScanning(int n, int total) {
    return 'Tabellen werden gesucht… Seite $n von $total';
  }

  @override
  String tablesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Tabellen als CSV exportieren', one: '1 Tabelle als CSV exportieren', zero: 'CSV exportieren');
    return '$_temp0';
  }

  @override
  String tablesTableLabel(int page, int rows, int cols) {
    return 'Seite $page · $rows Zeilen × $cols Spalten';
  }

  @override
  String tablesMoreRows(int count) {
    return '+$count weitere Zeilen in der CSV';
  }

  @override
  String get tablesHint => 'Tabellen werden anhand der Textausrichtung erkannt. Prüfe die Vorschau; tippe auf eine Tabelle, um sie ein- oder auszuschließen.';

  @override
  String get tablesNoneTitle => 'Keine Tabellen gefunden';

  @override
  String get tablesNoneBody => 'Im Text dieses PDFs wurden keine ausgerichteten Zeilen und Spalten erkannt.';

  @override
  String get tablesNoTextTitle => 'Kein Text zum Analysieren';

  @override
  String get tablesNoTextBody => 'Dieses PDF hat keine Textebene (vielleicht ein Scan). Führe zuerst OCR aus und versuche es dann erneut.';

  @override
  String get aiTitle => 'Frag dein PDF';

  @override
  String get aiSubtitle => 'Suchen, zitieren und zusammenfassen';

  @override
  String get aiName => 'PDF NOVA Intelligence';

  @override
  String get aiIndexed => 'Text indiziert';

  @override
  String get aiNoTextLayer => 'Keine Textebene';

  @override
  String aiIndexing(int n, int total) {
    return 'Seiten werden gelesen… $n von $total';
  }

  @override
  String get aiModeLocal => 'Private Suche auf dem Gerät';

  @override
  String get aiModeLocalBody => 'Nichts verlässt dein Smartphone. Antworten sind zitierte Passagen aus dem Dokument mit Seitenzahl – kein KI-generierter Text.';

  @override
  String get aiModeLocalBodyCanEnable => 'Nichts verlässt dein Smartphone. Antworten sind zitierte Passagen mit Seitenzahl. Aktiviere PDF NOVA AI für ausformulierte Antworten.';

  @override
  String get aiModeCloud => 'PDF NOVA AI ist aktiv';

  @override
  String get aiModeCloudBody =>
      'Nur die für deine Frage relevanten Passagen werden an den PDF NOVA-Server gesendet, um eine belegte Antwort zu verfassen. Sie werden weder gespeichert noch zum Training genutzt. Jederzeit in den Einstellungen abschaltbar.';

  @override
  String get aiEnableCloud => 'PDF NOVA AI aktivieren';

  @override
  String get aiConsentTitle => 'Passagen an PDF NOVA AI senden?';

  @override
  String get aiConsentBody =>
      'Für Antworten sendet PDF NOVA die Teile deines Dokuments, die zu deiner Frage passen (nicht die ganze Datei), an den PDF NOVA-Server, der mit einem KI-Modell antwortet. Nach der Antwort wird nichts gespeichert, und nichts wird für Training oder Werbung genutzt. Du kannst das in den Einstellungen abschalten.';

  @override
  String get aiConsentAllow => 'Erlauben';

  @override
  String get aiConsentNotNow => 'Nicht jetzt';

  @override
  String get aiInsights => 'Dokumenteinblicke';

  @override
  String get aiSummarize => 'Zusammenfassen';

  @override
  String get aiKeyRisks => 'Wichtige Risiken';

  @override
  String get aiStudyCards => 'Lernkarten';

  @override
  String get aiTranslate => 'Übersetzen';

  @override
  String get aiKeySentences => 'Kernsätze';

  @override
  String get aiFindDates => 'Daten finden';

  @override
  String get aiFindAmounts => 'Beträge finden';

  @override
  String get aiFindNone => 'Nichts gefunden.';

  @override
  String get aiPromptSummary => 'Fasse dieses Dokument in ein paar kurzen Absätzen zusammen.';

  @override
  String get aiPromptRisks => 'Was sind die wichtigsten Risiken, Pflichten und Fristen in diesem Dokument?';

  @override
  String get aiPromptStudy => 'Erstelle Lernkarten (Frage und Antwort) aus diesem Dokument.';

  @override
  String get aiPromptTranslate => 'Übersetze den wesentlichen Inhalt dieses Dokuments.';

  @override
  String get aiInputHint => 'Frag alles zu diesem Dokument';

  @override
  String get aiInputHintLocal => 'Dieses Dokument durchsuchen (z. B. Zahlungsverzug)';

  @override
  String get aiSend => 'Senden';

  @override
  String get aiTagLocal => 'Auf dem Gerät';

  @override
  String get aiTagCloud => 'PDF NOVA AI';

  @override
  String get aiPassagesIntro => 'Passendste Passagen:';

  @override
  String get aiNoMatches => 'Keine Passage enthält diese Wörter. Versuche andere Begriffe.';

  @override
  String get aiNoTextTitle => 'Kein Text zum Durchsuchen';

  @override
  String get aiNoTextBody => 'Aus diesem PDF konnte kein Text gelesen werden, auch nicht mit OCR. Versuche OCR mit einer anderen Sprache.';

  @override
  String get aiGeneratedNote => 'Von KI aus den zitierten Seiten erstellt. Prüfe wichtige Details im Dokument.';

  @override
  String get aiListen => 'Anhören';

  @override
  String aiOpenPage(String label) {
    return '$label öffnen';
  }

  @override
  String get webConvert => 'Seite als PDF speichern';

  @override
  String get webDownloading => 'Seite wird geladen und gerendert…';

  @override
  String get webInvalidUrl => 'Gib eine Webadresse ein, z. B. example.com/seite';

  @override
  String get webPrivacy => 'Dein Smartphone lädt die Seite direkt. PDF NOVA-Server sind nicht beteiligt.';

  @override
  String get webLimits =>
      'Die Seite wird so gedruckt, wie die Website sie diesem Telefon zeigt. PDF NOVA umgeht niemals Anmeldungen, Bezahlschranken oder Einschränkungen der Website, daher können solche Seiten unvollständig sein. Per Skript aufgebaute Seiten werden eventuell nicht vollständig dargestellt: Prüfe das Ergebnis vor dem Teilen.';

  @override
  String get convertRun => 'Konvertieren';

  @override
  String get convertUploading => 'Wird hochgeladen und konvertiert…';

  @override
  String get convertChooseOffice => 'Word-, Excel- oder PowerPoint-Datei wählen';

  @override
  String get convertConsentTitle => 'Diese Datei zur Konvertierung hochladen?';

  @override
  String get convertConsentBody =>
      'Die Office-Konvertierung läuft auf dem PDF NOVA-Server. Die Datei wird verschlüsselt übertragen, konvertiert, an dich zurückgegeben und sofort vom Server gelöscht. Sie wird für nichts anderes verwendet.';

  @override
  String get convertPrivacy => 'Die Konvertierung erfolgt auf dem PDF NOVA-Server, nachdem du dem Upload zugestimmt hast. Alles andere in PDF NOVA bleibt auf deinem Smartphone.';

  @override
  String get toolCropPages => 'Seiten zuschneiden';

  @override
  String get toolCropPagesSub => 'Ränder einer oder aller Seiten beschneiden';

  @override
  String get cropApply => 'Zuschneiden & Kopie speichern';

  @override
  String get cropAllPages => 'Alle Seiten';

  @override
  String get cropThisPage => 'Diese Seite';

  @override
  String get cropInfo => 'Ziehe den Rahmen oder seine Ecken. Zuschneiden blendet aus, was außerhalb liegt; dieser Inhalt bleibt in der Datei.';

  @override
  String get cropReset => 'Ganze Seite';

  @override
  String get settingsAiFeatures => 'Verarbeitung & KI';

  @override
  String get settingsCloudAi => 'Cloud-KI';

  @override
  String get settingsNotConfigured => 'Nicht eingerichtet';

  @override
  String get settingsConfigured => 'Verbunden';

  @override
  String get settingsLocalSearch => 'Lokale Dokumentsuche';

  @override
  String get settingsAvailable => 'Verfügbar';

  @override
  String get settingsAiExplain => 'Zusammenfassen, Antworten, Übersetzen';

  @override
  String get topUpgrade => 'UPGRADE';

  @override
  String get topUpgradeSemantics => 'Auf PDF NOVA Premium upgraden';

  @override
  String get shapeRoundRect => 'Abgerundet';

  @override
  String get shapeTriangle => 'Dreieck';

  @override
  String get shapeCheck => 'Haken';

  @override
  String get shapeCross => 'Kreuz';

  @override
  String get editStroke => 'Kontur';

  @override
  String get editFill => 'Füllung';

  @override
  String get editNoFill => 'Keine Füllung';

  @override
  String get editBringForward => 'Nach vorne';

  @override
  String get editSendBackward => 'Nach hinten';

  @override
  String get filterAuto => 'Auto';

  @override
  String get filterDocument => 'Dokument';

  @override
  String get filterObject => 'Objekt';

  @override
  String get scanCapturing => 'Aufnahme…';

  @override
  String get scanNextSteps => 'Optionale nächste Schritte';

  @override
  String get scanContactTitle => 'Kontaktdaten';

  @override
  String get scanCopyContact => 'Kontakt kopieren';

  @override
  String get scanContactCopied => 'Kontakt kopiert. In der Kontakte-App einfügen.';

  @override
  String get scanNoContactFields => 'Auf dieser Karte wurden keine Kontaktdaten erkannt.';

  @override
  String get errCloudNotConfigured => 'Dafür wird Cloud-KI benötigt, die in dieser PDF NOVA-Version noch nicht eingerichtet ist.';

  @override
  String get toolTasks => 'Aufgaben & Fristen';

  @override
  String get toolTasksSub => 'Aufgaben, Fristen und Verantwortliche auflisten';

  @override
  String aiDocType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'invoice': 'Rechnung',
      'receipt': 'Beleg',
      'contract': 'Vertrag',
      'cv': 'Lebenslauf',
      'letter': 'Brief',
      'report': 'Bericht',
      'bankStatement': 'Kontoauszug',
      'specification': 'Spezifikation',
      'meetingNotes': 'Besprechungsprotokoll',
      'academic': 'Wissenschaftlicher Artikel',
      'legal': 'Rechtsdokument',
      'other': 'Dokument',
    });
    return '$_temp0';
  }

  @override
  String aiField(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Titel',
      'docDate': 'Datum',
      'author': 'Autor',
      'pages': 'Seiten',
      'invoiceNumber': 'Rechnungs-Nr.',
      'issueDate': 'Ausstellungsdatum',
      'dueDate': 'Fällig am',
      'seller': 'Verkäufer',
      'buyer': 'Rechnung an',
      'subtotal': 'Zwischensumme',
      'tax': 'Steuer',
      'total': 'Gesamt',
      'currency': 'Währung',
      'paymentTerms': 'Zahlungsbedingungen',
      'merchant': 'Händler',
      'paymentMethod': 'Zahlungsart',
      'parties': 'Parteien',
      'effectiveDate': 'Wirksam ab',
      'term': 'Laufzeit',
      'termination': 'Kündigung',
      'governingLaw': 'Anwendbares Recht',
      'payment': 'Zahlung',
      'name': 'Name',
      'email': 'E-Mail',
      'phone': 'Telefon',
      'role': 'Position',
      'skills': 'Kenntnisse',
      'education': 'Ausbildung',
      'experience': 'Erfahrung',
      'sender': 'Absender',
      'recipient': 'Empfänger',
      'subject': 'Betreff',
      'accountHolder': 'Kontoinhaber',
      'accountNumber': 'Konto',
      'period': 'Zeitraum',
      'openingBalance': 'Anfangssaldo',
      'closingBalance': 'Endsaldo',
      'attendees': 'Teilnehmer',
      'decisions': 'Beschlüsse',
      'abstract': 'Zusammenfassung',
      'keywords': 'Schlüsselwörter',
      'court': 'Gericht',
      'caseNumber': 'Aktenzeichen',
      'other': 'Feld',
    });
    return '$_temp0';
  }

  @override
  String get aiNotSpecified => 'Nicht angegeben';

  @override
  String get aiOverview => 'Überblick';

  @override
  String get aiKeyFacts => 'Wichtige Angaben';

  @override
  String get aiKeyPoints => 'Kernpunkte';

  @override
  String get aiFactFound => 'Im Dokument gefunden';

  @override
  String get aiTasksNone => 'Es wurden keine ausdrücklichen Aufgaben oder Fristen gefunden.';

  @override
  String aiTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Aufgaben gefunden', one: '1 Aufgabe gefunden');
    return '$_temp0';
  }

  @override
  String get aiTaskResponsible => 'Verantwortlich';

  @override
  String get aiTaskDeadline => 'Frist';

  @override
  String get aiTaskAmount => 'Betrag';

  @override
  String get aiTaskSource => 'Quelle';

  @override
  String get aiSummaryLocalNote => 'Auf deinem Gerät gelesen: Angaben und Sätze aus dem Dokument mit Seitenzahlen. Aktiviere PDF NOVA AI für eine geschriebene Zusammenfassung.';

  @override
  String get aiSummaryLocalNoCloud =>
      'Auf deinem Gerät gelesen: Angaben und Sätze aus dem Dokument mit Seitenzahlen. Eine geschriebene Zusammenfassung braucht Cloud-KI, die noch nicht eingerichtet ist.';

  @override
  String get aiInputHintMulti => 'Frage über diese Dokumente';

  @override
  String get settingsDevKey => 'Entwicklerschlüssel (unsicher)';

  @override
  String get cloudConfigure => 'Einrichten';

  @override
  String get cloudLearnMore => 'Mehr erfahren';

  @override
  String get translateNotConfigured => 'Die Cloud-Übersetzung ist noch nicht eingerichtet.';

  @override
  String get translateScopeText => 'Text';

  @override
  String get translateScopePage => 'Seite';

  @override
  String get translateScopeDocument => 'Ganzes Dokument';

  @override
  String get translateTo => 'Übersetzen in';

  @override
  String get translateAction => 'Übersetzen';

  @override
  String get translateHintText => 'Text zum Übersetzen einfügen oder eingeben';

  @override
  String get translateWorking => 'Wird übersetzt…';

  @override
  String get translateSaveAsPdf => 'Als PDF speichern';

  @override
  String get studyNotConfigured => 'Lernwerkzeuge brauchen Cloud-KI, die noch nicht eingerichtet ist.';

  @override
  String get studyNotes => 'Lernnotizen';

  @override
  String get studyFlashcards => 'Karteikarten';

  @override
  String get studyQuiz => 'Quiz';

  @override
  String get studyQa => 'Übungsfragen';

  @override
  String get studyGlossary => 'Glossar';

  @override
  String get studyExplain => 'Einfach erklären';

  @override
  String get studyScopePage => 'Diese Seite';

  @override
  String get studyScopeRange => 'Seitenbereich';

  @override
  String studyPagesRange(int from, int to) {
    return 'Seiten $from–$to';
  }

  @override
  String get studyGenerate => 'Erstellen';

  @override
  String get studyFlip => 'Tippen für die Antwort';

  @override
  String get studyFlipBack => 'Tippen für die Frage';

  @override
  String get studyCorrect => 'Richtig';

  @override
  String studyIncorrect(String answer) {
    return 'Nicht ganz. Die Antwort ist: $answer';
  }

  @override
  String studyScore(int score, int total) {
    return '$score von $total richtig';
  }

  @override
  String get convertOnDevice => 'Auf dem Gerät';

  @override
  String get convertCloudHigh => 'PDF NOVA Cloud · hohe Genauigkeit';

  @override
  String get convertNeedsCloud => 'Diese Konvertierung erfordert PDF NOVA Cloud.';

  @override
  String get convertFidelityBasic =>
      'Auf deinem Handy konvertiert: Text, Überschriften, Listen, Tabellen und Bilder bleiben erhalten. Genaue Schriften und Positionen können abweichen (einfaches Layout).';

  @override
  String get convertFidelityTables =>
      'Auf dem Telefon umgewandelt: Die Tabellen jeder Seite werden zu einem Blatt mit echten Zellen. Zahlen, Prozentwerte und eindeutige Daten werden als Werte gespeichert; Fett, Farben, Zellfüllungen, Rahmen und verbundene Überschriften bleiben erhalten. Text außerhalb von Tabellen kommt in ein Blatt „Text“. Bilder und Diagramme sind nicht enthalten.';

  @override
  String get convertFidelityHigh => 'Hohe Qualität mit PDF NOVA Cloud (Adobe PDF Services): Die Datei wird hochgeladen, umgewandelt und danach gelöscht.';

  @override
  String get convertUnsupported => 'Dieser Dateityp kann nicht konvertiert werden.';

  @override
  String get convertConverting => 'Wird konvertiert…';

  @override
  String get scanDetectingPage => 'Seite wird erkannt…';

  @override
  String get scanProcessing => 'Wird entzerrt und verbessert…';

  @override
  String get scanProcessFailed => 'Diese Seite konnte nicht verarbeitet werden. Passe die Ecken an und versuche es erneut.';

  @override
  String get scanHoldCompare => 'Gedrückt halten für das Originalfoto';

  @override
  String get proTitle => 'PDF NOVA Pro';

  @override
  String get proSubtitle => 'Schalte den kompletten Dokumenten-Arbeitsplatz frei.';

  @override
  String get proBenefitNoAds => 'Keine Werbung';

  @override
  String get proBenefitOperations => 'Unbegrenzte PDF-Vorgänge';

  @override
  String get proBenefitSigning => 'Unbegrenzt signieren';

  @override
  String get proBenefitOcr => 'OCR & durchsuchbare PDFs';

  @override
  String get proBenefitAi => 'Alle KI-Funktionen';

  @override
  String get proBenefitTools => 'Konvertierungs- & Bearbeitungswerkzeuge';

  @override
  String get proPlanLifetime => 'Lebenslang';

  @override
  String get proBestValue => 'BESTER WERT';

  @override
  String get proLaunchOffer => 'EINFÜHRUNGSANGEBOT';

  @override
  String proOneTime(String price) {
    return '$price einmalig';
  }

  @override
  String proPerMonthEquivalent(String price) {
    return '≈ $price / Monat';
  }

  @override
  String get proGet => 'PDF NOVA Pro holen';

  @override
  String get proStoreSoon => 'Käufe sind möglich, sobald PDF NOVA bei Google Play ist. Alles andere funktioniert kostenlos.';

  @override
  String get proUsdNote => 'Preise in US-Dollar; Google Play zeigt vor dem Bezahlen den Preis in deiner Währung.';

  @override
  String get proRenewal => 'Monats- und Jahresabos verlängern sich automatisch, bis du sie in Google Play kündigst. Lebenslang ist eine einmalige Zahlung.';

  @override
  String get proCompareTitle => 'Kostenlos oder Pro';

  @override
  String get proColFree => 'Kostenlos';

  @override
  String get proColPro => 'Pro';

  @override
  String get proRowBasics => 'Öffnen, lesen, suchen, ordnen';

  @override
  String get proRowAds => 'Werbung';

  @override
  String get proRowOperations => 'PDF-Vorgänge';

  @override
  String get proRowRewarded => 'Werbevideos für mehr Vorgänge';

  @override
  String get proRowSigning => 'Signieren';

  @override
  String get proRowOcr => 'OCR & durchsuchbare PDFs';

  @override
  String get proRowAi => 'KI-Funktionen';

  @override
  String get proRowTools => 'Konvertieren & Bearbeiten';

  @override
  String get proRowScanner => 'Scanner & erweiterte Werkzeuge';

  @override
  String get proCellIncluded => 'Enthalten';

  @override
  String get proCellShown => 'Ja';

  @override
  String get proCellNone => 'Keine';

  @override
  String get proCellLimited => 'Begrenzt';

  @override
  String get proCellUnlimited => 'Unbegrenzt';

  @override
  String get proCellRequired => 'Nötig';

  @override
  String get proCellNever => 'Nie';

  @override
  String get proActive => 'Du hast Pro';

  @override
  String get proManage => 'Abo verwalten';

  @override
  String get aiQuotaSeePro => 'PDF NOVA Pro ansehen';

  @override
  String get toolInsertPages => 'Seiten einfügen';

  @override
  String get toolInsertPagesSub => 'Leere Seiten, anderes PDF oder Scan';

  @override
  String get toolRemoveBlank => 'Leere Seiten entfernen';

  @override
  String get toolRemoveBlankSub => 'Leere Seiten finden und löschen';

  @override
  String get toolGrayscale => 'Graustufen / S/W';

  @override
  String get toolGrayscaleSub => 'Graue oder schwarzweiße Kopie';

  @override
  String get toolResizePages => 'Seitengröße ändern';

  @override
  String get toolResizePagesSub => 'An A4, Letter und mehr anpassen';

  @override
  String get toolExtractImages => 'Bilder extrahieren';

  @override
  String get toolExtractImagesSub => 'Bilder aus einem PDF speichern';

  @override
  String get toolToc => 'Inhaltsverzeichnis';

  @override
  String get toolTocSub => 'Lesezeichen und Kapitel bearbeiten';

  @override
  String get toolLetterhead => 'Briefkopf / Hintergrund';

  @override
  String get toolLetterheadSub => 'Briefkopf oder Hintergrund hinzufügen';

  @override
  String get toolPdfA => 'PDF/A-Archiv';

  @override
  String get toolPdfASub => 'Eine archivsichere PDF/A-Kopie speichern';

  @override
  String get toolFindReplace => 'Suchen und ersetzen';

  @override
  String get toolFindReplaceSub => 'Wörter im ganzen PDF ersetzen';

  @override
  String get toolCreateForm => 'Ausfüllbares Formular erstellen';

  @override
  String get toolCreateFormSub => 'Textfelder, Kontrollkästchen und Unterschriften';

  @override
  String get toolAddLinks => 'Link hinzufügen';

  @override
  String get toolAddLinksSub => 'Text oder Bereiche verlinken';

  @override
  String get toolDuplexScan => 'Beidseitiger Scan';

  @override
  String get toolDuplexScanSub => 'Erst die Vorderseiten, dann die Rückseiten scannen';

  @override
  String get scanModeDuplex => 'Beidseitig';

  @override
  String get duplexHint => 'Scannen Sie zuerst alle Vorderseiten';

  @override
  String get duplexScanBacks => 'Vorderseiten fertig? Hier tippen, dann den Stapel umdrehen';

  @override
  String duplexBacks(int done, int total) {
    return 'Rückseiten $done von $total';
  }

  @override
  String get bookTwoPages => 'Zwei Seiten pro Foto';

  @override
  String get scanRemoveBlank => 'Leere Seiten entfernen';

  @override
  String get scanRemoveBlankBody => 'Leere Seiten überspringen, z. B. die Rückseite eines einseitig bedruckten Blatts';

  @override
  String get scanAllBlank => 'Alle Seiten scheinen leer zu sein. Deaktivieren Sie „Leere Seiten entfernen“, um sie zu behalten.';

  @override
  String get commonAdd => 'Hinzufügen';

  @override
  String get insertAction => 'Seiten einfügen';

  @override
  String get insertScanAction => 'Scanner öffnen';

  @override
  String get insertPosition => 'Position';

  @override
  String get insertAtStart => 'Am Anfang';

  @override
  String insertAfterPage(int page) {
    return 'Nach Seite $page';
  }

  @override
  String get insertWhat => 'Was einfügen?';

  @override
  String get insertBlank => 'Leer';

  @override
  String get insertFromPdf => 'PDF';

  @override
  String get insertScan => 'Scan';

  @override
  String insertBlankCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count leere Seiten', one: '1 leere Seite');
    return '$_temp0';
  }

  @override
  String get insertChoosePdf => 'PDF auswählen';

  @override
  String get insertWhichPages => 'Einzufügende Seiten (leer = alle)';

  @override
  String get insertScanInfo =>
      'Scannen Sie die neuen Seiten mit der Kamera. Beim Export werden sie an der gewählten Position in dieses PDF eingefügt, als neue Kopie; das Original bleibt unverändert.';

  @override
  String blankAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten entfernen', one: '1 Seite entfernen', zero: 'Seiten entfernen');
    return '$_temp0';
  }

  @override
  String get blankScanning => 'Suche nach leeren Seiten…';

  @override
  String get blankNone => 'Keine leeren Seiten gefunden';

  @override
  String blankFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leere Seiten gefunden. Tippen Sie auf eine Seite, um sie zu behalten.',
      one: '1 leere Seite gefunden. Tippen Sie darauf, um sie zu behalten.',
    );
    return '$_temp0';
  }

  @override
  String get recolorAction => 'Umwandeln';

  @override
  String get recolorGray => 'Graustufen';

  @override
  String get recolorBw => 'Schwarzweiß';

  @override
  String get recolorInfo => 'Die Seiten werden mit 200 dpi in Grau oder reinem Schwarzweiß neu gezeichnet, ideal zum Drucken. Der Text bleibt durchsuchbar.';

  @override
  String get resizeAction => 'Größe ändern';

  @override
  String get resizeSize => 'Seitengröße';

  @override
  String get resizeMargin => 'Rand';

  @override
  String get marginNone => 'Keiner';

  @override
  String get marginSmall => 'Klein (1 cm)';

  @override
  String get marginLarge => 'Groß (2 cm)';

  @override
  String get resizeInfo => 'Jede Seite erhält die neue Größe, ihr Inhalt wird verschoben und skaliert. Kommentare, Links und Formularfelder behalten ihre ursprüngliche Position.';

  @override
  String get extractImagesAction => 'Bilder extrahieren';

  @override
  String get extractImagesInfo =>
      'Nur im PDF eingebettete Bilder (Fotos, Logos, gescannte Seiten) werden in Originalqualität extrahiert; Duplikate werden übersprungen. Text und Vektorzeichnungen sind keine Bilder: Um ganze Seiten so zu erfassen, wie sie aussehen, wandle sie in JPG oder PNG um.';

  @override
  String get extractImagesNone => 'Dieses PDF enthält keine eingebetteten Bilder.';

  @override
  String get tocAction => 'Verzeichnis speichern';

  @override
  String get tocEmpty => 'Dieses PDF hat noch kein Inhaltsverzeichnis. Fügen Sie unten Einträge hinzu.';

  @override
  String get tocTitle => 'Titel';

  @override
  String get tocPage => 'Seite';

  @override
  String get tocOutdent => 'Einzug verkleinern';

  @override
  String get tocIndent => 'Einzug vergrößern';

  @override
  String get tocMoveUp => 'Nach oben';

  @override
  String get tocMoveDown => 'Nach unten';

  @override
  String get tocAdd => 'Eintrag hinzufügen';

  @override
  String tocNewEntry(int number) {
    return 'Kapitel $number';
  }

  @override
  String get letterheadAction => 'Briefkopf anwenden';

  @override
  String get letterheadChoosePdf => 'Briefkopf-PDF';

  @override
  String get letterheadChooseImage => '…oder ein Bild';

  @override
  String get letterheadFirstOnly => 'Nur erste Seite';

  @override
  String get letterheadInfo => 'Ihr Briefkopf liegt hinter dem Inhalt jeder Seite, wie vorgedrucktes Papier.';

  @override
  String get pdfaAction => 'PDF/A erstellen';

  @override
  String get pdfaInfo => 'Erstellt eine PDF/A-2b-Archivkopie: Jede Seite wird als Bild mit unsichtbarem, durchsuchbarem Text gespeichert. Links, Formulare und Ebenen bleiben nicht erhalten.';

  @override
  String get replaceAction => 'Alle ersetzen';

  @override
  String replaceDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Treffer ersetzt', one: '1 Treffer ersetzt', zero: 'Nichts ersetzt');
    return '$_temp0';
  }

  @override
  String get findLabel => 'Suchen';

  @override
  String get replaceLabel => 'Ersetzen durch';

  @override
  String get matchCase => 'Groß-/Kleinschreibung beachten';

  @override
  String get findCountAction => 'Treffer zählen';

  @override
  String get findNone => 'Keine Treffer gefunden';

  @override
  String findCount(int count, int pages) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Treffer', one: '1 Treffer');
    String _temp1 = intl.Intl.pluralLogic(pages, locale: localeName, other: '$pages Seiten', one: '1 Seite');
    return '$_temp0 auf $_temp1';
  }

  @override
  String findSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Treffer sind auf mehrere Textstücke verteilt und können nicht ersetzt werden.',
      one: '1 Treffer ist auf mehrere Textstücke verteilt und kann nicht ersetzt werden.',
    );
    return '$_temp0';
  }

  @override
  String formAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Formular erstellen ($count Felder)', one: 'Formular erstellen (1 Feld)', zero: 'Formular erstellen');
    return '$_temp0';
  }

  @override
  String formFieldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Felder', one: '1 Feld');
    return '$_temp0';
  }

  @override
  String get formFieldText => 'Text';

  @override
  String get formFieldMultiline => 'Absatz';

  @override
  String get formFieldCheckbox => 'Kontrollkästchen';

  @override
  String get formFieldSignature => 'Unterschrift';

  @override
  String get formDrawHint => 'Auf der Seite ziehen, um ein Feld zu zeichnen. Tippe auf ein Feld, um es zu verschieben, zu skalieren oder zu löschen.';

  @override
  String get linkTargetTitle => 'Link zu';

  @override
  String get linkWebsite => 'Website';

  @override
  String get linkEmail => 'E-Mail';

  @override
  String get linkPhone => 'Telefon';

  @override
  String get linkPage => 'Seite';

  @override
  String linkToPage(int page) {
    return 'Seite $page';
  }

  @override
  String linksAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Links hinzufügen', one: '1 Link hinzufügen', zero: 'Links hinzufügen');
    return '$_temp0';
  }

  @override
  String get linkDrawHint =>
      'Text lange drücken oder doppelt tippen, um ihn zu markieren, oder über einen Bereich ziehen. Tippe auf einen Link, um ihn zu verschieben, zu skalieren, zu bearbeiten oder zu löschen.';

  @override
  String get toolTypicalUse => 'Typische Verwendung';

  @override
  String get toolOpen => 'Werkzeug öffnen';

  @override
  String toolInfoFor(String tool) {
    return 'Über $tool';
  }

  @override
  String toolAbout(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Öffnet jedes PDF mit flüssigem Zoom, Suche, Lesezeichen und Seitenminiaturen und merkt sich, wo du aufgehört hast.',
      'read_aloud': 'Liest das Dokument mit den Stimmen Ihres Smartphones vor, hebt jeden Satz hervor und kann das Vorlesen als MP3 speichern. Stimme, Tempo und Seiten wählbar.',
      'reading_mode': 'Zeigt die Seiten im Vollbild ohne Leisten, mit einem augenschonenden Nachtmodus.',
      'scan': 'Erfasst Papierdokumente mit der Kamera: PDF NOVA erkennt die Seitenränder, richtet die Seite gerade, bereinigt den Hintergrund und speichert ein PDF.',
      'duplex_scan': 'Scanne alle Vorderseiten eines Stapels, dreh ihn um und scanne die Rückseiten. PDF NOVA bringt jede Seite in die richtige Reihenfolge und kann leere Rückseiten weglassen.',
      'high_speed_scan': 'Nimmt automatisch eine Seite auf, sobald eine neue ruhig unter die Kamera gehalten wird – so scannst du einen Stapel ohne zu tippen.',
      'id_scan': 'Scannt Vorder- und Rückseite eines Ausweises und platziert beide in Originalgröße auf einer Seite.',
      'receipt_scan': 'Scannt lange, schmale Kassenbons und liest Geschäft, Datum, Summe und Steuer für Spesenabrechnungen aus.',
      'book_scan': 'Scannt aufgeschlagene Bücher, glättet gewölbte Seiten und kann eine Doppelseite in zwei Seiten teilen.',
      'image_to_pdf': 'Macht aus Fotos und Bildern (JPG, PNG, WEBP) ein PDF mit Reihenfolge, Seitenformat und Rändern nach Wahl.',
      'text_to_pdf': 'Erstellt ein sauberes PDF aus eingetipptem oder eingefügtem Text.',
      'create_pdf': 'Füllt eine fertige Vorlage (Lebenslauf, Rechnung, Brief, Planer, Bericht u. v. m.) mit deinen Angaben und exportiert ein druckfertiges PDF.',
      'web_to_pdf': 'Speichert eine öffentliche Webseite mit der Browser-Engine deines Telefons als PDF.',
      'edit_text': 'Ändere vorhandenen Text, füge neuen Text hinzu und platziere Bilder direkt auf den Seiten. Schriften werden möglichst genau nachgebildet.',
      'annotate': 'Markieren, unterstreichen, zeichnen sowie Notizen, Formen und Stempel hinzufügen. Anmerkungen bleiben in anderen PDF-Readern bearbeitbar.',
      'add_image': 'Platziert ein Bild, Logo oder Foto auf einer beliebigen Seite; verschiebe, skaliere und drehe es.',
      'whiteout': 'Deckt Inhalte mit weißen Kästen ab, um sie optisch zu verbergen. Der Text darunter bleibt auffindbar; zum echten Entfernen „Schwärzen“ verwenden.',
      'find_replace': 'Findet ein Wort oder eine Wendung im PDF und ersetzt jeden Treffer, ohne das Aussehen des umgebenden Textes zu ändern.',
      'add_links': 'Macht markierten Text oder einen Seitenbereich zu einem Link auf eine Website, eine E-Mail-Adresse, eine Telefonnummer oder eine andere Seite. Links lassen sich vor dem Speichern verschieben, skalieren, bearbeiten oder entfernen.',
      'sign': 'Zeichne, tippe oder importiere deine Unterschrift, platziere sie auf der Seite und passe Größe, Position und Winkel an. Es ist eine Bildunterschrift, keine zertifikatsbasierte digitale Signatur.',
      'fill_forms': 'Füllt Textfelder, Kontrollkästchen und Auswahllisten interaktiver PDF-Formulare aus und speichert das ausgefüllte Formular.',
      'create_form': 'Zeichnet ausfüllbare Textfelder, Kontrollkästchen und Unterschriftsfelder in ein beliebiges PDF.',
      'merge': 'Fügt mehrere PDFs in der gewählten Reihenfolge zu einer Datei zusammen.',
      'split': 'Teilt ein PDF nach Seitenbereichen, einzelnen Seiten oder einer festen Seitenzahl in getrennte Dateien.',
      'organize': 'Seiten mithilfe von Miniaturen neu anordnen, drehen, duplizieren und löschen.',
      'extract_pages': 'Kopiert die gewählten Seiten in ein neues PDF, ohne das Original zu verändern.',
      'crop_pages': 'Schneidet die Ränder einer oder aller Seiten zu.',
      'insert_pages': 'Fügt leere Seiten, Seiten aus einem anderen PDF oder neu gescannte Seiten an beliebiger Stelle ein.',
      'remove_blank': 'Findet leere oder fast leere Seiten und lässt dich sie vor dem Löschen prüfen.',
      'resize_pages': 'Skaliert alle Seiten auf A4, Letter, Legal, A5 oder A3 mit dem gewünschten Rand.',
      'toc': 'Erstellt und bearbeitet die Lesezeichen (Inhaltsverzeichnis), die PDF-Reader in der Seitenleiste zeigen.',
      'compress': 'Verkleinert das PDF durch Optimieren von Bildern und Struktur und zeigt die echte Größe vorher und nachher.',
      'flatten': 'Verschmilzt Anmerkungen und Formularfelder mit der Seite, sodass sie sich nicht mehr ändern lassen.',
      'repair': 'Repariert eine PDF, die sich nicht öffnen lässt oder falsch angezeigt wird, und baut ihre interne Struktur neu auf, wobei möglichst viel Inhalt erhalten bleibt.',
      'grayscale': 'Erstellt eine Graustufen- oder reine Schwarzweiß-Kopie des PDFs; der Text bleibt markierbar.',
      'pdf_to_jpg': 'Speichert jede Seite als JPG-Bild in der gewünschten Auflösung.',
      'pdf_to_png': 'Speichert jede Seite als verlustfreies PNG-Bild.',
      'pdf_to_text': 'Exportiert den gesamten Text des PDFs als TXT-Datei.',
      'extract_images': 'Speichert die im PDF enthaltenen Bilder als einzelne Dateien, ohne Duplikate.',
      'pdfa': 'Erstellt eine PDF/A-Kopie für die Langzeitarchivierung, deren Aussehen auch in Jahren gleich bleibt.',
      'office_to_pdf': 'Wandelt Word-, Excel- und PowerPoint-Dateien (DOCX, XLSX, PPTX) auf dem Telefon in PDF um.',
      'excel_to_pdf': 'Wandelt Excel-Tabellen (XLSX, XLS, ODS) auf deinem Telefon in PDF um: Zellen, Spalten und Blätter als Seiten.',
      'pdf_to_office': 'Wandelt ein PDF in ein bearbeitbares Word-Dokument, eine Excel-Tabelle oder eine PowerPoint-Präsentation um. Vorher siehst du, was erhalten bleibt.',
      'protect': 'Verschlüsselt das PDF mit einem Passwort (AES-256) und kann Drucken oder Kopieren sperren.',
      'unlock': 'Entfernt mit dem richtigen Passwort den Schutz eines PDFs, das du öffnen darfst.',
      'redact': 'Bereiche markieren oder Wörter suchen, die schwarzen Kästen anpassen und den Inhalt darunter dauerhaft entfernen, sodass er nicht wiederherstellbar ist.',
      'metadata': 'Zeigt und entfernt versteckte Dokumenteigenschaften wie Autor, Titel, Ersteller-App und Datumsangaben.',
      'watermark': 'Setzt VERTRAULICH, ENTWURF, KOPIE oder eigenen Text auf die Seiten, mit Farbe, Winkel und Deckkraft nach Wahl.',
      'page_numbers': 'Fügt Seitenzahlen in einer Ecke oder der Mitte hinzu, mit Format, Größe und Startnummer nach Wahl.',
      'header_footer': 'Erstellt Kopf- und Fußzeilen mit linken, mittleren und rechten Bereichen für Text, Logos, Datum, Dateiname und Seitenzahlen, mit Live-Vorschau.',
      'stamp': 'Setzt einen gerahmten Stempel wie GENEHMIGT, ABGELEHNT, GEPRÜFT, ENTWURF oder eigenen Text, auf Wunsch mit heutigem Datum.',
      'letterhead': 'Legt deinen Briefkopf als PDF oder ein Bild hinter jede Seite oder nur hinter die erste.',
      'ocr': 'Erkennt den Text gescannter Seiten und Fotos auf dem Telefon, damit du ihn kopieren und bearbeiten kannst.',
      'searchable_pdf': 'Fügt gescannten Seiten eine unsichtbare Textebene hinzu, damit das PDF durchsuchbar und der Text kopierbar ist.',
      'ask_pdf': 'Stelle Fragen in eigenen Worten und erhalte Antworten nur aus dem Dokument, mit den Seiten, von denen sie stammen.',
      'summarize': 'Fasst das Dokument zusammen und listet Kernpunkte, Termine und Beträge auf, jeweils mit Seitenverweis.',
      'tasks': 'Listet Aufgaben, Pflichten und Fristen eines Dokuments mit Verantwortlichen und Seitenverweis auf.',
      'compare': 'Vergleicht zwei Versionen eines PDFs und zeigt hinzugefügten, entfernten und geänderten Text.',
      'extract_tables': 'Erkennt Tabellen auf den Seiten und exportiert sie als CSV für Tabellenprogramme.',
      'receipt_extract': 'Liest Händler, Datum, Summe und Steuer aus Belegen und exportiert sie als CSV.',
      'translate': 'Übersetzt den Text des Dokuments in eine andere Sprache – auf diesem Smartphone mit geladenen Sprachmodellen oder mit der Cloud-KI – und speichert ihn als neue PDF.',
      'study': 'Erstellt Lernmaterial aus einem PDF: Notizen, Karteikarten, Quiz, Übungs- und Prüfungsfragen, Glossare, Gliederungen und mehr, jeweils mit Seitenverweis.',
      'multi_ai': 'Stelle eine Frage zu mehreren Dokumenten gleichzeitig und erhalte eine Antwort, die zu jeder Angabe Dokument und Seite nennt.',
      'cert_sign': 'Signiert eine PDF digital mit Ihrem Zertifikat (.p12 / .pfx). Die Signatur belegt, wer signiert hat, und zeigt spätere Änderungen.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Einen Vertrag aus der E-Mail öffnen und nach „Kündigung“ suchen.',
      'read_aloud': 'Einen Bericht als MP3 für den Arbeitsweg speichern.',
      'reading_mode': 'Abends im Bett ein langes Kapitel lesen.',
      'scan': 'Einen unterschriebenen Vertrag scannen und als PDF zurückschicken.',
      'duplex_scan': 'Einen Stapel beidseitiger Briefe in einem Durchgang digitalisieren.',
      'high_speed_scan': 'Ein 20-seitiges Skript in einer Minute scannen.',
      'id_scan': 'Einem Vermieter eine Kopie deines Ausweises schicken.',
      'receipt_scan': 'Belege einer Dienstreise für die Erstattung aufbewahren.',
      'book_scan': 'Ein Kapitel aus einem Bibliotheksbuch scannen.',
      'image_to_pdf': 'Fotos deiner Hausaufgaben zu einem PDF zusammenfassen.',
      'text_to_pdf': 'Eine schnelle Notiz in ein teilbares PDF verwandeln.',
      'create_pdf': 'In zwei Minuten eine saubere Rechnung für einen Kunden erstellen.',
      'web_to_pdf': 'Einen Online-Artikel zum Offline-Lesen speichern.',
      'edit_text': 'Einen Tippfehler in einer PDF-Rechnung korrigieren.',
      'annotate': 'Einen Entwurf für eine Kollegin kommentieren.',
      'add_image': 'Das Firmenlogo in ein Angebot einfügen.',
      'whiteout': 'Eine handschriftliche Notiz vor dem Drucken verbergen.',
      'find_replace': 'In einer Preisliste überall „2025“ durch „2026“ ersetzen.',
      'add_links': 'Die Webadresse in einer Broschüre anklickbar machen.',
      'sign': 'Einen Mietvertrag unterschreiben und zurücksenden.',
      'fill_forms': 'Eine Bewerbung auf dem Telefon ausfüllen.',
      'create_form': 'Ein Anmeldeformular erstellen, das man am Handy ausfüllt.',
      'merge': 'Anschreiben, Lebenslauf und Zeugnisse zu einer Datei zusammenfügen.',
      'split': 'Die Kapitel eines Handbuchs trennen.',
      'organize': 'Gescannte Seiten in die richtige Reihenfolge bringen.',
      'extract_pages': 'Nur Seite 3 eines langen Berichts verschicken.',
      'crop_pages': 'Breite weiße Ränder vor dem Drucken entfernen.',
      'insert_pages': 'Eine unterschriebene, gescannte Seite in einen Vertrag einfügen.',
      'remove_blank': 'Einen Scan mit leeren Rückseiten bereinigen.',
      'resize_pages': 'Ein US-Letter-Dokument vor dem Drucken auf A4 bringen.',
      'toc': 'Einer langen Abschlussarbeit Kapitel-Lesezeichen hinzufügen.',
      'compress': 'Einen Scan für das E-Mail-Anhangslimit verkleinern.',
      'flatten': 'Ein ausgefülltes Formular vor dem Versand fixieren.',
      'repair': 'Ein PDF retten, dessen Download abgebrochen ist.',
      'grayscale': 'Beim Drucken farbiger Folien Tinte sparen.',
      'pdf_to_jpg': 'Eine Seite eines Flyers in sozialen Medien posten.',
      'pdf_to_png': 'Ein scharfes Bild eines Diagramms erhalten.',
      'pdf_to_text': 'Den Text eines Berichts in eine Notiz-App kopieren.',
      'extract_images': 'Die Produktfotos aus einem Katalog holen.',
      'pdfa': 'Rechnungen für die Buchhaltung archivieren.',
      'office_to_pdf': 'Einen Word-Lebenslauf vor der Bewerbung in PDF umwandeln.',
      'excel_to_pdf': 'Eine Preisliste oder ein Budget als PDF verschicken, das jeder öffnen kann.',
      'pdf_to_office': 'Den Text eines PDF-Briefs in Word bearbeiten.',
      'protect': 'Eine Gehaltsabrechnung vor dem Mailen schützen.',
      'unlock': 'Das Passwort eines oft geöffneten Kontoauszugs entfernen.',
      'redact': 'Personenbezogene Daten vor dem Teilen entfernen.',
      'metadata': 'Deinen Namen vor der Veröffentlichung aus einer Datei entfernen.',
      'watermark': 'Ein Angebot als ENTWURF kennzeichnen.',
      'page_numbers': 'Die Seiten einer gedruckten Broschüre nummerieren.',
      'header_footer': 'Oben dein Logo und unten „Seite 2 von 14“ einfügen.',
      'stamp': 'Eine Rechnung als GENEHMIGT kennzeichnen.',
      'letterhead': 'Einen einfachen Brief auf Firmenbriefpapier setzen.',
      'ocr': 'Einen Absatz aus einer gescannten Buchseite kopieren.',
      'searchable_pdf': 'Ein gescanntes Archiv durchsuchbar machen.',
      'ask_pdf': 'Bei einem Vertrag fragen: „Wie lang ist die Kündigungsfrist?“',
      'summarize': 'Das Wesentliche eines 40-seitigen Berichts erfassen.',
      'tasks': 'Sehen, was du in einem Mietvertrag bis wann erledigen musst.',
      'compare': 'Prüfen, was sich in einem überarbeiteten Vertrag geändert hat.',
      'extract_tables': 'Eine Preistabelle nach Excel übernehmen.',
      'receipt_extract': 'Eine Spesenabrechnung vorbereiten.',
      'translate': 'Einen französischen Vertrag auf Deutsch lesen.',
      'study': 'Ein Kurskapitel mit Karteikarten und einem Übungsquiz wiederholen.',
      'multi_ai': 'Die Preise aus drei Angeboten vergleichen.',
      'cert_sign': 'Ein Ausschreibungsdokument mit dem Firmenzertifikat signieren.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String successSavedTo(String path) {
    return 'Gespeichert in $path';
  }

  @override
  String saveFolderLost(String folder) {
    return 'PDF NOVA kann nicht mehr in $folder schreiben. Wähle den Ordner in den Einstellungen erneut.';
  }

  @override
  String get saveFolderAskTitle => 'Wo soll PDF NOVA deine Dateien speichern?';

  @override
  String saveFolderAskBody(String folder) {
    return 'Wähle einmal einen Ordner. Deine PDFs, Scans und Konvertierungen werden dort gespeichert und sind im Dateimanager sichtbar. Tipp: Lege in Documents einen Ordner namens $folder an.';
  }

  @override
  String get saveFolderChoose => 'Ordner wählen';

  @override
  String get saveFolderNotNow => 'Nicht jetzt';

  @override
  String get settingsSaveLocationDocumentsBody => 'Empfohlen. In „Dateien“ und anderen Apps sichtbar, sortiert nach PDF, Scans, Word, Excel und mehr.';

  @override
  String get settingsSaveLocationPick => 'Ordner wählen…';

  @override
  String settingsSaveLocationChange(String folder) {
    return 'Ordner ändern ($folder)';
  }

  @override
  String get settingsSaveLocationPickBody => 'In einem Ordner deiner Wahl speichern, auf dem Telefon oder einer SD-Karte.';

  @override
  String get settingsSaveLocationAppOnly => 'Nur in PDF NOVA';

  @override
  String get settingsSaveLocationAppOnlyBody => 'Dateien bleiben in der privaten Bibliothek der App. Mit „Teilen“ oder „Auf Gerät speichern“ kopierst du eine heraus.';

  @override
  String settingsSaveLocationNow(String path) {
    return 'Neue Dateien werden in $path gespeichert';
  }

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get linkHighlight => 'Markieren';

  @override
  String get linkAddLink => 'Link hinzufügen';

  @override
  String linksSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Änderungen speichern', one: '1 Änderung speichern', zero: 'Speichern');
    return '$_temp0';
  }

  @override
  String get redactPreviewBanner => 'Vorschau: Noch wird nichts entfernt. Passe die Kästen an und tippe auf Anwenden, um den Inhalt dauerhaft zu entfernen.';

  @override
  String get redactPreviewLabel => 'Vorschau';

  @override
  String get redactDone => 'Schwärzung angewendet';

  @override
  String get signAddSignature => 'Unterschrift hinzufügen';

  @override
  String get signPlacingHint => 'Ziehen zum Verschieben · Ecke ziehen zum Skalieren · oberer Griff dreht';

  @override
  String get hfContent => 'Inhalt';

  @override
  String get hfBlank => 'Leer';

  @override
  String get hfText => 'Text';

  @override
  String get hfPageNumber => 'Seitenzahl';

  @override
  String get hfPageOfTotalLabel => 'Seite X von Y';

  @override
  String get hfTotalPages => 'Seitenanzahl';

  @override
  String get hfDate => 'Datum';

  @override
  String get hfFileName => 'Dateiname';

  @override
  String get hfImage => 'Bild / Logo';

  @override
  String hfPageOfTotal(String page, String total) {
    return 'Seite $page von $total';
  }

  @override
  String get hfTextHint => 'z. B. VERTRAULICH oder ein Projektname';

  @override
  String get hfChooseImage => 'Bild wählen';

  @override
  String get hfChangeImage => 'Bild ändern';

  @override
  String get hfImageSize => 'Logogröße';

  @override
  String get hfFont => 'Schrift';

  @override
  String get hfMargin => 'Rand';

  @override
  String get hfSkipFirst => 'Erste Seite anders';

  @override
  String get hfSkipFirstBody => 'Keine Kopf- oder Fußzeile auf Seite 1 (Deckblatt)';

  @override
  String get hfMirror => 'Auf geraden Seiten spiegeln';

  @override
  String get hfMirrorBody => 'Links und rechts auf geraden Seiten tauschen, für gedruckte Broschüren';

  @override
  String get convertFidelityLayoutDocx =>
      'Auf dem Telefon in ein bearbeitbares Word-Dokument umgewandelt: Seitenformat, Text mit seiner Schriftfamilie (Word ersetzt nicht installierte Schriften), Größe, Stärke, Kursiv, Farbe, Ausrichtung, Zeilenabstand und Position; Listen, Textspalten, Tabellen (Zellfüllungen, Rahmen, verbundene Überschriften), Farbflächen, Linien, Bilder (mit Transparenz) und Kopf-/Fußzeile. Zeichenabstand, Diagramme, Kurven und gezeichnete Logos werden nicht nachgebildet.';

  @override
  String get convertFidelityLayoutPptx =>
      'Auf dem Telefon umgewandelt: eine Folie pro Seite in Seitengröße. Rechtecke, Linien und Bilder werden zu bearbeitbaren Formen über einem Bild der übrigen Seitengrafik (Kurven, Diagramme); der gesamte Text wird zu bearbeitbaren Textfeldern an Ort und Stelle, mit Schrift, Größe, Stärke und Farben. Gescannte Seiten werden per OCR gelesen, wenn es aktiv ist.';

  @override
  String get studyConcepts => 'Schlüsselbegriffe';

  @override
  String get studySummary => 'Abschnittszusammenfassung';

  @override
  String get studyOutline => 'Lerngliederung';

  @override
  String get studyMindmap => 'Mindmap';

  @override
  String get studyFormulas => 'Formeln';

  @override
  String get studyCompare => 'Begriffe vergleichen';

  @override
  String get studyExam => 'Prüfungsmodus';

  @override
  String get studyLikely => 'Mögliche Prüfungsfragen';

  @override
  String get studyReview => 'Gedächtnistraining';

  @override
  String get studyAskMe => 'Frag mich';

  @override
  String get studyLearn => 'Lernen';

  @override
  String get studyPractise => 'Üben';

  @override
  String get studyScope => 'Aus';

  @override
  String get studyCompareHint => 'Was vergleichen, z. B. TCP und UDP';

  @override
  String studySource(int page) {
    return 'Quelle: Seite $page';
  }

  @override
  String get studyAskMeStart => 'Fragen starten';

  @override
  String get studyNothingFound => 'In den gewählten Seiten wurde nichts dieser Art gefunden.';

  @override
  String get studyRegenerate => 'Neu erstellen';

  @override
  String get studySave => 'Set speichern';

  @override
  String get studySaved => 'Lernset auf diesem Gerät gespeichert';

  @override
  String get studySavedSets => 'Gespeicherte Lernsets';

  @override
  String get studyNoSavedSets => 'Noch keine gespeicherten Lernsets für dieses Dokument.';

  @override
  String get studyShowAnswer => 'Antwort zeigen';

  @override
  String get studyShowAllAnswers => 'Alle Antworten zeigen';

  @override
  String get studyHideAllAnswers => 'Antworten ausblenden';

  @override
  String studyReviewProgress(int done, int total) {
    return '$done von $total wiederholt';
  }

  @override
  String studyReviewDone(int known, int total) {
    return 'Du wusstest $known von $total';
  }

  @override
  String get studyReviewAgain => 'Verpasste wiederholen';

  @override
  String get studyGotIt => 'Wusste ich';

  @override
  String get studyAgain => 'Nochmal';

  @override
  String studyQuestionOf(int n, int total) {
    return 'Frage $n von $total';
  }

  @override
  String get studyYourAnswer => 'Deine Antwort';

  @override
  String get studyCheckAnswer => 'Antwort prüfen';

  @override
  String get studyVerdictCorrect => 'Richtig';

  @override
  String get studyVerdictPartly => 'Teilweise richtig';

  @override
  String get studyVerdictIncorrect => 'Nicht ganz';

  @override
  String get studyMissing => 'Fehlende Punkte';

  @override
  String get studyModelAnswer => 'Erwartete Antwort';

  @override
  String get studyNextQuestion => 'Nächste Frage';

  @override
  String studyAskMeDone(int n) {
    return 'Fertig: $n Fragen beantwortet';
  }

  @override
  String studyAverageScore(int score) {
    return 'Durchschnitt: $score/100';
  }

  @override
  String get commonShowInFolder => 'Im Ordner zeigen';

  @override
  String showInFolderManual(String folder) {
    return 'Öffne deine Dateien-App: Die Datei liegt in $folder';
  }

  @override
  String get hfEnterHeaderText => 'Kopfzeilentext eingeben';

  @override
  String get hfEnterFooterText => 'Fußzeilentext eingeben';

  @override
  String get hfFontDefault => 'Standard';

  @override
  String hfFontCompatible(String font) {
    return '$font-kompatibel';
  }

  @override
  String get hfBold => 'Fett';

  @override
  String get aiPeopleOrgs => 'Personen & Organisationen';

  @override
  String get aiTimeline => 'Zeitleiste des Dokuments';

  @override
  String get aiKeyTerms => 'Wichtige Begriffe & Klauseln';

  @override
  String get aiTypePerson => 'Person';

  @override
  String get aiTypeOrganization => 'Organisation';

  @override
  String get aiTypeClause => 'Klausel';

  @override
  String get aiTypeTerm => 'Begriff';

  @override
  String get ocrAutoNote => 'Erkennt arabische, lateinische und gemischte arabisch/lateinische Seiten selbst.';

  @override
  String get ocrArabicNote => 'Gelesen mit Tesseract (Arabisch und Englisch auf derselben Seite).';

  @override
  String get ocrLatinNote => 'Englisch, Französisch, Spanisch, Deutsch und Italienisch nutzen eine gemeinsame Latein-Schrift-Erkennung: jede liest alle fünf.';

  @override
  String ocrPagesWithoutText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seiten enthielten keinen lesbaren Text und bleiben Bilder.',
      one: '1 Seite enthielt keinen lesbaren Text und bleibt ein Bild.',
    );
    return '$_temp0';
  }

  @override
  String get scanNotSearchableTitle => 'Dieses PDF ist nicht durchsuchbar';

  @override
  String get scanOcrNoText =>
      'Auf den gescannten Seiten wurde kein Text erkannt, daher wurde der Scan ohne Textebene gespeichert. Versuchen Sie es mit mehr Licht oder wählen Sie die Sprache des Dokuments.';

  @override
  String get scanOcrFailed =>
      'Der Text wurde erkannt, konnte aber nicht als durchsuchbare Ebene hinzugefügt werden; der Scan wurde ohne sie gespeichert. Starten Sie „Durchsuchbares PDF“ darauf, um es erneut zu versuchen.';

  @override
  String get qaImportPdf => 'PDF importieren';

  @override
  String get qaScanSub => 'Kamera & OCR';

  @override
  String get qaImportSub => 'Cloud & Gerät';

  @override
  String get qaEditSub => 'Text & Objekte';

  @override
  String get qaToolsSuite => 'Werkzeuge';

  @override
  String qaToolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Werkzeuge', one: '1 Werkzeug');
    return '$_temp0';
  }

  @override
  String get homeAiStudy => 'KI-Lernen';

  @override
  String get categoryTax => 'Steuern';

  @override
  String get filesViewAll => 'Alle ansehen';

  @override
  String get filesAllFoldersTitle => 'Alle Ordner';

  @override
  String get searchFolders => 'Ordner';

  @override
  String get searchDocuments => 'Dokumente';

  @override
  String get settingsAccent => 'Akzentfarbe';

  @override
  String get accentIndigo => 'PDF NOVA-Indigo';

  @override
  String get accentViolet => 'Violett';

  @override
  String get accentEmerald => 'Smaragd';

  @override
  String get accentBlue => 'Blau';

  @override
  String get accentRose => 'Rosé';

  @override
  String get settingsAppLock => 'Biometrische Sperre';

  @override
  String get settingsAppLockCredential => 'Mit der Displaysperre';

  @override
  String get settingsAppLockNotEnrolled => 'Erst eine Displaysperre einrichten';

  @override
  String get settingsAppLockUnavailable => 'Auf diesem Gerät nicht verfügbar';

  @override
  String get appLockReason => 'PDF NOVA entsperren';

  @override
  String get appLockTitle => 'PDF NOVA ist gesperrt';

  @override
  String get appLockBody => 'Entsperren Sie mit Fingerabdruck, Gesicht oder Displaysperre.';

  @override
  String get appLockUnlock => 'Entsperren';

  @override
  String get hfShowPage => 'Ganze Seite zeigen';

  @override
  String get hfZoomHeader => 'Kopfzeile vergrößern';

  @override
  String get hfZoomFooter => 'Fußzeile vergrößern';

  @override
  String get signVault => 'Tresor';

  @override
  String get signDrawTab => 'Zeichnen';

  @override
  String get signImageTab => 'Bild';

  @override
  String get signImageBody => 'Wählen Sie ein Foto oder Bild Ihrer Unterschrift. PDF NOVA schneidet leere Ränder ab.';

  @override
  String get signRemoveBackground => 'Weißen Hintergrund entfernen';

  @override
  String get signRemoveBackgroundBody => 'Das Papier wird transparent, die Tinte behält ihre Farbe';

  @override
  String get signChooseImage => 'Bild wählen';

  @override
  String get signAutoSave => 'Im Tresor speichern';

  @override
  String get signAutoSaveBody => 'Neue Unterschriften bleiben mit einem Tipp wiederverwendbar';

  @override
  String get signDateStamp => 'Datum hinzufügen';

  @override
  String get signDateStampBody => 'Das heutige Datum unter der Unterschrift';

  @override
  String get signVaultTitle => 'Gespeicherte Unterschriften';

  @override
  String get signVaultPrivate => 'Auf dem Gerät';

  @override
  String get signDefault => 'Standard';

  @override
  String get signSetDefault => 'Als Standard';

  @override
  String get adPanelNote => 'Werbung hält PDF NOVA kostenlos';

  @override
  String get settingsCloudStorage => 'Cloud & Speicher';

  @override
  String get settingsVaultSync => 'PDF NOVA Vault Sync';

  @override
  String get settingsVaultSyncSub => 'Ende-zu-Ende-verschlüsselter Sync';

  @override
  String get settingsStorageCleaner => 'Speicherbereinigung';

  @override
  String get settingsStorageCleanerSub => 'Cache und temporäre Dateien';

  @override
  String settingsCleanSize(String size) {
    return '$size bereinigen';
  }

  @override
  String get settingsNothingToClean => 'Nichts zu bereinigen';

  @override
  String get settingsSecurityBiometrics => 'Dokumentsicherheit & Biometrie';

  @override
  String get settingsCryptoSignatures => 'Kryptografische Signaturen';

  @override
  String get settingsScanner => 'Scanner';

  @override
  String get settingsAutoRectify => 'Automatisch entzerren & Perspektive';

  @override
  String get settingsAutoRectifySub => 'Ränder, Perspektive, Zuschnitt';

  @override
  String get settingsScanQualitySub => 'Schärfer, aber mehr Speicher';

  @override
  String get scanQualityFast => 'Schnell (120 DPI)';

  @override
  String get settingsOfflineMode => 'Offlinemodus';

  @override
  String get settingsOfflineModeSub => 'Alles auf diesem Gerät verarbeiten';

  @override
  String get offlineModeBlocked => 'Der Offlinemodus ist aktiv. Dieses Werkzeug braucht einen Cloud-Dienst und kann daher nicht laufen, solange die Verarbeitung auf diesem Gerät bleibt.';

  @override
  String get offlineModeOpenSettings => 'Offlinemodus-Einstellungen';

  @override
  String get settingsVersionBuild => 'Version & Build';

  @override
  String settingsVersionValue(String version, String build) {
    return 'PDF NOVA v$version • Build $build';
  }

  @override
  String get settingsVersionUpdates => 'Updates kommen über Google Play.';

  @override
  String get protectLocalTitle => 'Auf diesem Gerät verschlüsselt';

  @override
  String get protectProtectedTag => 'Passwortgeschützt';

  @override
  String get protectUnprotectedTag => 'Ungeschützt';

  @override
  String get protectEncryption => 'Verschlüsselungsstandard';

  @override
  String get protectRecommended => 'Empfohlen';

  @override
  String get protectAes256Sub => 'Stärkster Schutz, von aktuellen PDF-Readern unterstützt.';

  @override
  String get protectAes128Sub => 'Für ältere PDF-Reader (Acrobat 7 und früher).';

  @override
  String get protectOpenPassword => 'Passwort zum Öffnen';

  @override
  String get protectOpenPasswordSub => 'Wird bei jedem Öffnen des Dokuments verlangt.';

  @override
  String protectStrengthDetail(int count, int bits) {
    return '$count Zeichen • etwa $bits Bit';
  }

  @override
  String get protectRestrict => 'Bearbeiten & Kopieren einschränken';

  @override
  String get protectRestrictSub => 'Lege fest, was Personen tun dürfen, die die Datei öffnen.';

  @override
  String get protectPrintSub => 'Erlaubte Druckauflösung';

  @override
  String get protectPrintHigh => 'Hohe Auflösung';

  @override
  String get protectPrintLow => 'Niedrige Auflösung';

  @override
  String get protectCopy => 'Inhalte kopieren & extrahieren';

  @override
  String get protectCopySub => 'Text und Bilder in andere Apps kopieren. Screenreader behalten immer Zugriff.';

  @override
  String get protectAnnotations => 'Anmerkungen & Formulare ausfüllen';

  @override
  String get protectAnnotationsSub => 'Kommentare, Markierungen und Formularfelder';

  @override
  String get protectAssembly => 'Seiten neu ordnen & zusammenstellen';

  @override
  String get protectAssemblySub => 'Seiten einfügen, drehen, löschen oder extrahieren';

  @override
  String get protectOwnerPassword => 'Berechtigungspasswort (optional)';

  @override
  String get protectOwnerPasswordHelp => 'Nötig, um die Berechtigungen später zu ändern. Ohne es kann jeder, der das Öffnen-Passwort kennt, die Einschränkungen aufheben.';

  @override
  String get protectOwnerSame => 'Verwende ein anderes Passwort als zum Öffnen, sonst kann jeder, der die Datei öffnet, die Einschränkungen aufheben.';

  @override
  String get redactTabAreas => 'Text / Bereich';

  @override
  String get redactTabFind => 'Suchen';

  @override
  String get redactTabSanitize => 'Bereinigen';

  @override
  String redactOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente auf dieser Seite markiert',
      one: '1 Element auf dieser Seite markiert',
      zero: 'Nichts markiert auf dieser Seite',
    );
    return '$_temp0';
  }

  @override
  String get redactWholePage => 'Ganze Seite schwärzen';

  @override
  String get redactPiiTitle => 'Erkennung personenbezogener Daten';

  @override
  String get redactPiiSub => 'Findet E-Mail-Adressen, Kartennummern, IBANs, US-SSNs und Telefonnummern anhand von Mustern, auf diesem Gerät. Gescannte Seiten brauchen zuerst OCR.';

  @override
  String get redactPiiScan => 'Dokument prüfen';

  @override
  String get redactPiiNone => 'Im Text dieses Dokuments wurden keine personenbezogenen Daten gefunden.';

  @override
  String redactPiiMark(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Elemente markieren', one: '1 Element markieren', zero: 'Auswählen, was geschwärzt wird');
    return '$_temp0';
  }

  @override
  String redactPiiMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bereiche markiert. Prüfe sie auf den Seiten, bevor du anwendest.',
      one: '1 Bereich markiert. Prüfe ihn auf der Seite, bevor du anwendest.',
    );
    return '$_temp0';
  }

  @override
  String get redactPiiEmail => 'E-Mail-Adressen';

  @override
  String get redactPiiCard => 'Kartennummern';

  @override
  String get redactPiiIban => 'IBANs';

  @override
  String get redactPiiSsn => 'US-SSNs';

  @override
  String get redactPiiPhone => 'Telefonnummern';

  @override
  String get redactSanitizeSub => 'Wird beim Anwenden der Schwärzung immer erledigt:';

  @override
  String get redactSanitizeMeta => 'Metadaten entfernt';

  @override
  String get redactSanitizeMetaSub => 'Titel, Autor, Ersteller-App und Datumsangaben werden nicht in die geschwärzte Datei übernommen.';

  @override
  String get redactSanitizeOutline => 'Lesezeichen & Anhänge entfernt';

  @override
  String get redactSanitizeOutlineSub => 'Inhaltsverzeichnis, Lesezeichen und eingebettete Dateien werden nicht übernommen.';

  @override
  String get redactSanitizePages => 'Verborgene Inhalte unter Markierungen entfernt';

  @override
  String get redactSanitizePagesSub =>
      'Markierte Seiten werden als Bilder neu aufgebaut: Text, Vektorinhalte, Anmerkungen und Formularfelder verschwinden. Andere Seiten werden unverändert übernommen.';

  @override
  String get redactSanitizeVerify => 'Ergebnis geprüft';

  @override
  String get redactSanitizeVerifySub =>
      'Die neue Datei wird erneut geöffnet und geprüft: Geschwärzte Seiten enthalten keinen Text, gesuchte Begriffe sind weg. Schlägt eine Prüfung fehl, wird nichts gespeichert.';

  @override
  String organizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Änderungen anwenden & exportieren ($count Seiten)', one: 'Änderungen anwenden & exportieren (1 Seite)');
    return '$_temp0';
  }

  @override
  String get organizeAddFiles => 'Dateien hinzufügen / zusammenführen';

  @override
  String get organizeInsertBlank => 'Leere Seite einfügen';

  @override
  String get organizeRotateAll => 'Alle drehen';

  @override
  String organizeSelectedOf(int count, int total) {
    return '$count von $total ausgewählt';
  }

  @override
  String get organizeBlankPage => 'Leere Seite';

  @override
  String get organizeExtractShort => 'Extrahieren';

  @override
  String get tocOutline => 'Dokumentgliederung';

  @override
  String get tocPageBookmarks => 'Seitenlesezeichen';

  @override
  String get tocOpenPage => 'Diese Seite öffnen';

  @override
  String get tocExpandAll => 'Alle aufklappen';

  @override
  String get tocCollapseAll => 'Alle zuklappen';

  @override
  String get tocNoMatch => 'Kein Eintrag passt zu deiner Suche.';

  @override
  String tocPageChip(int page) {
    return 'S. $page';
  }

  @override
  String get tocBookmarkPage => 'Diese Seite in PDF NOVA merken';

  @override
  String get tocNoBookmarks =>
      'Noch keine Seitenlesezeichen. Setze sie beim Lesen oder mit dem Stern neben einem Gliederungseintrag. Lesezeichen bleiben in PDF NOVA, die Gliederung wird im PDF gespeichert.';

  @override
  String get tocAddToOutline => 'Zur Gliederung hinzufügen';

  @override
  String tocEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Einträge', one: '1 Eintrag', zero: 'Keine Einträge');
    return '$_temp0';
  }

  @override
  String get tocAddShort => 'Eintrag';

  @override
  String get tocSearchHint => 'Überschriften oder Lesezeichen suchen…';

  @override
  String get extractImagesEmbeddedTitle => 'Eingebettete Bilder, keine ganzen Seiten';

  @override
  String get extractImagesWholePages => 'Stattdessen ganze Seiten in Bilder umwandeln';

  @override
  String get extractImagesZoom => 'Vergrößern';

  @override
  String extractImagesPage(int page) {
    return 'Seite $page';
  }

  @override
  String extractImagesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bilder exportieren', one: '1 Bild exportieren', zero: 'Bilder zum Exportieren auswählen');
    return '$_temp0';
  }

  @override
  String extractImagesSelected(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bilder ausgewählt • $size', one: '1 Bild ausgewählt • $size');
    return '$_temp0';
  }

  @override
  String get extractImagesScanning => 'Bilder werden gesucht…';

  @override
  String extractImagesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bilder gefunden', one: '1 Bild gefunden', zero: 'Keine Bilder');
    return '$_temp0';
  }

  @override
  String get extractImagesNoneBody => 'Die Seiten bestehen nur aus Text und Vektorzeichnungen. Um Bilder der Seiten zu erhalten, wandle sie in JPG oder PNG um.';

  @override
  String extractImagesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bilder', one: '1 Bild');
    return '$_temp0';
  }

  @override
  String get extractImagesSettings => 'Exporteinstellungen';

  @override
  String get extractImagesFormat => 'Format';

  @override
  String get extractImagesOriginal => 'Original';

  @override
  String get extractImagesSkipSmall => 'Winzige Bilder überspringen';

  @override
  String get extractImagesSkipSmallSub => 'Abstandhalter, Aufzählungszeichen und Symbole unter 100 px';

  @override
  String extractImagesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ausgeblendet', one: '1 ausgeblendet');
    return '$_temp0';
  }

  @override
  String get designScope => 'Anwenden auf';

  @override
  String get designSkipFirst => 'Alle außer Deckblatt';

  @override
  String get designFirstOnly => 'Nur erste Seite';

  @override
  String get designCustomRange => 'Eigener Bereich';

  @override
  String get designType => 'Art';

  @override
  String get designTypeText => 'Text';

  @override
  String get designTypeLogo => 'Logo';

  @override
  String get designPickLogo => 'Logobild auswählen';

  @override
  String get designPickLogoSub => 'PNG mit Transparenz wirkt am besten';

  @override
  String get designStampPresets => 'Stempel';

  @override
  String get designNewStamp => 'Text für neuen Stempel';

  @override
  String get designLayout => 'Anordnung';

  @override
  String get designSingle => 'Einzeln';

  @override
  String get designTiled => 'Gekachelt';

  @override
  String get designOrientation => 'Ausrichtung';

  @override
  String get designDiagonal => 'Diagonal';

  @override
  String get designHorizontal => 'Waagerecht';

  @override
  String get designTilt => 'Neigung';

  @override
  String get letterheadSource => 'Briefkopf oder Hintergrund';

  @override
  String get letterheadPdfSub => 'Erste Seite eines PDFs, hinter jede Seite gelegt';

  @override
  String get letterheadImageSub => 'Ein Bild (PNG oder JPEG), hinter jede Seite gelegt';

  @override
  String get compareActive => 'Aktiver Vergleich';

  @override
  String get compareSwap => 'Tauschen';

  @override
  String get compareExport => 'Diff-Bericht exportieren (PDF / Text)';

  @override
  String comparePageCounts(int a, int b) {
    return 'Seitenzahl unterschiedlich: $a gegenüber $b';
  }

  @override
  String get compareListView => 'Liste';

  @override
  String get comparePageMap => 'Seitenübersicht';

  @override
  String get compareFilterAll => 'Alle';

  @override
  String get compareFilterAdded => 'Hinzugefügt';

  @override
  String get compareFilterRemoved => 'Gelöscht';

  @override
  String get compareBoth => 'Beides';

  @override
  String get compareOnePdfOnly => 'Nur in einem PDF';

  @override
  String get compareUnchanged => 'unverändert';

  @override
  String comparePagesAnalyzed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten analysiert', one: '1 Seite analysiert');
    return '$_temp0';
  }

  @override
  String get compareScopeTitle => 'Was verglichen wird';

  @override
  String get compareScopeBody =>
      'Der Text jeder Seite Wort für Wort, Seiten, die nur in einer Datei vorkommen, Seitengrößen und Dokumenteigenschaften. Mit „Leerraum & Formatierung ignorieren“ zählen am Zeilenende getrennte Wörter sowie typografische Anführungszeichen oder Striche nicht als Änderung. Bilder und Farben werden nicht verglichen.';

  @override
  String get extractTabReceipts => 'Belege & Rechnungen';

  @override
  String get extractTabTables => 'Datentabellen';

  @override
  String get tablesEditCell => 'Zelle bearbeiten';

  @override
  String get tablesHintEdit =>
      'Tabellen werden anhand der Textausrichtung erkannt: Prüfe sie. Tippe auf einen Tabellentitel, um ihn ein- oder auszuschließen, und auf eine Zelle, um sie zu korrigieren.';

  @override
  String get tablesAddRow => 'Zeile hinzufügen';

  @override
  String get tablesOutput => 'Ausgabeformat';

  @override
  String get tablesCsv => 'Kommagetrennt (.csv)';

  @override
  String get tablesCsvSub => 'Eine Datei pro Tabelle, lässt sich überall öffnen';

  @override
  String get tablesXlsx => 'Microsoft Excel (.xlsx)';

  @override
  String get tablesXlsxSub => 'Eine Arbeitsmappe, ein Blatt pro Tabelle; Beträge als Zahlen gespeichert';

  @override
  String tablesExportXlsx(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tabellen nach Excel exportieren',
      one: '1 Tabelle nach Excel exportieren',
      zero: 'Tabellen zum Exportieren auswählen',
    );
    return '$_temp0';
  }

  @override
  String get receiptExportXlsx => 'Nach Excel exportieren (.xlsx)';

  @override
  String get receiptExtracted => 'Erkannte Felder';

  @override
  String receiptFieldsFound(int count, int total) {
    return '$count von $total Feldern gefunden';
  }

  @override
  String get repairChecking => 'Wird geprüft…';

  @override
  String get repairUnreadable => 'Nicht lesbar';

  @override
  String get repairHealthy => 'Keine Schäden';

  @override
  String get repairIssues => 'Probleme gefunden';

  @override
  String get repairDiagnostics => 'Strukturprüfung';

  @override
  String get repairDiagnosticsSub => 'Was PDF NOVA in dieser Datei lesen kann, auf diesem Gerät geprüft';

  @override
  String get repairHeader => 'PDF-Kopf';

  @override
  String get repairEof => 'Dateiende-Markierung';

  @override
  String get repairEngine => 'Öffnet sich in der Reparatur-Engine';

  @override
  String get repairStrict => 'Strenger Parser';

  @override
  String get repairMissing => 'Fehlt';

  @override
  String get repairFound => 'Vorhanden';

  @override
  String get repairFailed => 'Fehlgeschlagen';

  @override
  String get repairOk => 'Lesbar';

  @override
  String get repairCantTitle => 'Diese Datei kann hier nicht repariert werden';

  @override
  String get repairCantBody =>
      'Die PDF NOVA-Engine kann sie gar nicht öffnen, daher gibt es nichts zum Wiederaufbauen. Die Datei ist vielleicht abgeschnitten, kein PDF oder zu stark beschädigt für eine Reparatur auf dem Gerät. Besorge dir eine neue Kopie von der Quelle.';

  @override
  String get repairHealthyTitle => 'Dieses PDF scheint in Ordnung';

  @override
  String get repairHealthyBody => 'Es wurden keine Strukturschäden gefunden. Ein Neuaufbau schreibt die Struktur trotzdem neu, was Apps helfen kann, die es weiterhin nicht öffnen.';

  @override
  String get repairMode => 'Wiederaufbaumodus';

  @override
  String get repairRebuild => 'Struktur neu aufbauen';

  @override
  String get repairRebuildSub => 'Schreibt Querverweistabelle und Seitenbaum in eine neue Datei. Text, Bilder und Vektorqualität bleiben erhalten.';

  @override
  String get repairRaster => 'Seiten als Bilder neu aufbauen';

  @override
  String get repairRasterSub =>
      'Zeichnet jede noch darstellbare Seite als Bild neu. Für stark beschädigte Grafikinhalte; Text ist danach nicht mehr auswählbar, fehlerhafte Seiten werden übersprungen.';

  @override
  String get repairText => 'Nur Text retten';

  @override
  String get repairTextSub => 'Übernimmt den lesbaren Text in ein neues, einfaches PDF. Layout und Bilder gehen verloren.';

  @override
  String get repairVerifying => 'Reparierte Datei wird geprüft…';

  @override
  String get repairLocal => 'Auf diesem Gerät repariert; die Datei wird nie hochgeladen. Das Original bleibt unverändert.';

  @override
  String get webAddress => 'Webadresse';

  @override
  String get webLayout => 'Seitenlayout';

  @override
  String get webOrientation => 'Ausrichtung';

  @override
  String get webPortrait => 'Hochformat';

  @override
  String get webLandscape => 'Querformat';

  @override
  String get webMargins => 'Ränder';

  @override
  String get webMarginsSub => 'Etwa 1,3 cm um die Seite; aus für randlos';

  @override
  String get webStampSource => 'Quelladresse & Datum hinzufügen';

  @override
  String get webStampSourceSub => 'Kleine Zeile unten auf jeder Seite';

  @override
  String get webPrivacyTitle => 'Von deinem Telefon geladen';

  @override
  String get webLimitsTitle => 'Was erfasst wird';

  @override
  String get convertTabFromPdf => 'PDF in andere Formate';

  @override
  String get convertTabToPdf => 'Dokumente in PDF';

  @override
  String convertAccepted(String formats) {
    return 'Unterstützt: $formats';
  }

  @override
  String get convertOfficeFormats => 'Office-Formate';

  @override
  String get convertWord => 'Word (.docx)';

  @override
  String get convertWordSub => 'Text und Layout, in Word bearbeitbar';

  @override
  String get convertExcel => 'Excel (.xlsx)';

  @override
  String get convertExcelSub => 'Tabellen und Text als Tabellenzellen';

  @override
  String get convertPowerPoint => 'PowerPoint (.pptx)';

  @override
  String get convertPowerPointSub => 'Jede Seite als Folie';

  @override
  String get convertOtherTools => 'Weitere Umwandlungen';

  @override
  String get convertImages => 'Bilder (JPG / PNG)';

  @override
  String get convertImagesSub => 'Jede Seite als Bild';

  @override
  String get convertCsv => 'Tabellen in CSV / Excel';

  @override
  String get convertCsvSub => 'Erkannte Tabellen, vor dem Export bearbeitbar';

  @override
  String get convertPickFirst => 'Wähle zuerst ein PDF';

  @override
  String get readPlaying => 'Wiedergabe';

  @override
  String get readPaused => 'Pausiert';

  @override
  String readMinutesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Etwa $count Min. auf dieser Seite', one: 'Etwa 1 Min. auf dieser Seite', zero: 'Weniger als eine Minute auf dieser Seite');
    return '$_temp0';
  }

  @override
  String readSleepAt(String time) {
    return 'Stoppt um $time';
  }

  @override
  String get readTapHint => 'Tippe auf einen Satz der Seite, um dort weiterzulesen';

  @override
  String get readVoice => 'Stimme';

  @override
  String get readNoVoices => 'Für diese Sprache wurden keine Stimmen gefunden. Installiere eine unter Android-Einstellungen → Sprachausgabe.';

  @override
  String get readVoiceSpeed => 'Stimme & Tempo';

  @override
  String get readPitch => 'Tonhöhe';

  @override
  String get readVoiceDefault => 'Standardstimme';

  @override
  String get readSleepOff => 'Kein Sleep-Timer';

  @override
  String readSleepMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get formsTabFill => 'Ausfüllen';

  @override
  String get formsTabBuild => 'Formular-Editor';

  @override
  String formsCompleted(int done, int total) {
    return '$done von $total Feldern ausgefüllt';
  }

  @override
  String get formsJumpEmpty => 'Nächstes leeres';

  @override
  String get formsSignTitle => 'Dieses Dokument unterschreiben';

  @override
  String get formsSignSub => 'Unterschriftsfelder werden in „PDF signieren“ unterschrieben (gezeichnet, getippt oder als Bild)';

  @override
  String get formFieldDropdown => 'Auswahlliste';

  @override
  String get formDropdownOptions => 'Auswahlmöglichkeiten';

  @override
  String get formDropdownOptionsHint => 'Ja, Nein, Vielleicht';

  @override
  String get formRename => 'Umbenennen';

  @override
  String get studyReading => 'Wird gelesen…';

  @override
  String get studyTextReady => 'Text bereit';

  @override
  String get studyHowMany => 'Wie viele';

  @override
  String get studyShuffle => 'Mischen';

  @override
  String get studyExportAnki => 'Anki-Deck (CSV)';

  @override
  String get studyExportPdf => 'Als PDF exportieren';

  @override
  String studyCardsRated(int done, int total) {
    return '$done von $total Karten bewertet';
  }

  @override
  String studyMastery(int percent) {
    return 'Beherrschung $percent %';
  }

  @override
  String get studyHard => 'Schwer';

  @override
  String get studyGood => 'Gut';

  @override
  String get studyMastered => 'Sitzt';

  @override
  String get translateSingle => 'Ein Dokument';

  @override
  String get translateAcross => 'Mehrere Dokumente';

  @override
  String get translateWhat => 'Was übersetzen';

  @override
  String get translateFromAuto => 'Quelle: erkannt';

  @override
  String get translateOnly => 'Übersetzung';

  @override
  String get translateSideBySide => 'Nebeneinander';

  @override
  String get translateOriginal => 'Original';

  @override
  String get translateSaveBilingual => 'Zweisprachiges PDF speichern';

  @override
  String get translateLayoutNote => 'Gespeicherte PDFs enthalten nur den Text; das ursprüngliche Layout bleibt nicht erhalten.';

  @override
  String get findWholeWord => 'Nur ganzes Wort';

  @override
  String get replaceCaseAsTyped => 'Wie eingegeben';

  @override
  String get replaceCaseMatch => 'Schreibweise übernehmen';

  @override
  String get replaceCaseUpper => 'GROSSBUCHSTABEN';

  @override
  String get replaceCaseTitle => 'Erster Buchstabe Groß';

  @override
  String get findOptions => 'Suchoptionen';

  @override
  String get findPagePreview => 'Seitenvorschau';

  @override
  String get findPrev => 'Vorheriger Treffer';

  @override
  String get findNext => 'Nächster Treffer';

  @override
  String findMatchOf(int n, int total) {
    return 'Treffer $n von $total';
  }

  @override
  String get findShowOriginal => 'Original markiert';

  @override
  String get findShowReplaced => 'Vorschau ersetzt';

  @override
  String get replaceScope => 'Umfang der Ersetzung';

  @override
  String get replaceScopeAll => 'Alle Treffer ersetzen';

  @override
  String get replaceScopeCurrent => 'Nur aktuellen Treffer ersetzen';

  @override
  String get replaceScopePages => 'Nur ausgewählte Seiten';

  @override
  String get replaceScopePagesSub => 'Eigener Bereich, z. B. 1-5, 12';

  @override
  String get findByPage => 'Treffer pro Seite';

  @override
  String findPageMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Treffer', one: '1 Treffer');
    return '$_temp0';
  }

  @override
  String replaceConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Vorkommen ersetzen?', one: '1 Vorkommen ersetzen?');
    return '$_temp0';
  }

  @override
  String replaceConfirmBody(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Auf $pages Seiten einer neuen Kopie. Das Original bleibt unverändert.',
      one: 'Auf 1 Seite einer neuen Kopie. Das Original bleibt unverändert.',
    );
    return '$_temp0';
  }

  @override
  String get replaceConfirmAction => 'Ersetzen';

  @override
  String replaceActionAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Alle ersetzen ($count Vorkommen)', one: '1 Vorkommen ersetzen', zero: 'Nichts zu ersetzen');
    return '$_temp0';
  }

  @override
  String get replaceActionCurrent => 'Diesen Treffer ersetzen';

  @override
  String replaceActionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Vorkommen ersetzen', one: '1 Vorkommen ersetzen', zero: 'Keine Treffer auf diesen Seiten');
    return '$_temp0';
  }

  @override
  String get insertNew => 'Neu';

  @override
  String insertResult(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten eingefügt • $total Seiten insgesamt', one: '1 Seite eingefügt • $total Seiten insgesamt');
    return '$_temp0';
  }

  @override
  String get insertResultScan => 'Die gescannten Seiten werden hier eingefügt.';

  @override
  String insertActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten einfügen', one: '1 Seite einfügen', zero: 'Seiten einfügen');
    return '$_temp0';
  }

  @override
  String get insertImages => 'Fotos';

  @override
  String get insertChooseImages => 'Fotos auswählen';

  @override
  String insertImagesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Fotos ausgewählt', one: '1 Foto ausgewählt');
    return '$_temp0';
  }

  @override
  String get insertImagesSub => 'Jedes Foto wird eine A4-Seite (JPG, PNG, WEBP; Transparenz auf Weiß).';

  @override
  String get insertPlain => 'Leer';

  @override
  String get insertLined => 'Liniert';

  @override
  String get insertGrid => 'Kariert';

  @override
  String get insertBefore => 'Vor Seite…';

  @override
  String get insertAfter => 'Nach Seite…';

  @override
  String get insertAtEnd => 'Am Ende';

  @override
  String get insertOrder => 'Neue Reihenfolge';

  @override
  String blankFoundShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count vermutlich leere Seiten', one: '1 vermutlich leere Seite', zero: 'Keine leeren Seiten');
    return '$_temp0';
  }

  @override
  String get blankMarkedRemove => 'Entfernen';

  @override
  String get blankKeep => 'Behalten';

  @override
  String blankInk(String percent) {
    return 'Tinte $percent %';
  }

  @override
  String get blankSensitivity => 'Erkennungsempfindlichkeit';

  @override
  String get blankStrict => 'Streng';

  @override
  String get blankStrictSub => 'Nur Seiten ganz ohne Tinte und Text.';

  @override
  String get blankSmart => 'Intelligent';

  @override
  String get blankSmartSub => 'Ignoriert Scannerstaub, Heftklammerlöcher und leichtes Durchscheinen der Rückseite.';

  @override
  String get blankAggressive => 'Gründlich';

  @override
  String get blankAggressiveSub => 'Markiert auch Seiten mit nur einer Kopf- oder Fußzeile oder Seitenzahl.';

  @override
  String get blankCandidates => 'Erkannte Seiten';

  @override
  String get blankKeepAll => 'Alle behalten';

  @override
  String get blankRemoveAll => 'Alle entfernen';

  @override
  String get blankReviewHint => 'Nichts wird gelöscht, bevor du anwendest. Tippe auf eine Seite, um sie zu behalten oder zu entfernen.';

  @override
  String get blankImpact => 'Ergebnis';

  @override
  String blankImpactBody(int removed, int total, int left) {
    return '$removed von $total Seiten entfernt • $left Seiten bleiben';
  }

  @override
  String get blankSaveRemoved => 'Entfernte Seiten auch speichern';

  @override
  String get blankSaveRemovedSub => 'Als eigenes PDF, für deine Unterlagen.';

  @override
  String get recolorPreview => 'Vorschau';

  @override
  String get recolorCompare => 'Mit dem Original vergleichen';

  @override
  String get recolorMode => 'Umwandlungsmodus';

  @override
  String get recolorGraySub => 'Weiche Graustufen für Fotos, Diagramme und Illustrationen.';

  @override
  String get recolorBwSub => 'Klare schwarze Tinte auf weißem Papier. Adaptiv, damit blasser Text und Unterschriften erhalten bleiben.';

  @override
  String get recolorAuto => 'Automatisches Dokument';

  @override
  String get recolorAutoSub => 'Macht das Papier weiß und die Tinte dunkel, Graustufen bleiben. Ideal für Scans und Fotos von Seiten.';

  @override
  String get recolorFineTune => 'Feineinstellung';

  @override
  String get recolorReset => 'Zurücksetzen';

  @override
  String get recolorContrast => 'Kontrast';

  @override
  String get recolorBrightness => 'Helligkeit';

  @override
  String get recolorThreshold => 'Schwarz-Weiß-Schwelle';

  @override
  String get recolorLighter => 'Heller';

  @override
  String get recolorDarker => 'Dunkler (behält blasse Spuren)';

  @override
  String get recolorBalanced => 'Ausgewogen';

  @override
  String get recolorNoteTitle => 'Durchsuchbar und druckfertig';

  @override
  String get resizeOriginal => 'Originalgröße';

  @override
  String get resizeFrom => 'Von';

  @override
  String get resizeTo => 'Auf';

  @override
  String get resizeCustom => 'Eigene';

  @override
  String get resizeWidth => 'Breite';

  @override
  String get resizeHeight => 'Höhe';

  @override
  String get resizeCustomRange => 'Zwischen 20 und 2000 mm';

  @override
  String get resizeAsPage => 'Wie jede Seite';

  @override
  String get resizeScaling => 'Inhaltsskalierung';

  @override
  String get resizeFit => 'Einpassen';

  @override
  String get resizeFitSub => 'Behält die Proportionen; weiße Ränder gleichen den Rest aus.';

  @override
  String get resizeFill => 'Strecken zum Füllen';

  @override
  String get resizeFillSub => 'Füllt das Blatt randlos; der Inhalt kann gestreckt wirken.';

  @override
  String get resizeCenter => '100 % behalten und zentrieren';

  @override
  String get resizeCenterSub => 'Ohne Skalierung: Platz wird ergänzt oder Ränder werden abgeschnitten.';

  @override
  String get splitMethod => 'Teilungsmethode';

  @override
  String get splitBookmarks => 'An Kapitel-Lesezeichen';

  @override
  String get splitNoChapters => 'Keine Kapitel zum Teilen';

  @override
  String get splitNoChaptersBody => 'Dieses PDF hat weniger als zwei Lesezeichen der obersten Ebene. Füge sie im Inhaltsverzeichnis hinzu oder teile nach Seitenbereichen.';

  @override
  String get splitNamePrefix => 'Dateiname der Teile';

  @override
  String get splitPageMap => 'Seitenübersicht';

  @override
  String splitPartShort(int n) {
    return 'Teil $n';
  }

  @override
  String cropApplyN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten zuschneiden', one: '1 Seite zuschneiden', zero: 'Seiten zum Zuschneiden wählen');
    return '$_temp0';
  }

  @override
  String cropConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten zuschneiden?', one: '1 Seite zuschneiden?');
    return '$_temp0';
  }

  @override
  String get cropNoContent => 'Auf dieser Seite wurde kein Inhalt gefunden.';

  @override
  String get cropAspect => 'Seitenverhältnis';

  @override
  String get cropFreeform => 'Frei';

  @override
  String get cropSquare => 'Quadrat 1:1';

  @override
  String get cropSnap => 'An Inhalt ausrichten';

  @override
  String get cropMargins => 'Ränder';

  @override
  String get cropLinked => 'Verknüpft';

  @override
  String get cropUnlinked => 'Je Seite';

  @override
  String get cropTop => 'Oben';

  @override
  String get cropBottom => 'Unten';

  @override
  String get cropLeft => 'Links';

  @override
  String get cropRight => 'Rechts';

  @override
  String get cropScope => 'Anwenden auf';

  @override
  String get cropOdd => 'Ungerade Seiten';

  @override
  String get cropEven => 'Gerade Seiten';

  @override
  String metaExifCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Fotos enthalten noch EXIF-Daten', one: '1 Foto enthält noch EXIF-Daten', zero: 'Kein Foto enthält EXIF-Daten');
    return '$_temp0';
  }

  @override
  String metaActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Einträge entfernen', one: '1 Eintrag entfernen', zero: 'Nichts ausgewählt');
    return '$_temp0';
  }

  @override
  String metaFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Einträge gefunden', one: '1 Eintrag gefunden', zero: 'Nichts gefunden');
    return '$_temp0';
  }

  @override
  String get metaPresets => 'Voreinstellungen';

  @override
  String get metaPresetAll => 'Alles entfernen';

  @override
  String get metaPresetKeepTitle => 'Titel & Autor behalten';

  @override
  String get metaCreatedNote => 'Das Erstellungsdatum eines PDFs lässt sich nicht löschen; ausgewählt wird es auf den 1. Januar 1970 gesetzt.';

  @override
  String get metaExif => 'EXIF-Daten von Fotos';

  @override
  String get metaExifNone => 'Kein eingebettetes Foto enthält EXIF-Daten.';

  @override
  String metaExifStrip(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'EXIF aus $count Fotos entfernen', one: 'EXIF aus 1 Foto entfernen');
    return '$_temp0';
  }

  @override
  String get metaExifStripSub => 'Kameramodell, GPS-Position und Aufnahmezeit. Die Fotos werden ohne diese Daten neu eingebettet; die Datei kann größer werden.';

  @override
  String get metaVerifyTitle => 'Nach der Bereinigung geprüft';

  @override
  String editPageItems(int count) {
    return 'Auf dieser Seite ($count)';
  }

  @override
  String get editPageItemsNone => 'Auf dieser Seite wurde noch nichts hinzugefügt.';

  @override
  String get editPageItemsTip => 'Elemente dieser Seite';

  @override
  String get annFlattenOnSave => 'Anmerkungen beim Speichern reduzieren';

  @override
  String get annFlattenOnSaveSub => 'Sie werden in die Seite eingebrannt und lassen sich danach nicht mehr bearbeiten oder entfernen.';

  @override
  String get editUseRedact => 'Schwärzen verwenden';

  @override
  String get editCoverColor => 'Abdeckfarbe';

  @override
  String get editSwapImage => 'Bild ersetzen';

  @override
  String get editImageAspectHint => 'Die Eckgriffe behalten die Proportionen.';

  @override
  String get coverWhite => 'Weiß';

  @override
  String get coverPaper => 'Papier';

  @override
  String get coverGray => 'Hellgrau';

  @override
  String get coverBlack => 'Schwarz';

  @override
  String get linkCantOpen => 'Dieser Link lässt sich auf diesem Telefon nicht öffnen.';

  @override
  String linkPageLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Links auf dieser Seite', one: '1 Link auf dieser Seite', zero: 'Keine Links auf dieser Seite');
    return '$_temp0';
  }

  @override
  String get linkVisibleFrame => 'Sichtbarer Rahmen';

  @override
  String get linkNew => 'Neu';

  @override
  String get linkEdited => 'Geändert';

  @override
  String get linkExisting => 'Bereits im PDF';

  @override
  String get linkTest => 'Link testen';

  @override
  String get duplexOrderTitle => 'Wie hast du den Stapel umgedreht?';

  @override
  String get duplexOrderBody => 'Die Rückseiten kommen automatisch hinter ihre Vorderseiten. Wähle, wie der Stapel umgedreht wurde, damit sie zum richtigen Blatt kommen.';

  @override
  String get duplexSameOrder => 'Gleiche Reihenfolge';

  @override
  String get duplexSameOrderSub => 'Wie eine Buchseite umgeblättert: Blatt 1 liegt oben, Rückseiten 2, 4, 6…';

  @override
  String get duplexReverseOrder => 'Umgekehrte Reihenfolge';

  @override
  String get duplexReverseOrderSub => 'Von oben nach unten gedreht: Das letzte Blatt liegt oben, Rückseiten …6, 4, 2.';

  @override
  String get duplexReviewHint => 'Vorder- und Rückseiten sind verschachtelt. Seiten falsch sortiert?';

  @override
  String get duplexFixOrder => 'Rückseiten umkehren';

  @override
  String get duplexFixed => 'Die Rückseiten wurden umgekehrt sortiert.';

  @override
  String get scanSpeedCareful => 'Sorgfältig';

  @override
  String get scanSpeedBalanced => 'Ausgewogen';

  @override
  String get scanSpeedFast => 'Schnell';

  @override
  String get scanIdCard => 'Ausweis • 2 Seiten';

  @override
  String get scanIdPassport => 'Reisepass-Seite';

  @override
  String get aiSearchAll => 'Alle PDFs durchsuchen';

  @override
  String get aiSearchAllHint => 'Wort oder Ausdruck';

  @override
  String get aiSearchAllAction => 'Suchen';

  @override
  String get aiCompareDocs => 'Dokumente vergleichen';

  @override
  String get aiConflicts => 'Widersprüche finden';

  @override
  String get aiCommonPoints => 'Gemeinsamkeiten';

  @override
  String get aiPromptCompare => 'Vergleiche diese Dokumente: Nenne ihre wichtigsten Gemeinsamkeiten und Unterschiede und gib für jeden Punkt Dokument und Seite an.';

  @override
  String get aiPromptConflicts => 'Wo widersprechen oder unterscheiden sich diese Dokumente? Vergleiche Pflichten, Haftungsgrenzen, Beträge, Daten und Fristen und nenne, welches Dokument was sagt.';

  @override
  String get aiPromptCommon => 'Was haben diese Dokumente gemeinsam? Nenne die gemeinsamen Punkte mit Dokument- und Seitenangaben.';

  @override
  String get aiCorpusTitle => 'Dokumente in diesem Chat';

  @override
  String aiCorpusMeta(int docs, int pages) {
    String _temp0 = intl.Intl.pluralLogic(docs, locale: localeName, other: '$docs PDFs • $pages Seiten', one: '1 PDF • $pages Seiten');
    return '$_temp0';
  }

  @override
  String get aiAddPdf => 'PDF hinzufügen';

  @override
  String get hfMarginTight => 'Schmal';

  @override
  String get hfMarginStandard => 'Standard';

  @override
  String get hfMarginSpacious => 'Großzügig';

  @override
  String get hfDividerHeader => 'Linie unter der Kopfzeile';

  @override
  String get hfDividerFooter => 'Linie über der Fußzeile';

  @override
  String get hfDividerSub => 'Eine dünne Linie in Textfarbe auf jeder Seite mit Kopf- oder Fußzeile';

  @override
  String get hfDateFormat => 'Datumsformat';

  @override
  String get pnTypeface => 'Schriftart';

  @override
  String get pnMargin => 'Abstand zum Rand';

  @override
  String get p2iJpgSub => 'Kleinere Dateien, ideal für Fotos und zum Teilen';

  @override
  String get p2iPngSub => 'Verlustfrei, scharfer Text und Linien';

  @override
  String get p2iScreenSub => 'Handys und Bildschirme, kleinste Dateien';

  @override
  String get p2iStandardSub => 'Scharf auf jedem Bildschirm, ausgewogene Größe';

  @override
  String get p2iPrintSub => 'Druckqualität, große Dateien';

  @override
  String get p2iGray => 'Graustufen';

  @override
  String get p2iGraySub => 'Schwarz-Weiß-Bilder, kleinere Dateien';

  @override
  String get p2iTapHint => 'Oder tippe unten auf die Seiten';

  @override
  String get p2iDestination => 'Ziel';

  @override
  String get p2iDestinationSub => 'Auch in der PDF NOVA-Bibliothek. Tippen, um den Ordner zu ändern';

  @override
  String get convertPageScope => 'Zu konvertierende Seiten';

  @override
  String get convertEngine => 'Konvertierungs-Engine';

  @override
  String get convertEngineLocalSub => 'Auf diesem Handy, nichts wird hochgeladen. Gescannte Seiten laufen durch OCR auf dem Gerät';

  @override
  String get convertEngineLocalNone => 'Auf diesem Gerät für dieses Format nicht verfügbar';

  @override
  String get convertEngineCloudSub => 'Bessere Layouttreue. Die Datei wird nach deiner Zustimmung hochgeladen';

  @override
  String get convertEngineCloudNone => 'PDF NOVA Cloud ist in diesem Build nicht eingerichtet';

  @override
  String get ocrSource => 'Quelle';

  @override
  String get ocrPhotos => 'Fotos';

  @override
  String get ocrPhotosSub => 'Stattdessen JPG- oder PNG-Bilder auswählen';

  @override
  String ocrPhotosPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Fotos ausgewählt. Tippen zum Ändern', one: '1 Foto ausgewählt. Tippen zum Ändern');
    return '$_temp0';
  }

  @override
  String ocrPhotoN(int n) {
    return 'Foto $n';
  }

  @override
  String ocrTextStats(int words, int parts) {
    String _temp0 = intl.Intl.pluralLogic(parts, locale: localeName, other: '$parts Seiten', one: '1 Seite');
    return '$words Wörter aus $_temp0';
  }

  @override
  String get ocrSearchHint => 'Im erkannten Text suchen';

  @override
  String ocrMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Treffer', one: '1 Treffer', zero: 'Keine Treffer');
    return '$_temp0';
  }

  @override
  String get aiTasksWithDeadline => 'Mit Frist';

  @override
  String get aiTasksWithAmount => 'Mit Betrag';

  @override
  String get aiTasksUnassigned => 'Ohne Zuständige';

  @override
  String get aiTasksExportCsv => 'Als CSV exportieren';

  @override
  String aiTasksExportCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Termine in den Kalender (.ics)', one: '1 Termin in den Kalender (.ics)', zero: 'Kalender (.ics): keine Daten');
    return '$_temp0';
  }

  @override
  String get aiTasksFileName => 'Aufgaben';

  @override
  String get aiTaskTask => 'Aufgabe';

  @override
  String get aiSourcePages => 'Quellseiten';

  @override
  String get aiSaveAsPdf => 'Als PDF speichern';

  @override
  String get aiSummaryFileName => 'Zusammenfassung';

  @override
  String studyAllDocs(int count) {
    return '$count Dokumente';
  }

  @override
  String get studyAddPdf => 'PDF hinzufügen';

  @override
  String get studyAskAcross => 'Diese Dokumente fragen';

  @override
  String get studyAskDoc => 'Dieses PDF fragen';

  @override
  String get aiStudyThese => 'Lernen & Quiz';

  @override
  String get readingPrefs => 'Leseeinstellungen';

  @override
  String get readingPaper => 'Papierfarbe';

  @override
  String get readingDay => 'Tag';

  @override
  String get readingSepia => 'Sepia';

  @override
  String get readingDusk => 'Dämmerung';

  @override
  String get readingOled => 'OLED';

  @override
  String get readingReflow => 'Umbrochener Text';

  @override
  String get readingReflowSub => 'Zeigt den Seitentext passend für deinen Bildschirm. Das PDF selbst bleibt unverändert';

  @override
  String get readingTextSize => 'Textgröße';

  @override
  String get readingLineSpacing => 'Zeilenabstand';

  @override
  String get readingNoText => 'Kein Text auf dieser Seite (vielleicht ein Scan). Schalte den Umbruch aus, um die Originalseite zu sehen.';

  @override
  String get translateScopePages => 'Seiten';

  @override
  String get translateOutputText => 'Das ist übersetzter Text, keine übersetzte Kopie des PDFs.';

  @override
  String get editFont => 'Schrift';

  @override
  String get editStyle => 'Stil';

  @override
  String get editChangeText => 'Text bearbeiten';

  @override
  String get toolCreatePdf => 'PDF erstellen';

  @override
  String get toolCreatePdfSub => 'Professionelle PDFs aus fertigen Vorlagen';

  @override
  String get settingsBackground => 'Hintergrund';

  @override
  String get settingsBackgroundSub => 'Nur App-Bildschirme, keine Dokumente';

  @override
  String get bgStandard => 'Standard';

  @override
  String get bgLavender => 'Lavendel';

  @override
  String get bgMist => 'Nebelblau';

  @override
  String get bgPearl => 'Perle';

  @override
  String get bgLinen => 'Leinen';

  @override
  String get bgBlush => 'Zartrosa';

  @override
  String get bgGradient => 'Dämmerung';

  @override
  String get tplTitle => 'Dokumentvorlagen';

  @override
  String get tplAllTemplates => 'Alle Vorlagen';

  @override
  String get tplSubtitle => 'Druckfertige Layouts zum Ausfüllen und Exportieren als PDF.';

  @override
  String get tplSearchHint => 'Lebensläufe, Rechnungen, Briefe suchen…';

  @override
  String get tplFreeFilter => 'Kostenlos';

  @override
  String get tplFree => 'GRATIS';

  @override
  String get tplNoResults => 'Keine Vorlagen gefunden';

  @override
  String get tplNoResultsBody => 'Versuche ein anderes Wort oder sieh dir alle Kategorien an.';

  @override
  String get tplResetFilters => 'Filter zurücksetzen';

  @override
  String get tplBlank => 'Leeres Dokument';

  @override
  String get tplBlankSub => 'Mit leerem Text statt einer Vorlage beginnen';

  @override
  String get tplProTitle => 'Pro-Vorlage';

  @override
  String get tplProBody => 'Dieses Design gehört zu PDF NOVA Pro. In jeder Kategorie gibt es auch kostenlose Vorlagen.';

  @override
  String get tplUpgrade => 'Auf Pro upgraden';

  @override
  String get tplFormatA4 => 'A4 · Vektor-PDF';

  @override
  String tplEditableFields(int count) {
    return '$count bearbeitbare Felder';
  }

  @override
  String get tplSampleNote => 'Die Vorschau zeigt Beispielinhalte. Im nächsten Schritt ersetzt du sie Feld für Feld.';

  @override
  String get tplUse => 'Vorlage verwenden';

  @override
  String get tplProIncluded => 'In PDF NOVA Pro enthalten';

  @override
  String get tplExport => 'PDF exportieren';

  @override
  String get tplHidePreview => 'Vorschau ausblenden';

  @override
  String get tplShowPreview => 'Vorschau einblenden';

  @override
  String get tplHintList => 'Ein Eintrag pro Zeile';

  @override
  String get tplHintRows => 'Je eine Zeile: Beschreibung | Menge | Preis';

  @override
  String get tplHintFigures => 'Je eine Zeile: Bezeichnung | Wert';

  @override
  String get tplHintEntries => 'Leerzeile zwischen Einträgen; die erste Zeile ist jeweils die Überschrift';

  @override
  String get tplCatCv => 'Lebenslauf';

  @override
  String get tplCatBusiness => 'Geschäftlich';

  @override
  String get tplCatInvoice => 'Rechnung';

  @override
  String get tplCatLetter => 'Brief';

  @override
  String get tplCatPlanner => 'Planer';

  @override
  String get tplCatReport => 'Bericht';

  @override
  String get tplCatForms => 'Formulare';

  @override
  String get tplCatEducation => 'Bildung';

  @override
  String get tplCatPersonal => 'Persönlich';

  @override
  String get tplCatChecklist => 'Checkliste';

  @override
  String get tplInvoiceWord => 'RECHNUNG';

  @override
  String get tplDescription => 'Beschreibung';

  @override
  String get tplQty => 'Menge';

  @override
  String get tplPrice => 'Preis';

  @override
  String get tplAmount => 'Betrag';

  @override
  String get tplSubtotal => 'Zwischensumme';

  @override
  String get tplTax => 'MwSt.';

  @override
  String get tplTotal => 'Gesamtbetrag';

  @override
  String get tplPreparedFor => 'Erstellt für';

  @override
  String get filesCloudDrives => 'Cloud-Speicher';

  @override
  String get cloudManage => 'Verwalten';

  @override
  String get cloudTitle => 'Cloud-Speicher';

  @override
  String get cloudSubGoogle => 'Private & Workspace-Dateien';

  @override
  String get cloudSubDropbox => 'Ordner & geteilte Links';

  @override
  String get cloudSubOneDrive => 'Privat & Microsoft 365';

  @override
  String get cloudSubSharePoint => 'Team-Bibliotheken';

  @override
  String get cloudProTitle => 'Cloud-Speicher ist Pro';

  @override
  String get cloudProBody => 'Öffne und speichere PDFs in Google Drive, Dropbox, OneDrive und SharePoint mit PDF NOVA Pro. Deine lokale Bibliothek bleibt kostenlos.';

  @override
  String get cloudNotConfigured => 'Konfiguration erforderlich';

  @override
  String cloudNotConfiguredBody(String drive) {
    return 'In dieser PDF NOVA-Version ist keine $drive-Anmeldung eingerichtet, daher ist keine Verbindung möglich. Es wurde nichts gesendet; Ihre Dateien bleiben auf diesem Gerät.';
  }

  @override
  String cloudConnected(String drive, String account) {
    return '$drive verbunden: $account';
  }

  @override
  String get cloudConnect => 'Verbinden';

  @override
  String get cloudHeroTitle => 'Überall öffnen und speichern';

  @override
  String get cloudHeroBody => 'Durchsuche deine Cloud-Speicher, öffne PDFs und speichere Ergebnisse zurück – ohne manuelles Herunterladen.';

  @override
  String get cloudProviders => 'Cloud-Anbieter';

  @override
  String get cloudLocalFirst => 'Lokal zuerst';

  @override
  String get cloudLocalFirstBody => 'Deine Bibliothek bleibt auf diesem Gerät. Eine Cloud wird nur für Dateien genutzt, die du auswählst.';

  @override
  String get tplFieldName => 'Vollständiger Name';

  @override
  String get tplFieldJobTitle => 'Position';

  @override
  String get tplFieldEmail => 'E-Mail';

  @override
  String get tplFieldPhone => 'Telefon';

  @override
  String get tplFieldLocation => 'Ort';

  @override
  String get tplFieldSummary => 'Zusammenfassung';

  @override
  String get tplFieldExperience => 'Berufserfahrung';

  @override
  String get tplFieldEducation => 'Ausbildung';

  @override
  String get tplFieldSkills => 'Kenntnisse';

  @override
  String get tplFieldLanguages => 'Sprachen';

  @override
  String get tplFieldTitle => 'Titel';

  @override
  String get tplFieldCompany => 'Unternehmen';

  @override
  String get tplFieldClient => 'Kunde';

  @override
  String get tplFieldDate => 'Datum';

  @override
  String get tplFieldOverview => 'Überblick';

  @override
  String get tplFieldScope => 'Leistungsumfang';

  @override
  String get tplFieldPricing => 'Preise';

  @override
  String get tplFieldCurrency => 'Währungssymbol';

  @override
  String get tplFieldTerms => 'Bedingungen';

  @override
  String get tplFieldContact => 'Kontakt';

  @override
  String get tplFieldFrom => 'Von';

  @override
  String get tplFieldBillTo => 'Rechnung an';

  @override
  String get tplFieldInvoiceNo => 'Rechnungsnummer';

  @override
  String get tplFieldDueDate => 'Fällig am';

  @override
  String get tplFieldItems => 'Positionen';

  @override
  String get tplFieldTaxRate => 'Steuersatz (%)';

  @override
  String get tplFieldNotes => 'Notizen';

  @override
  String get tplFieldTo => 'An';

  @override
  String get tplFieldSubject => 'Betreff';

  @override
  String get tplFieldBody => 'Brief';

  @override
  String get tplFieldClosing => 'Grußformel';

  @override
  String get tplFieldSignature => 'Unterschrift';

  @override
  String get tplFieldPeriod => 'Zeitraum';

  @override
  String get tplFieldGoals => 'Ziele';

  @override
  String get tplFieldTasks => 'Aufgaben';

  @override
  String get tplFieldSubtitle => 'Untertitel';

  @override
  String get tplFieldAuthor => 'Autor';

  @override
  String get tplFieldFigures => 'Kennzahlen';

  @override
  String get tplFieldConclusion => 'Fazit';

  @override
  String get tplFieldOrganization => 'Organisation';

  @override
  String get tplFieldIntro => 'Hinweise';

  @override
  String get tplFieldFormFields => 'Formularfelder';

  @override
  String get tplFieldConsent => 'Einverständnis';

  @override
  String get tplFieldCourse => 'Fach';

  @override
  String get tplFieldGrade => 'Klasse / Stufe';

  @override
  String get tplFieldTeacher => 'Lehrkraft';

  @override
  String get tplFieldObjectives => 'Lernziele';

  @override
  String get tplFieldQuestions => 'Fragen';

  @override
  String get tplFieldHighlights => 'Höhepunkte';

  @override
  String get tplFieldOwner => 'Verantwortlich';

  @override
  String get tplFieldChecklist => 'Checklistenpunkte';

  @override
  String get tplFieldProfile => 'Profil';

  @override
  String get settingsSecCloud => 'Cloud-Speicher & Synchronisierung';

  @override
  String get settingsCloudDrives => 'Verbundene Cloud-Speicher';

  @override
  String settingsDrivesConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count verbunden', one: '1 verbunden', zero: 'Keiner verbunden');
    return '$_temp0';
  }

  @override
  String settingsLibraryUsage(String size, String free) {
    return 'Bibliothek $size · $free frei auf diesem Gerät';
  }

  @override
  String get settingsSecSecurity => 'Sicherheit & Datenschutz';

  @override
  String get settingsLocalFirstBadge => 'Lokal zuerst';

  @override
  String get settingsOnDeviceOcr => 'OCR auf dem Gerät';

  @override
  String get settingsPageFormat => 'Standard-Seitenformat';

  @override
  String get settingsPageFormatSub => 'Seitengröße neuer PDFs';

  @override
  String get settingsPageA4 => 'ISO A4 (210×297 mm)';

  @override
  String get settingsPageLetter => 'US Letter (8,5×11 in)';

  @override
  String get settingsCompressionSub => 'Startstufe des Komprimieren-Werkzeugs';

  @override
  String get settingsSecSupport => 'Support';

  @override
  String get settingsHelpSub => 'Anleitungen und häufige Fragen';

  @override
  String get settingsQaBuild => 'QA-Build · Pro freigeschaltet';

  @override
  String get settingsStatLocal => 'Lokal';

  @override
  String get settingsStatCloudMode => 'Cloud';

  @override
  String get settingsStatProcessing => 'Verarbeitung';

  @override
  String get toolsAllTools => 'Alle Werkzeuge';

  @override
  String get toolsNoResultsBody => 'Kein Werkzeug passt. Versuche „komprimieren“, „zusammenführen“ oder „scannen“.';

  @override
  String get toolsViewAll => 'Alle Werkzeuge anzeigen';

  @override
  String get toolsSuggestTitle => 'Werkzeug nicht gefunden?';

  @override
  String get toolsSuggestBody => 'Sag uns, welches Werkzeug oder welchen Ablauf du brauchst.';

  @override
  String get toolsSuggest => 'Vorschlagen';

  @override
  String get findRegexInvalid => 'Ungültiger regulärer Ausdruck';

  @override
  String get findSearchParams => 'Suchparameter';

  @override
  String get findRegex => 'Regulärer Ausdruck';

  @override
  String get findIncludeComments => 'Kommentare einbeziehen';

  @override
  String get findCurrentOriginal => 'Aktuell: Original';

  @override
  String get findCurrentReplaced => 'Aktuell: Ersetzt';

  @override
  String get replaceBatch => 'Stapelverarbeitung';

  @override
  String get replaceRecommended => 'Empfohlen';

  @override
  String get findBackupTitle => 'Als neue Kopie speichern';

  @override
  String findCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Treffer in Kommentaren', one: '1 Treffer in Kommentaren');
    return '$_temp0';
  }

  @override
  String get findReviewEach => 'Einzeln prüfen';

  @override
  String get findIndexed => 'Indiziert';

  @override
  String get woStudio => 'Abdeck-Studio';

  @override
  String get woApply => 'Abdecken & speichern';

  @override
  String get woLayerOnly => 'Nur visuelle Abdeckung';

  @override
  String get woLayerBody => 'Masken verdecken Inhalte auf dem Bildschirm und im Druck, Text und Daten darunter werden aber nicht entfernt.';

  @override
  String get woSwitchRedact => 'Zu sicherem Schwärzen wechseln';

  @override
  String get woVector => 'Vektor';

  @override
  String get woScan => 'Scan';

  @override
  String get woShowMasks => 'Masken zeigen';

  @override
  String get woHideMasks => 'Zum Vergleich ausblenden';

  @override
  String get woMaskingStyle => 'Maskenstil';

  @override
  String get woDragToDraw => 'Zum Zeichnen über die Seite ziehen';

  @override
  String get woBox => 'Rechteck';

  @override
  String get woStrip => 'Textstreifen';

  @override
  String get woFreeform => 'Freihand-Radierer';

  @override
  String get woSurface => 'Maskenfarbe';

  @override
  String get woSampled => 'Aufgenommen';

  @override
  String get woEyedropper => 'Seitenfarbe aufnehmen';

  @override
  String get woGrain => 'Papier- / Scan-Struktur nachahmen';

  @override
  String get woGrainSub => 'Fügt feines Rauschen hinzu, damit die Maske in Scans verschwimmt';

  @override
  String get woFeather => 'Kantenweichheit';

  @override
  String woActive(int count) {
    return 'Masken auf der Seite ($count)';
  }

  @override
  String get woNewMask => 'Neue Maske';

  @override
  String get woSelected => 'Ausgewählt';

  @override
  String get woShowMask => 'Maske zeigen';

  @override
  String get woHideMask => 'Maske ausblenden (nicht angewendet)';

  @override
  String get woNoMasks => 'Noch keine Masken auf dieser Seite. Über die Seite ziehen oder eine Maske hinzufügen.';

  @override
  String get woZoomIn => 'Vergrößern';

  @override
  String get woZoomOut => 'Verkleinern';

  @override
  String get woZoomFit => 'Seite einpassen';

  @override
  String get annAddNote => 'Notiz zu dieser Markierung';

  @override
  String get annCallout => 'Sprechblase';

  @override
  String get annColAmber => 'Bernstein';

  @override
  String get annColCoral => 'Korallenrosa';

  @override
  String get annColGreen => 'Grün';

  @override
  String get annColIndigo => 'Indigo';

  @override
  String get annColInk => 'Tintenschwarz';

  @override
  String get annColLavender => 'Lavendel';

  @override
  String get annColMint => 'Mintgrün';

  @override
  String get annColRed => 'Rot';

  @override
  String get annColSky => 'Himmelblau';

  @override
  String get annColYellow => 'Neongelb';

  @override
  String get annCustomColor => 'Eigene Farbe';

  @override
  String get annErase => 'Radieren';

  @override
  String get annEraseHint => 'Tippe oder ziehe über eine Anmerkung, um sie zu entfernen. Rückgängig stellt sie wieder her.';

  @override
  String get annFilterAll => 'Alle';

  @override
  String get annFilterMarks => 'Markierungen';

  @override
  String get annFilterNotes => 'Notizen';

  @override
  String get annFlattenSave => 'Reduzieren & speichern';

  @override
  String get annMultiply => 'Multiplizieren-Modus';

  @override
  String get annMultiplySub => 'Textmarker-Striche lassen den Text darunter klar durchscheinen';

  @override
  String get annPalm => 'Handballen-Erkennung';

  @override
  String get annPalmSub => 'Sobald ein Stift die Seite berührt, zeichnet nur der Stift; Finger scrollen und zoomen';

  @override
  String get annSave => 'Anmerkungen speichern';

  @override
  String get annShapes => 'Formen';

  @override
  String get annStraighten => 'Formen begradigen';

  @override
  String get annStraightenSub => 'Macht aus freihändigen Rechtecken, Kreisen und Linien saubere Formen';

  @override
  String get annStrokeWidth => 'Strichstärke';

  @override
  String get annWidthBold => 'Dicke Linie';

  @override
  String get annWidthFine => 'Feine Linie';

  @override
  String get annWidthHair => 'Haarlinie';

  @override
  String get annWidthStd => 'Standardlinie';

  @override
  String annColorOf(String tool) {
    return 'Farbe: $tool';
  }

  @override
  String annOnPage(int count, int page) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Anmerkungen auf Seite $page', one: '1 Anmerkung auf Seite $page');
    return '$_temp0';
  }

  @override
  String get imgCrop => 'Zuschneiden';

  @override
  String imgZoom(int percent) {
    return 'Zoom: $percent %';
  }

  @override
  String get imgResetView => 'Ansicht zurücksetzen';

  @override
  String get imgStudio => 'Bild-Studio';

  @override
  String get imgEmbed => 'Bild reduzieren & einbetten';

  @override
  String get imgDiscard => 'Verwerfen';

  @override
  String get imgDiscardTitle => 'Bilder verwerfen?';

  @override
  String get imgDiscardBody => 'Die platzierten Bilder werden entfernt. Das PDF bleibt unverändert.';

  @override
  String imgActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bilder aktiv', one: '1 Bild aktiv', zero: 'Kein Bild auf dieser Seite');
    return '$_temp0';
  }

  @override
  String get imgSnapOn => 'Einrasten an';

  @override
  String get imgSnapOff => 'Einrasten aus';

  @override
  String get imgTapToEdit => 'Tippe auf ein Bild auf der Seite, um es zu bearbeiten.';

  @override
  String get imgSwap => 'Tauschen';

  @override
  String get imgCorners => 'Eckenrundung';

  @override
  String get imgCircle => 'Kreis';

  @override
  String get imgSquare => 'Eckig';

  @override
  String imgRounded(int points) {
    return '$points pt gerundet';
  }

  @override
  String get imgBorder => 'Rahmen & Kontur';

  @override
  String get imgBorderNone => 'Kein Rahmen';

  @override
  String get imgBlend => 'Mischmodus';

  @override
  String get imgBlendNormal => 'Normal';

  @override
  String get imgBlendMultiply => 'Multiplizieren';

  @override
  String get imgBlendDarken => 'Abdunkeln';

  @override
  String get imgBlendScreen => 'Negativ multiplizieren';

  @override
  String get imgBlendOverlay => 'Ineinanderkopieren';

  @override
  String get imgArrange => 'Anordnen & ausrichten';

  @override
  String get imgToFront => 'Nach vorne';

  @override
  String get imgToBack => 'Nach hinten';

  @override
  String get imgAlignTop => 'Oben ausrichten';

  @override
  String get imgAlignMiddle => 'Mittig ausrichten';

  @override
  String get imgAlignBottom => 'Unten ausrichten';

  @override
  String get imgCropReset => 'Ganzes Bild';

  @override
  String get linkActive => 'Aktiv';

  @override
  String get linkAppearance => 'Darstellung im Export';

  @override
  String get linkCanvas => 'Link-Bereiche & Platzierung';

  @override
  String get linkConfig => 'Link-Einstellungen';

  @override
  String get linkConfigSub => 'Ziel des Bereichs';

  @override
  String get linkDeselect => 'Auswahl aufheben';

  @override
  String get linkDestType => 'Zieltyp';

  @override
  String get linkDiscardBody => 'Neue Links werden entfernt, bearbeitete Links zurückgesetzt.';

  @override
  String get linkDiscardTitle => 'Link-Änderungen verwerfen?';

  @override
  String get linkDrawNew => 'Neuen Bereich zeichnen';

  @override
  String get linkExternal => 'Im externen Browser öffnen';

  @override
  String get linkExternalSub => 'Weblinks in der Browser-App testen';

  @override
  String get linkHttps => 'HTTPS';

  @override
  String get linkInteractive => 'Interaktiver Modus';

  @override
  String get linkInternalPage => 'Interne Seite';

  @override
  String get linkInvalid => 'Adresse prüfen';

  @override
  String get linkLookBox => 'Dezenter Rahmen';

  @override
  String get linkLookInvisible => 'Unsichtbarer Bereich';

  @override
  String get linkLookLine => 'Dezente Linie';

  @override
  String get linkMoveDown => 'Nach unten';

  @override
  String get linkMoveUp => 'Nach oben';

  @override
  String get linkPageSub => 'Seitensprung';

  @override
  String get linkPresentation => 'Darstellung des Bereichs';

  @override
  String get linkPulse => 'Drück-Effekt';

  @override
  String get linkPulseSub => 'PDF-Reader zeigen den Link beim Tippen eingedrückt';

  @override
  String get linkReorder => 'Neu ordnen';

  @override
  String get linkSelectHint => 'Wähle einen Link oder zeichne einen Bereich auf der Seite, um sein Ziel festzulegen.';

  @override
  String get linkTapToResize => 'Tippe auf einen Rahmen, um ihn zu verschieben oder zu skalieren';

  @override
  String get linkTargetEmail => 'E-Mail-Adresse';

  @override
  String get linkTargetPage => 'Zielseite';

  @override
  String get linkTargetPhone => 'Telefonnummer';

  @override
  String get linkTargetUrl => 'Ziel-URL';

  @override
  String get linkValid => 'Gültige Adresse';

  @override
  String get linkWebSub => 'Externe Website';

  @override
  String linkActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Links', one: '1 Link', zero: 'Keine Links');
    return '$_temp0';
  }

  @override
  String linkJumpTo(int page) {
    return 'Zu Seite $page';
  }

  @override
  String linkPageList(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Links auf Seite $page ($count)', zero: 'Links auf Seite $page');
    return '$_temp0';
  }

  @override
  String linksSaveEmbed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Änderungen speichern', one: '1 Änderung speichern', zero: 'Links speichern & einbetten');
    return '$_temp0';
  }

  @override
  String get batchAssembly => 'Speicher- & Zusammenstellmodus';

  @override
  String get batchAssemblyCompact => 'Stark komprimiertes Archiv';

  @override
  String get batchAssemblyCompactBadge => 'Web / E-Mail';

  @override
  String get batchAssemblyCompactSub => 'Kleineres durchsuchbares PDF zum Teilen';

  @override
  String get batchAssemblyImages => 'Als Bildstapel speichern';

  @override
  String get batchAssemblyImagesSub => 'Ein bearbeitetes Bild pro Seite, kein PDF';

  @override
  String get batchAssemblyPdf => 'Sofortige PDF-Erstellung';

  @override
  String get batchAssemblyPdfBadge => 'Durchsuchbar';

  @override
  String get batchAssemblyPdfSub => 'Deine Scanqualität, OCR-Textebene';

  @override
  String get batchBlank => 'Leere Blätter automatisch entfernen';

  @override
  String get batchBlankSub => 'Leere Trennblätter kommen nicht ins Ergebnis';

  @override
  String get batchBurstOff => 'Serienaufnahme aus';

  @override
  String get batchBurstOn => 'Automatische Serie';

  @override
  String get batchEmpty => 'Aufgenommene Seiten erscheinen hier.';

  @override
  String get batchFeeder => 'Seitenleiste';

  @override
  String get batchHandsFreeOff => 'Freihändig aus';

  @override
  String get batchHandsFreeOn => 'Freihand-Serie an';

  @override
  String get batchHaptic => 'Vibration pro Seite';

  @override
  String get batchHapticSub => 'Kurze Vibration bei jeder Aufnahme';

  @override
  String get batchHeader => 'Schnelleinzug & Stapelaufnahme';

  @override
  String get batchPause => 'Pause';

  @override
  String get batchResume => 'Fortsetzen';

  @override
  String get batchSensitivity => 'Wie lange die Seite ruhig liegen muss';

  @override
  String get batchSound => 'Akustisches Signal';

  @override
  String get batchSoundSub => 'Ein Klick bei jeder Seite';

  @override
  String get batchTelemetry => 'Live-Tempo';

  @override
  String get batchTrigger => 'Auslöser bei Stillstand';

  @override
  String get duplexAutoCollate => 'Auto-Sortierung';

  @override
  String get duplexAutoShutter => 'Automatisch auslösen bei Stillstand';

  @override
  String get duplexAutoShutterSub => 'Nimmt die Seite auf, sobald die Kanten ruhig sind';

  @override
  String get duplexBackToFronts => 'Zurück zu den Vorderseiten';

  @override
  String get duplexBacksCaps => 'Rückseiten (gerade)';

  @override
  String get duplexEngine => 'Automatische Verarbeitung';

  @override
  String get duplexFeedOrder => 'Reihenfolge der Rückseiten';

  @override
  String get duplexFeedOrderSub => 'Wie der Stapel umgedreht wurde, bestimmt die Reihenfolge der Rückseiten.';

  @override
  String get duplexFronts => 'Vorderseiten (ungerade)';

  @override
  String get duplexOrientationTip => 'Papier gleich ausgerichtet lassen und den ganzen Stapel einmal umdrehen.';

  @override
  String get duplexOutput => 'Ergebnis';

  @override
  String get duplexPhase1 => 'Phase 1: Vorderseiten';

  @override
  String get duplexPhase1Done => 'Phase 1: Vorderseiten fertig';

  @override
  String get duplexPhase2 => 'Phase 2: Rückseiten';

  @override
  String get duplexPipeline => 'Live-Verschachtelung';

  @override
  String get duplexReorderInReview => 'Neu ordnen';

  @override
  String get duplexRotateBacks => 'Kopfstehende Rückseiten drehen';

  @override
  String get duplexRotateBacksSub => 'Dreht die Rückseiten um 180° (Stapel längs gewendet)';

  @override
  String get duplexSkipBlank => 'Leere Seiten überspringen';

  @override
  String get duplexSkipBlankSub => 'Entfernt leere Rückseiten einseitiger Blätter';

  @override
  String get duplexStrip => 'Seitenfolge';

  @override
  String get scanAuto => 'AUTO';

  @override
  String get scanAutoEdge => 'Auto-Kanten aktiv';

  @override
  String get scanAutoOff => 'Auto-Aufnahme aus';

  @override
  String get scanAutoOn => 'Auto-Aufnahme an';

  @override
  String get scanBookOnly => 'Nur Buch';

  @override
  String get scanDeskew => 'Begradigen & Perspektive';

  @override
  String get scanDeskewSub => 'Richtet schräge Aufnahmen an den 4 Ecken gerade';

  @override
  String get scanEdgeActive => 'Kantenerkennung aktiv';

  @override
  String get scanLocalOnly => 'Auf diesem Gerät verarbeitet';

  @override
  String get scanOnDevice => 'Auf dem Gerät';

  @override
  String get scanOutputLayout => 'Seitenlayout';

  @override
  String get scanOutputProcessing => 'Ausgabe & Verarbeitung';

  @override
  String get scanPrintReady => 'Druckfertig';

  @override
  String get scanReady => 'Bereit';

  @override
  String get scanRetakeFront => 'Vorderseite neu';

  @override
  String get scanScanned => 'Gescannt';

  @override
  String get scanScanning => 'Wird gescannt…';

  @override
  String get scanSeparatePages => '2 getrennte Seiten';

  @override
  String get scanSeparatePagesSub => 'Eine Seite pro Blatt';

  @override
  String get scanSide1 => 'Seite 1 • Vorne';

  @override
  String get scanSide2 => 'Seite 2 • Hinten';

  @override
  String get scanSingleSheet => 'Ein Blatt';

  @override
  String get scanSingleSheetSub => 'Vorder- & Rückseite in echter Kartengröße';

  @override
  String get scanSpine => 'Buchrücken & Wölbung glätten';

  @override
  String get scanSpineSub => 'Begradigt gewölbte Zeilen am Buchrücken';

  @override
  String get scanStabilized => 'Stabile Aufnahme';

  @override
  String get scanStudio => 'Scan-Studio';

  @override
  String get scanTabBook => 'Buchdoppelseite';

  @override
  String get scanTabIdCard => 'Ausweis (2 Seiten)';

  @override
  String get scanTabPassport => 'Reisepass';

  @override
  String get scanTipBook => 'Drücke das Buch an den Rändern flach; beide Seiten werden am Bund getrennt.';

  @override
  String get scanTipId => 'Halte das Handy 20–30 cm entfernt über dunklem Untergrund und kippe es leicht gegen Spiegelungen.';

  @override
  String get scanTipReceipt => 'Lange Belege glatt streichen und das Bild füllen; verblasstes Thermopapier ohne Blitz scannen.';

  @override
  String get scanTipTitle => 'Gestochen scharfer Text?';

  @override
  String get scanTwoPagesSub => 'Jedes Foto einer Doppelseite ergibt zwei Seiten';

  @override
  String get scanWaiting => 'Wartet';

  @override
  String batchAcquired(int page) {
    return 'Seite $page aufgenommen';
  }

  @override
  String batchCached(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten aufgenommen', one: '1 Seite aufgenommen', zero: 'Noch keine Seiten');
    return '$_temp0';
  }

  @override
  String batchFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten verarbeiten', one: '1 Seite verarbeiten', zero: 'Fertig & verarbeiten');
    return '$_temp0';
  }

  @override
  String batchItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Elemente', one: '1 Element');
    return '$_temp0';
  }

  @override
  String batchRate(String seconds, int ppm) {
    return '$seconds s / Blatt • $ppm S/min';
  }

  @override
  String duplexBacksSub(String list) {
    return 'Rückseiten: Seiten $list';
  }

  @override
  String duplexCollate(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten zusammenstellen', one: '1 Seite zusammenstellen', zero: 'PDF zusammenstellen');
    return '$_temp0';
  }

  @override
  String duplexCollated(int percent) {
    return '$percent % sortiert';
  }

  @override
  String duplexFrontsSub(String list) {
    return 'Vorderseiten: Seiten $list';
  }

  @override
  String duplexOf(int done, int total) {
    return '$done von $total';
  }

  @override
  String duplexRetakeN(int page) {
    return '$page neu';
  }

  @override
  String duplexScannedCount(int count) {
    return '$count gescannt';
  }

  @override
  String duplexSheets(int sheets, int pages) {
    return 'Blätter: $sheets • Seiten: $pages';
  }

  @override
  String duplexStitched(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten zusammengefügt', one: '1 Seite zusammengefügt');
    return '$_temp0';
  }

  @override
  String scanConfidence(int percent) {
    return 'Kanten $percent %';
  }

  @override
  String scanPagesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten gescannt', one: '1 Seite gescannt', zero: 'Noch keine Seiten');
    return '$_temp0';
  }

  @override
  String scanReviewCombine(int done) {
    return 'Prüfen & kombinieren ($done/2)';
  }

  @override
  String get duplexStartBacks => 'Vorderseiten fertig: Rückseiten scannen';

  @override
  String get metaAudit => 'Prüfprotokoll erstellen (.json, SHA-256)';

  @override
  String get metaDiff => 'Wörterbuch-Diff';

  @override
  String get metaDiffHeader => 'Eigenschaften nach der Bereinigung';

  @override
  String get metaExifPhotos => 'Fotos mit Kameradaten';

  @override
  String get metaExposureHigh => 'Hohe Offenlegung';

  @override
  String get metaExposureLow => 'Geringe Offenlegung';

  @override
  String get metaFieldControls => 'Gefundene Einträge & Steuerung';

  @override
  String get metaGroupDevice => 'Software-Spuren';

  @override
  String get metaGroupExif => 'Geotags & EXIF';

  @override
  String get metaGroupIdentity => 'Autor & Beschreibung';

  @override
  String get metaGroupTimes => 'Zeitstempel';

  @override
  String get metaHideDiff => 'Ausblenden';

  @override
  String get metaLevel => 'Bereinigungsstufe';

  @override
  String get metaLocal => 'Auf diesem Gerät bereinigt. Nichts wird hochgeladen.';

  @override
  String get metaPreserve => 'Das Original bleibt unverändert (das bereinigte PDF ist eine neue Kopie)';

  @override
  String get metaPresetComplete => 'Vollständig entfernen';

  @override
  String get metaPresetCompleteSub => 'Löscht alle Eigenschaften und Foto-EXIF; das Erstelldatum wird auf 1970-01-01 gesetzt.';

  @override
  String get metaPresetLegal => 'Gerichtliche Einreichung';

  @override
  String get metaPresetLegalBadge => 'Behält Titel';

  @override
  String get metaPresetLegalSub => 'Behält Titel und Betreff; entfernt Autor, Software, Stichwörter, Daten und EXIF.';

  @override
  String get metaPresetSelective => 'Selektiv';

  @override
  String get metaPresetSelectiveSub => 'Behält Titel und Autor; entfernt Software-Spuren, Stichwörter, Daten und EXIF.';

  @override
  String get metaShowDiff => 'Anzeigen';

  @override
  String get metaSpoof => 'Ersetzen';

  @override
  String get metaSpoofBody => 'Statt sie zu leeren, erhält die Eigenschaft diesen neutralen Wert.';

  @override
  String get metaSpoofClear => 'Stattdessen entfernen';

  @override
  String get metaSpoofHint => 'z. B. Dokument';

  @override
  String get metaSpoofHintAuthor => 'z. B. Anonym';

  @override
  String get metaWipeAll => 'Alle Metadaten löschen (1 Tipp)';

  @override
  String metaApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Änderungen anwenden', one: '1 Änderung anwenden', zero: 'Änderungen anwenden');
    return '$_temp0';
  }

  @override
  String metaExposure(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Einträge', one: '1 Eintrag');
    return '$level • $_temp0';
  }

  @override
  String metaPresetCount(int count) {
    return '$count Vorgaben';
  }

  @override
  String metaSelectedOf(int selected, int total) {
    return '$selected / $total ausgewählt';
  }

  @override
  String metaSpoofTitle(String field) {
    return '$field ersetzen';
  }

  @override
  String get recolorApplyTo => 'Anwenden auf:';

  @override
  String get recolorBleed => 'Durchscheinen entfernen';

  @override
  String get recolorBleedSub => 'Macht schwache Spuren der Rückseite weiß (Duplex-Scans).';

  @override
  String get recolorChangeFile => 'Anderes Dokument wählen';

  @override
  String get recolorColorBlind => 'Für Farbenblindheit optimiert';

  @override
  String get recolorColorBlindSub => 'Andere Helligkeitsgewichte, damit Rot und Grün in Diagrammen nicht dasselbe Grau werden.';

  @override
  String get recolorColour => 'Farbe';

  @override
  String get recolorDarkerEnd => 'Dunkler (kräftige Tinte)';

  @override
  String get recolorDither => 'Rasterung (Halbton)';

  @override
  String get recolorDitherSub => 'Erhält Mitteltöne als feine Punkte in Schwarz-Weiß, für Thermodrucker und Fax.';

  @override
  String get recolorEstSize => 'Geschätzte Größe';

  @override
  String get recolorFit => 'Einpassen';

  @override
  String get recolorFromColour => 'aus Farbe';

  @override
  String get recolorGrayShort => 'Grau';

  @override
  String get recolorInk => 'Tintendeckung';

  @override
  String get recolorInkSub => 'diese Seite';

  @override
  String get recolorInvert => 'Invertieren (weiß auf schwarz)';

  @override
  String get recolorInvertSub => 'Zum Lesen bei Nacht';

  @override
  String get recolorLighterEnd => 'Heller (Papier sauber)';

  @override
  String get recolorOneBit => '1 Bit';

  @override
  String get recolorOriginal => 'Original';

  @override
  String get recolorProof => 'Vergleichsvorschau';

  @override
  String get recolorStamps => 'Stempel dunkel halten';

  @override
  String get recolorStampsSub => 'Rote und blaue Tinte verblasst nicht';

  @override
  String recolorAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Alle Seiten (1–$count)', one: 'Alle Seiten (1)');
    return '$_temp0';
  }

  @override
  String recolorApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten umwandeln', one: '1 Seite umwandeln');
    return '$_temp0';
  }

  @override
  String recolorBleedValue(int percent) {
    return '$percent % bereinigt';
  }

  @override
  String recolorCurrentPage(int page) {
    return 'Diese Seite ($page)';
  }

  @override
  String recolorLarger(int percent) {
    return '+$percent % größer';
  }

  @override
  String recolorModesCount(int count) {
    return '$count Modi';
  }

  @override
  String recolorOriginalInfo(String size) {
    return 'Original: Farbe • $size';
  }

  @override
  String recolorSaved(int percent) {
    return '−$percent % gespart';
  }

  @override
  String get aiActions => 'Aufgaben';

  @override
  String get aiActiveCorpus => 'Aktiver Korpus';

  @override
  String get aiAddToCalendar => 'Zum Kalender';

  @override
  String get aiAllTasks => 'Alle Aufgaben';

  @override
  String get aiAskCopilot => 'Copilot fragen';

  @override
  String get aiCopyText => 'Text kopieren';

  @override
  String get aiCrossDoc => 'Dokumentübergreifend';

  @override
  String get aiDirectRefs => 'Direkte Verweise:';

  @override
  String get aiDueToday => 'Heute fällig';

  @override
  String get aiEngineCloud => 'PDF NOVA AI (Cloud)';

  @override
  String get aiEngineCloudSub => 'Relevante Passagen werden gesendet';

  @override
  String get aiEngineLocal => 'Engine auf dem Gerät';

  @override
  String get aiEngineLocalSub => 'Nichts verlässt das Gerät';

  @override
  String get aiExportCsvSub => 'Spalten: Zuständig, Frist, Betrag, Seite';

  @override
  String get aiExportIcal => 'Kalenderdatei (.ics)';

  @override
  String get aiExportIntegrations => 'Export & Integrationen';

  @override
  String get aiExportNote => 'Notiz exportieren';

  @override
  String get aiExtractionDone => 'Extraktion abgeschlossen';

  @override
  String get aiFigures => 'Finanzzahlen';

  @override
  String get aiFilterUpcoming => 'Anstehend';

  @override
  String get aiFilterUrgent => 'Dringend / überfällig';

  @override
  String get aiFollowUps => 'Vorgeschlagene Anschlussfragen';

  @override
  String get aiFooterCloud => 'PDF NOVA AI an • nur relevante Passagen werden gesendet';

  @override
  String get aiFooterLocal => 'Suche auf dem Gerät • nichts wird hochgeladen';

  @override
  String get aiGroupDue => 'Frist';

  @override
  String get aiGroupOwner => 'Zuständig';

  @override
  String get aiGroupPage => 'Seite';

  @override
  String get aiGroupedView => 'Sortiert nach';

  @override
  String get aiKeyDates => 'Wichtige Termine & Fristen';

  @override
  String get aiLenBalanced => 'Ausgewogen';

  @override
  String get aiLenConcise => 'Knapp';

  @override
  String get aiLenDeep => 'Ausführlich';

  @override
  String get aiModeBrief => 'Kurzfassung';

  @override
  String get aiModeBullets => 'Stichpunkte & Aufgaben';

  @override
  String get aiNoteFileName => 'Notiz';

  @override
  String get aiOverdue => 'Überfällig';

  @override
  String get aiPin => 'Anheften';

  @override
  String get aiPinned => 'Angeheftet';

  @override
  String get aiReadAloud => 'Vorlesen';

  @override
  String get aiReading => 'Wird gelesen…';

  @override
  String get aiReady => 'Bereit';

  @override
  String get aiRegenerate => 'Neu erstellen';

  @override
  String get aiRescan => 'Neu scannen';

  @override
  String get aiSaveBrief => 'Zusammenfassung speichern';

  @override
  String get aiShareList => 'Aufgabenliste teilen';

  @override
  String get aiShareListSub => 'Als Text an Mail, Chat oder Aufgaben-App';

  @override
  String get aiSummaryCaps => 'KI-Zusammenfassung';

  @override
  String get aiSummaryCapsLocal => 'Extrahierte Zusammenfassung';

  @override
  String get aiSynthesisMode => 'Zusammenfassungsmodus';

  @override
  String aiDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: 'In $days Tagen', one: 'In 1 Tag');
    return '$_temp0';
  }

  @override
  String aiExportTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Aufgaben exportieren (CSV)', one: '1 Aufgabe exportieren (CSV)', zero: 'Aufgaben exportieren (CSV)');
    return '$_temp0';
  }

  @override
  String aiFromDocs(int used, int total) {
    return 'Aus $used von $total Dokumenten';
  }

  @override
  String aiTookMs(int ms) {
    return '$ms ms';
  }

  @override
  String get cropAutoSnap => 'Auto-Snap';

  @override
  String get cropWorkspace => 'Arbeitsbereich';

  @override
  String get cropPresets => 'Seitenverhältnisse';

  @override
  String get cropCustomRatio => 'Eigenes Verhältnis';

  @override
  String get cropRatioWidth => 'Breite';

  @override
  String get cropRatioHeight => 'Höhe';

  @override
  String get cropTrimHeaders => 'Kopf- / Fußzeilen abschneiden';

  @override
  String get cropLess => '1 mm weniger';

  @override
  String get cropMore => '1 mm mehr';

  @override
  String get cropScopeEngine => 'Bereich & Einstellungen';

  @override
  String get cropCenter => 'Rahmen auf der Seite zentrieren';

  @override
  String get cropCenterSub => 'Hält links / rechts und oben / unten gleiche Ränder';

  @override
  String get cropVector => 'Vektorinhalt bleibt erhalten';

  @override
  String get cropVectorBadge => 'CropBox';

  @override
  String get resizeTagOriginal => 'Jede Seite behält ihre Größe';

  @override
  String get resizeTagA4 => 'Weltweiter Druckstandard';

  @override
  String get resizeTagPoster => 'Poster & Doppelseiten';

  @override
  String get resizeTagPocket => 'Taschenformat & Hefte';

  @override
  String get resizeTagJournal => 'Zeitschriften & Handbücher';

  @override
  String get resizeTagLetter => 'US-Standard';

  @override
  String get resizeTagLegal => 'Verträge & Formulare';

  @override
  String get resizeTagMemo => 'Memos & Briefe';

  @override
  String get resizeTagPlans => 'Zeichnungen & Pläne';

  @override
  String get resizeSimulator => 'Zielseiten-Simulator';

  @override
  String get resizeAspectShift => 'Formatabweichung';

  @override
  String get resizeNoShift => 'Keine';

  @override
  String get resizeTargetSize => 'Zielgröße';

  @override
  String get resizeScaleFactor => 'Skalierung';

  @override
  String get resizeTargetFormat => 'Ziel-Standardformat';

  @override
  String get resizeFamilyIso => 'ISO-Standard';

  @override
  String get resizeFamilyNa => 'Nordamerika';

  @override
  String get resizeFamilyArch => 'Architektur';

  @override
  String get resizeZoom => 'Manueller Zoom';

  @override
  String get resizeZoomMin => '50 % (verkleinern)';

  @override
  String get resizeZoomMax => '200 % (vergrößern)';

  @override
  String get resizeAnchor => 'Anker & Ausrichtung';

  @override
  String get resizeAnchorCenter => 'Mittig verankert';

  @override
  String get resizeAnchorCustom => 'Eigener Anker';

  @override
  String get resizeAnchorMiddle => 'Mitte';

  @override
  String get resizeAutoCenter => 'Auto-Zentrierung';

  @override
  String get resizeAutoCenterSub => 'Gleicher Abstand auf allen Seiten';

  @override
  String get resizeMirror => 'Bundsteg spiegeln';

  @override
  String get resizeMirrorSub => 'Tauscht links / rechts auf geraden Seiten';

  @override
  String get resizeVector => 'Vektorqualität bleibt erhalten';

  @override
  String resizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten anpassen', one: '1 Seite anpassen');
    return '$_temp0';
  }

  @override
  String resizeCurrent(String size) {
    return 'Aktuell: $size';
  }

  @override
  String blankChars(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Zeichen', one: '1 Zeichen', zero: 'kein Text');
    return '$_temp0';
  }

  @override
  String get blankMarked => 'Zum Löschen markiert';

  @override
  String get blankTag => 'LEER';

  @override
  String get blankInspect => 'Ansehen';

  @override
  String blankSelectAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Alle $count leeren Seiten auswählen', one: 'Leere Seite auswählen');
    return '$_temp0';
  }

  @override
  String get blankTolerance => 'Toleranz für Rauschen / Durchscheinen';

  @override
  String get blankTolMin => '0 % (Rohscan)';

  @override
  String get blankTolMid => '15 % (optimal)';

  @override
  String get blankTolMax => '40 % (starkes Durchscheinen)';

  @override
  String blankShowing(int shown, int total) {
    return '$shown von $total';
  }

  @override
  String get blankOnlyBlank => 'Nur leere';

  @override
  String get blankAllPages => 'Alle Seiten';

  @override
  String get blankPagesCut => 'Entfernte Seiten';

  @override
  String blankCutOf(int removed, int total) {
    return '$removed von $total';
  }

  @override
  String get blankCleanTotal => 'Bereinigt';

  @override
  String get blankThreshold => 'Tintenschwelle';

  @override
  String get blankInkWord => 'Tinte';

  @override
  String get blankSafety => 'Datensicherheit';

  @override
  String get blankSaveCopy => 'Als neue bereinigte Kopie speichern';

  @override
  String get splitAddRange => 'Neuen Bereich hinzufügen';

  @override
  String splitEditRange(int n) {
    return 'Bereich $n bearbeiten';
  }

  @override
  String get splitSuite => 'PDF-Operationen';

  @override
  String get splitChoose => 'Seiten wählen';

  @override
  String get splitReady => 'Bereit zum Teilen';

  @override
  String get splitHeadline => 'Datei teilen & segmentieren';

  @override
  String get splitSub => 'Bereiche, gleiche Teile, einzelne Seiten oder Kapitel; die Seiten werden unverändert kopiert.';

  @override
  String get splitEveryNSub => 'In gleiche Teile zerlegen';

  @override
  String splitEveryPageSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count einzelne PDF-Dateien', one: '1 PDF-Datei');
    return '$_temp0';
  }

  @override
  String get splitBookmarksSub => 'An Kapitelgrenzen teilen';

  @override
  String get splitSelectedSub => 'Ein PDF mit den angetippten Seiten';

  @override
  String splitMapShowing(int shown, int total) {
    return '($shown von $total)';
  }

  @override
  String splitExpand(int count) {
    return 'Alle $count zeigen';
  }

  @override
  String get splitCollapse => 'Einklappen';

  @override
  String get splitTapToCut => 'Tippe auf eine Seite, um dort einen Bereich zu beginnen';

  @override
  String splitOutputs(int count) {
    return 'Ausgabedateien ($count)';
  }

  @override
  String splitAllAllocated(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Alle $count Seiten zugeteilt', one: 'Die Seite ist zugeteilt');
    return '$_temp0';
  }

  @override
  String splitAllocated(int used, int total) {
    return '$used von $total Seiten';
  }

  @override
  String get splitNaming => 'Regel für Dateinamen';

  @override
  String get splitTokenName => 'Name';

  @override
  String get splitTokenRange => 'Bereich';

  @override
  String get splitTokenDate => 'Datum';

  @override
  String get splitZip => 'ZIP-Archiv erstellen';

  @override
  String get splitZipSub => 'Packt alle PDFs in eine einzige Datei';

  @override
  String get splitLossless => 'Seiten werden unverändert kopiert: keine Neukomprimierung, das Original bleibt unberührt.';

  @override
  String insertAfterN(int page) {
    return 'Nach S. $page';
  }

  @override
  String insertIndex(int index) {
    return 'An Position $index';
  }

  @override
  String insertSelectedOf(int selected, int total) {
    return '$selected von $total Seiten zum Einfügen gewählt';
  }

  @override
  String get insertChoose => 'Wählen';

  @override
  String get insertChange => 'Ändern';

  @override
  String get insertBlankPage => 'Leere Seite';

  @override
  String get insertBlankSub => 'Blanko, liniert, kariert';

  @override
  String get insertFromPdfTitle => 'Aus PDF';

  @override
  String get insertFromPdfSub => 'Seiten einer anderen Datei';

  @override
  String get insertCameraScan => 'Kamera-Scan';

  @override
  String get insertCameraScanSub => 'Neue Seiten scannen';

  @override
  String get insertGallery => 'Fotogalerie';

  @override
  String get insertTrack => 'Einfügeposition';

  @override
  String get insertRules => 'Integrationsregeln';

  @override
  String get insertConform => 'An die Seitengröße des Dokuments anpassen';

  @override
  String get insertConformSub => 'Skaliert die neuen Seiten proportional auf die Größe der vorhergehenden Seite';

  @override
  String get insertConformBlank => 'Leere Seiten übernehmen bereits die Größe der vorhergehenden Seite';

  @override
  String get tplPreviewPdf => 'PDF-Vorschau';

  @override
  String get tplCurrencyHint => 'Symbol oder Code, z. B. TND';

  @override
  String get tplPickDate => 'Datum wählen';

  @override
  String get tplRowDescription => 'Beschreibung';

  @override
  String get tplRowLabel => 'Bezeichnung';

  @override
  String get tplRowQty => 'Menge';

  @override
  String get tplRowRate => 'Preis';

  @override
  String get tplRowValue => 'Wert';

  @override
  String get tplAddLine => 'Position hinzufügen';

  @override
  String get tplAddRow => 'Zeile hinzufügen';

  @override
  String get tplUpdating => 'Aktualisiert';

  @override
  String get tplUpToDate => 'Aktuell';

  @override
  String get tplMiniPreview => 'Mini-Vorschau';

  @override
  String get tplValid => 'Gültig';

  @override
  String get tplEmpty => 'Leer';

  @override
  String get tplSecInfo => 'Dokumentinformationen';

  @override
  String get tplSecInfoSub => 'Titel, Nummern und Daten';

  @override
  String get tplSecPeople => 'Absender & Empfänger';

  @override
  String get tplSecPeopleSub => 'Personen, Firmen und Kontakte';

  @override
  String get tplSecTotals => 'Summen & Hinweise';

  @override
  String get tplSecTotalsSub => 'Aus den Positionen berechnet';

  @override
  String get tplSecContent => 'Inhalt';

  @override
  String get tplSecContentSub => 'Text und Listen';

  @override
  String get tplTaxRate => 'Steuer';

  @override
  String tplRowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Positionen', one: '1 Position');
    return '$_temp0';
  }

  @override
  String get organizeStudio => 'Ordnen & Zusammenführen';

  @override
  String get organizeExtractSelected => 'Auswahl extrahieren';

  @override
  String get organizeInserted => 'Eingefügt';

  @override
  String get organizeInsertPosition => 'Einfügeposition';

  @override
  String get tocDetectNone => 'Keine Überschriften im Text dieses PDFs gefunden.';

  @override
  String get tocDetectNoNew => 'Alle gefundenen Überschriften sind bereits in der Gliederung.';

  @override
  String tocDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Überschriften hinzugefügt', one: '1 Überschrift hinzugefügt');
    return '$_temp0';
  }

  @override
  String get tocReorder => 'Zum Umordnen ziehen';

  @override
  String tocChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Kapitel', one: '1 Kapitel', zero: 'Keine Kapitel');
    return '$_temp0';
  }

  @override
  String get tocOutlineShort => 'Gliederung';

  @override
  String get tocDetect => 'Aus Überschriften erkennen';

  @override
  String get tocDetecting => 'Überschriften werden gelesen…';

  @override
  String get protectTitle => 'Dokument schützen';

  @override
  String protectStandard(String name) {
    return '$name-Standard';
  }

  @override
  String protectChars(int count) {
    return '$count Zeichen';
  }

  @override
  String protectEntropy(int bits) {
    return 'Entropie: $bits Bit';
  }

  @override
  String get protectPrintNone => 'Nicht erlaubt';

  @override
  String get compareSide => 'Nebeneinander';

  @override
  String get compareHeat => 'Heatmap';

  @override
  String compareAddedN(int count) {
    return '$count hinzugefügt';
  }

  @override
  String compareDeletedN(int count) {
    return '$count gelöscht';
  }

  @override
  String compareReplacedN(int count) {
    return '$count ersetzt';
  }

  @override
  String compareNextChange(int index, int total) {
    return 'Nächste Änderung ($index/$total)';
  }

  @override
  String get compareFilters => 'Prüffilter';

  @override
  String get compareEngine => 'Wortvergleich lokal';

  @override
  String compareFilterAllN(int count) {
    return 'Alle Änderungen ($count)';
  }

  @override
  String compareFilterText(int count) {
    return 'Nur Text ($count)';
  }

  @override
  String compareFilterLayout(int count) {
    return 'Layout ($count)';
  }

  @override
  String compareFilterMeta(int count) {
    return 'Metadaten ($count)';
  }

  @override
  String get compareLayout => 'Seitengrößen';

  @override
  String get compareMetadata => 'Dokumenteigenschaften';

  @override
  String get compareNoLayout => 'Alle Seiten sind in beiden Dateien gleich groß.';

  @override
  String get compareNoMeta => 'Titel, Autor und die übrigen Eigenschaften stimmen überein.';

  @override
  String get compareNoChangesPage => 'Keine Änderungen auf dieser Seite.';

  @override
  String get compareIgnoreFmt => 'Leerraum & Formatierung ignorieren';

  @override
  String get compareIgnoreFmtSub => 'Unterdrückt scheinbare Zeilenumbruch-Änderungen';

  @override
  String get compareDistribution => 'Seitenübersicht';

  @override
  String compareCurrent(int page) {
    return 'Aktuell: Seite $page';
  }

  @override
  String get compareRemovedFrom => 'Aus der Basis entfernt';

  @override
  String get compareAddedIn => 'In der Überarbeitung hinzugefügt';

  @override
  String get compareModified => 'Wert geändert';

  @override
  String get compareExportPdf => 'PDF-Bericht';

  @override
  String get compareExportTxt => 'Textzusammenfassung';

  @override
  String get compareShare => 'Bericht teilen';

  @override
  String get receiptChangePage => 'Zu lesende Seite wählen';

  @override
  String get receiptKind => 'Beleg & Buchung';

  @override
  String receiptFirstPages(int count, int total) {
    return 'Seiten 1–$count von $total';
  }

  @override
  String get receiptParserReady => 'Lokale Auswertung bereit';

  @override
  String get receiptSourceText => 'Textebene';

  @override
  String get receiptSourceOcr => 'Lokale OCR';

  @override
  String get receiptCategory => 'Kategorie';

  @override
  String get receiptCatTravel => 'Reise & Unterkunft';

  @override
  String get receiptCatMeals => 'Verpflegung';

  @override
  String get receiptCatFuel => 'Kraftstoff & Transport';

  @override
  String get receiptCatOffice => 'Büro & Software';

  @override
  String get receiptCatUtilities => 'Nebenkosten & Telekom';

  @override
  String get receiptEditVendor => 'Händler bearbeiten';

  @override
  String get receiptCompleteness => 'Vollständigkeit';

  @override
  String get receiptLevelComplete => 'Vollständig';

  @override
  String get receiptLevelPartial => 'Teilweise — bitte prüfen';

  @override
  String get receiptLevelLow => 'Gering — Felder ergänzen';

  @override
  String get receiptItems => 'Positionen';

  @override
  String receiptItemsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Positionen erkannt. Tippe auf eine Zelle, um sie zu ändern.',
      one: '1 Position erkannt. Tippe auf eine Zelle, um sie zu ändern.',
    );
    return '$_temp0';
  }

  @override
  String get receiptNoItems => 'Keine Positionen gefunden. Füge Zeilen hinzu, um den Beleg aufzuschlüsseln.';

  @override
  String get receiptColDesc => 'Beschreibung';

  @override
  String get receiptColQty => 'Menge';

  @override
  String get receiptColPrice => 'Preis';

  @override
  String get receiptColAmount => 'Betrag';

  @override
  String get receiptSubtotal => 'Berechnete Zwischensumme';

  @override
  String get receiptOutput => 'Format & Ziel';

  @override
  String get receiptXlsxSub => 'Felder und Positionen als Blätter; Beträge als Zahlen';

  @override
  String get receiptCsvSub => 'Texttabellen, die sich überall öffnen';

  @override
  String get receiptSheets => 'Google-Sheets-Sync';

  @override
  String get receiptSheetsSub => 'Erfordert ein verknüpftes Google-Konto — in dieser Version nicht verfügbar';

  @override
  String get receiptAttachImage => 'Belegbild beifügen';

  @override
  String get receiptAttachImageSub => 'Speichert die Seite als JPEG neben der Tabelle';

  @override
  String get receiptAutoFormat => 'Beträge & Daten formatieren';

  @override
  String get receiptAutoFormatSub => 'Daten als JJJJ-MM-TT, Beträge als Zahlen';

  @override
  String tablesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Tabellen gefunden', one: '1 Tabelle gefunden', zero: 'Keine Tabellen');
    return '$_temp0';
  }

  @override
  String get tablesDeleteRow => 'Zeile löschen';

  @override
  String get redactUnmarkPage => 'Seite behalten';

  @override
  String get redactTabPages => 'Seiten';

  @override
  String get redactPagesHint => 'Tippe auf eine Seitenzahl, um die ganze Seite zu schwärzen; erneut tippen behält sie. Lange drücken zeigt sie.';

  @override
  String get redactScanReady => 'Bereit';

  @override
  String redactPiiFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count gefunden', one: '1 gefunden', zero: 'Keine');
    return '$_temp0';
  }

  @override
  String redactPiiCount(String kind, int count) {
    return '$kind ($count)';
  }

  @override
  String get redactMarked => 'markiert';

  @override
  String get redactFlatten => 'Anmerkungen & Formulare reduzieren';

  @override
  String get redactFlattenSub => 'Kommentare und Felder auf den übrigen Seiten werden Teil der Seite und sind nicht mehr bearbeitbar';

  @override
  String redactMarksTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bereiche markiert', one: '1 Bereich markiert', zero: 'nichts markiert');
    return '$_temp0';
  }

  @override
  String get redactPermanent => 'Endgültiges Entfernen';

  @override
  String get redactMode => 'Modus:';

  @override
  String get redactBlackout => 'Schwarz';

  @override
  String get redactWhiteout => 'Weiß';

  @override
  String get translateAcrossNeedTwo => 'Füge mindestens ein weiteres PDF hinzu.';

  @override
  String get translatePreview => 'Vorschau';

  @override
  String translatePagesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten übersetzen', one: '1 Seite übersetzen');
    return '$_temp0';
  }

  @override
  String translateSourceDetectedName(String language) {
    return '$language (Quelle erkannt)';
  }

  @override
  String get translateEngineReady => 'Cloud-Übersetzung bereit';

  @override
  String get translateEngineOff => 'Cloud-Übersetzung aus';

  @override
  String get translateEncrypted => 'Verschlüsselt übertragen';

  @override
  String get translateDirection => 'Sprachrichtung';

  @override
  String get translateAutoDetecting => 'Quelle wird erkannt';

  @override
  String get translateAuto => 'Auto';

  @override
  String get translateSourceDetected => 'Quelle erkannt';

  @override
  String get translateSwap => 'In die Ausgangssprache übersetzen';

  @override
  String get translateTargetLanguage => 'Zielsprache';

  @override
  String get translateArchitecture => 'Verarbeitung';

  @override
  String get translateOnDevice => 'Modell auf dem Gerät';

  @override
  String get translateOnDeviceSub => 'Privat und offline: auf diesem Telefon übersetzt.';

  @override
  String get translateCloud => 'Cloud-KI';

  @override
  String get translateCloudSub => 'Genauer: online von der KI von PDF NOVA übersetzt.';

  @override
  String get translateHighPrecision => 'Hohe Präzision';

  @override
  String get translateRegister => 'Fachgebiet & Stil';

  @override
  String get translateRegisterGeneral => 'Allgemein';

  @override
  String get translateRegisterLegal => 'Recht & Verträge';

  @override
  String get translateRegisterBusiness => 'Geschäftlich formell';

  @override
  String get translateRegisterAcademic => 'Akademisch';

  @override
  String get translateRegisterTechnical => 'Technisch';

  @override
  String get translateScope => 'Umfang & Ausgabe';

  @override
  String translatePagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten gewählt', one: '1 Seite gewählt');
    return '$_temp0';
  }

  @override
  String translateAllPagesN(int count) {
    return 'Alle Seiten (1–$count)';
  }

  @override
  String get translateCustomRange => 'Bereich';

  @override
  String get translateKeepLayout => 'Layout beibehalten';

  @override
  String get translateBilingual => 'Zweisprachig in zwei Spalten';

  @override
  String get translateBilingualSub => 'Das gespeicherte PDF stellt jeden Absatz neben seine Übersetzung';

  @override
  String get translateLock => 'Glossar & Entitäten sperren';

  @override
  String get translateLockSub => 'E-Mails, Links, Beträge und die Begriffe unten bleiben unverändert';

  @override
  String get translateGlossaryHint => 'Marken, Namen… (durch Kommas getrennt)';

  @override
  String get translateLivePreview => 'Live-Vorschau';

  @override
  String get translateSourceParagraph => 'Quelle';

  @override
  String translateWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Wörter', one: '1 Wort');
    return '$_temp0';
  }

  @override
  String get translateListenSource => 'Original anhören';

  @override
  String get translateListenTranslation => 'Übersetzung anhören';

  @override
  String get translatePreviewHint => 'Tippe auf Vorschau, um nur diese Seite zu übersetzen.';

  @override
  String get translateAcrossSub => 'Fragen über mehrere Dokumente';

  @override
  String get translateAddPdf => 'PDF hinzufügen';

  @override
  String get translateQueries => 'Fragen mit einem Tipp';

  @override
  String translateConflictsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vergleicht Pflichten, Beträge und Fristen in $count Dokumenten',
      one: 'Füge ein weiteres PDF hinzu und vergleiche Pflichten, Beträge und Fristen',
    );
    return '$_temp0';
  }

  @override
  String get aiKeyConflicts => 'Widersprüche zwischen diesen Dokumenten zusammenfassen';

  @override
  String get extractImagesReady => 'Bereit';

  @override
  String get extractImagesStatFound => 'Gefunden';

  @override
  String get extractImagesStatVolume => 'Gesamtgröße';

  @override
  String get extractImagesStatQuality => 'Qualität';

  @override
  String extractImagesAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bilder', one: '1 Bild');
    return '$_temp0';
  }

  @override
  String get extractImagesHighRes => 'Hochauflösend';

  @override
  String get extractImagesStandardRes => 'Standard';

  @override
  String get extractImagesLowRes => 'Niedrig';

  @override
  String extractImagesAll(int count) {
    return 'Alle ($count)';
  }

  @override
  String extractImagesPhotos(int count) {
    return 'Fotos · JPG ($count)';
  }

  @override
  String extractImagesGraphics(int count) {
    return 'Grafiken · PNG ($count)';
  }

  @override
  String extractImagesLarge(int count) {
    return 'Groß ≥ 1 MP ($count)';
  }

  @override
  String get extractImagesPreviewAll => 'Alle ansehen';

  @override
  String get extractImagesLossless => 'Verlustfrei';

  @override
  String get extractImagesReencoded => 'Als JPG neu kodiert';

  @override
  String get extractImagesAllPng => 'Alle PNG';

  @override
  String get extractImagesAllJpg => 'Alle JPG';

  @override
  String get extractImagesPackaging => 'Verpackung';

  @override
  String get extractImagesZip => 'Ein ZIP-Archiv';

  @override
  String get extractImagesZipSub => 'Eine Datei, leicht zu teilen oder in die Cloud zu laden';

  @override
  String get extractImagesSeparate => 'Einzelne Bilddateien';

  @override
  String get extractImagesSeparateSub => 'Jedes Bild einzeln in Bibliothek und Speicherordner';

  @override
  String get designApplyWatermark => 'Wasserzeichen anwenden';

  @override
  String get designApplyNumbers => 'Nummern anwenden';

  @override
  String get designBurnIn => 'Einbrennen & speichern';

  @override
  String get designPreviewAll => 'Alle ansehen';

  @override
  String get designNotInScope => 'Nicht ausgewählt';

  @override
  String get designThisPage => 'Diese Seite';

  @override
  String designPagesThrough(int count) {
    return 'Seiten 1 bis $count';
  }

  @override
  String get designStartsAtTwo => 'Beginnt auf Seite 2';

  @override
  String get designFirstOnlySub => 'Nur die Titelseite';

  @override
  String get designRangeExample => 'z. B. 1-4, 8, 12-18';

  @override
  String get designWatermarkType => 'Wasserzeichentyp';

  @override
  String get designTextStamp => 'Text';

  @override
  String get designLogoImage => 'Logo / Bild';

  @override
  String get designScale => 'Größe & Abdeckung';

  @override
  String get designWatermarkContent => 'Inhalt';

  @override
  String get designCustom => 'Eigener Text';

  @override
  String get designAppearance => 'Aussehen & Geometrie';

  @override
  String get designLiveSynced => 'Live-Vorschau';

  @override
  String get designPalette => 'Farbe';

  @override
  String get designOpacityDensity => 'Deckkraft';

  @override
  String get designDiagonal45 => 'Diagonal (45°)';

  @override
  String get designHorizontal0 => 'Waagrecht (0°)';

  @override
  String get designTiledMatrix => 'Gekachelt';

  @override
  String get designUnderlay => 'Hinter dem Text (Multiplizieren)';

  @override
  String get designUnderlaySub => 'Verschmilzt mit der Seite, darunterliegender Text bleibt dunkel und lesbar';

  @override
  String get designApplicationScope => 'Anwendungsbereich';

  @override
  String get designVectorTitle => 'Vektortext statt Pixel';

  @override
  String get designVectorBody => 'Das Wasserzeichen wird als Text ins PDF gezeichnet und bleibt bei jedem Zoom und Druck scharf. Der Originalinhalt bleibt unverändert.';

  @override
  String get designLandscape => 'Querformat';

  @override
  String get designPortrait => 'Hochformat';

  @override
  String get posMiddleLeft => 'Mitte links';

  @override
  String get posMiddleRight => 'Mitte rechts';

  @override
  String get commonDecrease => 'Verringern';

  @override
  String get commonIncrease => 'Erhöhen';

  @override
  String get designActive => 'Aktiv';

  @override
  String get designReset => 'Nummerierung zurücksetzen';

  @override
  String get designNumberingScope => 'Nummerierungsbereich';

  @override
  String get designPositionAlign => 'Position & Ausrichtung';

  @override
  String get designPositionAlignSub => 'Tippe auf eine Stelle für die Seitenzahl';

  @override
  String get designMarginDistance => 'Abstand zum Rand';

  @override
  String get designMarginTight => '5 mm (eng)';

  @override
  String get designMarginStandard => 'Standard (15 mm)';

  @override
  String get designMarginSpacious => '35 mm (großzügig)';

  @override
  String get designFormatStyle => 'Format & Stil';

  @override
  String get designFormatStyleSub => 'Zahlenmuster und Schrift';

  @override
  String get designNumberFormat => 'Zahlenformat';

  @override
  String get designRoman => 'I, II, III (römisch)';

  @override
  String get designCustomFormat => 'Eigenes: REF-1…';

  @override
  String designCustomFormatHelp(String n, String total) {
    return '$n ist die Nummer, $total die letzte';
  }

  @override
  String get designStartFrom => 'Nummerierung beginnt bei';

  @override
  String get designStartFromSub => 'Zählt über die gewählten Seiten';

  @override
  String get designFontInter => 'Inter (modern)';

  @override
  String get designFontTimes => 'Times (formell)';

  @override
  String get designFontCourier => 'Courier (Monospace)';

  @override
  String get designSizePt => 'Größe (pt)';

  @override
  String get designInk => 'Farbe & Deckkraft';

  @override
  String get designLiveSample => 'Seitenvorschau';

  @override
  String get designNumbersSafeTitle => 'Dein Text bleibt durchsuchbar';

  @override
  String get designNumbersSafe => 'Die Nummern werden darübergelegt; der ursprüngliche Vektortext bleibt unverändert.';

  @override
  String get designExistingNumbers => 'Mit PDF NOVA hinzugefügte Seitenzahlen';

  @override
  String get designExistingNumbersSub => 'Unten ändern; beim Anwenden werden sie ersetzt.';

  @override
  String get designForeignNumbers => 'Dieses PDF scheint bereits Seitenzahlen zu haben. Sie bleiben unverändert.';

  @override
  String get designChoosePage => 'Seite wählen';

  @override
  String get designDragStamp => 'Ziehe den Stempel an seine Stelle';

  @override
  String get designAuditStamps => 'Prüfstempel';

  @override
  String get designLetterheadFrame => 'Briefkopf & Rahmen';

  @override
  String designStampsAll(int count) {
    return 'Alle ($count)';
  }

  @override
  String get designStampsStatus => 'Status & Freigaben';

  @override
  String get designStampsLegal => 'Recht & Sicherheit';

  @override
  String get designStampsFinancial => 'Finanzen';

  @override
  String get designStampsCustom => 'Eigene';

  @override
  String get designNewStampTile => 'Neuer Stempel';

  @override
  String get designStampProperties => 'Stempel-Eigenschaften';

  @override
  String get designVectorStamp => 'Vektorstempel';

  @override
  String get designDynamicDate => 'Heutiges Datum';

  @override
  String get designDateIso => 'ISO (2026-10-26)';

  @override
  String get designDateLocal => 'Lokales Format';

  @override
  String get designVerificationId => 'Prüf-ID';

  @override
  String get designVerificationIdHelp => 'Wird unter den Stempeltext gedruckt, z. B. ein Aktenzeichen';

  @override
  String get designInkDensity => 'Deckkraft';

  @override
  String get designHandTilt => 'Neigung';

  @override
  String get designSnapTo => 'Ausrichten';

  @override
  String get letterheadPreset => 'Briefkopf-Vorlage';

  @override
  String get letterheadAppliedAll => 'Alle Seiten';

  @override
  String get letterheadAppliedFirst => 'Erste Seite';

  @override
  String get letterheadHeader => 'Firmenkopf';

  @override
  String get letterheadHeaderSub => 'Farbband, Name deiner Organisation und eine Linie';

  @override
  String get letterheadOrgHint => 'Name der Organisation';

  @override
  String get letterheadTaglineHint => 'Adresse, Registernummer oder Slogan (optional)';

  @override
  String get letterheadFrame => 'Geometrischer Rahmen';

  @override
  String get letterheadFrameSub => 'Doppelte Linie mit Eckmarken';

  @override
  String get letterheadWatermark => 'Diagonales Sicherheits-Wasserzeichen';

  @override
  String get letterheadWatermarkSub => 'Öffnet das Wasserzeichen-Werkzeug';

  @override
  String get studyExportDeck => 'Exportieren (Anki / PDF)';

  @override
  String get studyAiReady => 'KI bereit';

  @override
  String get studyPracticeQuiz => 'Übungsquiz';

  @override
  String get studySmartNotes => 'Notizen';

  @override
  String studyGenerating(String kind) {
    return '$kind wird erstellt…';
  }

  @override
  String get studyNewSet => 'Neuer Satz';

  @override
  String get studyStartHint => 'Wähle einen Modus und tippe auf Erstellen. Jede Karte verweist auf ihre Seite.';

  @override
  String get studyKeyTopics => 'Hauptthemen im PDF';

  @override
  String studyTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Abschnitte', one: '1 Abschnitt');
    return '$_temp0';
  }

  @override
  String get studyExamTitle => 'Prüfungssimulation';

  @override
  String studyExamSub(String scope) {
    return 'Fragen aus: $scope';
  }

  @override
  String get studyMcq => 'Multiple Choice';

  @override
  String studyQuestionsN(int count) {
    return '$count Fragen';
  }

  @override
  String studyMockTest(int count) {
    return 'Probetest mit $count Fragen erstellen';
  }

  @override
  String get studyMoreModes => 'Alle Modi & Umfang';

  @override
  String get studyProgress => 'Fortschritt:';

  @override
  String studyCardOf(int n, int total) {
    return 'Karte $n von $total';
  }

  @override
  String get studyDeckDone => 'Stapel fertig';

  @override
  String get studyReviewAgainAll => 'Stapel erneut lernen';

  @override
  String studyFromPage(int page) {
    return 'Von Seite $page';
  }

  @override
  String get studyQuestion => 'Frage';

  @override
  String get studyAnswer => 'Antwort';

  @override
  String get studyHardSub => 'In 3 Karten wieder';

  @override
  String get studyGoodSub => 'Am Ende wieder';

  @override
  String get studyMasteredSub => 'Aus der Sitzung';

  @override
  String get convertPng => 'PNG-Bilder';

  @override
  String get convertPngSub => 'Verlustfrei, ein Bild pro Seite';

  @override
  String get convertJpeg => 'JPEG-Galerie';

  @override
  String get convertJpegSub => 'Komprimierte, fototaugliche Seiten';

  @override
  String get convertPlainText => 'Nur Text (.txt)';

  @override
  String convertContinueTo(String target) {
    return 'Weiter: $target';
  }

  @override
  String convertTo(String target) {
    return 'In $target umwandeln';
  }

  @override
  String convertPdfVersion(String version) {
    return 'PDF $version';
  }

  @override
  String get convertReadable => 'Lesbar';

  @override
  String get convertChoose => 'Wählen';

  @override
  String get convertChange => 'Ändern';

  @override
  String get convertOnDeviceEngine => '100 % auf dem Gerät';

  @override
  String get convertEditable => 'Bearbeitbar';

  @override
  String get convertOcrBadge => 'OCR für Scans';

  @override
  String get convertImagesSection => 'Bilder & Grafiken';

  @override
  String get convertRasterize => 'Seiten als Bild';

  @override
  String get convertArchival => 'Archiv & Text';

  @override
  String get convertComplianceData => 'Compliance & Daten';

  @override
  String convertPagesDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten', one: '1 Seite');
    return '$_temp0';
  }

  @override
  String get convertEngineConfig => 'Konvertierung';

  @override
  String get convertOcr => 'OCR für gescannte Seiten';

  @override
  String get convertOcrSub => 'Seiten ohne Textebene werden lokal gelesen und bleiben bearbeitbar; aus: sie werden Bilder';

  @override
  String get convertOnDeviceTitle => 'Auf diesem Telefon umgewandelt';

  @override
  String get repairCritical => 'Kritisch';

  @override
  String get repairIssueHeader => 'Kopf beschädigt';

  @override
  String get repairIssueEof => 'Ende abgeschnitten';

  @override
  String get repairIssueOpen => 'Seitenbaum unlesbar';

  @override
  String get repairIssueXref => 'Querverweistabelle defekt';

  @override
  String repairChecksPassed(int passed, int total) {
    return '$passed von $total Prüfungen OK';
  }

  @override
  String get repairViability => 'Rekonstruierbarkeit';

  @override
  String repairViabilityPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten wiederherstellbar', one: '1 Seite wiederherstellbar');
    return '$_temp0';
  }

  @override
  String get repairViabilityNone => 'Nichts wiederherstellbar';

  @override
  String get repairFactVectors => 'Behält Vektoren & Bilder';

  @override
  String get repairFactText => 'Text bleibt markierbar';

  @override
  String get repairFactImages => 'Seiten als Bilder';

  @override
  String get repairFactTextOnly => 'Reines Text-PDF';

  @override
  String get repairSalvage => 'Erweiterte Rettung';

  @override
  String get repairFallback => 'Notfalls als Bilder';

  @override
  String get repairFallbackSub => 'Schlägt der Neuaufbau fehl, werden die Seiten als Bilder gezeichnet';

  @override
  String get repairStripMeta => 'Defekte Metadaten entfernen';

  @override
  String get repairStripMetaSub => 'Entfernt Dokumenteigenschaften, die manche Viewer abstürzen lassen';

  @override
  String get repairBookmarks => 'Lesezeichen neu erstellen';

  @override
  String get repairBookmarksSub => 'Erstellt ein Inhaltsverzeichnis aus den Überschriften';

  @override
  String get repairPreview => 'Darstellbare Seiten';

  @override
  String get repairPagesRender => 'Lokal gerendert';

  @override
  String repairPageRenders(int page) {
    return 'Seite $page';
  }

  @override
  String get repairLocalShort => 'Auf diesem Gerät • nichts hochgeladen';

  @override
  String get webConvertSave => 'Umwandeln & speichern';

  @override
  String get webEngine => 'Druck-Engine bereit (auf dem Telefon)';

  @override
  String get webHttps => 'HTTPS-Abruf';

  @override
  String get webLoading => 'Wird geladen…';

  @override
  String webLoaded(String seconds) {
    return 'Geladen • $seconds s';
  }

  @override
  String get webHint => 'Webadresse eingeben oder einfügen';

  @override
  String get webLivePreview => 'Live-Vorschau';

  @override
  String get webPreviewStale => 'Optionen geändert: erneut Vorschau';

  @override
  String get webGuides => 'Druckränder zeigen';

  @override
  String get webGuidesSub => 'Zeigt die Ränder nur in der Vorschau';

  @override
  String get webCaptureMode => 'Erfassungsmodus';

  @override
  String get webReader => 'Leseansicht';

  @override
  String get webReaderSub => 'Nur Artikel, ohne Menüs/Werbung';

  @override
  String get webExact => 'Exakte Webseite';

  @override
  String get webExactSub => 'Wie die Seite druckt';

  @override
  String get webCleansing => 'Bereinigung';

  @override
  String get webBanners => 'Cookie-Banner ausblenden';

  @override
  String get webBannersSub => 'Nur im PDF ausgeblendet, nichts wird zugestimmt';

  @override
  String get webLight => 'In hellen Farben drucken';

  @override
  String get webLightSub => 'Weißer Hintergrund auch bei dunklen Seiten';

  @override
  String get webExpand => 'Aufklappbare Bereiche öffnen';

  @override
  String get webExpandSub => 'Öffnet zugeklappte Bereiche, damit ihr Text gedruckt wird';

  @override
  String get webIso => 'ISO 216 / US';

  @override
  String get webMarginWidth => 'Ränder';

  @override
  String get webMarginNarrow => 'Schmal (6 mm)';

  @override
  String get webMarginNormal => 'Normal (13 mm)';

  @override
  String get webMarginNone => 'Keine (0 mm)';

  @override
  String get formsTabFillComplete => 'Ausfüllen';

  @override
  String get formsTabExport => 'Export';

  @override
  String get formsFlattenSave => 'Reduzieren & speichern';

  @override
  String get formsReset => 'Eingaben löschen';

  @override
  String get formsProgress => 'Fortschritt';

  @override
  String formsProgressValue(int done, int total, int percent) {
    return '$done / $total Felder ($percent %)';
  }

  @override
  String get formsValid => 'Ausfüllbar';

  @override
  String formsFilledPending(int filled, int pending) {
    return '$filled ausgefüllt • $pending offen';
  }

  @override
  String get formsExportTitle => 'Formulardaten exportieren';

  @override
  String get formsExportSub => 'Die aktuellen Werte (auch ungespeicherte Eingaben)';

  @override
  String get formsExportCsv => 'Tabelle (.csv)';

  @override
  String get formsExportCsvSub => 'Feld, Seite und Wert pro Zeile';

  @override
  String get formsExportJson => 'Datendatei (.json)';

  @override
  String get formsExportJsonSub => 'Feldname → Wert, für andere Apps';

  @override
  String formsRemain(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Felder offen', one: '1 Feld offen');
    return '$_temp0';
  }

  @override
  String formsNext(String field) {
    return 'Nächstes: $field';
  }

  @override
  String get formsJump => 'Springen';

  @override
  String get formsAutofill => 'Ausfüllprofil';

  @override
  String get formsOnDevice => 'Auf diesem Gerät';

  @override
  String get formsProfileEmpty => 'Noch kein Profil';

  @override
  String get formsProfileEmptySub => 'Name, E-Mail, Adresse… einmal speichern und passende Felder füllen';

  @override
  String formsProfileMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Füllt $count leere Felder', one: 'Füllt 1 leeres Feld', zero: 'Kein leeres Feld passt');
    return '$_temp0';
  }

  @override
  String get formsApply => 'Anwenden';

  @override
  String formsAutofilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Felder ausgefüllt', one: '1 Feld ausgefüllt', zero: 'Nichts zu füllen');
    return '$_temp0';
  }

  @override
  String get formsProfileTitle => 'Ausfüllprofil';

  @override
  String get formsProfileLocal => 'Nur auf diesem Telefon gespeichert. Nur passende leere Felder werden gefüllt.';

  @override
  String get formsProfileFullName => 'Vollständiger Name';

  @override
  String get formsProfileFirst => 'Vorname';

  @override
  String get formsProfileLast => 'Nachname';

  @override
  String get formsProfileEmail => 'E-Mail';

  @override
  String get formsProfilePhone => 'Telefon';

  @override
  String get formsProfileCompany => 'Firma';

  @override
  String get formsProfileAddress => 'Adresse';

  @override
  String get formsProfileCity => 'Stadt';

  @override
  String get formsProfilePostcode => 'PLZ';

  @override
  String get formsProfileCountry => 'Land';

  @override
  String get formsEditable => 'Bearbeitbar';

  @override
  String get formsSelected => 'Gewählt';

  @override
  String get formsToolbox => 'Formular-Werkzeuge';

  @override
  String get formsToolboxSub => 'Öffnet den Editor';

  @override
  String get formsAddText => '+ Textfeld';

  @override
  String get formsAddCheckbox => '+ Kontrollkästchen';

  @override
  String get formsAddSignature => '+ Unterschriftszeile';

  @override
  String get readSleepTimer => 'Schlaf-Timer';

  @override
  String get readRemaining => 'Diese Seite';

  @override
  String readMinutesShort(int minutes) {
    return '~$minutes Min.';
  }

  @override
  String get readSyncView => 'Live-Textansicht';

  @override
  String get readPageView => 'Seitenansicht';

  @override
  String get readTapToJump => 'Tippen zum Springen';

  @override
  String get readAutoScrollOn => 'Auto-Scroll: an';

  @override
  String get readAutoScrollOff => 'Auto-Scroll: aus';

  @override
  String readSentenceShort(int n) {
    return 'Satz $n';
  }

  @override
  String get readDeviceVoice => 'Stimme des Telefons, offline';

  @override
  String get readSpeed => 'Lesetempo';

  @override
  String get readPauseBetween => 'Pause zwischen Sätzen';

  @override
  String get readEnhancements => 'Hör-Optionen';

  @override
  String get readKeepAwake => 'Bildschirm anlassen';

  @override
  String get readKeepAwakeSub => 'Das Telefon sperrt beim Vorlesen nicht';

  @override
  String get readSkipMargins => 'Kopf- & Fußzeilen überspringen';

  @override
  String get readSkipMarginsSub => 'Seitenzahlen und kurze Zeilen ganz oben/unten werden nicht gelesen';

  @override
  String get readAutoScroll => 'Mitscrollen';

  @override
  String get readAutoScrollSub => 'Hält den gelesenen Satz im Blick';

  @override
  String hfApplyTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Auf $count Seiten anwenden', one: 'Auf 1 Seite anwenden', zero: 'Anwenden');
    return '$_temp0';
  }

  @override
  String get hfReset => 'Zurücksetzen';

  @override
  String hfPreviewing(int page, int total) {
    return 'Vorschau Seite $page von $total';
  }

  @override
  String hfPg(int page) {
    return 'S. $page';
  }

  @override
  String get hfLiveRender => 'Live';

  @override
  String get hfMirrorsCaption => 'Änderungen erscheinen sofort auf allen gewählten Seiten';

  @override
  String get hfHeaderSetup => 'Kopfzeile';

  @override
  String get hfFooterSetup => 'Fußzeile';

  @override
  String get hfTokensRules => 'Platzhalter & Regeln';

  @override
  String get hfHeaderSlots => 'Kopfzeile in 3 Bereichen';

  @override
  String get hfFooterSlots => 'Fußzeile in 3 Bereichen';

  @override
  String get hfSlotsSub => 'Text und Live-Werte, von links nach rechts';

  @override
  String get hfAutoAlign => 'Auto-Ausrichtung';

  @override
  String get hfLeftSlot => 'Links';

  @override
  String get hfCenterSlot => 'Mitte';

  @override
  String get hfRightSlot => 'Rechts';

  @override
  String get hfBlankSlot => 'Leer';

  @override
  String hfValue(String value) {
    return 'Wert: $value';
  }

  @override
  String get hfDynamic => 'Dynamisch';

  @override
  String get hfLocalized => 'Lokalisiert';

  @override
  String get hfTypography => 'Schrift & Stil';

  @override
  String get hfTypographySub => 'Schrift, Größe, Stärke und Linie';

  @override
  String get hfTypeSize => 'Schriftgröße';

  @override
  String get hfWeight => 'Stärke';

  @override
  String get hfRegular => 'Normal';

  @override
  String get hfInk => 'Farbton';

  @override
  String get hfTopMargin => 'Abstand oben';

  @override
  String get hfBottomMargin => 'Abstand unten';

  @override
  String get hfTokens => 'Live-Werte';

  @override
  String get hfTokensSub => 'Tippen, um ihn in den gewählten Textbereich einzufügen';

  @override
  String get hfTokensHint => 'Die Werte werden beim Speichern für jede Seite berechnet.';

  @override
  String hfDateFormatSub(String date) {
    return 'Für den Datumsbereich und $date';
  }

  @override
  String get hfScopeTitle => 'Seiten & Ausnahmen';

  @override
  String get hfScopeSub => 'Wo Kopf- und Fußzeilen erscheinen';

  @override
  String get hfAllPagesSub => 'Aus: Seitenbereich wählen';

  @override
  String get hfEffectiveScope => 'Tatsächlich:';

  @override
  String hfScopePages(String pages, int count) {
    return 'Seiten $pages ($count gesamt)';
  }

  @override
  String get hfScopeNone => 'Keine Seiten';

  @override
  String get ocrRun => 'OCR starten';

  @override
  String ocrTestPage(int page) {
    return 'Seite $page testen';
  }

  @override
  String get ocrHasTextLayer => 'Textebene vorhanden';

  @override
  String get ocrScanDetected => 'Gescannte Seite (ohne Text)';

  @override
  String get ocrOnDeviceEngine => '100 % lokale Engine';

  @override
  String get ocrNoUpload => 'Nichts wird hochgeladen: Die Erkennung läuft auf diesem Telefon';

  @override
  String get ocrProfile => 'Erkennungsprofil';

  @override
  String get ocrAccuracy => 'Maximale Genauigkeit';

  @override
  String get ocrAccuracySub => 'Mit 400 DPI gelesen: kleine Schrift, dichte Tabellen; langsamer';

  @override
  String get ocrBalanced => 'Ausgewogen';

  @override
  String get ocrBalancedSub => '300 DPI: für die meisten Dokumente am besten';

  @override
  String get ocrSpeed => 'Schneller Entwurf';

  @override
  String get ocrSpeedSub => '200 DPI: einfacher Text, große Schrift; am schnellsten';

  @override
  String get ocrEnhance => 'Kontrast bereinigen';

  @override
  String get ocrEnhanceSub => 'Graustufen und mehr Kontrast für blasse oder farbige Scans';

  @override
  String get ocrTextLayer => 'Interaktive Textebene';

  @override
  String ocrConfidence(int percent) {
    return '$percent % Sicherheit';
  }

  @override
  String get ocrTestHint => 'Tippe auf „Seite testen“, um vorab zu sehen, was die Engine liest.';

  @override
  String get ocrCopyAll => 'Alles kopieren';

  @override
  String get ocrRawScan => 'Originalseite';

  @override
  String get ocrExtracted => 'Erkannter Text';

  @override
  String get ocrNothingRead => 'Auf dieser Seite wurde kein Text erkannt.';

  @override
  String get ocrOutput => 'Ausgabe';

  @override
  String get ocrEmbedLayer => 'Unsichtbare Textebene einbetten';

  @override
  String get ocrExtractTxt => 'Text extrahieren (.txt)';

  @override
  String get ocrCopyToo => 'Text auch in die Zwischenablage kopieren';

  @override
  String p2iConvertTo(String format, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'In $format umwandeln ($count Seiten)', one: 'In $format umwandeln (1 Seite)');
    return '$_temp0';
  }

  @override
  String get p2iOnDevice => 'Auf diesem Gerät verarbeitet • nichts hochgeladen';

  @override
  String get p2iReady => 'Bereit';

  @override
  String get p2iReplace => 'Datei ersetzen';

  @override
  String get p2iInspect => 'Schnell ansehen';

  @override
  String get p2iPngTitle => 'PNG (verlustfrei)';

  @override
  String get p2iResolutionSub => 'Schärfe & Größe';

  @override
  String get p2iArchival => 'Archiv';

  @override
  String get p2iArchivalSub => 'Maximale Details; sehr große Dateien';

  @override
  String get p2iFidelity => 'JPG-Qualität';

  @override
  String get p2iSmaller => 'Kleinere Dateien';

  @override
  String get p2iSharper => 'Schärfer';

  @override
  String get p2iColor => 'Farbprofil';

  @override
  String get p2iGrayscale => 'Graustufen';

  @override
  String get p2iZip => 'In eine .zip packen';

  @override
  String get p2iZipSub => 'Eine Datei statt eines Bildes pro Seite';

  @override
  String get p2iAssetsOnly => 'Nur eingebettete Bilder';

  @override
  String get p2iAssetsOnlySub => 'Fotos und Logos im PDF statt ganzer Seiten';

  @override
  String p2iSelectAll(int count) {
    return 'Alle wählen ($count)';
  }

  @override
  String p2iSelectedN(int count) {
    return 'Gewählte Seiten ($count)';
  }

  @override
  String p2iShowAll(int count) {
    return 'Alle $count Seiten zeigen';
  }

  @override
  String readingMinutesLeft(int minutes) {
    return 'noch ~$minutes Min.';
  }

  @override
  String get readingCleanReflow => 'Fließtext';

  @override
  String get readingOriginalPage => 'Originalseite';

  @override
  String get readingMargins => 'Ränder';

  @override
  String readingPg(int page, int total) {
    return 'S. $page / $total';
  }

  @override
  String get studyCrossQa => 'Dokumentübergreifend fragen';

  @override
  String get studyComparative => 'Vergleich';

  @override
  String get studyExamQuiz => 'Prüfungsquiz';

  @override
  String get studyBundle => 'Aktives Lernpaket';

  @override
  String studyDocLabel(String label) {
    return 'Dok. $label';
  }

  @override
  String studyIndexed(int percent) {
    return '$percent % Text';
  }

  @override
  String studyBundleReady(int count) {
    return 'Auf diesem Gerät gelesen: $count Passagen zum Zitieren';
  }

  @override
  String get zoomHint => 'Mit zwei Fingern zoomen';

  @override
  String get moreBelow => 'Weitere Optionen unten';

  @override
  String get savedOk => 'Erfolgreich gespeichert';

  @override
  String get viewFile => 'Datei ansehen';

  @override
  String get unsavedTitle => 'Nicht gespeicherte Änderungen';

  @override
  String get unsavedBody => 'Änderungen vor dem Verlassen speichern? Beim Verwerfen bleibt das Originaldokument unverändert.';

  @override
  String get unsavedSave => 'Speichern und fortfahren';

  @override
  String get unsavedDiscard => 'Änderungen verwerfen';

  @override
  String get searchRecent => 'Letzte Suchen';

  @override
  String get searchClearHistory => 'Verlauf löschen';

  @override
  String searchRemoveItem(String item) {
    return '$item aus dem Verlauf entfernen';
  }

  @override
  String get vaultTitle => 'PDF NOVA Vault Sync';

  @override
  String get vaultOff => 'Aus';

  @override
  String get vaultUpToDate => 'Aktuell';

  @override
  String get vaultSyncing => 'Synchronisiert…';

  @override
  String get vaultOffline => 'Offline';

  @override
  String get vaultFailed => 'Synchronisierung fehlgeschlagen';

  @override
  String get vaultRemoved => 'Aus dem Tresor entfernt';

  @override
  String vaultLastSync(String time) {
    return 'Zuletzt synchronisiert $time';
  }

  @override
  String get vaultNever => 'Noch nicht synchronisiert';

  @override
  String vaultProgress(String done, String total) {
    return '$done von $total';
  }

  @override
  String vaultPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Änderungen warten auf das Hochladen', one: '1 Änderung wartet auf das Hochladen');
    return '$_temp0';
  }

  @override
  String vaultConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente wurden auf zwei Geräten geändert: beide Versionen bleiben erhalten',
      one: '1 Dokument wurde auf zwei Geräten geändert: beide Versionen bleiben erhalten',
    );
    return '$_temp0';
  }

  @override
  String get vaultWhat1 => 'Hält Ihre Dokumente, Namen, Ordner und Tags auf allen Ihren Smartphones und Tablets gleich.';

  @override
  String get vaultWhat2 => 'Alles wird vor dem Hochladen auf diesem Gerät verschlüsselt (AES-256-GCM). Der Server speichert nur verschlüsselte Daten.';

  @override
  String get vaultWhat3 => 'Ihr Tresorcode ist der Schlüssel: PDF NOVA kann Ihre Dokumente nicht lesen und einen verlorenen Code nicht wiederherstellen.';

  @override
  String get vaultDeviceName => 'Name dieses Geräts';

  @override
  String get vaultDeviceNameDefault => 'Mein Smartphone';

  @override
  String get vaultCreate => 'Tresor auf diesem Gerät erstellen';

  @override
  String get vaultConnect => 'Mit vorhandenem Tresor verbinden';

  @override
  String get vaultCodeLabel => 'Tresorcode';

  @override
  String get vaultCodeHint => 'Code vom anderen Gerät einfügen oder eingeben';

  @override
  String get vaultCodeInvalid => 'Dieser Code ist unvollständig oder enthält einen Tippfehler.';

  @override
  String get vaultCodeWrong => 'Zu diesem Code gibt es keinen Tresor.';

  @override
  String get vaultConnectAction => 'Verbinden';

  @override
  String get vaultCodeTitle => 'Ihr Tresorcode';

  @override
  String get vaultCodeBody =>
      'Geben Sie diesen Code auf Ihrem anderen Gerät ein, um es zu verbinden. Bewahren Sie ihn sicher auf: Wer ihn hat, kann Ihren Tresor öffnen, und verloren ist er nicht wiederherstellbar.';

  @override
  String get vaultCodeSaved => 'Ich habe meinen Code gesichert';

  @override
  String get vaultCopyCode => 'Code kopieren';

  @override
  String get vaultShowCode => 'Tresorcode anzeigen';

  @override
  String get vaultSyncNow => 'Jetzt synchronisieren';

  @override
  String vaultUsage(int count, String size, String max) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Dokumente', one: '1 Dokument');
    return '$_temp0 · $size von $max belegt';
  }

  @override
  String get vaultDevices => 'Geräte';

  @override
  String get vaultThisDevice => 'Dieses Gerät';

  @override
  String vaultLastSeen(String time) {
    return 'Zuletzt aktiv $time';
  }

  @override
  String get vaultRemoveDevice => 'Gerät entfernen';

  @override
  String vaultRemoveDeviceBody(String name) {
    return '$name synchronisiert nicht mehr. Seine Dokumente bleiben darauf.';
  }

  @override
  String get vaultTurnOff => 'Auf diesem Gerät ausschalten';

  @override
  String get vaultTurnOffBody => 'Dieses Gerät verlässt den Tresor. Ihre Dokumente bleiben auf diesem Smartphone und im Tresor.';

  @override
  String get vaultDelete => 'Tresor vom Server löschen';

  @override
  String get vaultDeleteBody => 'Alles im Tresor wird gelöscht und kein Gerät synchronisiert mehr. Die Dokumente auf Ihren Geräten bleiben erhalten.';

  @override
  String get vaultConflictNote => 'Ein auf zwei Geräten vor der Synchronisierung geändertes Dokument bleibt doppelt erhalten: Nichts wird überschrieben.';

  @override
  String get vaultNotAvailable => 'Vault Sync braucht den PDF NOVA-Server, den dieser Build nicht hat.';

  @override
  String get vaultRemovedBody => 'Dieses Gerät wurde auf einem anderen Gerät aus dem Tresor entfernt. Richten Sie es erneut ein, um zu synchronisieren.';

  @override
  String get vaultSetUpAgain => 'Erneut einrichten';

  @override
  String get vaultErrorFull => 'Der Tresor ist voll.';

  @override
  String get vaultSetupTitle => 'Vault Sync einrichten';

  @override
  String get infoWhat => 'Was es macht';

  @override
  String get infoStatus => 'Aktueller Status';

  @override
  String get infoRequired => 'Was benötigt wird';

  @override
  String get cloudAiWhat1 => 'Zusammenfassungen, Antworten, Übersetzung und Lernhilfe durch die KI.';

  @override
  String get cloudAiWhat2 => 'Nur der nötige Text wird nach Ihrer Zustimmung gesendet. Auf dem Server bleibt nichts gespeichert.';

  @override
  String get cloudAiReady => 'Bereit: Cloud-Verarbeitung ist an.';

  @override
  String get cloudAiOfflineOn => 'Pausiert: Offline-Modus ist an, nichts wird gesendet.';

  @override
  String get cloudAiMissing => 'In diesem Build nicht verfügbar: kein PDF NOVA-Server konfiguriert.';

  @override
  String get cloudAiNeeds => 'Eine Internetverbindung und aktivierte Cloud-Verarbeitung (Offline-Modus aus).';

  @override
  String get toolCertSign => 'Zertifikatssignatur';

  @override
  String get toolCertSignSub => 'Mit deinem .p12-/.pfx-Zertifikat signieren';

  @override
  String certCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Zertifikate', one: '1 Zertifikat', zero: 'Nicht eingerichtet');
    return '$_temp0';
  }

  @override
  String get certImport => 'Zertifikat importieren (.p12 / .pfx)';

  @override
  String get certPassword => 'Zertifikatspasswort';

  @override
  String get certPasswordWrong => 'Falsches Passwort, oder diese Datei ist kein Zertifikat.';

  @override
  String certIssuedTo(String name) {
    return 'Ausgestellt für $name';
  }

  @override
  String certIssuedBy(String name) {
    return 'Ausgestellt von $name';
  }

  @override
  String certValidRange(String from, String to) {
    return 'Gültig $from – $to';
  }

  @override
  String get certExpired => 'Abgelaufen';

  @override
  String get certDelete => 'Zertifikat löschen';

  @override
  String get certDeleteBody => 'Das Zertifikat wird aus PDF NOVA entfernt. Bereits signierte PDFs behalten ihre Signatur.';

  @override
  String get certSignAction => 'Mit Zertifikat signieren';

  @override
  String get certReason => 'Grund (optional)';

  @override
  String get certLocation => 'Ort (optional)';

  @override
  String get certVisible => 'Signaturfeld auf der letzten Seite zeigen';

  @override
  String get certChoose => 'Zertifikat';

  @override
  String certSignedBy(String name) {
    return 'Digital signiert von $name';
  }

  @override
  String get certWhat1 => 'Belegt, wer das PDF signiert hat, und zeigt, ob es danach geändert wurde (PAdES/CAdES, SHA-256).';

  @override
  String get certWhat2 => 'Anders als „PDF unterschreiben“, das ein Bild Ihrer Unterschrift auf die Seite setzt.';

  @override
  String get certNeeds =>
      'Eine Zertifikatsdatei (.p12 oder .pfx) Ihrer Organisation oder einer Zertifizierungsstelle und ihr Passwort. Das Passwort wird bei jeder Signatur abgefragt und nie gespeichert.';

  @override
  String get certStoredHere => 'Importierte Zertifikate bleiben im privaten Speicher von PDF NOVA auf diesem Gerät.';

  @override
  String get certNoneYet => 'Noch kein Zertifikat importiert.';

  @override
  String get translateEngineDevice => 'Übersetzung auf dem Gerät bereit';

  @override
  String get translateStaysHere => 'Bleibt auf diesem Smartphone';

  @override
  String translateModelReady(String language) {
    return '$language: Modell bereit';
  }

  @override
  String translateModelMissing(String language) {
    return '$language: Modell nicht geladen (etwa 30 MB)';
  }

  @override
  String get translateDownloadModels => 'Modelle herunterladen';

  @override
  String translateDownloading(String language) {
    return '$language-Modell wird heruntergeladen…';
  }

  @override
  String get translateManageModels => 'Sprachmodelle verwalten';

  @override
  String get translateModelsBody => 'Jedes Modell hat etwa 30 MB. Geladene Modelle werden wiederverwendet und funktionieren ohne Internet. Englisch ist integriert.';

  @override
  String get translateModelDownloaded => 'Heruntergeladen';

  @override
  String get translateModelNotDownloaded => 'Nicht heruntergeladen';

  @override
  String get translateModelBuiltIn => 'Integriert';

  @override
  String get translateModelFailed => 'Das Modell konnte nicht geladen werden. Prüfen Sie die Verbindung und versuchen Sie es erneut.';

  @override
  String get translateSourceAuto => 'Automatisch erkennen';

  @override
  String get translateSourceLanguage => 'Ausgangssprache';

  @override
  String get translateCloudOnly => 'Nur Cloud-KI';

  @override
  String get translateNeedSource => 'Wählen Sie die Ausgangssprache: Der Text ist zu kurz, um sie zu erkennen.';

  @override
  String translateDeviceProgress(int done, int total) {
    return 'Übersetzung auf diesem Smartphone… $done/$total';
  }

  @override
  String get readExportMp3 => 'Als MP3 exportieren';

  @override
  String get readExportTitle => 'Als Audiodatei speichern';

  @override
  String get readExportBody => 'Die Seiten werden mit der gewählten Stimme und Geschwindigkeit gelesen und als MP3 gespeichert, das überall abspielbar ist. Alles geschieht auf diesem Smartphone.';

  @override
  String get readExportThisPage => 'Diese Seite';

  @override
  String get readExportAll => 'Alle Seiten';

  @override
  String get readExportRange => 'Seitenbereich';

  @override
  String get readExportGenerate => 'MP3 erstellen';

  @override
  String readExportReading(int done, int total) {
    return 'Text wird gelesen… $done/$total';
  }

  @override
  String readExportProgress(int done, int total) {
    return 'Audio wird erstellt… Teil $done von $total';
  }

  @override
  String readExportReady(String duration, String size) {
    return 'MP3 fertig · $duration · $size';
  }

  @override
  String get readExportSave => 'MP3 speichern';

  @override
  String get readExportNoText => 'Diese Seiten haben keinen lesbaren Text.';

  @override
  String get readExportFailed => 'Mit der Sprachausgabe dieses Smartphones konnte kein Audio erstellt werden.';

  @override
  String get readPreviewPlay => 'Vorschau abspielen';

  @override
  String get readPreviewPause => 'Vorschau pausieren';

  @override
  String get readingFontFamily => 'Schriftart';

  @override
  String get readingDyslexic => 'Legasthenie';

  @override
  String get readingSize => 'Größe';

  @override
  String get readingLeading => 'Zeilenabstand';

  @override
  String readingMinShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get readingNotes => 'Notizen';

  @override
  String readingNoteFor(int page) {
    return 'Notiz zu Seite $page';
  }

  @override
  String get readingNoteHint => 'Notiz schreiben…';

  @override
  String get readingNoNotes => 'Noch keine Notizen. Notizen bleiben bei ihrer Seite.';

  @override
  String get readingSaveNote => 'Notiz speichern';

  @override
  String get readingToc => 'Inhaltsverzeichnis';

  @override
  String get readingNightToggle => 'Nachtlesen';

  @override
  String get readingBackToReading => 'Zurück zum Lesemodus';

  @override
  String get readExportNote => 'Bei längeren Dokumenten kann die Audioerstellung etwa eine Minute dauern.';

  @override
  String readExportSections(int done, int total) {
    return 'Audio wird erstellt… $done / $total Abschnitte';
  }

  @override
  String readExportEtaSec(int seconds) {
    return 'Geschätzte Zeit: ~$seconds s';
  }

  @override
  String readExportEtaMin(int minutes) {
    return 'Geschätzte Zeit: ~$minutes min';
  }

  @override
  String get readVoiceAuto => 'System (automatisch)';

  @override
  String get readVoiceFemale => 'Weiblich';

  @override
  String get readVoiceMale => 'Männlich';

  @override
  String homeCtaTitle(int count) {
    return 'Über $count PDF-Werkzeuge entdecken';
  }

  @override
  String get homeCtaBody => 'Alles für Ihre Dokumente: bearbeiten, umwandeln, unterschreiben und mehr.';

  @override
  String get homeCtaExplore => 'Werkzeuge ansehen';

  @override
  String get homeCtaUpgrade => 'Auf Pro upgraden';

  @override
  String get scanQualityTitle => 'Seite neu aufnehmen?';

  @override
  String get scanQualityBlurry => 'wirkt unscharf';

  @override
  String get scanQualityDark => 'zu dunkel';

  @override
  String get scanQualityBright => 'zu hell';

  @override
  String get scanQualityCutOff => 'eine Ecke ist abgeschnitten';

  @override
  String get scanQualityPerspective => 'sehr steiler Winkel';

  @override
  String get scanQualityLowConfidence => 'Ecken unsicher';

  @override
  String get scanQualityBorder => 'der Umriss enthält womöglich den Tisch';

  @override
  String get scanAlignPage => 'Seite ausrichten';

  @override
  String editFontDetected(String family, String style, String size) {
    return 'Erkannt: $family · $style · $size pt';
  }

  @override
  String get editFontRegular => 'Normal';

  @override
  String get editFontLight => 'Leicht';

  @override
  String get editFontThin => 'Dünn';

  @override
  String get editFontExtraLight => 'Extraleicht';

  @override
  String get editFontMedium => 'Mittel';

  @override
  String get editFontSemiBold => 'Halbfett';

  @override
  String get editFontExtraBold => 'Extrafett';

  @override
  String get editFontBlack => 'Schwarz';

  @override
  String editFontSameFamily(String family) {
    return 'Gleiche Familie: $family (vollständige Schrift)';
  }

  @override
  String get editFontOriginal => 'Originalschrift';

  @override
  String editFontMetric(String family) {
    return 'Metrisch kompatibel: $family';
  }

  @override
  String editFontSubstitute(String family) {
    return 'Ersatz: $family (am ähnlichsten)';
  }

  @override
  String get editFontFailed => 'Keine verfügbare Schrift kann diesen Text schreiben, daher bleibt das Original.';

  @override
  String get editTextLonger => 'Länger als das Original:';

  @override
  String get editFitSize => 'Anpassen';

  @override
  String get editFitExpand => 'Erweitern';

  @override
  String get editFitWrap => 'Umbrechen';

  @override
  String get editResetStyle => 'Original wiederherstellen';

  @override
  String get accentCrimson => 'PDF NOVA Rot';

  @override
  String get ocrEditNoTextTitle => 'Kein bearbeitbarer Text erkannt';

  @override
  String get ocrEditNoTextBody => 'Diese Seite scheint ein Scan oder Bild zu sein. OCR kann ihre Wörter in bearbeitbare Zeilen umwandeln; das Original bleibt darunter.';

  @override
  String get ocrEditAction => 'Text mit OCR bearbeitbar machen';

  @override
  String get ocrEditRerun => 'OCR erneut ausführen';

  @override
  String get ocrEditSheetTitle => 'Text bearbeitbar machen';

  @override
  String get ocrEditSheetBody => 'Der Text wird auf diesem Gerät erkannt. Der Scan bleibt darunter, und an Ihrer Datei ändert sich nichts, bis Sie speichern.';

  @override
  String get ocrEditLanguage => 'Sprache';

  @override
  String get ocrEditPages => 'Seiten';

  @override
  String get ocrEditScopeCurrent => 'Aktuelle Seite';

  @override
  String get ocrEditScopeSelected => 'Ausgewählte Seiten';

  @override
  String get ocrEditScopeAll => 'Gesamtes Dokument';

  @override
  String get ocrEditStart => 'Text erkennen';

  @override
  String ocrEditProgress(int page, int total) {
    return 'Text wird erkannt · Seite $page / $total';
  }

  @override
  String ocrEditDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Zeilen sind jetzt bearbeitbar. Tippen Sie auf eine.', one: '1 Zeile ist jetzt bearbeitbar. Tippen Sie darauf.');
    return '$_temp0';
  }

  @override
  String get ocrEditNone => 'Auf diesen Seiten wurde kein Text gefunden.';

  @override
  String get ocrEditCancelled => 'Erkennung abgebrochen. Nichts wurde geändert.';

  @override
  String get ocrEditHint => 'Erkannter Text: Tippen Sie auf eine Zeile, um sie zu bearbeiten, oder ziehen Sie sie.';

  @override
  String get ocrEditRecognized => 'Per OCR erkannt · Stil aus dem Scan geschätzt';

  @override
  String get ocrEditBody => 'Der Scan bleibt darunter: Diese Zeile wird papierfarben abgedeckt und Ihr Text darüber geschrieben.';

  @override
  String get cloudConnecting => 'Verbinden…';

  @override
  String cloudConnectedAs(String account) {
    return 'Verbunden · $account';
  }

  @override
  String get cloudSyncing => 'Synchronisieren…';

  @override
  String get cloudAuthExpired => 'Anmeldung abgelaufen';

  @override
  String get cloudReconnect => 'Neu verbinden';

  @override
  String get cloudFailed => 'Verbindung fehlgeschlagen';

  @override
  String get cloudOffline => 'Offline';

  @override
  String get cloudDisconnect => 'Trennen';

  @override
  String cloudDisconnectTitle(String drive) {
    return '$drive trennen?';
  }

  @override
  String get cloudDisconnectBody => 'PDF NOVA entfernt seinen Zugriff auf dieses Konto auf diesem Gerät. Dateien in Ihrer Bibliothek bleiben erhalten.';

  @override
  String cloudDisconnected(String drive) {
    return '$drive getrennt';
  }

  @override
  String get cloudBrowse => 'Durchsuchen';

  @override
  String get cloudUploadFromLibrary => 'Datei hochladen';

  @override
  String get cloudFromDrive => 'Aus Cloud-Speicher';

  @override
  String get cloudSaveTo => 'In Cloud-Speicher sichern';

  @override
  String get cloudPickDrive => 'Speicher wählen';

  @override
  String get cloudNoDrives => 'Noch kein Cloud-Speicher verbunden.';

  @override
  String cloudSearchHint(String drive) {
    return 'In $drive suchen';
  }

  @override
  String get cloudSupportedOnly => 'Nur PDF, Office & Bilder';

  @override
  String get cloudEmptyFolder => 'Hier ist nichts';

  @override
  String get cloudEmptyFolderBody => 'Dieser Ordner enthält keine Dateien, die PDF NOVA öffnen kann.';

  @override
  String cloudDownloading(String name) {
    return '$name wird geladen';
  }

  @override
  String cloudUploading(String name) {
    return '$name wird hochgeladen';
  }

  @override
  String cloudImported(String name) {
    return '$name zur Bibliothek hinzugefügt';
  }

  @override
  String get cloudSaveHere => 'Hier sichern';

  @override
  String get cloudPickLibrary => 'Öffnen Sie eine Dokumentbibliothek, um darin zu sichern';

  @override
  String cloudSavedTo(String drive) {
    return 'In $drive gesichert';
  }

  @override
  String cloudConflictTitle(String name) {
    return '„$name“ ist bereits vorhanden';
  }

  @override
  String get cloudConflictBody => 'In diesem Ordner gibt es bereits eine Datei mit diesem Namen.';

  @override
  String get cloudKeepBoth => 'Beide behalten';

  @override
  String get cloudReplace => 'Ersetzen';

  @override
  String get cloudRootFiles => 'Meine Dateien';

  @override
  String get cloudRootSites => 'Websites';

  @override
  String get cloudLoadMore => 'Mehr laden';

  @override
  String get cloudCancelled => 'Abgebrochen. Nichts wurde geändert.';

  @override
  String get cloudErrAuth => 'Ihre Anmeldung ist abgelaufen. Verbinden Sie sich neu, um fortzufahren.';

  @override
  String get cloudErrOffline => 'Sie sind offline oder der Offline-Modus ist aktiv. Es wurde nichts gesendet.';

  @override
  String get cloudErrRate => 'Der Dienst ist ausgelastet. Versuchen Sie es gleich noch einmal.';

  @override
  String get cloudErrNotFound => 'Dieses Element existiert nicht mehr.';

  @override
  String get cloudErrScope => 'PDF NOVA hat dafür keine Berechtigung. Verbinden Sie sich neu und erlauben Sie den Zugriff.';

  @override
  String get cloudErrUnknown => 'Beim Cloud-Speicher ist etwas schiefgelaufen. Versuchen Sie es erneut.';

  @override
  String get accountTitle => 'PDF NOVA-Konto';

  @override
  String get accountOptionalBody => 'Optional. Alle lokalen Werkzeuge funktionieren ohne Konto. Melden Sie sich an, um Pro und Ihre Einstellungen geräteübergreifend zu behalten.';

  @override
  String get accountSignIn => 'Anmelden';

  @override
  String get accountCreate => 'Konto erstellen';

  @override
  String get accountContinueWithout => 'Ohne Konto fortfahren';

  @override
  String get accountConfigRequired => 'Konfiguration erforderlich';

  @override
  String get accountConfigRequiredBody => 'Konten sind in dieser PDF NOVA-Version nicht eingerichtet. Alle lokalen Werkzeuge funktionieren weiterhin ohne Konto.';

  @override
  String get accountProfile => 'Profil';

  @override
  String get accountEmailUnverified => 'E-Mail nicht bestätigt';

  @override
  String get accountResendVerification => 'Bestätigungs-E-Mail erneut senden';

  @override
  String get accountVerificationSent => 'Bestätigungs-E-Mail gesendet';

  @override
  String get accountSubscription => 'Abo';

  @override
  String get accountPlanPro => 'PDF NOVA Pro';

  @override
  String get accountPlanFree => 'Kostenloser Plan';

  @override
  String get accountProFromAccount => 'Pro aus Ihrem Konto wiederhergestellt';

  @override
  String get accountManage => 'Verwalten';

  @override
  String get accountCloudDrives => 'Verbundene Cloud-Speicher';

  @override
  String get accountSync => 'Synchronisierung';

  @override
  String get accountSyncBody => 'Ende-zu-Ende-verschlüsselter Vault Sync';

  @override
  String get accountSecurity => 'Sicherheit';

  @override
  String get accountSignOut => 'Abmelden';

  @override
  String get accountSignedOut => 'Abgemeldet. Lokale Werkzeuge funktionieren weiter.';

  @override
  String get accountEmail => 'E-Mail';

  @override
  String get accountPassword => 'Passwort';

  @override
  String get accountName => 'Name (optional)';

  @override
  String get accountShowPassword => 'Passwort anzeigen';

  @override
  String get accountForgotPassword => 'Passwort vergessen?';

  @override
  String accountResetSent(String email) {
    return 'Falls ein Konto für $email existiert, ist ein Link zum Zurücksetzen unterwegs.';
  }

  @override
  String get accountOr => 'oder';

  @override
  String get accountContinueGoogle => 'Weiter mit Google';

  @override
  String get accountContinueMicrosoft => 'Weiter mit Microsoft';

  @override
  String get accountNoAccount => 'Noch kein Konto? Jetzt erstellen';

  @override
  String get accountHaveAccount => 'Schon ein Konto? Anmelden';

  @override
  String get accountCreated => 'Konto erstellt. Bestätigen Sie Ihre E-Mail über den Link in Ihrem Posteingang.';

  @override
  String get accountPasswordRule => 'Mindestens 8 Zeichen';

  @override
  String get accountEmailInvalidField => 'Geben Sie eine gültige E-Mail-Adresse ein';

  @override
  String get accountErrWrongPassword => 'E-Mail oder Passwort falsch.';

  @override
  String get accountErrEmailInUse => 'Für diese E-Mail gibt es bereits ein Konto.';

  @override
  String get accountErrWeakPassword => 'Dieses Passwort ist zu schwach. Verwenden Sie mindestens 8 Zeichen.';

  @override
  String get accountErrInvalidEmail => 'Diese E-Mail-Adresse ist ungültig.';

  @override
  String get accountErrNetwork => 'Keine Verbindung. Prüfen Sie Ihr Netzwerk und versuchen Sie es erneut.';

  @override
  String get accountErrCancelled => 'Anmeldung abgebrochen.';

  @override
  String get accountErrExpired => 'Anmeldung abgelaufen. Melden Sie sich erneut an, um fortzufahren.';

  @override
  String get accountErrNotEnabled => 'Für diese App nicht aktiviert.';

  @override
  String get accountErrDifferentProvider => 'Diese E-Mail nutzt bereits eine andere Anmeldemethode. Melden Sie sich zuerst damit an.';

  @override
  String get accountErrTooMany => 'Zu viele Versuche. Versuchen Sie es später erneut.';

  @override
  String get accountErrUnknown => 'Etwas ist schiefgelaufen. Versuchen Sie es erneut.';

  @override
  String get accountChangePassword => 'Passwort ändern';

  @override
  String get accountChangePasswordBody => 'Meldet Sie auch auf Ihren anderen Geräten ab.';

  @override
  String get accountCurrentPassword => 'Aktuelles Passwort';

  @override
  String get accountNewPassword => 'Neues Passwort';

  @override
  String get accountPasswordChanged => 'Passwort geändert';

  @override
  String get accountSendReset => 'E-Mail zum Zurücksetzen senden';

  @override
  String get accountDelete => 'Konto löschen';

  @override
  String get accountDeleteBody => 'Löscht Ihr PDF NOVA-Konto und die damit synchronisierten Einstellungen. Dateien auf diesem Gerät und Ihre Play-Käufe bleiben erhalten.';

  @override
  String get accountDeleteReauth => 'Zur Bestätigung müssen Sie sich erneut anmelden.';

  @override
  String get accountDeleted => 'Konto gelöscht';

  @override
  String get accountSigningIn => 'Anmeldung läuft…';

  @override
  String get accountServerUnreachable => 'Der PDF NOVA-Server ist nicht erreichbar. Ihr Konto funktioniert auf diesem Gerät weiterhin.';

  @override
  String get accountSignInRequired => 'Melden Sie sich an, um dies zu nutzen.';

  @override
  String get vaultSignedOut => 'Anmeldung erforderlich';

  @override
  String get vaultSignInTitle => 'Melden Sie sich an, um Vault Sync zu nutzen';

  @override
  String get vaultSignInBody =>
      'Vault Sync läuft über Ihr PDF NOVA-Konto. Dokumente werden auf diesem Gerät verschlüsselt, bevor sie hochgeladen werden, und die Dateien auf diesem Gerät bleiben, wo sie sind.';

  @override
  String get vaultWrongAccount => 'Dieser Tresor gehört zu einem anderen PDF NOVA-Konto. Melden Sie sich mit diesem Konto an oder schalten Sie Vault Sync auf diesem Gerät aus.';

  @override
  String get vaultLimitReached => 'Dieses Konto hat bereits 3 Tresore. Löschen Sie einen auf einem Gerät, das ihn nutzt, und versuchen Sie es erneut.';

  @override
  String get vaultPausedOffline => 'Der Offlinemodus ist an: Vault Sync ist pausiert und Ihre Änderungen warten auf diesem Gerät.';

  @override
  String get accountEditName => 'Namen ändern';

  @override
  String get accountNameSaved => 'Name aktualisiert';

  @override
  String get accountDeleteLocal => 'Auf diesem Gerät wird Vault Sync ausgeschaltet und verbundene Cloud-Speicher werden getrennt. Ihre Dokumente bleiben auf diesem Gerät.';

  @override
  String get cloudErrTimeout => 'Der Speicher hat nicht rechtzeitig geantwortet. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get editLongPressMore => 'Lange drücken, um mehr auszuwählen';

  @override
  String get toolStalled => 'Das hat zu lange gedauert und wurde abgebrochen. Deine Originaldatei ist unverändert. Versuche es erneut oder mit weniger Seiten.';

  @override
  String get scanPartlySearchableTitle => 'Einige Seiten sind nicht durchsuchbar';

  @override
  String scanOcrPartly(String pages) {
    return 'Der auf Seite $pages gelesene Text ließ sich nicht prüfen (zum Beispiel Handschrift) und wurde daher weggelassen. Die übrigen Seiten sind durchsuchbar.';
  }

  @override
  String get accountCheckVerification => 'Bestätigungsstatus aktualisieren';

  @override
  String get accountStillUnverified => 'Noch nicht bestätigt. Öffne den Link in der E-Mail und versuche es erneut.';

  @override
  String get accountNowVerified => 'E-Mail-Adresse bestätigt';

  @override
  String accountResendWait(int seconds) {
    return 'Du kannst in $seconds s eine weitere E-Mail senden';
  }

  @override
  String get accountContinueFacebook => 'Weiter mit Facebook';

  @override
  String get accountContinueEmail => 'Weiter mit E-Mail';

  @override
  String get filesShowMore => 'Mehr anzeigen';

  @override
  String redactAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Bereiche', one: '1 Bereich');
    return '$_temp0';
  }

  @override
  String get redactHowTo => 'Zum Markieren ziehen. Tippe auf ein Feld, um es zu verschieben, zu ändern oder zu löschen.';

  @override
  String get redactConfirmTitle => 'Markierte Inhalte endgültig entfernen?';

  @override
  String get redactConfirmBody => 'Das lässt sich nach dem Speichern der neuen PDF nicht rückgängig machen.';

  @override
  String get redactConfirmAction => 'Endgültig schwärzen';

  @override
  String get redactColor => 'Schwärzungsfarbe';

  @override
  String get redactConfirmApplyTitle => 'Schwärzung anwenden?';

  @override
  String get redactConfirmMessage => 'Die Schwärzung entfernt den ausgewählten Inhalt dauerhaft und kann nach dem Speichern nicht rückgängig gemacht werden.';

  @override
  String get redactConfirmApply => 'Schwärzung anwenden';

  @override
  String get signNotDigitalShort => 'Bildsignatur · ohne Zertifikat';

  @override
  String get signSaveToVault => 'Im Tresor speichern';

  @override
  String get signAddDate => 'Datum hinzufügen';

  @override
  String get convertUploadPdf => 'PDF wählen / hochladen';

  @override
  String get convertChooseWord => 'Word-Dokument wählen';

  @override
  String get toolExcelToPdf => 'Excel zu PDF';

  @override
  String get toolExcelToPdfSub => 'Tabellen zu PDF auf diesem Telefon';

  @override
  String get convertChooseExcel => 'Excel-Tabelle wählen';

  @override
  String get docFocusEnter => 'Vollbild';

  @override
  String get docFocusExit => 'Vollbild beenden';

  @override
  String get aiAdsTitle => 'Diese KI-Aktion freischalten';

  @override
  String get aiAdsBody => 'Gratis-Version: Jede KI-Aktion wird nach zwei kurzen Werbespots freigeschaltet. PDF NOVA Pro: alle KI-Werkzeuge, keine Werbung.';

  @override
  String aiAdsStep(int current, int total) {
    return 'Werbung $current von $total';
  }

  @override
  String get aiAdsWatch => 'Werbung ansehen';

  @override
  String get aiAdsDismissedBody => 'Die Werbung wurde vor dem Ende geschlossen, daher wurde nichts an PDF NOVA AI gesendet. Ihr Text bleibt erhalten.';

  @override
  String get aiAdsUnavailableBody => 'Gerade konnte keine Werbung geladen werden, daher wurde nichts gesendet. Ihr Text bleibt erhalten. Erneut versuchen oder Pro nutzen – KI ohne Werbung.';

  @override
  String get aiProOnlyTitle => 'PDF fragen und KI-Lernen sind Pro';

  @override
  String get aiProOnlyBody =>
      'PDF NOVA Pro enthält PDF fragen und die KI-Lernwerkzeuge, ohne Werbung. In der Gratis-Version werden die anderen KI-Werkzeuge (Zusammenfassungen, Aufgaben, Übersetzung) nach zwei kurzen Werbespots freigeschaltet.';

  @override
  String get proRowAiPro => 'PDF fragen & KI-Lernen';

  @override
  String get proCellAiAds => 'Je 2 Werbespots';

  @override
  String get settingsQuickBar => 'Schnellaktionen-Benachrichtigung';

  @override
  String get settingsQuickBarSub => 'Scannen, bearbeiten, signieren, KI fragen';

  @override
  String get quickBarDenied => 'Erlaube Benachrichtigungen für PDF NOVA, um die Schnellaktionen anzuzeigen.';

  @override
  String scanObjectsFound(String objects) {
    return 'Auf der Seite: $objects';
  }

  @override
  String scanObjectsRemoved(String objects) {
    return 'Entfernt: $objects';
  }

  @override
  String get scanObjectsRemove => 'Entfernen';

  @override
  String get scanObjectFinger => 'Finger';

  @override
  String get scanObjectPen => 'Stift';

  @override
  String get scanObjectClip => 'Klammer';

  @override
  String get errProNotVerified => 'PDF NOVA konnte deinen Pro-Plan nicht bei Google Play bestätigen. Prüfe deine Verbindung oder stelle deinen Kauf wieder her und versuche es erneut.';

  @override
  String get premiumLapsedEnded => 'Dein Pro-Plan ist beendet (abgelaufen, gekündigt oder in Google Play erstattet). Deine Dokumente bleiben unverändert; Werbung und Limits sind zurück.';

  @override
  String get premiumLapsedUnconfirmed =>
      'Pro ist pausiert: Google Play hat deinen Plan seit über 14 Tagen nicht bestätigt. Verbinde dich mit dem Internet und öffne PDF NOVA erneut oder stelle deinen Kauf wieder her.';

  @override
  String get premiumAwaitingPayment => 'Zahlung ausstehend: Pro startet, sobald Google Play sie bestätigt, auch wenn du die App schließt.';

  @override
  String premiumOfflineGrace(String checked, String until) {
    return 'Zuletzt von Google Play bestätigt am $checked. Ohne Verbindung bleibt Pro bis $until aktiv.';
  }

  @override
  String get myDesigns => 'Meine Designs';

  @override
  String get myDesignsSub => 'Dein eigener Briefkopf oder Hintergrund (PDF, Bild oder Word), wie eine Vorlage verwendet';

  @override
  String get myDesignsImport => 'Design importieren';

  @override
  String get myDesignsImported => 'Design zu Meine Designs hinzugefügt';

  @override
  String get myDesignsEmpty => 'Noch keine Designs';

  @override
  String get myDesignsEmptyBody =>
      'Importiere ein PDF, ein Bild (PNG, JPEG) oder ein Word-Dokument. Es bleibt auf diesem Telefon und wird zum Hintergrund neuer Dokumente oder zum Briefkopf deiner PDFs.';

  @override
  String get myDesignsProTitle => 'Meine Designs sind Pro';

  @override
  String get myDesignsProBody => 'Mit PDF NOVA Pro importierst du deinen eigenen Briefkopf oder Hintergrund und nutzt ihn wie eine integrierte Vorlage. Die kostenlosen Vorlagen bleiben verfügbar.';

  @override
  String get myDesignsUseAs => 'Dokument mit diesem Design erstellen';

  @override
  String get myDesignsRenameTitle => 'Design umbenennen';

  @override
  String get myDesignsNameHint => 'Name des Designs';

  @override
  String get myDesignsDeleteTitle => 'Dieses Design löschen?';

  @override
  String myDesignsDeleteBody(String name) {
    return '„$name“ wird aus Meine Designs entfernt. Bereits damit erstellte Dokumente bleiben unverändert.';
  }

  @override
  String get letterheadMyDesignSub => 'Ein in Meine Designs gespeichertes Design, hinter jede Seite gelegt';

  @override
  String get settingsCloudOffInOffline => 'Im Offlinemodus aus';

  @override
  String get settingsCertSignSub => 'Ihre .p12-/.pfx-Zertifikate';

  @override
  String rewardOfferDocs(int count) {
    return 'Sieh dir eine Werbung an, um $count weitere Dokumentvorgänge freizuschalten';
  }

  @override
  String rewardDocsUnlocked(int count) {
    return '$count Dokumentvorgänge freigeschaltet';
  }

  @override
  String get aiAdsUnlocked => 'KI-Zugang freigeschaltet';

  @override
  String get rewardOffline => 'Zum Freischalten dieses Vorgangs ist eine Internetverbindung erforderlich.';

  @override
  String get rewardAdNotNow => 'Gerade ist keine Werbung verfügbar.';

  @override
  String get rewardVerifying => 'Deine Werbung wird noch überprüft. Versuche es gleich noch einmal – du musst sie nicht erneut ansehen.';

  @override
  String get rewardCheckAgain => 'Erneut prüfen';

  @override
  String get rewardRejected => 'Diese Werbung konnte nicht überprüft werden, daher wurde nichts freigeschaltet.';

  @override
  String get settingsSecAccount => 'Konto & Tarif';

  @override
  String get settingsSecAppearance => 'Darstellung';

  @override
  String get settingsSecDocuments => 'Dokumente & Viewer';

  @override
  String get settingsSecScan => 'Scan & OCR';

  @override
  String get settingsSecStorage => 'Speicher';

  @override
  String get settingsSecNotifications => 'Benachrichtigungen & Schnellaktionen';

  @override
  String get settingsSecAbout => 'Info';

  @override
  String get settingsAccountOptionalSub => 'Optional. Lokale Werkzeuge brauchen es nie.';

  @override
  String get settingsManageAccount => 'Konto verwalten';

  @override
  String get settingsConnectedAccount => 'Verbundenes Konto';

  @override
  String get settingsQuickBarBlocked => 'Benachrichtigungen sind für PDF NOVA blockiert.';

  @override
  String get premiumRestoreFailed => 'Käufe konnten nicht wiederhergestellt werden. Versuche es erneut.';

  @override
  String get fontLibSearch => 'Schriften suchen…';

  @override
  String get fontLibDocument => 'Schriften im Dokument';

  @override
  String get fontLibRecent => 'Zuletzt verwendet';

  @override
  String get fontLibSans => 'Serifenlos';

  @override
  String get fontLibSerif => 'Serifenschrift';

  @override
  String get fontLibMono => 'Festbreite';

  @override
  String get fontLibArabic => 'Arabisch';

  @override
  String get fontLibDisplay => 'Display / Handschrift';

  @override
  String get fontLibCustom => 'Eigene';

  @override
  String get fontLibImport => 'Schrift importieren';

  @override
  String fontLibCompatible(String fonts) {
    return 'Kompatibel mit $fonts (gleiche Breiten)';
  }

  @override
  String fontLibSimilar(String fonts) {
    return 'Ähnlich wie $fonts';
  }

  @override
  String get fontLibDownload => 'Wird bei der ersten Verwendung geladen';

  @override
  String fontLibOffline(String family) {
    return '$family ist noch nicht heruntergeladen und es besteht keine Verbindung. Einmal mit Verbindung verwenden, danach bleibt sie offline verfügbar.';
  }

  @override
  String fontLibIntegrity(String family) {
    return '$family konnte nicht überprüft werden und wurde nicht verwendet. Bitte erneut versuchen.';
  }

  @override
  String fontLibImported(String family) {
    return 'Schrift hinzugefügt: $family';
  }

  @override
  String get fontLibImportTooLarge => 'Diese Schriftdatei ist größer als 15 MB.';

  @override
  String get fontLibImportInvalid => 'Diese Datei ist keine gültige TTF- oder OTF-Schrift.';

  @override
  String get fontLibImportCollection => 'Schriftsammlungen (.ttc) werden nicht unterstützt. Wähle eine einzelne TTF- oder OTF-Datei.';

  @override
  String get fontLibImportRestricted => 'Die Lizenz dieser Schrift erlaubt keine Einbettung in Dokumente.';

  @override
  String get fontLibNoResults => 'Keine Schriften gefunden';

  @override
  String get fontLibMedium => 'Mittel';

  @override
  String get fontLibSemiBold => 'Halbfett';

  @override
  String get fontLibExtraBold => 'Extrafett';

  @override
  String get bgIce => 'Eisblau';

  @override
  String get bgIvory => 'Warmes Elfenbein';

  @override
  String get bgBeige => 'Sanftes Beige';

  @override
  String get bgSage => 'Salbei';

  @override
  String get bgGray => 'Hellgrau';

  @override
  String get accentBurgundy => 'Burgunder';

  @override
  String get accentCoral => 'Koralle';

  @override
  String get accentCyan => 'Cyan';

  @override
  String get accentTeal => 'Petrol';

  @override
  String get accentAmber => 'Bernstein';

  @override
  String get accentGraphite => 'Graphit';

  @override
  String get colorMore => 'Weitere Farben';

  @override
  String get colorCustom => 'Eigene';

  @override
  String get colorHue => 'Farbton';

  @override
  String get colorSaturation => 'Sättigung';

  @override
  String get colorLightness => 'Helligkeit';

  @override
  String get scanUseGoogle => 'Zum Google-Scanner wechseln';

  @override
  String get scanSwitchingToGoogle => 'Objekt erkannt · Google-Scanner wird geöffnet';

  @override
  String get scanGoogleUnavailable => 'Der Google-Scanner ist auf diesem Telefon nicht verfügbar. Scanne weiter mit PDF NOVA.';

  @override
  String get translateLayoutOnSub =>
      'Eine Kopie dieses PDFs mit der Übersetzung anstelle des Textes: gleiche Schriften, Farben und Positionen. Auf diesem Telefon; gescannte Seiten bleiben, wie sie sind.';

  @override
  String get translateLayoutNeeds => 'Für ein auf diesem Telefon übersetztes PDF: Wählen Sie Auf dem Gerät und einen Seitenbereich oder das ganze Dokument.';

  @override
  String get translateLayoutNoText => 'Nichts an Ort und Stelle zu übersetzen: Diese Seiten sind Scans. Schalten Sie „Layout exakt beibehalten“ aus, um ihren erkannten Text zu übersetzen.';

  @override
  String translateLayoutScansKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count gescannte Seiten bleiben unverändert', one: '1 gescannte Seite bleibt unverändert');
    return '$_temp0';
  }

  @override
  String translateLayoutKeptOriginal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abschnitte konnten nicht geschrieben werden und bleiben in der Originalsprache',
      one: '1 Abschnitt konnte nicht geschrieben werden und bleibt in der Originalsprache',
    );
    return '$_temp0';
  }

  @override
  String get scanEraser => 'Zauberradierer';

  @override
  String get scanEraserHint => 'Malen Sie über einen Finger, Fleck, Stempel oder Handschrift: Das Papier ringsum ersetzt es.';

  @override
  String get scanEraserBrush => 'Pinselgröße';

  @override
  String get scanEraserUndo => 'Rückgängig';

  @override
  String get scanEraserClear => 'Alles löschen';

  @override
  String get scanEraserApply => 'Radieren';

  @override
  String get scanEraserNothing => 'Malen Sie zuerst über das, was Sie entfernen möchten.';

  @override
  String get translateOnDeviceAbout =>
      'Auf diesem Telefon übersetzt: Nichts wird gesendet, und es funktioniert offline. Jede Sprache braucht ihr Modell (etwa 30 MB, einmal geladen, unter Modelle verwalten löschbar). Nötig für „Layout exakt beibehalten“.';

  @override
  String get translateCloudAbout =>
      'Der gewählte Text wird an den KI-Dienst von PDF NOVA gesendet, übersetzt und zurückgegeben; nichts wird gespeichert. Besser für lange, juristische oder technische Texte, mit Stilebenen (Recht, Geschäft, Wissenschaft, Technik) und Glossarsperre. Braucht eine Internetverbindung.';
}
