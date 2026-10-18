// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PDF NOVA';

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
  String get profileTooltip => 'Your PDF NOVA';

  @override
  String get profileTitle => 'Your PDF NOVA';

  @override
  String get profilePlanFree => 'Free plan';

  @override
  String get profilePlanPremium => 'PDF NOVA Pro';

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
  String get homeStorageTitle => 'PDF NOVA Library';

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
    return '“$name” will be permanently removed from PDF NOVA. Copies you saved elsewhere are not affected.';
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
  String get docDetailsLocationValue => 'PDF NOVA private library (this device)';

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
  String get toolDisabledNeedsBackend => 'Needs the PDF NOVA cloud service (not configured)';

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
  String get toolReadAloud => 'Read Aloud & Audio Reader';

  @override
  String get toolReadAloudSub => 'Listen to a PDF or save it as an MP3';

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
  String get toolWhiteoutSub => 'Cover content visually, not securely';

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
  String get toolRepair => 'Repair & Reconstruct PDF';

  @override
  String get toolRepairSub => 'Rebuild a damaged PDF';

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
  String get toolOfficeToPdfSub => 'Word, Excel and PowerPoint to PDF';

  @override
  String get toolPdfToOffice => 'PDF to Office';

  @override
  String get toolPdfToOfficeSub => 'PDF to editable Word, Excel or PowerPoint';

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
  String get toolRedactSub => 'Permanently remove sensitive content';

  @override
  String get toolMetadata => 'Remove Metadata';

  @override
  String get toolMetadataSub => 'View or remove document properties';

  @override
  String get toolWatermark => 'Watermark';

  @override
  String get toolWatermarkSub => 'Add CONFIDENTIAL, DRAFT or your own text';

  @override
  String get toolPageNumbers => 'Page Numbers';

  @override
  String get toolPageNumbersSub => 'Add page numbers in any position';

  @override
  String get toolHeaderFooter => 'Header & Footer';

  @override
  String get toolHeaderFooterSub => 'Text, logos, dates and page numbers';

  @override
  String get toolStamp => 'Stamps';

  @override
  String get toolStampSub => 'Approved, draft or custom stamps';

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
  String get toolAskPdfSub => 'Get answers with page references';

  @override
  String get toolSummarize => 'Summarize PDF';

  @override
  String get toolSummarizeSub => 'Key points, dates and amounts with pages';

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
  String get toolStudySub => 'Notes, flashcards and quizzes from a PDF';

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
  String get settingsScanQuality => 'Scan quality preset';

  @override
  String get scanQualityStandard => 'Standard (150 DPI)';

  @override
  String get scanQualityHigh => 'High (200 DPI)';

  @override
  String get scanQualityMax => 'Super HD (300 DPI)';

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
  String get settingsPrivacy => 'Privacy & processing';

  @override
  String get settingsLocalFirst => 'Local-first';

  @override
  String get settingsCloudProcessing => 'Cloud processing';

  @override
  String get settingsCloudProcessingSub => 'Ask before each AI or cloud task';

  @override
  String get settingsCloudNote => 'Processed on this device. Content goes to PDF NOVA only when you confirm an AI or cloud task.';

  @override
  String get settingsAutoPurge => 'Auto-purge temporary files';

  @override
  String get settingsAutoPurgeSub => 'Clears temporary files after 24 hours';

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
  String get settingsSmartCategoriesSub => 'From file names and text';

  @override
  String get settingsAdPrivacy => 'Ad privacy choices';

  @override
  String get settingsAi => 'AI copilot preferences';

  @override
  String get settingsAiEngine => 'AI engine';

  @override
  String get settingsAiEngineCloud => 'PDF NOVA cloud (asks before sending)';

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
  String get settingsAbout => 'About PDF NOVA';

  @override
  String get settingsReading => 'Reading';

  @override
  String get settingsKeepAwake => 'Keep screen awake while reading';

  @override
  String get settingsNightReading => 'Night reading filter';

  @override
  String get settingsNightReadingSub => 'Dims the screen, not your files';

  @override
  String settingsVersion(String version) {
    return 'PDF NOVA for Android • v$version';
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
  String get aboutTitle => 'About PDF NOVA';

  @override
  String get aboutBody => 'PDF NOVA is a local-first document workspace for reading, scanning, editing, signing and converting PDFs.';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get helpTitle => 'Help & support';

  @override
  String get helpFaqOpen => 'How do I open a PDF from another app?';

  @override
  String get helpFaqOpenA => 'Choose “Open with” or “Share” in any app and pick PDF NOVA. The file is copied into your private PDF NOVA library.';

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
  String get helpFaqRedactA => 'Yes. Redacted pages are rebuilt as images with the marked areas removed, then PDF NOVA verifies the text can no longer be extracted.';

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
  String get onbPrivacyBody => 'PDF NOVA works on your device. Nothing is uploaded unless you choose a cloud feature, and you\'ll be asked first.';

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
  String get errPermissionDenied => 'PDF NOVA doesn\'t have permission to do that.';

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
  String get errAiUnavailable => 'AI is unavailable. The PDF NOVA service isn\'t configured or reachable.';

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
  String get permCameraBody => 'PDF NOVA uses the camera only to scan documents. Photos stay on this device.';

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
  String get successSavedToLibrary => 'Saved to your PDF NOVA library';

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
  String get viewerEditPdf => 'Edit PDF';

  @override
  String get viewerAskAi => 'Ask AI';

  @override
  String get passwordTitle => 'Password required';

  @override
  String get passwordBody => 'This PDF is protected. Enter its password to open it. PDF NOVA never stores it.';

  @override
  String get passwordHint => 'Password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get premiumAccess => 'PDFNOVA PRO ACCESS';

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
  String get premiumUnavailable => 'Subscriptions aren\'t available yet on this build or device. PDF NOVA stays fully usable for free.';

  @override
  String get premiumWelcome => 'Welcome to PDF NOVA Pro';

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
  String rewardWatch(int count) {
    return 'Watch ad • unlock $count';
  }

  @override
  String get rewardViewPremium => 'View Premium';

  @override
  String get rewardFootnote => 'Ad-supported PDF NOVA • your document stays open and unchanged';

  @override
  String get rewardLoading => 'Loading ad…';

  @override
  String get rewardLoadingBody => 'The ad is provided by Google. Its length and close button are controlled by the ad.';

  @override
  String get rewardGrantedBody => 'Thanks for supporting PDF NOVA. Your export will continue now.';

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
  String get originalsUntouched => 'Your original files are never modified — PDF NOVA writes a new document.';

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
  String get organizeHint => 'Tap to select • long-press and drag to reorder. New pages go after the selection.';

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
  String get imgFitImage => 'Fit image';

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
  String get imgNone => 'Add a picture from your gallery, camera or files, then drag it into place.';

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
  String get protectAction => 'Lock & Protect PDF';

  @override
  String get protectInfo => 'A new encrypted copy is made on this device. Your password and document are never uploaded.';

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
  String get protectNoRecovery => 'PDF NOVA never stores this password and can\'t recover it. Keep it somewhere safe.';

  @override
  String get unlockAction => 'Remove password';

  @override
  String get unlockInfo => 'You entered the correct password. PDF NOVA will save an unprotected copy; the protected original is kept.';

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
  String get metaInfo =>
      'The clean copy is read again and the result screen lists every property still in it. The original is untouched. Hidden text, comments and form data are not metadata: use Redact or Flatten for those.';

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
  String get flattenWarning => 'Flattening reduces editability: fields can no longer be filled and annotations can\'t be edited. PDF NOVA saves a new copy and keeps your original.';

  @override
  String get repairAction => 'Repair & save copy';

  @override
  String get repairInfo =>
      'PDF NOVA re-reads the file with a tolerant PDF engine and writes a clean new structure. This fixes many damaged files (broken cross-reference tables, truncated saves). Files that can\'t be opened at all can\'t be repaired on-device.';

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
  String get filterColor => 'Color';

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
  String get scanIdPrivacy => 'ID scans stay on this device. PDF NOVA never uploads or reads identity data from them.';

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
  String get ocrSearchableInfo => 'Keeps every page exactly as it looks and adds an invisible text layer, so the PDF becomes searchable and selectable. PDF NOVA checks the result before saving.';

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
  String get receiptNothingFound => 'PDF NOVA couldn\'t find receipt fields. You can type them in and export anyway.';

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
  String get annHintWhiteout => 'Drag to cover an area. Tap a cover to move, resize, recolor, duplicate or delete it.';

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
  String get editExistingBody => 'Your text replaces this one in the PDF, in the same font, size and colour.';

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
  String get editSerif => 'Serif';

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
  String get compareOriginal => 'Baseline';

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
  String get compareIdenticalBody => 'The text on every page matches. Images and colours are not compared.';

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
  String get aiName => 'PDF NOVA Intelligence';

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
  String get aiModeLocalBodyCanEnable => 'Nothing leaves your phone. Answers are quoted passages with page numbers. Turn on PDF NOVA AI for written answers.';

  @override
  String get aiModeCloud => 'PDF NOVA AI is on';

  @override
  String get aiModeCloudBody =>
      'Only the passages relevant to your question are sent to PDF NOVA\'s server to write a cited answer. They are not stored or used for training. Turn off anytime in Settings.';

  @override
  String get aiEnableCloud => 'Turn on PDF NOVA AI';

  @override
  String get aiConsentTitle => 'Send passages to PDF NOVA AI?';

  @override
  String get aiConsentBody =>
      'To write answers, PDF NOVA sends the parts of your document that match your question (not the whole file) to PDF NOVA\'s server, which uses an AI model to reply. Nothing is kept after the answer is returned, and nothing is used for training or ads. You can turn this off in Settings.';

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
  String get aiTagCloud => 'PDF NOVA AI';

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
  String get webPrivacy => 'Your phone downloads the page directly. PDF NOVA\'s servers are not involved.';

  @override
  String get webLimits =>
      'The page prints as the site shows it to this phone. PDF NOVA never bypasses sign-ins, paywalls or site restrictions, so such pages may be incomplete. Pages built by scripts may not render fully: check the result before sharing.';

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
      'Office conversion runs on PDF NOVA\'s server. The file is sent over an encrypted connection, converted, returned to you and deleted from the server right away. It is never used for anything else.';

  @override
  String get convertPrivacy => 'Conversion happens on PDF NOVA\'s server after you agree to upload. Everything else in PDF NOVA stays on your phone.';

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
  String get settingsAiFeatures => 'Processing & AI';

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
  String get settingsAiExplain => 'Summaries, answers and translation';

  @override
  String get topUpgrade => 'UPGRADE';

  @override
  String get topUpgradeSemantics => 'Upgrade to PDF NOVA Premium';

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
  String get filterObject => 'Object';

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
  String get errCloudNotConfigured => 'This needs Cloud AI, which isn\'t configured in this version of PDF NOVA yet.';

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
  String get aiTasksNone => 'No explicit tasks or deadlines were found.';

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
  String get aiSummaryLocalNote => 'Read on your device: facts and sentences found in the document, with their pages. Turn on PDF NOVA AI for a written summary.';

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
  String get convertCloudHigh => 'PDF NOVA Cloud · high fidelity';

  @override
  String get convertNeedsCloud => 'This conversion requires PDF NOVA Cloud.';

  @override
  String get convertFidelityBasic => 'Converted on your phone: text, headings, lists, tables and pictures are kept. Exact fonts and positions may differ (basic layout).';

  @override
  String get convertFidelityTables =>
      'Converted on your phone: each page\'s tables become a sheet with real cells. Numbers, percentages and unambiguous dates are stored as values; bold, colours, cell fills, borders and merged headings are kept. The text outside tables goes to a “Text” sheet. Pictures and charts aren\'t included.';

  @override
  String get convertFidelityHigh => 'High fidelity with PDF NOVA Cloud (Adobe PDF Services): the file is uploaded, converted and then deleted.';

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
  String get proTitle => 'PDF NOVA Pro';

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
  String get proGet => 'Get PDF NOVA Pro';

  @override
  String get proStoreSoon => 'Purchases open as soon as PDF NOVA is on Google Play. Everything else works for free.';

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
  String get proActive => 'You\'re Pro';

  @override
  String get proManage => 'Manage subscription';

  @override
  String get aiQuotaSeePro => 'See PDF NOVA Pro';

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
  String get toolTocSub => 'Edit bookmarks and chapters';

  @override
  String get toolLetterhead => 'Letterhead / Background';

  @override
  String get toolLetterheadSub => 'Add a letterhead or background to pages';

  @override
  String get toolPdfA => 'PDF/A archive';

  @override
  String get toolPdfASub => 'Save an archive-safe PDF/A copy';

  @override
  String get toolFindReplace => 'Find & replace';

  @override
  String get toolFindReplaceSub => 'Replace words throughout the PDF';

  @override
  String get toolCreateForm => 'Create fillable form';

  @override
  String get toolCreateFormSub => 'Add text fields, checkboxes and signatures';

  @override
  String get toolAddLinks => 'Add Link';

  @override
  String get toolAddLinksSub => 'Link text or areas to sites or pages';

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
  String get resizeInfo => 'Each page gets the new size and its content is moved and scaled. Comments, links and form fields keep their original position.';

  @override
  String get extractImagesAction => 'Extract images';

  @override
  String get extractImagesInfo =>
      'Only pictures embedded in the PDF (photos, logos, scanned pages) are extracted, at their original quality; duplicates are skipped. Text and vector drawings are not images: to capture whole pages as they look, convert them to JPG or PNG.';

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
      'read_aloud': 'Reads the document aloud with your phone’s voices, highlighting each sentence, and can save the reading as an MP3. Choose the voice, speed and pages.',
      'reading_mode': 'Shows pages full screen without toolbars, with a night option that is easier on the eyes.',
      'scan': 'Captures paper documents with the camera: PDF NOVA finds the page edges, straightens the page, cleans the background and saves a PDF.',
      'duplex_scan': 'Scan all the front sides of a stack, turn it over and scan the backs. PDF NOVA puts every page in order and can drop blank backs.',
      'high_speed_scan': 'Captures a page automatically each time a new one is held steady under the camera, so you can scan a stack without tapping.',
      'id_scan': 'Scans the front and back of an ID card and places both at real size on one page.',
      'receipt_scan': 'Scans long, narrow receipts and reads the store, date, total and tax for expense reports.',
      'book_scan': 'Scans open books, flattens curved pages and can split a two-page spread into separate pages.',
      'image_to_pdf': 'Turns photos and pictures (JPG, PNG, WEBP) into one PDF with the order, page size and margins you choose.',
      'text_to_pdf': 'Creates a clean PDF from text you type or paste.',
      'create_pdf': 'Fills a ready-made template (CV, invoice, letter, planner, report and more) with your details and exports a print-ready PDF.',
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
      'repair': 'Repairs a PDF that won’t open or displays incorrectly and reconstructs its internal structure, keeping as much of the content as possible.',
      'grayscale': 'Creates a gray or pure black-and-white copy of the PDF and keeps the text selectable.',
      'pdf_to_jpg': 'Saves each page as a JPG image at the resolution you choose.',
      'pdf_to_png': 'Saves each page as a lossless PNG image.',
      'pdf_to_text': 'Exports all the text of the PDF as a plain TXT file.',
      'extract_images': 'Saves the pictures embedded in a PDF as separate image files, skipping duplicates.',
      'pdfa': 'Makes a PDF/A copy for long-term archiving, with its appearance fixed so it looks the same in years to come.',
      'office_to_pdf': 'Converts Word, Excel and PowerPoint files (DOCX, XLSX, PPTX) to PDF on your phone.',
      'excel_to_pdf': 'Converts Excel spreadsheets (XLSX, XLS, ODS) to PDF on your phone: cells, columns and sheets laid out as pages.',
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
      'translate': 'Translates the text of the document into another language, on this phone with downloaded language models or with the cloud AI, and saves it as a new PDF.',
      'study': 'Creates study material from a PDF: notes, flashcards, quizzes, practice and exam questions, glossaries, outlines and more, each linked to its page.',
      'multi_ai': 'Ask one question across several documents and get an answer that names the document and page for each fact.',
      'cert_sign': 'Signs a PDF digitally with your certificate (.p12 / .pfx). The signature proves who signed and shows if the file was changed afterwards.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Open a contract from your email and search it for “termination”.',
      'read_aloud': 'Turn a report into an MP3 for your commute.',
      'reading_mode': 'Read a long chapter in bed at night.',
      'scan': 'Scan a signed contract and send it back as a PDF.',
      'duplex_scan': 'Digitise a pile of double-sided letters in one go.',
      'high_speed_scan': 'Scan a 20-page handout in a minute.',
      'id_scan': 'Send a copy of your ID card to a landlord.',
      'receipt_scan': 'Keep the receipts from a business trip for reimbursement.',
      'book_scan': 'Scan a chapter of a library book.',
      'image_to_pdf': 'Combine photos of your homework into one PDF.',
      'text_to_pdf': 'Turn a quick note into a PDF you can share.',
      'create_pdf': 'Make a clean invoice for a client in two minutes.',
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
      'excel_to_pdf': 'Send a price list or a budget as a PDF anyone can open.',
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
      'cert_sign': 'Sign a tender document with your company certificate.',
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
    return 'PDF NOVA can no longer write to $folder. Choose the folder again in Settings.';
  }

  @override
  String get saveFolderAskTitle => 'Where should PDF NOVA save your files?';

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
  String get settingsSaveLocationAppOnly => 'Only inside PDF NOVA';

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
      'Converted on your phone into an editable Word document: page size, text with its font family (Word substitutes a font that isn\'t installed), size, weight, italics, colour, alignment, line spacing and place on the page; lists, text columns, tables (cell fills, borders, merged headings), coloured areas, lines, pictures (with transparency) and the header/footer. Character spacing, charts, curves and drawn logos are not reproduced.';

  @override
  String get convertFidelityLayoutPptx =>
      'Converted on your phone: one slide per page, at the page\'s size. Rectangles, lines and pictures become editable shapes over a picture of the page\'s other graphics (curves, charts); all text becomes editable text boxes in place, with its fonts, sizes, weight and colours. Scanned pages are read with OCR when it\'s on.';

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
  String get accentIndigo => 'PDF NOVA Indigo';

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
  String get settingsAppLockCredential => 'Unlocks with your screen lock';

  @override
  String get settingsAppLockNotEnrolled => 'Set up a screen lock first';

  @override
  String get settingsAppLockUnavailable => 'Not available on this device';

  @override
  String get appLockReason => 'Unlock PDF NOVA';

  @override
  String get appLockTitle => 'PDF NOVA is locked';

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
  String get signImageBody => 'Choose a photo or image of your signature. PDF NOVA trims the empty margins around it.';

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
  String get adPanelNote => 'Ads keep PDF NOVA free';

  @override
  String get settingsCloudStorage => 'Cloud & storage';

  @override
  String get settingsVaultSync => 'PDF NOVA Vault Sync';

  @override
  String get settingsVaultSyncSub => 'End-to-end encrypted sync';

  @override
  String get settingsStorageCleaner => 'Storage cleaner';

  @override
  String get settingsStorageCleanerSub => 'Cache and temporary files';

  @override
  String settingsCleanSize(String size) {
    return 'Clean $size';
  }

  @override
  String get settingsNothingToClean => 'Nothing to clean';

  @override
  String get settingsSecurityBiometrics => 'Document security & biometrics';

  @override
  String get settingsCryptoSignatures => 'Cryptographic signatures';

  @override
  String get settingsScanner => 'Scanner';

  @override
  String get settingsAutoRectify => 'Auto-rectify & perspective';

  @override
  String get settingsAutoRectifySub => 'Find edges, straighten and crop';

  @override
  String get settingsScanQualitySub => 'Sharper scans use more memory';

  @override
  String get scanQualityFast => 'Fast (120 DPI)';

  @override
  String get settingsOfflineMode => 'Offline mode';

  @override
  String get settingsOfflineModeSub => 'Keep all processing on this device';

  @override
  String get offlineModeBlocked => 'Offline mode is on. This tool needs a cloud service, so it can\'t run while processing stays on this device.';

  @override
  String get offlineModeOpenSettings => 'Offline mode settings';

  @override
  String get settingsVersionBuild => 'Version & build';

  @override
  String settingsVersionValue(String version, String build) {
    return 'PDF NOVA v$version • Build $build';
  }

  @override
  String get settingsVersionUpdates => 'Updates are delivered through Google Play.';

  @override
  String get protectLocalTitle => 'Encrypted on this device';

  @override
  String get protectProtectedTag => 'Password protected';

  @override
  String get protectUnprotectedTag => 'Unprotected';

  @override
  String get protectEncryption => 'Encryption standard';

  @override
  String get protectRecommended => 'Recommended';

  @override
  String get protectAes256Sub => 'Strongest protection, supported by current PDF readers.';

  @override
  String get protectAes128Sub => 'For older PDF readers (Acrobat 7 and earlier).';

  @override
  String get protectOpenPassword => 'Document open password';

  @override
  String get protectOpenPasswordSub => 'Needed every time the document is opened.';

  @override
  String protectStrengthDetail(int count, int bits) {
    return '$count characters • about $bits bits';
  }

  @override
  String get protectRestrict => 'Restrict editing & copying';

  @override
  String get protectRestrictSub => 'Choose what people who open the file may do.';

  @override
  String get protectPrintSub => 'Print resolution allowed for readers';

  @override
  String get protectPrintHigh => 'High resolution';

  @override
  String get protectPrintLow => 'Low resolution';

  @override
  String get protectCopy => 'Content copying & extraction';

  @override
  String get protectCopySub => 'Copy text and images to other apps. Screen readers always keep access.';

  @override
  String get protectAnnotations => 'Annotations & form filling';

  @override
  String get protectAnnotationsSub => 'Comments, markup and filling form fields';

  @override
  String get protectAssembly => 'Page reordering & assembly';

  @override
  String get protectAssemblySub => 'Insert, rotate, delete or extract pages';

  @override
  String get protectOwnerPassword => 'Permissions password (optional)';

  @override
  String get protectOwnerPasswordHelp => 'Needed to change the permissions later. Without it, anyone who knows the open password can lift the restrictions.';

  @override
  String get protectOwnerSame => 'Use a different password from the open password, or the restrictions can be lifted by anyone who opens the file.';

  @override
  String get redactTabAreas => 'Text / Area';

  @override
  String get redactTabFind => 'Search PII';

  @override
  String get redactTabSanitize => 'Sanitize';

  @override
  String redactOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count items marked on this page', one: '1 item marked on this page', zero: 'Nothing marked on this page');
    return '$_temp0';
  }

  @override
  String get redactWholePage => 'Redact whole page';

  @override
  String get redactPiiTitle => 'Personal data detection';

  @override
  String get redactPiiSub => 'Finds emails, card numbers, IBANs, US SSNs and phone numbers by pattern, on this device. Scanned pages need OCR first.';

  @override
  String get redactPiiScan => 'Scan document';

  @override
  String get redactPiiNone => 'No personal data patterns found in the text of this document.';

  @override
  String redactPiiMark(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Mark $count items', one: 'Mark 1 item', zero: 'Select what to redact');
    return '$_temp0';
  }

  @override
  String redactPiiMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas marked. Check them on the pages before applying.',
      one: '1 area marked. Check it on the page before applying.',
    );
    return '$_temp0';
  }

  @override
  String get redactPiiEmail => 'Email addresses';

  @override
  String get redactPiiCard => 'Card numbers';

  @override
  String get redactPiiIban => 'IBANs';

  @override
  String get redactPiiSsn => 'US SSNs';

  @override
  String get redactPiiPhone => 'Phone numbers';

  @override
  String get redactSanitizeSub => 'Always done when you apply redactions:';

  @override
  String get redactSanitizeMeta => 'Document metadata removed';

  @override
  String get redactSanitizeMetaSub => 'Title, author, creator app and dates are not copied to the redacted file.';

  @override
  String get redactSanitizeOutline => 'Bookmarks & attachments removed';

  @override
  String get redactSanitizeOutlineSub => 'The outline, bookmarks and embedded files are not copied.';

  @override
  String get redactSanitizePages => 'Hidden content under marks removed';

  @override
  String get redactSanitizePagesSub => 'Pages with marks are rebuilt as images: their text, vector content, annotations and form fields are gone. Other pages are copied unchanged.';

  @override
  String get redactSanitizeVerify => 'Result verified';

  @override
  String get redactSanitizeVerifySub => 'The new file is reopened and checked: redacted pages carry no text and searched terms are gone. Nothing is saved if a check fails.';

  @override
  String organizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Apply changes & export ($count pages)', one: 'Apply changes & export (1 page)');
    return '$_temp0';
  }

  @override
  String get organizeAddFiles => 'Add files / merge';

  @override
  String get organizeInsertBlank => 'Insert blank page';

  @override
  String get organizeRotateAll => 'Rotate all';

  @override
  String organizeSelectedOf(int count, int total) {
    return '$count of $total selected';
  }

  @override
  String get organizeBlankPage => 'Blank page';

  @override
  String get organizeExtractShort => 'Extract';

  @override
  String get tocOutline => 'Document outline';

  @override
  String get tocPageBookmarks => 'Page bookmarks';

  @override
  String get tocOpenPage => 'Open this page';

  @override
  String get tocExpandAll => 'Expand all';

  @override
  String get tocCollapseAll => 'Collapse all';

  @override
  String get tocNoMatch => 'No entry matches your search.';

  @override
  String tocPageChip(int page) {
    return 'P. $page';
  }

  @override
  String get tocBookmarkPage => 'Bookmark this page in PDF NOVA';

  @override
  String get tocNoBookmarks => 'No page bookmarks yet. Bookmark pages while reading, or with the star next to an outline entry. Bookmarks stay in PDF NOVA; the outline is saved into the PDF.';

  @override
  String get tocAddToOutline => 'Add to outline';

  @override
  String tocEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count entries', one: '1 entry', zero: 'No entries');
    return '$_temp0';
  }

  @override
  String get tocAddShort => 'Entry';

  @override
  String get tocSearchHint => 'Search headings or bookmarks…';

  @override
  String get extractImagesEmbeddedTitle => 'Embedded images, not whole pages';

  @override
  String get extractImagesWholePages => 'Convert whole pages to images instead';

  @override
  String get extractImagesZoom => 'Zoom';

  @override
  String extractImagesPage(int page) {
    return 'Page $page';
  }

  @override
  String extractImagesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Export $count images', one: 'Export 1 image', zero: 'Select images to export');
    return '$_temp0';
  }

  @override
  String extractImagesSelected(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images selected • $size', one: '1 image selected • $size');
    return '$_temp0';
  }

  @override
  String get extractImagesScanning => 'Looking for images…';

  @override
  String extractImagesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images found', one: '1 image found', zero: 'No images');
    return '$_temp0';
  }

  @override
  String get extractImagesNoneBody => 'Its pages are made of text and vector drawings only. To get pictures of the pages, convert them to JPG or PNG.';

  @override
  String extractImagesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images', one: '1 image');
    return '$_temp0';
  }

  @override
  String get extractImagesSettings => 'Export settings';

  @override
  String get extractImagesFormat => 'Format';

  @override
  String get extractImagesOriginal => 'Original';

  @override
  String get extractImagesSkipSmall => 'Skip tiny images';

  @override
  String get extractImagesSkipSmallSub => 'Spacers, bullets and icons under 100 px';

  @override
  String extractImagesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hidden', one: '1 hidden');
    return '$_temp0';
  }

  @override
  String get designScope => 'Apply to';

  @override
  String get designSkipFirst => 'All but the cover';

  @override
  String get designFirstOnly => 'First page only';

  @override
  String get designCustomRange => 'Custom range';

  @override
  String get designType => 'Type';

  @override
  String get designTypeText => 'Text';

  @override
  String get designTypeLogo => 'Logo';

  @override
  String get designPickLogo => 'Choose a logo image';

  @override
  String get designPickLogoSub => 'PNG with transparency works best';

  @override
  String get designStampPresets => 'Stamps';

  @override
  String get designNewStamp => 'New stamp text';

  @override
  String get designLayout => 'Layout';

  @override
  String get designSingle => 'Single';

  @override
  String get designTiled => 'Tiled';

  @override
  String get designOrientation => 'Orientation';

  @override
  String get designDiagonal => 'Diagonal';

  @override
  String get designHorizontal => 'Horizontal';

  @override
  String get designTilt => 'Tilt';

  @override
  String get letterheadSource => 'Letterhead or background';

  @override
  String get letterheadPdfSub => 'First page of a PDF, placed behind every page';

  @override
  String get letterheadImageSub => 'A picture (PNG or JPEG), placed behind each page';

  @override
  String get compareActive => 'Active comparison';

  @override
  String get compareSwap => 'Swap';

  @override
  String get compareExport => 'Export Diff Report (PDF / Summary)';

  @override
  String comparePageCounts(int a, int b) {
    return 'Page count differs: $a vs $b';
  }

  @override
  String get compareListView => 'List View';

  @override
  String get comparePageMap => 'Page map';

  @override
  String get compareFilterAll => 'All changes';

  @override
  String get compareFilterAdded => 'Additions';

  @override
  String get compareFilterRemoved => 'Deletions';

  @override
  String get compareBoth => 'Both';

  @override
  String get compareOnePdfOnly => 'In one PDF only';

  @override
  String get compareUnchanged => 'unchanged';

  @override
  String comparePagesAnalyzed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages analyzed', one: '1 page analyzed');
    return '$_temp0';
  }

  @override
  String get compareScopeTitle => 'What is compared';

  @override
  String get compareScopeBody =>
      'The text of each page word by word, pages that exist in only one file, page sizes and document properties. With \"Ignore whitespace & formatting\", words split across lines and typographic quotes or dashes do not count as changes. Images and colours are not compared.';

  @override
  String get extractTabReceipts => 'Receipts & invoices';

  @override
  String get extractTabTables => 'Data tables';

  @override
  String get tablesEditCell => 'Edit cell';

  @override
  String get tablesHintEdit => 'Tables are detected from text alignment: check them. Tap a table title to include or skip it, tap any cell to correct it.';

  @override
  String get tablesAddRow => 'Add row';

  @override
  String get tablesOutput => 'Output format';

  @override
  String get tablesCsv => 'Comma-separated (.csv)';

  @override
  String get tablesCsvSub => 'One file per table, opens anywhere';

  @override
  String get tablesXlsx => 'Microsoft Excel (.xlsx)';

  @override
  String get tablesXlsxSub => 'One workbook, a sheet per table; amounts stored as numbers';

  @override
  String tablesExportXlsx(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Export $count tables to Excel', one: 'Export 1 table to Excel', zero: 'Select tables to export');
    return '$_temp0';
  }

  @override
  String get receiptExportXlsx => 'Export to Excel (.xlsx)';

  @override
  String get receiptExtracted => 'Extracted fields';

  @override
  String receiptFieldsFound(int count, int total) {
    return '$count of $total fields found';
  }

  @override
  String get repairChecking => 'Checking…';

  @override
  String get repairUnreadable => 'Unreadable';

  @override
  String get repairHealthy => 'No damage found';

  @override
  String get repairIssues => 'Issues found';

  @override
  String get repairDiagnostics => 'Structure check';

  @override
  String get repairDiagnosticsSub => 'What PDF NOVA can read in this file, checked on this device';

  @override
  String get repairHeader => 'PDF header';

  @override
  String get repairEof => 'End-of-file marker';

  @override
  String get repairEngine => 'Opens in the repair engine';

  @override
  String get repairStrict => 'Strict parser';

  @override
  String get repairMissing => 'Missing';

  @override
  String get repairFound => 'Found';

  @override
  String get repairFailed => 'Failed';

  @override
  String get repairOk => 'Readable';

  @override
  String get repairCantTitle => 'This file can\'t be repaired here';

  @override
  String get repairCantBody =>
      'PDF NOVA\'s engine can\'t open it at all, so there is nothing to rebuild from. The file may be truncated, not a PDF, or damaged beyond on-device repair. Try getting a fresh copy from its source.';

  @override
  String get repairHealthyTitle => 'This PDF looks healthy';

  @override
  String get repairHealthyBody => 'No structural damage was found. Rebuilding it anyway rewrites its structure, which can help apps that still refuse to open it.';

  @override
  String get repairMode => 'Reconstruction mode';

  @override
  String get repairRebuild => 'Rebuild structure';

  @override
  String get repairRebuildSub => 'Rewrites the cross-reference table and page tree into a new file. Keeps text, images and vector quality.';

  @override
  String get repairRaster => 'Rebuild pages as images';

  @override
  String get repairRasterSub => 'Redraws every page that still renders as a picture. For badly damaged drawing content; text is no longer selectable and pages that fail are skipped.';

  @override
  String get repairText => 'Salvage text only';

  @override
  String get repairTextSub => 'Recovers the readable text into a new plain PDF. Layout and images are lost.';

  @override
  String get repairVerifying => 'Checking the repaired file…';

  @override
  String get repairLocal => 'Repaired on this device; the file is never uploaded. The original stays untouched.';

  @override
  String get webAddress => 'Web address';

  @override
  String get webLayout => 'Page layout';

  @override
  String get webOrientation => 'Orientation';

  @override
  String get webPortrait => 'Portrait';

  @override
  String get webLandscape => 'Landscape';

  @override
  String get webMargins => 'Margins';

  @override
  String get webMarginsSub => 'About 1.3 cm around the page; off for edge-to-edge';

  @override
  String get webStampSource => 'Add source address & date';

  @override
  String get webStampSourceSub => 'Small line at the bottom of every page';

  @override
  String get webPrivacyTitle => 'Loaded by your phone';

  @override
  String get webLimitsTitle => 'What gets captured';

  @override
  String get convertTabFromPdf => 'PDF to other formats';

  @override
  String get convertTabToPdf => 'Documents to PDF';

  @override
  String convertAccepted(String formats) {
    return 'Accepted: $formats';
  }

  @override
  String get convertOfficeFormats => 'Office formats';

  @override
  String get convertWord => 'Word (.docx)';

  @override
  String get convertWordSub => 'Text and layout, editable in Word';

  @override
  String get convertExcel => 'Excel (.xlsx)';

  @override
  String get convertExcelSub => 'Tables and text as spreadsheet cells';

  @override
  String get convertPowerPoint => 'PowerPoint (.pptx)';

  @override
  String get convertPowerPointSub => 'Each page as a slide';

  @override
  String get convertOtherTools => 'More conversions';

  @override
  String get convertImages => 'Images (JPG / PNG)';

  @override
  String get convertImagesSub => 'Each page as a picture';

  @override
  String get convertCsv => 'Tables to CSV / Excel';

  @override
  String get convertCsvSub => 'Detected tables, editable before export';

  @override
  String get convertPickFirst => 'Choose a PDF first';

  @override
  String get readPlaying => 'Playing';

  @override
  String get readPaused => 'Paused';

  @override
  String readMinutesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'About $count min left on this page', one: 'About 1 min left on this page', zero: 'Less than a minute left on this page');
    return '$_temp0';
  }

  @override
  String readSleepAt(String time) {
    return 'Stops at $time';
  }

  @override
  String get readTapHint => 'Tap a sentence on the page to read from there';

  @override
  String get readVoice => 'Voice';

  @override
  String get readNoVoices => 'No voices for this language were found. Install one in Android settings → Text-to-speech.';

  @override
  String get readVoiceSpeed => 'Voice & speed';

  @override
  String get readPitch => 'Pitch';

  @override
  String get readVoiceDefault => 'Default voice';

  @override
  String get readSleepOff => 'No sleep timer';

  @override
  String readSleepMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get formsTabFill => 'Fill & complete';

  @override
  String get formsTabBuild => 'Form builder';

  @override
  String formsCompleted(int done, int total) {
    return '$done of $total fields completed';
  }

  @override
  String get formsJumpEmpty => 'Next empty';

  @override
  String get formsSignTitle => 'Sign this document';

  @override
  String get formsSignSub => 'Signature fields are signed in Sign PDF (drawn, typed or image signature)';

  @override
  String get formFieldDropdown => 'Dropdown';

  @override
  String get formDropdownOptions => 'Dropdown choices';

  @override
  String get formDropdownOptionsHint => 'Yes, No, Maybe';

  @override
  String get formRename => 'Rename';

  @override
  String get studyReading => 'Reading…';

  @override
  String get studyTextReady => 'Text ready';

  @override
  String get studyHowMany => 'How many';

  @override
  String get studyShuffle => 'Shuffle';

  @override
  String get studyExportAnki => 'Anki deck (CSV)';

  @override
  String get studyExportPdf => 'Export PDF';

  @override
  String studyCardsRated(int done, int total) {
    return '$done of $total cards rated';
  }

  @override
  String studyMastery(int percent) {
    return 'Mastery $percent%';
  }

  @override
  String get studyHard => 'Hard';

  @override
  String get studyGood => 'Good';

  @override
  String get studyMastered => 'Mastered';

  @override
  String get translateSingle => 'Single document';

  @override
  String get translateAcross => 'Across documents';

  @override
  String get translateWhat => 'What to translate';

  @override
  String get translateFromAuto => 'Source: detected';

  @override
  String get translateOnly => 'Translation';

  @override
  String get translateSideBySide => 'Side by side';

  @override
  String get translateOriginal => 'Original';

  @override
  String get translateSaveBilingual => 'Save bilingual PDF';

  @override
  String get translateLayoutNote => 'Saved PDFs contain the text only; the original layout is not kept.';

  @override
  String get findWholeWord => 'Match whole word';

  @override
  String get replaceCaseAsTyped => 'As typed';

  @override
  String get replaceCaseMatch => 'Keep original case';

  @override
  String get replaceCaseUpper => 'UPPERCASE';

  @override
  String get replaceCaseTitle => 'Title Case';

  @override
  String get findOptions => 'Search parameters';

  @override
  String get findPagePreview => 'Page preview';

  @override
  String get findPrev => 'Previous match';

  @override
  String get findNext => 'Next match';

  @override
  String findMatchOf(int n, int total) {
    return 'Match $n of $total';
  }

  @override
  String get findShowOriginal => 'Highlighted original';

  @override
  String get findShowReplaced => 'Replaced preview';

  @override
  String get replaceScope => 'Scope of replacement';

  @override
  String get replaceScopeAll => 'Replace all matches';

  @override
  String get replaceScopeCurrent => 'Replace current match only';

  @override
  String get replaceScopePages => 'Selected pages only';

  @override
  String get replaceScopePagesSub => 'Custom range, e.g. 1-5, 12';

  @override
  String get findByPage => 'Occurrences by page';

  @override
  String findPageMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count matches', one: '1 match');
    return '$_temp0';
  }

  @override
  String replaceConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Replace $count occurrences?', one: 'Replace 1 occurrence?');
    return '$_temp0';
  }

  @override
  String replaceConfirmBody(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'On $pages pages of a new copy. The original stays unchanged.',
      one: 'On 1 page of a new copy. The original stays unchanged.',
    );
    return '$_temp0';
  }

  @override
  String get replaceConfirmAction => 'Replace';

  @override
  String replaceActionAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Replace all ($count instances)', one: 'Replace 1 instance', zero: 'Nothing to replace');
    return '$_temp0';
  }

  @override
  String get replaceActionCurrent => 'Replace this match';

  @override
  String replaceActionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Replace $count instances', one: 'Replace 1 instance', zero: 'No match on these pages');
    return '$_temp0';
  }

  @override
  String get insertNew => 'New';

  @override
  String insertResult(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages inserted • $total pages in total', one: '1 page inserted • $total pages in total');
    return '$_temp0';
  }

  @override
  String get insertResultScan => 'The pages you scan are inserted here.';

  @override
  String insertActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Insert $count pages', one: 'Insert 1 page', zero: 'Insert pages');
    return '$_temp0';
  }

  @override
  String get insertImages => 'Photos';

  @override
  String get insertChooseImages => 'Choose photos';

  @override
  String insertImagesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count photos selected', one: '1 photo selected');
    return '$_temp0';
  }

  @override
  String get insertImagesSub => 'Each photo becomes an A4 page (JPG, PNG, WEBP; transparency kept on white).';

  @override
  String get insertPlain => 'Plain';

  @override
  String get insertLined => 'Lined';

  @override
  String get insertGrid => 'Grid';

  @override
  String get insertBefore => 'Before page…';

  @override
  String get insertAfter => 'After page…';

  @override
  String get insertAtEnd => 'At the end';

  @override
  String get insertOrder => 'Resulting order';

  @override
  String blankFoundShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count suspected blank pages', one: '1 suspected blank page', zero: 'No blank pages');
    return '$_temp0';
  }

  @override
  String get blankMarkedRemove => 'Remove';

  @override
  String get blankKeep => 'Keep';

  @override
  String blankInk(String percent) {
    return 'Ink $percent%';
  }

  @override
  String get blankSensitivity => 'Detection sensitivity';

  @override
  String get blankStrict => 'Strict';

  @override
  String get blankStrictSub => 'Only pages with no ink and no text at all.';

  @override
  String get blankSmart => 'Smart';

  @override
  String get blankSmartSub => 'Ignores scanner dust, staple holes and faint bleed-through.';

  @override
  String get blankAggressive => 'Aggressive';

  @override
  String get blankAggressiveSub => 'Also flags pages with only a header, footer line or page number.';

  @override
  String get blankCandidates => 'Detected pages';

  @override
  String get blankKeepAll => 'Keep all';

  @override
  String get blankRemoveAll => 'Remove all';

  @override
  String get blankReviewHint => 'Nothing is deleted until you apply. Tap a page to keep or remove it.';

  @override
  String get blankImpact => 'Result';

  @override
  String blankImpactBody(int removed, int total, int left) {
    return '$removed of $total pages removed • $left pages left';
  }

  @override
  String get blankSaveRemoved => 'Also save the removed pages';

  @override
  String get blankSaveRemovedSub => 'As a separate PDF, for your records.';

  @override
  String get recolorPreview => 'Preview';

  @override
  String get recolorCompare => 'Compare with the original';

  @override
  String get recolorMode => 'Conversion mode';

  @override
  String get recolorGraySub => 'Smooth shades of gray for photos, charts and illustrations.';

  @override
  String get recolorBwSub => 'Crisp black ink on white paper. Adaptive, so faint text and signatures survive.';

  @override
  String get recolorAuto => 'Auto document';

  @override
  String get recolorAutoSub => 'Whitens the paper and darkens the ink, keeping gray tones. Best for scans and photos of pages.';

  @override
  String get recolorFineTune => 'Fine-tuning';

  @override
  String get recolorReset => 'Reset';

  @override
  String get recolorContrast => 'Contrast';

  @override
  String get recolorBrightness => 'Brightness';

  @override
  String get recolorThreshold => 'Black & white threshold';

  @override
  String get recolorLighter => 'Lighter';

  @override
  String get recolorDarker => 'Darker (keeps faint marks)';

  @override
  String get recolorBalanced => 'Balanced';

  @override
  String get recolorNoteTitle => 'Searchable and print-ready';

  @override
  String get resizeOriginal => 'Original size';

  @override
  String get resizeFrom => 'From';

  @override
  String get resizeTo => 'To';

  @override
  String get resizeCustom => 'Custom';

  @override
  String get resizeWidth => 'Width';

  @override
  String get resizeHeight => 'Height';

  @override
  String get resizeCustomRange => 'Between 20 and 2000 mm';

  @override
  String get resizeAsPage => 'As each page';

  @override
  String get resizeScaling => 'Content scaling';

  @override
  String get resizeFit => 'Scale to fit';

  @override
  String get resizeFitSub => 'Keeps proportions; white margins balance the rest.';

  @override
  String get resizeFill => 'Stretch to fill';

  @override
  String get resizeFillSub => 'Fills the sheet edge to edge; the content may look stretched.';

  @override
  String get resizeCenter => 'Keep 100% and center';

  @override
  String get resizeCenterSub => 'No scaling: extra space is added, or the edges are cut off.';

  @override
  String get splitMethod => 'Split method';

  @override
  String get splitBookmarks => 'At chapter bookmarks';

  @override
  String get splitNoChapters => 'No chapters to split at';

  @override
  String get splitNoChaptersBody => 'This PDF has fewer than two top-level bookmarks. Add them in Table of contents, or split by page ranges.';

  @override
  String get splitNamePrefix => 'Output file name';

  @override
  String get splitPageMap => 'Page map';

  @override
  String splitPartShort(int n) {
    return 'Part $n';
  }

  @override
  String cropApplyN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Crop $count pages', one: 'Crop 1 page', zero: 'Choose pages to crop');
    return '$_temp0';
  }

  @override
  String cropConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Crop $count pages?', one: 'Crop 1 page?');
    return '$_temp0';
  }

  @override
  String get cropNoContent => 'No content found on this page.';

  @override
  String get cropAspect => 'Aspect';

  @override
  String get cropFreeform => 'Freeform';

  @override
  String get cropSquare => 'Square 1:1';

  @override
  String get cropSnap => 'Snap to content';

  @override
  String get cropMargins => 'Margins';

  @override
  String get cropLinked => 'Linked';

  @override
  String get cropUnlinked => 'Per side';

  @override
  String get cropTop => 'Top';

  @override
  String get cropBottom => 'Bottom';

  @override
  String get cropLeft => 'Left';

  @override
  String get cropRight => 'Right';

  @override
  String get cropScope => 'Apply to';

  @override
  String get cropOdd => 'Odd pages';

  @override
  String get cropEven => 'Even pages';

  @override
  String metaExifCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count photos still carry EXIF data', one: '1 photo still carries EXIF data', zero: 'No photo carries EXIF data');
    return '$_temp0';
  }

  @override
  String metaActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Remove $count items', one: 'Remove 1 item', zero: 'Nothing selected');
    return '$_temp0';
  }

  @override
  String metaFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count items found', one: '1 item found', zero: 'Nothing found');
    return '$_temp0';
  }

  @override
  String get metaPresets => 'Presets';

  @override
  String get metaPresetAll => 'Remove everything';

  @override
  String get metaPresetKeepTitle => 'Keep title & author';

  @override
  String get metaCreatedNote => 'A PDF\'s creation date can\'t be deleted; when selected it is reset to 1 January 1970.';

  @override
  String get metaExif => 'Photo EXIF data';

  @override
  String get metaExifNone => 'No embedded photo carries EXIF data.';

  @override
  String metaExifStrip(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Remove EXIF from $count photos', one: 'Remove EXIF from 1 photo');
    return '$_temp0';
  }

  @override
  String get metaExifStripSub => 'Camera model, GPS position and capture time. The photos are re-embedded without it; the file may grow.';

  @override
  String get metaVerifyTitle => 'Checked after cleaning';

  @override
  String editPageItems(int count) {
    return 'On this page ($count)';
  }

  @override
  String get editPageItemsNone => 'Nothing added on this page yet.';

  @override
  String get editPageItemsTip => 'Items on this page';

  @override
  String get annFlattenOnSave => 'Flatten annotations on save';

  @override
  String get annFlattenOnSaveSub => 'Burns them into the page: they can\'t be edited or removed afterwards.';

  @override
  String get editUseRedact => 'Use Redact';

  @override
  String get editCoverColor => 'Cover color';

  @override
  String get editSwapImage => 'Replace image';

  @override
  String get editImageAspectHint => 'Corner handles keep the proportions.';

  @override
  String get coverWhite => 'White';

  @override
  String get coverPaper => 'Paper';

  @override
  String get coverGray => 'Light gray';

  @override
  String get coverBlack => 'Black';

  @override
  String get linkCantOpen => 'This link can\'t be opened on this phone.';

  @override
  String linkPageLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count links on this page', one: '1 link on this page', zero: 'No links on this page');
    return '$_temp0';
  }

  @override
  String get linkVisibleFrame => 'Visible frame';

  @override
  String get linkNew => 'New';

  @override
  String get linkEdited => 'Edited';

  @override
  String get linkExisting => 'Already in the PDF';

  @override
  String get linkTest => 'Test link';

  @override
  String get duplexOrderTitle => 'How did you turn the stack over?';

  @override
  String get duplexOrderBody => 'The backs are put after their fronts automatically. Pick how the stack was turned so they land on the right sheets.';

  @override
  String get duplexSameOrder => 'Same order';

  @override
  String get duplexSameOrderSub => 'Flipped like a book page: sheet 1 is on top, backs come 2, 4, 6…';

  @override
  String get duplexReverseOrder => 'Reverse order';

  @override
  String get duplexReverseOrderSub => 'Turned end over end: the last sheet is on top, backs come …6, 4, 2.';

  @override
  String get duplexReviewHint => 'Fronts and backs are interleaved. Pages in the wrong order?';

  @override
  String get duplexFixOrder => 'Reverse backs';

  @override
  String get duplexFixed => 'The backs were put in the other order.';

  @override
  String get scanSpeedCareful => 'Careful';

  @override
  String get scanSpeedBalanced => 'Balanced';

  @override
  String get scanSpeedFast => 'Fast';

  @override
  String get scanIdCard => 'ID card • 2 sides';

  @override
  String get scanIdPassport => 'Passport page';

  @override
  String get aiSearchAll => 'Search all PDFs';

  @override
  String get aiSearchAllHint => 'Word or phrase';

  @override
  String get aiSearchAllAction => 'Search';

  @override
  String get aiCompareDocs => 'Compare documents';

  @override
  String get aiConflicts => 'Find conflicts';

  @override
  String get aiCommonPoints => 'Common points';

  @override
  String get aiPromptCompare => 'Compare these documents: list their main similarities and differences, citing the document and page for each point.';

  @override
  String get aiPromptConflicts =>
      'Where do these documents contradict or differ from each other? Compare obligations, liability limits, amounts, dates and deadlines, and say which document says what.';

  @override
  String get aiPromptCommon => 'What do these documents have in common? List the shared points with document and page references.';

  @override
  String get aiCorpusTitle => 'Documents in this chat';

  @override
  String aiCorpusMeta(int docs, int pages) {
    String _temp0 = intl.Intl.pluralLogic(docs, locale: localeName, other: '$docs PDFs • $pages pages', one: '1 PDF • $pages pages');
    return '$_temp0';
  }

  @override
  String get aiAddPdf => 'Add a PDF';

  @override
  String get hfMarginTight => 'Tight';

  @override
  String get hfMarginStandard => 'Standard';

  @override
  String get hfMarginSpacious => 'Spacious';

  @override
  String get hfDividerHeader => 'Line under the header';

  @override
  String get hfDividerFooter => 'Line above the footer';

  @override
  String get hfDividerSub => 'A thin rule in the text color, on every page that gets a header or footer';

  @override
  String get hfDateFormat => 'Date format';

  @override
  String get pnTypeface => 'Typeface';

  @override
  String get pnMargin => 'Distance from edge';

  @override
  String get p2iJpgSub => 'Smaller files, best for photos and sharing';

  @override
  String get p2iPngSub => 'Lossless, sharp text and line art';

  @override
  String get p2iScreenSub => 'Phones and screens, smallest files';

  @override
  String get p2iStandardSub => 'Clear on any screen, balanced size';

  @override
  String get p2iPrintSub => 'Print quality, large files';

  @override
  String get p2iGray => 'Grayscale';

  @override
  String get p2iGraySub => 'Black and white images, smaller files';

  @override
  String get p2iTapHint => 'Or tap the pages below';

  @override
  String get p2iDestination => 'Destination';

  @override
  String get p2iDestinationSub => 'Also in the PDF NOVA library. Tap to change the folder';

  @override
  String get convertPageScope => 'Pages to convert';

  @override
  String get convertEngine => 'Conversion engine';

  @override
  String get convertEngineLocalSub => 'On this phone, nothing is uploaded. Scanned pages go through on-device OCR';

  @override
  String get convertEngineLocalNone => 'Not available on this device for this format';

  @override
  String get convertEngineCloudSub => 'Better layout fidelity. The file is uploaded after your consent';

  @override
  String get convertEngineCloudNone => 'PDF NOVA Cloud is not configured in this build';

  @override
  String get ocrSource => 'Source';

  @override
  String get ocrPhotos => 'Photos';

  @override
  String get ocrPhotosSub => 'Pick JPG or PNG images to read instead';

  @override
  String ocrPhotosPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count photos selected. Tap to change', one: '1 photo selected. Tap to change');
    return '$_temp0';
  }

  @override
  String ocrPhotoN(int n) {
    return 'Photo $n';
  }

  @override
  String ocrTextStats(int words, int parts) {
    String _temp0 = intl.Intl.pluralLogic(parts, locale: localeName, other: '$parts pages', one: '1 page');
    return '$words words from $_temp0';
  }

  @override
  String get ocrSearchHint => 'Search the recognized text';

  @override
  String ocrMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count matches', one: '1 match', zero: 'No matches');
    return '$_temp0';
  }

  @override
  String get aiTasksWithDeadline => 'With deadline';

  @override
  String get aiTasksWithAmount => 'With amount';

  @override
  String get aiTasksUnassigned => 'No owner';

  @override
  String get aiTasksExportCsv => 'Export CSV';

  @override
  String aiTasksExportCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Add $count dates to calendar (.ics)', one: 'Add 1 date to calendar (.ics)', zero: 'Calendar (.ics): no dates');
    return '$_temp0';
  }

  @override
  String get aiTasksFileName => 'Tasks';

  @override
  String get aiTaskTask => 'Task';

  @override
  String get aiSourcePages => 'Source pages';

  @override
  String get aiSaveAsPdf => 'Save as PDF';

  @override
  String get aiSummaryFileName => 'Summary';

  @override
  String studyAllDocs(int count) {
    return '$count documents';
  }

  @override
  String get studyAddPdf => 'Add PDF';

  @override
  String get studyAskAcross => 'Ask across these';

  @override
  String get studyAskDoc => 'Ask this PDF';

  @override
  String get aiStudyThese => 'Study & quiz';

  @override
  String get readingPrefs => 'Reading Preferences';

  @override
  String get readingPaper => 'Paper Palette';

  @override
  String get readingDay => 'Day';

  @override
  String get readingSepia => 'Sepia';

  @override
  String get readingDusk => 'Dusk';

  @override
  String get readingOled => 'OLED';

  @override
  String get readingReflow => 'Clean reflow text';

  @override
  String get readingReflowSub => 'Shows the page\'s text sized for your screen. The PDF itself is not changed';

  @override
  String get readingTextSize => 'Text size';

  @override
  String get readingLineSpacing => 'Line spacing';

  @override
  String get readingNoText => 'No text on this page (it may be a scan). Turn off reflow to see the original page.';

  @override
  String get translateScopePages => 'Pages';

  @override
  String get translateOutputText => 'This is translated text, not a translated copy of the PDF.';

  @override
  String get editFont => 'Font';

  @override
  String get editStyle => 'Style';

  @override
  String get editChangeText => 'Edit text';

  @override
  String get toolCreatePdf => 'Create PDF';

  @override
  String get toolCreatePdfSub => 'Professional PDFs from ready-made templates';

  @override
  String get settingsBackground => 'Background';

  @override
  String get settingsBackgroundSub => 'App screens only, not documents';

  @override
  String get bgStandard => 'Default';

  @override
  String get bgLavender => 'Lavender';

  @override
  String get bgMist => 'Mist blue';

  @override
  String get bgPearl => 'Pearl';

  @override
  String get bgLinen => 'Linen';

  @override
  String get bgBlush => 'Blush';

  @override
  String get bgGradient => 'Twilight';

  @override
  String get tplTitle => 'Document templates';

  @override
  String get tplAllTemplates => 'All templates';

  @override
  String get tplSubtitle => 'Print-ready designs you fill in and export as PDF.';

  @override
  String get tplSearchHint => 'Search CVs, invoices, letters…';

  @override
  String get tplFreeFilter => 'Free';

  @override
  String get tplFree => 'FREE';

  @override
  String get tplNoResults => 'No templates found';

  @override
  String get tplNoResultsBody => 'Try another word or browse all categories.';

  @override
  String get tplResetFilters => 'Reset filters';

  @override
  String get tplBlank => 'Blank document';

  @override
  String get tplBlankSub => 'Start from empty text instead of a template';

  @override
  String get tplProTitle => 'Pro template';

  @override
  String get tplProBody => 'This design is part of PDF NOVA Pro. Free templates stay available in every category.';

  @override
  String get tplUpgrade => 'Upgrade to Pro';

  @override
  String get tplFormatA4 => 'A4 · vector PDF';

  @override
  String tplEditableFields(int count) {
    return '$count editable fields';
  }

  @override
  String get tplSampleNote => 'The preview shows sample content. You replace it field by field in the next step.';

  @override
  String get tplUse => 'Use template';

  @override
  String get tplProIncluded => 'Included with PDF NOVA Pro';

  @override
  String get tplExport => 'Export PDF';

  @override
  String get tplHidePreview => 'Hide preview';

  @override
  String get tplShowPreview => 'Show preview';

  @override
  String get tplHintList => 'One item per line';

  @override
  String get tplHintRows => 'One line each: Description | Qty | Price';

  @override
  String get tplHintFigures => 'One line each: Label | Value';

  @override
  String get tplHintEntries => 'Blank line between entries; the first line of each is its heading';

  @override
  String get tplCatCv => 'CV / Resume';

  @override
  String get tplCatBusiness => 'Business';

  @override
  String get tplCatInvoice => 'Invoice';

  @override
  String get tplCatLetter => 'Letter';

  @override
  String get tplCatPlanner => 'Planner';

  @override
  String get tplCatReport => 'Report';

  @override
  String get tplCatForms => 'Forms';

  @override
  String get tplCatEducation => 'Education';

  @override
  String get tplCatPersonal => 'Personal';

  @override
  String get tplCatChecklist => 'Checklist';

  @override
  String get tplInvoiceWord => 'INVOICE';

  @override
  String get tplDescription => 'Description';

  @override
  String get tplQty => 'Qty';

  @override
  String get tplPrice => 'Price';

  @override
  String get tplAmount => 'Amount';

  @override
  String get tplSubtotal => 'Subtotal';

  @override
  String get tplTax => 'Tax';

  @override
  String get tplTotal => 'Total balance';

  @override
  String get tplPreparedFor => 'Prepared for';

  @override
  String get filesCloudDrives => 'Cloud drives';

  @override
  String get cloudManage => 'Manage';

  @override
  String get cloudTitle => 'Cloud storage';

  @override
  String get cloudSubGoogle => 'Personal & Workspace files';

  @override
  String get cloudSubDropbox => 'Folders & shared links';

  @override
  String get cloudSubOneDrive => 'Personal & Microsoft 365';

  @override
  String get cloudSubSharePoint => 'Team libraries';

  @override
  String get cloudProTitle => 'Cloud drives are Pro';

  @override
  String get cloudProBody => 'Open and save PDFs in Google Drive, Dropbox, OneDrive and SharePoint with PDF NOVA Pro. Your local library stays free.';

  @override
  String get cloudNotConfigured => 'Configuration required';

  @override
  String cloudNotConfiguredBody(String drive) {
    return 'This build of PDF NOVA has no $drive sign-in set up, so it can’t connect. Nothing was sent anywhere; your files stay on this device.';
  }

  @override
  String cloudConnected(String drive, String account) {
    return '$drive connected: $account';
  }

  @override
  String get cloudConnect => 'Connect';

  @override
  String get cloudHeroTitle => 'Open and save anywhere';

  @override
  String get cloudHeroBody => 'Browse your drives, open PDFs and save results back, without downloading by hand.';

  @override
  String get cloudProviders => 'Cloud providers';

  @override
  String get cloudLocalFirst => 'Local first';

  @override
  String get cloudLocalFirstBody => 'Your library stays on this device. A drive is only used for the files you pick.';

  @override
  String get tplFieldName => 'Full name';

  @override
  String get tplFieldJobTitle => 'Job title';

  @override
  String get tplFieldEmail => 'Email';

  @override
  String get tplFieldPhone => 'Phone';

  @override
  String get tplFieldLocation => 'Location';

  @override
  String get tplFieldSummary => 'Summary';

  @override
  String get tplFieldExperience => 'Experience';

  @override
  String get tplFieldEducation => 'Education';

  @override
  String get tplFieldSkills => 'Skills';

  @override
  String get tplFieldLanguages => 'Languages';

  @override
  String get tplFieldTitle => 'Title';

  @override
  String get tplFieldCompany => 'Company';

  @override
  String get tplFieldClient => 'Client';

  @override
  String get tplFieldDate => 'Date';

  @override
  String get tplFieldOverview => 'Overview';

  @override
  String get tplFieldScope => 'Scope of work';

  @override
  String get tplFieldPricing => 'Pricing';

  @override
  String get tplFieldCurrency => 'Currency symbol';

  @override
  String get tplFieldTerms => 'Terms';

  @override
  String get tplFieldContact => 'Contact';

  @override
  String get tplFieldFrom => 'From';

  @override
  String get tplFieldBillTo => 'Bill to';

  @override
  String get tplFieldInvoiceNo => 'Invoice number';

  @override
  String get tplFieldDueDate => 'Due date';

  @override
  String get tplFieldItems => 'Items';

  @override
  String get tplFieldTaxRate => 'Tax rate (%)';

  @override
  String get tplFieldNotes => 'Notes';

  @override
  String get tplFieldTo => 'To';

  @override
  String get tplFieldSubject => 'Subject';

  @override
  String get tplFieldBody => 'Letter';

  @override
  String get tplFieldClosing => 'Closing';

  @override
  String get tplFieldSignature => 'Signature';

  @override
  String get tplFieldPeriod => 'Period';

  @override
  String get tplFieldGoals => 'Goals';

  @override
  String get tplFieldTasks => 'Tasks';

  @override
  String get tplFieldSubtitle => 'Subtitle';

  @override
  String get tplFieldAuthor => 'Author';

  @override
  String get tplFieldFigures => 'Key figures';

  @override
  String get tplFieldConclusion => 'Conclusion';

  @override
  String get tplFieldOrganization => 'Organization';

  @override
  String get tplFieldIntro => 'Instructions';

  @override
  String get tplFieldFormFields => 'Form fields';

  @override
  String get tplFieldConsent => 'Consent';

  @override
  String get tplFieldCourse => 'Subject (course)';

  @override
  String get tplFieldGrade => 'Class / grade';

  @override
  String get tplFieldTeacher => 'Teacher';

  @override
  String get tplFieldObjectives => 'Objectives';

  @override
  String get tplFieldQuestions => 'Questions';

  @override
  String get tplFieldHighlights => 'Highlights';

  @override
  String get tplFieldOwner => 'Owner';

  @override
  String get tplFieldChecklist => 'Checklist items';

  @override
  String get tplFieldProfile => 'Profile';

  @override
  String get settingsSecCloud => 'Cloud Drives & Sync';

  @override
  String get settingsCloudDrives => 'Connected Cloud Drives';

  @override
  String settingsDrivesConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count connected', one: '1 connected', zero: 'None connected');
    return '$_temp0';
  }

  @override
  String settingsLibraryUsage(String size, String free) {
    return 'Library $size · $free free on this device';
  }

  @override
  String get settingsSecSecurity => 'Security & Privacy';

  @override
  String get settingsLocalFirstBadge => 'Local-First';

  @override
  String get settingsOnDeviceOcr => 'On-device OCR';

  @override
  String get settingsPageFormat => 'Default Page Format';

  @override
  String get settingsPageFormatSub => 'Page size of PDFs you create';

  @override
  String get settingsPageA4 => 'ISO A4 (210×297 mm)';

  @override
  String get settingsPageLetter => 'US Letter (8.5×11 in)';

  @override
  String get settingsCompressionSub => 'Starting level of the Compress tool';

  @override
  String get settingsSecSupport => 'Support';

  @override
  String get settingsHelpSub => 'Guides and frequently asked questions';

  @override
  String get settingsQaBuild => 'QA build · Pro unlocked';

  @override
  String get settingsStatLocal => 'Local';

  @override
  String get settingsStatCloudMode => 'Cloud';

  @override
  String get settingsStatProcessing => 'Processing';

  @override
  String get toolsAllTools => 'All Tools';

  @override
  String get toolsNoResultsBody => 'No tool matches your search. Try “compress”, “merge” or “scan”.';

  @override
  String get toolsViewAll => 'View all tools';

  @override
  String get toolsSuggestTitle => 'Can’t find a tool?';

  @override
  String get toolsSuggestBody => 'Tell us which tool or workflow you need.';

  @override
  String get toolsSuggest => 'Suggest';

  @override
  String get findRegexInvalid => 'Invalid regular expression';

  @override
  String get findSearchParams => 'Search parameters';

  @override
  String get findRegex => 'Regex pattern';

  @override
  String get findIncludeComments => 'Include comments';

  @override
  String get findCurrentOriginal => 'Current: Original';

  @override
  String get findCurrentReplaced => 'Current: Replaced';

  @override
  String get replaceBatch => 'Batch process';

  @override
  String get replaceRecommended => 'Recommended';

  @override
  String get findBackupTitle => 'Save as a new copy';

  @override
  String findCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count matches in comments', one: '1 match in comments');
    return '$_temp0';
  }

  @override
  String get findReviewEach => 'Review each';

  @override
  String get findIndexed => 'Indexed';

  @override
  String get woStudio => 'Whiteout studio';

  @override
  String get woApply => 'Apply whiteout & save';

  @override
  String get woLayerOnly => 'Visual whiteout layer only';

  @override
  String get woLayerBody => 'Masks cover content on screen and in print, but the text and data underneath are not removed.';

  @override
  String get woSwitchRedact => 'Switch to secure redaction';

  @override
  String get woVector => 'Vector';

  @override
  String get woScan => 'Scan';

  @override
  String get woShowMasks => 'Show masks';

  @override
  String get woHideMasks => 'Hide masks to compare';

  @override
  String get woMaskingStyle => 'Masking style';

  @override
  String get woDragToDraw => 'Drag on the page to draw';

  @override
  String get woBox => 'Box mask';

  @override
  String get woStrip => 'Text strip';

  @override
  String get woFreeform => 'Freeform erase';

  @override
  String get woSurface => 'Mask surface match';

  @override
  String get woSampled => 'Sampled';

  @override
  String get woEyedropper => 'Sample the page colour';

  @override
  String get woGrain => 'Match paper grain / scan texture';

  @override
  String get woGrainSub => 'Adds fine noise so the mask blends into scans';

  @override
  String get woFeather => 'Edge softness / feather';

  @override
  String woActive(int count) {
    return 'Active masks on page ($count)';
  }

  @override
  String get woNewMask => 'New mask';

  @override
  String get woSelected => 'Selected';

  @override
  String get woShowMask => 'Show mask';

  @override
  String get woHideMask => 'Hide mask (not applied)';

  @override
  String get woNoMasks => 'No masks on this page yet. Drag on the page or add a new mask.';

  @override
  String get woZoomIn => 'Zoom in';

  @override
  String get woZoomOut => 'Zoom out';

  @override
  String get woZoomFit => 'Fit page';

  @override
  String get annAddNote => 'Add a note to this highlight';

  @override
  String get annCallout => 'Callout';

  @override
  String get annColAmber => 'Amber';

  @override
  String get annColCoral => 'Coral pink';

  @override
  String get annColGreen => 'Green';

  @override
  String get annColIndigo => 'Indigo';

  @override
  String get annColInk => 'Ink black';

  @override
  String get annColLavender => 'Lavender';

  @override
  String get annColMint => 'Mint green';

  @override
  String get annColRed => 'Red';

  @override
  String get annColSky => 'Sky blue';

  @override
  String get annColYellow => 'Fluorescent yellow';

  @override
  String get annCustomColor => 'Custom colour';

  @override
  String get annErase => 'Erase';

  @override
  String get annEraseHint => 'Tap or drag over an annotation to remove it. Undo brings it back.';

  @override
  String get annFilterAll => 'All';

  @override
  String get annFilterMarks => 'Marks';

  @override
  String get annFilterNotes => 'Notes';

  @override
  String get annFlattenSave => 'Flatten & save annotations';

  @override
  String get annMultiply => 'Multiply text mode';

  @override
  String get annMultiplySub => 'Marker strokes let the text underneath show through cleanly';

  @override
  String get annPalm => 'Palm rejection';

  @override
  String get annPalmSub => 'Once a stylus touches the page, only the stylus draws; fingers scroll and zoom';

  @override
  String get annSave => 'Save annotations';

  @override
  String get annShapes => 'Shapes';

  @override
  String get annStraighten => 'Auto-straighten shapes';

  @override
  String get annStraightenSub => 'Snaps hand-drawn boxes, circles and lines to geometry';

  @override
  String get annStrokeWidth => 'Stroke width';

  @override
  String get annWidthBold => 'Bold line';

  @override
  String get annWidthFine => 'Fine line';

  @override
  String get annWidthHair => 'Hairline';

  @override
  String get annWidthStd => 'Standard line';

  @override
  String annColorOf(String tool) {
    return '$tool colour';
  }

  @override
  String annOnPage(int count, int page) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count annotations on page $page', one: '1 annotation on page $page');
    return '$_temp0';
  }

  @override
  String get imgCrop => 'Crop';

  @override
  String imgZoom(int percent) {
    return 'Zoom: $percent%';
  }

  @override
  String get imgResetView => 'Reset view';

  @override
  String get imgStudio => 'Add image studio';

  @override
  String get imgEmbed => 'Flatten & embed image';

  @override
  String get imgDiscard => 'Discard';

  @override
  String get imgDiscardTitle => 'Discard the pictures?';

  @override
  String get imgDiscardBody => 'The pictures you placed will be removed. The PDF is not changed.';

  @override
  String imgActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images active', one: '1 image active', zero: 'No image on this page');
    return '$_temp0';
  }

  @override
  String get imgSnapOn => 'Snapping on';

  @override
  String get imgSnapOff => 'Snapping off';

  @override
  String get imgTapToEdit => 'Tap a picture on the page to edit it.';

  @override
  String get imgSwap => 'Swap';

  @override
  String get imgCorners => 'Corner rounding';

  @override
  String get imgCircle => 'Circle';

  @override
  String get imgSquare => 'Square';

  @override
  String imgRounded(int points) {
    return '$points pt rounded';
  }

  @override
  String get imgBorder => 'Border & stroke';

  @override
  String get imgBorderNone => 'No border';

  @override
  String get imgBlend => 'Blend mode';

  @override
  String get imgBlendNormal => 'Normal';

  @override
  String get imgBlendMultiply => 'Multiply';

  @override
  String get imgBlendDarken => 'Darken';

  @override
  String get imgBlendScreen => 'Screen';

  @override
  String get imgBlendOverlay => 'Overlay';

  @override
  String get imgArrange => 'Arrangement & align';

  @override
  String get imgToFront => 'Bring to front';

  @override
  String get imgToBack => 'Send to back';

  @override
  String get imgAlignTop => 'Align top';

  @override
  String get imgAlignMiddle => 'Align middle';

  @override
  String get imgAlignBottom => 'Align bottom';

  @override
  String get imgCropReset => 'Whole picture';

  @override
  String get linkActive => 'Active';

  @override
  String get linkAppearance => 'Visual appearance in export';

  @override
  String get linkCanvas => 'Hotspot canvas & placement';

  @override
  String get linkConfig => 'Link configuration';

  @override
  String get linkConfigSub => 'Hotspot destination properties';

  @override
  String get linkDeselect => 'Deselect';

  @override
  String get linkDestType => 'Destination type';

  @override
  String get linkDiscardBody => 'New links are removed and edited links go back to how they were.';

  @override
  String get linkDiscardTitle => 'Discard link changes?';

  @override
  String get linkDrawNew => 'Draw new hotspot area';

  @override
  String get linkExternal => 'Open in external browser';

  @override
  String get linkExternalSub => 'Test web links in your browser app';

  @override
  String get linkHttps => 'HTTPS';

  @override
  String get linkInteractive => 'Interactive mode';

  @override
  String get linkInternalPage => 'Internal page';

  @override
  String get linkInvalid => 'Check the address';

  @override
  String get linkLookBox => 'Subtle box';

  @override
  String get linkLookInvisible => 'Invisible hotspot';

  @override
  String get linkLookLine => 'Subtle line';

  @override
  String get linkMoveDown => 'Move down';

  @override
  String get linkMoveUp => 'Move up';

  @override
  String get linkPageSub => 'Page jump';

  @override
  String get linkPresentation => 'Hotspot presentation';

  @override
  String get linkPulse => 'Push on touch';

  @override
  String get linkPulseSub => 'PDF readers show the link pressing in when tapped';

  @override
  String get linkReorder => 'Re-order';

  @override
  String get linkSelectHint => 'Select a link or draw an area on the page to choose where it leads.';

  @override
  String get linkTapToResize => 'Tap a box to move or resize it';

  @override
  String get linkTargetEmail => 'Email address';

  @override
  String get linkTargetPage => 'Destination page';

  @override
  String get linkTargetPhone => 'Phone number';

  @override
  String get linkTargetUrl => 'Target destination URL';

  @override
  String get linkValid => 'Valid address';

  @override
  String get linkWebSub => 'External site';

  @override
  String linkActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hyperlinks', one: '1 hyperlink', zero: 'No hyperlinks');
    return '$_temp0';
  }

  @override
  String linkJumpTo(int page) {
    return 'Jump to page $page';
  }

  @override
  String linkPageList(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Page $page hyperlinks ($count)', zero: 'Page $page hyperlinks');
    return '$_temp0';
  }

  @override
  String linksSaveEmbed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Save & embed $count changes', one: 'Save & embed 1 change', zero: 'Save & embed hyperlinks');
    return '$_temp0';
  }

  @override
  String get batchAssembly => 'Storage & assembly mode';

  @override
  String get batchAssemblyCompact => 'High compression archive';

  @override
  String get batchAssemblyCompactBadge => 'Web / email';

  @override
  String get batchAssemblyCompactSub => 'Smaller searchable PDF for sharing';

  @override
  String get batchAssemblyImages => 'Save as image stack';

  @override
  String get batchAssemblyImagesSub => 'One processed picture per page, no PDF';

  @override
  String get batchAssemblyPdf => 'Instant PDF assembly';

  @override
  String get batchAssemblyPdfBadge => 'Searchable';

  @override
  String get batchAssemblyPdfSub => 'Your scan-quality setting, OCR text layer';

  @override
  String get batchBlank => 'Blank sheet auto-discard';

  @override
  String get batchBlankSub => 'Empty separator pages are left out of the result';

  @override
  String get batchBurstOff => 'Auto burst off';

  @override
  String get batchBurstOn => 'Auto burst';

  @override
  String get batchEmpty => 'Captured pages appear here.';

  @override
  String get batchFeeder => 'Live feeder strip';

  @override
  String get batchHandsFreeOff => 'Hands-free off';

  @override
  String get batchHandsFreeOn => 'Hands-free auto burst on';

  @override
  String get batchHaptic => 'Page capture haptic pulse';

  @override
  String get batchHapticSub => 'A short vibration when a page is taken';

  @override
  String get batchHeader => 'Rapid auto-feeder & batch capture';

  @override
  String get batchPause => 'Pause';

  @override
  String get batchResume => 'Resume';

  @override
  String get batchSensitivity => 'How long a page must hold still';

  @override
  String get batchSound => 'Audio capture cue';

  @override
  String get batchSoundSub => 'A click sound for every page';

  @override
  String get batchTelemetry => 'Live telemetry';

  @override
  String get batchTrigger => 'Motion burst trigger';

  @override
  String get duplexAutoCollate => 'Auto-collate';

  @override
  String get duplexAutoShutter => 'Auto-shutter on stabilization';

  @override
  String get duplexAutoShutterSub => 'Takes the page once its edges settle';

  @override
  String get duplexBackToFronts => 'Back to fronts';

  @override
  String get duplexBacksCaps => 'Backs (evens)';

  @override
  String get duplexEngine => 'Auto-processing';

  @override
  String get duplexFeedOrder => 'Back stack feed order';

  @override
  String get duplexFeedOrderSub => 'How the stack was turned over decides the order of the backs.';

  @override
  String get duplexFronts => 'Fronts (odds)';

  @override
  String get duplexOrientationTip => 'Keep the paper facing the same way and turn the whole stack over once.';

  @override
  String get duplexOutput => 'Output';

  @override
  String get duplexPhase1 => 'Phase 1: Scanning fronts';

  @override
  String get duplexPhase1Done => 'Phase 1: Fronts completed';

  @override
  String get duplexPhase2 => 'Phase 2: Scanning backs';

  @override
  String get duplexPipeline => 'Live interleaving';

  @override
  String get duplexReorderInReview => 'Reorder';

  @override
  String get duplexRotateBacks => 'Auto-rotate upside-down backs';

  @override
  String get duplexRotateBacksSub => 'Turns the backs 180° (stack flipped top to bottom)';

  @override
  String get duplexSkipBlank => 'Blank page auto-skip';

  @override
  String get duplexSkipBlankSub => 'Drops the empty backs of one-sided sheets';

  @override
  String get duplexStrip => 'Collation strip';

  @override
  String get scanAuto => 'AUTO';

  @override
  String get scanAutoEdge => 'Auto-edge active';

  @override
  String get scanAutoOff => 'Auto-capture off';

  @override
  String get scanAutoOn => 'Auto-capture on';

  @override
  String get scanBookOnly => 'Book only';

  @override
  String get scanDeskew => 'De-skew & perspective';

  @override
  String get scanDeskewSub => 'Straightens angled shots from their 4 corners';

  @override
  String get scanEdgeActive => 'Edge detection active';

  @override
  String get scanLocalOnly => 'Processed on this device';

  @override
  String get scanOnDevice => 'On-device';

  @override
  String get scanOutputLayout => 'Output page layout';

  @override
  String get scanOutputProcessing => 'Output & auto-processing';

  @override
  String get scanPrintReady => 'Print-ready';

  @override
  String get scanReady => 'Ready';

  @override
  String get scanRetakeFront => 'Retake front';

  @override
  String get scanScanned => 'Scanned';

  @override
  String get scanScanning => 'Scanning…';

  @override
  String get scanSeparatePages => '2 separate pages';

  @override
  String get scanSeparatePagesSub => 'One side per page';

  @override
  String get scanSide1 => 'Side 1 • Front';

  @override
  String get scanSide2 => 'Side 2 • Back';

  @override
  String get scanSingleSheet => 'Single sheet';

  @override
  String get scanSingleSheetSub => 'Front & back at true card size';

  @override
  String get scanSpine => 'Spine & page-curl flattening';

  @override
  String get scanSpineSub => 'Straightens curved lines near the binding';

  @override
  String get scanStabilized => 'Stabilized capture';

  @override
  String get scanStudio => 'Scan studio';

  @override
  String get scanTabBook => 'Book spread';

  @override
  String get scanTabIdCard => 'ID card (2 sides)';

  @override
  String get scanTabPassport => 'Passport';

  @override
  String get scanTipBook => 'Press the book flat with your fingertips at the edges; both pages are split at the gutter.';

  @override
  String get scanTipId => 'Hold the phone 20–30 cm away on a dark surface and tilt slightly to avoid reflections on the laminate.';

  @override
  String get scanTipReceipt => 'Smooth long receipts flat and fill the frame; faded thermal paper reads best without flash.';

  @override
  String get scanTipTitle => 'Need crisp text?';

  @override
  String get scanTwoPagesSub => 'Each photo of an open book becomes two pages';

  @override
  String get scanWaiting => 'Waiting';

  @override
  String batchAcquired(int page) {
    return 'Page $page acquired';
  }

  @override
  String batchCached(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages captured', one: '1 page captured', zero: 'No pages yet');
    return '$_temp0';
  }

  @override
  String batchFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Finish & process $count pages', one: 'Finish & process 1 page', zero: 'Finish & process');
    return '$_temp0';
  }

  @override
  String batchItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count items', one: '1 item');
    return '$_temp0';
  }

  @override
  String batchRate(String seconds, int ppm) {
    return '$seconds s / sheet • $ppm PPM';
  }

  @override
  String duplexBacksSub(String list) {
    return 'Backs: pages $list';
  }

  @override
  String duplexCollate(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Collate $count-page PDF', one: 'Collate 1-page PDF', zero: 'Collate PDF');
    return '$_temp0';
  }

  @override
  String duplexCollated(int percent) {
    return '$percent% collated';
  }

  @override
  String duplexFrontsSub(String list) {
    return 'Fronts: pages $list';
  }

  @override
  String duplexOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String duplexRetakeN(int page) {
    return 'Retake $page';
  }

  @override
  String duplexScannedCount(int count) {
    return '$count scanned';
  }

  @override
  String duplexSheets(int sheets, int pages) {
    return 'Sheets: $sheets • Pages: $pages';
  }

  @override
  String duplexStitched(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages stitched', one: '1 page stitched');
    return '$_temp0';
  }

  @override
  String scanConfidence(int percent) {
    return 'Edges $percent%';
  }

  @override
  String scanPagesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages scanned', one: '1 page scanned', zero: 'No pages yet');
    return '$_temp0';
  }

  @override
  String scanReviewCombine(int done) {
    return 'Review & combine ($done/2 done)';
  }

  @override
  String get duplexStartBacks => 'Fronts done: scan the backs';

  @override
  String get metaAudit => 'Generate audit log (.json, SHA-256)';

  @override
  String get metaDiff => 'Object dictionary diff';

  @override
  String get metaDiffHeader => 'Document properties after cleaning';

  @override
  String get metaExifPhotos => 'Photos with camera data';

  @override
  String get metaExposureHigh => 'High exposure';

  @override
  String get metaExposureLow => 'Low exposure';

  @override
  String get metaFieldControls => 'Detected items & field controls';

  @override
  String get metaGroupDevice => 'Software traces';

  @override
  String get metaGroupExif => 'Photo geotags & EXIF';

  @override
  String get metaGroupIdentity => 'Author & description';

  @override
  String get metaGroupTimes => 'Timestamps';

  @override
  String get metaHideDiff => 'Hide';

  @override
  String get metaLevel => 'Sanitization level';

  @override
  String get metaLocal => 'Cleaned on this device. Nothing is uploaded.';

  @override
  String get metaPreserve => 'The original stays untouched (the clean PDF is saved as a new copy)';

  @override
  String get metaPresetComplete => 'Complete removal';

  @override
  String get metaPresetCompleteSub => 'Clears every property and photo EXIF; the creation date is reset to 1970-01-01.';

  @override
  String get metaPresetLegal => 'Court filing';

  @override
  String get metaPresetLegalBadge => 'Keeps title';

  @override
  String get metaPresetLegalSub => 'Keeps title and subject; removes author, software, keywords, dates and EXIF.';

  @override
  String get metaPresetSelective => 'Selective';

  @override
  String get metaPresetSelectiveSub => 'Keeps title and author; removes software traces, keywords, dates and EXIF.';

  @override
  String get metaShowDiff => 'Show';

  @override
  String get metaSpoof => 'Spoof';

  @override
  String get metaSpoofBody => 'Instead of emptying it, the property gets this neutral value.';

  @override
  String get metaSpoofClear => 'Remove instead';

  @override
  String get metaSpoofHint => 'e.g. Document';

  @override
  String get metaSpoofHintAuthor => 'e.g. Anonymous';

  @override
  String get metaWipeAll => 'Wipe all hidden metadata (1 tap)';

  @override
  String metaApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Apply $count changes', one: 'Apply 1 change', zero: 'Apply changes');
    return '$_temp0';
  }

  @override
  String metaExposure(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count items found', one: '1 item found');
    return '$level • $_temp0';
  }

  @override
  String metaPresetCount(int count) {
    return '$count presets';
  }

  @override
  String metaSelectedOf(int selected, int total) {
    return '$selected / $total selected';
  }

  @override
  String metaSpoofTitle(String field) {
    return 'Replace $field';
  }

  @override
  String get recolorApplyTo => 'Apply to:';

  @override
  String get recolorBleed => 'Show-through removal';

  @override
  String get recolorBleedSub => 'Whitens faint ghosting from the back of the sheet (double-sided scans).';

  @override
  String get recolorChangeFile => 'Choose another document';

  @override
  String get recolorColorBlind => 'Colour-blind optimized';

  @override
  String get recolorColorBlindSub => 'Other luminance weights so red and green chart markers don’t turn into the same gray.';

  @override
  String get recolorColour => 'Colour';

  @override
  String get recolorDarkerEnd => 'Darker (bold ink)';

  @override
  String get recolorDither => 'Halftone dither';

  @override
  String get recolorDitherSub => 'Keeps photo midtones as fine dots in pure black and white, for thermal printers and fax.';

  @override
  String get recolorEstSize => 'Est. file size';

  @override
  String get recolorFit => 'Fit';

  @override
  String get recolorFromColour => 'from colour';

  @override
  String get recolorGrayShort => 'Gray';

  @override
  String get recolorInk => 'Ink coverage';

  @override
  String get recolorInkSub => 'this page';

  @override
  String get recolorInvert => 'Invert (white on black)';

  @override
  String get recolorInvertSub => 'For night reading handouts';

  @override
  String get recolorLighterEnd => 'Lighter (keep paper clean)';

  @override
  String get recolorOneBit => '1-bit';

  @override
  String get recolorOriginal => 'Original';

  @override
  String get recolorProof => 'Proof preview';

  @override
  String get recolorStamps => 'Preserve stamp & seal darkness';

  @override
  String get recolorStampsSub => 'Keeps red and blue ink from washing out';

  @override
  String recolorAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'All pages (1–$count)', one: 'All pages (1)');
    return '$_temp0';
  }

  @override
  String recolorApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Convert $count pages', one: 'Convert 1 page');
    return '$_temp0';
  }

  @override
  String recolorBleedValue(int percent) {
    return '$percent% clean';
  }

  @override
  String recolorCurrentPage(int page) {
    return 'This page ($page)';
  }

  @override
  String recolorLarger(int percent) {
    return '+$percent% larger';
  }

  @override
  String recolorModesCount(int count) {
    return '$count modes';
  }

  @override
  String recolorOriginalInfo(String size) {
    return 'Original: colour • $size';
  }

  @override
  String recolorSaved(int percent) {
    return '−$percent% saved';
  }

  @override
  String get aiActions => 'Action items';

  @override
  String get aiActiveCorpus => 'Active corpus';

  @override
  String get aiAddToCalendar => 'Add to calendar';

  @override
  String get aiAllTasks => 'All tasks';

  @override
  String get aiAskCopilot => 'Ask Copilot';

  @override
  String get aiCopyText => 'Copy text';

  @override
  String get aiCrossDoc => 'Cross-doc synthesis';

  @override
  String get aiDirectRefs => 'Direct references:';

  @override
  String get aiDueToday => 'Due today';

  @override
  String get aiEngineCloud => 'PDF NOVA AI (cloud)';

  @override
  String get aiEngineCloudSub => 'Relevant passages are sent';

  @override
  String get aiEngineLocal => 'On-device engine';

  @override
  String get aiEngineLocalSub => 'Nothing leaves this device';

  @override
  String get aiExportCsvSub => 'Columns with owner, deadline, amount and page';

  @override
  String get aiExportIcal => 'Calendar file (.ics)';

  @override
  String get aiExportIntegrations => 'Export & integrations';

  @override
  String get aiExportNote => 'Export note';

  @override
  String get aiExtractionDone => 'Extraction complete';

  @override
  String get aiFigures => 'Financial figures';

  @override
  String get aiFilterUpcoming => 'Upcoming';

  @override
  String get aiFilterUrgent => 'Urgent / overdue';

  @override
  String get aiFollowUps => 'Suggested follow-ups';

  @override
  String get aiFooterCloud => 'PDF NOVA AI is on • only relevant passages are sent';

  @override
  String get aiFooterLocal => 'On-device search • nothing is uploaded';

  @override
  String get aiGroupDue => 'Due date';

  @override
  String get aiGroupOwner => 'Owner';

  @override
  String get aiGroupPage => 'Page';

  @override
  String get aiGroupedView => 'Sorted by';

  @override
  String get aiKeyDates => 'Critical dates & deadlines';

  @override
  String get aiLenBalanced => 'Balanced';

  @override
  String get aiLenConcise => 'Concise';

  @override
  String get aiLenDeep => 'Deep dive';

  @override
  String get aiModeBrief => 'Executive brief';

  @override
  String get aiModeBullets => 'Bullet points & actions';

  @override
  String get aiNoteFileName => 'Note';

  @override
  String get aiOverdue => 'Overdue';

  @override
  String get aiPin => 'Pin';

  @override
  String get aiPinned => 'Pinned';

  @override
  String get aiReadAloud => 'Read aloud';

  @override
  String get aiReading => 'Reading…';

  @override
  String get aiReady => 'Ready';

  @override
  String get aiRegenerate => 'Regenerate';

  @override
  String get aiRescan => 'Re-scan';

  @override
  String get aiSaveBrief => 'Save & export brief';

  @override
  String get aiShareList => 'Share the task list';

  @override
  String get aiShareListSub => 'As text to mail, chat or your task app';

  @override
  String get aiSummaryCaps => 'AI summary';

  @override
  String get aiSummaryCapsLocal => 'Extracted summary';

  @override
  String get aiSynthesisMode => 'Synthesis mode';

  @override
  String aiDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: 'In $days days', one: 'In 1 day');
    return '$_temp0';
  }

  @override
  String aiExportTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Export $count tasks (CSV)', one: 'Export 1 task (CSV)', zero: 'Export tasks (CSV)');
    return '$_temp0';
  }

  @override
  String aiFromDocs(int used, int total) {
    return 'From $used of $total documents';
  }

  @override
  String aiTookMs(int ms) {
    return '$ms ms';
  }

  @override
  String get cropAutoSnap => 'Auto-Snap';

  @override
  String get cropWorkspace => 'Workspace';

  @override
  String get cropPresets => 'Crop aspect presets';

  @override
  String get cropCustomRatio => 'Custom ratio';

  @override
  String get cropRatioWidth => 'Width';

  @override
  String get cropRatioHeight => 'Height';

  @override
  String get cropTrimHeaders => 'Trim headers / footers';

  @override
  String get cropLess => '1 mm less';

  @override
  String get cropMore => '1 mm more';

  @override
  String get cropScopeEngine => 'Scope & engine settings';

  @override
  String get cropCenter => 'Auto-centre the frame on the page';

  @override
  String get cropCenterSub => 'Keeps equal margins left / right and top / bottom';

  @override
  String get cropVector => 'Vector content preserved';

  @override
  String get cropVectorBadge => 'CropBox';

  @override
  String get resizeTagOriginal => 'Each page keeps its size';

  @override
  String get resizeTagA4 => 'Global print standard';

  @override
  String get resizeTagPoster => 'Posters & spreads';

  @override
  String get resizeTagPocket => 'Pocket & booklets';

  @override
  String get resizeTagJournal => 'Journals & manuals';

  @override
  String get resizeTagLetter => 'US standard';

  @override
  String get resizeTagLegal => 'Contracts & forms';

  @override
  String get resizeTagMemo => 'Memos & letters';

  @override
  String get resizeTagPlans => 'Drawings & plans';

  @override
  String get resizeSimulator => 'Target canvas simulator';

  @override
  String get resizeAspectShift => 'Aspect shift';

  @override
  String get resizeNoShift => 'None';

  @override
  String get resizeTargetSize => 'Target size';

  @override
  String get resizeScaleFactor => 'Scale factor';

  @override
  String get resizeTargetFormat => 'Target standard format';

  @override
  String get resizeFamilyIso => 'ISO standard';

  @override
  String get resizeFamilyNa => 'North America';

  @override
  String get resizeFamilyArch => 'Architectural';

  @override
  String get resizeZoom => 'Manual precision zoom';

  @override
  String get resizeZoomMin => '50% (shrink)';

  @override
  String get resizeZoomMax => '200% (expand)';

  @override
  String get resizeAnchor => 'Page anchor & alignment';

  @override
  String get resizeAnchorCenter => 'Centre-anchored';

  @override
  String get resizeAnchorCustom => 'Custom anchor';

  @override
  String get resizeAnchorMiddle => 'Middle';

  @override
  String get resizeAutoCenter => 'Auto-centre';

  @override
  String get resizeAutoCenterSub => 'Even space on every side';

  @override
  String get resizeMirror => 'Mirror gutter';

  @override
  String get resizeMirrorSub => 'Flips left / right on even pages';

  @override
  String get resizeVector => 'Vector quality protection';

  @override
  String resizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Resize $count pages', one: 'Resize 1 page');
    return '$_temp0';
  }

  @override
  String resizeCurrent(String size) {
    return 'Current: $size';
  }

  @override
  String blankChars(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count characters', one: '1 character', zero: 'no text');
    return '$_temp0';
  }

  @override
  String get blankMarked => 'Marked for deletion';

  @override
  String get blankTag => 'BLANK';

  @override
  String get blankInspect => 'Inspect';

  @override
  String blankSelectAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Auto-select all $count blank pages', one: 'Auto-select the blank page');
    return '$_temp0';
  }

  @override
  String get blankTolerance => 'Noise / bleed filter tolerance';

  @override
  String get blankTolMin => '0% (raw scan)';

  @override
  String get blankTolMid => '15% (optimal)';

  @override
  String get blankTolMax => '40% (heavy bleed)';

  @override
  String blankShowing(int shown, int total) {
    return 'Showing $shown of $total';
  }

  @override
  String get blankOnlyBlank => 'Blank only';

  @override
  String get blankAllPages => 'All pages';

  @override
  String get blankPagesCut => 'Pages cut';

  @override
  String blankCutOf(int removed, int total) {
    return '$removed of $total';
  }

  @override
  String get blankCleanTotal => 'Clean total';

  @override
  String get blankThreshold => 'Ink threshold';

  @override
  String get blankInkWord => 'ink';

  @override
  String get blankSafety => 'Data safety';

  @override
  String get blankSaveCopy => 'Save as a new clean copy';

  @override
  String get splitAddRange => 'Add new split range';

  @override
  String splitEditRange(int n) {
    return 'Edit range $n';
  }

  @override
  String get splitSuite => 'PDF operations';

  @override
  String get splitChoose => 'Choose pages';

  @override
  String get splitReady => 'Ready to split';

  @override
  String get splitHeadline => 'Split & segment the file';

  @override
  String get splitSub => 'Ranges, equal chunks, single pages or chapters; the pages are copied as they are, without recompression.';

  @override
  String get splitEveryNSub => 'Burst into equal chunks';

  @override
  String splitEveryPageSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count individual PDF files', one: '1 PDF file');
    return '$_temp0';
  }

  @override
  String get splitBookmarksSub => 'Split at chapter breaks';

  @override
  String get splitSelectedSub => 'One PDF with the pages you tap';

  @override
  String splitMapShowing(int shown, int total) {
    return '(showing $shown of $total)';
  }

  @override
  String splitExpand(int count) {
    return 'Expand $count';
  }

  @override
  String get splitCollapse => 'Collapse';

  @override
  String get splitTapToCut => 'Tap a page to start a new range there';

  @override
  String splitOutputs(int count) {
    return 'Configured output files ($count)';
  }

  @override
  String splitAllAllocated(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'All $count pages allocated', one: 'The page is allocated');
    return '$_temp0';
  }

  @override
  String splitAllocated(int used, int total) {
    return '$used of $total pages';
  }

  @override
  String get splitNaming => 'Dynamic file naming rule';

  @override
  String get splitTokenName => 'Name';

  @override
  String get splitTokenRange => 'Range';

  @override
  String get splitTokenDate => 'Date';

  @override
  String get splitZip => 'Create ZIP archive';

  @override
  String get splitZipSub => 'Package all split PDFs into a single file';

  @override
  String get splitLossless => 'Pages are copied as they are: no recompression, the original stays untouched.';

  @override
  String insertAfterN(int page) {
    return 'After P. $page';
  }

  @override
  String insertIndex(int index) {
    return 'At index $index';
  }

  @override
  String insertSelectedOf(int selected, int total) {
    return '$selected of $total pages selected for insertion';
  }

  @override
  String get insertChoose => 'Choose';

  @override
  String get insertChange => 'Change';

  @override
  String get insertBlankPage => 'Blank page';

  @override
  String get insertBlankSub => 'Plain, lined, grid';

  @override
  String get insertFromPdfTitle => 'From PDF';

  @override
  String get insertFromPdfSub => 'Pages of another file';

  @override
  String get insertCameraScan => 'Camera scan';

  @override
  String get insertCameraScanSub => 'Scan new pages';

  @override
  String get insertGallery => 'Photo gallery';

  @override
  String get insertTrack => 'Placement visual track';

  @override
  String get insertRules => 'Integration rules';

  @override
  String get insertConform => 'Auto-conform to the document’s page size';

  @override
  String get insertConformSub => 'Scales the incoming pages, proportions kept, onto the size of the page they follow';

  @override
  String get insertConformBlank => 'Blank pages already take the size of the page they follow';

  @override
  String get tplPreviewPdf => 'Preview PDF';

  @override
  String get tplCurrencyHint => 'Symbol or code, e.g. TND';

  @override
  String get tplPickDate => 'Pick a date';

  @override
  String get tplRowDescription => 'Description';

  @override
  String get tplRowLabel => 'Label';

  @override
  String get tplRowQty => 'Qty';

  @override
  String get tplRowRate => 'Rate';

  @override
  String get tplRowValue => 'Value';

  @override
  String get tplAddLine => 'Add line item';

  @override
  String get tplAddRow => 'Add row';

  @override
  String get tplUpdating => 'Updating';

  @override
  String get tplUpToDate => 'Up to date';

  @override
  String get tplMiniPreview => 'Mini preview';

  @override
  String get tplValid => 'Valid';

  @override
  String get tplEmpty => 'Empty';

  @override
  String get tplSecInfo => 'Document information';

  @override
  String get tplSecInfoSub => 'Titles, numbers and dates';

  @override
  String get tplSecPeople => 'Sender & recipient';

  @override
  String get tplSecPeopleSub => 'People, companies and contacts';

  @override
  String get tplSecTotals => 'Totals & instructions';

  @override
  String get tplSecTotalsSub => 'Calculated from the line items';

  @override
  String get tplSecContent => 'Content';

  @override
  String get tplSecContentSub => 'Text and lists';

  @override
  String get tplTaxRate => 'Tax';

  @override
  String tplRowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count items', one: '1 item');
    return '$_temp0';
  }

  @override
  String get organizeStudio => 'Organize & merge studio';

  @override
  String get organizeExtractSelected => 'Extract selected';

  @override
  String get organizeInserted => 'Inserted';

  @override
  String get organizeInsertPosition => 'Insert position';

  @override
  String get tocDetectNone => 'No headings found in the text of this PDF.';

  @override
  String get tocDetectNoNew => 'Every heading found is already in the outline.';

  @override
  String tocDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count headings added', one: '1 heading added');
    return '$_temp0';
  }

  @override
  String get tocReorder => 'Drag to reorder';

  @override
  String tocChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count chapters', one: '1 chapter', zero: 'No chapters');
    return '$_temp0';
  }

  @override
  String get tocOutlineShort => 'Outline';

  @override
  String get tocDetect => 'Auto-detect from headings';

  @override
  String get tocDetecting => 'Reading headings…';

  @override
  String get protectTitle => 'Protect Document';

  @override
  String protectStandard(String name) {
    return '$name Standard';
  }

  @override
  String protectChars(int count) {
    return '$count characters';
  }

  @override
  String protectEntropy(int bits) {
    return 'Entropy: $bits bits';
  }

  @override
  String get protectPrintNone => 'Not allowed';

  @override
  String get compareSide => 'Side-by-Side';

  @override
  String get compareHeat => 'Heatmap';

  @override
  String compareAddedN(int count) {
    return '$count Added';
  }

  @override
  String compareDeletedN(int count) {
    return '$count Deleted';
  }

  @override
  String compareReplacedN(int count) {
    return '$count Replaced';
  }

  @override
  String compareNextChange(int index, int total) {
    return 'Next Change ($index/$total)';
  }

  @override
  String get compareFilters => 'Inspection Filters';

  @override
  String get compareEngine => 'On-device word diff';

  @override
  String compareFilterAllN(int count) {
    return 'All Changes ($count)';
  }

  @override
  String compareFilterText(int count) {
    return 'Text Only ($count)';
  }

  @override
  String compareFilterLayout(int count) {
    return 'Layout ($count)';
  }

  @override
  String compareFilterMeta(int count) {
    return 'Metadata ($count)';
  }

  @override
  String get compareLayout => 'Page sizes';

  @override
  String get compareMetadata => 'Document properties';

  @override
  String get compareNoLayout => 'Every page has the same size in both files.';

  @override
  String get compareNoMeta => 'Title, author and the other properties match.';

  @override
  String get compareNoChangesPage => 'No changes on this page.';

  @override
  String get compareIgnoreFmt => 'Ignore whitespace & formatting';

  @override
  String get compareIgnoreFmtSub => 'Suppresses false line-break modifications';

  @override
  String get compareDistribution => 'Page Distribution Map';

  @override
  String compareCurrent(int page) {
    return 'Current: Page $page';
  }

  @override
  String get compareRemovedFrom => 'Removed from baseline';

  @override
  String get compareAddedIn => 'Added in revised';

  @override
  String get compareModified => 'Value modified';

  @override
  String get compareExportPdf => 'PDF report';

  @override
  String get compareExportTxt => 'Text summary';

  @override
  String get compareShare => 'Share diff report';

  @override
  String get receiptChangePage => 'Choose the page to read';

  @override
  String get receiptKind => 'Receipt & ledger';

  @override
  String receiptFirstPages(int count, int total) {
    return 'Pages 1–$count of $total';
  }

  @override
  String get receiptParserReady => 'On-device parser ready';

  @override
  String get receiptSourceText => 'Text layer';

  @override
  String get receiptSourceOcr => 'On-device OCR';

  @override
  String get receiptCategory => 'Category';

  @override
  String get receiptCatTravel => 'Travel & Lodging';

  @override
  String get receiptCatMeals => 'Meals & Dining';

  @override
  String get receiptCatFuel => 'Fuel & Transport';

  @override
  String get receiptCatOffice => 'Office & Software';

  @override
  String get receiptCatUtilities => 'Utilities & Telecom';

  @override
  String get receiptEditVendor => 'Edit vendor';

  @override
  String get receiptCompleteness => 'Extraction completeness';

  @override
  String get receiptLevelComplete => 'Complete';

  @override
  String get receiptLevelPartial => 'Partial — check it';

  @override
  String get receiptLevelLow => 'Low — type the missing fields';

  @override
  String get receiptItems => 'Itemized grid preview';

  @override
  String receiptItemsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count line items parsed. Tap any cell below to modify it.', one: '1 line item parsed. Tap any cell below to modify it.');
    return '$_temp0';
  }

  @override
  String get receiptNoItems => 'No item lines found. Add rows to itemise this receipt.';

  @override
  String get receiptColDesc => 'Item Description';

  @override
  String get receiptColQty => 'Qty';

  @override
  String get receiptColPrice => 'Price';

  @override
  String get receiptColAmount => 'Amount';

  @override
  String get receiptSubtotal => 'Calculated subtotal';

  @override
  String get receiptOutput => 'Output format & destination';

  @override
  String get receiptXlsxSub => 'Fields and items as sheets; amounts as number cells';

  @override
  String get receiptCsvSub => 'Plain text tables that open anywhere';

  @override
  String get receiptSheets => 'Google Sheets sync';

  @override
  String get receiptSheetsSub => 'Needs a linked Google account — not available in this version';

  @override
  String get receiptAttachImage => 'Attach receipt image';

  @override
  String get receiptAttachImageSub => 'Saves the page as a JPEG next to the table';

  @override
  String get receiptAutoFormat => 'Auto-format currencies & dates';

  @override
  String get receiptAutoFormatSub => 'Dates as YYYY-MM-DD, amounts as plain numbers';

  @override
  String tablesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tables found', one: '1 table found', zero: 'No tables found');
    return '$_temp0';
  }

  @override
  String get tablesDeleteRow => 'Delete row';

  @override
  String get redactUnmarkPage => 'Keep this page';

  @override
  String get redactTabPages => 'Pages';

  @override
  String get redactPagesHint => 'Tap a page number to blank the whole page; tap it again to keep it. Long-press to view it.';

  @override
  String get redactScanReady => 'Scan ready';

  @override
  String redactPiiFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count found', one: '1 found', zero: 'None found');
    return '$_temp0';
  }

  @override
  String redactPiiCount(String kind, int count) {
    return '$kind ($count)';
  }

  @override
  String get redactMarked => 'marked';

  @override
  String get redactFlatten => 'Flatten annotations & form fields';

  @override
  String get redactFlattenSub => 'Comments and fillable fields on the other pages become part of the page and can no longer be edited';

  @override
  String redactMarksTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count areas marked', one: '1 area marked', zero: 'nothing marked');
    return '$_temp0';
  }

  @override
  String get redactPermanent => 'Permanent removal';

  @override
  String get redactMode => 'Mode:';

  @override
  String get redactBlackout => 'Blackout';

  @override
  String get redactWhiteout => 'Whiteout';

  @override
  String get translateAcrossNeedTwo => 'Add at least one more PDF to compare documents.';

  @override
  String get translatePreview => 'Preview';

  @override
  String translatePagesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Translate $count pages', one: 'Translate 1 page');
    return '$_temp0';
  }

  @override
  String translateSourceDetectedName(String language) {
    return '$language (source detected)';
  }

  @override
  String get translateEngineReady => 'Cloud translation ready';

  @override
  String get translateEngineOff => 'Cloud translation off';

  @override
  String get translateEncrypted => 'Encrypted in transit';

  @override
  String get translateDirection => 'Language direction';

  @override
  String get translateAutoDetecting => 'Source detected automatically';

  @override
  String get translateAuto => 'Auto';

  @override
  String get translateSourceDetected => 'Source detected';

  @override
  String get translateSwap => 'Translate back into the source language';

  @override
  String get translateTargetLanguage => 'Target language';

  @override
  String get translateArchitecture => 'Processing';

  @override
  String get translateOnDevice => 'On-device model';

  @override
  String get translateOnDeviceSub => 'Private and offline: translated on this phone.';

  @override
  String get translateCloud => 'Cloud AI';

  @override
  String get translateCloudSub => 'More precise: translated by PDF NOVA\'s AI online.';

  @override
  String get translateHighPrecision => 'High precision';

  @override
  String get translateRegister => 'Domain & register';

  @override
  String get translateRegisterGeneral => 'General';

  @override
  String get translateRegisterLegal => 'Legal & contract';

  @override
  String get translateRegisterBusiness => 'Business formal';

  @override
  String get translateRegisterAcademic => 'Academic';

  @override
  String get translateRegisterTechnical => 'Technical spec';

  @override
  String get translateScope => 'Scope & output';

  @override
  String translatePagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages selected', one: '1 page selected');
    return '$_temp0';
  }

  @override
  String translateAllPagesN(int count) {
    return 'All pages (1–$count)';
  }

  @override
  String get translateCustomRange => 'Custom range';

  @override
  String get translateKeepLayout => 'Preserve exact layout';

  @override
  String get translateBilingual => 'Bilingual dual-column output';

  @override
  String get translateBilingualSub => 'The saved PDF puts each original paragraph next to its translation';

  @override
  String get translateLock => 'Glossary & entity lock';

  @override
  String get translateLockSub => 'Emails, links, amounts and the terms below are kept exactly as written';

  @override
  String get translateGlossaryHint => 'Brand names, people… (comma-separated)';

  @override
  String get translateLivePreview => 'Live preview';

  @override
  String get translateSourceParagraph => 'Source';

  @override
  String translateWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count words', one: '1 word');
    return '$_temp0';
  }

  @override
  String get translateListenSource => 'Listen to the original';

  @override
  String get translateListenTranslation => 'Listen to the translation';

  @override
  String get translatePreviewHint => 'Tap Preview to translate this page only.';

  @override
  String get translateAcrossSub => 'Questions answered across several documents';

  @override
  String get translateAddPdf => 'Add PDF';

  @override
  String get translateQueries => 'One-tap questions';

  @override
  String translateConflictsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compares obligations, amounts and deadlines across $count documents',
      one: 'Add another PDF, then compare obligations, amounts and deadlines',
    );
    return '$_temp0';
  }

  @override
  String get aiKeyConflicts => 'Summarize the conflict points between these documents';

  @override
  String get extractImagesReady => 'Ready';

  @override
  String get extractImagesStatFound => 'Found';

  @override
  String get extractImagesStatVolume => 'Total size';

  @override
  String get extractImagesStatQuality => 'Quality';

  @override
  String extractImagesAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images', one: '1 image');
    return '$_temp0';
  }

  @override
  String get extractImagesHighRes => 'High-res';

  @override
  String get extractImagesStandardRes => 'Standard';

  @override
  String get extractImagesLowRes => 'Low-res';

  @override
  String extractImagesAll(int count) {
    return 'All formats ($count)';
  }

  @override
  String extractImagesPhotos(int count) {
    return 'Photos · JPG ($count)';
  }

  @override
  String extractImagesGraphics(int count) {
    return 'Graphics · PNG ($count)';
  }

  @override
  String extractImagesLarge(int count) {
    return 'Large ≥ 1 MP ($count)';
  }

  @override
  String get extractImagesPreviewAll => 'Preview all';

  @override
  String get extractImagesLossless => 'Lossless quality';

  @override
  String get extractImagesReencoded => 'Re-encoded as JPG';

  @override
  String get extractImagesAllPng => 'All PNG';

  @override
  String get extractImagesAllJpg => 'All JPG';

  @override
  String get extractImagesPackaging => 'Packaging';

  @override
  String get extractImagesZip => 'Single ZIP archive';

  @override
  String get extractImagesZipSub => 'One file, easy to share or send to a cloud drive';

  @override
  String get extractImagesSeparate => 'Separate image files';

  @override
  String get extractImagesSeparateSub => 'Each image saved on its own in your library and save folder';

  @override
  String get designApplyWatermark => 'Apply watermark';

  @override
  String get designApplyNumbers => 'Apply numbers';

  @override
  String get designBurnIn => 'Burn in & save';

  @override
  String get designPreviewAll => 'Preview all';

  @override
  String get designNotInScope => 'Not in scope';

  @override
  String get designThisPage => 'This page';

  @override
  String designPagesThrough(int count) {
    return 'Pages 1 through $count';
  }

  @override
  String get designStartsAtTwo => 'Starts at page 2';

  @override
  String get designFirstOnlySub => 'The title page only';

  @override
  String get designRangeExample => 'e.g. 1-4, 8, 12-18';

  @override
  String get designWatermarkType => 'Watermark type';

  @override
  String get designTextStamp => 'Text stamp';

  @override
  String get designLogoImage => 'Logo / image';

  @override
  String get designScale => 'Scale & coverage';

  @override
  String get designWatermarkContent => 'Watermark content';

  @override
  String get designCustom => 'Custom';

  @override
  String get designAppearance => 'Appearance & geometry';

  @override
  String get designLiveSynced => 'Live preview';

  @override
  String get designPalette => 'Palette accent';

  @override
  String get designOpacityDensity => 'Opacity density';

  @override
  String get designDiagonal45 => 'Diagonal (45°)';

  @override
  String get designHorizontal0 => 'Horizontal (0°)';

  @override
  String get designTiledMatrix => 'Tiled matrix';

  @override
  String get designUnderlay => 'Behind text (multiply)';

  @override
  String get designUnderlaySub => 'Blends into the page so text under it stays fully dark and readable';

  @override
  String get designApplicationScope => 'Page application scope';

  @override
  String get designVectorTitle => 'Vector text, not pixels';

  @override
  String get designVectorBody => 'The watermark is drawn into the PDF as text, so it stays sharp at any zoom and print size. The original content is not modified.';

  @override
  String get designLandscape => 'Landscape';

  @override
  String get designPortrait => 'Portrait';

  @override
  String get posMiddleLeft => 'Middle left';

  @override
  String get posMiddleRight => 'Middle right';

  @override
  String get commonDecrease => 'Decrease';

  @override
  String get commonIncrease => 'Increase';

  @override
  String get designActive => 'Active';

  @override
  String get designReset => 'Reset numbering settings';

  @override
  String get designNumberingScope => 'Numbering scope';

  @override
  String get designPositionAlign => 'Position & alignment';

  @override
  String get designPositionAlignSub => 'Tap a spot to pin the page number';

  @override
  String get designMarginDistance => 'Page margin distance';

  @override
  String get designMarginTight => '5 mm (tight)';

  @override
  String get designMarginStandard => 'Standard (15 mm)';

  @override
  String get designMarginSpacious => '35 mm (spacious)';

  @override
  String get designFormatStyle => 'Format & style';

  @override
  String get designFormatStyleSub => 'Number pattern and typography';

  @override
  String get designNumberFormat => 'Number format';

  @override
  String get designRoman => 'I, II, III (Roman)';

  @override
  String get designCustomFormat => 'Custom: REF-1…';

  @override
  String designCustomFormatHelp(String n, String total) {
    return '$n is the number, $total the last number';
  }

  @override
  String get designStartFrom => 'Start numbering from';

  @override
  String get designStartFromSub => 'Counts up across the chosen pages';

  @override
  String get designFontInter => 'Inter (modern)';

  @override
  String get designFontTimes => 'Times (formal)';

  @override
  String get designFontCourier => 'Courier (technical mono)';

  @override
  String get designSizePt => 'Size (pt)';

  @override
  String get designInk => 'Ink color & tint';

  @override
  String get designLiveSample => 'Live sheet sample';

  @override
  String get designNumbersSafeTitle => 'Your text stays searchable';

  @override
  String get designNumbersSafe => 'Numbers are added on top; the original vector text of the PDF is untouched.';

  @override
  String get designExistingNumbers => 'Page numbers added with PDF NOVA';

  @override
  String get designExistingNumbersSub => 'Change them below; applying replaces them.';

  @override
  String get designForeignNumbers => 'This PDF already seems to have page numbers. They stay as they are.';

  @override
  String get designChoosePage => 'Choose the page';

  @override
  String get designDragStamp => 'Drag the stamp on the page to place it';

  @override
  String get designAuditStamps => 'Audit stamps';

  @override
  String get designLetterheadFrame => 'Letterhead & frame';

  @override
  String designStampsAll(int count) {
    return 'All ($count)';
  }

  @override
  String get designStampsStatus => 'Status & approvals';

  @override
  String get designStampsLegal => 'Legal & security';

  @override
  String get designStampsFinancial => 'Financial';

  @override
  String get designStampsCustom => 'Custom';

  @override
  String get designNewStampTile => 'New stamp';

  @override
  String get designStampProperties => 'Stamp properties';

  @override
  String get designVectorStamp => 'Vector stamp';

  @override
  String get designDynamicDate => 'Today\'s date';

  @override
  String get designDateIso => 'ISO (2026-10-26)';

  @override
  String get designDateLocal => 'Local format';

  @override
  String get designVerificationId => 'Verification ID';

  @override
  String get designVerificationIdHelp => 'Printed under the stamp text, e.g. a file or case number';

  @override
  String get designInkDensity => 'Ink density';

  @override
  String get designHandTilt => 'Hand tilt';

  @override
  String get designSnapTo => 'Snap to';

  @override
  String get letterheadPreset => 'Letterhead preset';

  @override
  String get letterheadAppliedAll => 'All pages';

  @override
  String get letterheadAppliedFirst => 'First page';

  @override
  String get letterheadHeader => 'Corporate header';

  @override
  String get letterheadHeaderSub => 'Colour band, your organisation name and a rule';

  @override
  String get letterheadOrgHint => 'Organisation name';

  @override
  String get letterheadTaglineHint => 'Address, registration no. or tagline (optional)';

  @override
  String get letterheadFrame => 'Geometric frame';

  @override
  String get letterheadFrameSub => 'Double-line border with corner marks';

  @override
  String get letterheadWatermark => 'Diagonal security watermark';

  @override
  String get letterheadWatermarkSub => 'Opens the watermark tool';

  @override
  String get studyExportDeck => 'Export study deck (Anki / PDF)';

  @override
  String get studyAiReady => 'AI ready';

  @override
  String get studyPracticeQuiz => 'Practice quiz';

  @override
  String get studySmartNotes => 'Smart notes';

  @override
  String studyGenerating(String kind) {
    return 'Making $kind…';
  }

  @override
  String get studyNewSet => 'New set';

  @override
  String get studyStartHint => 'Choose a mode, then tap Generate. Every card and question links to the page it came from.';

  @override
  String get studyKeyTopics => 'Key topics in this PDF';

  @override
  String studyTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count sections', one: '1 section');
    return '$_temp0';
  }

  @override
  String get studyExamTitle => 'Exam simulation & practice quiz';

  @override
  String studyExamSub(String scope) {
    return 'Questions sampled from $scope';
  }

  @override
  String get studyMcq => 'Multiple choice (MCQ)';

  @override
  String studyQuestionsN(int count) {
    return '$count questions';
  }

  @override
  String studyMockTest(int count) {
    return 'Generate $count-question mock test';
  }

  @override
  String get studyMoreModes => 'All study modes & scope';

  @override
  String get studyProgress => 'Progress:';

  @override
  String studyCardOf(int n, int total) {
    return 'Card $n of $total';
  }

  @override
  String get studyDeckDone => 'Deck complete';

  @override
  String get studyReviewAgainAll => 'Go through the deck again';

  @override
  String studyFromPage(int page) {
    return 'From page $page';
  }

  @override
  String get studyQuestion => 'Question';

  @override
  String get studyAnswer => 'Answer';

  @override
  String get studyHardSub => 'Again in 3 cards';

  @override
  String get studyGoodSub => 'Again at the end';

  @override
  String get studyMasteredSub => 'Out of this session';

  @override
  String get convertPng => 'PNG images';

  @override
  String get convertPngSub => 'Lossless, one picture per page';

  @override
  String get convertJpeg => 'JPEG gallery';

  @override
  String get convertJpegSub => 'Compressed, photo-friendly pages';

  @override
  String get convertPlainText => 'Plain text (.txt)';

  @override
  String convertContinueTo(String target) {
    return 'Continue: $target';
  }

  @override
  String convertTo(String target) {
    return 'Convert to $target';
  }

  @override
  String convertPdfVersion(String version) {
    return 'PDF $version';
  }

  @override
  String get convertReadable => 'Opens fine';

  @override
  String get convertChoose => 'Choose';

  @override
  String get convertChange => 'Change';

  @override
  String get convertOnDeviceEngine => '100% on-device';

  @override
  String get convertEditable => 'Editable output';

  @override
  String get convertOcrBadge => 'OCR for scans';

  @override
  String get convertImagesSection => 'Images & graphics';

  @override
  String get convertRasterize => 'Page rasterization';

  @override
  String get convertArchival => 'Archival & plain text';

  @override
  String get convertComplianceData => 'Compliance & data';

  @override
  String convertPagesDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages', one: '1 page');
    return '$_temp0';
  }

  @override
  String get convertEngineConfig => 'Engine configuration';

  @override
  String get convertOcr => 'OCR for scanned pages';

  @override
  String get convertOcrSub => 'Pages without a text layer are read on-device so their text stays editable; off, they become pictures';

  @override
  String get convertOnDeviceTitle => 'Converted on this phone';

  @override
  String get repairCritical => 'Critical';

  @override
  String get repairIssueHeader => 'Damaged header';

  @override
  String get repairIssueEof => 'Truncated end';

  @override
  String get repairIssueOpen => 'Page tree unreadable';

  @override
  String get repairIssueXref => 'Cross-reference table broken';

  @override
  String repairChecksPassed(int passed, int total) {
    return '$passed of $total checks OK';
  }

  @override
  String get repairViability => 'Reconstruction viability';

  @override
  String repairViabilityPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages recoverable', one: '1 page recoverable');
    return '$_temp0';
  }

  @override
  String get repairViabilityNone => 'Nothing to rebuild from';

  @override
  String get repairFactVectors => 'Keeps vectors & images';

  @override
  String get repairFactText => 'Text stays selectable';

  @override
  String get repairFactImages => 'Pages as pictures';

  @override
  String get repairFactTextOnly => 'Plain text PDF';

  @override
  String get repairSalvage => 'Advanced salvage rules';

  @override
  String get repairFallback => 'Fallback page rasterization';

  @override
  String get repairFallbackSub => 'If the structure rebuild fails, pages are redrawn as pictures instead';

  @override
  String get repairStripMeta => 'Strip broken metadata';

  @override
  String get repairStripMetaSub => 'Removes the document properties, which can crash some viewers';

  @override
  String get repairBookmarks => 'Regenerate bookmarks';

  @override
  String get repairBookmarksSub => 'Builds an outline from the headings found in the text';

  @override
  String get repairPreview => 'Pages that render';

  @override
  String get repairPagesRender => 'Rendered on device';

  @override
  String repairPageRenders(int page) {
    return 'Page $page';
  }

  @override
  String get repairLocalShort => 'On this device • nothing uploaded';

  @override
  String get webConvertSave => 'Convert & save as PDF';

  @override
  String get webEngine => 'Print engine ready (on this phone)';

  @override
  String get webHttps => 'HTTPS fetch';

  @override
  String get webLoading => 'Loading…';

  @override
  String webLoaded(String seconds) {
    return 'Loaded • $seconds s';
  }

  @override
  String get webHint => 'Enter or paste a web address';

  @override
  String get webLivePreview => 'Live Preview';

  @override
  String get webPreviewStale => 'Options changed: tap Preview again';

  @override
  String get webGuides => 'Show print margin guides';

  @override
  String get webGuidesSub => 'Draws the page margins on the preview only';

  @override
  String get webCaptureMode => 'Capture mode';

  @override
  String get webReader => 'Clean reader';

  @override
  String get webReaderSub => 'Article only, no menus or ads';

  @override
  String get webExact => 'Exact web page';

  @override
  String get webExactSub => 'As the site prints it';

  @override
  String get webCleansing => 'Clean-up';

  @override
  String get webBanners => 'Hide cookie & consent banners';

  @override
  String get webBannersSub => 'Hidden in the PDF only; nothing is accepted for you';

  @override
  String get webLight => 'Print in light colours';

  @override
  String get webLightSub => 'White background even on dark-themed sites';

  @override
  String get webExpand => 'Expand accordions & tabs';

  @override
  String get webExpandSub => 'Opens collapsed sections so their text is printed';

  @override
  String get webIso => 'ISO 216 / US';

  @override
  String get webMarginWidth => 'Margin width';

  @override
  String get webMarginNarrow => 'Narrow (6 mm)';

  @override
  String get webMarginNormal => 'Normal (13 mm)';

  @override
  String get webMarginNone => 'None (0 mm)';

  @override
  String get formsTabFillComplete => 'Fill & complete';

  @override
  String get formsTabExport => 'Export';

  @override
  String get formsFlattenSave => 'Flatten & save completed form';

  @override
  String get formsReset => 'Clear my entries';

  @override
  String get formsProgress => 'Completion progress';

  @override
  String formsProgressValue(int done, int total, int percent) {
    return '$done / $total fields ($percent%)';
  }

  @override
  String get formsValid => 'Fillable';

  @override
  String formsFilledPending(int filled, int pending) {
    return '$filled filled • $pending pending';
  }

  @override
  String get formsExportTitle => 'Export the form data';

  @override
  String get formsExportSub => 'The values as they are now (including your unsaved entries)';

  @override
  String get formsExportCsv => 'Spreadsheet (.csv)';

  @override
  String get formsExportCsvSub => 'Field, page and value per row';

  @override
  String get formsExportJson => 'Data file (.json)';

  @override
  String get formsExportJsonSub => 'Field name → value, for other apps';

  @override
  String formsRemain(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fields remain', one: '1 field remains');
    return '$_temp0';
  }

  @override
  String formsNext(String field) {
    return 'Next: $field';
  }

  @override
  String get formsJump => 'Jump';

  @override
  String get formsAutofill => 'Autofill profile';

  @override
  String get formsOnDevice => 'On this device';

  @override
  String get formsProfileEmpty => 'No profile yet';

  @override
  String get formsProfileEmptySub => 'Save your name, email, address… once to fill matching fields';

  @override
  String formsProfileMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Fills $count empty fields', one: 'Fills 1 empty field', zero: 'No empty field matches it');
    return '$_temp0';
  }

  @override
  String get formsApply => 'Apply';

  @override
  String formsAutofilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fields filled', one: '1 field filled', zero: 'Nothing to fill');
    return '$_temp0';
  }

  @override
  String get formsProfileTitle => 'Autofill profile';

  @override
  String get formsProfileLocal => 'Stored only on this phone. Only empty fields whose name matches are filled.';

  @override
  String get formsProfileFullName => 'Full name';

  @override
  String get formsProfileFirst => 'First name';

  @override
  String get formsProfileLast => 'Last name';

  @override
  String get formsProfileEmail => 'Email';

  @override
  String get formsProfilePhone => 'Phone';

  @override
  String get formsProfileCompany => 'Company';

  @override
  String get formsProfileAddress => 'Street address';

  @override
  String get formsProfileCity => 'City';

  @override
  String get formsProfilePostcode => 'Postcode';

  @override
  String get formsProfileCountry => 'Country';

  @override
  String get formsEditable => 'Editable field';

  @override
  String get formsSelected => 'Selected';

  @override
  String get formsToolbox => 'Form builder toolbox';

  @override
  String get formsToolboxSub => 'Opens the builder';

  @override
  String get formsAddText => '+ Text field';

  @override
  String get formsAddCheckbox => '+ Checkbox';

  @override
  String get formsAddSignature => '+ Signature line';

  @override
  String get readSleepTimer => 'Sleep timer';

  @override
  String get readRemaining => 'This page';

  @override
  String readMinutesShort(int minutes) {
    return '~$minutes min';
  }

  @override
  String get readSyncView => 'Live text view';

  @override
  String get readPageView => 'Page view';

  @override
  String get readTapToJump => 'Tap to jump';

  @override
  String get readAutoScrollOn => 'Auto-scroll: on';

  @override
  String get readAutoScrollOff => 'Auto-scroll: off';

  @override
  String readSentenceShort(int n) {
    return 'Sentence $n';
  }

  @override
  String get readDeviceVoice => 'Phone\'s voice, offline';

  @override
  String get readSpeed => 'Reading speed';

  @override
  String get readPauseBetween => 'Pause between sentences';

  @override
  String get readEnhancements => 'Listening options';

  @override
  String get readKeepAwake => 'Keep the screen on';

  @override
  String get readKeepAwakeSub => 'The phone doesn’t lock while it reads';

  @override
  String get readSkipMargins => 'Skip headers & footers';

  @override
  String get readSkipMarginsSub => 'Page numbers and short lines at the very top or bottom of the page are not read';

  @override
  String get readAutoScroll => 'Follow the reading';

  @override
  String get readAutoScrollSub => 'Keeps the sentence being read in view';

  @override
  String hfApplyTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Apply to $count pages', one: 'Apply to 1 page', zero: 'Apply');
    return '$_temp0';
  }

  @override
  String get hfReset => 'Reset';

  @override
  String hfPreviewing(int page, int total) {
    return 'Previewing page $page of $total';
  }

  @override
  String hfPg(int page) {
    return 'Pg $page';
  }

  @override
  String get hfLiveRender => 'Live render';

  @override
  String get hfMirrorsCaption => 'Changes show at once on every selected page';

  @override
  String get hfHeaderSetup => 'Header setup';

  @override
  String get hfFooterSetup => 'Footer setup';

  @override
  String get hfTokensRules => 'Tokens & rules';

  @override
  String get hfHeaderSlots => '3-zone header slots';

  @override
  String get hfFooterSlots => '3-zone footer slots';

  @override
  String get hfSlotsSub => 'Text and live values, left to right';

  @override
  String get hfAutoAlign => 'Auto-align';

  @override
  String get hfLeftSlot => 'Left slot';

  @override
  String get hfCenterSlot => 'Center slot';

  @override
  String get hfRightSlot => 'Right slot';

  @override
  String get hfBlankSlot => 'Nothing in this slot';

  @override
  String hfValue(String value) {
    return 'Value: $value';
  }

  @override
  String get hfDynamic => 'Dynamic';

  @override
  String get hfLocalized => 'Localized';

  @override
  String get hfTypography => 'Typography & styling';

  @override
  String get hfTypographySub => 'Font, size, weight and rule';

  @override
  String get hfTypeSize => 'Type size';

  @override
  String get hfWeight => 'Weight';

  @override
  String get hfRegular => 'Regular';

  @override
  String get hfInk => 'Ink tone';

  @override
  String get hfTopMargin => 'Top margin offset';

  @override
  String get hfBottomMargin => 'Bottom margin offset';

  @override
  String get hfTokens => 'Live values';

  @override
  String get hfTokensSub => 'Tap one to add it to the selected text slot';

  @override
  String get hfTokensHint => 'Values are worked out for every page when the PDF is saved.';

  @override
  String hfDateFormatSub(String date) {
    return 'Used by the date slot and $date';
  }

  @override
  String get hfScopeTitle => 'Page scope & exceptions';

  @override
  String get hfScopeSub => 'Where headers and footers are added';

  @override
  String get hfAllPagesSub => 'Off: choose a page range';

  @override
  String get hfEffectiveScope => 'Effective scope:';

  @override
  String hfScopePages(String pages, int count) {
    return 'Pages $pages ($count total)';
  }

  @override
  String get hfScopeNone => 'No pages';

  @override
  String get ocrRun => 'Run on-device OCR';

  @override
  String ocrTestPage(int page) {
    return 'Test page $page';
  }

  @override
  String get ocrHasTextLayer => 'Text layer found';

  @override
  String get ocrScanDetected => 'Scanned page (no text)';

  @override
  String get ocrOnDeviceEngine => '100% on-device engine';

  @override
  String get ocrNoUpload => 'Nothing is uploaded: recognition runs on this phone';

  @override
  String get ocrProfile => 'Recognition profile';

  @override
  String get ocrAccuracy => 'Maximum accuracy';

  @override
  String get ocrAccuracySub => 'Pages read at 400 DPI: small print and dense tables; slower';

  @override
  String get ocrBalanced => 'Balanced';

  @override
  String get ocrBalancedSub => '300 DPI: the best choice for most documents';

  @override
  String get ocrSpeed => 'Fast draft';

  @override
  String get ocrSpeedSub => '200 DPI: plain text and large print; quickest';

  @override
  String get ocrEnhance => 'Contrast clean-up';

  @override
  String get ocrEnhanceSub => 'Greys and stretches faint or coloured scans before reading';

  @override
  String get ocrTextLayer => 'Interactive text layer';

  @override
  String ocrConfidence(int percent) {
    return '$percent% confidence';
  }

  @override
  String get ocrTestHint => 'Tap “Test page” to see what the engine reads on this page before running the whole document.';

  @override
  String get ocrCopyAll => 'Copy all';

  @override
  String get ocrRawScan => 'Original page';

  @override
  String get ocrExtracted => 'Extracted text';

  @override
  String get ocrNothingRead => 'No text was recognised on this page.';

  @override
  String get ocrOutput => 'Output';

  @override
  String get ocrEmbedLayer => 'Embed invisible text layer';

  @override
  String get ocrExtractTxt => 'Extract plain text (.txt)';

  @override
  String get ocrCopyToo => 'Also copy the text to the clipboard';

  @override
  String p2iConvertTo(String format, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Convert to $format ($count pages)', one: 'Convert to $format (1 page)');
    return '$_temp0';
  }

  @override
  String get p2iOnDevice => 'Processed on this device • nothing uploaded';

  @override
  String get p2iReady => 'Ready to render';

  @override
  String get p2iReplace => 'Replace file';

  @override
  String get p2iInspect => 'Quick inspect';

  @override
  String get p2iPngTitle => 'PNG (lossless)';

  @override
  String get p2iResolutionSub => 'Clarity & file size';

  @override
  String get p2iArchival => 'Archival';

  @override
  String get p2iArchivalSub => 'Maximum detail; very large files';

  @override
  String get p2iFidelity => 'JPG quality';

  @override
  String get p2iSmaller => 'Smaller files';

  @override
  String get p2iSharper => 'Sharper';

  @override
  String get p2iColor => 'Colour profile';

  @override
  String get p2iGrayscale => 'Grayscale';

  @override
  String get p2iZip => 'Pack into one .zip';

  @override
  String get p2iZipSub => 'One file instead of an image per page, easy to send';

  @override
  String get p2iAssetsOnly => 'Extract embedded images only';

  @override
  String get p2iAssetsOnlySub => 'The photos and logos inside the PDF, not whole pages';

  @override
  String p2iSelectAll(int count) {
    return 'Select all ($count)';
  }

  @override
  String p2iSelectedN(int count) {
    return 'Selected pages ($count)';
  }

  @override
  String p2iShowAll(int count) {
    return 'Show all $count pages';
  }

  @override
  String readingMinutesLeft(int minutes) {
    return '~$minutes min left';
  }

  @override
  String get readingCleanReflow => 'Clean Reflow';

  @override
  String get readingOriginalPage => 'Original Page';

  @override
  String get readingMargins => 'Margins';

  @override
  String readingPg(int page, int total) {
    return 'Pg $page / $total';
  }

  @override
  String get studyCrossQa => 'Cross-doc Q&A';

  @override
  String get studyComparative => 'Comparative';

  @override
  String get studyExamQuiz => 'Exam quiz';

  @override
  String get studyBundle => 'Active study bundle';

  @override
  String studyDocLabel(String label) {
    return 'Doc $label';
  }

  @override
  String studyIndexed(int percent) {
    return '$percent% text';
  }

  @override
  String studyBundleReady(int count) {
    return 'Read on this device: $count passages, ready to cite';
  }

  @override
  String get zoomHint => 'Pinch with two fingers to zoom';

  @override
  String get moreBelow => 'More options below';

  @override
  String get savedOk => 'Saved successfully';

  @override
  String get viewFile => 'View file';

  @override
  String get unsavedTitle => 'Unsaved changes';

  @override
  String get unsavedBody => 'Save your changes before you leave? Discarding keeps the original document as it is.';

  @override
  String get unsavedSave => 'Save & Continue';

  @override
  String get unsavedDiscard => 'Discard Changes';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchClearHistory => 'Clear history';

  @override
  String searchRemoveItem(String item) {
    return 'Remove $item from history';
  }

  @override
  String get vaultTitle => 'PDF NOVA Vault Sync';

  @override
  String get vaultOff => 'Off';

  @override
  String get vaultUpToDate => 'Up to date';

  @override
  String get vaultSyncing => 'Syncing…';

  @override
  String get vaultOffline => 'Offline';

  @override
  String get vaultFailed => 'Sync failed';

  @override
  String get vaultRemoved => 'Removed from vault';

  @override
  String vaultLastSync(String time) {
    return 'Last sync $time';
  }

  @override
  String get vaultNever => 'Not synced yet';

  @override
  String vaultProgress(String done, String total) {
    return '$done of $total';
  }

  @override
  String vaultPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count changes waiting to upload', one: '1 change waiting to upload');
    return '$_temp0';
  }

  @override
  String vaultConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents were changed on two devices: both versions were kept',
      one: '1 document was changed on two devices: both versions were kept',
    );
    return '$_temp0';
  }

  @override
  String get vaultWhat1 => 'Keeps your documents, names, folders and tags the same on all your phones and tablets.';

  @override
  String get vaultWhat2 => 'Everything is encrypted on this device (AES-256-GCM) before it is uploaded. The server only stores encrypted data.';

  @override
  String get vaultWhat3 => 'Your vault code is the key: PDF NOVA can’t read your documents and can’t recover a lost code.';

  @override
  String get vaultDeviceName => 'Name of this device';

  @override
  String get vaultDeviceNameDefault => 'My phone';

  @override
  String get vaultCreate => 'Create a vault on this device';

  @override
  String get vaultConnect => 'Connect to an existing vault';

  @override
  String get vaultCodeLabel => 'Vault code';

  @override
  String get vaultCodeHint => 'Paste or type the code shown on your other device';

  @override
  String get vaultCodeInvalid => 'This code is incomplete or has a typo.';

  @override
  String get vaultCodeWrong => 'No vault matches this code.';

  @override
  String get vaultConnectAction => 'Connect';

  @override
  String get vaultCodeTitle => 'Your vault code';

  @override
  String get vaultCodeBody => 'Enter this code on your other device to connect it. Keep it somewhere safe: anyone with this code can open your vault, and it can’t be recovered if you lose it.';

  @override
  String get vaultCodeSaved => 'I saved my vault code';

  @override
  String get vaultCopyCode => 'Copy code';

  @override
  String get vaultShowCode => 'Show vault code';

  @override
  String get vaultSyncNow => 'Sync now';

  @override
  String vaultUsage(int count, String size, String max) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documents', one: '1 document');
    return '$_temp0 · $size of $max used';
  }

  @override
  String get vaultDevices => 'Devices';

  @override
  String get vaultThisDevice => 'This device';

  @override
  String vaultLastSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String get vaultRemoveDevice => 'Remove device';

  @override
  String vaultRemoveDeviceBody(String name) {
    return '$name stops syncing. Its documents stay on it.';
  }

  @override
  String get vaultTurnOff => 'Turn off on this device';

  @override
  String get vaultTurnOffBody => 'This device leaves the vault. Your documents stay on this phone and in the vault.';

  @override
  String get vaultDelete => 'Delete vault from server';

  @override
  String get vaultDeleteBody => 'Everything stored in the vault is deleted and every device stops syncing. Documents on your devices are kept.';

  @override
  String get vaultConflictNote => 'A document changed on two devices before they synced is kept twice: nothing is overwritten.';

  @override
  String get vaultNotAvailable => 'Vault Sync needs the PDF NOVA server, which this build doesn’t have.';

  @override
  String get vaultRemovedBody => 'This device was removed from the vault on another device. Set it up again to sync.';

  @override
  String get vaultSetUpAgain => 'Set up again';

  @override
  String get vaultErrorFull => 'The vault is full.';

  @override
  String get vaultSetupTitle => 'Set up Vault Sync';

  @override
  String get infoWhat => 'What it does';

  @override
  String get infoStatus => 'Current status';

  @override
  String get infoRequired => 'What is required';

  @override
  String get cloudAiWhat1 => 'Summaries, answers, translation and study help from the AI.';

  @override
  String get cloudAiWhat2 => 'Only the text needed for your request is sent, after you agree. Nothing is kept on the server.';

  @override
  String get cloudAiReady => 'Ready: cloud processing is on.';

  @override
  String get cloudAiOfflineOn => 'Paused: Offline mode is on, nothing is sent.';

  @override
  String get cloudAiMissing => 'Not available in this build: no PDF NOVA server is configured.';

  @override
  String get cloudAiNeeds => 'An internet connection, and Cloud processing on (Offline mode off).';

  @override
  String get toolCertSign => 'Certificate Signature';

  @override
  String get toolCertSignSub => 'Sign with your .p12 / .pfx certificate';

  @override
  String certCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count certificates', one: '1 certificate', zero: 'Not set up');
    return '$_temp0';
  }

  @override
  String get certImport => 'Import certificate (.p12 / .pfx)';

  @override
  String get certPassword => 'Certificate password';

  @override
  String get certPasswordWrong => 'Wrong password, or this file isn’t a certificate.';

  @override
  String certIssuedTo(String name) {
    return 'Issued to $name';
  }

  @override
  String certIssuedBy(String name) {
    return 'Issued by $name';
  }

  @override
  String certValidRange(String from, String to) {
    return 'Valid $from – $to';
  }

  @override
  String get certExpired => 'Expired';

  @override
  String get certDelete => 'Delete certificate';

  @override
  String get certDeleteBody => 'The certificate is removed from PDF NOVA. PDFs already signed keep their signature.';

  @override
  String get certSignAction => 'Sign with certificate';

  @override
  String get certReason => 'Reason (optional)';

  @override
  String get certLocation => 'Location (optional)';

  @override
  String get certVisible => 'Show a signature box on the last page';

  @override
  String get certChoose => 'Certificate';

  @override
  String certSignedBy(String name) {
    return 'Digitally signed by $name';
  }

  @override
  String get certWhat1 => 'Proves who signed the PDF and shows whether it was changed afterwards (PAdES/CAdES, SHA-256).';

  @override
  String get certWhat2 => 'Different from Sign PDF, which places a picture of your signature on the page.';

  @override
  String get certNeeds => 'A certificate file (.p12 or .pfx) from your organisation or a certificate authority, and its password. The password is asked each time you sign and is never stored.';

  @override
  String get certStoredHere => 'Imported certificates stay in PDF NOVA’s private storage on this device.';

  @override
  String get certNoneYet => 'No certificate imported yet.';

  @override
  String get translateEngineDevice => 'On-device translation ready';

  @override
  String get translateStaysHere => 'Stays on this phone';

  @override
  String translateModelReady(String language) {
    return '$language: model ready';
  }

  @override
  String translateModelMissing(String language) {
    return '$language: model not downloaded (about 30 MB)';
  }

  @override
  String get translateDownloadModels => 'Download models';

  @override
  String translateDownloading(String language) {
    return 'Downloading the $language model…';
  }

  @override
  String get translateManageModels => 'Manage language models';

  @override
  String get translateModelsBody => 'Each model is about 30 MB. Downloaded models are reused and work without internet. English is built in.';

  @override
  String get translateModelDownloaded => 'Downloaded';

  @override
  String get translateModelNotDownloaded => 'Not downloaded';

  @override
  String get translateModelBuiltIn => 'Built in';

  @override
  String get translateModelFailed => 'The model couldn’t be downloaded. Check your connection and try again.';

  @override
  String get translateSourceAuto => 'Detect automatically';

  @override
  String get translateSourceLanguage => 'Source language';

  @override
  String get translateCloudOnly => 'Cloud AI only';

  @override
  String get translateNeedSource => 'Choose the source language: there is too little text to detect it.';

  @override
  String translateDeviceProgress(int done, int total) {
    return 'Translating on this phone… $done/$total';
  }

  @override
  String get readExportMp3 => 'Export as MP3';

  @override
  String get readExportTitle => 'Save as an audio file';

  @override
  String get readExportBody => 'The pages are read with the voice and speed you chose and saved as an MP3 you can play anywhere. Everything happens on this phone.';

  @override
  String get readExportThisPage => 'This page';

  @override
  String get readExportAll => 'All pages';

  @override
  String get readExportRange => 'Page range';

  @override
  String get readExportGenerate => 'Create MP3';

  @override
  String readExportReading(int done, int total) {
    return 'Reading the text… $done/$total';
  }

  @override
  String readExportProgress(int done, int total) {
    return 'Creating audio… part $done of $total';
  }

  @override
  String readExportReady(String duration, String size) {
    return 'MP3 ready · $duration · $size';
  }

  @override
  String get readExportSave => 'Save MP3';

  @override
  String get readExportNoText => 'These pages have no readable text.';

  @override
  String get readExportFailed => 'The audio couldn’t be created with this phone’s voice engine.';

  @override
  String get readPreviewPlay => 'Play preview';

  @override
  String get readPreviewPause => 'Pause preview';

  @override
  String get readingFontFamily => 'Font Family';

  @override
  String get readingDyslexic => 'Dyslexic';

  @override
  String get readingSize => 'Size';

  @override
  String get readingLeading => 'Leading';

  @override
  String readingMinShort(int minutes) {
    return '${minutes}m';
  }

  @override
  String get readingNotes => 'Notes';

  @override
  String readingNoteFor(int page) {
    return 'Note for page $page';
  }

  @override
  String get readingNoteHint => 'Write a note…';

  @override
  String get readingNoNotes => 'No notes yet. Notes are kept with the page they belong to.';

  @override
  String get readingSaveNote => 'Save note';

  @override
  String get readingToc => 'Table of contents';

  @override
  String get readingNightToggle => 'Night reading';

  @override
  String get readingBackToReading => 'Back to Reading Mode';

  @override
  String get readExportNote => 'Audio generation may take about a minute for longer documents.';

  @override
  String readExportSections(int done, int total) {
    return 'Generating audio… $done / $total sections';
  }

  @override
  String readExportEtaSec(int seconds) {
    return 'Estimated time: ~$seconds sec';
  }

  @override
  String readExportEtaMin(int minutes) {
    return 'Estimated time: ~$minutes min';
  }

  @override
  String get readVoiceAuto => 'System (Auto)';

  @override
  String get readVoiceFemale => 'Female';

  @override
  String get readVoiceMale => 'Male';

  @override
  String homeCtaTitle(int count) {
    return 'Explore $count+ PDF tools';
  }

  @override
  String get homeCtaBody => 'Everything you need for your documents: edit, convert, sign and more.';

  @override
  String get homeCtaExplore => 'Explore Tools';

  @override
  String get homeCtaUpgrade => 'Upgrade to Pro';

  @override
  String get scanQualityTitle => 'Retake this page?';

  @override
  String get scanQualityBlurry => 'looks blurry';

  @override
  String get scanQualityDark => 'too dark';

  @override
  String get scanQualityBright => 'too bright';

  @override
  String get scanQualityCutOff => 'a corner is cut off';

  @override
  String get scanQualityPerspective => 'very steep angle';

  @override
  String get scanQualityLowConfidence => 'corners uncertain';

  @override
  String get scanQualityBorder => 'the outline may include the desk';

  @override
  String get scanAlignPage => 'Align the page';

  @override
  String editFontDetected(String family, String style, String size) {
    return 'Detected: $family · $style · $size pt';
  }

  @override
  String get editFontRegular => 'Regular';

  @override
  String get editFontLight => 'Light';

  @override
  String get editFontThin => 'Thin';

  @override
  String get editFontExtraLight => 'ExtraLight';

  @override
  String get editFontMedium => 'Medium';

  @override
  String get editFontSemiBold => 'SemiBold';

  @override
  String get editFontExtraBold => 'ExtraBold';

  @override
  String get editFontBlack => 'Black';

  @override
  String editFontSameFamily(String family) {
    return 'Same family: $family (full font)';
  }

  @override
  String get editFontOriginal => 'Original font';

  @override
  String editFontMetric(String family) {
    return 'Metric-compatible: $family';
  }

  @override
  String editFontSubstitute(String family) {
    return 'Substitute: $family (closest match)';
  }

  @override
  String get editFontFailed => 'No available font can write this text, so the original stays.';

  @override
  String get editTextLonger => 'Longer than the original:';

  @override
  String get editFitSize => 'Fit size';

  @override
  String get editFitExpand => 'Expand';

  @override
  String get editFitWrap => 'Wrap';

  @override
  String get editResetStyle => 'Reset to original';

  @override
  String get accentCrimson => 'PDF NOVA Red';

  @override
  String get ocrEditNoTextTitle => 'No editable text detected';

  @override
  String get ocrEditNoTextBody => 'This page looks like a scan or an image. OCR can turn its words into editable lines; the original stays underneath.';

  @override
  String get ocrEditAction => 'Make text editable with OCR';

  @override
  String get ocrEditRerun => 'Run OCR again';

  @override
  String get ocrEditSheetTitle => 'Make text editable';

  @override
  String get ocrEditSheetBody => 'Text is recognized on this device. The scan stays underneath, and nothing changes in your file until you save.';

  @override
  String get ocrEditLanguage => 'Language';

  @override
  String get ocrEditPages => 'Pages';

  @override
  String get ocrEditScopeCurrent => 'Current page';

  @override
  String get ocrEditScopeSelected => 'Selected pages';

  @override
  String get ocrEditScopeAll => 'Whole document';

  @override
  String get ocrEditStart => 'Recognize text';

  @override
  String ocrEditProgress(int page, int total) {
    return 'Recognizing text · Page $page / $total';
  }

  @override
  String ocrEditDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lines are now editable. Tap one to edit.', one: '1 line is now editable. Tap it to edit.');
    return '$_temp0';
  }

  @override
  String get ocrEditNone => 'No text was found on these pages.';

  @override
  String get ocrEditCancelled => 'Recognition cancelled. Nothing was changed.';

  @override
  String get ocrEditHint => 'Recognized text: tap a line to edit it, or drag it to move.';

  @override
  String get ocrEditRecognized => 'Recognized with OCR · style estimated from the scan';

  @override
  String get ocrEditBody => 'The scan stays underneath: this line is covered with matching paper and your text is written over it.';

  @override
  String get cloudConnecting => 'Connecting…';

  @override
  String cloudConnectedAs(String account) {
    return 'Connected · $account';
  }

  @override
  String get cloudSyncing => 'Syncing…';

  @override
  String get cloudAuthExpired => 'Authentication expired';

  @override
  String get cloudReconnect => 'Reconnect';

  @override
  String get cloudFailed => 'Connection failed';

  @override
  String get cloudOffline => 'Offline';

  @override
  String get cloudDisconnect => 'Disconnect';

  @override
  String cloudDisconnectTitle(String drive) {
    return 'Disconnect $drive?';
  }

  @override
  String get cloudDisconnectBody => 'PDF NOVA removes its access to this account on this device. Files already in your library stay.';

  @override
  String cloudDisconnected(String drive) {
    return '$drive disconnected';
  }

  @override
  String get cloudBrowse => 'Browse';

  @override
  String get cloudUploadFromLibrary => 'Upload a file';

  @override
  String get cloudFromDrive => 'From cloud drive';

  @override
  String get cloudSaveTo => 'Save to cloud drive';

  @override
  String get cloudPickDrive => 'Choose a drive';

  @override
  String get cloudNoDrives => 'No cloud drive is connected yet.';

  @override
  String cloudSearchHint(String drive) {
    return 'Search in $drive';
  }

  @override
  String get cloudSupportedOnly => 'PDF, Office & images only';

  @override
  String get cloudEmptyFolder => 'Nothing here';

  @override
  String get cloudEmptyFolderBody => 'This folder has no files PDF NOVA can open.';

  @override
  String cloudDownloading(String name) {
    return 'Downloading $name';
  }

  @override
  String cloudUploading(String name) {
    return 'Uploading $name';
  }

  @override
  String cloudImported(String name) {
    return '$name added to your library';
  }

  @override
  String get cloudSaveHere => 'Save here';

  @override
  String get cloudPickLibrary => 'Open a document library to save in it';

  @override
  String cloudSavedTo(String drive) {
    return 'Saved to $drive';
  }

  @override
  String cloudConflictTitle(String name) {
    return '“$name” already exists';
  }

  @override
  String get cloudConflictBody => 'A file with this name is already in this folder.';

  @override
  String get cloudKeepBoth => 'Keep both';

  @override
  String get cloudReplace => 'Replace';

  @override
  String get cloudRootFiles => 'My files';

  @override
  String get cloudRootSites => 'Sites';

  @override
  String get cloudLoadMore => 'Load more';

  @override
  String get cloudCancelled => 'Cancelled. Nothing was changed.';

  @override
  String get cloudErrAuth => 'Your sign-in expired. Reconnect to continue.';

  @override
  String get cloudErrOffline => 'You’re offline, or Offline mode is on. Nothing was sent.';

  @override
  String get cloudErrRate => 'The drive is busy. Try again in a moment.';

  @override
  String get cloudErrNotFound => 'This item no longer exists on the drive.';

  @override
  String get cloudErrScope => 'PDF NOVA doesn’t have permission for this. Reconnect and allow access.';

  @override
  String get cloudErrUnknown => 'Something went wrong with the drive. Try again.';

  @override
  String get accountTitle => 'PDF NOVA account';

  @override
  String get accountOptionalBody => 'Optional. Every local tool works without an account. Sign in to keep Pro and your preferences across devices.';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountCreate => 'Create account';

  @override
  String get accountContinueWithout => 'Continue without account';

  @override
  String get accountConfigRequired => 'Configuration required';

  @override
  String get accountConfigRequiredBody => 'Accounts aren’t set up in this build of PDF NOVA. Every local tool keeps working without one.';

  @override
  String get accountProfile => 'Profile';

  @override
  String get accountEmailUnverified => 'E-mail not verified';

  @override
  String get accountResendVerification => 'Resend verification e-mail';

  @override
  String get accountVerificationSent => 'Verification e-mail sent';

  @override
  String get accountSubscription => 'Subscription';

  @override
  String get accountPlanPro => 'PDF NOVA Pro';

  @override
  String get accountPlanFree => 'Free plan';

  @override
  String get accountProFromAccount => 'Pro restored from your account';

  @override
  String get accountManage => 'Manage';

  @override
  String get accountCloudDrives => 'Connected cloud drives';

  @override
  String get accountSync => 'Sync';

  @override
  String get accountSyncBody => 'End-to-end encrypted Vault Sync';

  @override
  String get accountSecurity => 'Security';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignedOut => 'Signed out. Local tools keep working.';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountName => 'Name (optional)';

  @override
  String get accountShowPassword => 'Show password';

  @override
  String get accountForgotPassword => 'Forgot password?';

  @override
  String accountResetSent(String email) {
    return 'If an account exists for $email, a reset link is on its way.';
  }

  @override
  String get accountOr => 'or';

  @override
  String get accountContinueGoogle => 'Continue with Google';

  @override
  String get accountContinueMicrosoft => 'Continue with Microsoft';

  @override
  String get accountNoAccount => 'No account yet? Create one';

  @override
  String get accountHaveAccount => 'Already have an account? Sign in';

  @override
  String get accountCreated => 'Account created. Check your inbox to verify your e-mail.';

  @override
  String get accountPasswordRule => 'At least 8 characters';

  @override
  String get accountEmailInvalidField => 'Enter a valid e-mail address';

  @override
  String get accountErrWrongPassword => 'Wrong e-mail or password.';

  @override
  String get accountErrEmailInUse => 'An account already exists for this e-mail.';

  @override
  String get accountErrWeakPassword => 'This password is too weak. Use at least 8 characters.';

  @override
  String get accountErrInvalidEmail => 'This e-mail address isn’t valid.';

  @override
  String get accountErrNetwork => 'No connection. Check your network and try again.';

  @override
  String get accountErrCancelled => 'Sign-in cancelled.';

  @override
  String get accountErrExpired => 'Authentication expired. Sign in again to continue.';

  @override
  String get accountErrNotEnabled => 'Not enabled for this app.';

  @override
  String get accountErrDifferentProvider => 'This e-mail already uses another sign-in method. Sign in with that one first.';

  @override
  String get accountErrTooMany => 'Too many attempts. Try again later.';

  @override
  String get accountErrUnknown => 'Something went wrong. Try again.';

  @override
  String get accountChangePassword => 'Change password';

  @override
  String get accountChangePasswordBody => 'Also signs you out on your other devices.';

  @override
  String get accountCurrentPassword => 'Current password';

  @override
  String get accountNewPassword => 'New password';

  @override
  String get accountPasswordChanged => 'Password changed';

  @override
  String get accountSendReset => 'Send password reset e-mail';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteBody => 'Deletes your PDF NOVA account and the settings synced with it. Files on this device and your Play purchases are kept.';

  @override
  String get accountDeleteReauth => 'You’ll be asked to sign in again to confirm.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get accountSigningIn => 'Signing in…';

  @override
  String get accountServerUnreachable => 'Couldn’t reach the PDF NOVA server. Your account still works on this device.';

  @override
  String get accountSignInRequired => 'Sign in to use this.';

  @override
  String get vaultSignedOut => 'Sign in required';

  @override
  String get vaultSignInTitle => 'Sign in to use Vault Sync';

  @override
  String get vaultSignInBody => 'Vault Sync runs on your PDF NOVA account. Documents are encrypted on this device before upload, and the files on this device stay where they are.';

  @override
  String get vaultWrongAccount => 'This vault belongs to another PDF NOVA account. Sign in with that account, or turn Vault Sync off on this device.';

  @override
  String get vaultLimitReached => 'This account already has 3 vaults. Delete one from a device that uses it, then try again.';

  @override
  String get vaultPausedOffline => 'Offline mode is on: Vault Sync is paused and your changes wait on this device.';

  @override
  String get accountEditName => 'Edit name';

  @override
  String get accountNameSaved => 'Name updated';

  @override
  String get accountDeleteLocal => 'On this device, Vault Sync is turned off and connected cloud drives are disconnected. Your documents stay on this device.';

  @override
  String get cloudErrTimeout => 'The drive didn’t answer in time. Check your connection and try again.';

  @override
  String get editLongPressMore => 'Long-press to select more';

  @override
  String get toolStalled => 'This was taking too long, so it was stopped. Your original file is unchanged. Try again, or with fewer pages.';

  @override
  String get scanPartlySearchableTitle => 'Some pages aren\'t searchable';

  @override
  String scanOcrPartly(String pages) {
    return 'The text read on page $pages could not be checked (handwriting, for example), so it was left out. The other pages are searchable.';
  }

  @override
  String get accountCheckVerification => 'Refresh verification status';

  @override
  String get accountStillUnverified => 'Not verified yet. Open the link in the e-mail, then try again.';

  @override
  String get accountNowVerified => 'E-mail verified';

  @override
  String accountResendWait(int seconds) {
    return 'You can send another e-mail in $seconds s';
  }

  @override
  String get accountContinueFacebook => 'Continue with Facebook';

  @override
  String get accountContinueEmail => 'Continue with Email';

  @override
  String get filesShowMore => 'Show more';

  @override
  String redactAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count areas', one: '1 area');
    return '$_temp0';
  }

  @override
  String get redactHowTo => 'Drag to mark content. Tap a box to move, resize or delete.';

  @override
  String get redactConfirmTitle => 'Permanently remove marked content?';

  @override
  String get redactConfirmBody => 'This cannot be undone after the new PDF is saved.';

  @override
  String get redactConfirmAction => 'Permanently redact';

  @override
  String get redactColor => 'Redaction colour';

  @override
  String get redactConfirmApplyTitle => 'Apply redaction?';

  @override
  String get redactConfirmMessage => 'Redaction permanently removes the selected content and cannot be undone after saving.';

  @override
  String get redactConfirmApply => 'Apply Redaction';

  @override
  String get signNotDigitalShort => 'Image signature · not certificate-based';

  @override
  String get signSaveToVault => 'Save to Vault';

  @override
  String get signAddDate => 'Add Date';

  @override
  String get convertUploadPdf => 'Choose / Upload PDF';

  @override
  String get convertChooseWord => 'Choose Word document';

  @override
  String get toolExcelToPdf => 'Excel to PDF';

  @override
  String get toolExcelToPdfSub => 'Spreadsheets to PDF on this phone';

  @override
  String get convertChooseExcel => 'Choose Excel spreadsheet';

  @override
  String get docFocusEnter => 'Full screen';

  @override
  String get docFocusExit => 'Exit full screen';

  @override
  String get aiAdsTitle => 'Unlock this AI action';

  @override
  String get aiAdsBody => 'Free plan: each AI action unlocks after two short ads. PDF NOVA Pro: every AI tool, no ads.';

  @override
  String aiAdsStep(int current, int total) {
    return 'Ad $current of $total';
  }

  @override
  String get aiAdsWatch => 'Watch ad';

  @override
  String get aiAdsDismissedBody => 'The ad closed before it finished, so nothing was sent to PDF NOVA AI. What you typed is kept.';

  @override
  String get aiAdsUnavailableBody => 'No ad could be loaded right now, so nothing was sent. What you typed is kept. Try again, or go Pro for AI without ads.';

  @override
  String get aiProOnlyTitle => 'Ask PDF and AI Study are Pro';

  @override
  String get aiProOnlyBody => 'PDF NOVA Pro includes Ask PDF and AI Study, with no ads. On the free plan, the other AI tools (summaries, tasks, translation) unlock after two short ads.';

  @override
  String get proRowAiPro => 'Ask PDF & AI Study';

  @override
  String get proCellAiAds => '2 ads each';

  @override
  String get settingsQuickBar => 'Quick actions notification';

  @override
  String get settingsQuickBarSub => 'Scan, edit, sign or ask AI from your notifications';

  @override
  String get quickBarDenied => 'Allow notifications for PDF NOVA to show the quick actions.';

  @override
  String scanObjectsFound(String objects) {
    return '$objects over the page';
  }

  @override
  String scanObjectsRemoved(String objects) {
    return '$objects removed';
  }

  @override
  String get scanObjectsRemove => 'Remove';

  @override
  String get scanObjectFinger => 'Finger';

  @override
  String get scanObjectPen => 'Pen';

  @override
  String get scanObjectClip => 'Clip';

  @override
  String get errProNotVerified => 'PDF NOVA couldn\'t confirm your Pro plan with Google Play. Check your connection or restore your purchase, then try again.';

  @override
  String get premiumLapsedEnded => 'Your Pro plan has ended (expired, cancelled or refunded in Google Play). Your documents are untouched; ads and limits are back.';

  @override
  String get premiumLapsedUnconfirmed => 'Pro is paused: Google Play hasn\'t confirmed your plan for more than 14 days. Connect to the internet and reopen PDF NOVA, or restore your purchase.';

  @override
  String get premiumAwaitingPayment => 'Payment pending: Pro starts as soon as Google Play confirms it, even if you close the app.';

  @override
  String premiumOfflineGrace(String checked, String until) {
    return 'Last confirmed by Google Play on $checked. Without a connection, Pro stays on until $until.';
  }

  @override
  String get myDesigns => 'My designs';

  @override
  String get myDesignsSub => 'Your own letterhead or background (PDF, picture or Word), used like a template';

  @override
  String get myDesignsImport => 'Import design';

  @override
  String get myDesignsImported => 'Design added to My designs';

  @override
  String get myDesignsEmpty => 'No designs yet';

  @override
  String get myDesignsEmptyBody => 'Import a PDF, a picture (PNG, JPEG) or a Word document. It stays on this phone and becomes the background of new documents, or a letterhead for your PDFs.';

  @override
  String get myDesignsProTitle => 'My designs are Pro';

  @override
  String get myDesignsProBody => 'With PDF NOVA Pro, import your own letterhead or background and use it like a built-in template. Built-in free templates stay available.';

  @override
  String get myDesignsUseAs => 'Create a document on this design';

  @override
  String get myDesignsRenameTitle => 'Rename design';

  @override
  String get myDesignsNameHint => 'Design name';

  @override
  String get myDesignsDeleteTitle => 'Delete this design?';

  @override
  String myDesignsDeleteBody(String name) {
    return '“$name” will be removed from My designs. Documents you already created with it are not affected.';
  }

  @override
  String get letterheadMyDesignSub => 'A design saved in My designs, placed behind every page';

  @override
  String get settingsCloudOffInOffline => 'Off while Offline mode is on';

  @override
  String get settingsCertSignSub => 'Your .p12 / .pfx certificates';

  @override
  String rewardOfferDocs(int count) {
    return 'Watch an ad to unlock $count more document operations';
  }

  @override
  String rewardDocsUnlocked(int count) {
    return '$count document operations unlocked';
  }

  @override
  String get aiAdsUnlocked => 'AI access unlocked';

  @override
  String get rewardOffline => 'Internet connection is required to unlock this operation.';

  @override
  String get rewardAdNotNow => 'Ad isn\'t available right now.';

  @override
  String get rewardVerifying => 'Still verifying your ad. Check again in a moment — you won\'t have to watch it again.';

  @override
  String get rewardCheckAgain => 'Check again';

  @override
  String get rewardRejected => 'This ad couldn\'t be verified, so nothing was unlocked.';

  @override
  String get settingsSecAccount => 'Account & Plan';

  @override
  String get settingsSecAppearance => 'Appearance';

  @override
  String get settingsSecDocuments => 'Documents & Viewer';

  @override
  String get settingsSecScan => 'Scan & OCR';

  @override
  String get settingsSecStorage => 'Storage';

  @override
  String get settingsSecNotifications => 'Notifications & Quick Actions';

  @override
  String get settingsSecAbout => 'About';

  @override
  String get settingsAccountOptionalSub => 'Optional. Local tools never need it.';

  @override
  String get settingsManageAccount => 'Manage account';

  @override
  String get settingsConnectedAccount => 'Connected account';

  @override
  String get settingsQuickBarBlocked => 'Notifications are blocked for PDF NOVA.';

  @override
  String get premiumRestoreFailed => 'Couldn’t restore purchases. Try again.';

  @override
  String get fontLibSearch => 'Search fonts…';

  @override
  String get fontLibDocument => 'Document fonts';

  @override
  String get fontLibRecent => 'Recently used';

  @override
  String get fontLibSans => 'Sans serif';

  @override
  String get fontLibSerif => 'Serif';

  @override
  String get fontLibMono => 'Monospace';

  @override
  String get fontLibArabic => 'Arabic';

  @override
  String get fontLibDisplay => 'Display / handwriting';

  @override
  String get fontLibCustom => 'Custom';

  @override
  String get fontLibImport => 'Import font';

  @override
  String fontLibCompatible(String fonts) {
    return 'Compatible with $fonts (same widths)';
  }

  @override
  String fontLibSimilar(String fonts) {
    return 'Similar to $fonts';
  }

  @override
  String get fontLibDownload => 'Downloads on first use';

  @override
  String fontLibOffline(String family) {
    return '$family isn\'t downloaded yet and there\'s no connection. Connect once to use it; it then stays available offline.';
  }

  @override
  String fontLibIntegrity(String family) {
    return '$family couldn\'t be verified, so it wasn\'t used. Try again.';
  }

  @override
  String fontLibImported(String family) {
    return 'Font added: $family';
  }

  @override
  String get fontLibImportTooLarge => 'This font file is larger than 15 MB.';

  @override
  String get fontLibImportInvalid => 'This file isn\'t a valid TTF or OTF font.';

  @override
  String get fontLibImportCollection => 'Font collections (.ttc) aren\'t supported. Choose a single TTF or OTF file.';

  @override
  String get fontLibImportRestricted => 'This font\'s licence doesn\'t allow embedding it in documents.';

  @override
  String get fontLibNoResults => 'No fonts found';

  @override
  String get fontLibMedium => 'Medium';

  @override
  String get fontLibSemiBold => 'SemiBold';

  @override
  String get fontLibExtraBold => 'ExtraBold';

  @override
  String get bgIce => 'Ice blue';

  @override
  String get bgIvory => 'Warm ivory';

  @override
  String get bgBeige => 'Soft beige';

  @override
  String get bgSage => 'Sage';

  @override
  String get bgGray => 'Light gray';

  @override
  String get accentBurgundy => 'Burgundy';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentCyan => 'Cyan';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentGraphite => 'Graphite';

  @override
  String get colorMore => 'More colours';

  @override
  String get colorCustom => 'Custom';

  @override
  String get colorHue => 'Hue';

  @override
  String get colorSaturation => 'Saturation';

  @override
  String get colorLightness => 'Lightness';

  @override
  String get scanUseGoogle => 'Switch to Google\'s scanner';

  @override
  String get scanSwitchingToGoogle => 'Object detected · opening Google\'s scanner';

  @override
  String get scanGoogleUnavailable => 'Google\'s scanner isn\'t available on this phone. Keep scanning with PDF NOVA.';

  @override
  String get translateLayoutOnSub => 'A copy of this PDF with the translation in place of the text: same fonts, colours and positions. On this phone; scanned pages stay as they are.';

  @override
  String get translateLayoutNeeds => 'For a PDF translated on this phone: choose On-device and a page range or the whole document.';

  @override
  String get translateLayoutNoText => 'Nothing to translate in place: these pages are scans. Turn off “Preserve exact layout” to translate their recognised text.';

  @override
  String translateLayoutScansKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count scanned pages kept as they are', one: '1 scanned page kept as it is');
    return '$_temp0';
  }

  @override
  String translateLayoutKeptOriginal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages could not be written and stay in the original language',
      one: '1 passage could not be written and stays in the original language',
    );
    return '$_temp0';
  }

  @override
  String get scanEraser => 'Magic eraser';

  @override
  String get scanEraserHint => 'Paint over a finger, stain, stamp or handwriting: it is replaced by the paper around it.';

  @override
  String get scanEraserBrush => 'Brush size';

  @override
  String get scanEraserUndo => 'Undo';

  @override
  String get scanEraserClear => 'Clear all';

  @override
  String get scanEraserApply => 'Erase';

  @override
  String get scanEraserNothing => 'Paint over what you want to remove first.';

  @override
  String get translateOnDeviceAbout =>
      'Translated on this phone: nothing is sent anywhere, and it works offline. Each language needs its model (about 30 MB, downloaded once, deletable in Manage models). Needed for “Preserve exact layout”.';

  @override
  String get translateCloudAbout =>
      'The selected text is sent to PDF NOVA’s AI service, translated and returned; nothing is kept. Better for long, legal or technical texts, with registers (legal, business, academic, technical) and the glossary lock. Needs an internet connection.';
}
