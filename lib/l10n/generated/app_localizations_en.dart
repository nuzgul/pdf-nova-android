// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Paperly';

  @override
  String get tagline => 'Everything you need to work with documents.';

  @override
  String get navHome => 'Home';

  @override
  String get navFiles => 'Files';

  @override
  String get navTools => 'Tools';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonShare => 'Share';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRename => 'Rename';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonClose => 'Close';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied to clipboard';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonManage => 'Manage';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonRedo => 'Redo';

  @override
  String get commonSaveToDevice => 'Save to device';

  @override
  String get commonSavedToDevice => 'Saved to your device';

  @override
  String get commonAllPages => 'All pages';

  @override
  String commonPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages', one: '1 page');
    return '$_temp0';
  }

  @override
  String commonPageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get commonNotAvailable => 'Not available yet';

  @override
  String get commonRequiresNetwork => 'Requires internet';

  @override
  String get commonOnDevice => 'On-device';

  @override
  String get commonLearnMore => 'Learn more';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonSelectDocument => 'Choose a document';

  @override
  String get commonImportFromDevice => 'Import from device';

  @override
  String get commonNoDocumentsYet => 'No documents in your library yet';

  @override
  String commonFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count selected', one: '1 selected');
    return '$_temp0';
  }

  @override
  String get profileTooltip => 'Your Paperly';

  @override
  String get profileTitle => 'Your Paperly';

  @override
  String get profilePlanFree => 'Free plan';

  @override
  String get profilePlanPremium => 'Paperly Pro';

  @override
  String profileCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count free operations left', one: '1 free operation left', zero: 'No free operations left');
    return '$_temp0';
  }

  @override
  String get profileNoAccount => 'No account needed. Your documents stay on this device unless you choose a cloud feature.';

  @override
  String get homeSearchHint => 'Search documents, tools, scans...';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homeOnDevice => 'On-device';

  @override
  String get qaScan => 'Scan';

  @override
  String get qaOpenPdf => 'Open PDF';

  @override
  String get qaSign => 'Sign';

  @override
  String get qaEdit => 'Edit PDF';

  @override
  String get homeAskTitle => 'Ask your PDF';

  @override
  String get homeAskBody => 'Summarize complex files, extract clauses, or ask questions about any document.';

  @override
  String get homeAskActions => 'Find action items';

  @override
  String get homeRecent => 'Recent Documents';

  @override
  String get homePopularTools => 'Popular Tools';

  @override
  String get homeUtilitySuite => 'Utility Suite';

  @override
  String get homeStorageTitle => 'Paperly Library';

  @override
  String homeStorageUsed(String size) {
    return '$size used on this device';
  }

  @override
  String get homeEmptyTitle => 'Your workspace is ready';

  @override
  String get homeEmptyBody => 'Open a PDF or scan your first document. Everything stays on this device.';

  @override
  String get filesTitle => 'Files';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count files', one: '1 file');
    return '$_temp0';
  }

  @override
  String get filesSearchHint => 'Search in files, folders, tags…';

  @override
  String filesDeviceStorage(String free) {
    return 'Device storage ($free free)';
  }

  @override
  String get filesLocalOnly => 'Local only';

  @override
  String get filterAll => 'All';

  @override
  String get filterPdfs => 'PDFs';

  @override
  String get filterScans => 'Scans';

  @override
  String get filterConverted => 'Converted';

  @override
  String get filterSigned => 'Signed';

  @override
  String get filterFavorites => 'Favorites';

  @override
  String get filesQuickFolders => 'Quick folders';

  @override
  String get filesNewFolder => 'New folder';

  @override
  String get filesFolderName => 'Folder name';

  @override
  String filesFolderFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count files', one: '1 file', zero: 'Empty');
    return '$_temp0';
  }

  @override
  String get filesRecentDocuments => 'Recent documents';

  @override
  String get filesAddDocument => 'Add Document';

  @override
  String get filesListView => 'List view';

  @override
  String get filesGridView => 'Grid view';

  @override
  String get filesSort => 'Sort';

  @override
  String get sortRecent => 'Recently opened';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortNameAz => 'Name A–Z';

  @override
  String get sortNameZa => 'Name Z–A';

  @override
  String get sortLargest => 'Largest';

  @override
  String get sortSmallest => 'Smallest';

  @override
  String get filesEmptyTitle => 'No files yet';

  @override
  String get filesEmptyBody => 'Import a PDF from your device or scan a document to get started.';

  @override
  String get filesNoResultsTitle => 'No matches';

  @override
  String filesNoResultsBody(String query) {
    return 'Nothing matches “$query”. Try another name, tag or category.';
  }

  @override
  String get filesAllFolders => 'All files';

  @override
  String get filesDeleteFolder => 'Delete folder';

  @override
  String get filesDeleteFolderBody => 'The folder is removed. Documents inside stay in your library.';

  @override
  String get docActionOpen => 'Open';

  @override
  String get docActionRename => 'Rename';

  @override
  String get docActionFavorite => 'Add to favorites';

  @override
  String get docActionUnfavorite => 'Remove from favorites';

  @override
  String get docActionShare => 'Share';

  @override
  String get docActionDuplicate => 'Duplicate';

  @override
  String get docActionMove => 'Move to folder';

  @override
  String get docActionTags => 'Category & tags';

  @override
  String get docActionDetails => 'Details';

  @override
  String get docActionDelete => 'Delete';

  @override
  String get docActionSaveToDevice => 'Save a copy to device';

  @override
  String get docRenameTitle => 'Rename document';

  @override
  String get docRenameHint => 'Document name';

  @override
  String get docDeleteTitle => 'Delete this document?';

  @override
  String docDeleteBody(String name) {
    return '“$name” will be permanently removed from Paperly. Copies you saved elsewhere are not affected.';
  }

  @override
  String get docMoveTitle => 'Move to folder';

  @override
  String get docMoveNone => 'No folder';

  @override
  String get docDuplicated => 'Copy created';

  @override
  String get docDetailsTitle => 'Document details';

  @override
  String get docDetailsName => 'Name';

  @override
  String get docDetailsSize => 'Size';

  @override
  String get docDetailsPages => 'Pages';

  @override
  String get docDetailsType => 'Type';

  @override
  String get docDetailsCreated => 'Added';

  @override
  String get docDetailsModified => 'Modified';

  @override
  String get docDetailsOpened => 'Last opened';

  @override
  String get docDetailsSource => 'Source';

  @override
  String get docDetailsCategory => 'Category';

  @override
  String get docDetailsTags => 'Tags';

  @override
  String get docDetailsLocation => 'Stored in';

  @override
  String get docDetailsLocationValue => 'Paperly private library (this device)';

  @override
  String get docTagsTitle => 'Category & tags';

  @override
  String get docTagsHint => 'Add tags, separated by commas';

  @override
  String get docCategoryNone => 'Uncategorized';

  @override
  String docCategorySuggested(String category) {
    return 'Suggested: $category';
  }

  @override
  String get tagEncrypted => 'Encrypted';

  @override
  String get tagSigned => 'Signed';

  @override
  String get tagOcr => 'OCR Ready';

  @override
  String get tagScanned => 'Scanned';

  @override
  String get tagConverted => 'Converted';

  @override
  String get tagEdited => 'Edited';

  @override
  String get categoryReceipts => 'Receipts';

  @override
  String get categoryInvoices => 'Invoices';

  @override
  String get categoryContracts => 'Contracts';

  @override
  String get categoryIdDocuments => 'ID Documents';

  @override
  String get categorySchool => 'School';

  @override
  String get categoryWork => 'Work';

  @override
  String get categoryForms => 'Forms';

  @override
  String get categoryBooks => 'Books';

  @override
  String get categoryOther => 'Other';

  @override
  String get sourceImported => 'Imported';

  @override
  String get sourceScan => 'Scan';

  @override
  String get sourceConverted => 'Converted';

  @override
  String get sourceSigned => 'Signed';

  @override
  String get sourceEdited => 'Edited';

  @override
  String get sourceMerged => 'Merged';

  @override
  String get sourceSplit => 'Split';

  @override
  String get sourceCompressed => 'Compressed';

  @override
  String get sourceOcr => 'OCR';

  @override
  String get sourceRedacted => 'Redacted';

  @override
  String get sourceProtected => 'Protected';

  @override
  String get toolsTitle => 'All Tools';

  @override
  String toolsSubtitle(int count) {
    return '$count document tools, offline first';
  }

  @override
  String get toolsProFree => 'PRO & FREE';

  @override
  String get toolsSearchHint => 'Search tools (e.g. compress, sign, ocr)';

  @override
  String toolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count TOOLS', one: '1 TOOL');
    return '$_temp0';
  }

  @override
  String get toolsNoResults => 'No tool matches your search';

  @override
  String get toolsRecent => 'Recently used';

  @override
  String get toolDisabledNeedsBackend => 'Needs the Paperly cloud service (not configured)';

  @override
  String get toolDisabledNotReady => 'Coming soon';

  @override
  String get catRead => 'Read';

  @override
  String get catCreate => 'Create & Capture';

  @override
  String get catEdit => 'Edit & Markup';

  @override
  String get catSign => 'Sign & Fill';

  @override
  String get catOrganize => 'Organize Pages';

  @override
  String get catOptimize => 'Optimize & Repair';

  @override
  String get catConvert => 'File Conversion';

  @override
  String get catSecurity => 'Privacy & Security';

  @override
  String get catDesign => 'Document Design';

  @override
  String get catSmart => 'Smart AI & OCR';

  @override
  String get chipAll => 'All';

  @override
  String get chipCreate => 'Create';

  @override
  String get chipEdit => 'Edit';

  @override
  String get chipConvert => 'Convert';

  @override
  String get chipOptimize => 'Optimize';

  @override
  String get chipOrganize => 'Organize';

  @override
  String get chipSecurity => 'Security';

  @override
  String get chipSmart => 'Smart';

  @override
  String get toolReader => 'PDF Reader';

  @override
  String get toolReaderSub => 'Open and read any PDF';

  @override
  String get toolReadAloud => 'Read Aloud';

  @override
  String get toolReadAloudSub => 'Listen to a PDF with device voices';

  @override
  String get toolReadingMode => 'Reading Mode';

  @override
  String get toolReadingModeSub => 'Clean, full-screen reading with a night option';

  @override
  String get toolScan => 'Scan to PDF';

  @override
  String get toolScanSub => 'Scan multi-page documents with the camera';

  @override
  String get toolHighSpeedScan => 'High-Speed Scan';

  @override
  String get toolHighSpeedScanSub => 'Auto-capture a stack of pages hands-free';

  @override
  String get toolIdScan => 'ID Scan';

  @override
  String get toolIdScanSub => 'Both sides of an ID card on one page';

  @override
  String get toolReceiptScan => 'Receipt Scan';

  @override
  String get toolReceiptScanSub => 'Capture receipts and extract totals';

  @override
  String get toolBookScan => 'Book Scan';

  @override
  String get toolBookScanSub => 'Scan open books and split facing pages';

  @override
  String get toolImageToPdf => 'Image to PDF';

  @override
  String get toolImageToPdfSub => 'Convert JPG, PNG, WEBP to PDF';

  @override
  String get toolTextToPdf => 'Text to PDF';

  @override
  String get toolTextToPdfSub => 'Type or paste text into a clean PDF';

  @override
  String get toolWebToPdf => 'Web Page to PDF';

  @override
  String get toolWebToPdfSub => 'Save a public web page as PDF';

  @override
  String get toolEditText => 'Edit PDF';

  @override
  String get toolEditTextSub => 'Change text, add text and images';

  @override
  String get toolAnnotate => 'Annotate PDF';

  @override
  String get toolAnnotateSub => 'Highlight, draw, notes, shapes & stamps';

  @override
  String get toolAddImage => 'Add Image';

  @override
  String get toolAddImageSub => 'Place and resize images on pages';

  @override
  String get toolWhiteout => 'Whiteout';

  @override
  String get toolWhiteoutSub => 'Cover content visually (not secure redaction)';

  @override
  String get toolSign => 'Sign PDF';

  @override
  String get toolSignSub => 'Draw, type or import your signature';

  @override
  String get toolFillForms => 'Fill Forms';

  @override
  String get toolFillFormsSub => 'Complete interactive PDF forms';

  @override
  String get toolMerge => 'Merge PDFs';

  @override
  String get toolMergeSub => 'Combine multiple PDFs into one';

  @override
  String get toolSplit => 'Split PDF';

  @override
  String get toolSplitSub => 'Separate by pages or ranges';

  @override
  String get toolOrganize => 'Organize Pages';

  @override
  String get toolOrganizeSub => 'Reorder, rotate, duplicate or delete';

  @override
  String get toolExtractPages => 'Extract Pages';

  @override
  String get toolExtractPagesSub => 'Export selected pages to a new PDF';

  @override
  String get toolCompress => 'Compress PDF';

  @override
  String get toolCompressSub => 'Make a PDF smaller for email and upload';

  @override
  String get toolFlatten => 'Flatten PDF';

  @override
  String get toolFlattenSub => 'Merge annotations and forms into pages';

  @override
  String get toolRepair => 'Repair PDF';

  @override
  String get toolRepairSub => 'Rebuild a damaged file\'s structure';

  @override
  String get toolPdfToJpg => 'PDF to JPG';

  @override
  String get toolPdfToJpgSub => 'Export pages as JPEG images';

  @override
  String get toolPdfToPng => 'PDF to PNG';

  @override
  String get toolPdfToPngSub => 'Export pages as lossless PNG images';

  @override
  String get toolPdfToText => 'PDF to Text';

  @override
  String get toolPdfToTextSub => 'Export the text layer as TXT';

  @override
  String get toolOfficeToPdf => 'Office to PDF';

  @override
  String get toolOfficeToPdfSub => 'Convert Word, Excel and PowerPoint files to PDF';

  @override
  String get toolPdfToOffice => 'PDF to Office';

  @override
  String get toolPdfToOfficeSub => 'Convert a PDF to editable Word, Excel or PowerPoint';

  @override
  String get toolProtect => 'Protect PDF';

  @override
  String get toolProtectSub => 'Add AES-256 password encryption';

  @override
  String get toolUnlock => 'Unlock PDF';

  @override
  String get toolUnlockSub => 'Remove protection with the valid password';

  @override
  String get toolRedact => 'Redact PDF';

  @override
  String get toolRedactSub => 'Black out and permanently remove sensitive content';

  @override
  String get toolMetadata => 'Remove Metadata';

  @override
  String get toolMetadataSub => 'View or remove author, title and other properties';

  @override
  String get toolWatermark => 'Watermark';

  @override
  String get toolWatermarkSub => 'Add CONFIDENTIAL, DRAFT or your own text';

  @override
  String get toolPageNumbers => 'Page Numbers';

  @override
  String get toolPageNumbersSub => 'Add customizable page numbers to any position';

  @override
  String get toolHeaderFooter => 'Header & Footer';

  @override
  String get toolHeaderFooterSub => 'Add text, logos, dates and page numbers to page headers or footers';

  @override
  String get toolStamp => 'Stamps';

  @override
  String get toolStampSub => 'Place approval, review, draft or custom stamps on your PDF';

  @override
  String get toolOcr => 'OCR Text';

  @override
  String get toolOcrSub => 'Extract editable text from scans';

  @override
  String get toolSearchable => 'Searchable PDF';

  @override
  String get toolSearchableSub => 'Make scanned pages searchable and copyable';

  @override
  String get toolTranslate => 'Translate';

  @override
  String get toolTranslateSub => 'Translate a PDF’s text into another language';

  @override
  String get toolAskPdf => 'Ask PDF';

  @override
  String get toolAskPdfSub => 'Ask questions and get answers with page references';

  @override
  String get toolSummarize => 'Summarize PDF';

  @override
  String get toolSummarizeSub => 'Key sentences, dates and amounts with their pages';

  @override
  String get toolCompare => 'Compare PDFs';

  @override
  String get toolCompareSub => 'Compare two PDFs and see what changed';

  @override
  String get toolExtractTables => 'Extract Tables';

  @override
  String get toolExtractTablesSub => 'Export the tables in a PDF to CSV';

  @override
  String get toolStudy => 'AI Study Tools';

  @override
  String get toolStudySub => 'Notes, flashcards, quizzes and exam practice from a PDF';

  @override
  String get toolMultiAi => 'Ask Across PDFs';

  @override
  String get toolMultiAiSub => 'Ask one question across several PDFs';

  @override
  String get toolReceiptExtract => 'Receipt Extraction';

  @override
  String get toolReceiptExtractSub => 'Vendor, date, total and tax to CSV';

  @override
  String get badgeHd => 'HD';

  @override
  String get badgeEsign => 'ESIGN';

  @override
  String get badgeOnDevice => 'On-Device';

  @override
  String get badgeAes => 'AES-256';

  @override
  String get badgeAi => 'AI Copilot';

  @override
  String get badgeCloud => 'Cloud';

  @override
  String get badgeNew => 'NEW';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Preferences, privacy and on-device processing';

  @override
  String get settingsPlanFree => 'Free';

  @override
  String get settingsPlanPro => 'Pro Member';

  @override
  String get settingsStatDocs => 'Documents';

  @override
  String get settingsStatExports => 'Exports';

  @override
  String get settingsStatCloud => 'Cloud uploads';

  @override
  String get settingsStatCloudValue => 'Off';

  @override
  String get settingsStatCloudOn => 'Opt-in';

  @override
  String get settingsUpgrade => 'Upgrade';

  @override
  String get settingsManage => 'Manage';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Interface theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsDocuments => 'Documents & conversion';

  @override
  String get settingsViewerMode => 'Default viewer mode';

  @override
  String get viewerContinuous => 'Continuous scroll';

  @override
  String get viewerHorizontal => 'Horizontal pages';

  @override
  String get viewerSingle => 'Single page';

  @override
  String get settingsSaveLocation => 'Default save location';

  @override
  String get settingsScanQuality => 'Scan capture quality';

  @override
  String get scanQualityStandard => 'Standard (150 DPI)';

  @override
  String get scanQualityHigh => 'High (200 DPI)';

  @override
  String get scanQualityMax => 'Maximum (300 DPI)';

  @override
  String get settingsCompression => 'PDF compression default';

  @override
  String get compressionLight => 'Light';

  @override
  String get compressionBalanced => 'Balanced';

  @override
  String get compressionMaximum => 'Maximum';

  @override
  String get settingsOcrLanguage => 'OCR language';

  @override
  String get ocrAuto => 'Automatic';

  @override
  String get langEnglish => 'English';

  @override
  String get langFrench => 'French';

  @override
  String get langArabic => 'Arabic';

  @override
  String get langSpanish => 'Spanish';

  @override
  String get langGerman => 'German';

  @override
  String get langItalian => 'Italian';

  @override
  String get settingsPrivacy => 'Privacy & security';

  @override
  String get settingsLocalFirst => 'Local-first';

  @override
  String get settingsCloudProcessing => 'Cloud processing';

  @override
  String get settingsCloudProcessingSub => 'Allow AI and cloud conversion after asking each time';

  @override
  String get settingsCloudNote => 'Documents are processed on this device. Content is only sent to the Paperly service when you start an AI or cloud conversion feature and confirm.';

  @override
  String get settingsAutoPurge => 'Auto-purge temporary files';

  @override
  String get settingsAutoPurgeSub => 'Removes Paperly\'s temporary files older than 24 hours when the app starts or reopens';

  @override
  String get settingsStorage => 'Storage footprint';

  @override
  String settingsStorageSub(String size) {
    return '$size of temporary files';
  }

  @override
  String get settingsClear => 'Clear';

  @override
  String settingsCleared(String size) {
    return 'Freed $size';
  }

  @override
  String get settingsSmartCategories => 'Smart categories';

  @override
  String get settingsSmartCategoriesSub => 'Suggest categories on-device from file names and text';

  @override
  String get settingsAdPrivacy => 'Ad privacy choices';

  @override
  String get settingsAdPrivacySub => 'Review your advertising consent';

  @override
  String get settingsAi => 'AI copilot preferences';

  @override
  String get settingsAiEngine => 'AI engine';

  @override
  String get settingsAiEngineCloud => 'Paperly cloud (asks before sending)';

  @override
  String get settingsAiEngineOff => 'Not configured — on-device passage finder only';

  @override
  String get settingsAiRetention => 'Data retention policy';

  @override
  String get settingsAiRetentionValue => 'No training on your files';

  @override
  String get settingsAiConsentReset => 'Reset AI consent';

  @override
  String get settingsGeneral => 'General & legal';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsHelp => 'Help & support';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of service';

  @override
  String get settingsAbout => 'About Paperly';

  @override
  String get settingsReading => 'Reading';

  @override
  String get settingsKeepAwake => 'Keep screen awake while reading';

  @override
  String get settingsNightReading => 'Night reading filter';

  @override
  String get settingsNightReadingSub => 'Dims pages on screen; files are never altered';

  @override
  String settingsVersion(String version) {
    return 'Paperly for Android • v$version';
  }

  @override
  String get settingsFooter => 'Local-first architecture • Your documents stay on your device';

  @override
  String get settingsPremiumState => 'Ads & Premium';

  @override
  String get settingsPremiumActive => 'Pro active — no ads, unlimited operations';

  @override
  String get settingsDebugPremium => 'Developer: simulate Pro';

  @override
  String get aboutTitle => 'About Paperly';

  @override
  String get aboutBody => 'Paperly is a local-first document workspace for reading, scanning, editing, signing and converting PDFs.';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get helpTitle => 'Help & support';

  @override
  String get helpFaqOpen => 'How do I open a PDF from another app?';

  @override
  String get helpFaqOpenA => 'Choose “Open with” or “Share” in any app and pick Paperly. The file is copied into your private Paperly library.';

  @override
  String get helpFaqCredits => 'What are free operations?';

  @override
  String get helpFaqCreditsA =>
      'Reading, searching and bookmarking are always free. Creating a new document (scan, merge, compress…) uses one free operation. You get 3 to start; watch a short ad to unlock 2 more, or go Pro for unlimited.';

  @override
  String get helpFaqPrivacy => 'Are my documents uploaded?';

  @override
  String get helpFaqPrivacyA => 'No. Everything runs on your device. Only AI and cloud conversion send content, and only after you confirm.';

  @override
  String get helpFaqRedact => 'Is redaction permanent?';

  @override
  String get helpFaqRedactA => 'Yes. Redacted pages are rebuilt as images with the marked areas removed, then Paperly verifies the text can no longer be extracted.';

  @override
  String get helpContact => 'Contact support';

  @override
  String get splashLoading => 'Preparing your workspace';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbGetStarted => 'Get started';

  @override
  String get onbPrivacyTitle => 'Your documents stay yours';

  @override
  String get onbPrivacyBody => 'Paperly works on your device. Nothing is uploaded unless you choose a cloud feature, and you\'ll be asked first.';

  @override
  String get onbScanTitle => 'Scan anything, instantly';

  @override
  String get onbScanBody => 'Auto-detect page edges, fix perspective, clean up and export crisp multi-page PDFs.';

  @override
  String get onbAiTitle => 'Ask your documents';

  @override
  String get onbAiBody => 'Find answers with page citations, summarize long files and study smarter.';

  @override
  String get errFileNotFound => 'The file could not be found. It may have been moved or deleted.';

  @override
  String get errPermissionDenied => 'Paperly doesn\'t have permission to do that.';

  @override
  String get errUnsupportedFile => 'This file type isn\'t supported.';

  @override
  String get errCorruptPdf => 'This PDF appears to be damaged and couldn\'t be opened.';

  @override
  String get errEncryptedPdf => 'This PDF is password protected.';

  @override
  String get errIncorrectPassword => 'That password is incorrect.';

  @override
  String get errOutOfStorage => 'Not enough storage space on this device.';

  @override
  String get errFileTooLarge => 'This file is too large to process on this device.';

  @override
  String get errProcessingFailed => 'Something went wrong while processing. Your original file is unchanged.';

  @override
  String get errConversionFailed => 'The conversion didn\'t complete. Your original file is unchanged.';

  @override
  String get errOcrFailed => 'Text recognition failed for this document.';

  @override
  String get errCameraUnavailable => 'The camera isn\'t available right now.';

  @override
  String get errAiUnavailable => 'AI is unavailable. The Paperly service isn\'t configured or reachable.';

  @override
  String get errAdUnavailable => 'Ad unavailable.';

  @override
  String get errNetworkUnavailable => 'No internet connection.';

  @override
  String get errNotSmaller => 'This PDF is already well optimized — compression wouldn\'t make it smaller. Your file was kept as is.';

  @override
  String get errCancelled => 'Cancelled.';

  @override
  String get errInsufficientCredits => 'You\'re out of free operations.';

  @override
  String get errBillingUnavailable => 'Subscriptions aren\'t available on this device right now.';

  @override
  String get errRedactionVerification => 'Redaction could not be verified, so nothing was saved.';

  @override
  String get errTitle => 'Something went wrong';

  @override
  String get permCameraTitle => 'Camera access needed';

  @override
  String get permCameraBody => 'Paperly uses the camera only to scan documents. Photos stay on this device.';

  @override
  String get permOpenSettings => 'Open settings';

  @override
  String get permDeniedTitle => 'Permission denied';

  @override
  String get pickerTitle => 'Choose a document';

  @override
  String get pickerTitleMulti => 'Choose documents';

  @override
  String get pickerLibrary => 'From your library';

  @override
  String pickerUseSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documents', one: '1 document');
    return 'Use $_temp0';
  }

  @override
  String get processingTitle => 'Processing…';

  @override
  String processingPage(int page, int total) {
    return 'Processing page $page of $total';
  }

  @override
  String get processingSaving => 'Saving your document…';

  @override
  String get successTitle => 'Done!';

  @override
  String get successSavedToLibrary => 'Saved to your Paperly library';

  @override
  String successFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count files created', one: '1 file created');
    return '$_temp0';
  }

  @override
  String get viewerGoToPage => 'Go to page';

  @override
  String get viewerGo => 'Go';

  @override
  String get viewerPages => 'Pages';

  @override
  String get viewerBookmarks => 'Bookmarks';

  @override
  String get viewerOutline => 'Outline';

  @override
  String get viewerNoBookmarks => 'No bookmarks yet';

  @override
  String get viewerNoBookmarksBody => 'Tap the bookmark icon while reading to save a page.';

  @override
  String get viewerNoOutline => 'This document has no outline';

  @override
  String get viewerExitReading => 'Exit reading mode';

  @override
  String get viewerLockOrientation => 'Lock orientation';

  @override
  String get viewerMoreTools => 'More tools';

  @override
  String get viewerPrint => 'Print';

  @override
  String get viewerOpenLink => 'Open external link?';

  @override
  String get viewerReadingProgress => 'Reading progress';

  @override
  String get viewerAddBookmark => 'Bookmark this page';

  @override
  String get viewerRemoveBookmark => 'Remove bookmark';

  @override
  String get viewerMore => 'More options';

  @override
  String get viewerSearchHint => 'Search in document';

  @override
  String get viewerNoMatches => 'No matches';

  @override
  String get viewerPrevMatch => 'Previous match';

  @override
  String get viewerNextMatch => 'Next match';

  @override
  String get viewerAnnotate => 'Annotate';

  @override
  String get viewerAskAi => 'Ask AI';

  @override
  String get passwordTitle => 'Password required';

  @override
  String get passwordBody => 'This PDF is protected. Enter its password to open it. Paperly never stores it.';

  @override
  String get passwordHint => 'Password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get premiumAccess => 'PAPERLY PRO ACCESS';

  @override
  String get premiumHeadline => 'Do more with your documents.';

  @override
  String get premiumSub => 'Unlimited document operations, no ads, and AI copilot access.';

  @override
  String get premiumBenefitNoAds => 'No ads, ever';

  @override
  String get premiumBenefitNoAdsBody => 'No rewarded unlocks and no interstitials — just your work.';

  @override
  String get premiumBenefitUnlimited => 'Unlimited operations';

  @override
  String get premiumBenefitUnlimitedBody => 'Scan, merge, compress, sign, convert and export as often as you like.';

  @override
  String get premiumBenefitAi => 'AI Copilot';

  @override
  String get premiumBenefitAiBody => 'Summaries, Q&A with page citations, study tools and multi-PDF questions (fair-use limits apply).';

  @override
  String get premiumBenefitOcr => 'OCR & searchable PDFs';

  @override
  String get premiumBenefitOcrBody => 'Turn scans into searchable, selectable documents on-device.';

  @override
  String get premiumBenefitSign => 'Unlimited signing';

  @override
  String get premiumBenefitSignBody => 'Sign, initial and date as many documents as you need.';

  @override
  String get premiumYearly => 'Yearly';

  @override
  String get premiumMonthly => 'Monthly';

  @override
  String premiumPerYear(String price) {
    return '$price / year';
  }

  @override
  String premiumPerMonth(String price) {
    return '$price / month';
  }

  @override
  String premiumSave(int percent) {
    return 'SAVE $percent%';
  }

  @override
  String get premiumCancelAnytime => 'Cancel anytime in Google Play.';

  @override
  String get premiumSubscribe => 'Subscribe';

  @override
  String get premiumProcessing => 'Processing…';

  @override
  String get premiumContinueFree => 'Continue with Free Version';

  @override
  String get premiumRestore => 'Restore Purchases';

  @override
  String get premiumUnavailable => 'Subscriptions aren\'t available yet on this build or device. Paperly stays fully usable for free.';

  @override
  String get premiumWelcome => 'Welcome to Paperly Pro';

  @override
  String get premiumWelcomeBody => 'Ads are gone and your operations are unlimited.';

  @override
  String get premiumFailed => 'The purchase didn\'t go through. You were not charged.';

  @override
  String get premiumCancelled => 'Purchase cancelled.';

  @override
  String get premiumNothingToRestore => 'No previous purchase was found for this Google account.';

  @override
  String get rewardTitle => 'You\'ve used your free operations';

  @override
  String rewardBody(int count) {
    return 'Watch a short ad to unlock $count more document operations. Reading, searching and bookmarking stay free.';
  }

  @override
  String rewardWatch(int count) {
    return 'Watch ad • unlock $count';
  }

  @override
  String get rewardViewPremium => 'View Premium';

  @override
  String get rewardFootnote => 'Ad-supported Paperly • your document stays open and unchanged';

  @override
  String get rewardLoading => 'Loading ad…';

  @override
  String get rewardLoadingBody => 'The ad is provided by Google. Its length and close button are controlled by the ad.';

  @override
  String rewardGranted(int count) {
    return '+$count operations unlocked';
  }

  @override
  String get rewardGrantedBody => 'Thanks for supporting Paperly. Your export will continue now.';

  @override
  String get rewardDismissed => 'Ad closed early';

  @override
  String get rewardDismissedBody => 'The ad was closed before it finished, so no operations were unlocked.';

  @override
  String get rewardUnavailableBody => 'No ad could be loaded right now. Your document and edits are kept — try again, or go Pro for unlimited operations.';

  @override
  String creditHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uses 1 free operation • $count left',
      one: 'Uses 1 free operation • 1 left',
      zero: 'No free operations left — watch an ad to unlock more',
    );
    return '$_temp0';
  }

  @override
  String get outputName => 'Output file name';

  @override
  String get originalsUntouched => 'Your original files are never modified — Paperly writes a new document.';

  @override
  String get reorderHandle => 'Drag to reorder';

  @override
  String get selectAll => 'Select all';

  @override
  String get selectNone => 'Clear';

  @override
  String get pagesLabel => 'Pages';

  @override
  String mergeAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Merge $count files', one: 'Add one more file', zero: 'Merge PDFs');
    return '$_temp0';
  }

  @override
  String get mergeSuccess => 'PDFs merged';

  @override
  String get mergeFiles => 'Files';

  @override
  String get mergeOrder => 'Merge order';

  @override
  String get mergeDragHint => 'Drag to reorder';

  @override
  String get mergeEmpty => 'Add at least two PDFs';

  @override
  String get mergeEmptyBody => 'Pick documents from your library or import them from your device.';

  @override
  String get mergeRemove => 'Remove from merge';

  @override
  String get mergeAddFiles => 'Add files';

  @override
  String get splitRanges => 'Page ranges';

  @override
  String get splitEveryN => 'Every N pages';

  @override
  String get splitEveryPage => 'Every page';

  @override
  String get splitSelected => 'Selected pages';

  @override
  String get splitRangesLabel => 'Ranges';

  @override
  String get splitRangesHelp => 'Each range becomes a separate PDF';

  @override
  String get splitEveryLabel => 'Pages per file';

  @override
  String get splitEveryInvalid => 'Enter a number of 1 or more';

  @override
  String get splitSelectPages => 'Select at least one page';

  @override
  String get splitTapPages => 'Tap pages to select them';

  @override
  String splitPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count files will be created', one: '1 file will be created');
    return '$_temp0';
  }

  @override
  String splitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Create $count PDFs', one: 'Create 1 PDF');
    return '$_temp0';
  }

  @override
  String get rangeSyntax => 'Use numbers and ranges like 1-3, 5, 8-12';

  @override
  String rangeOutOfBounds(int count) {
    return 'Pages must be between 1 and $count';
  }

  @override
  String get rangeReversed => 'A range must go from low to high (e.g. 3-7)';

  @override
  String get organizeHint => 'Tap to select • long-press and drag to reorder';

  @override
  String get organizeSave => 'Save organized PDF';

  @override
  String organizeExtract(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Extract $count pages', one: 'Extract 1 page', zero: 'Select pages to extract');
    return '$_temp0';
  }

  @override
  String get organizeExtractOnly => 'Export only the selected pages';

  @override
  String get organizeKeepOne => 'A PDF needs at least one page.';

  @override
  String get organizeRotateLeft => 'Rotate left';

  @override
  String get organizeRotateRight => 'Rotate right';

  @override
  String get organizeDuplicate => 'Duplicate';

  @override
  String imgCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images', one: '1 image', zero: 'No images');
    return '$_temp0';
  }

  @override
  String get imgCreate => 'Create PDF';

  @override
  String get imgEmpty => 'Add images';

  @override
  String get imgEmptyBody => 'JPG, PNG and WEBP images become one page each.';

  @override
  String get imgAdd => 'Add images';

  @override
  String get imgReorderHint => 'Long-press and drag to reorder';

  @override
  String get imgPaper => 'Paper size';

  @override
  String get imgFitImage => 'Fit to image';

  @override
  String get imgOrientation => 'Orientation';

  @override
  String get imgAuto => 'Auto';

  @override
  String get imgPortrait => 'Portrait';

  @override
  String get imgLandscape => 'Landscape';

  @override
  String get imgMargin => 'Margin';

  @override
  String get imgNone => 'None';

  @override
  String get imgSmall => 'Small';

  @override
  String get imgMedium => 'Medium';

  @override
  String get imgLarge => 'Large';

  @override
  String get imgFit => 'Image fit';

  @override
  String get imgFitContain => 'Fit';

  @override
  String get imgFitCover => 'Fill page';

  @override
  String get imgFitStretch => 'Stretch';

  @override
  String get imgQuality => 'Quality';

  @override
  String get imgQualityHigh => 'High';

  @override
  String get imgQualityBalanced => 'Balanced';

  @override
  String get imgQualitySmall => 'Smaller file';

  @override
  String get p2iExport => 'Export images';

  @override
  String p2iExportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Export $count images', one: 'Export 1 image');
    return '$_temp0';
  }

  @override
  String get p2iFormat => 'Format';

  @override
  String get p2iPages => 'Pages';

  @override
  String p2iCurrent(int page) {
    return 'Current page ($page)';
  }

  @override
  String get p2iResolution => 'Resolution';

  @override
  String get p2iScreen => 'Screen';

  @override
  String get p2iStandard => 'Standard';

  @override
  String get p2iPrint => 'Print';

  @override
  String get compressAbout => 'How compression works';

  @override
  String get compressAboutBody =>
      'Light re-packs the file losslessly, so text stays selectable. Recommended and Maximum re-draw each page as an optimized image — much smaller, but text is no longer selectable or searchable. You always see the real final size, and if a file can\'t be made smaller, it\'s left untouched.';

  @override
  String get compressAction => 'Compress PDF';

  @override
  String get compressSuccess => 'PDF compressed';

  @override
  String compressOriginal(String size) {
    return 'Original: $size';
  }

  @override
  String get compressMode => 'Select compression mode';

  @override
  String get compressLight => 'Light';

  @override
  String get compressRecommended => 'Recommended';

  @override
  String get compressMaximum => 'Maximum';

  @override
  String get compressLightBody => 'Lossless re-packing. Best for printing and documents you still need to search or copy from.';

  @override
  String get compressBalancedBody => 'Best balance for email and uploads without visible degradation on screen.';

  @override
  String get compressMaximumBody => 'Aggressive reduction for strict upload limits and slow connections.';

  @override
  String get compressKeepsText => 'Keeps text';

  @override
  String get compressRasterTag => 'Pages as images';

  @override
  String get compressLightDetail => 'Maximum stream compression • structure rebuilt';

  @override
  String get compressBalancedDetail => '150 DPI page images • JPEG quality 70';

  @override
  String get compressMaximumDetail => '100 DPI page images • JPEG quality 50';

  @override
  String get compressRasterWarning => 'Text will no longer be selectable or searchable, and links, bookmarks, forms and password protection won\'t be carried over. Your original file is kept.';

  @override
  String get compressAdvanced => 'Advanced compression rules';

  @override
  String get compressStripMetadata => 'Strip metadata';

  @override
  String get compressStripMetadataBody => 'Removes author, creator and producer information';

  @override
  String compressSavedPct(int pct) {
    return '$pct% saved';
  }

  @override
  String compressFreed(String size, String pct) {
    return '$size freed ($pct% reduction)';
  }

  @override
  String get compressNewDoc => 'New document';

  @override
  String get compressReclaimed => 'Storage reclaimed';

  @override
  String get protectAction => 'Protect PDF';

  @override
  String get protectInfo => 'Encrypts a new copy with AES-256. Anyone opening it will need the password.';

  @override
  String get protectPassword => 'Password';

  @override
  String get protectMinLength => 'At least 6 characters';

  @override
  String get protectConfirm => 'Confirm password';

  @override
  String get protectMismatch => 'Passwords don\'t match';

  @override
  String get protectWeak => 'Weak';

  @override
  String get protectFair => 'Fair';

  @override
  String get protectStrong => 'Strong';

  @override
  String get protectAllowPrint => 'Allow printing';

  @override
  String get protectAllowCopy => 'Allow copying text';

  @override
  String get protectNoRecovery => 'Paperly never stores this password and can\'t recover it. Keep it somewhere safe.';

  @override
  String get unlockAction => 'Remove password';

  @override
  String get unlockInfo => 'You entered the correct password. Paperly will save an unprotected copy; the protected original is kept.';

  @override
  String get unlockNotProtected => 'This PDF isn\'t password protected';

  @override
  String get unlockNotProtectedBody => 'There\'s nothing to unlock.';

  @override
  String get metaAction => 'Remove metadata';

  @override
  String get metaBefore => 'Current properties';

  @override
  String get metaAfter => 'Properties after cleaning';

  @override
  String get metaNone => 'No identifying properties found.';

  @override
  String get metaInfo => 'Removes title, author, subject, keywords, creator, producer and modification date from a new copy. Some viewers require a creation date, so it may remain.';

  @override
  String get metaTitle => 'Title';

  @override
  String get metaAuthor => 'Author';

  @override
  String get metaSubject => 'Subject';

  @override
  String get metaKeywords => 'Keywords';

  @override
  String get metaCreator => 'Creator';

  @override
  String get metaProducer => 'Producer';

  @override
  String get metaCreated => 'Created';

  @override
  String get metaModified => 'Modified';

  @override
  String get designApply => 'Apply & save copy';

  @override
  String get designPageWord => 'Page';

  @override
  String get designPreset => 'Preset';

  @override
  String get designCustomText => 'Custom text';

  @override
  String get designAddDate => 'Add today\'s date';

  @override
  String get designColor => 'Color';

  @override
  String get designPosition => 'Position';

  @override
  String get designOpacity => 'Opacity';

  @override
  String get designAngle => 'Angle';

  @override
  String get designFontSize => 'Size';

  @override
  String get designFormat => 'Format';

  @override
  String get designStartPage => 'Start on page';

  @override
  String get designStartNumber => 'First number';

  @override
  String get designHeader => 'Header';

  @override
  String get designFooter => 'Footer';

  @override
  String get designTokenPage => '+ Page number';

  @override
  String get designTokenTotal => '+ Page count';

  @override
  String get designTokenDate => '+ Date';

  @override
  String get designTokenFile => '+ File name';

  @override
  String get designAlignment => 'Alignment';

  @override
  String get alignLeft => 'Left';

  @override
  String get alignCenter => 'Center';

  @override
  String get alignRight => 'Right';

  @override
  String get posTopLeft => 'Top left';

  @override
  String get posTopCenter => 'Top center';

  @override
  String get posTopRight => 'Top right';

  @override
  String get posCenter => 'Center';

  @override
  String get posBottomLeft => 'Bottom left';

  @override
  String get posBottomCenter => 'Bottom center';

  @override
  String get posBottomRight => 'Bottom right';

  @override
  String get flattenAction => 'Flatten & save copy';

  @override
  String get flattenInfo => 'Merges form fields, annotations and signatures into the page so they look the same everywhere and can\'t be changed.';

  @override
  String get flattenWarning => 'Flattening reduces editability: fields can no longer be filled and annotations can\'t be edited. Paperly saves a new copy and keeps your original.';

  @override
  String get repairAction => 'Repair & save copy';

  @override
  String get repairInfo =>
      'Paperly re-reads the file with a tolerant PDF engine and writes a clean new structure. This fixes many damaged files (broken cross-reference tables, truncated saves). Files that can\'t be opened at all can\'t be repaired on-device.';

  @override
  String get pdfToTextAction => 'Export text';

  @override
  String get pdfToTextInfo => 'Exports the document\'s text to a .txt file, page by page. Scanned pages are read with OCR on your phone.';

  @override
  String get textToPdfHint => 'Type or paste your text…';

  @override
  String get textToPdfPaste => 'Paste';

  @override
  String get alignJustify => 'Justify';

  @override
  String get errAlreadySearchable => 'This document already has selectable text on the selected pages — no OCR needed.';

  @override
  String get errNoTextFound => 'No text was found. Try another language, or scan the page again with better light.';

  @override
  String get scanModeDocument => 'Document';

  @override
  String get scanModeBatch => 'Batch / Multi-Page';

  @override
  String get scanModeReceipt => 'Receipt';

  @override
  String get scanModeId => 'ID Card';

  @override
  String get scanModeBook => 'Book';

  @override
  String get scanModeBusinessCard => 'Business Card';

  @override
  String get scanModeWhiteboard => 'Whiteboard';

  @override
  String get scanFlashAuto => 'AUTO';

  @override
  String get scanFlashOn => 'ON';

  @override
  String get scanFlashOff => 'OFF';

  @override
  String get scanAutoScan => 'Auto Scan';

  @override
  String get scanGrid => 'Grid';

  @override
  String get scanCapture => 'Capture page';

  @override
  String get scanImportGallery => 'Import from gallery';

  @override
  String get scanImportInstead => 'Import photos instead';

  @override
  String scanReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Review ($count)', one: 'Review (1)');
    return '$_temp0';
  }

  @override
  String get scanLookingForEdges => 'Point at a document';

  @override
  String get scanAlign => 'Hold steady…';

  @override
  String scanDocumentDetected(int page) {
    return 'Document detected (Page $page)';
  }

  @override
  String scanHoldSteadyAuto(int page) {
    return 'Hold steady • capturing page $page';
  }

  @override
  String get scanIdFront => 'Place the FRONT of the card inside the frame';

  @override
  String get scanIdBack => 'Now flip the card: place the BACK inside the frame';

  @override
  String get scanIdFrontLabel => 'Front';

  @override
  String get scanIdBackLabel => 'Back';

  @override
  String get scanDiscardTitle => 'Discard this scan?';

  @override
  String scanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count captured pages will be deleted.', one: '1 captured page will be deleted.');
    return '$_temp0';
  }

  @override
  String get scanDiscard => 'Discard';

  @override
  String get scanReviewTitle => 'Review scan';

  @override
  String get scanNoPages => 'No pages yet';

  @override
  String get scanRetake => 'Retake';

  @override
  String get scanSmartFilters => 'Smart Filters';

  @override
  String get scanAdjust => 'Adjust';

  @override
  String get scanBrightness => 'Brightness';

  @override
  String get scanContrast => 'Contrast';

  @override
  String get scanSharpen => 'Sharpen text';

  @override
  String get scanReset => 'Reset';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterEnhanced => 'Enhanced';

  @override
  String get filterBw => 'B&W Doc';

  @override
  String get filterGrayscale => 'Grayscale';

  @override
  String get filterColor => 'Magic Color';

  @override
  String get scanFilterAppliedAll => 'Filter applied to all pages';

  @override
  String get scanCrop => 'Crop';

  @override
  String get scanRotate => 'Rotate';

  @override
  String get scanCleanUp => 'Clean Up';

  @override
  String get scanAddPage => 'Add Page';

  @override
  String get scanExportPdf => 'Export as PDF';

  @override
  String get scanDeletePageTitle => 'Delete this page?';

  @override
  String get scanDeletePageBody => 'The captured photo will be removed from this scan.';

  @override
  String get scanAutoRectified => 'Auto-Rectified';

  @override
  String get scanPinchHint => 'Pinch or double tap to inspect';

  @override
  String scanCorner(int n) {
    return 'Corner $n';
  }

  @override
  String get scanFullPage => 'Full page';

  @override
  String get scanDetectEdges => 'Detect edges';

  @override
  String get scanNoEdges => 'No page edges found — adjust the corners manually.';

  @override
  String get scanExportTitle => 'Save scan';

  @override
  String get scanIdLayout => 'Layout';

  @override
  String get scanIdOnePage => 'Both sides on one page';

  @override
  String get scanIdTwoPages => 'Two pages';

  @override
  String get scanIdPrivacy => 'ID scans stay on this device. Paperly never uploads or reads identity data from them.';

  @override
  String get scanMakeSearchable => 'Make searchable (OCR)';

  @override
  String get scanMakeSearchableBody => 'Adds hidden, selectable text so you can search and copy.';

  @override
  String get scanOcrNotForIdCompose => 'Not available for the combined ID layout.';

  @override
  String get scanOnDeviceNote => 'Processing and text recognition run on this device.';

  @override
  String get scanExtractReceipt => 'Extract vendor, date, total and tax';

  @override
  String get ocrRecognizing => 'Recognizing text…';

  @override
  String get ocrAddingLayer => 'Adding searchable text layer…';

  @override
  String get ocrCreateSearchable => 'Create searchable PDF';

  @override
  String get ocrExtractText => 'Extract text';

  @override
  String get ocrModeText => 'Extract text';

  @override
  String get ocrModeSearchable => 'Searchable PDF';

  @override
  String get ocrTextInfo => 'Recognizes text on each page and saves it as a .txt file you can copy, share or search.';

  @override
  String get ocrSearchableInfo => 'Keeps every page exactly as it looks and adds an invisible text layer, so the PDF becomes searchable and selectable. Paperly checks the result before saving.';

  @override
  String get ocrOnDevice => 'Runs on this device — nothing is uploaded. English, French, Spanish, German and Italian are read by Google ML Kit\'s Latin-script recognizer; Arabic by Tesseract.';

  @override
  String get ocrVerified => 'Search & selection verified';

  @override
  String ocrSummary(int recognized, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(recognized, locale: localeName, other: '$recognized pages recognized', one: '1 page recognized');
    return '$_temp0 • $skipped already had text';
  }

  @override
  String get ocrResult => 'Recognized text';

  @override
  String get receiptExportCsv => 'Export CSV';

  @override
  String get receiptReading => 'Reading the receipt…';

  @override
  String get receiptReview => 'Check the extracted fields and correct anything that\'s off. They\'re suggestions, not verified data.';

  @override
  String get receiptNothingFound => 'Paperly couldn\'t find receipt fields. You can type them in and export anyway.';

  @override
  String get receiptVendor => 'Vendor';

  @override
  String get receiptDate => 'Date';

  @override
  String get receiptTotal => 'Total';

  @override
  String get receiptTax => 'Tax';

  @override
  String get receiptCurrency => 'Currency';

  @override
  String get receiptInvoiceNo => 'Invoice number';

  @override
  String get annHighlight => 'Highlight';

  @override
  String get annUnderline => 'Underline';

  @override
  String get annStrike => 'Strikethrough';

  @override
  String get annPen => 'Pen';

  @override
  String get annMarker => 'Marker';

  @override
  String get annNote => 'Note';

  @override
  String get annTextBox => 'Text box';

  @override
  String get annRect => 'Rectangle';

  @override
  String get annCircle => 'Ellipse';

  @override
  String get annLine => 'Line';

  @override
  String get annArrow => 'Arrow';

  @override
  String get annStamp => 'Stamp';

  @override
  String get annWidth => 'Width';

  @override
  String get annHintMarkup => 'Drag across text to mark it. On scanned pages the dragged area is marked.';

  @override
  String get annHintDraw => 'Draw with your finger.';

  @override
  String get annHintTap => 'Tap the page where it should go.';

  @override
  String get annHintWhiteout => 'Drag to cover an area with white.';

  @override
  String get annHintShape => 'Drag on the page to draw.';

  @override
  String get editTabEditText => 'Edit text';

  @override
  String get editTabAddText => 'Add text';

  @override
  String get editTabImage => 'Image';

  @override
  String get editTabErase => 'Erase';

  @override
  String get editTabShape => 'Shape';

  @override
  String get editTabSelect => 'Move';

  @override
  String get editAddTextTitle => 'Add text';

  @override
  String get editTextHint => 'Type your text';

  @override
  String get editNoteTitle => 'Sticky note';

  @override
  String get editNoteHint => 'Write a comment';

  @override
  String get editExistingTitle => 'Edit text';

  @override
  String get editExistingBody => 'Changes replace this text in the PDF. Characters the original font doesn\'t include are drawn in Inter.';

  @override
  String get editDeleteText => 'Delete this text';

  @override
  String get editExistingHint => 'Tap outlined text to change it, or drag it to move.';

  @override
  String get editLoadingText => 'Finding editable text…';

  @override
  String get editNoTextObjects => 'No editable text on this page (it may be a scan). Use Add text instead.';

  @override
  String get editWhiteoutWarning => 'Whiteout only covers content visually. To remove it for good, use Redact.';

  @override
  String get editSave => 'Save as new PDF';

  @override
  String get editSelectionHint => 'Drag to move. Handles resize and rotate.';

  @override
  String get editTypography => 'Typography';

  @override
  String get editEditText => 'Edit';

  @override
  String get editBold => 'Bold';

  @override
  String get editItalic => 'Italic';

  @override
  String get editSmaller => 'Smaller';

  @override
  String get editLarger => 'Larger';

  @override
  String get editPrevPage => 'Previous page';

  @override
  String get editNextPage => 'Next page';

  @override
  String get formsSave => 'Save filled PDF';

  @override
  String get formsFlatten => 'Flatten after filling';

  @override
  String get formsFlattenBody => 'Fields become part of the page and can no longer be edited.';

  @override
  String get formsNoneTitle => 'No fillable fields';

  @override
  String get formsNoneBody => 'This PDF has no form fields. You can still type onto it with Add text.';

  @override
  String get formsOther => 'Other fields';

  @override
  String get formsReadOnly => 'Read-only field';

  @override
  String formsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fillable fields', one: '1 fillable field');
    return '$_temp0';
  }

  @override
  String commonPageN(int n) {
    return 'Page $n';
  }

  @override
  String get redactInfo => 'Marked areas are removed for good. Pages with marks are rebuilt as images, so their text is no longer selectable.';

  @override
  String get redactSearchHint => 'Find text to redact (name, number…)';

  @override
  String get redactMarkAll => 'Mark all matches';

  @override
  String get redactClearAll => 'Clear all marks';

  @override
  String get redactHint => 'Drag on the page to add a box. Tap a box to move, resize or delete it.';

  @override
  String get redactProcessing => 'Redacting pages…';

  @override
  String get redactVerifying => 'Verifying redaction…';

  @override
  String redactApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Apply $count redactions', one: 'Apply 1 redaction', zero: 'Apply redactions');
    return '$_temp0';
  }

  @override
  String redactMatches(int count, String term) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count matches for “$term” marked', one: '1 match for “$term” marked');
    return '$_temp0';
  }

  @override
  String redactNoMatches(String term) {
    return 'No selectable text matches “$term”. Scanned pages need OCR first, or mark the area by hand.';
  }

  @override
  String get signApply => 'Apply & save';

  @override
  String get signType => 'Type';

  @override
  String get signClear => 'Clear';

  @override
  String get signUse => 'Place on page';

  @override
  String get signTypeHint => 'Type your name';

  @override
  String get signPadLabel => 'Signature pad. Draw your signature with one finger.';

  @override
  String get signInkColor => 'Ink colour';

  @override
  String get signKindSignature => 'Signature';

  @override
  String get signKindInitials => 'Initials';

  @override
  String get signFieldDate => 'Date';

  @override
  String get signFieldText => 'Text';

  @override
  String get signFieldCheck => 'Checkmark';

  @override
  String get signDeleteSaved => 'Delete saved signature?';

  @override
  String get signDeleteSavedBody => 'It is removed from this device. Documents already signed are not changed.';

  @override
  String get signAddNew => 'Add new';

  @override
  String get signAddNewBody => 'Draw, type or photo';

  @override
  String get signNotDigital => 'Image signature — not a certificate-based digital signature.';

  @override
  String get editDiscardTitle => 'Discard your changes?';

  @override
  String get editDiscardBody => 'Your edits haven\'t been saved. The original PDF is never changed.';

  @override
  String get readPlay => 'Play';

  @override
  String get readPause => 'Pause';

  @override
  String get readPrevSentence => 'Previous sentence';

  @override
  String get readNextSentence => 'Next sentence';

  @override
  String get readNoText => 'This page has no text layer (it may be a scan). Run OCR to make it readable.';

  @override
  String readNoVoice(String lang) {
    return 'No voice for “$lang” is installed. Add one in Android settings → Text-to-speech.';
  }

  @override
  String readSentenceOf(int n, int total) {
    return 'Sentence $n of $total';
  }

  @override
  String get compareOriginal => 'Original';

  @override
  String get compareRevised => 'Revised';

  @override
  String get compareChoose => 'Choose a PDF';

  @override
  String get compareRun => 'Compare';

  @override
  String get comparePagesChanged => 'Pages changed';

  @override
  String get compareWordsAdded => 'Words added';

  @override
  String get compareWordsRemoved => 'Words removed';

  @override
  String get compareIdentical => 'No text differences';

  @override
  String get compareIdenticalBody => 'The text on every page matches. Images and layout are not compared.';

  @override
  String get compareNoTextTitle => 'Nothing to compare';

  @override
  String get compareNoTextBody => 'At least one PDF has no text layer (it may be a scan). Run OCR on it first.';

  @override
  String get compareOnlyOriginal => 'Only in original';

  @override
  String get compareOnlyRevised => 'Only in revised';

  @override
  String compareChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count changes', one: '1 change');
    return '$_temp0';
  }

  @override
  String get compareSemantics => 'Differences: added text is highlighted green, removed text is struck through in red.';

  @override
  String tablesScanning(int n, int total) {
    return 'Looking for tables… page $n of $total';
  }

  @override
  String tablesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Export $count tables as CSV', one: 'Export 1 table as CSV', zero: 'Export CSV');
    return '$_temp0';
  }

  @override
  String tablesTableLabel(int page, int rows, int cols) {
    return 'Page $page · $rows rows × $cols columns';
  }

  @override
  String tablesMoreRows(int count) {
    return '+$count more rows in the CSV';
  }

  @override
  String get tablesHint => 'Tables are detected from text alignment. Check the preview; tap a table to include or exclude it.';

  @override
  String get tablesNoneTitle => 'No tables found';

  @override
  String get tablesNoneBody => 'No aligned rows and columns were detected in this PDF\'s text.';

  @override
  String get tablesNoTextTitle => 'No text to analyse';

  @override
  String get tablesNoTextBody => 'This PDF has no text layer (it may be a scan). Run OCR first, then try again.';

  @override
  String get aiTitle => 'Ask your PDF';

  @override
  String get aiSubtitle => 'Search, cite and summarise';

  @override
  String get aiName => 'Paperly Intelligence';

  @override
  String get aiIndexed => 'Text indexed';

  @override
  String get aiNoTextLayer => 'No text layer';

  @override
  String aiIndexing(int n, int total) {
    return 'Reading pages… $n of $total';
  }

  @override
  String get aiModeLocal => 'Private on-device search';

  @override
  String get aiModeLocalBody => 'Nothing leaves your phone. Answers are passages quoted from the document with their page numbers — not AI-generated text.';

  @override
  String get aiModeLocalBodyCanEnable => 'Nothing leaves your phone. Answers are quoted passages with page numbers. Turn on Paperly AI for written answers.';

  @override
  String get aiModeCloud => 'Paperly AI is on';

  @override
  String get aiModeCloudBody =>
      'Only the passages relevant to your question are sent to Paperly\'s server to write a cited answer. They are not stored or used for training. Turn off anytime in Settings.';

  @override
  String get aiEnableCloud => 'Turn on Paperly AI';

  @override
  String get aiConsentTitle => 'Send passages to Paperly AI?';

  @override
  String get aiConsentBody =>
      'To write answers, Paperly sends the parts of your document that match your question (not the whole file) to Paperly\'s server, which uses an AI model to reply. Nothing is kept after the answer is returned, and nothing is used for training or ads. You can turn this off in Settings.';

  @override
  String get aiConsentAllow => 'Allow';

  @override
  String get aiConsentNotNow => 'Not now';

  @override
  String get aiInsights => 'Document insights';

  @override
  String get aiSummarize => 'Summarize';

  @override
  String get aiKeyRisks => 'Key risks';

  @override
  String get aiStudyCards => 'Study cards';

  @override
  String get aiTranslate => 'Translate';

  @override
  String get aiKeySentences => 'Key sentences';

  @override
  String get aiFindDates => 'Find dates';

  @override
  String get aiFindAmounts => 'Find amounts';

  @override
  String get aiFindNone => 'Nothing found.';

  @override
  String get aiPromptSummary => 'Summarize this document in a few short paragraphs.';

  @override
  String get aiPromptRisks => 'What are the key risks, obligations and deadlines in this document?';

  @override
  String get aiPromptStudy => 'Create study flashcards (question and answer) from this document.';

  @override
  String get aiPromptTranslate => 'Translate the key content of this document.';

  @override
  String get aiInputHint => 'Ask anything about this document';

  @override
  String get aiInputHintLocal => 'Search this document (e.g. late payment)';

  @override
  String get aiSend => 'Send';

  @override
  String get aiTagLocal => 'On-device';

  @override
  String get aiTagCloud => 'Paperly AI';

  @override
  String get aiPassagesIntro => 'Best matching passages:';

  @override
  String get aiNoMatches => 'No passage matches those words. Try other terms.';

  @override
  String get aiNoTextTitle => 'No text to search';

  @override
  String get aiNoTextBody => 'No text could be read from this PDF, even with OCR. Try OCR with another language.';

  @override
  String get aiGeneratedNote => 'Generated by AI from the cited pages. Check important details in the document.';

  @override
  String get aiListen => 'Listen';

  @override
  String aiOpenPage(String label) {
    return 'Open $label';
  }

  @override
  String get webConvert => 'Save page as PDF';

  @override
  String get webDownloading => 'Downloading and rendering the page…';

  @override
  String get webInvalidUrl => 'Enter a web address, like example.com/page';

  @override
  String get webPrivacy => 'Your phone downloads the page directly. Paperly\'s servers are not involved.';

  @override
  String get webLimits => 'Pages that need a login or build their content with scripts may not render completely. Check the result before sharing.';

  @override
  String get convertRun => 'Convert';

  @override
  String get convertUploading => 'Uploading and converting…';

  @override
  String get convertChooseOffice => 'Choose a Word, Excel or PowerPoint file';

  @override
  String get convertConsentTitle => 'Upload this file for conversion?';

  @override
  String get convertConsentBody =>
      'Office conversion runs on Paperly\'s server. The file is sent over an encrypted connection, converted, returned to you and deleted from the server right away. It is never used for anything else.';

  @override
  String get convertPrivacy => 'Conversion happens on Paperly\'s server after you agree to upload. Everything else in Paperly stays on your phone.';

  @override
  String get toolCropPages => 'Crop Pages';

  @override
  String get toolCropPagesSub => 'Trim margins on one or all pages';

  @override
  String get cropApply => 'Crop & save copy';

  @override
  String get cropAllPages => 'All pages';

  @override
  String get cropThisPage => 'This page';

  @override
  String get cropInfo => 'Drag the frame or its corners. Cropping hides what\'s outside the frame; that content stays in the file.';

  @override
  String get cropReset => 'Full page';

  @override
  String get settingsAiFeatures => 'AI features';

  @override
  String get settingsCloudAi => 'Cloud AI';

  @override
  String get settingsNotConfigured => 'Not configured';

  @override
  String get settingsConfigured => 'Connected';

  @override
  String get settingsLocalSearch => 'Local document search';

  @override
  String get settingsAvailable => 'Available';

  @override
  String get settingsAiExplain => 'Local search finds passages, dates, amounts and tasks in your documents on this device. Cloud AI adds written summaries, answers, translation and study tools.';

  @override
  String get settingsCloudAiInfo =>
      'Cloud AI sends only the parts of a document needed for your request to the Paperly server, and only after you agree. This build has no Paperly server configured, so cloud features show as unavailable. Everything on this device keeps working.';

  @override
  String get topUpgrade => 'UPGRADE';

  @override
  String get topUpgradeSemantics => 'Upgrade to Paperly Premium';

  @override
  String get shapeRoundRect => 'Rounded';

  @override
  String get shapeTriangle => 'Triangle';

  @override
  String get shapeCheck => 'Check';

  @override
  String get shapeCross => 'Cross';

  @override
  String get editStroke => 'Stroke';

  @override
  String get editFill => 'Fill';

  @override
  String get editNoFill => 'No fill';

  @override
  String get editBringForward => 'Bring forward';

  @override
  String get editSendBackward => 'Send backward';

  @override
  String get filterAuto => 'Auto';

  @override
  String get filterDocument => 'Document';

  @override
  String get scanCapturing => 'Capturing…';

  @override
  String get scanNextSteps => 'Optional next steps';

  @override
  String get scanContactTitle => 'Contact details';

  @override
  String get scanCopyContact => 'Copy contact';

  @override
  String get scanContactCopied => 'Contact copied. Paste it into your contacts app.';

  @override
  String get scanNoContactFields => 'No contact details were recognised on this card.';

  @override
  String get errCloudNotConfigured => 'This needs Cloud AI, which isn\'t configured in this version of Paperly yet.';

  @override
  String get toolTasks => 'Tasks & Deadlines';

  @override
  String get toolTasksSub => 'List tasks, deadlines and who is responsible';

  @override
  String aiDocType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'invoice': 'Invoice',
      'receipt': 'Receipt',
      'contract': 'Contract',
      'cv': 'CV / Résumé',
      'letter': 'Letter',
      'report': 'Report',
      'bankStatement': 'Bank statement',
      'specification': 'Specification',
      'meetingNotes': 'Meeting notes',
      'academic': 'Academic paper',
      'legal': 'Legal document',
      'other': 'Document',
    });
    return '$_temp0';
  }

  @override
  String aiField(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Title',
      'docDate': 'Date',
      'author': 'Author',
      'pages': 'Pages',
      'invoiceNumber': 'Invoice no.',
      'issueDate': 'Issue date',
      'dueDate': 'Due date',
      'seller': 'Seller',
      'buyer': 'Billed to',
      'subtotal': 'Subtotal',
      'tax': 'Tax',
      'total': 'Total',
      'currency': 'Currency',
      'paymentTerms': 'Payment terms',
      'merchant': 'Merchant',
      'paymentMethod': 'Payment method',
      'parties': 'Parties',
      'effectiveDate': 'Effective date',
      'term': 'Term',
      'termination': 'Termination',
      'governingLaw': 'Governing law',
      'payment': 'Payment',
      'name': 'Name',
      'email': 'Email',
      'phone': 'Phone',
      'role': 'Role',
      'skills': 'Skills',
      'education': 'Education',
      'experience': 'Experience',
      'sender': 'Sender',
      'recipient': 'Recipient',
      'subject': 'Subject',
      'accountHolder': 'Account holder',
      'accountNumber': 'Account',
      'period': 'Period',
      'openingBalance': 'Opening balance',
      'closingBalance': 'Closing balance',
      'attendees': 'Attendees',
      'decisions': 'Decisions',
      'abstract': 'Abstract',
      'keywords': 'Keywords',
      'court': 'Court',
      'caseNumber': 'Case no.',
      'other': 'Field',
    });
    return '$_temp0';
  }

  @override
  String get aiNotSpecified => 'Not specified';

  @override
  String get aiOverview => 'Overview';

  @override
  String get aiKeyFacts => 'Key facts';

  @override
  String get aiKeyPoints => 'Key points';

  @override
  String get aiFactFound => 'Found in the document';

  @override
  String get aiTasksNone => 'No explicit tasks or deadlines were found in this document.';

  @override
  String aiTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tasks found', one: '1 task found');
    return '$_temp0';
  }

  @override
  String get aiTaskResponsible => 'Responsible';

  @override
  String get aiTaskDeadline => 'Deadline';

  @override
  String get aiTaskAmount => 'Amount';

  @override
  String get aiTaskSource => 'Source';

  @override
  String get aiSummaryLocalNote => 'Read on your device: facts and sentences found in the document, with their pages. Turn on Paperly AI for a written summary.';

  @override
  String get aiSummaryLocalNoCloud => 'Read on your device: facts and sentences found in the document, with their pages. A written summary needs Cloud AI, which isn\'t configured yet.';

  @override
  String get aiInputHintMulti => 'Ask across these documents';

  @override
  String get settingsDevKey => 'Developer key (insecure)';

  @override
  String get cloudConfigure => 'Configure';

  @override
  String get cloudLearnMore => 'Learn more';

  @override
  String get translateNotConfigured => 'Cloud translation isn\'t configured yet.';

  @override
  String get translateScopeText => 'Text';

  @override
  String get translateScopePage => 'Page';

  @override
  String get translateScopeDocument => 'Whole document';

  @override
  String get translateTo => 'Translate to';

  @override
  String get translateAction => 'Translate';

  @override
  String get translateHintText => 'Paste or type the text to translate';

  @override
  String get translateWorking => 'Translating…';

  @override
  String get translateSaveAsPdf => 'Save as PDF';

  @override
  String get studyNotConfigured => 'Study tools need Cloud AI, which isn\'t configured yet.';

  @override
  String get studyNotes => 'Study notes';

  @override
  String get studyFlashcards => 'Flashcards';

  @override
  String get studyQuiz => 'Quiz';

  @override
  String get studyQa => 'Practice questions';

  @override
  String get studyGlossary => 'Glossary';

  @override
  String get studyExplain => 'Explain simply';

  @override
  String get studyScopePage => 'This page';

  @override
  String get studyScopeRange => 'Page range';

  @override
  String studyPagesRange(int from, int to) {
    return 'Pages $from–$to';
  }

  @override
  String get studyGenerate => 'Generate';

  @override
  String get studyFlip => 'Tap to see the answer';

  @override
  String get studyFlipBack => 'Tap to see the question';

  @override
  String get studyCorrect => 'Correct';

  @override
  String studyIncorrect(String answer) {
    return 'Not quite. The answer is: $answer';
  }

  @override
  String studyScore(int score, int total) {
    return '$score of $total correct';
  }

  @override
  String get convertOnDevice => 'On device';

  @override
  String get convertCloudHigh => 'Paperly Cloud · high fidelity';

  @override
  String get convertNeedsCloud => 'This conversion requires Paperly Cloud.';

  @override
  String get convertFidelityBasic => 'Converted on your phone: text, headings, lists, tables and pictures are kept. Exact fonts and positions may differ (basic layout).';

  @override
  String get convertFidelityTables => 'Converted on your phone: the tables in the PDF become sheets, with amounts as numbers. Text outside tables isn\'t included.';

  @override
  String get convertFidelityHigh => 'High fidelity with Paperly Cloud (Adobe PDF Services): the file is uploaded, converted and then deleted.';

  @override
  String get convertUnsupported => 'This file type can\'t be converted.';

  @override
  String get convertConverting => 'Converting…';

  @override
  String get scanDetectingPage => 'Detecting page…';

  @override
  String get scanProcessing => 'Flattening and enhancing…';

  @override
  String get scanProcessFailed => 'We couldn\'t process this page. Adjust the corners and try again.';

  @override
  String get scanHoldCompare => 'Hold to see the original photo';

  @override
  String get proTitle => 'Paperly Pro';

  @override
  String get proSubtitle => 'Unlock the complete document workspace.';

  @override
  String get proBenefitNoAds => 'No ads';

  @override
  String get proBenefitOperations => 'Unlimited PDF operations';

  @override
  String get proBenefitSigning => 'Unlimited signing';

  @override
  String get proBenefitOcr => 'OCR & searchable PDFs';

  @override
  String get proBenefitAi => 'All AI features';

  @override
  String get proBenefitTools => 'Conversion & editing tools';

  @override
  String get proPlanLifetime => 'Lifetime';

  @override
  String get proBestValue => 'BEST VALUE';

  @override
  String get proLaunchOffer => 'LAUNCH OFFER';

  @override
  String proOneTime(String price) {
    return '$price one-time';
  }

  @override
  String proPerMonthEquivalent(String price) {
    return '≈ $price / month';
  }

  @override
  String get proGet => 'Get Paperly Pro';

  @override
  String get proStoreSoon => 'Purchases open as soon as Paperly is on Google Play. Everything else works for free.';

  @override
  String get proUsdNote => 'Prices in US dollars; Google Play shows the price in your currency before you pay.';

  @override
  String get proRenewal => 'Monthly and yearly plans renew automatically until you cancel in Google Play. Lifetime is a single payment.';

  @override
  String get proCompareTitle => 'Free vs Pro';

  @override
  String get proColFree => 'Free';

  @override
  String get proColPro => 'Pro';

  @override
  String get proRowBasics => 'Open, read, search, organize';

  @override
  String get proRowAds => 'Ads';

  @override
  String get proRowOperations => 'PDF operations';

  @override
  String get proRowRewarded => 'Rewarded ads to unlock more';

  @override
  String get proRowSigning => 'Signing';

  @override
  String get proRowOcr => 'OCR & searchable PDF';

  @override
  String get proRowAi => 'AI features';

  @override
  String get proRowTools => 'Conversion & editing';

  @override
  String get proRowScanner => 'Scanner & advanced tools';

  @override
  String get proCellIncluded => 'Included';

  @override
  String get proCellShown => 'Shown';

  @override
  String get proCellNone => 'None';

  @override
  String get proCellLimited => 'Limited';

  @override
  String get proCellUnlimited => 'Unlimited';

  @override
  String get proCellRequired => 'Required';

  @override
  String get proCellNever => 'Never';

  @override
  String proCellPerDay(int count) {
    return '$count a day';
  }

  @override
  String get proActive => 'You\'re Pro';

  @override
  String get proManage => 'Manage subscription';

  @override
  String get aiQuotaTitle => 'Today\'s free AI actions are used';

  @override
  String aiQuotaBody(int count) {
    return 'The free plan includes $count AI actions a day (summaries, answers, translation, study). Paperly Pro removes the limit, or try again tomorrow.';
  }

  @override
  String get aiQuotaSeePro => 'See Paperly Pro';

  @override
  String get toolInsertPages => 'Insert pages';

  @override
  String get toolInsertPagesSub => 'Add blank pages, another PDF or a scan';

  @override
  String get toolRemoveBlank => 'Remove blank pages';

  @override
  String get toolRemoveBlankSub => 'Find and delete empty pages';

  @override
  String get toolGrayscale => 'Grayscale / B&W';

  @override
  String get toolGrayscaleSub => 'Make a gray or black-and-white copy';

  @override
  String get toolResizePages => 'Resize pages';

  @override
  String get toolResizePagesSub => 'Fit pages to A4, Letter and more';

  @override
  String get toolExtractImages => 'Extract images';

  @override
  String get toolExtractImagesSub => 'Save the pictures inside a PDF';

  @override
  String get toolToc => 'Table of contents';

  @override
  String get toolTocSub => 'Add, rename or reorder bookmarks and chapters';

  @override
  String get toolLetterhead => 'Letterhead / Background';

  @override
  String get toolLetterheadSub => 'Add a branded letterhead, image or background to PDF pages';

  @override
  String get toolPdfA => 'PDF/A archive';

  @override
  String get toolPdfASub => 'Save an archive-safe PDF/A copy';

  @override
  String get toolFindReplace => 'Find & replace';

  @override
  String get toolFindReplaceSub => 'Find words and replace them throughout the PDF';

  @override
  String get toolCreateForm => 'Create fillable form';

  @override
  String get toolCreateFormSub => 'Add text fields, checkboxes and signatures';

  @override
  String get toolAddLinks => 'Add Link';

  @override
  String get toolAddLinksSub => 'Link text or areas to websites, emails or pages';

  @override
  String get toolDuplexScan => 'Double-sided scan';

  @override
  String get toolDuplexScanSub => 'Scan the fronts, then the backs, in order';

  @override
  String get scanModeDuplex => 'Double-sided';

  @override
  String get duplexHint => 'Scan all the fronts first';

  @override
  String get duplexScanBacks => 'Fronts done? Tap here, then turn the stack over';

  @override
  String duplexBacks(int done, int total) {
    return 'Backs $done of $total';
  }

  @override
  String get bookTwoPages => 'Two pages per photo';

  @override
  String get scanRemoveBlank => 'Remove blank pages';

  @override
  String get scanRemoveBlankBody => 'Skip empty sides, like the back of a one-sided sheet';

  @override
  String get scanAllBlank => 'Every page looks blank. Turn off \"Remove blank pages\" to keep them.';

  @override
  String get commonAdd => 'Add';

  @override
  String get insertAction => 'Insert pages';

  @override
  String get insertScanAction => 'Open the scanner';

  @override
  String get insertPosition => 'Position';

  @override
  String get insertAtStart => 'At the beginning';

  @override
  String insertAfterPage(int page) {
    return 'After page $page';
  }

  @override
  String get insertWhat => 'What to insert';

  @override
  String get insertBlank => 'Blank';

  @override
  String get insertFromPdf => 'PDF';

  @override
  String get insertScan => 'Scan';

  @override
  String insertBlankCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count blank pages', one: '1 blank page');
    return '$_temp0';
  }

  @override
  String get insertChoosePdf => 'Choose a PDF';

  @override
  String get insertWhichPages => 'Pages to insert (empty = all)';

  @override
  String get insertScanInfo => 'Scan the new pages with the camera. On export they go into this PDF at the chosen position, as a new copy; the original stays unchanged.';

  @override
  String blankAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Remove $count pages', one: 'Remove 1 page', zero: 'Remove pages');
    return '$_temp0';
  }

  @override
  String get blankScanning => 'Looking for blank pages…';

  @override
  String get blankNone => 'No blank pages found';

  @override
  String blankFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count blank pages found. Tap a page to keep it.', one: '1 blank page found. Tap it to keep it.');
    return '$_temp0';
  }

  @override
  String get recolorAction => 'Convert';

  @override
  String get recolorGray => 'Grayscale';

  @override
  String get recolorBw => 'Black & white';

  @override
  String get recolorInfo => 'Pages are redrawn at 200 dpi in gray or pure black and white, ideal for printing. Text stays searchable.';

  @override
  String get resizeAction => 'Resize';

  @override
  String get resizeSize => 'Page size';

  @override
  String get resizeMargin => 'Margin';

  @override
  String get marginNone => 'None';

  @override
  String get marginSmall => 'Small (1 cm)';

  @override
  String get marginLarge => 'Large (2 cm)';

  @override
  String get resizeInfo => 'The content of each page is scaled to fit the new size and centred, without distortion.';

  @override
  String get extractImagesAction => 'Extract images';

  @override
  String get extractImagesInfo => 'Saves every picture embedded in the PDF as its own image file, at its original quality. Duplicates are skipped.';

  @override
  String get extractImagesNone => 'This PDF has no embedded images.';

  @override
  String get tocAction => 'Save contents';

  @override
  String get tocEmpty => 'This PDF has no table of contents yet. Add entries below.';

  @override
  String get tocTitle => 'Title';

  @override
  String get tocPage => 'Page';

  @override
  String get tocOutdent => 'Outdent';

  @override
  String get tocIndent => 'Indent';

  @override
  String get tocMoveUp => 'Move up';

  @override
  String get tocMoveDown => 'Move down';

  @override
  String get tocAdd => 'Add entry';

  @override
  String tocNewEntry(int number) {
    return 'Chapter $number';
  }

  @override
  String get letterheadAction => 'Apply letterhead';

  @override
  String get letterheadChoosePdf => 'Letterhead PDF';

  @override
  String get letterheadChooseImage => '…or an image';

  @override
  String get letterheadFirstOnly => 'First page only';

  @override
  String get letterheadInfo => 'Your letterhead goes behind the content of each page, like pre-printed paper.';

  @override
  String get pdfaAction => 'Create PDF/A';

  @override
  String get pdfaInfo => 'Makes a PDF/A-2b archive copy: each page is stored as an image with invisible, searchable text. Links, forms and layers are not kept.';

  @override
  String get replaceAction => 'Replace all';

  @override
  String replaceDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Replaced $count matches', one: 'Replaced 1 match', zero: 'Nothing was replaced');
    return '$_temp0';
  }

  @override
  String get findLabel => 'Find';

  @override
  String get replaceLabel => 'Replace with';

  @override
  String get matchCase => 'Match case';

  @override
  String get findCountAction => 'Count matches';

  @override
  String get findNone => 'No matches found';

  @override
  String findCount(int count, int pages) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count matches', one: '1 match');
    String _temp1 = intl.Intl.pluralLogic(pages, locale: localeName, other: '$pages pages', one: '1 page');
    return '$_temp0 on $_temp1';
  }

  @override
  String findSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches are split across pieces of text and can\'t be replaced.',
      one: '1 match is split across pieces of text and can\'t be replaced.',
    );
    return '$_temp0';
  }

  @override
  String formAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Create form ($count fields)', one: 'Create form (1 field)', zero: 'Create form');
    return '$_temp0';
  }

  @override
  String formFieldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fields', one: '1 field');
    return '$_temp0';
  }

  @override
  String get formFieldText => 'Text';

  @override
  String get formFieldMultiline => 'Paragraph';

  @override
  String get formFieldCheckbox => 'Checkbox';

  @override
  String get formFieldSignature => 'Signature';

  @override
  String get formDrawHint => 'Drag on the page to draw a field. Tap a field to move, resize or delete it.';

  @override
  String get linkTargetTitle => 'Link to';

  @override
  String get linkWebsite => 'Website';

  @override
  String get linkEmail => 'Email';

  @override
  String get linkPhone => 'Phone';

  @override
  String get linkPage => 'Page';

  @override
  String linkToPage(int page) {
    return 'Page $page';
  }

  @override
  String linksAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Add $count links', one: 'Add 1 link', zero: 'Add links');
    return '$_temp0';
  }

  @override
  String get linkDrawHint => 'Long-press or double-tap text to select it, or drag over any area. Tap a link to move, resize, edit or delete it.';

  @override
  String get toolTypicalUse => 'Typical use';

  @override
  String get toolOpen => 'Open tool';

  @override
  String toolInfoFor(String tool) {
    return 'About $tool';
  }

  @override
  String toolAbout(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Opens any PDF with smooth zoom, search, bookmarks and page thumbnails, and remembers where you stopped.',
      'read_aloud': 'Reads the document aloud with your phone’s voices, highlighting each sentence. Choose the voice, speed and starting page.',
      'reading_mode': 'Shows pages full screen without toolbars, with a night option that is easier on the eyes.',
      'scan': 'Captures paper documents with the camera: Paperly finds the page edges, straightens the page, cleans the background and saves a PDF.',
      'duplex_scan': 'Scan all the front sides of a stack, turn it over and scan the backs. Paperly puts every page in order and can drop blank backs.',
      'high_speed_scan': 'Captures a page automatically each time a new one is held steady under the camera, so you can scan a stack without tapping.',
      'id_scan': 'Scans the front and back of an ID card and places both at real size on one page.',
      'receipt_scan': 'Scans long, narrow receipts and reads the store, date, total and tax for expense reports.',
      'book_scan': 'Scans open books, flattens curved pages and can split a two-page spread into separate pages.',
      'image_to_pdf': 'Turns photos and pictures (JPG, PNG, WEBP) into one PDF with the order, page size and margins you choose.',
      'text_to_pdf': 'Creates a clean PDF from text you type or paste.',
      'web_to_pdf': 'Saves a public web page as a PDF using your phone’s own browser engine.',
      'edit_text': 'Change existing text, add new text and place images directly on the pages. Fonts are matched as closely as possible.',
      'annotate': 'Highlight, underline, draw and add notes, shapes and stamps. Annotations stay editable in other PDF readers.',
      'add_image': 'Places a picture, logo or photo on any page; move, resize and rotate it.',
      'whiteout': 'Covers content with white boxes to hide it visually. The text underneath can still be found; use Redact to remove it for real.',
      'find_replace': 'Finds a word or phrase in the PDF and replaces every match, keeping the look of the surrounding text.',
      'add_links':
          'Turns selected text or any area of a page into a link to a website, an email address, a phone number or another page. Links can be moved, resized, edited or removed before saving.',
      'sign': 'Draw, type or import your signature, then place it on the page and adjust its size, position and angle. It is an image signature, not a certificate-based digital signature.',
      'fill_forms': 'Fills in the text fields, checkboxes and choice lists of interactive PDF forms and saves the completed form.',
      'create_form': 'Draws fillable text fields, checkboxes and signature fields onto any PDF so others can fill it in.',
      'merge': 'Combines several PDFs into one file in the order you choose.',
      'split': 'Splits a PDF into separate files by page ranges, every page or a fixed number of pages.',
      'organize': 'Reorder, rotate, duplicate and delete pages using thumbnails.',
      'extract_pages': 'Copies the pages you select into a new PDF and leaves the original unchanged.',
      'crop_pages': 'Trims the margins of one page or all pages.',
      'insert_pages': 'Adds blank pages, pages from another PDF or freshly scanned pages at any position.',
      'remove_blank': 'Finds empty or nearly empty pages and lets you review them before they are deleted.',
      'resize_pages': 'Scales every page to A4, Letter, Legal, A5 or A3 with the margin you choose.',
      'toc': 'Creates and edits the bookmarks (table of contents) that PDF readers show in their side panel.',
      'compress': 'Makes the PDF smaller by optimising images and structure, and shows the real size before and after.',
      'flatten': 'Merges annotations and form fields into the page so they can no longer be changed.',
      'repair': 'Rebuilds the internal structure of a PDF that won’t open or displays incorrectly.',
      'grayscale': 'Creates a gray or pure black-and-white copy of the PDF and keeps the text selectable.',
      'pdf_to_jpg': 'Saves each page as a JPG image at the resolution you choose.',
      'pdf_to_png': 'Saves each page as a lossless PNG image.',
      'pdf_to_text': 'Exports all the text of the PDF as a plain TXT file.',
      'extract_images': 'Saves the pictures embedded in a PDF as separate image files, skipping duplicates.',
      'pdfa': 'Makes a PDF/A copy for long-term archiving, with its appearance fixed so it looks the same in years to come.',
      'office_to_pdf': 'Converts Word, Excel and PowerPoint files (DOCX, XLSX, PPTX) to PDF on your phone.',
      'pdf_to_office': 'Converts a PDF into an editable Word document, Excel spreadsheet or PowerPoint presentation. You see what will be kept before converting.',
      'protect': 'Encrypts the PDF with a password (AES-256) and can block printing or copying.',
      'unlock': 'Removes the password from a PDF you are allowed to open, using the correct password.',
      'redact': 'Mark areas or search for words, adjust the black boxes, then permanently remove the content underneath so it can’t be recovered.',
      'metadata': 'Shows and removes hidden document properties such as author, title, creator app and dates.',
      'watermark': 'Adds CONFIDENTIAL, DRAFT, COPY or your own text across pages, with the colour, angle and opacity you choose.',
      'page_numbers': 'Adds page numbers in any corner or the centre, with the format, size and starting number you choose.',
      'header_footer': 'Builds headers and footers with left, centre and right zones for text, logos, dates, file names and page numbers, with a live preview.',
      'stamp': 'Places a framed stamp such as APPROVED, REJECTED, REVIEWED, DRAFT or your own text, optionally with today’s date.',
      'letterhead': 'Places your letterhead PDF or an image behind every page, or only behind the first page.',
      'ocr': 'Recognises the text in scanned pages and photos on your phone so you can copy and edit it.',
      'searchable_pdf': 'Adds an invisible text layer to scanned pages so the PDF can be searched and its text copied.',
      'ask_pdf': 'Ask questions in your own words and get answers based only on the document, with the pages they come from.',
      'summarize': 'Summarises the document and lists key points, dates and amounts, each linked to its page.',
      'tasks': 'Lists the tasks, obligations and deadlines in a document, with who is responsible and the page each comes from.',
      'compare': 'Compares two versions of a PDF and shows the added, removed and changed text.',
      'extract_tables': 'Detects tables on the pages and exports them to CSV for spreadsheets.',
      'receipt_extract': 'Reads the vendor, date, total and tax from receipts and exports them as CSV.',
      'translate': 'Translates the text of the document into another language and saves it as a new PDF.',
      'study': 'Creates study material from a PDF: notes, flashcards, quizzes, practice and exam questions, glossaries, outlines and more, each linked to its page.',
      'multi_ai': 'Ask one question across several documents and get an answer that names the document and page for each fact.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Open a contract from your email and search it for “termination”.',
      'read_aloud': 'Listen to a report on your commute.',
      'reading_mode': 'Read a long chapter in bed at night.',
      'scan': 'Scan a signed contract and send it back as a PDF.',
      'duplex_scan': 'Digitise a pile of double-sided letters in one go.',
      'high_speed_scan': 'Scan a 20-page handout in a minute.',
      'id_scan': 'Send a copy of your ID card to a landlord.',
      'receipt_scan': 'Keep the receipts from a business trip for reimbursement.',
      'book_scan': 'Scan a chapter of a library book.',
      'image_to_pdf': 'Combine photos of your homework into one PDF.',
      'text_to_pdf': 'Turn a quick note into a PDF you can share.',
      'web_to_pdf': 'Keep an online article to read offline.',
      'edit_text': 'Fix a typo in a PDF invoice.',
      'annotate': 'Mark up a draft with comments for a colleague.',
      'add_image': 'Add your company logo to a quotation.',
      'whiteout': 'Hide a handwritten note before printing.',
      'find_replace': 'Change “2025” to “2026” across a price list.',
      'add_links': 'Make the website address in a brochure clickable.',
      'sign': 'Sign a rental agreement and send it back.',
      'fill_forms': 'Complete a job application form on your phone.',
      'create_form': 'Make a registration form people can fill in on their phones.',
      'merge': 'Join a cover letter, CV and certificates into one file.',
      'split': 'Separate the chapters of a manual.',
      'organize': 'Put scanned pages back in the right order.',
      'extract_pages': 'Send only page 3 of a long report.',
      'crop_pages': 'Remove wide white margins before printing.',
      'insert_pages': 'Add a scanned, signed page into a contract.',
      'remove_blank': 'Clean up a scan that included blank back sides.',
      'resize_pages': 'Change a US Letter document to A4 before printing.',
      'toc': 'Add chapter bookmarks to a long thesis.',
      'compress': 'Shrink a scan to fit an email attachment limit.',
      'flatten': 'Lock a completed form before sending it.',
      'repair': 'Recover a PDF whose download was cut off.',
      'grayscale': 'Save ink when printing colour slides.',
      'pdf_to_jpg': 'Post one page of a flyer on social media.',
      'pdf_to_png': 'Get a sharp image of a diagram.',
      'pdf_to_text': 'Copy the text of a report into a notes app.',
      'extract_images': 'Get the product photos out of a catalogue.',
      'pdfa': 'Archive invoices for your accountant.',
      'office_to_pdf': 'Turn a Word CV into a PDF before applying for a job.',
      'pdf_to_office': 'Edit the text of a PDF letter in Word.',
      'protect': 'Protect a payslip before emailing it.',
      'unlock': 'Remove the password from a bank statement you open often.',
      'redact': 'Remove personal data before sharing a document.',
      'metadata': 'Remove your name from a file before publishing it.',
      'watermark': 'Mark a proposal as DRAFT.',
      'page_numbers': 'Number the pages of a printed booklet.',
      'header_footer': 'Put your logo at the top and “Page 2 of 14” at the bottom.',
      'stamp': 'Mark an invoice as APPROVED.',
      'letterhead': 'Put a plain letter on company letterhead.',
      'ocr': 'Copy a paragraph from a scanned book page.',
      'searchable_pdf': 'Make a scanned archive searchable.',
      'ask_pdf': 'Ask “What is the notice period?” about a contract.',
      'summarize': 'Get the gist of a 40-page report.',
      'tasks': 'See what you must do, and by when, in a lease.',
      'compare': 'Check what changed in a revised contract.',
      'extract_tables': 'Get a price table into Excel.',
      'receipt_extract': 'Prepare an expense report.',
      'translate': 'Read a German contract in English.',
      'study': 'Revise a course chapter with flashcards and a practice quiz.',
      'multi_ai': 'Compare the prices in three quotes.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String successSavedTo(String path) {
    return 'Saved to $path';
  }

  @override
  String saveFolderLost(String folder) {
    return 'Paperly can no longer write to $folder. Choose the folder again in Settings.';
  }

  @override
  String get saveFolderAskTitle => 'Where should Paperly save your files?';

  @override
  String saveFolderAskBody(String folder) {
    return 'Choose a folder once. Your PDFs, scans and conversions will be saved there, visible in your file manager. Tip: create a folder named $folder in Documents.';
  }

  @override
  String get saveFolderChoose => 'Choose folder';

  @override
  String get saveFolderNotNow => 'Not now';

  @override
  String get settingsSaveLocationDocumentsBody => 'Recommended. Visible in Files and other apps, sorted into PDF, Scans, Word, Excel and more.';

  @override
  String get settingsSaveLocationPick => 'Choose a folder…';

  @override
  String settingsSaveLocationChange(String folder) {
    return 'Change folder ($folder)';
  }

  @override
  String get settingsSaveLocationPickBody => 'Save into a folder you choose, on the phone or an SD card.';

  @override
  String get settingsSaveLocationAppOnly => 'Only inside Paperly';

  @override
  String get settingsSaveLocationAppOnlyBody => 'Files stay in the app’s private library. Use Share or Save to device to copy one out.';

  @override
  String settingsSaveLocationNow(String path) {
    return 'New files will be saved to $path';
  }

  @override
  String get commonEdit => 'Edit';

  @override
  String get linkHighlight => 'Highlight';

  @override
  String get linkAddLink => 'Add link';

  @override
  String linksSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Save $count changes', one: 'Save 1 change', zero: 'Save');
    return '$_temp0';
  }

  @override
  String get redactPreviewBanner => 'Preview: nothing is removed yet. Adjust the boxes, then tap Apply redactions to remove the content for good.';

  @override
  String get redactPreviewLabel => 'Preview';

  @override
  String get redactDone => 'Redactions applied';

  @override
  String get signAddSignature => 'Add signature';

  @override
  String get signPlacingHint => 'Drag to move · drag a corner to resize · top handle rotates';

  @override
  String get hfContent => 'Content';

  @override
  String get hfBlank => 'Blank';

  @override
  String get hfText => 'Text';

  @override
  String get hfPageNumber => 'Page number';

  @override
  String get hfPageOfTotalLabel => 'Page X of Y';

  @override
  String get hfTotalPages => 'Total pages';

  @override
  String get hfDate => 'Date';

  @override
  String get hfFileName => 'File name';

  @override
  String get hfImage => 'Image / logo';

  @override
  String hfPageOfTotal(String page, String total) {
    return 'Page $page of $total';
  }

  @override
  String get hfTextHint => 'e.g. CONFIDENTIAL or a project name';

  @override
  String get hfChooseImage => 'Choose image';

  @override
  String get hfChangeImage => 'Change image';

  @override
  String get hfImageSize => 'Logo size';

  @override
  String get hfFont => 'Font';

  @override
  String get hfMargin => 'Margin';

  @override
  String get hfSkipFirst => 'Different first page';

  @override
  String get hfSkipFirstBody => 'No header or footer on page 1 (a cover page)';

  @override
  String get hfMirror => 'Mirror on even pages';

  @override
  String get hfMirrorBody => 'Swap left and right on even pages, for printed booklets';

  @override
  String get convertFidelityLayoutDocx =>
      'Converted on your phone into an editable Word document: text keeps its fonts, sizes, weight, colours and place on the page; coloured areas, lines, table borders, pictures (with transparency) and the header/footer are kept, and tables stay real tables. Charts and drawn logos are not redrawn.';

  @override
  String get convertFidelityLayoutPptx => 'Converted on your phone: one slide per page. Pictures, shapes and colours stay as they are, and all the text becomes editable text boxes in place.';

  @override
  String get studyConcepts => 'Key concepts';

  @override
  String get studySummary => 'Section summary';

  @override
  String get studyOutline => 'Study outline';

  @override
  String get studyMindmap => 'Mind map';

  @override
  String get studyFormulas => 'Formulas';

  @override
  String get studyCompare => 'Compare concepts';

  @override
  String get studyExam => 'Exam mode';

  @override
  String get studyLikely => 'Possible exam questions';

  @override
  String get studyReview => 'Memory review';

  @override
  String get studyAskMe => 'Ask me';

  @override
  String get studyLearn => 'Learn';

  @override
  String get studyPractise => 'Practise';

  @override
  String get studyScope => 'From';

  @override
  String get studyCompareHint => 'What to compare, e.g. TCP and UDP';

  @override
  String studySource(int page) {
    return 'Source: page $page';
  }

  @override
  String get studyAskMeStart => 'Start questions';

  @override
  String get studyNothingFound => 'Nothing of this kind was found in the selected pages.';

  @override
  String get studyRegenerate => 'Regenerate';

  @override
  String get studySave => 'Save set';

  @override
  String get studySaved => 'Study set saved on this device';

  @override
  String get studySavedSets => 'Saved study sets';

  @override
  String get studyNoSavedSets => 'No saved study sets for this document yet.';

  @override
  String get studyShowAnswer => 'Show answer';

  @override
  String get studyShowAllAnswers => 'Show all answers';

  @override
  String get studyHideAllAnswers => 'Hide answers';

  @override
  String studyReviewProgress(int done, int total) {
    return '$done of $total reviewed';
  }

  @override
  String studyReviewDone(int known, int total) {
    return 'You knew $known of $total';
  }

  @override
  String get studyReviewAgain => 'Review the missed ones';

  @override
  String get studyGotIt => 'I knew it';

  @override
  String get studyAgain => 'Again';

  @override
  String studyQuestionOf(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String get studyYourAnswer => 'Your answer';

  @override
  String get studyCheckAnswer => 'Check my answer';

  @override
  String get studyVerdictCorrect => 'Correct';

  @override
  String get studyVerdictPartly => 'Partly right';

  @override
  String get studyVerdictIncorrect => 'Not quite';

  @override
  String get studyMissing => 'Missing points';

  @override
  String get studyModelAnswer => 'Expected answer';

  @override
  String get studyNextQuestion => 'Next question';

  @override
  String studyAskMeDone(int n) {
    return 'Done: $n questions answered';
  }

  @override
  String studyAverageScore(int score) {
    return 'Average score: $score/100';
  }

  @override
  String get commonShowInFolder => 'Show in folder';

  @override
  String showInFolderManual(String folder) {
    return 'Open your Files app: the file is in $folder';
  }

  @override
  String get hfEnterHeaderText => 'Enter header text';

  @override
  String get hfEnterFooterText => 'Enter footer text';

  @override
  String get hfFontDefault => 'Default';

  @override
  String hfFontCompatible(String font) {
    return '$font-compatible';
  }

  @override
  String get hfBold => 'Bold';

  @override
  String get aiPeopleOrgs => 'People & organizations';

  @override
  String get aiTimeline => 'Document timeline';

  @override
  String get aiKeyTerms => 'Key terms & clauses';

  @override
  String get aiTypePerson => 'Person';

  @override
  String get aiTypeOrganization => 'Organization';

  @override
  String get aiTypeClause => 'Clause';

  @override
  String get aiTypeTerm => 'Term';

  @override
  String get ocrAutoNote => 'Detects Arabic, Latin-script and mixed Arabic/Latin pages by itself.';

  @override
  String get ocrArabicNote => 'Read with Tesseract (Arabic and English on the same page).';

  @override
  String get ocrLatinNote => 'English, French, Spanish, German and Italian share one Latin-script recognizer: any of them reads all five.';

  @override
  String ocrPagesWithoutText(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages had no readable text and stay image-only.', one: '1 page had no readable text and stays image-only.');
    return '$_temp0';
  }

  @override
  String get scanNotSearchableTitle => 'This PDF isn\'t searchable';

  @override
  String get scanOcrNoText => 'No text was recognized on the scanned pages, so the scan was saved without a text layer. Try again with better light, or choose the document\'s language.';

  @override
  String get scanOcrFailed => 'Text was recognized but could not be added as a searchable layer, so the scan was saved without it. Run Searchable PDF on it to try again.';

  @override
  String get qaImportPdf => 'Import PDF';

  @override
  String get qaScanSub => 'Camera & OCR';

  @override
  String get qaImportSub => 'Cloud & Device';

  @override
  String get qaEditSub => 'Edit text & objects';

  @override
  String get qaToolsSuite => 'Tools Suite';

  @override
  String qaToolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count utilities', one: '1 utility');
    return '$_temp0';
  }

  @override
  String get homeAiStudy => 'AI Study';

  @override
  String get categoryTax => 'Tax & Fiscal';

  @override
  String get filesViewAll => 'View all';

  @override
  String get filesAllFoldersTitle => 'All folders';

  @override
  String get searchFolders => 'Folders';

  @override
  String get searchDocuments => 'Documents';

  @override
  String get settingsAccent => 'Accent tint';

  @override
  String get accentIndigo => 'Paperly Indigo';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentEmerald => 'Emerald';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentRose => 'Rose';

  @override
  String get settingsAppLock => 'Biometric app lock';

  @override
  String get settingsAppLockSub => 'Require fingerprint or face unlock when Paperly opens. Your screen lock works as a fallback.';

  @override
  String get settingsAppLockCredential => 'No fingerprint or face is set up: Paperly will ask for your screen lock (PIN, pattern or password).';

  @override
  String get settingsAppLockNotEnrolled => 'Set up a fingerprint, face or screen lock in Android settings to use this.';

  @override
  String get settingsAppLockUnavailable => 'This device has no biometric sensor and no screen lock, so Paperly can\'t be locked.';

  @override
  String get appLockReason => 'Unlock Paperly';

  @override
  String get appLockTitle => 'Paperly is locked';

  @override
  String get appLockBody => 'Unlock with your fingerprint, face or screen lock.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get hfShowPage => 'Show the whole page';

  @override
  String get hfZoomHeader => 'Zoom to the header';

  @override
  String get hfZoomFooter => 'Zoom to the footer';

  @override
  String get signVault => 'Vault';

  @override
  String get signDrawTab => 'Draw';

  @override
  String get signImageTab => 'Image';

  @override
  String get signImageBody => 'Choose a photo or image of your signature. Paperly trims the empty margins around it.';

  @override
  String get signRemoveBackground => 'Remove white background';

  @override
  String get signRemoveBackgroundBody => 'Paper becomes transparent; the ink keeps its colour';

  @override
  String get signChooseImage => 'Choose image';

  @override
  String get signAutoSave => 'Auto-save to vault';

  @override
  String get signAutoSaveBody => 'New signatures are kept for one-tap reuse';

  @override
  String get signDateStamp => 'Include date stamp';

  @override
  String get signDateStampBody => 'Today\'s date under the signature';

  @override
  String get signVaultTitle => 'Saved signatures';

  @override
  String get signVaultPrivate => 'On device';

  @override
  String get signDefault => 'Default';

  @override
  String get signSetDefault => 'Set as default';

  @override
  String get adPanelNote => 'Ads keep Paperly free';
}
