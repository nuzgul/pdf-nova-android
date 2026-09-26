// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Paperly';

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
  String get profileTooltip => 'Dein Paperly';

  @override
  String get profileTitle => 'Dein Paperly';

  @override
  String get profilePlanFree => 'Kostenloser Tarif';

  @override
  String get profilePlanPremium => 'Paperly Pro';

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
  String get homeStorageTitle => 'Paperly-Bibliothek';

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
    return '„$name“ wird dauerhaft aus Paperly entfernt. Anderswo gespeicherte Kopien sind nicht betroffen.';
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
  String get docDetailsLocationValue => 'Private Paperly-Bibliothek (dieses Gerät)';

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
  String get toolDisabledNeedsBackend => 'Erfordert den Paperly-Cloud-Dienst (nicht eingerichtet)';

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
  String get toolReadAloud => 'Vorlesen';

  @override
  String get toolReadAloudSub => 'PDF mit Gerätestimmen anhören';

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
  String get toolWhiteoutSub => 'Inhalt nur optisch abdecken (keine sichere Schwärzung)';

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
  String get toolRepair => 'PDF reparieren';

  @override
  String get toolRepairSub => 'Struktur einer beschädigten Datei neu aufbauen';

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
  String get toolOfficeToPdfSub => 'Word-, Excel- und PowerPoint-Dateien in PDF umwandeln';

  @override
  String get toolPdfToOffice => 'PDF zu Office';

  @override
  String get toolPdfToOfficeSub => 'Ein PDF in bearbeitbares Word, Excel oder PowerPoint umwandeln';

  @override
  String get toolProtect => 'PDF schützen';

  @override
  String get toolProtectSub => 'AES-256-Passwortverschlüsselung hinzufügen';

  @override
  String get toolUnlock => 'PDF entsperren';

  @override
  String get toolUnlockSub => 'Schutz mit dem richtigen Passwort entfernen';

  @override
  String get toolRedact => 'PDF schwärzen';

  @override
  String get toolRedactSub => 'Sensible Inhalte schwärzen und dauerhaft entfernen';

  @override
  String get toolMetadata => 'Metadaten entfernen';

  @override
  String get toolMetadataSub => 'Autor, Titel und andere Eigenschaften ansehen oder entfernen';

  @override
  String get toolWatermark => 'Wasserzeichen';

  @override
  String get toolWatermarkSub => 'VERTRAULICH, ENTWURF oder eigenen Text hinzufügen';

  @override
  String get toolPageNumbers => 'Seitenzahlen';

  @override
  String get toolPageNumbersSub => 'Anpassbare Seitenzahlen an beliebiger Position hinzufügen';

  @override
  String get toolHeaderFooter => 'Kopf- & Fußzeile';

  @override
  String get toolHeaderFooterSub => 'Text, Logos, Datum und Seitenzahlen in Kopf- oder Fußzeilen einfügen';

  @override
  String get toolStamp => 'Stempel';

  @override
  String get toolStampSub => 'Genehmigungs-, Prüf-, Entwurfs- oder eigene Stempel auf dein PDF setzen';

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
  String get toolAskPdfSub => 'Fragen stellen und Antworten mit Seitenangaben erhalten';

  @override
  String get toolSummarize => 'PDF zusammenfassen';

  @override
  String get toolSummarizeSub => 'Kernsätze, Daten und Beträge mit ihren Seiten';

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
  String get toolStudySub => 'Notizen, Karteikarten, Quiz und Prüfungsübungen aus einem PDF';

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
  String get scanQualityMax => 'Maximal (300 DPI)';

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
  String get settingsPrivacy => 'Datenschutz & Sicherheit';

  @override
  String get settingsLocalFirst => 'Lokal zuerst';

  @override
  String get settingsCloudProcessing => 'Cloud-Verarbeitung';

  @override
  String get settingsCloudProcessingSub => 'KI und Cloud-Konvertierung erlauben, mit Nachfrage bei jeder Nutzung';

  @override
  String get settingsCloudNote =>
      'Dokumente werden auf diesem Gerät verarbeitet. Inhalte werden nur an den Paperly-Dienst gesendet, wenn du eine KI- oder Cloud-Konvertierungsfunktion startest und bestätigst.';

  @override
  String get settingsAutoPurge => 'Temporäre Dateien automatisch löschen';

  @override
  String get settingsAutoPurgeSub => 'Entfernt temporäre Paperly-Dateien, die älter als 24 Stunden sind, beim Start oder erneuten Öffnen';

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
  String get settingsSmartCategoriesSub => 'Kategorien auf dem Gerät anhand von Dateinamen und Text vorschlagen';

  @override
  String get settingsAdPrivacy => 'Datenschutzoptionen für Werbung';

  @override
  String get settingsAdPrivacySub => 'Deine Werbeeinwilligung prüfen';

  @override
  String get settingsAi => 'KI-Copilot-Einstellungen';

  @override
  String get settingsAiEngine => 'KI-Engine';

  @override
  String get settingsAiEngineCloud => 'Paperly-Cloud (fragt vor dem Senden)';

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
  String get settingsAbout => 'Über Paperly';

  @override
  String get settingsReading => 'Lesen';

  @override
  String get settingsKeepAwake => 'Bildschirm beim Lesen anlassen';

  @override
  String get settingsNightReading => 'Nachtlesefilter';

  @override
  String get settingsNightReadingSub => 'Dunkelt Seiten auf dem Bildschirm ab; Dateien werden nie verändert';

  @override
  String settingsVersion(String version) {
    return 'Paperly für Android • v$version';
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
  String get aboutTitle => 'Über Paperly';

  @override
  String get aboutBody => 'Paperly ist ein lokaler Dokumentenarbeitsplatz zum Lesen, Scannen, Bearbeiten, Signieren und Konvertieren von PDFs.';

  @override
  String get aboutLicenses => 'Open-Source-Lizenzen';

  @override
  String get helpTitle => 'Hilfe & Support';

  @override
  String get helpFaqOpen => 'Wie öffne ich ein PDF aus einer anderen App?';

  @override
  String get helpFaqOpenA => 'Wähle in einer beliebigen App „Öffnen mit“ oder „Teilen“ und dann Paperly. Die Datei wird in deine private Paperly-Bibliothek kopiert.';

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
  String get helpFaqRedactA => 'Ja. Geschwärzte Seiten werden ohne die markierten Bereiche als Bilder neu aufgebaut, dann prüft Paperly, dass sich der Text nicht mehr auslesen lässt.';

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
  String get onbPrivacyBody => 'Paperly arbeitet auf deinem Gerät. Nichts wird hochgeladen, außer du wählst eine Cloud-Funktion – und du wirst vorher gefragt.';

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
  String get errPermissionDenied => 'Paperly hat dafür keine Berechtigung.';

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
  String get errAiUnavailable => 'KI ist nicht verfügbar. Der Paperly-Dienst ist nicht eingerichtet oder nicht erreichbar.';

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
  String get permCameraBody => 'Paperly nutzt die Kamera nur zum Scannen von Dokumenten. Fotos bleiben auf diesem Gerät.';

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
  String get successSavedToLibrary => 'In deiner Paperly-Bibliothek gespeichert';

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
  String get viewerAskAi => 'KI fragen';

  @override
  String get passwordTitle => 'Passwort erforderlich';

  @override
  String get passwordBody => 'Dieses PDF ist geschützt. Gib das Passwort ein, um es zu öffnen. Paperly speichert es nie.';

  @override
  String get passwordHint => 'Passwort';

  @override
  String get passwordShow => 'Passwort anzeigen';

  @override
  String get passwordHide => 'Passwort verbergen';

  @override
  String get premiumAccess => 'PAPERLY PRO ZUGANG';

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
  String get premiumUnavailable => 'Abos sind auf diesem Build oder Gerät noch nicht verfügbar. Paperly bleibt kostenlos voll nutzbar.';

  @override
  String get premiumWelcome => 'Willkommen bei Paperly Pro';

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
  String rewardBody(int count) {
    return 'Sieh dir eine kurze Werbung an, um $count weitere Dokumentvorgänge freizuschalten. Lesen, Suchen und Lesezeichen bleiben kostenlos.';
  }

  @override
  String rewardWatch(int count) {
    return 'Werbung ansehen • $count freischalten';
  }

  @override
  String get rewardViewPremium => 'Premium ansehen';

  @override
  String get rewardFootnote => 'Werbefinanziertes Paperly • dein Dokument bleibt geöffnet und unverändert';

  @override
  String get rewardLoading => 'Werbung wird geladen…';

  @override
  String get rewardLoadingBody => 'Die Werbung stammt von Google. Dauer und Schließen-Schaltfläche werden von der Werbung bestimmt.';

  @override
  String rewardGranted(int count) {
    return '+$count Vorgänge freigeschaltet';
  }

  @override
  String get rewardGrantedBody => 'Danke, dass du Paperly unterstützt. Dein Export wird jetzt fortgesetzt.';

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
  String get originalsUntouched => 'Deine Originaldateien werden nie verändert – Paperly erstellt ein neues Dokument.';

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
  String get organizeHint => 'Tippen zum Auswählen • gedrückt halten und ziehen zum Neuordnen';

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
  String get imgFitImage => 'An Bild anpassen';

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
  String get imgNone => 'Keiner';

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
  String get protectAction => 'PDF schützen';

  @override
  String get protectInfo => 'Verschlüsselt eine neue Kopie mit AES-256. Wer sie öffnet, braucht das Passwort.';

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
  String get protectNoRecovery => 'Paperly speichert dieses Passwort nie und kann es nicht wiederherstellen. Bewahre es sicher auf.';

  @override
  String get unlockAction => 'Passwort entfernen';

  @override
  String get unlockInfo => 'Du hast das richtige Passwort eingegeben. Paperly speichert eine ungeschützte Kopie; das geschützte Original bleibt erhalten.';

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
      'Entfernt Titel, Autor, Betreff, Stichwörter, Ersteller, Produzent und Änderungsdatum aus einer neuen Kopie. Manche Reader verlangen ein Erstellungsdatum, daher kann es bleiben.';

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
      'Reduzieren schränkt die Bearbeitbarkeit ein: Felder lassen sich nicht mehr ausfüllen und Kommentare nicht mehr bearbeiten. Paperly speichert eine neue Kopie und behält dein Original.';

  @override
  String get repairAction => 'Reparieren & Kopie speichern';

  @override
  String get repairInfo =>
      'Paperly liest die Datei mit einer toleranten PDF-Engine neu ein und schreibt eine saubere neue Struktur. Das behebt viele beschädigte Dateien (defekte Querverweistabellen, abgebrochenes Speichern). Dateien, die sich gar nicht öffnen lassen, können auf dem Gerät nicht repariert werden.';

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
  String get filterColor => 'Magische Farbe';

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
  String get scanIdPrivacy => 'Ausweisscans bleiben auf diesem Gerät. Paperly lädt Ausweisdaten nie hoch und liest sie nicht aus.';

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
      'Behält jede Seite exakt bei und fügt eine unsichtbare Textebene hinzu, sodass das PDF durchsuchbar und markierbar wird. Paperly prüft das Ergebnis vor dem Speichern.';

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
  String get receiptNothingFound => 'Paperly hat keine Belegfelder gefunden. Du kannst sie eintippen und trotzdem exportieren.';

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
  String get annHintWhiteout => 'Ziehen, um einen Bereich weiß abzudecken.';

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
  String get editExistingBody => 'Änderungen ersetzen diesen Text im PDF. Zeichen, die die Originalschrift nicht enthält, werden in Inter gezeichnet.';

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
  String get compareOriginal => 'Original';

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
  String get compareIdenticalBody => 'Der Text auf allen Seiten stimmt überein. Bilder und Layout werden nicht verglichen.';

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
  String get aiName => 'Paperly Intelligence';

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
  String get aiModeLocalBodyCanEnable => 'Nichts verlässt dein Smartphone. Antworten sind zitierte Passagen mit Seitenzahl. Aktiviere Paperly AI für ausformulierte Antworten.';

  @override
  String get aiModeCloud => 'Paperly AI ist aktiv';

  @override
  String get aiModeCloudBody =>
      'Nur die für deine Frage relevanten Passagen werden an den Paperly-Server gesendet, um eine belegte Antwort zu verfassen. Sie werden weder gespeichert noch zum Training genutzt. Jederzeit in den Einstellungen abschaltbar.';

  @override
  String get aiEnableCloud => 'Paperly AI aktivieren';

  @override
  String get aiConsentTitle => 'Passagen an Paperly AI senden?';

  @override
  String get aiConsentBody =>
      'Für Antworten sendet Paperly die Teile deines Dokuments, die zu deiner Frage passen (nicht die ganze Datei), an den Paperly-Server, der mit einem KI-Modell antwortet. Nach der Antwort wird nichts gespeichert, und nichts wird für Training oder Werbung genutzt. Du kannst das in den Einstellungen abschalten.';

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
  String get aiTagCloud => 'Paperly AI';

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
  String get webPrivacy => 'Dein Smartphone lädt die Seite direkt. Paperly-Server sind nicht beteiligt.';

  @override
  String get webLimits => 'Seiten, die eine Anmeldung erfordern oder Inhalte per Skript aufbauen, werden eventuell unvollständig dargestellt. Prüfe das Ergebnis vor dem Teilen.';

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
      'Die Office-Konvertierung läuft auf dem Paperly-Server. Die Datei wird verschlüsselt übertragen, konvertiert, an dich zurückgegeben und sofort vom Server gelöscht. Sie wird für nichts anderes verwendet.';

  @override
  String get convertPrivacy => 'Die Konvertierung erfolgt auf dem Paperly-Server, nachdem du dem Upload zugestimmt hast. Alles andere in Paperly bleibt auf deinem Smartphone.';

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
  String get settingsAiFeatures => 'KI-Funktionen';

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
  String get settingsAiExplain =>
      'Die lokale Suche findet Passagen, Daten, Beträge und Aufgaben in deinen Dokumenten auf diesem Gerät. Cloud-KI ergänzt ausformulierte Zusammenfassungen, Antworten, Übersetzung und Lernwerkzeuge.';

  @override
  String get settingsCloudAiInfo =>
      'Cloud-KI sendet nur die für deine Anfrage nötigen Teile eines Dokuments an den Paperly-Server – und nur mit deiner Zustimmung. In diesem Build ist kein Paperly-Server eingerichtet, daher werden Cloud-Funktionen als nicht verfügbar angezeigt. Alles auf dem Gerät funktioniert weiter.';

  @override
  String get topUpgrade => 'UPGRADE';

  @override
  String get topUpgradeSemantics => 'Auf Paperly Premium upgraden';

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
  String get errCloudNotConfigured => 'Dafür wird Cloud-KI benötigt, die in dieser Paperly-Version noch nicht eingerichtet ist.';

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
  String get aiTasksNone => 'In diesem Dokument wurden keine ausdrücklichen Aufgaben oder Fristen gefunden.';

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
  String get aiSummaryLocalNote => 'Auf deinem Gerät gelesen: Angaben und Sätze aus dem Dokument mit Seitenzahlen. Aktiviere Paperly AI für eine geschriebene Zusammenfassung.';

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
  String get convertCloudHigh => 'Paperly Cloud · hohe Genauigkeit';

  @override
  String get convertNeedsCloud => 'Diese Konvertierung erfordert Paperly Cloud.';

  @override
  String get convertFidelityBasic =>
      'Auf deinem Handy konvertiert: Text, Überschriften, Listen, Tabellen und Bilder bleiben erhalten. Genaue Schriften und Positionen können abweichen (einfaches Layout).';

  @override
  String get convertFidelityTables => 'Auf deinem Telefon umgewandelt: Die Tabellen im PDF werden zu Tabellenblättern, Beträge zu Zahlen. Text außerhalb von Tabellen ist nicht enthalten.';

  @override
  String get convertFidelityHigh => 'Hohe Qualität mit Paperly Cloud (Adobe PDF Services): Die Datei wird hochgeladen, umgewandelt und danach gelöscht.';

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
  String get proTitle => 'Paperly Pro';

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
  String get proGet => 'Paperly Pro holen';

  @override
  String get proStoreSoon => 'Käufe sind möglich, sobald Paperly bei Google Play ist. Alles andere funktioniert kostenlos.';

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
  String proCellPerDay(int count) {
    return '$count pro Tag';
  }

  @override
  String get proActive => 'Du hast Pro';

  @override
  String get proManage => 'Abo verwalten';

  @override
  String get aiQuotaTitle => 'Die kostenlosen KI-Aktionen für heute sind verbraucht';

  @override
  String aiQuotaBody(int count) {
    return 'Die kostenlose Version enthält $count KI-Aktionen pro Tag (Zusammenfassungen, Antworten, Übersetzung, Lernen). Paperly Pro hebt das Limit auf – oder versuche es morgen wieder.';
  }

  @override
  String get aiQuotaSeePro => 'Paperly Pro ansehen';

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
  String get toolTocSub => 'Lesezeichen und Kapitel hinzufügen, umbenennen oder ordnen';

  @override
  String get toolLetterhead => 'Briefkopf / Hintergrund';

  @override
  String get toolLetterheadSub => 'Briefkopf, Bild oder Hintergrund zu PDF-Seiten hinzufügen';

  @override
  String get toolPdfA => 'PDF/A-Archiv';

  @override
  String get toolPdfASub => 'Eine archivsichere PDF/A-Kopie speichern';

  @override
  String get toolFindReplace => 'Suchen und ersetzen';

  @override
  String get toolFindReplaceSub => 'Wörter finden und im ganzen PDF ersetzen';

  @override
  String get toolCreateForm => 'Ausfüllbares Formular erstellen';

  @override
  String get toolCreateFormSub => 'Textfelder, Kontrollkästchen und Unterschriften';

  @override
  String get toolAddLinks => 'Link hinzufügen';

  @override
  String get toolAddLinksSub => 'Text oder Bereiche mit Websites, E-Mails oder Seiten verknüpfen';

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
  String get resizeInfo => 'Der Inhalt jeder Seite wird auf die neue Größe skaliert und zentriert, ohne Verzerrung.';

  @override
  String get extractImagesAction => 'Bilder extrahieren';

  @override
  String get extractImagesInfo => 'Speichert jedes im PDF eingebettete Bild als eigene Datei in Originalqualität. Duplikate werden übersprungen.';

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
      'read_aloud': 'Liest das Dokument mit den Stimmen deines Telefons vor und hebt jeden Satz hervor. Wähle Stimme, Tempo und Startseite.',
      'reading_mode': 'Zeigt die Seiten im Vollbild ohne Leisten, mit einem augenschonenden Nachtmodus.',
      'scan': 'Erfasst Papierdokumente mit der Kamera: Paperly erkennt die Seitenränder, richtet die Seite gerade, bereinigt den Hintergrund und speichert ein PDF.',
      'duplex_scan': 'Scanne alle Vorderseiten eines Stapels, dreh ihn um und scanne die Rückseiten. Paperly bringt jede Seite in die richtige Reihenfolge und kann leere Rückseiten weglassen.',
      'high_speed_scan': 'Nimmt automatisch eine Seite auf, sobald eine neue ruhig unter die Kamera gehalten wird – so scannst du einen Stapel ohne zu tippen.',
      'id_scan': 'Scannt Vorder- und Rückseite eines Ausweises und platziert beide in Originalgröße auf einer Seite.',
      'receipt_scan': 'Scannt lange, schmale Kassenbons und liest Geschäft, Datum, Summe und Steuer für Spesenabrechnungen aus.',
      'book_scan': 'Scannt aufgeschlagene Bücher, glättet gewölbte Seiten und kann eine Doppelseite in zwei Seiten teilen.',
      'image_to_pdf': 'Macht aus Fotos und Bildern (JPG, PNG, WEBP) ein PDF mit Reihenfolge, Seitenformat und Rändern nach Wahl.',
      'text_to_pdf': 'Erstellt ein sauberes PDF aus eingetipptem oder eingefügtem Text.',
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
      'repair': 'Baut die innere Struktur eines PDFs neu auf, das sich nicht öffnen lässt oder falsch angezeigt wird.',
      'grayscale': 'Erstellt eine Graustufen- oder reine Schwarzweiß-Kopie des PDFs; der Text bleibt markierbar.',
      'pdf_to_jpg': 'Speichert jede Seite als JPG-Bild in der gewünschten Auflösung.',
      'pdf_to_png': 'Speichert jede Seite als verlustfreies PNG-Bild.',
      'pdf_to_text': 'Exportiert den gesamten Text des PDFs als TXT-Datei.',
      'extract_images': 'Speichert die im PDF enthaltenen Bilder als einzelne Dateien, ohne Duplikate.',
      'pdfa': 'Erstellt eine PDF/A-Kopie für die Langzeitarchivierung, deren Aussehen auch in Jahren gleich bleibt.',
      'office_to_pdf': 'Wandelt Word-, Excel- und PowerPoint-Dateien (DOCX, XLSX, PPTX) auf dem Telefon in PDF um.',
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
      'translate': 'Übersetzt den Text des Dokuments in eine andere Sprache und speichert ihn als neues PDF.',
      'study': 'Erstellt Lernmaterial aus einem PDF: Notizen, Karteikarten, Quiz, Übungs- und Prüfungsfragen, Glossare, Gliederungen und mehr, jeweils mit Seitenverweis.',
      'multi_ai': 'Stelle eine Frage zu mehreren Dokumenten gleichzeitig und erhalte eine Antwort, die zu jeder Angabe Dokument und Seite nennt.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Einen Vertrag aus der E-Mail öffnen und nach „Kündigung“ suchen.',
      'read_aloud': 'Einen Bericht auf dem Arbeitsweg anhören.',
      'reading_mode': 'Abends im Bett ein langes Kapitel lesen.',
      'scan': 'Einen unterschriebenen Vertrag scannen und als PDF zurückschicken.',
      'duplex_scan': 'Einen Stapel beidseitiger Briefe in einem Durchgang digitalisieren.',
      'high_speed_scan': 'Ein 20-seitiges Skript in einer Minute scannen.',
      'id_scan': 'Einem Vermieter eine Kopie deines Ausweises schicken.',
      'receipt_scan': 'Belege einer Dienstreise für die Erstattung aufbewahren.',
      'book_scan': 'Ein Kapitel aus einem Bibliotheksbuch scannen.',
      'image_to_pdf': 'Fotos deiner Hausaufgaben zu einem PDF zusammenfassen.',
      'text_to_pdf': 'Eine schnelle Notiz in ein teilbares PDF verwandeln.',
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
    return 'Paperly kann nicht mehr in $folder schreiben. Wähle den Ordner in den Einstellungen erneut.';
  }

  @override
  String get saveFolderAskTitle => 'Wo soll Paperly deine Dateien speichern?';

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
  String get settingsSaveLocationAppOnly => 'Nur in Paperly';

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
      'Auf deinem Telefon in ein bearbeitbares Word-Dokument umgewandelt: Text behält Schriftarten, Größen, Stärke, Farben und seine Stelle auf der Seite; farbige Flächen, Linien, Tabellenrahmen, Bilder (mit Transparenz) sowie Kopf- und Fußzeile bleiben erhalten, und Tabellen bleiben echte Tabellen. Diagramme und gezeichnete Logos werden nicht nachgezeichnet.';

  @override
  String get convertFidelityLayoutPptx =>
      'Auf dem Telefon umgewandelt: eine Folie pro Seite. Bilder, Formen und Farben bleiben, wie sie sind, und der gesamte Text wird zu bearbeitbaren Textfeldern an seiner Stelle.';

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
  String get accentIndigo => 'Paperly-Indigo';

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
  String get settingsAppLockSub => 'Fingerabdruck oder Gesicht beim Öffnen von Paperly verlangen. Die Displaysperre dient als Ersatz.';

  @override
  String get settingsAppLockCredential => 'Kein Fingerabdruck oder Gesicht eingerichtet: Paperly fragt nach der Displaysperre (PIN, Muster oder Passwort).';

  @override
  String get settingsAppLockNotEnrolled => 'Richten Sie in den Android-Einstellungen einen Fingerabdruck, ein Gesicht oder eine Displaysperre ein, um dies zu nutzen.';

  @override
  String get settingsAppLockUnavailable => 'Dieses Gerät hat weder einen biometrischen Sensor noch eine Displaysperre, daher kann Paperly nicht gesperrt werden.';

  @override
  String get appLockReason => 'Paperly entsperren';

  @override
  String get appLockTitle => 'Paperly ist gesperrt';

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
  String get signImageBody => 'Wählen Sie ein Foto oder Bild Ihrer Unterschrift. Paperly schneidet leere Ränder ab.';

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
  String get adPanelNote => 'Werbung hält Paperly kostenlos';
}
