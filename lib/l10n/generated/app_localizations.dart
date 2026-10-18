import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('de'), Locale('en'), Locale('es'), Locale('fr'), Locale('it')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Everything you need to work with documents.'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get navFiles;

  /// No description provided for @navTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get navTools;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commonOpen;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get commonRename;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get commonCopied;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get commonManage;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get commonRedo;

  /// No description provided for @commonSaveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get commonSaveToDevice;

  /// No description provided for @commonSavedToDevice.
  ///
  /// In en, this message translates to:
  /// **'Saved to your device'**
  String get commonSavedToDevice;

  /// No description provided for @commonAllPages.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get commonAllPages;

  /// No description provided for @commonPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String commonPages(int count);

  /// No description provided for @commonPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String commonPageOf(int page, int total);

  /// No description provided for @commonNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get commonNotAvailable;

  /// No description provided for @commonRequiresNetwork.
  ///
  /// In en, this message translates to:
  /// **'Requires internet'**
  String get commonRequiresNetwork;

  /// No description provided for @commonOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On-device'**
  String get commonOnDevice;

  /// No description provided for @commonLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get commonLearnMore;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonSelectDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose a document'**
  String get commonSelectDocument;

  /// No description provided for @commonImportFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Import from device'**
  String get commonImportFromDevice;

  /// No description provided for @commonNoDocumentsYet.
  ///
  /// In en, this message translates to:
  /// **'No documents in your library yet'**
  String get commonNoDocumentsYet;

  /// No description provided for @commonFilesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String commonFilesSelected(int count);

  /// No description provided for @profileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Your PDF NOVA'**
  String get profileTooltip;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your PDF NOVA'**
  String get profileTitle;

  /// No description provided for @profilePlanFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get profilePlanFree;

  /// No description provided for @profilePlanPremium.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Pro'**
  String get profilePlanPremium;

  /// No description provided for @profileCredits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No free operations left} =1{1 free operation left} other{{count} free operations left}}'**
  String profileCredits(int count);

  /// No description provided for @profileNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account needed. Your documents stay on this device unless you choose a cloud feature.'**
  String get profileNoAccount;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search documents, tools, scans...'**
  String get homeSearchHint;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActions;

  /// No description provided for @homeOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On-device'**
  String get homeOnDevice;

  /// No description provided for @qaScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get qaScan;

  /// No description provided for @qaOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get qaOpenPdf;

  /// No description provided for @qaSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get qaSign;

  /// No description provided for @qaEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit PDF'**
  String get qaEdit;

  /// No description provided for @homeAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask your PDF'**
  String get homeAskTitle;

  /// No description provided for @homeAskBody.
  ///
  /// In en, this message translates to:
  /// **'Summarize complex files, extract clauses, or ask questions about any document.'**
  String get homeAskBody;

  /// No description provided for @homeAskActions.
  ///
  /// In en, this message translates to:
  /// **'Find action items'**
  String get homeAskActions;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent Documents'**
  String get homeRecent;

  /// No description provided for @homePopularTools.
  ///
  /// In en, this message translates to:
  /// **'Popular Tools'**
  String get homePopularTools;

  /// No description provided for @homeUtilitySuite.
  ///
  /// In en, this message translates to:
  /// **'Utility Suite'**
  String get homeUtilitySuite;

  /// No description provided for @homeStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Library'**
  String get homeStorageTitle;

  /// No description provided for @homeStorageUsed.
  ///
  /// In en, this message translates to:
  /// **'{size} used on this device'**
  String homeStorageUsed(String size);

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your workspace is ready'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open a PDF or scan your first document. Everything stays on this device.'**
  String get homeEmptyBody;

  /// No description provided for @filesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesTitle;

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String filesCount(int count);

  /// No description provided for @filesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in files, folders, tags…'**
  String get filesSearchHint;

  /// No description provided for @filesDeviceStorage.
  ///
  /// In en, this message translates to:
  /// **'Device storage ({free} free)'**
  String filesDeviceStorage(String free);

  /// No description provided for @filesLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get filesLocalOnly;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterPdfs.
  ///
  /// In en, this message translates to:
  /// **'PDFs'**
  String get filterPdfs;

  /// No description provided for @filterScans.
  ///
  /// In en, this message translates to:
  /// **'Scans'**
  String get filterScans;

  /// No description provided for @filterConverted.
  ///
  /// In en, this message translates to:
  /// **'Converted'**
  String get filterConverted;

  /// No description provided for @filterSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get filterSigned;

  /// No description provided for @filterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get filterFavorites;

  /// No description provided for @filesQuickFolders.
  ///
  /// In en, this message translates to:
  /// **'Quick folders'**
  String get filesQuickFolders;

  /// No description provided for @filesNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get filesNewFolder;

  /// No description provided for @filesFolderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get filesFolderName;

  /// No description provided for @filesFolderFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty} =1{1 file} other{{count} files}}'**
  String filesFolderFiles(int count);

  /// No description provided for @filesRecentDocuments.
  ///
  /// In en, this message translates to:
  /// **'Recent documents'**
  String get filesRecentDocuments;

  /// No description provided for @filesAddDocument.
  ///
  /// In en, this message translates to:
  /// **'Add Document'**
  String get filesAddDocument;

  /// No description provided for @filesListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get filesListView;

  /// No description provided for @filesGridView.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get filesGridView;

  /// No description provided for @filesSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get filesSort;

  /// No description provided for @sortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently opened'**
  String get sortRecent;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// No description provided for @sortNameAz.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortNameAz;

  /// No description provided for @sortNameZa.
  ///
  /// In en, this message translates to:
  /// **'Name Z–A'**
  String get sortNameZa;

  /// No description provided for @sortLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get sortLargest;

  /// No description provided for @sortSmallest.
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get sortSmallest;

  /// No description provided for @filesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No files yet'**
  String get filesEmptyTitle;

  /// No description provided for @filesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Import a PDF from your device or scan a document to get started.'**
  String get filesEmptyBody;

  /// No description provided for @filesNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get filesNoResultsTitle;

  /// No description provided for @filesNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”. Try another name, tag or category.'**
  String filesNoResultsBody(String query);

  /// No description provided for @filesAllFolders.
  ///
  /// In en, this message translates to:
  /// **'All files'**
  String get filesAllFolders;

  /// No description provided for @filesDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get filesDeleteFolder;

  /// No description provided for @filesDeleteFolderBody.
  ///
  /// In en, this message translates to:
  /// **'The folder is removed. Documents inside stay in your library.'**
  String get filesDeleteFolderBody;

  /// No description provided for @docActionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get docActionOpen;

  /// No description provided for @docActionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get docActionRename;

  /// No description provided for @docActionFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get docActionFavorite;

  /// No description provided for @docActionUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get docActionUnfavorite;

  /// No description provided for @docActionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get docActionShare;

  /// No description provided for @docActionDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get docActionDuplicate;

  /// No description provided for @docActionMove.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get docActionMove;

  /// No description provided for @docActionTags.
  ///
  /// In en, this message translates to:
  /// **'Category & tags'**
  String get docActionTags;

  /// No description provided for @docActionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get docActionDetails;

  /// No description provided for @docActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get docActionDelete;

  /// No description provided for @docActionSaveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save a copy to device'**
  String get docActionSaveToDevice;

  /// No description provided for @docRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename document'**
  String get docRenameTitle;

  /// No description provided for @docRenameHint.
  ///
  /// In en, this message translates to:
  /// **'Document name'**
  String get docRenameHint;

  /// No description provided for @docDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this document?'**
  String get docDeleteTitle;

  /// No description provided for @docDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be permanently removed from PDF NOVA. Copies you saved elsewhere are not affected.'**
  String docDeleteBody(String name);

  /// No description provided for @docMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get docMoveTitle;

  /// No description provided for @docMoveNone.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get docMoveNone;

  /// No description provided for @docDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Copy created'**
  String get docDuplicated;

  /// No description provided for @docDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Document details'**
  String get docDetailsTitle;

  /// No description provided for @docDetailsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get docDetailsName;

  /// No description provided for @docDetailsSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get docDetailsSize;

  /// No description provided for @docDetailsPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get docDetailsPages;

  /// No description provided for @docDetailsType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get docDetailsType;

  /// No description provided for @docDetailsCreated.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get docDetailsCreated;

  /// No description provided for @docDetailsModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get docDetailsModified;

  /// No description provided for @docDetailsOpened.
  ///
  /// In en, this message translates to:
  /// **'Last opened'**
  String get docDetailsOpened;

  /// No description provided for @docDetailsSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get docDetailsSource;

  /// No description provided for @docDetailsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get docDetailsCategory;

  /// No description provided for @docDetailsTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get docDetailsTags;

  /// No description provided for @docDetailsLocation.
  ///
  /// In en, this message translates to:
  /// **'Stored in'**
  String get docDetailsLocation;

  /// No description provided for @docDetailsLocationValue.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA private library (this device)'**
  String get docDetailsLocationValue;

  /// No description provided for @docTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Category & tags'**
  String get docTagsTitle;

  /// No description provided for @docTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Add tags, separated by commas'**
  String get docTagsHint;

  /// No description provided for @docCategoryNone.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get docCategoryNone;

  /// No description provided for @docCategorySuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {category}'**
  String docCategorySuggested(String category);

  /// No description provided for @tagEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted'**
  String get tagEncrypted;

  /// No description provided for @tagSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get tagSigned;

  /// No description provided for @tagOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR Ready'**
  String get tagOcr;

  /// No description provided for @tagScanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get tagScanned;

  /// No description provided for @tagConverted.
  ///
  /// In en, this message translates to:
  /// **'Converted'**
  String get tagConverted;

  /// No description provided for @tagEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get tagEdited;

  /// No description provided for @categoryReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get categoryReceipts;

  /// No description provided for @categoryInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get categoryInvoices;

  /// No description provided for @categoryContracts.
  ///
  /// In en, this message translates to:
  /// **'Contracts'**
  String get categoryContracts;

  /// No description provided for @categoryIdDocuments.
  ///
  /// In en, this message translates to:
  /// **'ID Documents'**
  String get categoryIdDocuments;

  /// No description provided for @categorySchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get categorySchool;

  /// No description provided for @categoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// No description provided for @categoryForms.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get categoryForms;

  /// No description provided for @categoryBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get categoryBooks;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @sourceImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get sourceImported;

  /// No description provided for @sourceScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get sourceScan;

  /// No description provided for @sourceConverted.
  ///
  /// In en, this message translates to:
  /// **'Converted'**
  String get sourceConverted;

  /// No description provided for @sourceSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get sourceSigned;

  /// No description provided for @sourceEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get sourceEdited;

  /// No description provided for @sourceMerged.
  ///
  /// In en, this message translates to:
  /// **'Merged'**
  String get sourceMerged;

  /// No description provided for @sourceSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get sourceSplit;

  /// No description provided for @sourceCompressed.
  ///
  /// In en, this message translates to:
  /// **'Compressed'**
  String get sourceCompressed;

  /// No description provided for @sourceOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR'**
  String get sourceOcr;

  /// No description provided for @sourceRedacted.
  ///
  /// In en, this message translates to:
  /// **'Redacted'**
  String get sourceRedacted;

  /// No description provided for @sourceProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get sourceProtected;

  /// No description provided for @toolsTitle.
  ///
  /// In en, this message translates to:
  /// **'All Tools'**
  String get toolsTitle;

  /// No description provided for @toolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} document tools, offline first'**
  String toolsSubtitle(int count);

  /// No description provided for @toolsProFree.
  ///
  /// In en, this message translates to:
  /// **'PRO & FREE'**
  String get toolsProFree;

  /// No description provided for @toolsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tools (e.g. compress, sign, ocr)'**
  String get toolsSearchHint;

  /// No description provided for @toolsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 TOOL} other{{count} TOOLS}}'**
  String toolsCount(int count);

  /// No description provided for @toolsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No tool matches your search'**
  String get toolsNoResults;

  /// No description provided for @toolsRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get toolsRecent;

  /// No description provided for @toolDisabledNeedsBackend.
  ///
  /// In en, this message translates to:
  /// **'Needs the PDF NOVA cloud service (not configured)'**
  String get toolDisabledNeedsBackend;

  /// No description provided for @toolDisabledNotReady.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get toolDisabledNotReady;

  /// No description provided for @catRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get catRead;

  /// No description provided for @catCreate.
  ///
  /// In en, this message translates to:
  /// **'Create & Capture'**
  String get catCreate;

  /// No description provided for @catEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit & Markup'**
  String get catEdit;

  /// No description provided for @catSign.
  ///
  /// In en, this message translates to:
  /// **'Sign & Fill'**
  String get catSign;

  /// No description provided for @catOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize Pages'**
  String get catOrganize;

  /// No description provided for @catOptimize.
  ///
  /// In en, this message translates to:
  /// **'Optimize & Repair'**
  String get catOptimize;

  /// No description provided for @catConvert.
  ///
  /// In en, this message translates to:
  /// **'File Conversion'**
  String get catConvert;

  /// No description provided for @catSecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get catSecurity;

  /// No description provided for @catDesign.
  ///
  /// In en, this message translates to:
  /// **'Document Design'**
  String get catDesign;

  /// No description provided for @catSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart AI & OCR'**
  String get catSmart;

  /// No description provided for @chipAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chipAll;

  /// No description provided for @chipCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get chipCreate;

  /// No description provided for @chipEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get chipEdit;

  /// No description provided for @chipConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get chipConvert;

  /// No description provided for @chipOptimize.
  ///
  /// In en, this message translates to:
  /// **'Optimize'**
  String get chipOptimize;

  /// No description provided for @chipOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get chipOrganize;

  /// No description provided for @chipSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get chipSecurity;

  /// No description provided for @chipSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart'**
  String get chipSmart;

  /// No description provided for @toolReader.
  ///
  /// In en, this message translates to:
  /// **'PDF Reader'**
  String get toolReader;

  /// No description provided for @toolReaderSub.
  ///
  /// In en, this message translates to:
  /// **'Open and read any PDF'**
  String get toolReaderSub;

  /// No description provided for @toolReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read Aloud & Audio Reader'**
  String get toolReadAloud;

  /// No description provided for @toolReadAloudSub.
  ///
  /// In en, this message translates to:
  /// **'Listen to a PDF or save it as an MP3'**
  String get toolReadAloudSub;

  /// No description provided for @toolReadingMode.
  ///
  /// In en, this message translates to:
  /// **'Reading Mode'**
  String get toolReadingMode;

  /// No description provided for @toolReadingModeSub.
  ///
  /// In en, this message translates to:
  /// **'Clean, full-screen reading with a night option'**
  String get toolReadingModeSub;

  /// No description provided for @toolScan.
  ///
  /// In en, this message translates to:
  /// **'Scan to PDF'**
  String get toolScan;

  /// No description provided for @toolScanSub.
  ///
  /// In en, this message translates to:
  /// **'Scan multi-page documents with the camera'**
  String get toolScanSub;

  /// No description provided for @toolHighSpeedScan.
  ///
  /// In en, this message translates to:
  /// **'High-Speed Scan'**
  String get toolHighSpeedScan;

  /// No description provided for @toolHighSpeedScanSub.
  ///
  /// In en, this message translates to:
  /// **'Auto-capture a stack of pages hands-free'**
  String get toolHighSpeedScanSub;

  /// No description provided for @toolIdScan.
  ///
  /// In en, this message translates to:
  /// **'ID Scan'**
  String get toolIdScan;

  /// No description provided for @toolIdScanSub.
  ///
  /// In en, this message translates to:
  /// **'Both sides of an ID card on one page'**
  String get toolIdScanSub;

  /// No description provided for @toolReceiptScan.
  ///
  /// In en, this message translates to:
  /// **'Receipt Scan'**
  String get toolReceiptScan;

  /// No description provided for @toolReceiptScanSub.
  ///
  /// In en, this message translates to:
  /// **'Capture receipts and extract totals'**
  String get toolReceiptScanSub;

  /// No description provided for @toolBookScan.
  ///
  /// In en, this message translates to:
  /// **'Book Scan'**
  String get toolBookScan;

  /// No description provided for @toolBookScanSub.
  ///
  /// In en, this message translates to:
  /// **'Scan open books and split facing pages'**
  String get toolBookScanSub;

  /// No description provided for @toolImageToPdf.
  ///
  /// In en, this message translates to:
  /// **'Image to PDF'**
  String get toolImageToPdf;

  /// No description provided for @toolImageToPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Convert JPG, PNG, WEBP to PDF'**
  String get toolImageToPdfSub;

  /// No description provided for @toolTextToPdf.
  ///
  /// In en, this message translates to:
  /// **'Text to PDF'**
  String get toolTextToPdf;

  /// No description provided for @toolTextToPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Type or paste text into a clean PDF'**
  String get toolTextToPdfSub;

  /// No description provided for @toolWebToPdf.
  ///
  /// In en, this message translates to:
  /// **'Web Page to PDF'**
  String get toolWebToPdf;

  /// No description provided for @toolWebToPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Save a public web page as PDF'**
  String get toolWebToPdfSub;

  /// No description provided for @toolEditText.
  ///
  /// In en, this message translates to:
  /// **'Edit PDF'**
  String get toolEditText;

  /// No description provided for @toolEditTextSub.
  ///
  /// In en, this message translates to:
  /// **'Change text, add text and images'**
  String get toolEditTextSub;

  /// No description provided for @toolAnnotate.
  ///
  /// In en, this message translates to:
  /// **'Annotate PDF'**
  String get toolAnnotate;

  /// No description provided for @toolAnnotateSub.
  ///
  /// In en, this message translates to:
  /// **'Highlight, draw, notes, shapes & stamps'**
  String get toolAnnotateSub;

  /// No description provided for @toolAddImage.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get toolAddImage;

  /// No description provided for @toolAddImageSub.
  ///
  /// In en, this message translates to:
  /// **'Place and resize images on pages'**
  String get toolAddImageSub;

  /// No description provided for @toolWhiteout.
  ///
  /// In en, this message translates to:
  /// **'Whiteout'**
  String get toolWhiteout;

  /// No description provided for @toolWhiteoutSub.
  ///
  /// In en, this message translates to:
  /// **'Cover content visually, not securely'**
  String get toolWhiteoutSub;

  /// No description provided for @toolSign.
  ///
  /// In en, this message translates to:
  /// **'Sign PDF'**
  String get toolSign;

  /// No description provided for @toolSignSub.
  ///
  /// In en, this message translates to:
  /// **'Draw, type or import your signature'**
  String get toolSignSub;

  /// No description provided for @toolFillForms.
  ///
  /// In en, this message translates to:
  /// **'Fill Forms'**
  String get toolFillForms;

  /// No description provided for @toolFillFormsSub.
  ///
  /// In en, this message translates to:
  /// **'Complete interactive PDF forms'**
  String get toolFillFormsSub;

  /// No description provided for @toolMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge PDFs'**
  String get toolMerge;

  /// No description provided for @toolMergeSub.
  ///
  /// In en, this message translates to:
  /// **'Combine multiple PDFs into one'**
  String get toolMergeSub;

  /// No description provided for @toolSplit.
  ///
  /// In en, this message translates to:
  /// **'Split PDF'**
  String get toolSplit;

  /// No description provided for @toolSplitSub.
  ///
  /// In en, this message translates to:
  /// **'Separate by pages or ranges'**
  String get toolSplitSub;

  /// No description provided for @toolOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize Pages'**
  String get toolOrganize;

  /// No description provided for @toolOrganizeSub.
  ///
  /// In en, this message translates to:
  /// **'Reorder, rotate, duplicate or delete'**
  String get toolOrganizeSub;

  /// No description provided for @toolExtractPages.
  ///
  /// In en, this message translates to:
  /// **'Extract Pages'**
  String get toolExtractPages;

  /// No description provided for @toolExtractPagesSub.
  ///
  /// In en, this message translates to:
  /// **'Export selected pages to a new PDF'**
  String get toolExtractPagesSub;

  /// No description provided for @toolCompress.
  ///
  /// In en, this message translates to:
  /// **'Compress PDF'**
  String get toolCompress;

  /// No description provided for @toolCompressSub.
  ///
  /// In en, this message translates to:
  /// **'Make a PDF smaller for email and upload'**
  String get toolCompressSub;

  /// No description provided for @toolFlatten.
  ///
  /// In en, this message translates to:
  /// **'Flatten PDF'**
  String get toolFlatten;

  /// No description provided for @toolFlattenSub.
  ///
  /// In en, this message translates to:
  /// **'Merge annotations and forms into pages'**
  String get toolFlattenSub;

  /// No description provided for @toolRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair & Reconstruct PDF'**
  String get toolRepair;

  /// No description provided for @toolRepairSub.
  ///
  /// In en, this message translates to:
  /// **'Rebuild a damaged PDF'**
  String get toolRepairSub;

  /// No description provided for @toolPdfToJpg.
  ///
  /// In en, this message translates to:
  /// **'PDF to JPG'**
  String get toolPdfToJpg;

  /// No description provided for @toolPdfToJpgSub.
  ///
  /// In en, this message translates to:
  /// **'Export pages as JPEG images'**
  String get toolPdfToJpgSub;

  /// No description provided for @toolPdfToPng.
  ///
  /// In en, this message translates to:
  /// **'PDF to PNG'**
  String get toolPdfToPng;

  /// No description provided for @toolPdfToPngSub.
  ///
  /// In en, this message translates to:
  /// **'Export pages as lossless PNG images'**
  String get toolPdfToPngSub;

  /// No description provided for @toolPdfToText.
  ///
  /// In en, this message translates to:
  /// **'PDF to Text'**
  String get toolPdfToText;

  /// No description provided for @toolPdfToTextSub.
  ///
  /// In en, this message translates to:
  /// **'Export the text layer as TXT'**
  String get toolPdfToTextSub;

  /// No description provided for @toolOfficeToPdf.
  ///
  /// In en, this message translates to:
  /// **'Office to PDF'**
  String get toolOfficeToPdf;

  /// No description provided for @toolOfficeToPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Word, Excel and PowerPoint to PDF'**
  String get toolOfficeToPdfSub;

  /// No description provided for @toolPdfToOffice.
  ///
  /// In en, this message translates to:
  /// **'PDF to Office'**
  String get toolPdfToOffice;

  /// No description provided for @toolPdfToOfficeSub.
  ///
  /// In en, this message translates to:
  /// **'PDF to editable Word, Excel or PowerPoint'**
  String get toolPdfToOfficeSub;

  /// No description provided for @toolProtect.
  ///
  /// In en, this message translates to:
  /// **'Protect PDF'**
  String get toolProtect;

  /// No description provided for @toolProtectSub.
  ///
  /// In en, this message translates to:
  /// **'Add AES-256 password encryption'**
  String get toolProtectSub;

  /// No description provided for @toolUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock PDF'**
  String get toolUnlock;

  /// No description provided for @toolUnlockSub.
  ///
  /// In en, this message translates to:
  /// **'Remove protection with the valid password'**
  String get toolUnlockSub;

  /// No description provided for @toolRedact.
  ///
  /// In en, this message translates to:
  /// **'Redact PDF'**
  String get toolRedact;

  /// No description provided for @toolRedactSub.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove sensitive content'**
  String get toolRedactSub;

  /// No description provided for @toolMetadata.
  ///
  /// In en, this message translates to:
  /// **'Remove Metadata'**
  String get toolMetadata;

  /// No description provided for @toolMetadataSub.
  ///
  /// In en, this message translates to:
  /// **'View or remove document properties'**
  String get toolMetadataSub;

  /// No description provided for @toolWatermark.
  ///
  /// In en, this message translates to:
  /// **'Watermark'**
  String get toolWatermark;

  /// No description provided for @toolWatermarkSub.
  ///
  /// In en, this message translates to:
  /// **'Add CONFIDENTIAL, DRAFT or your own text'**
  String get toolWatermarkSub;

  /// No description provided for @toolPageNumbers.
  ///
  /// In en, this message translates to:
  /// **'Page Numbers'**
  String get toolPageNumbers;

  /// No description provided for @toolPageNumbersSub.
  ///
  /// In en, this message translates to:
  /// **'Add page numbers in any position'**
  String get toolPageNumbersSub;

  /// No description provided for @toolHeaderFooter.
  ///
  /// In en, this message translates to:
  /// **'Header & Footer'**
  String get toolHeaderFooter;

  /// No description provided for @toolHeaderFooterSub.
  ///
  /// In en, this message translates to:
  /// **'Text, logos, dates and page numbers'**
  String get toolHeaderFooterSub;

  /// No description provided for @toolStamp.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get toolStamp;

  /// No description provided for @toolStampSub.
  ///
  /// In en, this message translates to:
  /// **'Approved, draft or custom stamps'**
  String get toolStampSub;

  /// No description provided for @toolOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR Text'**
  String get toolOcr;

  /// No description provided for @toolOcrSub.
  ///
  /// In en, this message translates to:
  /// **'Extract editable text from scans'**
  String get toolOcrSub;

  /// No description provided for @toolSearchable.
  ///
  /// In en, this message translates to:
  /// **'Searchable PDF'**
  String get toolSearchable;

  /// No description provided for @toolSearchableSub.
  ///
  /// In en, this message translates to:
  /// **'Make scanned pages searchable and copyable'**
  String get toolSearchableSub;

  /// No description provided for @toolTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get toolTranslate;

  /// No description provided for @toolTranslateSub.
  ///
  /// In en, this message translates to:
  /// **'Translate a PDF’s text into another language'**
  String get toolTranslateSub;

  /// No description provided for @toolAskPdf.
  ///
  /// In en, this message translates to:
  /// **'Ask PDF'**
  String get toolAskPdf;

  /// No description provided for @toolAskPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Get answers with page references'**
  String get toolAskPdfSub;

  /// No description provided for @toolSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize PDF'**
  String get toolSummarize;

  /// No description provided for @toolSummarizeSub.
  ///
  /// In en, this message translates to:
  /// **'Key points, dates and amounts with pages'**
  String get toolSummarizeSub;

  /// No description provided for @toolCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare PDFs'**
  String get toolCompare;

  /// No description provided for @toolCompareSub.
  ///
  /// In en, this message translates to:
  /// **'Compare two PDFs and see what changed'**
  String get toolCompareSub;

  /// No description provided for @toolExtractTables.
  ///
  /// In en, this message translates to:
  /// **'Extract Tables'**
  String get toolExtractTables;

  /// No description provided for @toolExtractTablesSub.
  ///
  /// In en, this message translates to:
  /// **'Export the tables in a PDF to CSV'**
  String get toolExtractTablesSub;

  /// No description provided for @toolStudy.
  ///
  /// In en, this message translates to:
  /// **'AI Study Tools'**
  String get toolStudy;

  /// No description provided for @toolStudySub.
  ///
  /// In en, this message translates to:
  /// **'Notes, flashcards and quizzes from a PDF'**
  String get toolStudySub;

  /// No description provided for @toolMultiAi.
  ///
  /// In en, this message translates to:
  /// **'Ask Across PDFs'**
  String get toolMultiAi;

  /// No description provided for @toolMultiAiSub.
  ///
  /// In en, this message translates to:
  /// **'Ask one question across several PDFs'**
  String get toolMultiAiSub;

  /// No description provided for @toolReceiptExtract.
  ///
  /// In en, this message translates to:
  /// **'Receipt Extraction'**
  String get toolReceiptExtract;

  /// No description provided for @toolReceiptExtractSub.
  ///
  /// In en, this message translates to:
  /// **'Vendor, date, total and tax to CSV'**
  String get toolReceiptExtractSub;

  /// No description provided for @badgeHd.
  ///
  /// In en, this message translates to:
  /// **'HD'**
  String get badgeHd;

  /// No description provided for @badgeEsign.
  ///
  /// In en, this message translates to:
  /// **'ESIGN'**
  String get badgeEsign;

  /// No description provided for @badgeOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On-Device'**
  String get badgeOnDevice;

  /// No description provided for @badgeAes.
  ///
  /// In en, this message translates to:
  /// **'AES-256'**
  String get badgeAes;

  /// No description provided for @badgeAi.
  ///
  /// In en, this message translates to:
  /// **'AI Copilot'**
  String get badgeAi;

  /// No description provided for @badgeCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get badgeCloud;

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get badgeNew;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Preferences, privacy and on-device processing'**
  String get settingsSubtitle;

  /// No description provided for @settingsPlanFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get settingsPlanFree;

  /// No description provided for @settingsPlanPro.
  ///
  /// In en, this message translates to:
  /// **'Pro Member'**
  String get settingsPlanPro;

  /// No description provided for @settingsStatDocs.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get settingsStatDocs;

  /// No description provided for @settingsStatExports.
  ///
  /// In en, this message translates to:
  /// **'Exports'**
  String get settingsStatExports;

  /// No description provided for @settingsStatCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud uploads'**
  String get settingsStatCloud;

  /// No description provided for @settingsStatCloudValue.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsStatCloudValue;

  /// No description provided for @settingsStatCloudOn.
  ///
  /// In en, this message translates to:
  /// **'Opt-in'**
  String get settingsStatCloudOn;

  /// No description provided for @settingsUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get settingsUpgrade;

  /// No description provided for @settingsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get settingsManage;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Interface theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents & conversion'**
  String get settingsDocuments;

  /// No description provided for @settingsViewerMode.
  ///
  /// In en, this message translates to:
  /// **'Default viewer mode'**
  String get settingsViewerMode;

  /// No description provided for @viewerContinuous.
  ///
  /// In en, this message translates to:
  /// **'Continuous scroll'**
  String get viewerContinuous;

  /// No description provided for @viewerHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal pages'**
  String get viewerHorizontal;

  /// No description provided for @viewerSingle.
  ///
  /// In en, this message translates to:
  /// **'Single page'**
  String get viewerSingle;

  /// No description provided for @settingsSaveLocation.
  ///
  /// In en, this message translates to:
  /// **'Default save location'**
  String get settingsSaveLocation;

  /// No description provided for @settingsScanQuality.
  ///
  /// In en, this message translates to:
  /// **'Scan quality preset'**
  String get settingsScanQuality;

  /// No description provided for @scanQualityStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (150 DPI)'**
  String get scanQualityStandard;

  /// No description provided for @scanQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High (200 DPI)'**
  String get scanQualityHigh;

  /// No description provided for @scanQualityMax.
  ///
  /// In en, this message translates to:
  /// **'Super HD (300 DPI)'**
  String get scanQualityMax;

  /// No description provided for @settingsCompression.
  ///
  /// In en, this message translates to:
  /// **'PDF compression default'**
  String get settingsCompression;

  /// No description provided for @compressionLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get compressionLight;

  /// No description provided for @compressionBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get compressionBalanced;

  /// No description provided for @compressionMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get compressionMaximum;

  /// No description provided for @settingsOcrLanguage.
  ///
  /// In en, this message translates to:
  /// **'OCR language'**
  String get settingsOcrLanguage;

  /// No description provided for @ocrAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get ocrAuto;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get langFrench;

  /// No description provided for @langArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get langArabic;

  /// No description provided for @langSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get langSpanish;

  /// No description provided for @langGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get langGerman;

  /// No description provided for @langItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get langItalian;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & processing'**
  String get settingsPrivacy;

  /// No description provided for @settingsLocalFirst.
  ///
  /// In en, this message translates to:
  /// **'Local-first'**
  String get settingsLocalFirst;

  /// No description provided for @settingsCloudProcessing.
  ///
  /// In en, this message translates to:
  /// **'Cloud processing'**
  String get settingsCloudProcessing;

  /// No description provided for @settingsCloudProcessingSub.
  ///
  /// In en, this message translates to:
  /// **'Ask before each AI or cloud task'**
  String get settingsCloudProcessingSub;

  /// No description provided for @settingsCloudNote.
  ///
  /// In en, this message translates to:
  /// **'Processed on this device. Content goes to PDF NOVA only when you confirm an AI or cloud task.'**
  String get settingsCloudNote;

  /// No description provided for @settingsAutoPurge.
  ///
  /// In en, this message translates to:
  /// **'Auto-purge temporary files'**
  String get settingsAutoPurge;

  /// No description provided for @settingsAutoPurgeSub.
  ///
  /// In en, this message translates to:
  /// **'Clears temporary files after 24 hours'**
  String get settingsAutoPurgeSub;

  /// No description provided for @settingsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage footprint'**
  String get settingsStorage;

  /// No description provided for @settingsStorageSub.
  ///
  /// In en, this message translates to:
  /// **'{size} of temporary files'**
  String settingsStorageSub(String size);

  /// No description provided for @settingsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClear;

  /// No description provided for @settingsCleared.
  ///
  /// In en, this message translates to:
  /// **'Freed {size}'**
  String settingsCleared(String size);

  /// No description provided for @settingsSmartCategories.
  ///
  /// In en, this message translates to:
  /// **'Smart categories'**
  String get settingsSmartCategories;

  /// No description provided for @settingsSmartCategoriesSub.
  ///
  /// In en, this message translates to:
  /// **'From file names and text'**
  String get settingsSmartCategoriesSub;

  /// No description provided for @settingsAdPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get settingsAdPrivacy;

  /// No description provided for @settingsAi.
  ///
  /// In en, this message translates to:
  /// **'AI copilot preferences'**
  String get settingsAi;

  /// No description provided for @settingsAiEngine.
  ///
  /// In en, this message translates to:
  /// **'AI engine'**
  String get settingsAiEngine;

  /// No description provided for @settingsAiEngineCloud.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA cloud (asks before sending)'**
  String get settingsAiEngineCloud;

  /// No description provided for @settingsAiEngineOff.
  ///
  /// In en, this message translates to:
  /// **'Not configured — on-device passage finder only'**
  String get settingsAiEngineOff;

  /// No description provided for @settingsAiRetention.
  ///
  /// In en, this message translates to:
  /// **'Data retention policy'**
  String get settingsAiRetention;

  /// No description provided for @settingsAiRetentionValue.
  ///
  /// In en, this message translates to:
  /// **'No training on your files'**
  String get settingsAiRetentionValue;

  /// No description provided for @settingsAiConsentReset.
  ///
  /// In en, this message translates to:
  /// **'Reset AI consent'**
  String get settingsAiConsentReset;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General & legal'**
  String get settingsGeneral;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get settingsHelp;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settingsTerms;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About PDF NOVA'**
  String get settingsAbout;

  /// No description provided for @settingsReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get settingsReading;

  /// No description provided for @settingsKeepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep screen awake while reading'**
  String get settingsKeepAwake;

  /// No description provided for @settingsNightReading.
  ///
  /// In en, this message translates to:
  /// **'Night reading filter'**
  String get settingsNightReading;

  /// No description provided for @settingsNightReadingSub.
  ///
  /// In en, this message translates to:
  /// **'Dims the screen, not your files'**
  String get settingsNightReadingSub;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA for Android • v{version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsFooter.
  ///
  /// In en, this message translates to:
  /// **'Local-first architecture • Your documents stay on your device'**
  String get settingsFooter;

  /// No description provided for @settingsPremiumState.
  ///
  /// In en, this message translates to:
  /// **'Ads & Premium'**
  String get settingsPremiumState;

  /// No description provided for @settingsPremiumActive.
  ///
  /// In en, this message translates to:
  /// **'Pro active — no ads, unlimited operations'**
  String get settingsPremiumActive;

  /// No description provided for @settingsDebugPremium.
  ///
  /// In en, this message translates to:
  /// **'Developer: simulate Pro'**
  String get settingsDebugPremium;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About PDF NOVA'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA is a local-first document workspace for reading, scanning, editing, signing and converting PDFs.'**
  String get aboutBody;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get aboutLicenses;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpTitle;

  /// No description provided for @helpFaqOpen.
  ///
  /// In en, this message translates to:
  /// **'How do I open a PDF from another app?'**
  String get helpFaqOpen;

  /// No description provided for @helpFaqOpenA.
  ///
  /// In en, this message translates to:
  /// **'Choose “Open with” or “Share” in any app and pick PDF NOVA. The file is copied into your private PDF NOVA library.'**
  String get helpFaqOpenA;

  /// No description provided for @helpFaqCredits.
  ///
  /// In en, this message translates to:
  /// **'What are free operations?'**
  String get helpFaqCredits;

  /// No description provided for @helpFaqCreditsA.
  ///
  /// In en, this message translates to:
  /// **'Reading, searching and bookmarking are always free. Creating a new document (scan, merge, compress…) uses one free operation. You get 3 to start; watch a short ad to unlock 2 more, or go Pro for unlimited.'**
  String get helpFaqCreditsA;

  /// No description provided for @helpFaqPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Are my documents uploaded?'**
  String get helpFaqPrivacy;

  /// No description provided for @helpFaqPrivacyA.
  ///
  /// In en, this message translates to:
  /// **'No. Everything runs on your device. Only AI and cloud conversion send content, and only after you confirm.'**
  String get helpFaqPrivacyA;

  /// No description provided for @helpFaqRedact.
  ///
  /// In en, this message translates to:
  /// **'Is redaction permanent?'**
  String get helpFaqRedact;

  /// No description provided for @helpFaqRedactA.
  ///
  /// In en, this message translates to:
  /// **'Yes. Redacted pages are rebuilt as images with the marked areas removed, then PDF NOVA verifies the text can no longer be extracted.'**
  String get helpFaqRedactA;

  /// No description provided for @helpContact.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get helpContact;

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'Preparing your workspace'**
  String get splashLoading;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbGetStarted;

  /// No description provided for @onbPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your documents stay yours'**
  String get onbPrivacyTitle;

  /// No description provided for @onbPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA works on your device. Nothing is uploaded unless you choose a cloud feature, and you\'ll be asked first.'**
  String get onbPrivacyBody;

  /// No description provided for @onbScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan anything, instantly'**
  String get onbScanTitle;

  /// No description provided for @onbScanBody.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect page edges, fix perspective, clean up and export crisp multi-page PDFs.'**
  String get onbScanBody;

  /// No description provided for @onbAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask your documents'**
  String get onbAiTitle;

  /// No description provided for @onbAiBody.
  ///
  /// In en, this message translates to:
  /// **'Find answers with page citations, summarize long files and study smarter.'**
  String get onbAiBody;

  /// No description provided for @errFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'The file could not be found. It may have been moved or deleted.'**
  String get errFileNotFound;

  /// No description provided for @errPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA doesn\'t have permission to do that.'**
  String get errPermissionDenied;

  /// No description provided for @errUnsupportedFile.
  ///
  /// In en, this message translates to:
  /// **'This file type isn\'t supported.'**
  String get errUnsupportedFile;

  /// No description provided for @errCorruptPdf.
  ///
  /// In en, this message translates to:
  /// **'This PDF appears to be damaged and couldn\'t be opened.'**
  String get errCorruptPdf;

  /// No description provided for @errEncryptedPdf.
  ///
  /// In en, this message translates to:
  /// **'This PDF is password protected.'**
  String get errEncryptedPdf;

  /// No description provided for @errIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is incorrect.'**
  String get errIncorrectPassword;

  /// No description provided for @errOutOfStorage.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage space on this device.'**
  String get errOutOfStorage;

  /// No description provided for @errFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large to process on this device.'**
  String get errFileTooLarge;

  /// No description provided for @errProcessingFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while processing. Your original file is unchanged.'**
  String get errProcessingFailed;

  /// No description provided for @errConversionFailed.
  ///
  /// In en, this message translates to:
  /// **'The conversion didn\'t complete. Your original file is unchanged.'**
  String get errConversionFailed;

  /// No description provided for @errOcrFailed.
  ///
  /// In en, this message translates to:
  /// **'Text recognition failed for this document.'**
  String get errOcrFailed;

  /// No description provided for @errCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available right now.'**
  String get errCameraUnavailable;

  /// No description provided for @errAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI is unavailable. The PDF NOVA service isn\'t configured or reachable.'**
  String get errAiUnavailable;

  /// No description provided for @errAdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Ad unavailable.'**
  String get errAdUnavailable;

  /// No description provided for @errNetworkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errNetworkUnavailable;

  /// No description provided for @errNotSmaller.
  ///
  /// In en, this message translates to:
  /// **'This PDF is already well optimized — compression wouldn\'t make it smaller. Your file was kept as is.'**
  String get errNotSmaller;

  /// No description provided for @errCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get errCancelled;

  /// No description provided for @errInsufficientCredits.
  ///
  /// In en, this message translates to:
  /// **'You\'re out of free operations.'**
  String get errInsufficientCredits;

  /// No description provided for @errBillingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions aren\'t available on this device right now.'**
  String get errBillingUnavailable;

  /// No description provided for @errRedactionVerification.
  ///
  /// In en, this message translates to:
  /// **'Redaction could not be verified, so nothing was saved.'**
  String get errRedactionVerification;

  /// No description provided for @errTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errTitle;

  /// No description provided for @permCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access needed'**
  String get permCameraTitle;

  /// No description provided for @permCameraBody.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA uses the camera only to scan documents. Photos stay on this device.'**
  String get permCameraBody;

  /// No description provided for @permOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permOpenSettings;

  /// No description provided for @permDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get permDeniedTitle;

  /// No description provided for @pickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a document'**
  String get pickerTitle;

  /// No description provided for @pickerTitleMulti.
  ///
  /// In en, this message translates to:
  /// **'Choose documents'**
  String get pickerTitleMulti;

  /// No description provided for @pickerLibrary.
  ///
  /// In en, this message translates to:
  /// **'From your library'**
  String get pickerLibrary;

  /// No description provided for @pickerUseSelected.
  ///
  /// In en, this message translates to:
  /// **'Use {count, plural, =1{1 document} other{{count} documents}}'**
  String pickerUseSelected(int count);

  /// No description provided for @processingTitle.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get processingTitle;

  /// No description provided for @processingPage.
  ///
  /// In en, this message translates to:
  /// **'Processing page {page} of {total}'**
  String processingPage(int page, int total);

  /// No description provided for @processingSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving your document…'**
  String get processingSaving;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get successTitle;

  /// No description provided for @successSavedToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Saved to your PDF NOVA library'**
  String get successSavedToLibrary;

  /// No description provided for @successFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file created} other{{count} files created}}'**
  String successFiles(int count);

  /// No description provided for @viewerGoToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get viewerGoToPage;

  /// No description provided for @viewerGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get viewerGo;

  /// No description provided for @viewerPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get viewerPages;

  /// No description provided for @viewerBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get viewerBookmarks;

  /// No description provided for @viewerOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get viewerOutline;

  /// No description provided for @viewerNoBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet'**
  String get viewerNoBookmarks;

  /// No description provided for @viewerNoBookmarksBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon while reading to save a page.'**
  String get viewerNoBookmarksBody;

  /// No description provided for @viewerNoOutline.
  ///
  /// In en, this message translates to:
  /// **'This document has no outline'**
  String get viewerNoOutline;

  /// No description provided for @viewerExitReading.
  ///
  /// In en, this message translates to:
  /// **'Exit reading mode'**
  String get viewerExitReading;

  /// No description provided for @viewerLockOrientation.
  ///
  /// In en, this message translates to:
  /// **'Lock orientation'**
  String get viewerLockOrientation;

  /// No description provided for @viewerMoreTools.
  ///
  /// In en, this message translates to:
  /// **'More tools'**
  String get viewerMoreTools;

  /// No description provided for @viewerPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get viewerPrint;

  /// No description provided for @viewerOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open external link?'**
  String get viewerOpenLink;

  /// No description provided for @viewerReadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Reading progress'**
  String get viewerReadingProgress;

  /// No description provided for @viewerAddBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this page'**
  String get viewerAddBookmark;

  /// No description provided for @viewerRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get viewerRemoveBookmark;

  /// No description provided for @viewerMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get viewerMore;

  /// No description provided for @viewerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in document'**
  String get viewerSearchHint;

  /// No description provided for @viewerNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get viewerNoMatches;

  /// No description provided for @viewerPrevMatch.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get viewerPrevMatch;

  /// No description provided for @viewerNextMatch.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get viewerNextMatch;

  /// No description provided for @viewerAnnotate.
  ///
  /// In en, this message translates to:
  /// **'Annotate'**
  String get viewerAnnotate;

  /// No description provided for @viewerEditPdf.
  ///
  /// In en, this message translates to:
  /// **'Edit PDF'**
  String get viewerEditPdf;

  /// No description provided for @viewerAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get viewerAskAi;

  /// No description provided for @passwordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password required'**
  String get passwordTitle;

  /// No description provided for @passwordBody.
  ///
  /// In en, this message translates to:
  /// **'This PDF is protected. Enter its password to open it. PDF NOVA never stores it.'**
  String get passwordBody;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @premiumAccess.
  ///
  /// In en, this message translates to:
  /// **'PDFNOVA PRO ACCESS'**
  String get premiumAccess;

  /// No description provided for @premiumHeadline.
  ///
  /// In en, this message translates to:
  /// **'Do more with your documents.'**
  String get premiumHeadline;

  /// No description provided for @premiumSub.
  ///
  /// In en, this message translates to:
  /// **'Unlimited document operations, no ads, and AI copilot access.'**
  String get premiumSub;

  /// No description provided for @premiumBenefitNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads, ever'**
  String get premiumBenefitNoAds;

  /// No description provided for @premiumBenefitNoAdsBody.
  ///
  /// In en, this message translates to:
  /// **'No rewarded unlocks and no interstitials — just your work.'**
  String get premiumBenefitNoAdsBody;

  /// No description provided for @premiumBenefitUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited operations'**
  String get premiumBenefitUnlimited;

  /// No description provided for @premiumBenefitUnlimitedBody.
  ///
  /// In en, this message translates to:
  /// **'Scan, merge, compress, sign, convert and export as often as you like.'**
  String get premiumBenefitUnlimitedBody;

  /// No description provided for @premiumBenefitAi.
  ///
  /// In en, this message translates to:
  /// **'AI Copilot'**
  String get premiumBenefitAi;

  /// No description provided for @premiumBenefitAiBody.
  ///
  /// In en, this message translates to:
  /// **'Summaries, Q&A with page citations, study tools and multi-PDF questions (fair-use limits apply).'**
  String get premiumBenefitAiBody;

  /// No description provided for @premiumBenefitOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR & searchable PDFs'**
  String get premiumBenefitOcr;

  /// No description provided for @premiumBenefitOcrBody.
  ///
  /// In en, this message translates to:
  /// **'Turn scans into searchable, selectable documents on-device.'**
  String get premiumBenefitOcrBody;

  /// No description provided for @premiumBenefitSign.
  ///
  /// In en, this message translates to:
  /// **'Unlimited signing'**
  String get premiumBenefitSign;

  /// No description provided for @premiumBenefitSignBody.
  ///
  /// In en, this message translates to:
  /// **'Sign, initial and date as many documents as you need.'**
  String get premiumBenefitSignBody;

  /// No description provided for @premiumYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get premiumYearly;

  /// No description provided for @premiumMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get premiumMonthly;

  /// No description provided for @premiumPerYear.
  ///
  /// In en, this message translates to:
  /// **'{price} / year'**
  String premiumPerYear(String price);

  /// No description provided for @premiumPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String premiumPerMonth(String price);

  /// No description provided for @premiumSave.
  ///
  /// In en, this message translates to:
  /// **'SAVE {percent}%'**
  String premiumSave(int percent);

  /// No description provided for @premiumCancelAnytime.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime in Google Play.'**
  String get premiumCancelAnytime;

  /// No description provided for @premiumSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get premiumSubscribe;

  /// No description provided for @premiumProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get premiumProcessing;

  /// No description provided for @premiumContinueFree.
  ///
  /// In en, this message translates to:
  /// **'Continue with Free Version'**
  String get premiumContinueFree;

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get premiumRestore;

  /// No description provided for @premiumUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions aren\'t available yet on this build or device. PDF NOVA stays fully usable for free.'**
  String get premiumUnavailable;

  /// No description provided for @premiumWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to PDF NOVA Pro'**
  String get premiumWelcome;

  /// No description provided for @premiumWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Ads are gone and your operations are unlimited.'**
  String get premiumWelcomeBody;

  /// No description provided for @premiumFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. You were not charged.'**
  String get premiumFailed;

  /// No description provided for @premiumCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled.'**
  String get premiumCancelled;

  /// No description provided for @premiumNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No previous purchase was found for this Google account.'**
  String get premiumNothingToRestore;

  /// No description provided for @rewardTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used your free operations'**
  String get rewardTitle;

  /// No description provided for @rewardWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch ad • unlock {count}'**
  String rewardWatch(int count);

  /// No description provided for @rewardViewPremium.
  ///
  /// In en, this message translates to:
  /// **'View Premium'**
  String get rewardViewPremium;

  /// No description provided for @rewardFootnote.
  ///
  /// In en, this message translates to:
  /// **'Ad-supported PDF NOVA • your document stays open and unchanged'**
  String get rewardFootnote;

  /// No description provided for @rewardLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading ad…'**
  String get rewardLoading;

  /// No description provided for @rewardLoadingBody.
  ///
  /// In en, this message translates to:
  /// **'The ad is provided by Google. Its length and close button are controlled by the ad.'**
  String get rewardLoadingBody;

  /// No description provided for @rewardGrantedBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for supporting PDF NOVA. Your export will continue now.'**
  String get rewardGrantedBody;

  /// No description provided for @rewardDismissed.
  ///
  /// In en, this message translates to:
  /// **'Ad closed early'**
  String get rewardDismissed;

  /// No description provided for @rewardDismissedBody.
  ///
  /// In en, this message translates to:
  /// **'The ad was closed before it finished, so no operations were unlocked.'**
  String get rewardDismissedBody;

  /// No description provided for @rewardUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'No ad could be loaded right now. Your document and edits are kept — try again, or go Pro for unlimited operations.'**
  String get rewardUnavailableBody;

  /// No description provided for @creditHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No free operations left — watch an ad to unlock more} =1{Uses 1 free operation • 1 left} other{Uses 1 free operation • {count} left}}'**
  String creditHint(int count);

  /// No description provided for @outputName.
  ///
  /// In en, this message translates to:
  /// **'Output file name'**
  String get outputName;

  /// No description provided for @originalsUntouched.
  ///
  /// In en, this message translates to:
  /// **'Your original files are never modified — PDF NOVA writes a new document.'**
  String get originalsUntouched;

  /// No description provided for @reorderHandle.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get reorderHandle;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get selectNone;

  /// No description provided for @pagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get pagesLabel;

  /// No description provided for @mergeAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Merge PDFs} =1{Add one more file} other{Merge {count} files}}'**
  String mergeAction(int count);

  /// No description provided for @mergeSuccess.
  ///
  /// In en, this message translates to:
  /// **'PDFs merged'**
  String get mergeSuccess;

  /// No description provided for @mergeFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get mergeFiles;

  /// No description provided for @mergeOrder.
  ///
  /// In en, this message translates to:
  /// **'Merge order'**
  String get mergeOrder;

  /// No description provided for @mergeDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get mergeDragHint;

  /// No description provided for @mergeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add at least two PDFs'**
  String get mergeEmpty;

  /// No description provided for @mergeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Pick documents from your library or import them from your device.'**
  String get mergeEmptyBody;

  /// No description provided for @mergeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from merge'**
  String get mergeRemove;

  /// No description provided for @mergeAddFiles.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get mergeAddFiles;

  /// No description provided for @splitRanges.
  ///
  /// In en, this message translates to:
  /// **'Page ranges'**
  String get splitRanges;

  /// No description provided for @splitEveryN.
  ///
  /// In en, this message translates to:
  /// **'Every N pages'**
  String get splitEveryN;

  /// No description provided for @splitEveryPage.
  ///
  /// In en, this message translates to:
  /// **'Every page'**
  String get splitEveryPage;

  /// No description provided for @splitSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected pages'**
  String get splitSelected;

  /// No description provided for @splitRangesLabel.
  ///
  /// In en, this message translates to:
  /// **'Ranges'**
  String get splitRangesLabel;

  /// No description provided for @splitRangesHelp.
  ///
  /// In en, this message translates to:
  /// **'Each range becomes a separate PDF'**
  String get splitRangesHelp;

  /// No description provided for @splitEveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Pages per file'**
  String get splitEveryLabel;

  /// No description provided for @splitEveryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of 1 or more'**
  String get splitEveryInvalid;

  /// No description provided for @splitSelectPages.
  ///
  /// In en, this message translates to:
  /// **'Select at least one page'**
  String get splitSelectPages;

  /// No description provided for @splitTapPages.
  ///
  /// In en, this message translates to:
  /// **'Tap pages to select them'**
  String get splitTapPages;

  /// No description provided for @splitPreview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file will be created} other{{count} files will be created}}'**
  String splitPreview(int count);

  /// No description provided for @splitAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create 1 PDF} other{Create {count} PDFs}}'**
  String splitAction(int count);

  /// No description provided for @rangeSyntax.
  ///
  /// In en, this message translates to:
  /// **'Use numbers and ranges like 1-3, 5, 8-12'**
  String get rangeSyntax;

  /// No description provided for @rangeOutOfBounds.
  ///
  /// In en, this message translates to:
  /// **'Pages must be between 1 and {count}'**
  String rangeOutOfBounds(int count);

  /// No description provided for @rangeReversed.
  ///
  /// In en, this message translates to:
  /// **'A range must go from low to high (e.g. 3-7)'**
  String get rangeReversed;

  /// No description provided for @organizeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to select • long-press and drag to reorder. New pages go after the selection.'**
  String get organizeHint;

  /// No description provided for @organizeSave.
  ///
  /// In en, this message translates to:
  /// **'Save organized PDF'**
  String get organizeSave;

  /// No description provided for @organizeExtract.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Select pages to extract} =1{Extract 1 page} other{Extract {count} pages}}'**
  String organizeExtract(int count);

  /// No description provided for @organizeExtractOnly.
  ///
  /// In en, this message translates to:
  /// **'Export only the selected pages'**
  String get organizeExtractOnly;

  /// No description provided for @organizeKeepOne.
  ///
  /// In en, this message translates to:
  /// **'A PDF needs at least one page.'**
  String get organizeKeepOne;

  /// No description provided for @organizeRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get organizeRotateLeft;

  /// No description provided for @organizeRotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get organizeRotateRight;

  /// No description provided for @organizeDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get organizeDuplicate;

  /// No description provided for @imgCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No images} =1{1 image} other{{count} images}}'**
  String imgCount(int count);

  /// No description provided for @imgCreate.
  ///
  /// In en, this message translates to:
  /// **'Create PDF'**
  String get imgCreate;

  /// No description provided for @imgEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add images'**
  String get imgEmpty;

  /// No description provided for @imgEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG and WEBP images become one page each.'**
  String get imgEmptyBody;

  /// No description provided for @imgAdd.
  ///
  /// In en, this message translates to:
  /// **'Add images'**
  String get imgAdd;

  /// No description provided for @imgReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press and drag to reorder'**
  String get imgReorderHint;

  /// No description provided for @imgPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper size'**
  String get imgPaper;

  /// No description provided for @imgFitImage.
  ///
  /// In en, this message translates to:
  /// **'Fit image'**
  String get imgFitImage;

  /// No description provided for @imgOrientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get imgOrientation;

  /// No description provided for @imgAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get imgAuto;

  /// No description provided for @imgPortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get imgPortrait;

  /// No description provided for @imgLandscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get imgLandscape;

  /// No description provided for @imgMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get imgMargin;

  /// No description provided for @imgNone.
  ///
  /// In en, this message translates to:
  /// **'Add a picture from your gallery, camera or files, then drag it into place.'**
  String get imgNone;

  /// No description provided for @imgSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get imgSmall;

  /// No description provided for @imgMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get imgMedium;

  /// No description provided for @imgLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get imgLarge;

  /// No description provided for @imgFit.
  ///
  /// In en, this message translates to:
  /// **'Image fit'**
  String get imgFit;

  /// No description provided for @imgFitContain.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get imgFitContain;

  /// No description provided for @imgFitCover.
  ///
  /// In en, this message translates to:
  /// **'Fill page'**
  String get imgFitCover;

  /// No description provided for @imgFitStretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get imgFitStretch;

  /// No description provided for @imgQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get imgQuality;

  /// No description provided for @imgQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get imgQualityHigh;

  /// No description provided for @imgQualityBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get imgQualityBalanced;

  /// No description provided for @imgQualitySmall.
  ///
  /// In en, this message translates to:
  /// **'Smaller file'**
  String get imgQualitySmall;

  /// No description provided for @p2iExport.
  ///
  /// In en, this message translates to:
  /// **'Export images'**
  String get p2iExport;

  /// No description provided for @p2iExportCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Export 1 image} other{Export {count} images}}'**
  String p2iExportCount(int count);

  /// No description provided for @p2iFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get p2iFormat;

  /// No description provided for @p2iPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get p2iPages;

  /// No description provided for @p2iCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current page ({page})'**
  String p2iCurrent(int page);

  /// No description provided for @p2iResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get p2iResolution;

  /// No description provided for @p2iScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get p2iScreen;

  /// No description provided for @p2iStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get p2iStandard;

  /// No description provided for @p2iPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get p2iPrint;

  /// No description provided for @compressAbout.
  ///
  /// In en, this message translates to:
  /// **'How compression works'**
  String get compressAbout;

  /// No description provided for @compressAboutBody.
  ///
  /// In en, this message translates to:
  /// **'Light re-packs the file losslessly, so text stays selectable. Recommended and Maximum re-draw each page as an optimized image — much smaller, but text is no longer selectable or searchable. You always see the real final size, and if a file can\'t be made smaller, it\'s left untouched.'**
  String get compressAboutBody;

  /// No description provided for @compressAction.
  ///
  /// In en, this message translates to:
  /// **'Compress PDF'**
  String get compressAction;

  /// No description provided for @compressSuccess.
  ///
  /// In en, this message translates to:
  /// **'PDF compressed'**
  String get compressSuccess;

  /// No description provided for @compressOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original: {size}'**
  String compressOriginal(String size);

  /// No description provided for @compressMode.
  ///
  /// In en, this message translates to:
  /// **'Select compression mode'**
  String get compressMode;

  /// No description provided for @compressLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get compressLight;

  /// No description provided for @compressRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get compressRecommended;

  /// No description provided for @compressMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get compressMaximum;

  /// No description provided for @compressLightBody.
  ///
  /// In en, this message translates to:
  /// **'Lossless re-packing. Best for printing and documents you still need to search or copy from.'**
  String get compressLightBody;

  /// No description provided for @compressBalancedBody.
  ///
  /// In en, this message translates to:
  /// **'Best balance for email and uploads without visible degradation on screen.'**
  String get compressBalancedBody;

  /// No description provided for @compressMaximumBody.
  ///
  /// In en, this message translates to:
  /// **'Aggressive reduction for strict upload limits and slow connections.'**
  String get compressMaximumBody;

  /// No description provided for @compressKeepsText.
  ///
  /// In en, this message translates to:
  /// **'Keeps text'**
  String get compressKeepsText;

  /// No description provided for @compressRasterTag.
  ///
  /// In en, this message translates to:
  /// **'Pages as images'**
  String get compressRasterTag;

  /// No description provided for @compressLightDetail.
  ///
  /// In en, this message translates to:
  /// **'Maximum stream compression • structure rebuilt'**
  String get compressLightDetail;

  /// No description provided for @compressBalancedDetail.
  ///
  /// In en, this message translates to:
  /// **'150 DPI page images • JPEG quality 70'**
  String get compressBalancedDetail;

  /// No description provided for @compressMaximumDetail.
  ///
  /// In en, this message translates to:
  /// **'100 DPI page images • JPEG quality 50'**
  String get compressMaximumDetail;

  /// No description provided for @compressRasterWarning.
  ///
  /// In en, this message translates to:
  /// **'Text will no longer be selectable or searchable, and links, bookmarks, forms and password protection won\'t be carried over. Your original file is kept.'**
  String get compressRasterWarning;

  /// No description provided for @compressAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced compression rules'**
  String get compressAdvanced;

  /// No description provided for @compressStripMetadata.
  ///
  /// In en, this message translates to:
  /// **'Strip metadata'**
  String get compressStripMetadata;

  /// No description provided for @compressStripMetadataBody.
  ///
  /// In en, this message translates to:
  /// **'Removes author, creator and producer information'**
  String get compressStripMetadataBody;

  /// No description provided for @compressSavedPct.
  ///
  /// In en, this message translates to:
  /// **'{pct}% saved'**
  String compressSavedPct(int pct);

  /// No description provided for @compressFreed.
  ///
  /// In en, this message translates to:
  /// **'{size} freed ({pct}% reduction)'**
  String compressFreed(String size, String pct);

  /// No description provided for @compressNewDoc.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get compressNewDoc;

  /// No description provided for @compressReclaimed.
  ///
  /// In en, this message translates to:
  /// **'Storage reclaimed'**
  String get compressReclaimed;

  /// No description provided for @protectAction.
  ///
  /// In en, this message translates to:
  /// **'Lock & Protect PDF'**
  String get protectAction;

  /// No description provided for @protectInfo.
  ///
  /// In en, this message translates to:
  /// **'A new encrypted copy is made on this device. Your password and document are never uploaded.'**
  String get protectInfo;

  /// No description provided for @protectPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get protectPassword;

  /// No description provided for @protectMinLength.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get protectMinLength;

  /// No description provided for @protectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get protectConfirm;

  /// No description provided for @protectMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get protectMismatch;

  /// No description provided for @protectWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get protectWeak;

  /// No description provided for @protectFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get protectFair;

  /// No description provided for @protectStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get protectStrong;

  /// No description provided for @protectAllowPrint.
  ///
  /// In en, this message translates to:
  /// **'Allow printing'**
  String get protectAllowPrint;

  /// No description provided for @protectAllowCopy.
  ///
  /// In en, this message translates to:
  /// **'Allow copying text'**
  String get protectAllowCopy;

  /// No description provided for @protectNoRecovery.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA never stores this password and can\'t recover it. Keep it somewhere safe.'**
  String get protectNoRecovery;

  /// No description provided for @unlockAction.
  ///
  /// In en, this message translates to:
  /// **'Remove password'**
  String get unlockAction;

  /// No description provided for @unlockInfo.
  ///
  /// In en, this message translates to:
  /// **'You entered the correct password. PDF NOVA will save an unprotected copy; the protected original is kept.'**
  String get unlockInfo;

  /// No description provided for @unlockNotProtected.
  ///
  /// In en, this message translates to:
  /// **'This PDF isn\'t password protected'**
  String get unlockNotProtected;

  /// No description provided for @unlockNotProtectedBody.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to unlock.'**
  String get unlockNotProtectedBody;

  /// No description provided for @metaAction.
  ///
  /// In en, this message translates to:
  /// **'Remove metadata'**
  String get metaAction;

  /// No description provided for @metaBefore.
  ///
  /// In en, this message translates to:
  /// **'Current properties'**
  String get metaBefore;

  /// No description provided for @metaAfter.
  ///
  /// In en, this message translates to:
  /// **'Properties after cleaning'**
  String get metaAfter;

  /// No description provided for @metaNone.
  ///
  /// In en, this message translates to:
  /// **'No identifying properties found.'**
  String get metaNone;

  /// No description provided for @metaInfo.
  ///
  /// In en, this message translates to:
  /// **'The clean copy is read again and the result screen lists every property still in it. The original is untouched. Hidden text, comments and form data are not metadata: use Redact or Flatten for those.'**
  String get metaInfo;

  /// No description provided for @metaTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get metaTitle;

  /// No description provided for @metaAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get metaAuthor;

  /// No description provided for @metaSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get metaSubject;

  /// No description provided for @metaKeywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get metaKeywords;

  /// No description provided for @metaCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get metaCreator;

  /// No description provided for @metaProducer.
  ///
  /// In en, this message translates to:
  /// **'Producer'**
  String get metaProducer;

  /// No description provided for @metaCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get metaCreated;

  /// No description provided for @metaModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get metaModified;

  /// No description provided for @designApply.
  ///
  /// In en, this message translates to:
  /// **'Apply & save copy'**
  String get designApply;

  /// No description provided for @designPageWord.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get designPageWord;

  /// No description provided for @designPreset.
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get designPreset;

  /// No description provided for @designCustomText.
  ///
  /// In en, this message translates to:
  /// **'Custom text'**
  String get designCustomText;

  /// No description provided for @designAddDate.
  ///
  /// In en, this message translates to:
  /// **'Add today\'s date'**
  String get designAddDate;

  /// No description provided for @designColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get designColor;

  /// No description provided for @designPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get designPosition;

  /// No description provided for @designOpacity.
  ///
  /// In en, this message translates to:
  /// **'Opacity'**
  String get designOpacity;

  /// No description provided for @designAngle.
  ///
  /// In en, this message translates to:
  /// **'Angle'**
  String get designAngle;

  /// No description provided for @designFontSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get designFontSize;

  /// No description provided for @designFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get designFormat;

  /// No description provided for @designStartPage.
  ///
  /// In en, this message translates to:
  /// **'Start on page'**
  String get designStartPage;

  /// No description provided for @designStartNumber.
  ///
  /// In en, this message translates to:
  /// **'First number'**
  String get designStartNumber;

  /// No description provided for @designHeader.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get designHeader;

  /// No description provided for @designFooter.
  ///
  /// In en, this message translates to:
  /// **'Footer'**
  String get designFooter;

  /// No description provided for @designTokenPage.
  ///
  /// In en, this message translates to:
  /// **'+ Page number'**
  String get designTokenPage;

  /// No description provided for @designTokenTotal.
  ///
  /// In en, this message translates to:
  /// **'+ Page count'**
  String get designTokenTotal;

  /// No description provided for @designTokenDate.
  ///
  /// In en, this message translates to:
  /// **'+ Date'**
  String get designTokenDate;

  /// No description provided for @designTokenFile.
  ///
  /// In en, this message translates to:
  /// **'+ File name'**
  String get designTokenFile;

  /// No description provided for @designAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get designAlignment;

  /// No description provided for @alignLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get alignLeft;

  /// No description provided for @alignCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get alignCenter;

  /// No description provided for @alignRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get alignRight;

  /// No description provided for @posTopLeft.
  ///
  /// In en, this message translates to:
  /// **'Top left'**
  String get posTopLeft;

  /// No description provided for @posTopCenter.
  ///
  /// In en, this message translates to:
  /// **'Top center'**
  String get posTopCenter;

  /// No description provided for @posTopRight.
  ///
  /// In en, this message translates to:
  /// **'Top right'**
  String get posTopRight;

  /// No description provided for @posCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get posCenter;

  /// No description provided for @posBottomLeft.
  ///
  /// In en, this message translates to:
  /// **'Bottom left'**
  String get posBottomLeft;

  /// No description provided for @posBottomCenter.
  ///
  /// In en, this message translates to:
  /// **'Bottom center'**
  String get posBottomCenter;

  /// No description provided for @posBottomRight.
  ///
  /// In en, this message translates to:
  /// **'Bottom right'**
  String get posBottomRight;

  /// No description provided for @flattenAction.
  ///
  /// In en, this message translates to:
  /// **'Flatten & save copy'**
  String get flattenAction;

  /// No description provided for @flattenInfo.
  ///
  /// In en, this message translates to:
  /// **'Merges form fields, annotations and signatures into the page so they look the same everywhere and can\'t be changed.'**
  String get flattenInfo;

  /// No description provided for @flattenWarning.
  ///
  /// In en, this message translates to:
  /// **'Flattening reduces editability: fields can no longer be filled and annotations can\'t be edited. PDF NOVA saves a new copy and keeps your original.'**
  String get flattenWarning;

  /// No description provided for @repairAction.
  ///
  /// In en, this message translates to:
  /// **'Repair & save copy'**
  String get repairAction;

  /// No description provided for @repairInfo.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA re-reads the file with a tolerant PDF engine and writes a clean new structure. This fixes many damaged files (broken cross-reference tables, truncated saves). Files that can\'t be opened at all can\'t be repaired on-device.'**
  String get repairInfo;

  /// No description provided for @pdfToTextAction.
  ///
  /// In en, this message translates to:
  /// **'Export text'**
  String get pdfToTextAction;

  /// No description provided for @pdfToTextInfo.
  ///
  /// In en, this message translates to:
  /// **'Exports the document\'s text to a .txt file, page by page. Scanned pages are read with OCR on your phone.'**
  String get pdfToTextInfo;

  /// No description provided for @textToPdfHint.
  ///
  /// In en, this message translates to:
  /// **'Type or paste your text…'**
  String get textToPdfHint;

  /// No description provided for @textToPdfPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get textToPdfPaste;

  /// No description provided for @alignJustify.
  ///
  /// In en, this message translates to:
  /// **'Justify'**
  String get alignJustify;

  /// No description provided for @errAlreadySearchable.
  ///
  /// In en, this message translates to:
  /// **'This document already has selectable text on the selected pages — no OCR needed.'**
  String get errAlreadySearchable;

  /// No description provided for @errNoTextFound.
  ///
  /// In en, this message translates to:
  /// **'No text was found. Try another language, or scan the page again with better light.'**
  String get errNoTextFound;

  /// No description provided for @scanModeDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get scanModeDocument;

  /// No description provided for @scanModeBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch / Multi-Page'**
  String get scanModeBatch;

  /// No description provided for @scanModeReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get scanModeReceipt;

  /// No description provided for @scanModeId.
  ///
  /// In en, this message translates to:
  /// **'ID Card'**
  String get scanModeId;

  /// No description provided for @scanModeBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get scanModeBook;

  /// No description provided for @scanModeBusinessCard.
  ///
  /// In en, this message translates to:
  /// **'Business Card'**
  String get scanModeBusinessCard;

  /// No description provided for @scanModeWhiteboard.
  ///
  /// In en, this message translates to:
  /// **'Whiteboard'**
  String get scanModeWhiteboard;

  /// No description provided for @scanFlashAuto.
  ///
  /// In en, this message translates to:
  /// **'AUTO'**
  String get scanFlashAuto;

  /// No description provided for @scanFlashOn.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get scanFlashOn;

  /// No description provided for @scanFlashOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get scanFlashOff;

  /// No description provided for @scanAutoScan.
  ///
  /// In en, this message translates to:
  /// **'Auto Scan'**
  String get scanAutoScan;

  /// No description provided for @scanGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get scanGrid;

  /// No description provided for @scanCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture page'**
  String get scanCapture;

  /// No description provided for @scanImportGallery.
  ///
  /// In en, this message translates to:
  /// **'Import from gallery'**
  String get scanImportGallery;

  /// No description provided for @scanImportInstead.
  ///
  /// In en, this message translates to:
  /// **'Import photos instead'**
  String get scanImportInstead;

  /// No description provided for @scanReview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Review (1)} other{Review ({count})}}'**
  String scanReview(int count);

  /// No description provided for @scanLookingForEdges.
  ///
  /// In en, this message translates to:
  /// **'Point at a document'**
  String get scanLookingForEdges;

  /// No description provided for @scanAlign.
  ///
  /// In en, this message translates to:
  /// **'Hold steady…'**
  String get scanAlign;

  /// No description provided for @scanDocumentDetected.
  ///
  /// In en, this message translates to:
  /// **'Document detected (Page {page})'**
  String scanDocumentDetected(int page);

  /// No description provided for @scanHoldSteadyAuto.
  ///
  /// In en, this message translates to:
  /// **'Hold steady • capturing page {page}'**
  String scanHoldSteadyAuto(int page);

  /// No description provided for @scanIdFront.
  ///
  /// In en, this message translates to:
  /// **'Place the FRONT of the card inside the frame'**
  String get scanIdFront;

  /// No description provided for @scanIdBack.
  ///
  /// In en, this message translates to:
  /// **'Now flip the card: place the BACK inside the frame'**
  String get scanIdBack;

  /// No description provided for @scanIdFrontLabel.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get scanIdFrontLabel;

  /// No description provided for @scanIdBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get scanIdBackLabel;

  /// No description provided for @scanDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this scan?'**
  String get scanDiscardTitle;

  /// No description provided for @scanDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 captured page will be deleted.} other{{count} captured pages will be deleted.}}'**
  String scanDiscardBody(int count);

  /// No description provided for @scanDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get scanDiscard;

  /// No description provided for @scanReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review scan'**
  String get scanReviewTitle;

  /// No description provided for @scanNoPages.
  ///
  /// In en, this message translates to:
  /// **'No pages yet'**
  String get scanNoPages;

  /// No description provided for @scanRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get scanRetake;

  /// No description provided for @scanSmartFilters.
  ///
  /// In en, this message translates to:
  /// **'Smart Filters'**
  String get scanSmartFilters;

  /// No description provided for @scanAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get scanAdjust;

  /// No description provided for @scanBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get scanBrightness;

  /// No description provided for @scanContrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get scanContrast;

  /// No description provided for @scanSharpen.
  ///
  /// In en, this message translates to:
  /// **'Sharpen text'**
  String get scanSharpen;

  /// No description provided for @scanReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get scanReset;

  /// No description provided for @filterOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get filterOriginal;

  /// No description provided for @filterEnhanced.
  ///
  /// In en, this message translates to:
  /// **'Enhanced'**
  String get filterEnhanced;

  /// No description provided for @filterBw.
  ///
  /// In en, this message translates to:
  /// **'B&W Doc'**
  String get filterBw;

  /// No description provided for @filterGrayscale.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get filterGrayscale;

  /// No description provided for @filterColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get filterColor;

  /// No description provided for @scanFilterAppliedAll.
  ///
  /// In en, this message translates to:
  /// **'Filter applied to all pages'**
  String get scanFilterAppliedAll;

  /// No description provided for @scanCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get scanCrop;

  /// No description provided for @scanRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get scanRotate;

  /// No description provided for @scanCleanUp.
  ///
  /// In en, this message translates to:
  /// **'Clean Up'**
  String get scanCleanUp;

  /// No description provided for @scanAddPage.
  ///
  /// In en, this message translates to:
  /// **'Add Page'**
  String get scanAddPage;

  /// No description provided for @scanExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get scanExportPdf;

  /// No description provided for @scanDeletePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this page?'**
  String get scanDeletePageTitle;

  /// No description provided for @scanDeletePageBody.
  ///
  /// In en, this message translates to:
  /// **'The captured photo will be removed from this scan.'**
  String get scanDeletePageBody;

  /// No description provided for @scanAutoRectified.
  ///
  /// In en, this message translates to:
  /// **'Auto-Rectified'**
  String get scanAutoRectified;

  /// No description provided for @scanPinchHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch or double tap to inspect'**
  String get scanPinchHint;

  /// No description provided for @scanCorner.
  ///
  /// In en, this message translates to:
  /// **'Corner {n}'**
  String scanCorner(int n);

  /// No description provided for @scanFullPage.
  ///
  /// In en, this message translates to:
  /// **'Full page'**
  String get scanFullPage;

  /// No description provided for @scanDetectEdges.
  ///
  /// In en, this message translates to:
  /// **'Detect edges'**
  String get scanDetectEdges;

  /// No description provided for @scanNoEdges.
  ///
  /// In en, this message translates to:
  /// **'No page edges found — adjust the corners manually.'**
  String get scanNoEdges;

  /// No description provided for @scanExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Save scan'**
  String get scanExportTitle;

  /// No description provided for @scanIdLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get scanIdLayout;

  /// No description provided for @scanIdOnePage.
  ///
  /// In en, this message translates to:
  /// **'Both sides on one page'**
  String get scanIdOnePage;

  /// No description provided for @scanIdTwoPages.
  ///
  /// In en, this message translates to:
  /// **'Two pages'**
  String get scanIdTwoPages;

  /// No description provided for @scanIdPrivacy.
  ///
  /// In en, this message translates to:
  /// **'ID scans stay on this device. PDF NOVA never uploads or reads identity data from them.'**
  String get scanIdPrivacy;

  /// No description provided for @scanMakeSearchable.
  ///
  /// In en, this message translates to:
  /// **'Make searchable (OCR)'**
  String get scanMakeSearchable;

  /// No description provided for @scanMakeSearchableBody.
  ///
  /// In en, this message translates to:
  /// **'Adds hidden, selectable text so you can search and copy.'**
  String get scanMakeSearchableBody;

  /// No description provided for @scanOcrNotForIdCompose.
  ///
  /// In en, this message translates to:
  /// **'Not available for the combined ID layout.'**
  String get scanOcrNotForIdCompose;

  /// No description provided for @scanOnDeviceNote.
  ///
  /// In en, this message translates to:
  /// **'Processing and text recognition run on this device.'**
  String get scanOnDeviceNote;

  /// No description provided for @scanExtractReceipt.
  ///
  /// In en, this message translates to:
  /// **'Extract vendor, date, total and tax'**
  String get scanExtractReceipt;

  /// No description provided for @ocrRecognizing.
  ///
  /// In en, this message translates to:
  /// **'Recognizing text…'**
  String get ocrRecognizing;

  /// No description provided for @ocrAddingLayer.
  ///
  /// In en, this message translates to:
  /// **'Adding searchable text layer…'**
  String get ocrAddingLayer;

  /// No description provided for @ocrCreateSearchable.
  ///
  /// In en, this message translates to:
  /// **'Create searchable PDF'**
  String get ocrCreateSearchable;

  /// No description provided for @ocrExtractText.
  ///
  /// In en, this message translates to:
  /// **'Extract text'**
  String get ocrExtractText;

  /// No description provided for @ocrModeText.
  ///
  /// In en, this message translates to:
  /// **'Extract text'**
  String get ocrModeText;

  /// No description provided for @ocrModeSearchable.
  ///
  /// In en, this message translates to:
  /// **'Searchable PDF'**
  String get ocrModeSearchable;

  /// No description provided for @ocrTextInfo.
  ///
  /// In en, this message translates to:
  /// **'Recognizes text on each page and saves it as a .txt file you can copy, share or search.'**
  String get ocrTextInfo;

  /// No description provided for @ocrSearchableInfo.
  ///
  /// In en, this message translates to:
  /// **'Keeps every page exactly as it looks and adds an invisible text layer, so the PDF becomes searchable and selectable. PDF NOVA checks the result before saving.'**
  String get ocrSearchableInfo;

  /// No description provided for @ocrOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Runs on this device — nothing is uploaded. English, French, Spanish, German and Italian are read by Google ML Kit\'s Latin-script recognizer; Arabic by Tesseract.'**
  String get ocrOnDevice;

  /// No description provided for @ocrVerified.
  ///
  /// In en, this message translates to:
  /// **'Search & selection verified'**
  String get ocrVerified;

  /// No description provided for @ocrSummary.
  ///
  /// In en, this message translates to:
  /// **'{recognized, plural, =1{1 page recognized} other{{recognized} pages recognized}} • {skipped} already had text'**
  String ocrSummary(int recognized, int skipped);

  /// No description provided for @ocrResult.
  ///
  /// In en, this message translates to:
  /// **'Recognized text'**
  String get ocrResult;

  /// No description provided for @receiptExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get receiptExportCsv;

  /// No description provided for @receiptReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the receipt…'**
  String get receiptReading;

  /// No description provided for @receiptReview.
  ///
  /// In en, this message translates to:
  /// **'Check the extracted fields and correct anything that\'s off. They\'re suggestions, not verified data.'**
  String get receiptReview;

  /// No description provided for @receiptNothingFound.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA couldn\'t find receipt fields. You can type them in and export anyway.'**
  String get receiptNothingFound;

  /// No description provided for @receiptVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get receiptVendor;

  /// No description provided for @receiptDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get receiptDate;

  /// No description provided for @receiptTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get receiptTotal;

  /// No description provided for @receiptTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get receiptTax;

  /// No description provided for @receiptCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get receiptCurrency;

  /// No description provided for @receiptInvoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get receiptInvoiceNo;

  /// No description provided for @annHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get annHighlight;

  /// No description provided for @annUnderline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get annUnderline;

  /// No description provided for @annStrike.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get annStrike;

  /// No description provided for @annPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get annPen;

  /// No description provided for @annMarker.
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get annMarker;

  /// No description provided for @annNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get annNote;

  /// No description provided for @annTextBox.
  ///
  /// In en, this message translates to:
  /// **'Text box'**
  String get annTextBox;

  /// No description provided for @annRect.
  ///
  /// In en, this message translates to:
  /// **'Rectangle'**
  String get annRect;

  /// No description provided for @annCircle.
  ///
  /// In en, this message translates to:
  /// **'Ellipse'**
  String get annCircle;

  /// No description provided for @annLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get annLine;

  /// No description provided for @annArrow.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get annArrow;

  /// No description provided for @annStamp.
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get annStamp;

  /// No description provided for @annWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get annWidth;

  /// No description provided for @annHintMarkup.
  ///
  /// In en, this message translates to:
  /// **'Drag across text to mark it. On scanned pages the dragged area is marked.'**
  String get annHintMarkup;

  /// No description provided for @annHintDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw with your finger.'**
  String get annHintDraw;

  /// No description provided for @annHintTap.
  ///
  /// In en, this message translates to:
  /// **'Tap the page where it should go.'**
  String get annHintTap;

  /// No description provided for @annHintWhiteout.
  ///
  /// In en, this message translates to:
  /// **'Drag to cover an area. Tap a cover to move, resize, recolor, duplicate or delete it.'**
  String get annHintWhiteout;

  /// No description provided for @annHintShape.
  ///
  /// In en, this message translates to:
  /// **'Drag on the page to draw.'**
  String get annHintShape;

  /// No description provided for @editTabEditText.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get editTabEditText;

  /// No description provided for @editTabAddText.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get editTabAddText;

  /// No description provided for @editTabImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get editTabImage;

  /// No description provided for @editTabErase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get editTabErase;

  /// No description provided for @editTabShape.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get editTabShape;

  /// No description provided for @editTabSelect.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get editTabSelect;

  /// No description provided for @editAddTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get editAddTextTitle;

  /// No description provided for @editTextHint.
  ///
  /// In en, this message translates to:
  /// **'Type your text'**
  String get editTextHint;

  /// No description provided for @editNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Sticky note'**
  String get editNoteTitle;

  /// No description provided for @editNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get editNoteHint;

  /// No description provided for @editExistingTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get editExistingTitle;

  /// No description provided for @editExistingBody.
  ///
  /// In en, this message translates to:
  /// **'Your text replaces this one in the PDF, in the same font, size and colour.'**
  String get editExistingBody;

  /// No description provided for @editDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Delete this text'**
  String get editDeleteText;

  /// No description provided for @editExistingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap outlined text to change it, or drag it to move.'**
  String get editExistingHint;

  /// No description provided for @editLoadingText.
  ///
  /// In en, this message translates to:
  /// **'Finding editable text…'**
  String get editLoadingText;

  /// No description provided for @editNoTextObjects.
  ///
  /// In en, this message translates to:
  /// **'No editable text on this page (it may be a scan). Use Add text instead.'**
  String get editNoTextObjects;

  /// No description provided for @editWhiteoutWarning.
  ///
  /// In en, this message translates to:
  /// **'Whiteout only covers content visually. To remove it for good, use Redact.'**
  String get editWhiteoutWarning;

  /// No description provided for @editSave.
  ///
  /// In en, this message translates to:
  /// **'Save as new PDF'**
  String get editSave;

  /// No description provided for @editSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move. Handles resize and rotate.'**
  String get editSelectionHint;

  /// No description provided for @editTypography.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get editTypography;

  /// No description provided for @editEditText.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editEditText;

  /// No description provided for @editBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get editBold;

  /// No description provided for @editItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get editItalic;

  /// No description provided for @editSerif.
  ///
  /// In en, this message translates to:
  /// **'Serif'**
  String get editSerif;

  /// No description provided for @editSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller'**
  String get editSmaller;

  /// No description provided for @editLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get editLarger;

  /// No description provided for @editPrevPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get editPrevPage;

  /// No description provided for @editNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get editNextPage;

  /// No description provided for @formsSave.
  ///
  /// In en, this message translates to:
  /// **'Save filled PDF'**
  String get formsSave;

  /// No description provided for @formsFlatten.
  ///
  /// In en, this message translates to:
  /// **'Flatten after filling'**
  String get formsFlatten;

  /// No description provided for @formsFlattenBody.
  ///
  /// In en, this message translates to:
  /// **'Fields become part of the page and can no longer be edited.'**
  String get formsFlattenBody;

  /// No description provided for @formsNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No fillable fields'**
  String get formsNoneTitle;

  /// No description provided for @formsNoneBody.
  ///
  /// In en, this message translates to:
  /// **'This PDF has no form fields. You can still type onto it with Add text.'**
  String get formsNoneBody;

  /// No description provided for @formsOther.
  ///
  /// In en, this message translates to:
  /// **'Other fields'**
  String get formsOther;

  /// No description provided for @formsReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only field'**
  String get formsReadOnly;

  /// No description provided for @formsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 fillable field} other{{count} fillable fields}}'**
  String formsCount(int count);

  /// No description provided for @commonPageN.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String commonPageN(int n);

  /// No description provided for @redactInfo.
  ///
  /// In en, this message translates to:
  /// **'Marked areas are removed for good. Pages with marks are rebuilt as images, so their text is no longer selectable.'**
  String get redactInfo;

  /// No description provided for @redactSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find text to redact (name, number…)'**
  String get redactSearchHint;

  /// No description provided for @redactMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all matches'**
  String get redactMarkAll;

  /// No description provided for @redactClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all marks'**
  String get redactClearAll;

  /// No description provided for @redactHint.
  ///
  /// In en, this message translates to:
  /// **'Drag on the page to add a box. Tap a box to move, resize or delete it.'**
  String get redactHint;

  /// No description provided for @redactProcessing.
  ///
  /// In en, this message translates to:
  /// **'Redacting pages…'**
  String get redactProcessing;

  /// No description provided for @redactVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying redaction…'**
  String get redactVerifying;

  /// No description provided for @redactApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Apply redactions} =1{Apply 1 redaction} other{Apply {count} redactions}}'**
  String redactApply(int count);

  /// No description provided for @redactMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match for “{term}” marked} other{{count} matches for “{term}” marked}}'**
  String redactMatches(int count, String term);

  /// No description provided for @redactNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No selectable text matches “{term}”. Scanned pages need OCR first, or mark the area by hand.'**
  String redactNoMatches(String term);

  /// No description provided for @signApply.
  ///
  /// In en, this message translates to:
  /// **'Apply & save'**
  String get signApply;

  /// No description provided for @signType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get signType;

  /// No description provided for @signClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get signClear;

  /// No description provided for @signUse.
  ///
  /// In en, this message translates to:
  /// **'Place on page'**
  String get signUse;

  /// No description provided for @signTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type your name'**
  String get signTypeHint;

  /// No description provided for @signPadLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature pad. Draw your signature with one finger.'**
  String get signPadLabel;

  /// No description provided for @signInkColor.
  ///
  /// In en, this message translates to:
  /// **'Ink colour'**
  String get signInkColor;

  /// No description provided for @signKindSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signKindSignature;

  /// No description provided for @signKindInitials.
  ///
  /// In en, this message translates to:
  /// **'Initials'**
  String get signKindInitials;

  /// No description provided for @signFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get signFieldDate;

  /// No description provided for @signFieldText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get signFieldText;

  /// No description provided for @signFieldCheck.
  ///
  /// In en, this message translates to:
  /// **'Checkmark'**
  String get signFieldCheck;

  /// No description provided for @signDeleteSaved.
  ///
  /// In en, this message translates to:
  /// **'Delete saved signature?'**
  String get signDeleteSaved;

  /// No description provided for @signDeleteSavedBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from this device. Documents already signed are not changed.'**
  String get signDeleteSavedBody;

  /// No description provided for @signAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get signAddNew;

  /// No description provided for @signAddNewBody.
  ///
  /// In en, this message translates to:
  /// **'Draw, type or photo'**
  String get signAddNewBody;

  /// No description provided for @signNotDigital.
  ///
  /// In en, this message translates to:
  /// **'Image signature — not a certificate-based digital signature.'**
  String get signNotDigital;

  /// No description provided for @editDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get editDiscardTitle;

  /// No description provided for @editDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your edits haven\'t been saved. The original PDF is never changed.'**
  String get editDiscardBody;

  /// No description provided for @readPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get readPlay;

  /// No description provided for @readPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get readPause;

  /// No description provided for @readPrevSentence.
  ///
  /// In en, this message translates to:
  /// **'Previous sentence'**
  String get readPrevSentence;

  /// No description provided for @readNextSentence.
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get readNextSentence;

  /// No description provided for @readNoText.
  ///
  /// In en, this message translates to:
  /// **'This page has no text layer (it may be a scan). Run OCR to make it readable.'**
  String get readNoText;

  /// No description provided for @readNoVoice.
  ///
  /// In en, this message translates to:
  /// **'No voice for “{lang}” is installed. Add one in Android settings → Text-to-speech.'**
  String readNoVoice(String lang);

  /// No description provided for @readSentenceOf.
  ///
  /// In en, this message translates to:
  /// **'Sentence {n} of {total}'**
  String readSentenceOf(int n, int total);

  /// No description provided for @compareOriginal.
  ///
  /// In en, this message translates to:
  /// **'Baseline'**
  String get compareOriginal;

  /// No description provided for @compareRevised.
  ///
  /// In en, this message translates to:
  /// **'Revised'**
  String get compareRevised;

  /// No description provided for @compareChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get compareChoose;

  /// No description provided for @compareRun.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareRun;

  /// No description provided for @comparePagesChanged.
  ///
  /// In en, this message translates to:
  /// **'Pages changed'**
  String get comparePagesChanged;

  /// No description provided for @compareWordsAdded.
  ///
  /// In en, this message translates to:
  /// **'Words added'**
  String get compareWordsAdded;

  /// No description provided for @compareWordsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Words removed'**
  String get compareWordsRemoved;

  /// No description provided for @compareIdentical.
  ///
  /// In en, this message translates to:
  /// **'No text differences'**
  String get compareIdentical;

  /// No description provided for @compareIdenticalBody.
  ///
  /// In en, this message translates to:
  /// **'The text on every page matches. Images and colours are not compared.'**
  String get compareIdenticalBody;

  /// No description provided for @compareNoTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to compare'**
  String get compareNoTextTitle;

  /// No description provided for @compareNoTextBody.
  ///
  /// In en, this message translates to:
  /// **'At least one PDF has no text layer (it may be a scan). Run OCR on it first.'**
  String get compareNoTextBody;

  /// No description provided for @compareOnlyOriginal.
  ///
  /// In en, this message translates to:
  /// **'Only in original'**
  String get compareOnlyOriginal;

  /// No description provided for @compareOnlyRevised.
  ///
  /// In en, this message translates to:
  /// **'Only in revised'**
  String get compareOnlyRevised;

  /// No description provided for @compareChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change} other{{count} changes}}'**
  String compareChanges(int count);

  /// No description provided for @compareSemantics.
  ///
  /// In en, this message translates to:
  /// **'Differences: added text is highlighted green, removed text is struck through in red.'**
  String get compareSemantics;

  /// No description provided for @tablesScanning.
  ///
  /// In en, this message translates to:
  /// **'Looking for tables… page {n} of {total}'**
  String tablesScanning(int n, int total);

  /// No description provided for @tablesExport.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Export CSV} =1{Export 1 table as CSV} other{Export {count} tables as CSV}}'**
  String tablesExport(int count);

  /// No description provided for @tablesTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {page} · {rows} rows × {cols} columns'**
  String tablesTableLabel(int page, int rows, int cols);

  /// No description provided for @tablesMoreRows.
  ///
  /// In en, this message translates to:
  /// **'+{count} more rows in the CSV'**
  String tablesMoreRows(int count);

  /// No description provided for @tablesHint.
  ///
  /// In en, this message translates to:
  /// **'Tables are detected from text alignment. Check the preview; tap a table to include or exclude it.'**
  String get tablesHint;

  /// No description provided for @tablesNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No tables found'**
  String get tablesNoneTitle;

  /// No description provided for @tablesNoneBody.
  ///
  /// In en, this message translates to:
  /// **'No aligned rows and columns were detected in this PDF\'s text.'**
  String get tablesNoneBody;

  /// No description provided for @tablesNoTextTitle.
  ///
  /// In en, this message translates to:
  /// **'No text to analyse'**
  String get tablesNoTextTitle;

  /// No description provided for @tablesNoTextBody.
  ///
  /// In en, this message translates to:
  /// **'This PDF has no text layer (it may be a scan). Run OCR first, then try again.'**
  String get tablesNoTextBody;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask your PDF'**
  String get aiTitle;

  /// No description provided for @aiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search, cite and summarise'**
  String get aiSubtitle;

  /// No description provided for @aiName.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Intelligence'**
  String get aiName;

  /// No description provided for @aiIndexed.
  ///
  /// In en, this message translates to:
  /// **'Text indexed'**
  String get aiIndexed;

  /// No description provided for @aiNoTextLayer.
  ///
  /// In en, this message translates to:
  /// **'No text layer'**
  String get aiNoTextLayer;

  /// No description provided for @aiIndexing.
  ///
  /// In en, this message translates to:
  /// **'Reading pages… {n} of {total}'**
  String aiIndexing(int n, int total);

  /// No description provided for @aiModeLocal.
  ///
  /// In en, this message translates to:
  /// **'Private on-device search'**
  String get aiModeLocal;

  /// No description provided for @aiModeLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves your phone. Answers are passages quoted from the document with their page numbers — not AI-generated text.'**
  String get aiModeLocalBody;

  /// No description provided for @aiModeLocalBodyCanEnable.
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves your phone. Answers are quoted passages with page numbers. Turn on PDF NOVA AI for written answers.'**
  String get aiModeLocalBodyCanEnable;

  /// No description provided for @aiModeCloud.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA AI is on'**
  String get aiModeCloud;

  /// No description provided for @aiModeCloudBody.
  ///
  /// In en, this message translates to:
  /// **'Only the passages relevant to your question are sent to PDF NOVA\'s server to write a cited answer. They are not stored or used for training. Turn off anytime in Settings.'**
  String get aiModeCloudBody;

  /// No description provided for @aiEnableCloud.
  ///
  /// In en, this message translates to:
  /// **'Turn on PDF NOVA AI'**
  String get aiEnableCloud;

  /// No description provided for @aiConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send passages to PDF NOVA AI?'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentBody.
  ///
  /// In en, this message translates to:
  /// **'To write answers, PDF NOVA sends the parts of your document that match your question (not the whole file) to PDF NOVA\'s server, which uses an AI model to reply. Nothing is kept after the answer is returned, and nothing is used for training or ads. You can turn this off in Settings.'**
  String get aiConsentBody;

  /// No description provided for @aiConsentAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get aiConsentAllow;

  /// No description provided for @aiConsentNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get aiConsentNotNow;

  /// No description provided for @aiInsights.
  ///
  /// In en, this message translates to:
  /// **'Document insights'**
  String get aiInsights;

  /// No description provided for @aiSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get aiSummarize;

  /// No description provided for @aiKeyRisks.
  ///
  /// In en, this message translates to:
  /// **'Key risks'**
  String get aiKeyRisks;

  /// No description provided for @aiStudyCards.
  ///
  /// In en, this message translates to:
  /// **'Study cards'**
  String get aiStudyCards;

  /// No description provided for @aiTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get aiTranslate;

  /// No description provided for @aiKeySentences.
  ///
  /// In en, this message translates to:
  /// **'Key sentences'**
  String get aiKeySentences;

  /// No description provided for @aiFindDates.
  ///
  /// In en, this message translates to:
  /// **'Find dates'**
  String get aiFindDates;

  /// No description provided for @aiFindAmounts.
  ///
  /// In en, this message translates to:
  /// **'Find amounts'**
  String get aiFindAmounts;

  /// No description provided for @aiFindNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get aiFindNone;

  /// No description provided for @aiPromptSummary.
  ///
  /// In en, this message translates to:
  /// **'Summarize this document in a few short paragraphs.'**
  String get aiPromptSummary;

  /// No description provided for @aiPromptRisks.
  ///
  /// In en, this message translates to:
  /// **'What are the key risks, obligations and deadlines in this document?'**
  String get aiPromptRisks;

  /// No description provided for @aiPromptStudy.
  ///
  /// In en, this message translates to:
  /// **'Create study flashcards (question and answer) from this document.'**
  String get aiPromptStudy;

  /// No description provided for @aiPromptTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate the key content of this document.'**
  String get aiPromptTranslate;

  /// No description provided for @aiInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about this document'**
  String get aiInputHint;

  /// No description provided for @aiInputHintLocal.
  ///
  /// In en, this message translates to:
  /// **'Search this document (e.g. late payment)'**
  String get aiInputHintLocal;

  /// No description provided for @aiSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiSend;

  /// No description provided for @aiTagLocal.
  ///
  /// In en, this message translates to:
  /// **'On-device'**
  String get aiTagLocal;

  /// No description provided for @aiTagCloud.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA AI'**
  String get aiTagCloud;

  /// No description provided for @aiPassagesIntro.
  ///
  /// In en, this message translates to:
  /// **'Best matching passages:'**
  String get aiPassagesIntro;

  /// No description provided for @aiNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No passage matches those words. Try other terms.'**
  String get aiNoMatches;

  /// No description provided for @aiNoTextTitle.
  ///
  /// In en, this message translates to:
  /// **'No text to search'**
  String get aiNoTextTitle;

  /// No description provided for @aiNoTextBody.
  ///
  /// In en, this message translates to:
  /// **'No text could be read from this PDF, even with OCR. Try OCR with another language.'**
  String get aiNoTextBody;

  /// No description provided for @aiGeneratedNote.
  ///
  /// In en, this message translates to:
  /// **'Generated by AI from the cited pages. Check important details in the document.'**
  String get aiGeneratedNote;

  /// No description provided for @aiListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get aiListen;

  /// No description provided for @aiOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open {label}'**
  String aiOpenPage(String label);

  /// No description provided for @webConvert.
  ///
  /// In en, this message translates to:
  /// **'Save page as PDF'**
  String get webConvert;

  /// No description provided for @webDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading and rendering the page…'**
  String get webDownloading;

  /// No description provided for @webInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a web address, like example.com/page'**
  String get webInvalidUrl;

  /// No description provided for @webPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your phone downloads the page directly. PDF NOVA\'s servers are not involved.'**
  String get webPrivacy;

  /// No description provided for @webLimits.
  ///
  /// In en, this message translates to:
  /// **'The page prints as the site shows it to this phone. PDF NOVA never bypasses sign-ins, paywalls or site restrictions, so such pages may be incomplete. Pages built by scripts may not render fully: check the result before sharing.'**
  String get webLimits;

  /// No description provided for @convertRun.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convertRun;

  /// No description provided for @convertUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading and converting…'**
  String get convertUploading;

  /// No description provided for @convertChooseOffice.
  ///
  /// In en, this message translates to:
  /// **'Choose a Word, Excel or PowerPoint file'**
  String get convertChooseOffice;

  /// No description provided for @convertConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload this file for conversion?'**
  String get convertConsentTitle;

  /// No description provided for @convertConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Office conversion runs on PDF NOVA\'s server. The file is sent over an encrypted connection, converted, returned to you and deleted from the server right away. It is never used for anything else.'**
  String get convertConsentBody;

  /// No description provided for @convertPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Conversion happens on PDF NOVA\'s server after you agree to upload. Everything else in PDF NOVA stays on your phone.'**
  String get convertPrivacy;

  /// No description provided for @toolCropPages.
  ///
  /// In en, this message translates to:
  /// **'Crop Pages'**
  String get toolCropPages;

  /// No description provided for @toolCropPagesSub.
  ///
  /// In en, this message translates to:
  /// **'Trim margins on one or all pages'**
  String get toolCropPagesSub;

  /// No description provided for @cropApply.
  ///
  /// In en, this message translates to:
  /// **'Crop & save copy'**
  String get cropApply;

  /// No description provided for @cropAllPages.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get cropAllPages;

  /// No description provided for @cropThisPage.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get cropThisPage;

  /// No description provided for @cropInfo.
  ///
  /// In en, this message translates to:
  /// **'Drag the frame or its corners. Cropping hides what\'s outside the frame; that content stays in the file.'**
  String get cropInfo;

  /// No description provided for @cropReset.
  ///
  /// In en, this message translates to:
  /// **'Full page'**
  String get cropReset;

  /// No description provided for @settingsAiFeatures.
  ///
  /// In en, this message translates to:
  /// **'Processing & AI'**
  String get settingsAiFeatures;

  /// No description provided for @settingsCloudAi.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI'**
  String get settingsCloudAi;

  /// No description provided for @settingsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get settingsNotConfigured;

  /// No description provided for @settingsConfigured.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get settingsConfigured;

  /// No description provided for @settingsLocalSearch.
  ///
  /// In en, this message translates to:
  /// **'Local document search'**
  String get settingsLocalSearch;

  /// No description provided for @settingsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get settingsAvailable;

  /// No description provided for @settingsAiExplain.
  ///
  /// In en, this message translates to:
  /// **'Summaries, answers and translation'**
  String get settingsAiExplain;

  /// No description provided for @topUpgrade.
  ///
  /// In en, this message translates to:
  /// **'UPGRADE'**
  String get topUpgrade;

  /// No description provided for @topUpgradeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to PDF NOVA Premium'**
  String get topUpgradeSemantics;

  /// No description provided for @shapeRoundRect.
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get shapeRoundRect;

  /// No description provided for @shapeTriangle.
  ///
  /// In en, this message translates to:
  /// **'Triangle'**
  String get shapeTriangle;

  /// No description provided for @shapeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get shapeCheck;

  /// No description provided for @shapeCross.
  ///
  /// In en, this message translates to:
  /// **'Cross'**
  String get shapeCross;

  /// No description provided for @editStroke.
  ///
  /// In en, this message translates to:
  /// **'Stroke'**
  String get editStroke;

  /// No description provided for @editFill.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get editFill;

  /// No description provided for @editNoFill.
  ///
  /// In en, this message translates to:
  /// **'No fill'**
  String get editNoFill;

  /// No description provided for @editBringForward.
  ///
  /// In en, this message translates to:
  /// **'Bring forward'**
  String get editBringForward;

  /// No description provided for @editSendBackward.
  ///
  /// In en, this message translates to:
  /// **'Send backward'**
  String get editSendBackward;

  /// No description provided for @filterAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get filterAuto;

  /// No description provided for @filterDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get filterDocument;

  /// No description provided for @filterObject.
  ///
  /// In en, this message translates to:
  /// **'Object'**
  String get filterObject;

  /// No description provided for @scanCapturing.
  ///
  /// In en, this message translates to:
  /// **'Capturing…'**
  String get scanCapturing;

  /// No description provided for @scanNextSteps.
  ///
  /// In en, this message translates to:
  /// **'Optional next steps'**
  String get scanNextSteps;

  /// No description provided for @scanContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get scanContactTitle;

  /// No description provided for @scanCopyContact.
  ///
  /// In en, this message translates to:
  /// **'Copy contact'**
  String get scanCopyContact;

  /// No description provided for @scanContactCopied.
  ///
  /// In en, this message translates to:
  /// **'Contact copied. Paste it into your contacts app.'**
  String get scanContactCopied;

  /// No description provided for @scanNoContactFields.
  ///
  /// In en, this message translates to:
  /// **'No contact details were recognised on this card.'**
  String get scanNoContactFields;

  /// No description provided for @errCloudNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This needs Cloud AI, which isn\'t configured in this version of PDF NOVA yet.'**
  String get errCloudNotConfigured;

  /// No description provided for @toolTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks & Deadlines'**
  String get toolTasks;

  /// No description provided for @toolTasksSub.
  ///
  /// In en, this message translates to:
  /// **'List tasks, deadlines and who is responsible'**
  String get toolTasksSub;

  /// No description provided for @aiDocType.
  ///
  /// In en, this message translates to:
  /// **'{type, select, invoice{Invoice} receipt{Receipt} contract{Contract} cv{CV / Résumé} letter{Letter} report{Report} bankStatement{Bank statement} specification{Specification} meetingNotes{Meeting notes} academic{Academic paper} legal{Legal document} other{Document}}'**
  String aiDocType(String type);

  /// No description provided for @aiField.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Title} docDate{Date} author{Author} pages{Pages} invoiceNumber{Invoice no.} issueDate{Issue date} dueDate{Due date} seller{Seller} buyer{Billed to} subtotal{Subtotal} tax{Tax} total{Total} currency{Currency} paymentTerms{Payment terms} merchant{Merchant} paymentMethod{Payment method} parties{Parties} effectiveDate{Effective date} term{Term} termination{Termination} governingLaw{Governing law} payment{Payment} name{Name} email{Email} phone{Phone} role{Role} skills{Skills} education{Education} experience{Experience} sender{Sender} recipient{Recipient} subject{Subject} accountHolder{Account holder} accountNumber{Account} period{Period} openingBalance{Opening balance} closingBalance{Closing balance} attendees{Attendees} decisions{Decisions} abstract{Abstract} keywords{Keywords} court{Court} caseNumber{Case no.} other{Field}}'**
  String aiField(String key);

  /// No description provided for @aiNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get aiNotSpecified;

  /// No description provided for @aiOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get aiOverview;

  /// No description provided for @aiKeyFacts.
  ///
  /// In en, this message translates to:
  /// **'Key facts'**
  String get aiKeyFacts;

  /// No description provided for @aiKeyPoints.
  ///
  /// In en, this message translates to:
  /// **'Key points'**
  String get aiKeyPoints;

  /// No description provided for @aiFactFound.
  ///
  /// In en, this message translates to:
  /// **'Found in the document'**
  String get aiFactFound;

  /// No description provided for @aiTasksNone.
  ///
  /// In en, this message translates to:
  /// **'No explicit tasks or deadlines were found.'**
  String get aiTasksNone;

  /// No description provided for @aiTasksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task found} other{{count} tasks found}}'**
  String aiTasksCount(int count);

  /// No description provided for @aiTaskResponsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get aiTaskResponsible;

  /// No description provided for @aiTaskDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get aiTaskDeadline;

  /// No description provided for @aiTaskAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get aiTaskAmount;

  /// No description provided for @aiTaskSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get aiTaskSource;

  /// No description provided for @aiSummaryLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Read on your device: facts and sentences found in the document, with their pages. Turn on PDF NOVA AI for a written summary.'**
  String get aiSummaryLocalNote;

  /// No description provided for @aiSummaryLocalNoCloud.
  ///
  /// In en, this message translates to:
  /// **'Read on your device: facts and sentences found in the document, with their pages. A written summary needs Cloud AI, which isn\'t configured yet.'**
  String get aiSummaryLocalNoCloud;

  /// No description provided for @aiInputHintMulti.
  ///
  /// In en, this message translates to:
  /// **'Ask across these documents'**
  String get aiInputHintMulti;

  /// No description provided for @settingsDevKey.
  ///
  /// In en, this message translates to:
  /// **'Developer key (insecure)'**
  String get settingsDevKey;

  /// No description provided for @cloudConfigure.
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get cloudConfigure;

  /// No description provided for @cloudLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get cloudLearnMore;

  /// No description provided for @translateNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Cloud translation isn\'t configured yet.'**
  String get translateNotConfigured;

  /// No description provided for @translateScopeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get translateScopeText;

  /// No description provided for @translateScopePage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get translateScopePage;

  /// No description provided for @translateScopeDocument.
  ///
  /// In en, this message translates to:
  /// **'Whole document'**
  String get translateScopeDocument;

  /// No description provided for @translateTo.
  ///
  /// In en, this message translates to:
  /// **'Translate to'**
  String get translateTo;

  /// No description provided for @translateAction.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translateAction;

  /// No description provided for @translateHintText.
  ///
  /// In en, this message translates to:
  /// **'Paste or type the text to translate'**
  String get translateHintText;

  /// No description provided for @translateWorking.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translateWorking;

  /// No description provided for @translateSaveAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get translateSaveAsPdf;

  /// No description provided for @studyNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Study tools need Cloud AI, which isn\'t configured yet.'**
  String get studyNotConfigured;

  /// No description provided for @studyNotes.
  ///
  /// In en, this message translates to:
  /// **'Study notes'**
  String get studyNotes;

  /// No description provided for @studyFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get studyFlashcards;

  /// No description provided for @studyQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get studyQuiz;

  /// No description provided for @studyQa.
  ///
  /// In en, this message translates to:
  /// **'Practice questions'**
  String get studyQa;

  /// No description provided for @studyGlossary.
  ///
  /// In en, this message translates to:
  /// **'Glossary'**
  String get studyGlossary;

  /// No description provided for @studyExplain.
  ///
  /// In en, this message translates to:
  /// **'Explain simply'**
  String get studyExplain;

  /// No description provided for @studyScopePage.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get studyScopePage;

  /// No description provided for @studyScopeRange.
  ///
  /// In en, this message translates to:
  /// **'Page range'**
  String get studyScopeRange;

  /// No description provided for @studyPagesRange.
  ///
  /// In en, this message translates to:
  /// **'Pages {from}–{to}'**
  String studyPagesRange(int from, int to);

  /// No description provided for @studyGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get studyGenerate;

  /// No description provided for @studyFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap to see the answer'**
  String get studyFlip;

  /// No description provided for @studyFlipBack.
  ///
  /// In en, this message translates to:
  /// **'Tap to see the question'**
  String get studyFlipBack;

  /// No description provided for @studyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get studyCorrect;

  /// No description provided for @studyIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite. The answer is: {answer}'**
  String studyIncorrect(String answer);

  /// No description provided for @studyScore.
  ///
  /// In en, this message translates to:
  /// **'{score} of {total} correct'**
  String studyScore(int score, int total);

  /// No description provided for @convertOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get convertOnDevice;

  /// No description provided for @convertCloudHigh.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Cloud · high fidelity'**
  String get convertCloudHigh;

  /// No description provided for @convertNeedsCloud.
  ///
  /// In en, this message translates to:
  /// **'This conversion requires PDF NOVA Cloud.'**
  String get convertNeedsCloud;

  /// No description provided for @convertFidelityBasic.
  ///
  /// In en, this message translates to:
  /// **'Converted on your phone: text, headings, lists, tables and pictures are kept. Exact fonts and positions may differ (basic layout).'**
  String get convertFidelityBasic;

  /// No description provided for @convertFidelityTables.
  ///
  /// In en, this message translates to:
  /// **'Converted on your phone: each page\'s tables become a sheet with real cells. Numbers, percentages and unambiguous dates are stored as values; bold, colours, cell fills, borders and merged headings are kept. The text outside tables goes to a “Text” sheet. Pictures and charts aren\'t included.'**
  String get convertFidelityTables;

  /// No description provided for @convertFidelityHigh.
  ///
  /// In en, this message translates to:
  /// **'High fidelity with PDF NOVA Cloud (Adobe PDF Services): the file is uploaded, converted and then deleted.'**
  String get convertFidelityHigh;

  /// No description provided for @convertUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This file type can\'t be converted.'**
  String get convertUnsupported;

  /// No description provided for @convertConverting.
  ///
  /// In en, this message translates to:
  /// **'Converting…'**
  String get convertConverting;

  /// Status in the camera while the captured photo's page corners are found
  ///
  /// In en, this message translates to:
  /// **'Detecting page…'**
  String get scanDetectingPage;

  /// While the page is perspective-corrected and enhanced
  ///
  /// In en, this message translates to:
  /// **'Flattening and enhancing…'**
  String get scanProcessing;

  /// Shown when a scanned page couldn't be processed; the original photo is kept
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t process this page. Adjust the corners and try again.'**
  String get scanProcessFailed;

  /// Hint on the scan preview: press and hold to compare with the unprocessed photo
  ///
  /// In en, this message translates to:
  /// **'Hold to see the original photo'**
  String get scanHoldCompare;

  /// No description provided for @proTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Pro'**
  String get proTitle;

  /// No description provided for @proSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the complete document workspace.'**
  String get proSubtitle;

  /// No description provided for @proBenefitNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get proBenefitNoAds;

  /// No description provided for @proBenefitOperations.
  ///
  /// In en, this message translates to:
  /// **'Unlimited PDF operations'**
  String get proBenefitOperations;

  /// No description provided for @proBenefitSigning.
  ///
  /// In en, this message translates to:
  /// **'Unlimited signing'**
  String get proBenefitSigning;

  /// No description provided for @proBenefitOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR & searchable PDFs'**
  String get proBenefitOcr;

  /// No description provided for @proBenefitAi.
  ///
  /// In en, this message translates to:
  /// **'All AI features'**
  String get proBenefitAi;

  /// No description provided for @proBenefitTools.
  ///
  /// In en, this message translates to:
  /// **'Conversion & editing tools'**
  String get proBenefitTools;

  /// No description provided for @proPlanLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get proPlanLifetime;

  /// No description provided for @proBestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get proBestValue;

  /// No description provided for @proLaunchOffer.
  ///
  /// In en, this message translates to:
  /// **'LAUNCH OFFER'**
  String get proLaunchOffer;

  /// No description provided for @proOneTime.
  ///
  /// In en, this message translates to:
  /// **'{price} one-time'**
  String proOneTime(String price);

  /// No description provided for @proPerMonthEquivalent.
  ///
  /// In en, this message translates to:
  /// **'≈ {price} / month'**
  String proPerMonthEquivalent(String price);

  /// No description provided for @proGet.
  ///
  /// In en, this message translates to:
  /// **'Get PDF NOVA Pro'**
  String get proGet;

  /// No description provided for @proStoreSoon.
  ///
  /// In en, this message translates to:
  /// **'Purchases open as soon as PDF NOVA is on Google Play. Everything else works for free.'**
  String get proStoreSoon;

  /// No description provided for @proUsdNote.
  ///
  /// In en, this message translates to:
  /// **'Prices in US dollars; Google Play shows the price in your currency before you pay.'**
  String get proUsdNote;

  /// No description provided for @proRenewal.
  ///
  /// In en, this message translates to:
  /// **'Monthly and yearly plans renew automatically until you cancel in Google Play. Lifetime is a single payment.'**
  String get proRenewal;

  /// No description provided for @proCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Free vs Pro'**
  String get proCompareTitle;

  /// No description provided for @proColFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get proColFree;

  /// No description provided for @proColPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get proColPro;

  /// No description provided for @proRowBasics.
  ///
  /// In en, this message translates to:
  /// **'Open, read, search, organize'**
  String get proRowBasics;

  /// No description provided for @proRowAds.
  ///
  /// In en, this message translates to:
  /// **'Ads'**
  String get proRowAds;

  /// No description provided for @proRowOperations.
  ///
  /// In en, this message translates to:
  /// **'PDF operations'**
  String get proRowOperations;

  /// No description provided for @proRowRewarded.
  ///
  /// In en, this message translates to:
  /// **'Rewarded ads to unlock more'**
  String get proRowRewarded;

  /// No description provided for @proRowSigning.
  ///
  /// In en, this message translates to:
  /// **'Signing'**
  String get proRowSigning;

  /// No description provided for @proRowOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR & searchable PDF'**
  String get proRowOcr;

  /// No description provided for @proRowAi.
  ///
  /// In en, this message translates to:
  /// **'AI features'**
  String get proRowAi;

  /// No description provided for @proRowTools.
  ///
  /// In en, this message translates to:
  /// **'Conversion & editing'**
  String get proRowTools;

  /// No description provided for @proRowScanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner & advanced tools'**
  String get proRowScanner;

  /// No description provided for @proCellIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get proCellIncluded;

  /// No description provided for @proCellShown.
  ///
  /// In en, this message translates to:
  /// **'Shown'**
  String get proCellShown;

  /// No description provided for @proCellNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get proCellNone;

  /// No description provided for @proCellLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get proCellLimited;

  /// No description provided for @proCellUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get proCellUnlimited;

  /// No description provided for @proCellRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get proCellRequired;

  /// No description provided for @proCellNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get proCellNever;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'You\'re Pro'**
  String get proActive;

  /// No description provided for @proManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get proManage;

  /// No description provided for @aiQuotaSeePro.
  ///
  /// In en, this message translates to:
  /// **'See PDF NOVA Pro'**
  String get aiQuotaSeePro;

  /// No description provided for @toolInsertPages.
  ///
  /// In en, this message translates to:
  /// **'Insert pages'**
  String get toolInsertPages;

  /// No description provided for @toolInsertPagesSub.
  ///
  /// In en, this message translates to:
  /// **'Add blank pages, another PDF or a scan'**
  String get toolInsertPagesSub;

  /// No description provided for @toolRemoveBlank.
  ///
  /// In en, this message translates to:
  /// **'Remove blank pages'**
  String get toolRemoveBlank;

  /// No description provided for @toolRemoveBlankSub.
  ///
  /// In en, this message translates to:
  /// **'Find and delete empty pages'**
  String get toolRemoveBlankSub;

  /// No description provided for @toolGrayscale.
  ///
  /// In en, this message translates to:
  /// **'Grayscale / B&W'**
  String get toolGrayscale;

  /// No description provided for @toolGrayscaleSub.
  ///
  /// In en, this message translates to:
  /// **'Make a gray or black-and-white copy'**
  String get toolGrayscaleSub;

  /// No description provided for @toolResizePages.
  ///
  /// In en, this message translates to:
  /// **'Resize pages'**
  String get toolResizePages;

  /// No description provided for @toolResizePagesSub.
  ///
  /// In en, this message translates to:
  /// **'Fit pages to A4, Letter and more'**
  String get toolResizePagesSub;

  /// No description provided for @toolExtractImages.
  ///
  /// In en, this message translates to:
  /// **'Extract images'**
  String get toolExtractImages;

  /// No description provided for @toolExtractImagesSub.
  ///
  /// In en, this message translates to:
  /// **'Save the pictures inside a PDF'**
  String get toolExtractImagesSub;

  /// No description provided for @toolToc.
  ///
  /// In en, this message translates to:
  /// **'Table of contents'**
  String get toolToc;

  /// No description provided for @toolTocSub.
  ///
  /// In en, this message translates to:
  /// **'Edit bookmarks and chapters'**
  String get toolTocSub;

  /// No description provided for @toolLetterhead.
  ///
  /// In en, this message translates to:
  /// **'Letterhead / Background'**
  String get toolLetterhead;

  /// No description provided for @toolLetterheadSub.
  ///
  /// In en, this message translates to:
  /// **'Add a letterhead or background to pages'**
  String get toolLetterheadSub;

  /// No description provided for @toolPdfA.
  ///
  /// In en, this message translates to:
  /// **'PDF/A archive'**
  String get toolPdfA;

  /// No description provided for @toolPdfASub.
  ///
  /// In en, this message translates to:
  /// **'Save an archive-safe PDF/A copy'**
  String get toolPdfASub;

  /// No description provided for @toolFindReplace.
  ///
  /// In en, this message translates to:
  /// **'Find & replace'**
  String get toolFindReplace;

  /// No description provided for @toolFindReplaceSub.
  ///
  /// In en, this message translates to:
  /// **'Replace words throughout the PDF'**
  String get toolFindReplaceSub;

  /// No description provided for @toolCreateForm.
  ///
  /// In en, this message translates to:
  /// **'Create fillable form'**
  String get toolCreateForm;

  /// No description provided for @toolCreateFormSub.
  ///
  /// In en, this message translates to:
  /// **'Add text fields, checkboxes and signatures'**
  String get toolCreateFormSub;

  /// No description provided for @toolAddLinks.
  ///
  /// In en, this message translates to:
  /// **'Add Link'**
  String get toolAddLinks;

  /// No description provided for @toolAddLinksSub.
  ///
  /// In en, this message translates to:
  /// **'Link text or areas to sites or pages'**
  String get toolAddLinksSub;

  /// No description provided for @toolDuplexScan.
  ///
  /// In en, this message translates to:
  /// **'Double-sided scan'**
  String get toolDuplexScan;

  /// No description provided for @toolDuplexScanSub.
  ///
  /// In en, this message translates to:
  /// **'Scan the fronts, then the backs, in order'**
  String get toolDuplexScanSub;

  /// No description provided for @scanModeDuplex.
  ///
  /// In en, this message translates to:
  /// **'Double-sided'**
  String get scanModeDuplex;

  /// No description provided for @duplexHint.
  ///
  /// In en, this message translates to:
  /// **'Scan all the fronts first'**
  String get duplexHint;

  /// No description provided for @duplexScanBacks.
  ///
  /// In en, this message translates to:
  /// **'Fronts done? Tap here, then turn the stack over'**
  String get duplexScanBacks;

  /// No description provided for @duplexBacks.
  ///
  /// In en, this message translates to:
  /// **'Backs {done} of {total}'**
  String duplexBacks(int done, int total);

  /// No description provided for @bookTwoPages.
  ///
  /// In en, this message translates to:
  /// **'Two pages per photo'**
  String get bookTwoPages;

  /// No description provided for @scanRemoveBlank.
  ///
  /// In en, this message translates to:
  /// **'Remove blank pages'**
  String get scanRemoveBlank;

  /// No description provided for @scanRemoveBlankBody.
  ///
  /// In en, this message translates to:
  /// **'Skip empty sides, like the back of a one-sided sheet'**
  String get scanRemoveBlankBody;

  /// No description provided for @scanAllBlank.
  ///
  /// In en, this message translates to:
  /// **'Every page looks blank. Turn off \"Remove blank pages\" to keep them.'**
  String get scanAllBlank;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @insertAction.
  ///
  /// In en, this message translates to:
  /// **'Insert pages'**
  String get insertAction;

  /// No description provided for @insertScanAction.
  ///
  /// In en, this message translates to:
  /// **'Open the scanner'**
  String get insertScanAction;

  /// No description provided for @insertPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get insertPosition;

  /// No description provided for @insertAtStart.
  ///
  /// In en, this message translates to:
  /// **'At the beginning'**
  String get insertAtStart;

  /// No description provided for @insertAfterPage.
  ///
  /// In en, this message translates to:
  /// **'After page {page}'**
  String insertAfterPage(int page);

  /// No description provided for @insertWhat.
  ///
  /// In en, this message translates to:
  /// **'What to insert'**
  String get insertWhat;

  /// No description provided for @insertBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get insertBlank;

  /// No description provided for @insertFromPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get insertFromPdf;

  /// No description provided for @insertScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get insertScan;

  /// No description provided for @insertBlankCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 blank page} other{{count} blank pages}}'**
  String insertBlankCount(int count);

  /// No description provided for @insertChoosePdf.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get insertChoosePdf;

  /// No description provided for @insertWhichPages.
  ///
  /// In en, this message translates to:
  /// **'Pages to insert (empty = all)'**
  String get insertWhichPages;

  /// No description provided for @insertScanInfo.
  ///
  /// In en, this message translates to:
  /// **'Scan the new pages with the camera. On export they go into this PDF at the chosen position, as a new copy; the original stays unchanged.'**
  String get insertScanInfo;

  /// No description provided for @blankAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Remove pages} =1{Remove 1 page} other{Remove {count} pages}}'**
  String blankAction(int count);

  /// No description provided for @blankScanning.
  ///
  /// In en, this message translates to:
  /// **'Looking for blank pages…'**
  String get blankScanning;

  /// No description provided for @blankNone.
  ///
  /// In en, this message translates to:
  /// **'No blank pages found'**
  String get blankNone;

  /// No description provided for @blankFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 blank page found. Tap it to keep it.} other{{count} blank pages found. Tap a page to keep it.}}'**
  String blankFound(int count);

  /// No description provided for @recolorAction.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get recolorAction;

  /// No description provided for @recolorGray.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get recolorGray;

  /// No description provided for @recolorBw.
  ///
  /// In en, this message translates to:
  /// **'Black & white'**
  String get recolorBw;

  /// No description provided for @recolorInfo.
  ///
  /// In en, this message translates to:
  /// **'Pages are redrawn at 200 dpi in gray or pure black and white, ideal for printing. Text stays searchable.'**
  String get recolorInfo;

  /// No description provided for @resizeAction.
  ///
  /// In en, this message translates to:
  /// **'Resize'**
  String get resizeAction;

  /// No description provided for @resizeSize.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get resizeSize;

  /// No description provided for @resizeMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get resizeMargin;

  /// No description provided for @marginNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get marginNone;

  /// No description provided for @marginSmall.
  ///
  /// In en, this message translates to:
  /// **'Small (1 cm)'**
  String get marginSmall;

  /// No description provided for @marginLarge.
  ///
  /// In en, this message translates to:
  /// **'Large (2 cm)'**
  String get marginLarge;

  /// No description provided for @resizeInfo.
  ///
  /// In en, this message translates to:
  /// **'Each page gets the new size and its content is moved and scaled. Comments, links and form fields keep their original position.'**
  String get resizeInfo;

  /// No description provided for @extractImagesAction.
  ///
  /// In en, this message translates to:
  /// **'Extract images'**
  String get extractImagesAction;

  /// No description provided for @extractImagesInfo.
  ///
  /// In en, this message translates to:
  /// **'Only pictures embedded in the PDF (photos, logos, scanned pages) are extracted, at their original quality; duplicates are skipped. Text and vector drawings are not images: to capture whole pages as they look, convert them to JPG or PNG.'**
  String get extractImagesInfo;

  /// No description provided for @extractImagesNone.
  ///
  /// In en, this message translates to:
  /// **'This PDF has no embedded images.'**
  String get extractImagesNone;

  /// No description provided for @tocAction.
  ///
  /// In en, this message translates to:
  /// **'Save contents'**
  String get tocAction;

  /// No description provided for @tocEmpty.
  ///
  /// In en, this message translates to:
  /// **'This PDF has no table of contents yet. Add entries below.'**
  String get tocEmpty;

  /// No description provided for @tocTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get tocTitle;

  /// No description provided for @tocPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get tocPage;

  /// No description provided for @tocOutdent.
  ///
  /// In en, this message translates to:
  /// **'Outdent'**
  String get tocOutdent;

  /// No description provided for @tocIndent.
  ///
  /// In en, this message translates to:
  /// **'Indent'**
  String get tocIndent;

  /// No description provided for @tocMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get tocMoveUp;

  /// No description provided for @tocMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get tocMoveDown;

  /// No description provided for @tocAdd.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get tocAdd;

  /// No description provided for @tocNewEntry.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String tocNewEntry(int number);

  /// No description provided for @letterheadAction.
  ///
  /// In en, this message translates to:
  /// **'Apply letterhead'**
  String get letterheadAction;

  /// No description provided for @letterheadChoosePdf.
  ///
  /// In en, this message translates to:
  /// **'Letterhead PDF'**
  String get letterheadChoosePdf;

  /// No description provided for @letterheadChooseImage.
  ///
  /// In en, this message translates to:
  /// **'…or an image'**
  String get letterheadChooseImage;

  /// No description provided for @letterheadFirstOnly.
  ///
  /// In en, this message translates to:
  /// **'First page only'**
  String get letterheadFirstOnly;

  /// No description provided for @letterheadInfo.
  ///
  /// In en, this message translates to:
  /// **'Your letterhead goes behind the content of each page, like pre-printed paper.'**
  String get letterheadInfo;

  /// No description provided for @pdfaAction.
  ///
  /// In en, this message translates to:
  /// **'Create PDF/A'**
  String get pdfaAction;

  /// No description provided for @pdfaInfo.
  ///
  /// In en, this message translates to:
  /// **'Makes a PDF/A-2b archive copy: each page is stored as an image with invisible, searchable text. Links, forms and layers are not kept.'**
  String get pdfaInfo;

  /// No description provided for @replaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get replaceAction;

  /// No description provided for @replaceDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing was replaced} =1{Replaced 1 match} other{Replaced {count} matches}}'**
  String replaceDone(int count);

  /// No description provided for @findLabel.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get findLabel;

  /// No description provided for @replaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Replace with'**
  String get replaceLabel;

  /// No description provided for @matchCase.
  ///
  /// In en, this message translates to:
  /// **'Match case'**
  String get matchCase;

  /// No description provided for @findCountAction.
  ///
  /// In en, this message translates to:
  /// **'Count matches'**
  String get findCountAction;

  /// No description provided for @findNone.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get findNone;

  /// No description provided for @findCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}} on {pages, plural, =1{1 page} other{{pages} pages}}'**
  String findCount(int count, int pages);

  /// No description provided for @findSplit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match is split across pieces of text and can\'t be replaced.} other{{count} matches are split across pieces of text and can\'t be replaced.}}'**
  String findSplit(int count);

  /// No description provided for @formAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Create form} =1{Create form (1 field)} other{Create form ({count} fields)}}'**
  String formAction(int count);

  /// No description provided for @formFieldsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field} other{{count} fields}}'**
  String formFieldsCount(int count);

  /// No description provided for @formFieldText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get formFieldText;

  /// No description provided for @formFieldMultiline.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get formFieldMultiline;

  /// No description provided for @formFieldCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Checkbox'**
  String get formFieldCheckbox;

  /// No description provided for @formFieldSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get formFieldSignature;

  /// No description provided for @formDrawHint.
  ///
  /// In en, this message translates to:
  /// **'Drag on the page to draw a field. Tap a field to move, resize or delete it.'**
  String get formDrawHint;

  /// No description provided for @linkTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Link to'**
  String get linkTargetTitle;

  /// No description provided for @linkWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get linkWebsite;

  /// No description provided for @linkEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get linkEmail;

  /// No description provided for @linkPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get linkPhone;

  /// No description provided for @linkPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get linkPage;

  /// No description provided for @linkToPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String linkToPage(int page);

  /// No description provided for @linksAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add links} =1{Add 1 link} other{Add {count} links}}'**
  String linksAction(int count);

  /// No description provided for @linkDrawHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press or double-tap text to select it, or drag over any area. Tap a link to move, resize, edit or delete it.'**
  String get linkDrawHint;

  /// No description provided for @toolTypicalUse.
  ///
  /// In en, this message translates to:
  /// **'Typical use'**
  String get toolTypicalUse;

  /// No description provided for @toolOpen.
  ///
  /// In en, this message translates to:
  /// **'Open tool'**
  String get toolOpen;

  /// No description provided for @toolInfoFor.
  ///
  /// In en, this message translates to:
  /// **'About {tool}'**
  String toolInfoFor(String tool);

  /// Full description of a tool, by tool id (info sheet).
  ///
  /// In en, this message translates to:
  /// **'{id, select, reader{Opens any PDF with smooth zoom, search, bookmarks and page thumbnails, and remembers where you stopped.} read_aloud{Reads the document aloud with your phone’s voices, highlighting each sentence, and can save the reading as an MP3. Choose the voice, speed and pages.} reading_mode{Shows pages full screen without toolbars, with a night option that is easier on the eyes.} scan{Captures paper documents with the camera: PDF NOVA finds the page edges, straightens the page, cleans the background and saves a PDF.} duplex_scan{Scan all the front sides of a stack, turn it over and scan the backs. PDF NOVA puts every page in order and can drop blank backs.} high_speed_scan{Captures a page automatically each time a new one is held steady under the camera, so you can scan a stack without tapping.} id_scan{Scans the front and back of an ID card and places both at real size on one page.} receipt_scan{Scans long, narrow receipts and reads the store, date, total and tax for expense reports.} book_scan{Scans open books, flattens curved pages and can split a two-page spread into separate pages.} image_to_pdf{Turns photos and pictures (JPG, PNG, WEBP) into one PDF with the order, page size and margins you choose.} text_to_pdf{Creates a clean PDF from text you type or paste.} create_pdf{Fills a ready-made template (CV, invoice, letter, planner, report and more) with your details and exports a print-ready PDF.} web_to_pdf{Saves a public web page as a PDF using your phone’s own browser engine.} edit_text{Change existing text, add new text and place images directly on the pages. Fonts are matched as closely as possible.} annotate{Highlight, underline, draw and add notes, shapes and stamps. Annotations stay editable in other PDF readers.} add_image{Places a picture, logo or photo on any page; move, resize and rotate it.} whiteout{Covers content with white boxes to hide it visually. The text underneath can still be found; use Redact to remove it for real.} find_replace{Finds a word or phrase in the PDF and replaces every match, keeping the look of the surrounding text.} add_links{Turns selected text or any area of a page into a link to a website, an email address, a phone number or another page. Links can be moved, resized, edited or removed before saving.} sign{Draw, type or import your signature, then place it on the page and adjust its size, position and angle. It is an image signature, not a certificate-based digital signature.} fill_forms{Fills in the text fields, checkboxes and choice lists of interactive PDF forms and saves the completed form.} create_form{Draws fillable text fields, checkboxes and signature fields onto any PDF so others can fill it in.} merge{Combines several PDFs into one file in the order you choose.} split{Splits a PDF into separate files by page ranges, every page or a fixed number of pages.} organize{Reorder, rotate, duplicate and delete pages using thumbnails.} extract_pages{Copies the pages you select into a new PDF and leaves the original unchanged.} crop_pages{Trims the margins of one page or all pages.} insert_pages{Adds blank pages, pages from another PDF or freshly scanned pages at any position.} remove_blank{Finds empty or nearly empty pages and lets you review them before they are deleted.} resize_pages{Scales every page to A4, Letter, Legal, A5 or A3 with the margin you choose.} toc{Creates and edits the bookmarks (table of contents) that PDF readers show in their side panel.} compress{Makes the PDF smaller by optimising images and structure, and shows the real size before and after.} flatten{Merges annotations and form fields into the page so they can no longer be changed.} repair{Repairs a PDF that won’t open or displays incorrectly and reconstructs its internal structure, keeping as much of the content as possible.} grayscale{Creates a gray or pure black-and-white copy of the PDF and keeps the text selectable.} pdf_to_jpg{Saves each page as a JPG image at the resolution you choose.} pdf_to_png{Saves each page as a lossless PNG image.} pdf_to_text{Exports all the text of the PDF as a plain TXT file.} extract_images{Saves the pictures embedded in a PDF as separate image files, skipping duplicates.} pdfa{Makes a PDF/A copy for long-term archiving, with its appearance fixed so it looks the same in years to come.} office_to_pdf{Converts Word, Excel and PowerPoint files (DOCX, XLSX, PPTX) to PDF on your phone.} excel_to_pdf{Converts Excel spreadsheets (XLSX, XLS, ODS) to PDF on your phone: cells, columns and sheets laid out as pages.} pdf_to_office{Converts a PDF into an editable Word document, Excel spreadsheet or PowerPoint presentation. You see what will be kept before converting.} protect{Encrypts the PDF with a password (AES-256) and can block printing or copying.} unlock{Removes the password from a PDF you are allowed to open, using the correct password.} redact{Mark areas or search for words, adjust the black boxes, then permanently remove the content underneath so it can’t be recovered.} metadata{Shows and removes hidden document properties such as author, title, creator app and dates.} watermark{Adds CONFIDENTIAL, DRAFT, COPY or your own text across pages, with the colour, angle and opacity you choose.} page_numbers{Adds page numbers in any corner or the centre, with the format, size and starting number you choose.} header_footer{Builds headers and footers with left, centre and right zones for text, logos, dates, file names and page numbers, with a live preview.} stamp{Places a framed stamp such as APPROVED, REJECTED, REVIEWED, DRAFT or your own text, optionally with today’s date.} letterhead{Places your letterhead PDF or an image behind every page, or only behind the first page.} ocr{Recognises the text in scanned pages and photos on your phone so you can copy and edit it.} searchable_pdf{Adds an invisible text layer to scanned pages so the PDF can be searched and its text copied.} ask_pdf{Ask questions in your own words and get answers based only on the document, with the pages they come from.} summarize{Summarises the document and lists key points, dates and amounts, each linked to its page.} tasks{Lists the tasks, obligations and deadlines in a document, with who is responsible and the page each comes from.} compare{Compares two versions of a PDF and shows the added, removed and changed text.} extract_tables{Detects tables on the pages and exports them to CSV for spreadsheets.} receipt_extract{Reads the vendor, date, total and tax from receipts and exports them as CSV.} translate{Translates the text of the document into another language, on this phone with downloaded language models or with the cloud AI, and saves it as a new PDF.} study{Creates study material from a PDF: notes, flashcards, quizzes, practice and exam questions, glossaries, outlines and more, each linked to its page.} multi_ai{Ask one question across several documents and get an answer that names the document and page for each fact.} cert_sign{Signs a PDF digitally with your certificate (.p12 / .pfx). The signature proves who signed and shows if the file was changed afterwards.} other{}}'**
  String toolAbout(String id);

  /// One typical use of a tool, by tool id (info sheet).
  ///
  /// In en, this message translates to:
  /// **'{id, select, reader{Open a contract from your email and search it for “termination”.} read_aloud{Turn a report into an MP3 for your commute.} reading_mode{Read a long chapter in bed at night.} scan{Scan a signed contract and send it back as a PDF.} duplex_scan{Digitise a pile of double-sided letters in one go.} high_speed_scan{Scan a 20-page handout in a minute.} id_scan{Send a copy of your ID card to a landlord.} receipt_scan{Keep the receipts from a business trip for reimbursement.} book_scan{Scan a chapter of a library book.} image_to_pdf{Combine photos of your homework into one PDF.} text_to_pdf{Turn a quick note into a PDF you can share.} create_pdf{Make a clean invoice for a client in two minutes.} web_to_pdf{Keep an online article to read offline.} edit_text{Fix a typo in a PDF invoice.} annotate{Mark up a draft with comments for a colleague.} add_image{Add your company logo to a quotation.} whiteout{Hide a handwritten note before printing.} find_replace{Change “2025” to “2026” across a price list.} add_links{Make the website address in a brochure clickable.} sign{Sign a rental agreement and send it back.} fill_forms{Complete a job application form on your phone.} create_form{Make a registration form people can fill in on their phones.} merge{Join a cover letter, CV and certificates into one file.} split{Separate the chapters of a manual.} organize{Put scanned pages back in the right order.} extract_pages{Send only page 3 of a long report.} crop_pages{Remove wide white margins before printing.} insert_pages{Add a scanned, signed page into a contract.} remove_blank{Clean up a scan that included blank back sides.} resize_pages{Change a US Letter document to A4 before printing.} toc{Add chapter bookmarks to a long thesis.} compress{Shrink a scan to fit an email attachment limit.} flatten{Lock a completed form before sending it.} repair{Recover a PDF whose download was cut off.} grayscale{Save ink when printing colour slides.} pdf_to_jpg{Post one page of a flyer on social media.} pdf_to_png{Get a sharp image of a diagram.} pdf_to_text{Copy the text of a report into a notes app.} extract_images{Get the product photos out of a catalogue.} pdfa{Archive invoices for your accountant.} office_to_pdf{Turn a Word CV into a PDF before applying for a job.} excel_to_pdf{Send a price list or a budget as a PDF anyone can open.} pdf_to_office{Edit the text of a PDF letter in Word.} protect{Protect a payslip before emailing it.} unlock{Remove the password from a bank statement you open often.} redact{Remove personal data before sharing a document.} metadata{Remove your name from a file before publishing it.} watermark{Mark a proposal as DRAFT.} page_numbers{Number the pages of a printed booklet.} header_footer{Put your logo at the top and “Page 2 of 14” at the bottom.} stamp{Mark an invoice as APPROVED.} letterhead{Put a plain letter on company letterhead.} ocr{Copy a paragraph from a scanned book page.} searchable_pdf{Make a scanned archive searchable.} ask_pdf{Ask “What is the notice period?” about a contract.} summarize{Get the gist of a 40-page report.} tasks{See what you must do, and by when, in a lease.} compare{Check what changed in a revised contract.} extract_tables{Get a price table into Excel.} receipt_extract{Prepare an expense report.} translate{Read a German contract in English.} study{Revise a course chapter with flashcards and a practice quiz.} multi_ai{Compare the prices in three quotes.} cert_sign{Sign a tender document with your company certificate.} other{}}'**
  String toolUseCase(String id);

  /// No description provided for @successSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String successSavedTo(String path);

  /// No description provided for @saveFolderLost.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA can no longer write to {folder}. Choose the folder again in Settings.'**
  String saveFolderLost(String folder);

  /// No description provided for @saveFolderAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should PDF NOVA save your files?'**
  String get saveFolderAskTitle;

  /// No description provided for @saveFolderAskBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder once. Your PDFs, scans and conversions will be saved there, visible in your file manager. Tip: create a folder named {folder} in Documents.'**
  String saveFolderAskBody(String folder);

  /// No description provided for @saveFolderChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get saveFolderChoose;

  /// No description provided for @saveFolderNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get saveFolderNotNow;

  /// No description provided for @settingsSaveLocationDocumentsBody.
  ///
  /// In en, this message translates to:
  /// **'Recommended. Visible in Files and other apps, sorted into PDF, Scans, Word, Excel and more.'**
  String get settingsSaveLocationDocumentsBody;

  /// No description provided for @settingsSaveLocationPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder…'**
  String get settingsSaveLocationPick;

  /// No description provided for @settingsSaveLocationChange.
  ///
  /// In en, this message translates to:
  /// **'Change folder ({folder})'**
  String settingsSaveLocationChange(String folder);

  /// No description provided for @settingsSaveLocationPickBody.
  ///
  /// In en, this message translates to:
  /// **'Save into a folder you choose, on the phone or an SD card.'**
  String get settingsSaveLocationPickBody;

  /// No description provided for @settingsSaveLocationAppOnly.
  ///
  /// In en, this message translates to:
  /// **'Only inside PDF NOVA'**
  String get settingsSaveLocationAppOnly;

  /// No description provided for @settingsSaveLocationAppOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Files stay in the app’s private library. Use Share or Save to device to copy one out.'**
  String get settingsSaveLocationAppOnlyBody;

  /// No description provided for @settingsSaveLocationNow.
  ///
  /// In en, this message translates to:
  /// **'New files will be saved to {path}'**
  String settingsSaveLocationNow(String path);

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @linkHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get linkHighlight;

  /// No description provided for @linkAddLink.
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get linkAddLink;

  /// No description provided for @linksSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Save} =1{Save 1 change} other{Save {count} changes}}'**
  String linksSaveChanges(int count);

  /// No description provided for @redactPreviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Preview: nothing is removed yet. Adjust the boxes, then tap Apply redactions to remove the content for good.'**
  String get redactPreviewBanner;

  /// No description provided for @redactPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get redactPreviewLabel;

  /// No description provided for @redactDone.
  ///
  /// In en, this message translates to:
  /// **'Redactions applied'**
  String get redactDone;

  /// No description provided for @signAddSignature.
  ///
  /// In en, this message translates to:
  /// **'Add signature'**
  String get signAddSignature;

  /// No description provided for @signPlacingHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move · drag a corner to resize · top handle rotates'**
  String get signPlacingHint;

  /// No description provided for @hfContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get hfContent;

  /// No description provided for @hfBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get hfBlank;

  /// No description provided for @hfText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get hfText;

  /// No description provided for @hfPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page number'**
  String get hfPageNumber;

  /// No description provided for @hfPageOfTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Page X of Y'**
  String get hfPageOfTotalLabel;

  /// No description provided for @hfTotalPages.
  ///
  /// In en, this message translates to:
  /// **'Total pages'**
  String get hfTotalPages;

  /// No description provided for @hfDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get hfDate;

  /// No description provided for @hfFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get hfFileName;

  /// No description provided for @hfImage.
  ///
  /// In en, this message translates to:
  /// **'Image / logo'**
  String get hfImage;

  /// No description provided for @hfPageOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String hfPageOfTotal(String page, String total);

  /// No description provided for @hfTextHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. CONFIDENTIAL or a project name'**
  String get hfTextHint;

  /// No description provided for @hfChooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get hfChooseImage;

  /// No description provided for @hfChangeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get hfChangeImage;

  /// No description provided for @hfImageSize.
  ///
  /// In en, this message translates to:
  /// **'Logo size'**
  String get hfImageSize;

  /// No description provided for @hfFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get hfFont;

  /// No description provided for @hfMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get hfMargin;

  /// No description provided for @hfSkipFirst.
  ///
  /// In en, this message translates to:
  /// **'Different first page'**
  String get hfSkipFirst;

  /// No description provided for @hfSkipFirstBody.
  ///
  /// In en, this message translates to:
  /// **'No header or footer on page 1 (a cover page)'**
  String get hfSkipFirstBody;

  /// No description provided for @hfMirror.
  ///
  /// In en, this message translates to:
  /// **'Mirror on even pages'**
  String get hfMirror;

  /// No description provided for @hfMirrorBody.
  ///
  /// In en, this message translates to:
  /// **'Swap left and right on even pages, for printed booklets'**
  String get hfMirrorBody;

  /// No description provided for @convertFidelityLayoutDocx.
  ///
  /// In en, this message translates to:
  /// **'Converted on your phone into an editable Word document: page size, text with its font family (Word substitutes a font that isn\'t installed), size, weight, italics, colour, alignment, line spacing and place on the page; lists, text columns, tables (cell fills, borders, merged headings), coloured areas, lines, pictures (with transparency) and the header/footer. Character spacing, charts, curves and drawn logos are not reproduced.'**
  String get convertFidelityLayoutDocx;

  /// No description provided for @convertFidelityLayoutPptx.
  ///
  /// In en, this message translates to:
  /// **'Converted on your phone: one slide per page, at the page\'s size. Rectangles, lines and pictures become editable shapes over a picture of the page\'s other graphics (curves, charts); all text becomes editable text boxes in place, with its fonts, sizes, weight and colours. Scanned pages are read with OCR when it\'s on.'**
  String get convertFidelityLayoutPptx;

  /// No description provided for @studyConcepts.
  ///
  /// In en, this message translates to:
  /// **'Key concepts'**
  String get studyConcepts;

  /// No description provided for @studySummary.
  ///
  /// In en, this message translates to:
  /// **'Section summary'**
  String get studySummary;

  /// No description provided for @studyOutline.
  ///
  /// In en, this message translates to:
  /// **'Study outline'**
  String get studyOutline;

  /// No description provided for @studyMindmap.
  ///
  /// In en, this message translates to:
  /// **'Mind map'**
  String get studyMindmap;

  /// No description provided for @studyFormulas.
  ///
  /// In en, this message translates to:
  /// **'Formulas'**
  String get studyFormulas;

  /// No description provided for @studyCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare concepts'**
  String get studyCompare;

  /// No description provided for @studyExam.
  ///
  /// In en, this message translates to:
  /// **'Exam mode'**
  String get studyExam;

  /// No description provided for @studyLikely.
  ///
  /// In en, this message translates to:
  /// **'Possible exam questions'**
  String get studyLikely;

  /// No description provided for @studyReview.
  ///
  /// In en, this message translates to:
  /// **'Memory review'**
  String get studyReview;

  /// No description provided for @studyAskMe.
  ///
  /// In en, this message translates to:
  /// **'Ask me'**
  String get studyAskMe;

  /// No description provided for @studyLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get studyLearn;

  /// No description provided for @studyPractise.
  ///
  /// In en, this message translates to:
  /// **'Practise'**
  String get studyPractise;

  /// No description provided for @studyScope.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get studyScope;

  /// No description provided for @studyCompareHint.
  ///
  /// In en, this message translates to:
  /// **'What to compare, e.g. TCP and UDP'**
  String get studyCompareHint;

  /// No description provided for @studySource.
  ///
  /// In en, this message translates to:
  /// **'Source: page {page}'**
  String studySource(int page);

  /// No description provided for @studyAskMeStart.
  ///
  /// In en, this message translates to:
  /// **'Start questions'**
  String get studyAskMeStart;

  /// No description provided for @studyNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing of this kind was found in the selected pages.'**
  String get studyNothingFound;

  /// No description provided for @studyRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get studyRegenerate;

  /// No description provided for @studySave.
  ///
  /// In en, this message translates to:
  /// **'Save set'**
  String get studySave;

  /// No description provided for @studySaved.
  ///
  /// In en, this message translates to:
  /// **'Study set saved on this device'**
  String get studySaved;

  /// No description provided for @studySavedSets.
  ///
  /// In en, this message translates to:
  /// **'Saved study sets'**
  String get studySavedSets;

  /// No description provided for @studyNoSavedSets.
  ///
  /// In en, this message translates to:
  /// **'No saved study sets for this document yet.'**
  String get studyNoSavedSets;

  /// No description provided for @studyShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get studyShowAnswer;

  /// No description provided for @studyShowAllAnswers.
  ///
  /// In en, this message translates to:
  /// **'Show all answers'**
  String get studyShowAllAnswers;

  /// No description provided for @studyHideAllAnswers.
  ///
  /// In en, this message translates to:
  /// **'Hide answers'**
  String get studyHideAllAnswers;

  /// No description provided for @studyReviewProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} reviewed'**
  String studyReviewProgress(int done, int total);

  /// No description provided for @studyReviewDone.
  ///
  /// In en, this message translates to:
  /// **'You knew {known} of {total}'**
  String studyReviewDone(int known, int total);

  /// No description provided for @studyReviewAgain.
  ///
  /// In en, this message translates to:
  /// **'Review the missed ones'**
  String get studyReviewAgain;

  /// No description provided for @studyGotIt.
  ///
  /// In en, this message translates to:
  /// **'I knew it'**
  String get studyGotIt;

  /// No description provided for @studyAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get studyAgain;

  /// No description provided for @studyQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {total}'**
  String studyQuestionOf(int n, int total);

  /// No description provided for @studyYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get studyYourAnswer;

  /// No description provided for @studyCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check my answer'**
  String get studyCheckAnswer;

  /// No description provided for @studyVerdictCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get studyVerdictCorrect;

  /// No description provided for @studyVerdictPartly.
  ///
  /// In en, this message translates to:
  /// **'Partly right'**
  String get studyVerdictPartly;

  /// No description provided for @studyVerdictIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get studyVerdictIncorrect;

  /// No description provided for @studyMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing points'**
  String get studyMissing;

  /// No description provided for @studyModelAnswer.
  ///
  /// In en, this message translates to:
  /// **'Expected answer'**
  String get studyModelAnswer;

  /// No description provided for @studyNextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get studyNextQuestion;

  /// No description provided for @studyAskMeDone.
  ///
  /// In en, this message translates to:
  /// **'Done: {n} questions answered'**
  String studyAskMeDone(int n);

  /// No description provided for @studyAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average score: {score}/100'**
  String studyAverageScore(int score);

  /// No description provided for @commonShowInFolder.
  ///
  /// In en, this message translates to:
  /// **'Show in folder'**
  String get commonShowInFolder;

  /// No description provided for @showInFolderManual.
  ///
  /// In en, this message translates to:
  /// **'Open your Files app: the file is in {folder}'**
  String showInFolderManual(String folder);

  /// No description provided for @hfEnterHeaderText.
  ///
  /// In en, this message translates to:
  /// **'Enter header text'**
  String get hfEnterHeaderText;

  /// No description provided for @hfEnterFooterText.
  ///
  /// In en, this message translates to:
  /// **'Enter footer text'**
  String get hfEnterFooterText;

  /// No description provided for @hfFontDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get hfFontDefault;

  /// No description provided for @hfFontCompatible.
  ///
  /// In en, this message translates to:
  /// **'{font}-compatible'**
  String hfFontCompatible(String font);

  /// No description provided for @hfBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get hfBold;

  /// No description provided for @aiPeopleOrgs.
  ///
  /// In en, this message translates to:
  /// **'People & organizations'**
  String get aiPeopleOrgs;

  /// No description provided for @aiTimeline.
  ///
  /// In en, this message translates to:
  /// **'Document timeline'**
  String get aiTimeline;

  /// No description provided for @aiKeyTerms.
  ///
  /// In en, this message translates to:
  /// **'Key terms & clauses'**
  String get aiKeyTerms;

  /// No description provided for @aiTypePerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get aiTypePerson;

  /// No description provided for @aiTypeOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get aiTypeOrganization;

  /// No description provided for @aiTypeClause.
  ///
  /// In en, this message translates to:
  /// **'Clause'**
  String get aiTypeClause;

  /// No description provided for @aiTypeTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get aiTypeTerm;

  /// No description provided for @ocrAutoNote.
  ///
  /// In en, this message translates to:
  /// **'Detects Arabic, Latin-script and mixed Arabic/Latin pages by itself.'**
  String get ocrAutoNote;

  /// No description provided for @ocrArabicNote.
  ///
  /// In en, this message translates to:
  /// **'Read with Tesseract (Arabic and English on the same page).'**
  String get ocrArabicNote;

  /// No description provided for @ocrLatinNote.
  ///
  /// In en, this message translates to:
  /// **'English, French, Spanish, German and Italian share one Latin-script recognizer: any of them reads all five.'**
  String get ocrLatinNote;

  /// No description provided for @ocrPagesWithoutText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page had no readable text and stays image-only.} other{{count} pages had no readable text and stay image-only.}}'**
  String ocrPagesWithoutText(int count);

  /// No description provided for @scanNotSearchableTitle.
  ///
  /// In en, this message translates to:
  /// **'This PDF isn\'t searchable'**
  String get scanNotSearchableTitle;

  /// No description provided for @scanOcrNoText.
  ///
  /// In en, this message translates to:
  /// **'No text was recognized on the scanned pages, so the scan was saved without a text layer. Try again with better light, or choose the document\'s language.'**
  String get scanOcrNoText;

  /// No description provided for @scanOcrFailed.
  ///
  /// In en, this message translates to:
  /// **'Text was recognized but could not be added as a searchable layer, so the scan was saved without it. Run Searchable PDF on it to try again.'**
  String get scanOcrFailed;

  /// No description provided for @qaImportPdf.
  ///
  /// In en, this message translates to:
  /// **'Import PDF'**
  String get qaImportPdf;

  /// No description provided for @qaScanSub.
  ///
  /// In en, this message translates to:
  /// **'Camera & OCR'**
  String get qaScanSub;

  /// No description provided for @qaImportSub.
  ///
  /// In en, this message translates to:
  /// **'Cloud & Device'**
  String get qaImportSub;

  /// No description provided for @qaEditSub.
  ///
  /// In en, this message translates to:
  /// **'Edit text & objects'**
  String get qaEditSub;

  /// No description provided for @qaToolsSuite.
  ///
  /// In en, this message translates to:
  /// **'Tools Suite'**
  String get qaToolsSuite;

  /// No description provided for @qaToolsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 utility} other{{count} utilities}}'**
  String qaToolsCount(int count);

  /// No description provided for @homeAiStudy.
  ///
  /// In en, this message translates to:
  /// **'AI Study'**
  String get homeAiStudy;

  /// No description provided for @categoryTax.
  ///
  /// In en, this message translates to:
  /// **'Tax & Fiscal'**
  String get categoryTax;

  /// No description provided for @filesViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get filesViewAll;

  /// No description provided for @filesAllFoldersTitle.
  ///
  /// In en, this message translates to:
  /// **'All folders'**
  String get filesAllFoldersTitle;

  /// No description provided for @searchFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get searchFolders;

  /// No description provided for @searchDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get searchDocuments;

  /// No description provided for @settingsAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent tint'**
  String get settingsAccent;

  /// No description provided for @accentIndigo.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Indigo'**
  String get accentIndigo;

  /// No description provided for @accentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// No description provided for @accentEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get accentEmerald;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// No description provided for @settingsAppLock.
  ///
  /// In en, this message translates to:
  /// **'Biometric app lock'**
  String get settingsAppLock;

  /// No description provided for @settingsAppLockCredential.
  ///
  /// In en, this message translates to:
  /// **'Unlocks with your screen lock'**
  String get settingsAppLockCredential;

  /// No description provided for @settingsAppLockNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock first'**
  String get settingsAppLockNotEnrolled;

  /// No description provided for @settingsAppLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device'**
  String get settingsAppLockUnavailable;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock PDF NOVA'**
  String get appLockReason;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA is locked'**
  String get appLockTitle;

  /// No description provided for @appLockBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock with your fingerprint, face or screen lock.'**
  String get appLockBody;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @hfShowPage.
  ///
  /// In en, this message translates to:
  /// **'Show the whole page'**
  String get hfShowPage;

  /// No description provided for @hfZoomHeader.
  ///
  /// In en, this message translates to:
  /// **'Zoom to the header'**
  String get hfZoomHeader;

  /// No description provided for @hfZoomFooter.
  ///
  /// In en, this message translates to:
  /// **'Zoom to the footer'**
  String get hfZoomFooter;

  /// No description provided for @signVault.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get signVault;

  /// No description provided for @signDrawTab.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get signDrawTab;

  /// No description provided for @signImageTab.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get signImageTab;

  /// No description provided for @signImageBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo or image of your signature. PDF NOVA trims the empty margins around it.'**
  String get signImageBody;

  /// No description provided for @signRemoveBackground.
  ///
  /// In en, this message translates to:
  /// **'Remove white background'**
  String get signRemoveBackground;

  /// No description provided for @signRemoveBackgroundBody.
  ///
  /// In en, this message translates to:
  /// **'Paper becomes transparent; the ink keeps its colour'**
  String get signRemoveBackgroundBody;

  /// No description provided for @signChooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get signChooseImage;

  /// No description provided for @signAutoSave.
  ///
  /// In en, this message translates to:
  /// **'Auto-save to vault'**
  String get signAutoSave;

  /// No description provided for @signAutoSaveBody.
  ///
  /// In en, this message translates to:
  /// **'New signatures are kept for one-tap reuse'**
  String get signAutoSaveBody;

  /// No description provided for @signDateStamp.
  ///
  /// In en, this message translates to:
  /// **'Include date stamp'**
  String get signDateStamp;

  /// No description provided for @signDateStampBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s date under the signature'**
  String get signDateStampBody;

  /// No description provided for @signVaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved signatures'**
  String get signVaultTitle;

  /// No description provided for @signVaultPrivate.
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get signVaultPrivate;

  /// No description provided for @signDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get signDefault;

  /// No description provided for @signSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get signSetDefault;

  /// No description provided for @adPanelNote.
  ///
  /// In en, this message translates to:
  /// **'Ads keep PDF NOVA free'**
  String get adPanelNote;

  /// No description provided for @settingsCloudStorage.
  ///
  /// In en, this message translates to:
  /// **'Cloud & storage'**
  String get settingsCloudStorage;

  /// No description provided for @settingsVaultSync.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Vault Sync'**
  String get settingsVaultSync;

  /// No description provided for @settingsVaultSyncSub.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted sync'**
  String get settingsVaultSyncSub;

  /// No description provided for @settingsStorageCleaner.
  ///
  /// In en, this message translates to:
  /// **'Storage cleaner'**
  String get settingsStorageCleaner;

  /// No description provided for @settingsStorageCleanerSub.
  ///
  /// In en, this message translates to:
  /// **'Cache and temporary files'**
  String get settingsStorageCleanerSub;

  /// No description provided for @settingsCleanSize.
  ///
  /// In en, this message translates to:
  /// **'Clean {size}'**
  String settingsCleanSize(String size);

  /// No description provided for @settingsNothingToClean.
  ///
  /// In en, this message translates to:
  /// **'Nothing to clean'**
  String get settingsNothingToClean;

  /// No description provided for @settingsSecurityBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Document security & biometrics'**
  String get settingsSecurityBiometrics;

  /// No description provided for @settingsCryptoSignatures.
  ///
  /// In en, this message translates to:
  /// **'Cryptographic signatures'**
  String get settingsCryptoSignatures;

  /// No description provided for @settingsScanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get settingsScanner;

  /// No description provided for @settingsAutoRectify.
  ///
  /// In en, this message translates to:
  /// **'Auto-rectify & perspective'**
  String get settingsAutoRectify;

  /// No description provided for @settingsAutoRectifySub.
  ///
  /// In en, this message translates to:
  /// **'Find edges, straighten and crop'**
  String get settingsAutoRectifySub;

  /// No description provided for @settingsScanQualitySub.
  ///
  /// In en, this message translates to:
  /// **'Sharper scans use more memory'**
  String get settingsScanQualitySub;

  /// No description provided for @scanQualityFast.
  ///
  /// In en, this message translates to:
  /// **'Fast (120 DPI)'**
  String get scanQualityFast;

  /// No description provided for @settingsOfflineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline mode'**
  String get settingsOfflineMode;

  /// No description provided for @settingsOfflineModeSub.
  ///
  /// In en, this message translates to:
  /// **'Keep all processing on this device'**
  String get settingsOfflineModeSub;

  /// No description provided for @offlineModeBlocked.
  ///
  /// In en, this message translates to:
  /// **'Offline mode is on. This tool needs a cloud service, so it can\'t run while processing stays on this device.'**
  String get offlineModeBlocked;

  /// No description provided for @offlineModeOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Offline mode settings'**
  String get offlineModeOpenSettings;

  /// No description provided for @settingsVersionBuild.
  ///
  /// In en, this message translates to:
  /// **'Version & build'**
  String get settingsVersionBuild;

  /// No description provided for @settingsVersionValue.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA v{version} • Build {build}'**
  String settingsVersionValue(String version, String build);

  /// No description provided for @settingsVersionUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates are delivered through Google Play.'**
  String get settingsVersionUpdates;

  /// No description provided for @protectLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted on this device'**
  String get protectLocalTitle;

  /// No description provided for @protectProtectedTag.
  ///
  /// In en, this message translates to:
  /// **'Password protected'**
  String get protectProtectedTag;

  /// No description provided for @protectUnprotectedTag.
  ///
  /// In en, this message translates to:
  /// **'Unprotected'**
  String get protectUnprotectedTag;

  /// No description provided for @protectEncryption.
  ///
  /// In en, this message translates to:
  /// **'Encryption standard'**
  String get protectEncryption;

  /// No description provided for @protectRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get protectRecommended;

  /// No description provided for @protectAes256Sub.
  ///
  /// In en, this message translates to:
  /// **'Strongest protection, supported by current PDF readers.'**
  String get protectAes256Sub;

  /// No description provided for @protectAes128Sub.
  ///
  /// In en, this message translates to:
  /// **'For older PDF readers (Acrobat 7 and earlier).'**
  String get protectAes128Sub;

  /// No description provided for @protectOpenPassword.
  ///
  /// In en, this message translates to:
  /// **'Document open password'**
  String get protectOpenPassword;

  /// No description provided for @protectOpenPasswordSub.
  ///
  /// In en, this message translates to:
  /// **'Needed every time the document is opened.'**
  String get protectOpenPasswordSub;

  /// No description provided for @protectStrengthDetail.
  ///
  /// In en, this message translates to:
  /// **'{count} characters • about {bits} bits'**
  String protectStrengthDetail(int count, int bits);

  /// No description provided for @protectRestrict.
  ///
  /// In en, this message translates to:
  /// **'Restrict editing & copying'**
  String get protectRestrict;

  /// No description provided for @protectRestrictSub.
  ///
  /// In en, this message translates to:
  /// **'Choose what people who open the file may do.'**
  String get protectRestrictSub;

  /// No description provided for @protectPrintSub.
  ///
  /// In en, this message translates to:
  /// **'Print resolution allowed for readers'**
  String get protectPrintSub;

  /// No description provided for @protectPrintHigh.
  ///
  /// In en, this message translates to:
  /// **'High resolution'**
  String get protectPrintHigh;

  /// No description provided for @protectPrintLow.
  ///
  /// In en, this message translates to:
  /// **'Low resolution'**
  String get protectPrintLow;

  /// No description provided for @protectCopy.
  ///
  /// In en, this message translates to:
  /// **'Content copying & extraction'**
  String get protectCopy;

  /// No description provided for @protectCopySub.
  ///
  /// In en, this message translates to:
  /// **'Copy text and images to other apps. Screen readers always keep access.'**
  String get protectCopySub;

  /// No description provided for @protectAnnotations.
  ///
  /// In en, this message translates to:
  /// **'Annotations & form filling'**
  String get protectAnnotations;

  /// No description provided for @protectAnnotationsSub.
  ///
  /// In en, this message translates to:
  /// **'Comments, markup and filling form fields'**
  String get protectAnnotationsSub;

  /// No description provided for @protectAssembly.
  ///
  /// In en, this message translates to:
  /// **'Page reordering & assembly'**
  String get protectAssembly;

  /// No description provided for @protectAssemblySub.
  ///
  /// In en, this message translates to:
  /// **'Insert, rotate, delete or extract pages'**
  String get protectAssemblySub;

  /// No description provided for @protectOwnerPassword.
  ///
  /// In en, this message translates to:
  /// **'Permissions password (optional)'**
  String get protectOwnerPassword;

  /// No description provided for @protectOwnerPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Needed to change the permissions later. Without it, anyone who knows the open password can lift the restrictions.'**
  String get protectOwnerPasswordHelp;

  /// No description provided for @protectOwnerSame.
  ///
  /// In en, this message translates to:
  /// **'Use a different password from the open password, or the restrictions can be lifted by anyone who opens the file.'**
  String get protectOwnerSame;

  /// No description provided for @redactTabAreas.
  ///
  /// In en, this message translates to:
  /// **'Text / Area'**
  String get redactTabAreas;

  /// No description provided for @redactTabFind.
  ///
  /// In en, this message translates to:
  /// **'Search PII'**
  String get redactTabFind;

  /// No description provided for @redactTabSanitize.
  ///
  /// In en, this message translates to:
  /// **'Sanitize'**
  String get redactTabSanitize;

  /// No description provided for @redactOnPage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing marked on this page} =1{1 item marked on this page} other{{count} items marked on this page}}'**
  String redactOnPage(int count);

  /// No description provided for @redactWholePage.
  ///
  /// In en, this message translates to:
  /// **'Redact whole page'**
  String get redactWholePage;

  /// No description provided for @redactPiiTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal data detection'**
  String get redactPiiTitle;

  /// No description provided for @redactPiiSub.
  ///
  /// In en, this message translates to:
  /// **'Finds emails, card numbers, IBANs, US SSNs and phone numbers by pattern, on this device. Scanned pages need OCR first.'**
  String get redactPiiSub;

  /// No description provided for @redactPiiScan.
  ///
  /// In en, this message translates to:
  /// **'Scan document'**
  String get redactPiiScan;

  /// No description provided for @redactPiiNone.
  ///
  /// In en, this message translates to:
  /// **'No personal data patterns found in the text of this document.'**
  String get redactPiiNone;

  /// No description provided for @redactPiiMark.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Select what to redact} =1{Mark 1 item} other{Mark {count} items}}'**
  String redactPiiMark(int count);

  /// No description provided for @redactPiiMarked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 area marked. Check it on the page before applying.} other{{count} areas marked. Check them on the pages before applying.}}'**
  String redactPiiMarked(int count);

  /// No description provided for @redactPiiEmail.
  ///
  /// In en, this message translates to:
  /// **'Email addresses'**
  String get redactPiiEmail;

  /// No description provided for @redactPiiCard.
  ///
  /// In en, this message translates to:
  /// **'Card numbers'**
  String get redactPiiCard;

  /// No description provided for @redactPiiIban.
  ///
  /// In en, this message translates to:
  /// **'IBANs'**
  String get redactPiiIban;

  /// No description provided for @redactPiiSsn.
  ///
  /// In en, this message translates to:
  /// **'US SSNs'**
  String get redactPiiSsn;

  /// No description provided for @redactPiiPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers'**
  String get redactPiiPhone;

  /// No description provided for @redactSanitizeSub.
  ///
  /// In en, this message translates to:
  /// **'Always done when you apply redactions:'**
  String get redactSanitizeSub;

  /// No description provided for @redactSanitizeMeta.
  ///
  /// In en, this message translates to:
  /// **'Document metadata removed'**
  String get redactSanitizeMeta;

  /// No description provided for @redactSanitizeMetaSub.
  ///
  /// In en, this message translates to:
  /// **'Title, author, creator app and dates are not copied to the redacted file.'**
  String get redactSanitizeMetaSub;

  /// No description provided for @redactSanitizeOutline.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks & attachments removed'**
  String get redactSanitizeOutline;

  /// No description provided for @redactSanitizeOutlineSub.
  ///
  /// In en, this message translates to:
  /// **'The outline, bookmarks and embedded files are not copied.'**
  String get redactSanitizeOutlineSub;

  /// No description provided for @redactSanitizePages.
  ///
  /// In en, this message translates to:
  /// **'Hidden content under marks removed'**
  String get redactSanitizePages;

  /// No description provided for @redactSanitizePagesSub.
  ///
  /// In en, this message translates to:
  /// **'Pages with marks are rebuilt as images: their text, vector content, annotations and form fields are gone. Other pages are copied unchanged.'**
  String get redactSanitizePagesSub;

  /// No description provided for @redactSanitizeVerify.
  ///
  /// In en, this message translates to:
  /// **'Result verified'**
  String get redactSanitizeVerify;

  /// No description provided for @redactSanitizeVerifySub.
  ///
  /// In en, this message translates to:
  /// **'The new file is reopened and checked: redacted pages carry no text and searched terms are gone. Nothing is saved if a check fails.'**
  String get redactSanitizeVerifySub;

  /// No description provided for @organizeApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Apply changes & export (1 page)} other{Apply changes & export ({count} pages)}}'**
  String organizeApply(int count);

  /// No description provided for @organizeAddFiles.
  ///
  /// In en, this message translates to:
  /// **'Add files / merge'**
  String get organizeAddFiles;

  /// No description provided for @organizeInsertBlank.
  ///
  /// In en, this message translates to:
  /// **'Insert blank page'**
  String get organizeInsertBlank;

  /// No description provided for @organizeRotateAll.
  ///
  /// In en, this message translates to:
  /// **'Rotate all'**
  String get organizeRotateAll;

  /// No description provided for @organizeSelectedOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} selected'**
  String organizeSelectedOf(int count, int total);

  /// No description provided for @organizeBlankPage.
  ///
  /// In en, this message translates to:
  /// **'Blank page'**
  String get organizeBlankPage;

  /// No description provided for @organizeExtractShort.
  ///
  /// In en, this message translates to:
  /// **'Extract'**
  String get organizeExtractShort;

  /// No description provided for @tocOutline.
  ///
  /// In en, this message translates to:
  /// **'Document outline'**
  String get tocOutline;

  /// No description provided for @tocPageBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Page bookmarks'**
  String get tocPageBookmarks;

  /// No description provided for @tocOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open this page'**
  String get tocOpenPage;

  /// No description provided for @tocExpandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get tocExpandAll;

  /// No description provided for @tocCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get tocCollapseAll;

  /// No description provided for @tocNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No entry matches your search.'**
  String get tocNoMatch;

  /// No description provided for @tocPageChip.
  ///
  /// In en, this message translates to:
  /// **'P. {page}'**
  String tocPageChip(int page);

  /// No description provided for @tocBookmarkPage.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this page in PDF NOVA'**
  String get tocBookmarkPage;

  /// No description provided for @tocNoBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No page bookmarks yet. Bookmark pages while reading, or with the star next to an outline entry. Bookmarks stay in PDF NOVA; the outline is saved into the PDF.'**
  String get tocNoBookmarks;

  /// No description provided for @tocAddToOutline.
  ///
  /// In en, this message translates to:
  /// **'Add to outline'**
  String get tocAddToOutline;

  /// No description provided for @tocEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} =1{1 entry} other{{count} entries}}'**
  String tocEntries(int count);

  /// No description provided for @tocAddShort.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get tocAddShort;

  /// No description provided for @tocSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search headings or bookmarks…'**
  String get tocSearchHint;

  /// No description provided for @extractImagesEmbeddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Embedded images, not whole pages'**
  String get extractImagesEmbeddedTitle;

  /// No description provided for @extractImagesWholePages.
  ///
  /// In en, this message translates to:
  /// **'Convert whole pages to images instead'**
  String get extractImagesWholePages;

  /// No description provided for @extractImagesZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get extractImagesZoom;

  /// No description provided for @extractImagesPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String extractImagesPage(int page);

  /// No description provided for @extractImagesExport.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Select images to export} =1{Export 1 image} other{Export {count} images}}'**
  String extractImagesExport(int count);

  /// No description provided for @extractImagesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image selected • {size}} other{{count} images selected • {size}}}'**
  String extractImagesSelected(int count, String size);

  /// No description provided for @extractImagesScanning.
  ///
  /// In en, this message translates to:
  /// **'Looking for images…'**
  String get extractImagesScanning;

  /// No description provided for @extractImagesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No images} =1{1 image found} other{{count} images found}}'**
  String extractImagesFound(int count);

  /// No description provided for @extractImagesNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Its pages are made of text and vector drawings only. To get pictures of the pages, convert them to JPG or PNG.'**
  String get extractImagesNoneBody;

  /// No description provided for @extractImagesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}}'**
  String extractImagesAvailable(int count);

  /// No description provided for @extractImagesSettings.
  ///
  /// In en, this message translates to:
  /// **'Export settings'**
  String get extractImagesSettings;

  /// No description provided for @extractImagesFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get extractImagesFormat;

  /// No description provided for @extractImagesOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get extractImagesOriginal;

  /// No description provided for @extractImagesSkipSmall.
  ///
  /// In en, this message translates to:
  /// **'Skip tiny images'**
  String get extractImagesSkipSmall;

  /// No description provided for @extractImagesSkipSmallSub.
  ///
  /// In en, this message translates to:
  /// **'Spacers, bullets and icons under 100 px'**
  String get extractImagesSkipSmallSub;

  /// No description provided for @extractImagesHidden.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hidden} other{{count} hidden}}'**
  String extractImagesHidden(int count);

  /// No description provided for @designScope.
  ///
  /// In en, this message translates to:
  /// **'Apply to'**
  String get designScope;

  /// No description provided for @designSkipFirst.
  ///
  /// In en, this message translates to:
  /// **'All but the cover'**
  String get designSkipFirst;

  /// No description provided for @designFirstOnly.
  ///
  /// In en, this message translates to:
  /// **'First page only'**
  String get designFirstOnly;

  /// No description provided for @designCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get designCustomRange;

  /// No description provided for @designType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get designType;

  /// No description provided for @designTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get designTypeText;

  /// No description provided for @designTypeLogo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get designTypeLogo;

  /// No description provided for @designPickLogo.
  ///
  /// In en, this message translates to:
  /// **'Choose a logo image'**
  String get designPickLogo;

  /// No description provided for @designPickLogoSub.
  ///
  /// In en, this message translates to:
  /// **'PNG with transparency works best'**
  String get designPickLogoSub;

  /// No description provided for @designStampPresets.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get designStampPresets;

  /// No description provided for @designNewStamp.
  ///
  /// In en, this message translates to:
  /// **'New stamp text'**
  String get designNewStamp;

  /// No description provided for @designLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get designLayout;

  /// No description provided for @designSingle.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get designSingle;

  /// No description provided for @designTiled.
  ///
  /// In en, this message translates to:
  /// **'Tiled'**
  String get designTiled;

  /// No description provided for @designOrientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get designOrientation;

  /// No description provided for @designDiagonal.
  ///
  /// In en, this message translates to:
  /// **'Diagonal'**
  String get designDiagonal;

  /// No description provided for @designHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get designHorizontal;

  /// No description provided for @designTilt.
  ///
  /// In en, this message translates to:
  /// **'Tilt'**
  String get designTilt;

  /// No description provided for @letterheadSource.
  ///
  /// In en, this message translates to:
  /// **'Letterhead or background'**
  String get letterheadSource;

  /// No description provided for @letterheadPdfSub.
  ///
  /// In en, this message translates to:
  /// **'First page of a PDF, placed behind every page'**
  String get letterheadPdfSub;

  /// No description provided for @letterheadImageSub.
  ///
  /// In en, this message translates to:
  /// **'A picture (PNG or JPEG), placed behind each page'**
  String get letterheadImageSub;

  /// No description provided for @compareActive.
  ///
  /// In en, this message translates to:
  /// **'Active comparison'**
  String get compareActive;

  /// No description provided for @compareSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get compareSwap;

  /// No description provided for @compareExport.
  ///
  /// In en, this message translates to:
  /// **'Export Diff Report (PDF / Summary)'**
  String get compareExport;

  /// No description provided for @comparePageCounts.
  ///
  /// In en, this message translates to:
  /// **'Page count differs: {a} vs {b}'**
  String comparePageCounts(int a, int b);

  /// No description provided for @compareListView.
  ///
  /// In en, this message translates to:
  /// **'List View'**
  String get compareListView;

  /// No description provided for @comparePageMap.
  ///
  /// In en, this message translates to:
  /// **'Page map'**
  String get comparePageMap;

  /// No description provided for @compareFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All changes'**
  String get compareFilterAll;

  /// No description provided for @compareFilterAdded.
  ///
  /// In en, this message translates to:
  /// **'Additions'**
  String get compareFilterAdded;

  /// No description provided for @compareFilterRemoved.
  ///
  /// In en, this message translates to:
  /// **'Deletions'**
  String get compareFilterRemoved;

  /// No description provided for @compareBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get compareBoth;

  /// No description provided for @compareOnePdfOnly.
  ///
  /// In en, this message translates to:
  /// **'In one PDF only'**
  String get compareOnePdfOnly;

  /// No description provided for @compareUnchanged.
  ///
  /// In en, this message translates to:
  /// **'unchanged'**
  String get compareUnchanged;

  /// No description provided for @comparePagesAnalyzed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page analyzed} other{{count} pages analyzed}}'**
  String comparePagesAnalyzed(int count);

  /// No description provided for @compareScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'What is compared'**
  String get compareScopeTitle;

  /// No description provided for @compareScopeBody.
  ///
  /// In en, this message translates to:
  /// **'The text of each page word by word, pages that exist in only one file, page sizes and document properties. With \"Ignore whitespace & formatting\", words split across lines and typographic quotes or dashes do not count as changes. Images and colours are not compared.'**
  String get compareScopeBody;

  /// No description provided for @extractTabReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts & invoices'**
  String get extractTabReceipts;

  /// No description provided for @extractTabTables.
  ///
  /// In en, this message translates to:
  /// **'Data tables'**
  String get extractTabTables;

  /// No description provided for @tablesEditCell.
  ///
  /// In en, this message translates to:
  /// **'Edit cell'**
  String get tablesEditCell;

  /// No description provided for @tablesHintEdit.
  ///
  /// In en, this message translates to:
  /// **'Tables are detected from text alignment: check them. Tap a table title to include or skip it, tap any cell to correct it.'**
  String get tablesHintEdit;

  /// No description provided for @tablesAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get tablesAddRow;

  /// No description provided for @tablesOutput.
  ///
  /// In en, this message translates to:
  /// **'Output format'**
  String get tablesOutput;

  /// No description provided for @tablesCsv.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated (.csv)'**
  String get tablesCsv;

  /// No description provided for @tablesCsvSub.
  ///
  /// In en, this message translates to:
  /// **'One file per table, opens anywhere'**
  String get tablesCsvSub;

  /// No description provided for @tablesXlsx.
  ///
  /// In en, this message translates to:
  /// **'Microsoft Excel (.xlsx)'**
  String get tablesXlsx;

  /// No description provided for @tablesXlsxSub.
  ///
  /// In en, this message translates to:
  /// **'One workbook, a sheet per table; amounts stored as numbers'**
  String get tablesXlsxSub;

  /// No description provided for @tablesExportXlsx.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Select tables to export} =1{Export 1 table to Excel} other{Export {count} tables to Excel}}'**
  String tablesExportXlsx(int count);

  /// No description provided for @receiptExportXlsx.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel (.xlsx)'**
  String get receiptExportXlsx;

  /// No description provided for @receiptExtracted.
  ///
  /// In en, this message translates to:
  /// **'Extracted fields'**
  String get receiptExtracted;

  /// No description provided for @receiptFieldsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} fields found'**
  String receiptFieldsFound(int count, int total);

  /// No description provided for @repairChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get repairChecking;

  /// No description provided for @repairUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Unreadable'**
  String get repairUnreadable;

  /// No description provided for @repairHealthy.
  ///
  /// In en, this message translates to:
  /// **'No damage found'**
  String get repairHealthy;

  /// No description provided for @repairIssues.
  ///
  /// In en, this message translates to:
  /// **'Issues found'**
  String get repairIssues;

  /// No description provided for @repairDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Structure check'**
  String get repairDiagnostics;

  /// No description provided for @repairDiagnosticsSub.
  ///
  /// In en, this message translates to:
  /// **'What PDF NOVA can read in this file, checked on this device'**
  String get repairDiagnosticsSub;

  /// No description provided for @repairHeader.
  ///
  /// In en, this message translates to:
  /// **'PDF header'**
  String get repairHeader;

  /// No description provided for @repairEof.
  ///
  /// In en, this message translates to:
  /// **'End-of-file marker'**
  String get repairEof;

  /// No description provided for @repairEngine.
  ///
  /// In en, this message translates to:
  /// **'Opens in the repair engine'**
  String get repairEngine;

  /// No description provided for @repairStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict parser'**
  String get repairStrict;

  /// No description provided for @repairMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get repairMissing;

  /// No description provided for @repairFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get repairFound;

  /// No description provided for @repairFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get repairFailed;

  /// No description provided for @repairOk.
  ///
  /// In en, this message translates to:
  /// **'Readable'**
  String get repairOk;

  /// No description provided for @repairCantTitle.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be repaired here'**
  String get repairCantTitle;

  /// No description provided for @repairCantBody.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA\'s engine can\'t open it at all, so there is nothing to rebuild from. The file may be truncated, not a PDF, or damaged beyond on-device repair. Try getting a fresh copy from its source.'**
  String get repairCantBody;

  /// No description provided for @repairHealthyTitle.
  ///
  /// In en, this message translates to:
  /// **'This PDF looks healthy'**
  String get repairHealthyTitle;

  /// No description provided for @repairHealthyBody.
  ///
  /// In en, this message translates to:
  /// **'No structural damage was found. Rebuilding it anyway rewrites its structure, which can help apps that still refuse to open it.'**
  String get repairHealthyBody;

  /// No description provided for @repairMode.
  ///
  /// In en, this message translates to:
  /// **'Reconstruction mode'**
  String get repairMode;

  /// No description provided for @repairRebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild structure'**
  String get repairRebuild;

  /// No description provided for @repairRebuildSub.
  ///
  /// In en, this message translates to:
  /// **'Rewrites the cross-reference table and page tree into a new file. Keeps text, images and vector quality.'**
  String get repairRebuildSub;

  /// No description provided for @repairRaster.
  ///
  /// In en, this message translates to:
  /// **'Rebuild pages as images'**
  String get repairRaster;

  /// No description provided for @repairRasterSub.
  ///
  /// In en, this message translates to:
  /// **'Redraws every page that still renders as a picture. For badly damaged drawing content; text is no longer selectable and pages that fail are skipped.'**
  String get repairRasterSub;

  /// No description provided for @repairText.
  ///
  /// In en, this message translates to:
  /// **'Salvage text only'**
  String get repairText;

  /// No description provided for @repairTextSub.
  ///
  /// In en, this message translates to:
  /// **'Recovers the readable text into a new plain PDF. Layout and images are lost.'**
  String get repairTextSub;

  /// No description provided for @repairVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking the repaired file…'**
  String get repairVerifying;

  /// No description provided for @repairLocal.
  ///
  /// In en, this message translates to:
  /// **'Repaired on this device; the file is never uploaded. The original stays untouched.'**
  String get repairLocal;

  /// No description provided for @webAddress.
  ///
  /// In en, this message translates to:
  /// **'Web address'**
  String get webAddress;

  /// No description provided for @webLayout.
  ///
  /// In en, this message translates to:
  /// **'Page layout'**
  String get webLayout;

  /// No description provided for @webOrientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get webOrientation;

  /// No description provided for @webPortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get webPortrait;

  /// No description provided for @webLandscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get webLandscape;

  /// No description provided for @webMargins.
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get webMargins;

  /// No description provided for @webMarginsSub.
  ///
  /// In en, this message translates to:
  /// **'About 1.3 cm around the page; off for edge-to-edge'**
  String get webMarginsSub;

  /// No description provided for @webStampSource.
  ///
  /// In en, this message translates to:
  /// **'Add source address & date'**
  String get webStampSource;

  /// No description provided for @webStampSourceSub.
  ///
  /// In en, this message translates to:
  /// **'Small line at the bottom of every page'**
  String get webStampSourceSub;

  /// No description provided for @webPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Loaded by your phone'**
  String get webPrivacyTitle;

  /// No description provided for @webLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'What gets captured'**
  String get webLimitsTitle;

  /// No description provided for @convertTabFromPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF to other formats'**
  String get convertTabFromPdf;

  /// No description provided for @convertTabToPdf.
  ///
  /// In en, this message translates to:
  /// **'Documents to PDF'**
  String get convertTabToPdf;

  /// No description provided for @convertAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted: {formats}'**
  String convertAccepted(String formats);

  /// No description provided for @convertOfficeFormats.
  ///
  /// In en, this message translates to:
  /// **'Office formats'**
  String get convertOfficeFormats;

  /// No description provided for @convertWord.
  ///
  /// In en, this message translates to:
  /// **'Word (.docx)'**
  String get convertWord;

  /// No description provided for @convertWordSub.
  ///
  /// In en, this message translates to:
  /// **'Text and layout, editable in Word'**
  String get convertWordSub;

  /// No description provided for @convertExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel (.xlsx)'**
  String get convertExcel;

  /// No description provided for @convertExcelSub.
  ///
  /// In en, this message translates to:
  /// **'Tables and text as spreadsheet cells'**
  String get convertExcelSub;

  /// No description provided for @convertPowerPoint.
  ///
  /// In en, this message translates to:
  /// **'PowerPoint (.pptx)'**
  String get convertPowerPoint;

  /// No description provided for @convertPowerPointSub.
  ///
  /// In en, this message translates to:
  /// **'Each page as a slide'**
  String get convertPowerPointSub;

  /// No description provided for @convertOtherTools.
  ///
  /// In en, this message translates to:
  /// **'More conversions'**
  String get convertOtherTools;

  /// No description provided for @convertImages.
  ///
  /// In en, this message translates to:
  /// **'Images (JPG / PNG)'**
  String get convertImages;

  /// No description provided for @convertImagesSub.
  ///
  /// In en, this message translates to:
  /// **'Each page as a picture'**
  String get convertImagesSub;

  /// No description provided for @convertCsv.
  ///
  /// In en, this message translates to:
  /// **'Tables to CSV / Excel'**
  String get convertCsv;

  /// No description provided for @convertCsvSub.
  ///
  /// In en, this message translates to:
  /// **'Detected tables, editable before export'**
  String get convertCsvSub;

  /// No description provided for @convertPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF first'**
  String get convertPickFirst;

  /// No description provided for @readPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get readPlaying;

  /// No description provided for @readPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get readPaused;

  /// No description provided for @readMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Less than a minute left on this page} =1{About 1 min left on this page} other{About {count} min left on this page}}'**
  String readMinutesLeft(int count);

  /// No description provided for @readSleepAt.
  ///
  /// In en, this message translates to:
  /// **'Stops at {time}'**
  String readSleepAt(String time);

  /// No description provided for @readTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a sentence on the page to read from there'**
  String get readTapHint;

  /// No description provided for @readVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get readVoice;

  /// No description provided for @readNoVoices.
  ///
  /// In en, this message translates to:
  /// **'No voices for this language were found. Install one in Android settings → Text-to-speech.'**
  String get readNoVoices;

  /// No description provided for @readVoiceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Voice & speed'**
  String get readVoiceSpeed;

  /// No description provided for @readPitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get readPitch;

  /// No description provided for @readVoiceDefault.
  ///
  /// In en, this message translates to:
  /// **'Default voice'**
  String get readVoiceDefault;

  /// No description provided for @readSleepOff.
  ///
  /// In en, this message translates to:
  /// **'No sleep timer'**
  String get readSleepOff;

  /// No description provided for @readSleepMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String readSleepMinutes(int minutes);

  /// No description provided for @formsTabFill.
  ///
  /// In en, this message translates to:
  /// **'Fill & complete'**
  String get formsTabFill;

  /// No description provided for @formsTabBuild.
  ///
  /// In en, this message translates to:
  /// **'Form builder'**
  String get formsTabBuild;

  /// No description provided for @formsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} fields completed'**
  String formsCompleted(int done, int total);

  /// No description provided for @formsJumpEmpty.
  ///
  /// In en, this message translates to:
  /// **'Next empty'**
  String get formsJumpEmpty;

  /// No description provided for @formsSignTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign this document'**
  String get formsSignTitle;

  /// No description provided for @formsSignSub.
  ///
  /// In en, this message translates to:
  /// **'Signature fields are signed in Sign PDF (drawn, typed or image signature)'**
  String get formsSignSub;

  /// No description provided for @formFieldDropdown.
  ///
  /// In en, this message translates to:
  /// **'Dropdown'**
  String get formFieldDropdown;

  /// No description provided for @formDropdownOptions.
  ///
  /// In en, this message translates to:
  /// **'Dropdown choices'**
  String get formDropdownOptions;

  /// No description provided for @formDropdownOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Yes, No, Maybe'**
  String get formDropdownOptionsHint;

  /// No description provided for @formRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get formRename;

  /// No description provided for @studyReading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get studyReading;

  /// No description provided for @studyTextReady.
  ///
  /// In en, this message translates to:
  /// **'Text ready'**
  String get studyTextReady;

  /// No description provided for @studyHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get studyHowMany;

  /// No description provided for @studyShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get studyShuffle;

  /// No description provided for @studyExportAnki.
  ///
  /// In en, this message translates to:
  /// **'Anki deck (CSV)'**
  String get studyExportAnki;

  /// No description provided for @studyExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get studyExportPdf;

  /// No description provided for @studyCardsRated.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} cards rated'**
  String studyCardsRated(int done, int total);

  /// No description provided for @studyMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery {percent}%'**
  String studyMastery(int percent);

  /// No description provided for @studyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get studyHard;

  /// No description provided for @studyGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get studyGood;

  /// No description provided for @studyMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get studyMastered;

  /// No description provided for @translateSingle.
  ///
  /// In en, this message translates to:
  /// **'Single document'**
  String get translateSingle;

  /// No description provided for @translateAcross.
  ///
  /// In en, this message translates to:
  /// **'Across documents'**
  String get translateAcross;

  /// No description provided for @translateWhat.
  ///
  /// In en, this message translates to:
  /// **'What to translate'**
  String get translateWhat;

  /// No description provided for @translateFromAuto.
  ///
  /// In en, this message translates to:
  /// **'Source: detected'**
  String get translateFromAuto;

  /// No description provided for @translateOnly.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translateOnly;

  /// No description provided for @translateSideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get translateSideBySide;

  /// No description provided for @translateOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get translateOriginal;

  /// No description provided for @translateSaveBilingual.
  ///
  /// In en, this message translates to:
  /// **'Save bilingual PDF'**
  String get translateSaveBilingual;

  /// No description provided for @translateLayoutNote.
  ///
  /// In en, this message translates to:
  /// **'Saved PDFs contain the text only; the original layout is not kept.'**
  String get translateLayoutNote;

  /// No description provided for @findWholeWord.
  ///
  /// In en, this message translates to:
  /// **'Match whole word'**
  String get findWholeWord;

  /// No description provided for @replaceCaseAsTyped.
  ///
  /// In en, this message translates to:
  /// **'As typed'**
  String get replaceCaseAsTyped;

  /// No description provided for @replaceCaseMatch.
  ///
  /// In en, this message translates to:
  /// **'Keep original case'**
  String get replaceCaseMatch;

  /// No description provided for @replaceCaseUpper.
  ///
  /// In en, this message translates to:
  /// **'UPPERCASE'**
  String get replaceCaseUpper;

  /// No description provided for @replaceCaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Title Case'**
  String get replaceCaseTitle;

  /// No description provided for @findOptions.
  ///
  /// In en, this message translates to:
  /// **'Search parameters'**
  String get findOptions;

  /// No description provided for @findPagePreview.
  ///
  /// In en, this message translates to:
  /// **'Page preview'**
  String get findPagePreview;

  /// No description provided for @findPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get findPrev;

  /// No description provided for @findNext.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get findNext;

  /// No description provided for @findMatchOf.
  ///
  /// In en, this message translates to:
  /// **'Match {n} of {total}'**
  String findMatchOf(int n, int total);

  /// No description provided for @findShowOriginal.
  ///
  /// In en, this message translates to:
  /// **'Highlighted original'**
  String get findShowOriginal;

  /// No description provided for @findShowReplaced.
  ///
  /// In en, this message translates to:
  /// **'Replaced preview'**
  String get findShowReplaced;

  /// No description provided for @replaceScope.
  ///
  /// In en, this message translates to:
  /// **'Scope of replacement'**
  String get replaceScope;

  /// No description provided for @replaceScopeAll.
  ///
  /// In en, this message translates to:
  /// **'Replace all matches'**
  String get replaceScopeAll;

  /// No description provided for @replaceScopeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Replace current match only'**
  String get replaceScopeCurrent;

  /// No description provided for @replaceScopePages.
  ///
  /// In en, this message translates to:
  /// **'Selected pages only'**
  String get replaceScopePages;

  /// No description provided for @replaceScopePagesSub.
  ///
  /// In en, this message translates to:
  /// **'Custom range, e.g. 1-5, 12'**
  String get replaceScopePagesSub;

  /// No description provided for @findByPage.
  ///
  /// In en, this message translates to:
  /// **'Occurrences by page'**
  String get findByPage;

  /// No description provided for @findPageMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String findPageMatches(int count);

  /// No description provided for @replaceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Replace 1 occurrence?} other{Replace {count} occurrences?}}'**
  String replaceConfirmTitle(int count);

  /// No description provided for @replaceConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{pages, plural, =1{On 1 page of a new copy. The original stays unchanged.} other{On {pages} pages of a new copy. The original stays unchanged.}}'**
  String replaceConfirmBody(int pages);

  /// No description provided for @replaceConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceConfirmAction;

  /// No description provided for @replaceActionAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to replace} =1{Replace 1 instance} other{Replace all ({count} instances)}}'**
  String replaceActionAll(int count);

  /// No description provided for @replaceActionCurrent.
  ///
  /// In en, this message translates to:
  /// **'Replace this match'**
  String get replaceActionCurrent;

  /// No description provided for @replaceActionPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No match on these pages} =1{Replace 1 instance} other{Replace {count} instances}}'**
  String replaceActionPages(int count);

  /// No description provided for @insertNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get insertNew;

  /// No description provided for @insertResult.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page inserted • {total} pages in total} other{{count} pages inserted • {total} pages in total}}'**
  String insertResult(int count, int total);

  /// No description provided for @insertResultScan.
  ///
  /// In en, this message translates to:
  /// **'The pages you scan are inserted here.'**
  String get insertResultScan;

  /// No description provided for @insertActionN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Insert pages} =1{Insert 1 page} other{Insert {count} pages}}'**
  String insertActionN(int count);

  /// No description provided for @insertImages.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get insertImages;

  /// No description provided for @insertChooseImages.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get insertChooseImages;

  /// No description provided for @insertImagesChosen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo selected} other{{count} photos selected}}'**
  String insertImagesChosen(int count);

  /// No description provided for @insertImagesSub.
  ///
  /// In en, this message translates to:
  /// **'Each photo becomes an A4 page (JPG, PNG, WEBP; transparency kept on white).'**
  String get insertImagesSub;

  /// No description provided for @insertPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get insertPlain;

  /// No description provided for @insertLined.
  ///
  /// In en, this message translates to:
  /// **'Lined'**
  String get insertLined;

  /// No description provided for @insertGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get insertGrid;

  /// No description provided for @insertBefore.
  ///
  /// In en, this message translates to:
  /// **'Before page…'**
  String get insertBefore;

  /// No description provided for @insertAfter.
  ///
  /// In en, this message translates to:
  /// **'After page…'**
  String get insertAfter;

  /// No description provided for @insertAtEnd.
  ///
  /// In en, this message translates to:
  /// **'At the end'**
  String get insertAtEnd;

  /// No description provided for @insertOrder.
  ///
  /// In en, this message translates to:
  /// **'Resulting order'**
  String get insertOrder;

  /// No description provided for @blankFoundShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No blank pages} =1{1 suspected blank page} other{{count} suspected blank pages}}'**
  String blankFoundShort(int count);

  /// No description provided for @blankMarkedRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get blankMarkedRemove;

  /// No description provided for @blankKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get blankKeep;

  /// No description provided for @blankInk.
  ///
  /// In en, this message translates to:
  /// **'Ink {percent}%'**
  String blankInk(String percent);

  /// No description provided for @blankSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Detection sensitivity'**
  String get blankSensitivity;

  /// No description provided for @blankStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get blankStrict;

  /// No description provided for @blankStrictSub.
  ///
  /// In en, this message translates to:
  /// **'Only pages with no ink and no text at all.'**
  String get blankStrictSub;

  /// No description provided for @blankSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart'**
  String get blankSmart;

  /// No description provided for @blankSmartSub.
  ///
  /// In en, this message translates to:
  /// **'Ignores scanner dust, staple holes and faint bleed-through.'**
  String get blankSmartSub;

  /// No description provided for @blankAggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive'**
  String get blankAggressive;

  /// No description provided for @blankAggressiveSub.
  ///
  /// In en, this message translates to:
  /// **'Also flags pages with only a header, footer line or page number.'**
  String get blankAggressiveSub;

  /// No description provided for @blankCandidates.
  ///
  /// In en, this message translates to:
  /// **'Detected pages'**
  String get blankCandidates;

  /// No description provided for @blankKeepAll.
  ///
  /// In en, this message translates to:
  /// **'Keep all'**
  String get blankKeepAll;

  /// No description provided for @blankRemoveAll.
  ///
  /// In en, this message translates to:
  /// **'Remove all'**
  String get blankRemoveAll;

  /// No description provided for @blankReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing is deleted until you apply. Tap a page to keep or remove it.'**
  String get blankReviewHint;

  /// No description provided for @blankImpact.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get blankImpact;

  /// No description provided for @blankImpactBody.
  ///
  /// In en, this message translates to:
  /// **'{removed} of {total} pages removed • {left} pages left'**
  String blankImpactBody(int removed, int total, int left);

  /// No description provided for @blankSaveRemoved.
  ///
  /// In en, this message translates to:
  /// **'Also save the removed pages'**
  String get blankSaveRemoved;

  /// No description provided for @blankSaveRemovedSub.
  ///
  /// In en, this message translates to:
  /// **'As a separate PDF, for your records.'**
  String get blankSaveRemovedSub;

  /// No description provided for @recolorPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get recolorPreview;

  /// No description provided for @recolorCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare with the original'**
  String get recolorCompare;

  /// No description provided for @recolorMode.
  ///
  /// In en, this message translates to:
  /// **'Conversion mode'**
  String get recolorMode;

  /// No description provided for @recolorGraySub.
  ///
  /// In en, this message translates to:
  /// **'Smooth shades of gray for photos, charts and illustrations.'**
  String get recolorGraySub;

  /// No description provided for @recolorBwSub.
  ///
  /// In en, this message translates to:
  /// **'Crisp black ink on white paper. Adaptive, so faint text and signatures survive.'**
  String get recolorBwSub;

  /// No description provided for @recolorAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto document'**
  String get recolorAuto;

  /// No description provided for @recolorAutoSub.
  ///
  /// In en, this message translates to:
  /// **'Whitens the paper and darkens the ink, keeping gray tones. Best for scans and photos of pages.'**
  String get recolorAutoSub;

  /// No description provided for @recolorFineTune.
  ///
  /// In en, this message translates to:
  /// **'Fine-tuning'**
  String get recolorFineTune;

  /// No description provided for @recolorReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get recolorReset;

  /// No description provided for @recolorContrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get recolorContrast;

  /// No description provided for @recolorBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get recolorBrightness;

  /// No description provided for @recolorThreshold.
  ///
  /// In en, this message translates to:
  /// **'Black & white threshold'**
  String get recolorThreshold;

  /// No description provided for @recolorLighter.
  ///
  /// In en, this message translates to:
  /// **'Lighter'**
  String get recolorLighter;

  /// No description provided for @recolorDarker.
  ///
  /// In en, this message translates to:
  /// **'Darker (keeps faint marks)'**
  String get recolorDarker;

  /// No description provided for @recolorBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get recolorBalanced;

  /// No description provided for @recolorNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Searchable and print-ready'**
  String get recolorNoteTitle;

  /// No description provided for @resizeOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original size'**
  String get resizeOriginal;

  /// No description provided for @resizeFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get resizeFrom;

  /// No description provided for @resizeTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get resizeTo;

  /// No description provided for @resizeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get resizeCustom;

  /// No description provided for @resizeWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get resizeWidth;

  /// No description provided for @resizeHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get resizeHeight;

  /// No description provided for @resizeCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Between 20 and 2000 mm'**
  String get resizeCustomRange;

  /// No description provided for @resizeAsPage.
  ///
  /// In en, this message translates to:
  /// **'As each page'**
  String get resizeAsPage;

  /// No description provided for @resizeScaling.
  ///
  /// In en, this message translates to:
  /// **'Content scaling'**
  String get resizeScaling;

  /// No description provided for @resizeFit.
  ///
  /// In en, this message translates to:
  /// **'Scale to fit'**
  String get resizeFit;

  /// No description provided for @resizeFitSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps proportions; white margins balance the rest.'**
  String get resizeFitSub;

  /// No description provided for @resizeFill.
  ///
  /// In en, this message translates to:
  /// **'Stretch to fill'**
  String get resizeFill;

  /// No description provided for @resizeFillSub.
  ///
  /// In en, this message translates to:
  /// **'Fills the sheet edge to edge; the content may look stretched.'**
  String get resizeFillSub;

  /// No description provided for @resizeCenter.
  ///
  /// In en, this message translates to:
  /// **'Keep 100% and center'**
  String get resizeCenter;

  /// No description provided for @resizeCenterSub.
  ///
  /// In en, this message translates to:
  /// **'No scaling: extra space is added, or the edges are cut off.'**
  String get resizeCenterSub;

  /// No description provided for @splitMethod.
  ///
  /// In en, this message translates to:
  /// **'Split method'**
  String get splitMethod;

  /// No description provided for @splitBookmarks.
  ///
  /// In en, this message translates to:
  /// **'At chapter bookmarks'**
  String get splitBookmarks;

  /// No description provided for @splitNoChapters.
  ///
  /// In en, this message translates to:
  /// **'No chapters to split at'**
  String get splitNoChapters;

  /// No description provided for @splitNoChaptersBody.
  ///
  /// In en, this message translates to:
  /// **'This PDF has fewer than two top-level bookmarks. Add them in Table of contents, or split by page ranges.'**
  String get splitNoChaptersBody;

  /// No description provided for @splitNamePrefix.
  ///
  /// In en, this message translates to:
  /// **'Output file name'**
  String get splitNamePrefix;

  /// No description provided for @splitPageMap.
  ///
  /// In en, this message translates to:
  /// **'Page map'**
  String get splitPageMap;

  /// No description provided for @splitPartShort.
  ///
  /// In en, this message translates to:
  /// **'Part {n}'**
  String splitPartShort(int n);

  /// No description provided for @cropApplyN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Choose pages to crop} =1{Crop 1 page} other{Crop {count} pages}}'**
  String cropApplyN(int count);

  /// No description provided for @cropConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Crop 1 page?} other{Crop {count} pages?}}'**
  String cropConfirmTitle(int count);

  /// No description provided for @cropNoContent.
  ///
  /// In en, this message translates to:
  /// **'No content found on this page.'**
  String get cropNoContent;

  /// No description provided for @cropAspect.
  ///
  /// In en, this message translates to:
  /// **'Aspect'**
  String get cropAspect;

  /// No description provided for @cropFreeform.
  ///
  /// In en, this message translates to:
  /// **'Freeform'**
  String get cropFreeform;

  /// No description provided for @cropSquare.
  ///
  /// In en, this message translates to:
  /// **'Square 1:1'**
  String get cropSquare;

  /// No description provided for @cropSnap.
  ///
  /// In en, this message translates to:
  /// **'Snap to content'**
  String get cropSnap;

  /// No description provided for @cropMargins.
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get cropMargins;

  /// No description provided for @cropLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get cropLinked;

  /// No description provided for @cropUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Per side'**
  String get cropUnlinked;

  /// No description provided for @cropTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get cropTop;

  /// No description provided for @cropBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get cropBottom;

  /// No description provided for @cropLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get cropLeft;

  /// No description provided for @cropRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get cropRight;

  /// No description provided for @cropScope.
  ///
  /// In en, this message translates to:
  /// **'Apply to'**
  String get cropScope;

  /// No description provided for @cropOdd.
  ///
  /// In en, this message translates to:
  /// **'Odd pages'**
  String get cropOdd;

  /// No description provided for @cropEven.
  ///
  /// In en, this message translates to:
  /// **'Even pages'**
  String get cropEven;

  /// No description provided for @metaExifCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No photo carries EXIF data} =1{1 photo still carries EXIF data} other{{count} photos still carry EXIF data}}'**
  String metaExifCount(int count);

  /// No description provided for @metaActionN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing selected} =1{Remove 1 item} other{Remove {count} items}}'**
  String metaActionN(int count);

  /// No description provided for @metaFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing found} =1{1 item found} other{{count} items found}}'**
  String metaFound(int count);

  /// No description provided for @metaPresets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get metaPresets;

  /// No description provided for @metaPresetAll.
  ///
  /// In en, this message translates to:
  /// **'Remove everything'**
  String get metaPresetAll;

  /// No description provided for @metaPresetKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep title & author'**
  String get metaPresetKeepTitle;

  /// No description provided for @metaCreatedNote.
  ///
  /// In en, this message translates to:
  /// **'A PDF\'s creation date can\'t be deleted; when selected it is reset to 1 January 1970.'**
  String get metaCreatedNote;

  /// No description provided for @metaExif.
  ///
  /// In en, this message translates to:
  /// **'Photo EXIF data'**
  String get metaExif;

  /// No description provided for @metaExifNone.
  ///
  /// In en, this message translates to:
  /// **'No embedded photo carries EXIF data.'**
  String get metaExifNone;

  /// No description provided for @metaExifStrip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remove EXIF from 1 photo} other{Remove EXIF from {count} photos}}'**
  String metaExifStrip(int count);

  /// No description provided for @metaExifStripSub.
  ///
  /// In en, this message translates to:
  /// **'Camera model, GPS position and capture time. The photos are re-embedded without it; the file may grow.'**
  String get metaExifStripSub;

  /// No description provided for @metaVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Checked after cleaning'**
  String get metaVerifyTitle;

  /// No description provided for @editPageItems.
  ///
  /// In en, this message translates to:
  /// **'On this page ({count})'**
  String editPageItems(int count);

  /// No description provided for @editPageItemsNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing added on this page yet.'**
  String get editPageItemsNone;

  /// No description provided for @editPageItemsTip.
  ///
  /// In en, this message translates to:
  /// **'Items on this page'**
  String get editPageItemsTip;

  /// No description provided for @annFlattenOnSave.
  ///
  /// In en, this message translates to:
  /// **'Flatten annotations on save'**
  String get annFlattenOnSave;

  /// No description provided for @annFlattenOnSaveSub.
  ///
  /// In en, this message translates to:
  /// **'Burns them into the page: they can\'t be edited or removed afterwards.'**
  String get annFlattenOnSaveSub;

  /// No description provided for @editUseRedact.
  ///
  /// In en, this message translates to:
  /// **'Use Redact'**
  String get editUseRedact;

  /// No description provided for @editCoverColor.
  ///
  /// In en, this message translates to:
  /// **'Cover color'**
  String get editCoverColor;

  /// No description provided for @editSwapImage.
  ///
  /// In en, this message translates to:
  /// **'Replace image'**
  String get editSwapImage;

  /// No description provided for @editImageAspectHint.
  ///
  /// In en, this message translates to:
  /// **'Corner handles keep the proportions.'**
  String get editImageAspectHint;

  /// No description provided for @coverWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get coverWhite;

  /// No description provided for @coverPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get coverPaper;

  /// No description provided for @coverGray.
  ///
  /// In en, this message translates to:
  /// **'Light gray'**
  String get coverGray;

  /// No description provided for @coverBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get coverBlack;

  /// No description provided for @linkCantOpen.
  ///
  /// In en, this message translates to:
  /// **'This link can\'t be opened on this phone.'**
  String get linkCantOpen;

  /// No description provided for @linkPageLinks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No links on this page} =1{1 link on this page} other{{count} links on this page}}'**
  String linkPageLinks(int count);

  /// No description provided for @linkVisibleFrame.
  ///
  /// In en, this message translates to:
  /// **'Visible frame'**
  String get linkVisibleFrame;

  /// No description provided for @linkNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get linkNew;

  /// No description provided for @linkEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get linkEdited;

  /// No description provided for @linkExisting.
  ///
  /// In en, this message translates to:
  /// **'Already in the PDF'**
  String get linkExisting;

  /// No description provided for @linkTest.
  ///
  /// In en, this message translates to:
  /// **'Test link'**
  String get linkTest;

  /// No description provided for @duplexOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'How did you turn the stack over?'**
  String get duplexOrderTitle;

  /// No description provided for @duplexOrderBody.
  ///
  /// In en, this message translates to:
  /// **'The backs are put after their fronts automatically. Pick how the stack was turned so they land on the right sheets.'**
  String get duplexOrderBody;

  /// No description provided for @duplexSameOrder.
  ///
  /// In en, this message translates to:
  /// **'Same order'**
  String get duplexSameOrder;

  /// No description provided for @duplexSameOrderSub.
  ///
  /// In en, this message translates to:
  /// **'Flipped like a book page: sheet 1 is on top, backs come 2, 4, 6…'**
  String get duplexSameOrderSub;

  /// No description provided for @duplexReverseOrder.
  ///
  /// In en, this message translates to:
  /// **'Reverse order'**
  String get duplexReverseOrder;

  /// No description provided for @duplexReverseOrderSub.
  ///
  /// In en, this message translates to:
  /// **'Turned end over end: the last sheet is on top, backs come …6, 4, 2.'**
  String get duplexReverseOrderSub;

  /// No description provided for @duplexReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Fronts and backs are interleaved. Pages in the wrong order?'**
  String get duplexReviewHint;

  /// No description provided for @duplexFixOrder.
  ///
  /// In en, this message translates to:
  /// **'Reverse backs'**
  String get duplexFixOrder;

  /// No description provided for @duplexFixed.
  ///
  /// In en, this message translates to:
  /// **'The backs were put in the other order.'**
  String get duplexFixed;

  /// No description provided for @scanSpeedCareful.
  ///
  /// In en, this message translates to:
  /// **'Careful'**
  String get scanSpeedCareful;

  /// No description provided for @scanSpeedBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get scanSpeedBalanced;

  /// No description provided for @scanSpeedFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get scanSpeedFast;

  /// No description provided for @scanIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card • 2 sides'**
  String get scanIdCard;

  /// No description provided for @scanIdPassport.
  ///
  /// In en, this message translates to:
  /// **'Passport page'**
  String get scanIdPassport;

  /// No description provided for @aiSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all PDFs'**
  String get aiSearchAll;

  /// No description provided for @aiSearchAllHint.
  ///
  /// In en, this message translates to:
  /// **'Word or phrase'**
  String get aiSearchAllHint;

  /// No description provided for @aiSearchAllAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get aiSearchAllAction;

  /// No description provided for @aiCompareDocs.
  ///
  /// In en, this message translates to:
  /// **'Compare documents'**
  String get aiCompareDocs;

  /// No description provided for @aiConflicts.
  ///
  /// In en, this message translates to:
  /// **'Find conflicts'**
  String get aiConflicts;

  /// No description provided for @aiCommonPoints.
  ///
  /// In en, this message translates to:
  /// **'Common points'**
  String get aiCommonPoints;

  /// No description provided for @aiPromptCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare these documents: list their main similarities and differences, citing the document and page for each point.'**
  String get aiPromptCompare;

  /// No description provided for @aiPromptConflicts.
  ///
  /// In en, this message translates to:
  /// **'Where do these documents contradict or differ from each other? Compare obligations, liability limits, amounts, dates and deadlines, and say which document says what.'**
  String get aiPromptConflicts;

  /// No description provided for @aiPromptCommon.
  ///
  /// In en, this message translates to:
  /// **'What do these documents have in common? List the shared points with document and page references.'**
  String get aiPromptCommon;

  /// No description provided for @aiCorpusTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents in this chat'**
  String get aiCorpusTitle;

  /// No description provided for @aiCorpusMeta.
  ///
  /// In en, this message translates to:
  /// **'{docs, plural, =1{1 PDF • {pages} pages} other{{docs} PDFs • {pages} pages}}'**
  String aiCorpusMeta(int docs, int pages);

  /// No description provided for @aiAddPdf.
  ///
  /// In en, this message translates to:
  /// **'Add a PDF'**
  String get aiAddPdf;

  /// No description provided for @hfMarginTight.
  ///
  /// In en, this message translates to:
  /// **'Tight'**
  String get hfMarginTight;

  /// No description provided for @hfMarginStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get hfMarginStandard;

  /// No description provided for @hfMarginSpacious.
  ///
  /// In en, this message translates to:
  /// **'Spacious'**
  String get hfMarginSpacious;

  /// No description provided for @hfDividerHeader.
  ///
  /// In en, this message translates to:
  /// **'Line under the header'**
  String get hfDividerHeader;

  /// No description provided for @hfDividerFooter.
  ///
  /// In en, this message translates to:
  /// **'Line above the footer'**
  String get hfDividerFooter;

  /// No description provided for @hfDividerSub.
  ///
  /// In en, this message translates to:
  /// **'A thin rule in the text color, on every page that gets a header or footer'**
  String get hfDividerSub;

  /// No description provided for @hfDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get hfDateFormat;

  /// No description provided for @pnTypeface.
  ///
  /// In en, this message translates to:
  /// **'Typeface'**
  String get pnTypeface;

  /// No description provided for @pnMargin.
  ///
  /// In en, this message translates to:
  /// **'Distance from edge'**
  String get pnMargin;

  /// No description provided for @p2iJpgSub.
  ///
  /// In en, this message translates to:
  /// **'Smaller files, best for photos and sharing'**
  String get p2iJpgSub;

  /// No description provided for @p2iPngSub.
  ///
  /// In en, this message translates to:
  /// **'Lossless, sharp text and line art'**
  String get p2iPngSub;

  /// No description provided for @p2iScreenSub.
  ///
  /// In en, this message translates to:
  /// **'Phones and screens, smallest files'**
  String get p2iScreenSub;

  /// No description provided for @p2iStandardSub.
  ///
  /// In en, this message translates to:
  /// **'Clear on any screen, balanced size'**
  String get p2iStandardSub;

  /// No description provided for @p2iPrintSub.
  ///
  /// In en, this message translates to:
  /// **'Print quality, large files'**
  String get p2iPrintSub;

  /// No description provided for @p2iGray.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get p2iGray;

  /// No description provided for @p2iGraySub.
  ///
  /// In en, this message translates to:
  /// **'Black and white images, smaller files'**
  String get p2iGraySub;

  /// No description provided for @p2iTapHint.
  ///
  /// In en, this message translates to:
  /// **'Or tap the pages below'**
  String get p2iTapHint;

  /// No description provided for @p2iDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get p2iDestination;

  /// No description provided for @p2iDestinationSub.
  ///
  /// In en, this message translates to:
  /// **'Also in the PDF NOVA library. Tap to change the folder'**
  String get p2iDestinationSub;

  /// No description provided for @convertPageScope.
  ///
  /// In en, this message translates to:
  /// **'Pages to convert'**
  String get convertPageScope;

  /// No description provided for @convertEngine.
  ///
  /// In en, this message translates to:
  /// **'Conversion engine'**
  String get convertEngine;

  /// No description provided for @convertEngineLocalSub.
  ///
  /// In en, this message translates to:
  /// **'On this phone, nothing is uploaded. Scanned pages go through on-device OCR'**
  String get convertEngineLocalSub;

  /// No description provided for @convertEngineLocalNone.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device for this format'**
  String get convertEngineLocalNone;

  /// No description provided for @convertEngineCloudSub.
  ///
  /// In en, this message translates to:
  /// **'Better layout fidelity. The file is uploaded after your consent'**
  String get convertEngineCloudSub;

  /// No description provided for @convertEngineCloudNone.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Cloud is not configured in this build'**
  String get convertEngineCloudNone;

  /// No description provided for @ocrSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get ocrSource;

  /// No description provided for @ocrPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get ocrPhotos;

  /// No description provided for @ocrPhotosSub.
  ///
  /// In en, this message translates to:
  /// **'Pick JPG or PNG images to read instead'**
  String get ocrPhotosSub;

  /// No description provided for @ocrPhotosPicked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo selected. Tap to change} other{{count} photos selected. Tap to change}}'**
  String ocrPhotosPicked(int count);

  /// No description provided for @ocrPhotoN.
  ///
  /// In en, this message translates to:
  /// **'Photo {n}'**
  String ocrPhotoN(int n);

  /// No description provided for @ocrTextStats.
  ///
  /// In en, this message translates to:
  /// **'{words} words from {parts, plural, =1{1 page} other{{parts} pages}}'**
  String ocrTextStats(int words, int parts);

  /// No description provided for @ocrSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the recognized text'**
  String get ocrSearchHint;

  /// No description provided for @ocrMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No matches} =1{1 match} other{{count} matches}}'**
  String ocrMatches(int count);

  /// No description provided for @aiTasksWithDeadline.
  ///
  /// In en, this message translates to:
  /// **'With deadline'**
  String get aiTasksWithDeadline;

  /// No description provided for @aiTasksWithAmount.
  ///
  /// In en, this message translates to:
  /// **'With amount'**
  String get aiTasksWithAmount;

  /// No description provided for @aiTasksUnassigned.
  ///
  /// In en, this message translates to:
  /// **'No owner'**
  String get aiTasksUnassigned;

  /// No description provided for @aiTasksExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get aiTasksExportCsv;

  /// No description provided for @aiTasksExportCalendar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Calendar (.ics): no dates} =1{Add 1 date to calendar (.ics)} other{Add {count} dates to calendar (.ics)}}'**
  String aiTasksExportCalendar(int count);

  /// No description provided for @aiTasksFileName.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get aiTasksFileName;

  /// No description provided for @aiTaskTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get aiTaskTask;

  /// No description provided for @aiSourcePages.
  ///
  /// In en, this message translates to:
  /// **'Source pages'**
  String get aiSourcePages;

  /// No description provided for @aiSaveAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get aiSaveAsPdf;

  /// No description provided for @aiSummaryFileName.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get aiSummaryFileName;

  /// No description provided for @studyAllDocs.
  ///
  /// In en, this message translates to:
  /// **'{count} documents'**
  String studyAllDocs(int count);

  /// No description provided for @studyAddPdf.
  ///
  /// In en, this message translates to:
  /// **'Add PDF'**
  String get studyAddPdf;

  /// No description provided for @studyAskAcross.
  ///
  /// In en, this message translates to:
  /// **'Ask across these'**
  String get studyAskAcross;

  /// No description provided for @studyAskDoc.
  ///
  /// In en, this message translates to:
  /// **'Ask this PDF'**
  String get studyAskDoc;

  /// No description provided for @aiStudyThese.
  ///
  /// In en, this message translates to:
  /// **'Study & quiz'**
  String get aiStudyThese;

  /// No description provided for @readingPrefs.
  ///
  /// In en, this message translates to:
  /// **'Reading Preferences'**
  String get readingPrefs;

  /// No description provided for @readingPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper Palette'**
  String get readingPaper;

  /// No description provided for @readingDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get readingDay;

  /// No description provided for @readingSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get readingSepia;

  /// No description provided for @readingDusk.
  ///
  /// In en, this message translates to:
  /// **'Dusk'**
  String get readingDusk;

  /// No description provided for @readingOled.
  ///
  /// In en, this message translates to:
  /// **'OLED'**
  String get readingOled;

  /// No description provided for @readingReflow.
  ///
  /// In en, this message translates to:
  /// **'Clean reflow text'**
  String get readingReflow;

  /// No description provided for @readingReflowSub.
  ///
  /// In en, this message translates to:
  /// **'Shows the page\'s text sized for your screen. The PDF itself is not changed'**
  String get readingReflowSub;

  /// No description provided for @readingTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readingTextSize;

  /// No description provided for @readingLineSpacing.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get readingLineSpacing;

  /// No description provided for @readingNoText.
  ///
  /// In en, this message translates to:
  /// **'No text on this page (it may be a scan). Turn off reflow to see the original page.'**
  String get readingNoText;

  /// No description provided for @translateScopePages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get translateScopePages;

  /// No description provided for @translateOutputText.
  ///
  /// In en, this message translates to:
  /// **'This is translated text, not a translated copy of the PDF.'**
  String get translateOutputText;

  /// No description provided for @editFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get editFont;

  /// No description provided for @editStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get editStyle;

  /// No description provided for @editChangeText.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get editChangeText;

  /// No description provided for @toolCreatePdf.
  ///
  /// In en, this message translates to:
  /// **'Create PDF'**
  String get toolCreatePdf;

  /// No description provided for @toolCreatePdfSub.
  ///
  /// In en, this message translates to:
  /// **'Professional PDFs from ready-made templates'**
  String get toolCreatePdfSub;

  /// No description provided for @settingsBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get settingsBackground;

  /// No description provided for @settingsBackgroundSub.
  ///
  /// In en, this message translates to:
  /// **'App screens only, not documents'**
  String get settingsBackgroundSub;

  /// No description provided for @bgStandard.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get bgStandard;

  /// No description provided for @bgLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get bgLavender;

  /// No description provided for @bgMist.
  ///
  /// In en, this message translates to:
  /// **'Mist blue'**
  String get bgMist;

  /// No description provided for @bgPearl.
  ///
  /// In en, this message translates to:
  /// **'Pearl'**
  String get bgPearl;

  /// No description provided for @bgLinen.
  ///
  /// In en, this message translates to:
  /// **'Linen'**
  String get bgLinen;

  /// No description provided for @bgBlush.
  ///
  /// In en, this message translates to:
  /// **'Blush'**
  String get bgBlush;

  /// No description provided for @bgGradient.
  ///
  /// In en, this message translates to:
  /// **'Twilight'**
  String get bgGradient;

  /// No description provided for @tplTitle.
  ///
  /// In en, this message translates to:
  /// **'Document templates'**
  String get tplTitle;

  /// No description provided for @tplAllTemplates.
  ///
  /// In en, this message translates to:
  /// **'All templates'**
  String get tplAllTemplates;

  /// No description provided for @tplSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Print-ready designs you fill in and export as PDF.'**
  String get tplSubtitle;

  /// No description provided for @tplSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search CVs, invoices, letters…'**
  String get tplSearchHint;

  /// No description provided for @tplFreeFilter.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get tplFreeFilter;

  /// No description provided for @tplFree.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get tplFree;

  /// No description provided for @tplNoResults.
  ///
  /// In en, this message translates to:
  /// **'No templates found'**
  String get tplNoResults;

  /// No description provided for @tplNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another word or browse all categories.'**
  String get tplNoResultsBody;

  /// No description provided for @tplResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get tplResetFilters;

  /// No description provided for @tplBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank document'**
  String get tplBlank;

  /// No description provided for @tplBlankSub.
  ///
  /// In en, this message translates to:
  /// **'Start from empty text instead of a template'**
  String get tplBlankSub;

  /// No description provided for @tplProTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro template'**
  String get tplProTitle;

  /// No description provided for @tplProBody.
  ///
  /// In en, this message translates to:
  /// **'This design is part of PDF NOVA Pro. Free templates stay available in every category.'**
  String get tplProBody;

  /// No description provided for @tplUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get tplUpgrade;

  /// No description provided for @tplFormatA4.
  ///
  /// In en, this message translates to:
  /// **'A4 · vector PDF'**
  String get tplFormatA4;

  /// No description provided for @tplEditableFields.
  ///
  /// In en, this message translates to:
  /// **'{count} editable fields'**
  String tplEditableFields(int count);

  /// No description provided for @tplSampleNote.
  ///
  /// In en, this message translates to:
  /// **'The preview shows sample content. You replace it field by field in the next step.'**
  String get tplSampleNote;

  /// No description provided for @tplUse.
  ///
  /// In en, this message translates to:
  /// **'Use template'**
  String get tplUse;

  /// No description provided for @tplProIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included with PDF NOVA Pro'**
  String get tplProIncluded;

  /// No description provided for @tplExport.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get tplExport;

  /// No description provided for @tplHidePreview.
  ///
  /// In en, this message translates to:
  /// **'Hide preview'**
  String get tplHidePreview;

  /// No description provided for @tplShowPreview.
  ///
  /// In en, this message translates to:
  /// **'Show preview'**
  String get tplShowPreview;

  /// No description provided for @tplHintList.
  ///
  /// In en, this message translates to:
  /// **'One item per line'**
  String get tplHintList;

  /// No description provided for @tplHintRows.
  ///
  /// In en, this message translates to:
  /// **'One line each: Description | Qty | Price'**
  String get tplHintRows;

  /// No description provided for @tplHintFigures.
  ///
  /// In en, this message translates to:
  /// **'One line each: Label | Value'**
  String get tplHintFigures;

  /// No description provided for @tplHintEntries.
  ///
  /// In en, this message translates to:
  /// **'Blank line between entries; the first line of each is its heading'**
  String get tplHintEntries;

  /// No description provided for @tplCatCv.
  ///
  /// In en, this message translates to:
  /// **'CV / Resume'**
  String get tplCatCv;

  /// No description provided for @tplCatBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get tplCatBusiness;

  /// No description provided for @tplCatInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get tplCatInvoice;

  /// No description provided for @tplCatLetter.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get tplCatLetter;

  /// No description provided for @tplCatPlanner.
  ///
  /// In en, this message translates to:
  /// **'Planner'**
  String get tplCatPlanner;

  /// No description provided for @tplCatReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get tplCatReport;

  /// No description provided for @tplCatForms.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get tplCatForms;

  /// No description provided for @tplCatEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get tplCatEducation;

  /// No description provided for @tplCatPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get tplCatPersonal;

  /// No description provided for @tplCatChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get tplCatChecklist;

  /// No description provided for @tplInvoiceWord.
  ///
  /// In en, this message translates to:
  /// **'INVOICE'**
  String get tplInvoiceWord;

  /// No description provided for @tplDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get tplDescription;

  /// No description provided for @tplQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get tplQty;

  /// No description provided for @tplPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get tplPrice;

  /// No description provided for @tplAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get tplAmount;

  /// No description provided for @tplSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get tplSubtotal;

  /// No description provided for @tplTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tplTax;

  /// No description provided for @tplTotal.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get tplTotal;

  /// No description provided for @tplPreparedFor.
  ///
  /// In en, this message translates to:
  /// **'Prepared for'**
  String get tplPreparedFor;

  /// No description provided for @filesCloudDrives.
  ///
  /// In en, this message translates to:
  /// **'Cloud drives'**
  String get filesCloudDrives;

  /// No description provided for @cloudManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get cloudManage;

  /// No description provided for @cloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud storage'**
  String get cloudTitle;

  /// No description provided for @cloudSubGoogle.
  ///
  /// In en, this message translates to:
  /// **'Personal & Workspace files'**
  String get cloudSubGoogle;

  /// No description provided for @cloudSubDropbox.
  ///
  /// In en, this message translates to:
  /// **'Folders & shared links'**
  String get cloudSubDropbox;

  /// No description provided for @cloudSubOneDrive.
  ///
  /// In en, this message translates to:
  /// **'Personal & Microsoft 365'**
  String get cloudSubOneDrive;

  /// No description provided for @cloudSubSharePoint.
  ///
  /// In en, this message translates to:
  /// **'Team libraries'**
  String get cloudSubSharePoint;

  /// No description provided for @cloudProTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud drives are Pro'**
  String get cloudProTitle;

  /// No description provided for @cloudProBody.
  ///
  /// In en, this message translates to:
  /// **'Open and save PDFs in Google Drive, Dropbox, OneDrive and SharePoint with PDF NOVA Pro. Your local library stays free.'**
  String get cloudProBody;

  /// No description provided for @cloudNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Configuration required'**
  String get cloudNotConfigured;

  /// No description provided for @cloudNotConfiguredBody.
  ///
  /// In en, this message translates to:
  /// **'This build of PDF NOVA has no {drive} sign-in set up, so it can’t connect. Nothing was sent anywhere; your files stay on this device.'**
  String cloudNotConfiguredBody(String drive);

  /// No description provided for @cloudConnected.
  ///
  /// In en, this message translates to:
  /// **'{drive} connected: {account}'**
  String cloudConnected(String drive, String account);

  /// No description provided for @cloudConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get cloudConnect;

  /// No description provided for @cloudHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Open and save anywhere'**
  String get cloudHeroTitle;

  /// No description provided for @cloudHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Browse your drives, open PDFs and save results back, without downloading by hand.'**
  String get cloudHeroBody;

  /// No description provided for @cloudProviders.
  ///
  /// In en, this message translates to:
  /// **'Cloud providers'**
  String get cloudProviders;

  /// No description provided for @cloudLocalFirst.
  ///
  /// In en, this message translates to:
  /// **'Local first'**
  String get cloudLocalFirst;

  /// No description provided for @cloudLocalFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Your library stays on this device. A drive is only used for the files you pick.'**
  String get cloudLocalFirstBody;

  /// No description provided for @tplFieldName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get tplFieldName;

  /// No description provided for @tplFieldJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get tplFieldJobTitle;

  /// No description provided for @tplFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get tplFieldEmail;

  /// No description provided for @tplFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get tplFieldPhone;

  /// No description provided for @tplFieldLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get tplFieldLocation;

  /// No description provided for @tplFieldSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get tplFieldSummary;

  /// No description provided for @tplFieldExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get tplFieldExperience;

  /// No description provided for @tplFieldEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get tplFieldEducation;

  /// No description provided for @tplFieldSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get tplFieldSkills;

  /// No description provided for @tplFieldLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get tplFieldLanguages;

  /// No description provided for @tplFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get tplFieldTitle;

  /// No description provided for @tplFieldCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get tplFieldCompany;

  /// No description provided for @tplFieldClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get tplFieldClient;

  /// No description provided for @tplFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get tplFieldDate;

  /// No description provided for @tplFieldOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tplFieldOverview;

  /// No description provided for @tplFieldScope.
  ///
  /// In en, this message translates to:
  /// **'Scope of work'**
  String get tplFieldScope;

  /// No description provided for @tplFieldPricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get tplFieldPricing;

  /// No description provided for @tplFieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency symbol'**
  String get tplFieldCurrency;

  /// No description provided for @tplFieldTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get tplFieldTerms;

  /// No description provided for @tplFieldContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get tplFieldContact;

  /// No description provided for @tplFieldFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get tplFieldFrom;

  /// No description provided for @tplFieldBillTo.
  ///
  /// In en, this message translates to:
  /// **'Bill to'**
  String get tplFieldBillTo;

  /// No description provided for @tplFieldInvoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get tplFieldInvoiceNo;

  /// No description provided for @tplFieldDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get tplFieldDueDate;

  /// No description provided for @tplFieldItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get tplFieldItems;

  /// No description provided for @tplFieldTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax rate (%)'**
  String get tplFieldTaxRate;

  /// No description provided for @tplFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get tplFieldNotes;

  /// No description provided for @tplFieldTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get tplFieldTo;

  /// No description provided for @tplFieldSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get tplFieldSubject;

  /// No description provided for @tplFieldBody.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get tplFieldBody;

  /// No description provided for @tplFieldClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing'**
  String get tplFieldClosing;

  /// No description provided for @tplFieldSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get tplFieldSignature;

  /// No description provided for @tplFieldPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get tplFieldPeriod;

  /// No description provided for @tplFieldGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get tplFieldGoals;

  /// No description provided for @tplFieldTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tplFieldTasks;

  /// No description provided for @tplFieldSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get tplFieldSubtitle;

  /// No description provided for @tplFieldAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get tplFieldAuthor;

  /// No description provided for @tplFieldFigures.
  ///
  /// In en, this message translates to:
  /// **'Key figures'**
  String get tplFieldFigures;

  /// No description provided for @tplFieldConclusion.
  ///
  /// In en, this message translates to:
  /// **'Conclusion'**
  String get tplFieldConclusion;

  /// No description provided for @tplFieldOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get tplFieldOrganization;

  /// No description provided for @tplFieldIntro.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get tplFieldIntro;

  /// No description provided for @tplFieldFormFields.
  ///
  /// In en, this message translates to:
  /// **'Form fields'**
  String get tplFieldFormFields;

  /// No description provided for @tplFieldConsent.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get tplFieldConsent;

  /// No description provided for @tplFieldCourse.
  ///
  /// In en, this message translates to:
  /// **'Subject (course)'**
  String get tplFieldCourse;

  /// No description provided for @tplFieldGrade.
  ///
  /// In en, this message translates to:
  /// **'Class / grade'**
  String get tplFieldGrade;

  /// No description provided for @tplFieldTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get tplFieldTeacher;

  /// No description provided for @tplFieldObjectives.
  ///
  /// In en, this message translates to:
  /// **'Objectives'**
  String get tplFieldObjectives;

  /// No description provided for @tplFieldQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get tplFieldQuestions;

  /// No description provided for @tplFieldHighlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get tplFieldHighlights;

  /// No description provided for @tplFieldOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get tplFieldOwner;

  /// No description provided for @tplFieldChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist items'**
  String get tplFieldChecklist;

  /// No description provided for @tplFieldProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tplFieldProfile;

  /// No description provided for @settingsSecCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud Drives & Sync'**
  String get settingsSecCloud;

  /// No description provided for @settingsCloudDrives.
  ///
  /// In en, this message translates to:
  /// **'Connected Cloud Drives'**
  String get settingsCloudDrives;

  /// No description provided for @settingsDrivesConnected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None connected} =1{1 connected} other{{count} connected}}'**
  String settingsDrivesConnected(int count);

  /// No description provided for @settingsLibraryUsage.
  ///
  /// In en, this message translates to:
  /// **'Library {size} · {free} free on this device'**
  String settingsLibraryUsage(String size, String free);

  /// No description provided for @settingsSecSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get settingsSecSecurity;

  /// No description provided for @settingsLocalFirstBadge.
  ///
  /// In en, this message translates to:
  /// **'Local-First'**
  String get settingsLocalFirstBadge;

  /// No description provided for @settingsOnDeviceOcr.
  ///
  /// In en, this message translates to:
  /// **'On-device OCR'**
  String get settingsOnDeviceOcr;

  /// No description provided for @settingsPageFormat.
  ///
  /// In en, this message translates to:
  /// **'Default Page Format'**
  String get settingsPageFormat;

  /// No description provided for @settingsPageFormatSub.
  ///
  /// In en, this message translates to:
  /// **'Page size of PDFs you create'**
  String get settingsPageFormatSub;

  /// No description provided for @settingsPageA4.
  ///
  /// In en, this message translates to:
  /// **'ISO A4 (210×297 mm)'**
  String get settingsPageA4;

  /// No description provided for @settingsPageLetter.
  ///
  /// In en, this message translates to:
  /// **'US Letter (8.5×11 in)'**
  String get settingsPageLetter;

  /// No description provided for @settingsCompressionSub.
  ///
  /// In en, this message translates to:
  /// **'Starting level of the Compress tool'**
  String get settingsCompressionSub;

  /// No description provided for @settingsSecSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSecSupport;

  /// No description provided for @settingsHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Guides and frequently asked questions'**
  String get settingsHelpSub;

  /// No description provided for @settingsQaBuild.
  ///
  /// In en, this message translates to:
  /// **'QA build · Pro unlocked'**
  String get settingsQaBuild;

  /// No description provided for @settingsStatLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get settingsStatLocal;

  /// No description provided for @settingsStatCloudMode.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get settingsStatCloudMode;

  /// No description provided for @settingsStatProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get settingsStatProcessing;

  /// No description provided for @toolsAllTools.
  ///
  /// In en, this message translates to:
  /// **'All Tools'**
  String get toolsAllTools;

  /// No description provided for @toolsNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'No tool matches your search. Try “compress”, “merge” or “scan”.'**
  String get toolsNoResultsBody;

  /// No description provided for @toolsViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all tools'**
  String get toolsViewAll;

  /// No description provided for @toolsSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'Can’t find a tool?'**
  String get toolsSuggestTitle;

  /// No description provided for @toolsSuggestBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us which tool or workflow you need.'**
  String get toolsSuggestBody;

  /// No description provided for @toolsSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest'**
  String get toolsSuggest;

  /// No description provided for @findRegexInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid regular expression'**
  String get findRegexInvalid;

  /// No description provided for @findSearchParams.
  ///
  /// In en, this message translates to:
  /// **'Search parameters'**
  String get findSearchParams;

  /// No description provided for @findRegex.
  ///
  /// In en, this message translates to:
  /// **'Regex pattern'**
  String get findRegex;

  /// No description provided for @findIncludeComments.
  ///
  /// In en, this message translates to:
  /// **'Include comments'**
  String get findIncludeComments;

  /// No description provided for @findCurrentOriginal.
  ///
  /// In en, this message translates to:
  /// **'Current: Original'**
  String get findCurrentOriginal;

  /// No description provided for @findCurrentReplaced.
  ///
  /// In en, this message translates to:
  /// **'Current: Replaced'**
  String get findCurrentReplaced;

  /// No description provided for @replaceBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch process'**
  String get replaceBatch;

  /// No description provided for @replaceRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get replaceRecommended;

  /// No description provided for @findBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Save as a new copy'**
  String get findBackupTitle;

  /// No description provided for @findCommentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match in comments} other{{count} matches in comments}}'**
  String findCommentsCount(int count);

  /// No description provided for @findReviewEach.
  ///
  /// In en, this message translates to:
  /// **'Review each'**
  String get findReviewEach;

  /// No description provided for @findIndexed.
  ///
  /// In en, this message translates to:
  /// **'Indexed'**
  String get findIndexed;

  /// No description provided for @woStudio.
  ///
  /// In en, this message translates to:
  /// **'Whiteout studio'**
  String get woStudio;

  /// No description provided for @woApply.
  ///
  /// In en, this message translates to:
  /// **'Apply whiteout & save'**
  String get woApply;

  /// No description provided for @woLayerOnly.
  ///
  /// In en, this message translates to:
  /// **'Visual whiteout layer only'**
  String get woLayerOnly;

  /// No description provided for @woLayerBody.
  ///
  /// In en, this message translates to:
  /// **'Masks cover content on screen and in print, but the text and data underneath are not removed.'**
  String get woLayerBody;

  /// No description provided for @woSwitchRedact.
  ///
  /// In en, this message translates to:
  /// **'Switch to secure redaction'**
  String get woSwitchRedact;

  /// No description provided for @woVector.
  ///
  /// In en, this message translates to:
  /// **'Vector'**
  String get woVector;

  /// No description provided for @woScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get woScan;

  /// No description provided for @woShowMasks.
  ///
  /// In en, this message translates to:
  /// **'Show masks'**
  String get woShowMasks;

  /// No description provided for @woHideMasks.
  ///
  /// In en, this message translates to:
  /// **'Hide masks to compare'**
  String get woHideMasks;

  /// No description provided for @woMaskingStyle.
  ///
  /// In en, this message translates to:
  /// **'Masking style'**
  String get woMaskingStyle;

  /// No description provided for @woDragToDraw.
  ///
  /// In en, this message translates to:
  /// **'Drag on the page to draw'**
  String get woDragToDraw;

  /// No description provided for @woBox.
  ///
  /// In en, this message translates to:
  /// **'Box mask'**
  String get woBox;

  /// No description provided for @woStrip.
  ///
  /// In en, this message translates to:
  /// **'Text strip'**
  String get woStrip;

  /// No description provided for @woFreeform.
  ///
  /// In en, this message translates to:
  /// **'Freeform erase'**
  String get woFreeform;

  /// No description provided for @woSurface.
  ///
  /// In en, this message translates to:
  /// **'Mask surface match'**
  String get woSurface;

  /// No description provided for @woSampled.
  ///
  /// In en, this message translates to:
  /// **'Sampled'**
  String get woSampled;

  /// No description provided for @woEyedropper.
  ///
  /// In en, this message translates to:
  /// **'Sample the page colour'**
  String get woEyedropper;

  /// No description provided for @woGrain.
  ///
  /// In en, this message translates to:
  /// **'Match paper grain / scan texture'**
  String get woGrain;

  /// No description provided for @woGrainSub.
  ///
  /// In en, this message translates to:
  /// **'Adds fine noise so the mask blends into scans'**
  String get woGrainSub;

  /// No description provided for @woFeather.
  ///
  /// In en, this message translates to:
  /// **'Edge softness / feather'**
  String get woFeather;

  /// No description provided for @woActive.
  ///
  /// In en, this message translates to:
  /// **'Active masks on page ({count})'**
  String woActive(int count);

  /// No description provided for @woNewMask.
  ///
  /// In en, this message translates to:
  /// **'New mask'**
  String get woNewMask;

  /// No description provided for @woSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get woSelected;

  /// No description provided for @woShowMask.
  ///
  /// In en, this message translates to:
  /// **'Show mask'**
  String get woShowMask;

  /// No description provided for @woHideMask.
  ///
  /// In en, this message translates to:
  /// **'Hide mask (not applied)'**
  String get woHideMask;

  /// No description provided for @woNoMasks.
  ///
  /// In en, this message translates to:
  /// **'No masks on this page yet. Drag on the page or add a new mask.'**
  String get woNoMasks;

  /// No description provided for @woZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get woZoomIn;

  /// No description provided for @woZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get woZoomOut;

  /// No description provided for @woZoomFit.
  ///
  /// In en, this message translates to:
  /// **'Fit page'**
  String get woZoomFit;

  /// No description provided for @annAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note to this highlight'**
  String get annAddNote;

  /// No description provided for @annCallout.
  ///
  /// In en, this message translates to:
  /// **'Callout'**
  String get annCallout;

  /// No description provided for @annColAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get annColAmber;

  /// No description provided for @annColCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral pink'**
  String get annColCoral;

  /// No description provided for @annColGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get annColGreen;

  /// No description provided for @annColIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get annColIndigo;

  /// No description provided for @annColInk.
  ///
  /// In en, this message translates to:
  /// **'Ink black'**
  String get annColInk;

  /// No description provided for @annColLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get annColLavender;

  /// No description provided for @annColMint.
  ///
  /// In en, this message translates to:
  /// **'Mint green'**
  String get annColMint;

  /// No description provided for @annColRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get annColRed;

  /// No description provided for @annColSky.
  ///
  /// In en, this message translates to:
  /// **'Sky blue'**
  String get annColSky;

  /// No description provided for @annColYellow.
  ///
  /// In en, this message translates to:
  /// **'Fluorescent yellow'**
  String get annColYellow;

  /// No description provided for @annCustomColor.
  ///
  /// In en, this message translates to:
  /// **'Custom colour'**
  String get annCustomColor;

  /// No description provided for @annErase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get annErase;

  /// No description provided for @annEraseHint.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag over an annotation to remove it. Undo brings it back.'**
  String get annEraseHint;

  /// No description provided for @annFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get annFilterAll;

  /// No description provided for @annFilterMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get annFilterMarks;

  /// No description provided for @annFilterNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get annFilterNotes;

  /// No description provided for @annFlattenSave.
  ///
  /// In en, this message translates to:
  /// **'Flatten & save annotations'**
  String get annFlattenSave;

  /// No description provided for @annMultiply.
  ///
  /// In en, this message translates to:
  /// **'Multiply text mode'**
  String get annMultiply;

  /// No description provided for @annMultiplySub.
  ///
  /// In en, this message translates to:
  /// **'Marker strokes let the text underneath show through cleanly'**
  String get annMultiplySub;

  /// No description provided for @annPalm.
  ///
  /// In en, this message translates to:
  /// **'Palm rejection'**
  String get annPalm;

  /// No description provided for @annPalmSub.
  ///
  /// In en, this message translates to:
  /// **'Once a stylus touches the page, only the stylus draws; fingers scroll and zoom'**
  String get annPalmSub;

  /// No description provided for @annSave.
  ///
  /// In en, this message translates to:
  /// **'Save annotations'**
  String get annSave;

  /// No description provided for @annShapes.
  ///
  /// In en, this message translates to:
  /// **'Shapes'**
  String get annShapes;

  /// No description provided for @annStraighten.
  ///
  /// In en, this message translates to:
  /// **'Auto-straighten shapes'**
  String get annStraighten;

  /// No description provided for @annStraightenSub.
  ///
  /// In en, this message translates to:
  /// **'Snaps hand-drawn boxes, circles and lines to geometry'**
  String get annStraightenSub;

  /// No description provided for @annStrokeWidth.
  ///
  /// In en, this message translates to:
  /// **'Stroke width'**
  String get annStrokeWidth;

  /// No description provided for @annWidthBold.
  ///
  /// In en, this message translates to:
  /// **'Bold line'**
  String get annWidthBold;

  /// No description provided for @annWidthFine.
  ///
  /// In en, this message translates to:
  /// **'Fine line'**
  String get annWidthFine;

  /// No description provided for @annWidthHair.
  ///
  /// In en, this message translates to:
  /// **'Hairline'**
  String get annWidthHair;

  /// No description provided for @annWidthStd.
  ///
  /// In en, this message translates to:
  /// **'Standard line'**
  String get annWidthStd;

  /// No description provided for @annColorOf.
  ///
  /// In en, this message translates to:
  /// **'{tool} colour'**
  String annColorOf(String tool);

  /// No description provided for @annOnPage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 annotation on page {page}} other{{count} annotations on page {page}}}'**
  String annOnPage(int count, int page);

  /// No description provided for @imgCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get imgCrop;

  /// No description provided for @imgZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom: {percent}%'**
  String imgZoom(int percent);

  /// No description provided for @imgResetView.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get imgResetView;

  /// No description provided for @imgStudio.
  ///
  /// In en, this message translates to:
  /// **'Add image studio'**
  String get imgStudio;

  /// No description provided for @imgEmbed.
  ///
  /// In en, this message translates to:
  /// **'Flatten & embed image'**
  String get imgEmbed;

  /// No description provided for @imgDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get imgDiscard;

  /// No description provided for @imgDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard the pictures?'**
  String get imgDiscardTitle;

  /// No description provided for @imgDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The pictures you placed will be removed. The PDF is not changed.'**
  String get imgDiscardBody;

  /// No description provided for @imgActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No image on this page} =1{1 image active} other{{count} images active}}'**
  String imgActive(int count);

  /// No description provided for @imgSnapOn.
  ///
  /// In en, this message translates to:
  /// **'Snapping on'**
  String get imgSnapOn;

  /// No description provided for @imgSnapOff.
  ///
  /// In en, this message translates to:
  /// **'Snapping off'**
  String get imgSnapOff;

  /// No description provided for @imgTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap a picture on the page to edit it.'**
  String get imgTapToEdit;

  /// No description provided for @imgSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get imgSwap;

  /// No description provided for @imgCorners.
  ///
  /// In en, this message translates to:
  /// **'Corner rounding'**
  String get imgCorners;

  /// No description provided for @imgCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get imgCircle;

  /// No description provided for @imgSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get imgSquare;

  /// No description provided for @imgRounded.
  ///
  /// In en, this message translates to:
  /// **'{points} pt rounded'**
  String imgRounded(int points);

  /// No description provided for @imgBorder.
  ///
  /// In en, this message translates to:
  /// **'Border & stroke'**
  String get imgBorder;

  /// No description provided for @imgBorderNone.
  ///
  /// In en, this message translates to:
  /// **'No border'**
  String get imgBorderNone;

  /// No description provided for @imgBlend.
  ///
  /// In en, this message translates to:
  /// **'Blend mode'**
  String get imgBlend;

  /// No description provided for @imgBlendNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get imgBlendNormal;

  /// No description provided for @imgBlendMultiply.
  ///
  /// In en, this message translates to:
  /// **'Multiply'**
  String get imgBlendMultiply;

  /// No description provided for @imgBlendDarken.
  ///
  /// In en, this message translates to:
  /// **'Darken'**
  String get imgBlendDarken;

  /// No description provided for @imgBlendScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get imgBlendScreen;

  /// No description provided for @imgBlendOverlay.
  ///
  /// In en, this message translates to:
  /// **'Overlay'**
  String get imgBlendOverlay;

  /// No description provided for @imgArrange.
  ///
  /// In en, this message translates to:
  /// **'Arrangement & align'**
  String get imgArrange;

  /// No description provided for @imgToFront.
  ///
  /// In en, this message translates to:
  /// **'Bring to front'**
  String get imgToFront;

  /// No description provided for @imgToBack.
  ///
  /// In en, this message translates to:
  /// **'Send to back'**
  String get imgToBack;

  /// No description provided for @imgAlignTop.
  ///
  /// In en, this message translates to:
  /// **'Align top'**
  String get imgAlignTop;

  /// No description provided for @imgAlignMiddle.
  ///
  /// In en, this message translates to:
  /// **'Align middle'**
  String get imgAlignMiddle;

  /// No description provided for @imgAlignBottom.
  ///
  /// In en, this message translates to:
  /// **'Align bottom'**
  String get imgAlignBottom;

  /// No description provided for @imgCropReset.
  ///
  /// In en, this message translates to:
  /// **'Whole picture'**
  String get imgCropReset;

  /// No description provided for @linkActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get linkActive;

  /// No description provided for @linkAppearance.
  ///
  /// In en, this message translates to:
  /// **'Visual appearance in export'**
  String get linkAppearance;

  /// No description provided for @linkCanvas.
  ///
  /// In en, this message translates to:
  /// **'Hotspot canvas & placement'**
  String get linkCanvas;

  /// No description provided for @linkConfig.
  ///
  /// In en, this message translates to:
  /// **'Link configuration'**
  String get linkConfig;

  /// No description provided for @linkConfigSub.
  ///
  /// In en, this message translates to:
  /// **'Hotspot destination properties'**
  String get linkConfigSub;

  /// No description provided for @linkDeselect.
  ///
  /// In en, this message translates to:
  /// **'Deselect'**
  String get linkDeselect;

  /// No description provided for @linkDestType.
  ///
  /// In en, this message translates to:
  /// **'Destination type'**
  String get linkDestType;

  /// No description provided for @linkDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'New links are removed and edited links go back to how they were.'**
  String get linkDiscardBody;

  /// No description provided for @linkDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard link changes?'**
  String get linkDiscardTitle;

  /// No description provided for @linkDrawNew.
  ///
  /// In en, this message translates to:
  /// **'Draw new hotspot area'**
  String get linkDrawNew;

  /// No description provided for @linkExternal.
  ///
  /// In en, this message translates to:
  /// **'Open in external browser'**
  String get linkExternal;

  /// No description provided for @linkExternalSub.
  ///
  /// In en, this message translates to:
  /// **'Test web links in your browser app'**
  String get linkExternalSub;

  /// No description provided for @linkHttps.
  ///
  /// In en, this message translates to:
  /// **'HTTPS'**
  String get linkHttps;

  /// No description provided for @linkInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive mode'**
  String get linkInteractive;

  /// No description provided for @linkInternalPage.
  ///
  /// In en, this message translates to:
  /// **'Internal page'**
  String get linkInternalPage;

  /// No description provided for @linkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the address'**
  String get linkInvalid;

  /// No description provided for @linkLookBox.
  ///
  /// In en, this message translates to:
  /// **'Subtle box'**
  String get linkLookBox;

  /// No description provided for @linkLookInvisible.
  ///
  /// In en, this message translates to:
  /// **'Invisible hotspot'**
  String get linkLookInvisible;

  /// No description provided for @linkLookLine.
  ///
  /// In en, this message translates to:
  /// **'Subtle line'**
  String get linkLookLine;

  /// No description provided for @linkMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get linkMoveDown;

  /// No description provided for @linkMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get linkMoveUp;

  /// No description provided for @linkPageSub.
  ///
  /// In en, this message translates to:
  /// **'Page jump'**
  String get linkPageSub;

  /// No description provided for @linkPresentation.
  ///
  /// In en, this message translates to:
  /// **'Hotspot presentation'**
  String get linkPresentation;

  /// No description provided for @linkPulse.
  ///
  /// In en, this message translates to:
  /// **'Push on touch'**
  String get linkPulse;

  /// No description provided for @linkPulseSub.
  ///
  /// In en, this message translates to:
  /// **'PDF readers show the link pressing in when tapped'**
  String get linkPulseSub;

  /// No description provided for @linkReorder.
  ///
  /// In en, this message translates to:
  /// **'Re-order'**
  String get linkReorder;

  /// No description provided for @linkSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select a link or draw an area on the page to choose where it leads.'**
  String get linkSelectHint;

  /// No description provided for @linkTapToResize.
  ///
  /// In en, this message translates to:
  /// **'Tap a box to move or resize it'**
  String get linkTapToResize;

  /// No description provided for @linkTargetEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get linkTargetEmail;

  /// No description provided for @linkTargetPage.
  ///
  /// In en, this message translates to:
  /// **'Destination page'**
  String get linkTargetPage;

  /// No description provided for @linkTargetPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get linkTargetPhone;

  /// No description provided for @linkTargetUrl.
  ///
  /// In en, this message translates to:
  /// **'Target destination URL'**
  String get linkTargetUrl;

  /// No description provided for @linkValid.
  ///
  /// In en, this message translates to:
  /// **'Valid address'**
  String get linkValid;

  /// No description provided for @linkWebSub.
  ///
  /// In en, this message translates to:
  /// **'External site'**
  String get linkWebSub;

  /// No description provided for @linkActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No hyperlinks} =1{1 hyperlink} other{{count} hyperlinks}}'**
  String linkActiveCount(int count);

  /// No description provided for @linkJumpTo.
  ///
  /// In en, this message translates to:
  /// **'Jump to page {page}'**
  String linkJumpTo(int page);

  /// No description provided for @linkPageList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Page {page} hyperlinks} other{Page {page} hyperlinks ({count})}}'**
  String linkPageList(int page, int count);

  /// No description provided for @linksSaveEmbed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Save & embed hyperlinks} =1{Save & embed 1 change} other{Save & embed {count} changes}}'**
  String linksSaveEmbed(int count);

  /// No description provided for @batchAssembly.
  ///
  /// In en, this message translates to:
  /// **'Storage & assembly mode'**
  String get batchAssembly;

  /// No description provided for @batchAssemblyCompact.
  ///
  /// In en, this message translates to:
  /// **'High compression archive'**
  String get batchAssemblyCompact;

  /// No description provided for @batchAssemblyCompactBadge.
  ///
  /// In en, this message translates to:
  /// **'Web / email'**
  String get batchAssemblyCompactBadge;

  /// No description provided for @batchAssemblyCompactSub.
  ///
  /// In en, this message translates to:
  /// **'Smaller searchable PDF for sharing'**
  String get batchAssemblyCompactSub;

  /// No description provided for @batchAssemblyImages.
  ///
  /// In en, this message translates to:
  /// **'Save as image stack'**
  String get batchAssemblyImages;

  /// No description provided for @batchAssemblyImagesSub.
  ///
  /// In en, this message translates to:
  /// **'One processed picture per page, no PDF'**
  String get batchAssemblyImagesSub;

  /// No description provided for @batchAssemblyPdf.
  ///
  /// In en, this message translates to:
  /// **'Instant PDF assembly'**
  String get batchAssemblyPdf;

  /// No description provided for @batchAssemblyPdfBadge.
  ///
  /// In en, this message translates to:
  /// **'Searchable'**
  String get batchAssemblyPdfBadge;

  /// No description provided for @batchAssemblyPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Your scan-quality setting, OCR text layer'**
  String get batchAssemblyPdfSub;

  /// No description provided for @batchBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank sheet auto-discard'**
  String get batchBlank;

  /// No description provided for @batchBlankSub.
  ///
  /// In en, this message translates to:
  /// **'Empty separator pages are left out of the result'**
  String get batchBlankSub;

  /// No description provided for @batchBurstOff.
  ///
  /// In en, this message translates to:
  /// **'Auto burst off'**
  String get batchBurstOff;

  /// No description provided for @batchBurstOn.
  ///
  /// In en, this message translates to:
  /// **'Auto burst'**
  String get batchBurstOn;

  /// No description provided for @batchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Captured pages appear here.'**
  String get batchEmpty;

  /// No description provided for @batchFeeder.
  ///
  /// In en, this message translates to:
  /// **'Live feeder strip'**
  String get batchFeeder;

  /// No description provided for @batchHandsFreeOff.
  ///
  /// In en, this message translates to:
  /// **'Hands-free off'**
  String get batchHandsFreeOff;

  /// No description provided for @batchHandsFreeOn.
  ///
  /// In en, this message translates to:
  /// **'Hands-free auto burst on'**
  String get batchHandsFreeOn;

  /// No description provided for @batchHaptic.
  ///
  /// In en, this message translates to:
  /// **'Page capture haptic pulse'**
  String get batchHaptic;

  /// No description provided for @batchHapticSub.
  ///
  /// In en, this message translates to:
  /// **'A short vibration when a page is taken'**
  String get batchHapticSub;

  /// No description provided for @batchHeader.
  ///
  /// In en, this message translates to:
  /// **'Rapid auto-feeder & batch capture'**
  String get batchHeader;

  /// No description provided for @batchPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get batchPause;

  /// No description provided for @batchResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get batchResume;

  /// No description provided for @batchSensitivity.
  ///
  /// In en, this message translates to:
  /// **'How long a page must hold still'**
  String get batchSensitivity;

  /// No description provided for @batchSound.
  ///
  /// In en, this message translates to:
  /// **'Audio capture cue'**
  String get batchSound;

  /// No description provided for @batchSoundSub.
  ///
  /// In en, this message translates to:
  /// **'A click sound for every page'**
  String get batchSoundSub;

  /// No description provided for @batchTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Live telemetry'**
  String get batchTelemetry;

  /// No description provided for @batchTrigger.
  ///
  /// In en, this message translates to:
  /// **'Motion burst trigger'**
  String get batchTrigger;

  /// No description provided for @duplexAutoCollate.
  ///
  /// In en, this message translates to:
  /// **'Auto-collate'**
  String get duplexAutoCollate;

  /// No description provided for @duplexAutoShutter.
  ///
  /// In en, this message translates to:
  /// **'Auto-shutter on stabilization'**
  String get duplexAutoShutter;

  /// No description provided for @duplexAutoShutterSub.
  ///
  /// In en, this message translates to:
  /// **'Takes the page once its edges settle'**
  String get duplexAutoShutterSub;

  /// No description provided for @duplexBackToFronts.
  ///
  /// In en, this message translates to:
  /// **'Back to fronts'**
  String get duplexBackToFronts;

  /// No description provided for @duplexBacksCaps.
  ///
  /// In en, this message translates to:
  /// **'Backs (evens)'**
  String get duplexBacksCaps;

  /// No description provided for @duplexEngine.
  ///
  /// In en, this message translates to:
  /// **'Auto-processing'**
  String get duplexEngine;

  /// No description provided for @duplexFeedOrder.
  ///
  /// In en, this message translates to:
  /// **'Back stack feed order'**
  String get duplexFeedOrder;

  /// No description provided for @duplexFeedOrderSub.
  ///
  /// In en, this message translates to:
  /// **'How the stack was turned over decides the order of the backs.'**
  String get duplexFeedOrderSub;

  /// No description provided for @duplexFronts.
  ///
  /// In en, this message translates to:
  /// **'Fronts (odds)'**
  String get duplexFronts;

  /// No description provided for @duplexOrientationTip.
  ///
  /// In en, this message translates to:
  /// **'Keep the paper facing the same way and turn the whole stack over once.'**
  String get duplexOrientationTip;

  /// No description provided for @duplexOutput.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get duplexOutput;

  /// No description provided for @duplexPhase1.
  ///
  /// In en, this message translates to:
  /// **'Phase 1: Scanning fronts'**
  String get duplexPhase1;

  /// No description provided for @duplexPhase1Done.
  ///
  /// In en, this message translates to:
  /// **'Phase 1: Fronts completed'**
  String get duplexPhase1Done;

  /// No description provided for @duplexPhase2.
  ///
  /// In en, this message translates to:
  /// **'Phase 2: Scanning backs'**
  String get duplexPhase2;

  /// No description provided for @duplexPipeline.
  ///
  /// In en, this message translates to:
  /// **'Live interleaving'**
  String get duplexPipeline;

  /// No description provided for @duplexReorderInReview.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get duplexReorderInReview;

  /// No description provided for @duplexRotateBacks.
  ///
  /// In en, this message translates to:
  /// **'Auto-rotate upside-down backs'**
  String get duplexRotateBacks;

  /// No description provided for @duplexRotateBacksSub.
  ///
  /// In en, this message translates to:
  /// **'Turns the backs 180° (stack flipped top to bottom)'**
  String get duplexRotateBacksSub;

  /// No description provided for @duplexSkipBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank page auto-skip'**
  String get duplexSkipBlank;

  /// No description provided for @duplexSkipBlankSub.
  ///
  /// In en, this message translates to:
  /// **'Drops the empty backs of one-sided sheets'**
  String get duplexSkipBlankSub;

  /// No description provided for @duplexStrip.
  ///
  /// In en, this message translates to:
  /// **'Collation strip'**
  String get duplexStrip;

  /// No description provided for @scanAuto.
  ///
  /// In en, this message translates to:
  /// **'AUTO'**
  String get scanAuto;

  /// No description provided for @scanAutoEdge.
  ///
  /// In en, this message translates to:
  /// **'Auto-edge active'**
  String get scanAutoEdge;

  /// No description provided for @scanAutoOff.
  ///
  /// In en, this message translates to:
  /// **'Auto-capture off'**
  String get scanAutoOff;

  /// No description provided for @scanAutoOn.
  ///
  /// In en, this message translates to:
  /// **'Auto-capture on'**
  String get scanAutoOn;

  /// No description provided for @scanBookOnly.
  ///
  /// In en, this message translates to:
  /// **'Book only'**
  String get scanBookOnly;

  /// No description provided for @scanDeskew.
  ///
  /// In en, this message translates to:
  /// **'De-skew & perspective'**
  String get scanDeskew;

  /// No description provided for @scanDeskewSub.
  ///
  /// In en, this message translates to:
  /// **'Straightens angled shots from their 4 corners'**
  String get scanDeskewSub;

  /// No description provided for @scanEdgeActive.
  ///
  /// In en, this message translates to:
  /// **'Edge detection active'**
  String get scanEdgeActive;

  /// No description provided for @scanLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Processed on this device'**
  String get scanLocalOnly;

  /// No description provided for @scanOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On-device'**
  String get scanOnDevice;

  /// No description provided for @scanOutputLayout.
  ///
  /// In en, this message translates to:
  /// **'Output page layout'**
  String get scanOutputLayout;

  /// No description provided for @scanOutputProcessing.
  ///
  /// In en, this message translates to:
  /// **'Output & auto-processing'**
  String get scanOutputProcessing;

  /// No description provided for @scanPrintReady.
  ///
  /// In en, this message translates to:
  /// **'Print-ready'**
  String get scanPrintReady;

  /// No description provided for @scanReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get scanReady;

  /// No description provided for @scanRetakeFront.
  ///
  /// In en, this message translates to:
  /// **'Retake front'**
  String get scanRetakeFront;

  /// No description provided for @scanScanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get scanScanned;

  /// No description provided for @scanScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get scanScanning;

  /// No description provided for @scanSeparatePages.
  ///
  /// In en, this message translates to:
  /// **'2 separate pages'**
  String get scanSeparatePages;

  /// No description provided for @scanSeparatePagesSub.
  ///
  /// In en, this message translates to:
  /// **'One side per page'**
  String get scanSeparatePagesSub;

  /// No description provided for @scanSide1.
  ///
  /// In en, this message translates to:
  /// **'Side 1 • Front'**
  String get scanSide1;

  /// No description provided for @scanSide2.
  ///
  /// In en, this message translates to:
  /// **'Side 2 • Back'**
  String get scanSide2;

  /// No description provided for @scanSingleSheet.
  ///
  /// In en, this message translates to:
  /// **'Single sheet'**
  String get scanSingleSheet;

  /// No description provided for @scanSingleSheetSub.
  ///
  /// In en, this message translates to:
  /// **'Front & back at true card size'**
  String get scanSingleSheetSub;

  /// No description provided for @scanSpine.
  ///
  /// In en, this message translates to:
  /// **'Spine & page-curl flattening'**
  String get scanSpine;

  /// No description provided for @scanSpineSub.
  ///
  /// In en, this message translates to:
  /// **'Straightens curved lines near the binding'**
  String get scanSpineSub;

  /// No description provided for @scanStabilized.
  ///
  /// In en, this message translates to:
  /// **'Stabilized capture'**
  String get scanStabilized;

  /// No description provided for @scanStudio.
  ///
  /// In en, this message translates to:
  /// **'Scan studio'**
  String get scanStudio;

  /// No description provided for @scanTabBook.
  ///
  /// In en, this message translates to:
  /// **'Book spread'**
  String get scanTabBook;

  /// No description provided for @scanTabIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card (2 sides)'**
  String get scanTabIdCard;

  /// No description provided for @scanTabPassport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get scanTabPassport;

  /// No description provided for @scanTipBook.
  ///
  /// In en, this message translates to:
  /// **'Press the book flat with your fingertips at the edges; both pages are split at the gutter.'**
  String get scanTipBook;

  /// No description provided for @scanTipId.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone 20–30 cm away on a dark surface and tilt slightly to avoid reflections on the laminate.'**
  String get scanTipId;

  /// No description provided for @scanTipReceipt.
  ///
  /// In en, this message translates to:
  /// **'Smooth long receipts flat and fill the frame; faded thermal paper reads best without flash.'**
  String get scanTipReceipt;

  /// No description provided for @scanTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Need crisp text?'**
  String get scanTipTitle;

  /// No description provided for @scanTwoPagesSub.
  ///
  /// In en, this message translates to:
  /// **'Each photo of an open book becomes two pages'**
  String get scanTwoPagesSub;

  /// No description provided for @scanWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get scanWaiting;

  /// No description provided for @batchAcquired.
  ///
  /// In en, this message translates to:
  /// **'Page {page} acquired'**
  String batchAcquired(int page);

  /// No description provided for @batchCached.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pages yet} =1{1 page captured} other{{count} pages captured}}'**
  String batchCached(int count);

  /// No description provided for @batchFinish.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Finish & process} =1{Finish & process 1 page} other{Finish & process {count} pages}}'**
  String batchFinish(int count);

  /// No description provided for @batchItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String batchItems(int count);

  /// No description provided for @batchRate.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s / sheet • {ppm} PPM'**
  String batchRate(String seconds, int ppm);

  /// No description provided for @duplexBacksSub.
  ///
  /// In en, this message translates to:
  /// **'Backs: pages {list}'**
  String duplexBacksSub(String list);

  /// No description provided for @duplexCollate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Collate PDF} =1{Collate 1-page PDF} other{Collate {count}-page PDF}}'**
  String duplexCollate(int count);

  /// No description provided for @duplexCollated.
  ///
  /// In en, this message translates to:
  /// **'{percent}% collated'**
  String duplexCollated(int percent);

  /// No description provided for @duplexFrontsSub.
  ///
  /// In en, this message translates to:
  /// **'Fronts: pages {list}'**
  String duplexFrontsSub(String list);

  /// No description provided for @duplexOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String duplexOf(int done, int total);

  /// No description provided for @duplexRetakeN.
  ///
  /// In en, this message translates to:
  /// **'Retake {page}'**
  String duplexRetakeN(int page);

  /// No description provided for @duplexScannedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} scanned'**
  String duplexScannedCount(int count);

  /// No description provided for @duplexSheets.
  ///
  /// In en, this message translates to:
  /// **'Sheets: {sheets} • Pages: {pages}'**
  String duplexSheets(int sheets, int pages);

  /// No description provided for @duplexStitched.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page stitched} other{{count} pages stitched}}'**
  String duplexStitched(int count);

  /// No description provided for @scanConfidence.
  ///
  /// In en, this message translates to:
  /// **'Edges {percent}%'**
  String scanConfidence(int percent);

  /// No description provided for @scanPagesDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pages yet} =1{1 page scanned} other{{count} pages scanned}}'**
  String scanPagesDone(int count);

  /// No description provided for @scanReviewCombine.
  ///
  /// In en, this message translates to:
  /// **'Review & combine ({done}/2 done)'**
  String scanReviewCombine(int done);

  /// No description provided for @duplexStartBacks.
  ///
  /// In en, this message translates to:
  /// **'Fronts done: scan the backs'**
  String get duplexStartBacks;

  /// No description provided for @metaAudit.
  ///
  /// In en, this message translates to:
  /// **'Generate audit log (.json, SHA-256)'**
  String get metaAudit;

  /// No description provided for @metaDiff.
  ///
  /// In en, this message translates to:
  /// **'Object dictionary diff'**
  String get metaDiff;

  /// No description provided for @metaDiffHeader.
  ///
  /// In en, this message translates to:
  /// **'Document properties after cleaning'**
  String get metaDiffHeader;

  /// No description provided for @metaExifPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos with camera data'**
  String get metaExifPhotos;

  /// No description provided for @metaExposureHigh.
  ///
  /// In en, this message translates to:
  /// **'High exposure'**
  String get metaExposureHigh;

  /// No description provided for @metaExposureLow.
  ///
  /// In en, this message translates to:
  /// **'Low exposure'**
  String get metaExposureLow;

  /// No description provided for @metaFieldControls.
  ///
  /// In en, this message translates to:
  /// **'Detected items & field controls'**
  String get metaFieldControls;

  /// No description provided for @metaGroupDevice.
  ///
  /// In en, this message translates to:
  /// **'Software traces'**
  String get metaGroupDevice;

  /// No description provided for @metaGroupExif.
  ///
  /// In en, this message translates to:
  /// **'Photo geotags & EXIF'**
  String get metaGroupExif;

  /// No description provided for @metaGroupIdentity.
  ///
  /// In en, this message translates to:
  /// **'Author & description'**
  String get metaGroupIdentity;

  /// No description provided for @metaGroupTimes.
  ///
  /// In en, this message translates to:
  /// **'Timestamps'**
  String get metaGroupTimes;

  /// No description provided for @metaHideDiff.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get metaHideDiff;

  /// No description provided for @metaLevel.
  ///
  /// In en, this message translates to:
  /// **'Sanitization level'**
  String get metaLevel;

  /// No description provided for @metaLocal.
  ///
  /// In en, this message translates to:
  /// **'Cleaned on this device. Nothing is uploaded.'**
  String get metaLocal;

  /// No description provided for @metaPreserve.
  ///
  /// In en, this message translates to:
  /// **'The original stays untouched (the clean PDF is saved as a new copy)'**
  String get metaPreserve;

  /// No description provided for @metaPresetComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete removal'**
  String get metaPresetComplete;

  /// No description provided for @metaPresetCompleteSub.
  ///
  /// In en, this message translates to:
  /// **'Clears every property and photo EXIF; the creation date is reset to 1970-01-01.'**
  String get metaPresetCompleteSub;

  /// No description provided for @metaPresetLegal.
  ///
  /// In en, this message translates to:
  /// **'Court filing'**
  String get metaPresetLegal;

  /// No description provided for @metaPresetLegalBadge.
  ///
  /// In en, this message translates to:
  /// **'Keeps title'**
  String get metaPresetLegalBadge;

  /// No description provided for @metaPresetLegalSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps title and subject; removes author, software, keywords, dates and EXIF.'**
  String get metaPresetLegalSub;

  /// No description provided for @metaPresetSelective.
  ///
  /// In en, this message translates to:
  /// **'Selective'**
  String get metaPresetSelective;

  /// No description provided for @metaPresetSelectiveSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps title and author; removes software traces, keywords, dates and EXIF.'**
  String get metaPresetSelectiveSub;

  /// No description provided for @metaShowDiff.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get metaShowDiff;

  /// No description provided for @metaSpoof.
  ///
  /// In en, this message translates to:
  /// **'Spoof'**
  String get metaSpoof;

  /// No description provided for @metaSpoofBody.
  ///
  /// In en, this message translates to:
  /// **'Instead of emptying it, the property gets this neutral value.'**
  String get metaSpoofBody;

  /// No description provided for @metaSpoofClear.
  ///
  /// In en, this message translates to:
  /// **'Remove instead'**
  String get metaSpoofClear;

  /// No description provided for @metaSpoofHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Document'**
  String get metaSpoofHint;

  /// No description provided for @metaSpoofHintAuthor.
  ///
  /// In en, this message translates to:
  /// **'e.g. Anonymous'**
  String get metaSpoofHintAuthor;

  /// No description provided for @metaWipeAll.
  ///
  /// In en, this message translates to:
  /// **'Wipe all hidden metadata (1 tap)'**
  String get metaWipeAll;

  /// No description provided for @metaApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Apply changes} =1{Apply 1 change} other{Apply {count} changes}}'**
  String metaApply(int count);

  /// No description provided for @metaExposure.
  ///
  /// In en, this message translates to:
  /// **'{level} • {count, plural, =1{1 item found} other{{count} items found}}'**
  String metaExposure(String level, int count);

  /// No description provided for @metaPresetCount.
  ///
  /// In en, this message translates to:
  /// **'{count} presets'**
  String metaPresetCount(int count);

  /// No description provided for @metaSelectedOf.
  ///
  /// In en, this message translates to:
  /// **'{selected} / {total} selected'**
  String metaSelectedOf(int selected, int total);

  /// No description provided for @metaSpoofTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace {field}'**
  String metaSpoofTitle(String field);

  /// No description provided for @recolorApplyTo.
  ///
  /// In en, this message translates to:
  /// **'Apply to:'**
  String get recolorApplyTo;

  /// No description provided for @recolorBleed.
  ///
  /// In en, this message translates to:
  /// **'Show-through removal'**
  String get recolorBleed;

  /// No description provided for @recolorBleedSub.
  ///
  /// In en, this message translates to:
  /// **'Whitens faint ghosting from the back of the sheet (double-sided scans).'**
  String get recolorBleedSub;

  /// No description provided for @recolorChangeFile.
  ///
  /// In en, this message translates to:
  /// **'Choose another document'**
  String get recolorChangeFile;

  /// No description provided for @recolorColorBlind.
  ///
  /// In en, this message translates to:
  /// **'Colour-blind optimized'**
  String get recolorColorBlind;

  /// No description provided for @recolorColorBlindSub.
  ///
  /// In en, this message translates to:
  /// **'Other luminance weights so red and green chart markers don’t turn into the same gray.'**
  String get recolorColorBlindSub;

  /// No description provided for @recolorColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get recolorColour;

  /// No description provided for @recolorDarkerEnd.
  ///
  /// In en, this message translates to:
  /// **'Darker (bold ink)'**
  String get recolorDarkerEnd;

  /// No description provided for @recolorDither.
  ///
  /// In en, this message translates to:
  /// **'Halftone dither'**
  String get recolorDither;

  /// No description provided for @recolorDitherSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps photo midtones as fine dots in pure black and white, for thermal printers and fax.'**
  String get recolorDitherSub;

  /// No description provided for @recolorEstSize.
  ///
  /// In en, this message translates to:
  /// **'Est. file size'**
  String get recolorEstSize;

  /// No description provided for @recolorFit.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get recolorFit;

  /// No description provided for @recolorFromColour.
  ///
  /// In en, this message translates to:
  /// **'from colour'**
  String get recolorFromColour;

  /// No description provided for @recolorGrayShort.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get recolorGrayShort;

  /// No description provided for @recolorInk.
  ///
  /// In en, this message translates to:
  /// **'Ink coverage'**
  String get recolorInk;

  /// No description provided for @recolorInkSub.
  ///
  /// In en, this message translates to:
  /// **'this page'**
  String get recolorInkSub;

  /// No description provided for @recolorInvert.
  ///
  /// In en, this message translates to:
  /// **'Invert (white on black)'**
  String get recolorInvert;

  /// No description provided for @recolorInvertSub.
  ///
  /// In en, this message translates to:
  /// **'For night reading handouts'**
  String get recolorInvertSub;

  /// No description provided for @recolorLighterEnd.
  ///
  /// In en, this message translates to:
  /// **'Lighter (keep paper clean)'**
  String get recolorLighterEnd;

  /// No description provided for @recolorOneBit.
  ///
  /// In en, this message translates to:
  /// **'1-bit'**
  String get recolorOneBit;

  /// No description provided for @recolorOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get recolorOriginal;

  /// No description provided for @recolorProof.
  ///
  /// In en, this message translates to:
  /// **'Proof preview'**
  String get recolorProof;

  /// No description provided for @recolorStamps.
  ///
  /// In en, this message translates to:
  /// **'Preserve stamp & seal darkness'**
  String get recolorStamps;

  /// No description provided for @recolorStampsSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps red and blue ink from washing out'**
  String get recolorStampsSub;

  /// No description provided for @recolorAllPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{All pages (1)} other{All pages (1–{count})}}'**
  String recolorAllPages(int count);

  /// No description provided for @recolorApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Convert 1 page} other{Convert {count} pages}}'**
  String recolorApply(int count);

  /// No description provided for @recolorBleedValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}% clean'**
  String recolorBleedValue(int percent);

  /// No description provided for @recolorCurrentPage.
  ///
  /// In en, this message translates to:
  /// **'This page ({page})'**
  String recolorCurrentPage(int page);

  /// No description provided for @recolorLarger.
  ///
  /// In en, this message translates to:
  /// **'+{percent}% larger'**
  String recolorLarger(int percent);

  /// No description provided for @recolorModesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} modes'**
  String recolorModesCount(int count);

  /// No description provided for @recolorOriginalInfo.
  ///
  /// In en, this message translates to:
  /// **'Original: colour • {size}'**
  String recolorOriginalInfo(String size);

  /// No description provided for @recolorSaved.
  ///
  /// In en, this message translates to:
  /// **'−{percent}% saved'**
  String recolorSaved(int percent);

  /// No description provided for @aiActions.
  ///
  /// In en, this message translates to:
  /// **'Action items'**
  String get aiActions;

  /// No description provided for @aiActiveCorpus.
  ///
  /// In en, this message translates to:
  /// **'Active corpus'**
  String get aiActiveCorpus;

  /// No description provided for @aiAddToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get aiAddToCalendar;

  /// No description provided for @aiAllTasks.
  ///
  /// In en, this message translates to:
  /// **'All tasks'**
  String get aiAllTasks;

  /// No description provided for @aiAskCopilot.
  ///
  /// In en, this message translates to:
  /// **'Ask Copilot'**
  String get aiAskCopilot;

  /// No description provided for @aiCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get aiCopyText;

  /// No description provided for @aiCrossDoc.
  ///
  /// In en, this message translates to:
  /// **'Cross-doc synthesis'**
  String get aiCrossDoc;

  /// No description provided for @aiDirectRefs.
  ///
  /// In en, this message translates to:
  /// **'Direct references:'**
  String get aiDirectRefs;

  /// No description provided for @aiDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get aiDueToday;

  /// No description provided for @aiEngineCloud.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA AI (cloud)'**
  String get aiEngineCloud;

  /// No description provided for @aiEngineCloudSub.
  ///
  /// In en, this message translates to:
  /// **'Relevant passages are sent'**
  String get aiEngineCloudSub;

  /// No description provided for @aiEngineLocal.
  ///
  /// In en, this message translates to:
  /// **'On-device engine'**
  String get aiEngineLocal;

  /// No description provided for @aiEngineLocalSub.
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves this device'**
  String get aiEngineLocalSub;

  /// No description provided for @aiExportCsvSub.
  ///
  /// In en, this message translates to:
  /// **'Columns with owner, deadline, amount and page'**
  String get aiExportCsvSub;

  /// No description provided for @aiExportIcal.
  ///
  /// In en, this message translates to:
  /// **'Calendar file (.ics)'**
  String get aiExportIcal;

  /// No description provided for @aiExportIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Export & integrations'**
  String get aiExportIntegrations;

  /// No description provided for @aiExportNote.
  ///
  /// In en, this message translates to:
  /// **'Export note'**
  String get aiExportNote;

  /// No description provided for @aiExtractionDone.
  ///
  /// In en, this message translates to:
  /// **'Extraction complete'**
  String get aiExtractionDone;

  /// No description provided for @aiFigures.
  ///
  /// In en, this message translates to:
  /// **'Financial figures'**
  String get aiFigures;

  /// No description provided for @aiFilterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get aiFilterUpcoming;

  /// No description provided for @aiFilterUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent / overdue'**
  String get aiFilterUrgent;

  /// No description provided for @aiFollowUps.
  ///
  /// In en, this message translates to:
  /// **'Suggested follow-ups'**
  String get aiFollowUps;

  /// No description provided for @aiFooterCloud.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA AI is on • only relevant passages are sent'**
  String get aiFooterCloud;

  /// No description provided for @aiFooterLocal.
  ///
  /// In en, this message translates to:
  /// **'On-device search • nothing is uploaded'**
  String get aiFooterLocal;

  /// No description provided for @aiGroupDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get aiGroupDue;

  /// No description provided for @aiGroupOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get aiGroupOwner;

  /// No description provided for @aiGroupPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get aiGroupPage;

  /// No description provided for @aiGroupedView.
  ///
  /// In en, this message translates to:
  /// **'Sorted by'**
  String get aiGroupedView;

  /// No description provided for @aiKeyDates.
  ///
  /// In en, this message translates to:
  /// **'Critical dates & deadlines'**
  String get aiKeyDates;

  /// No description provided for @aiLenBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get aiLenBalanced;

  /// No description provided for @aiLenConcise.
  ///
  /// In en, this message translates to:
  /// **'Concise'**
  String get aiLenConcise;

  /// No description provided for @aiLenDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep dive'**
  String get aiLenDeep;

  /// No description provided for @aiModeBrief.
  ///
  /// In en, this message translates to:
  /// **'Executive brief'**
  String get aiModeBrief;

  /// No description provided for @aiModeBullets.
  ///
  /// In en, this message translates to:
  /// **'Bullet points & actions'**
  String get aiModeBullets;

  /// No description provided for @aiNoteFileName.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get aiNoteFileName;

  /// No description provided for @aiOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get aiOverdue;

  /// No description provided for @aiPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get aiPin;

  /// No description provided for @aiPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get aiPinned;

  /// No description provided for @aiReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get aiReadAloud;

  /// No description provided for @aiReading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get aiReading;

  /// No description provided for @aiReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get aiReady;

  /// No description provided for @aiRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get aiRegenerate;

  /// No description provided for @aiRescan.
  ///
  /// In en, this message translates to:
  /// **'Re-scan'**
  String get aiRescan;

  /// No description provided for @aiSaveBrief.
  ///
  /// In en, this message translates to:
  /// **'Save & export brief'**
  String get aiSaveBrief;

  /// No description provided for @aiShareList.
  ///
  /// In en, this message translates to:
  /// **'Share the task list'**
  String get aiShareList;

  /// No description provided for @aiShareListSub.
  ///
  /// In en, this message translates to:
  /// **'As text to mail, chat or your task app'**
  String get aiShareListSub;

  /// No description provided for @aiSummaryCaps.
  ///
  /// In en, this message translates to:
  /// **'AI summary'**
  String get aiSummaryCaps;

  /// No description provided for @aiSummaryCapsLocal.
  ///
  /// In en, this message translates to:
  /// **'Extracted summary'**
  String get aiSummaryCapsLocal;

  /// No description provided for @aiSynthesisMode.
  ///
  /// In en, this message translates to:
  /// **'Synthesis mode'**
  String get aiSynthesisMode;

  /// No description provided for @aiDueIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{In 1 day} other{In {days} days}}'**
  String aiDueIn(int days);

  /// No description provided for @aiExportTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Export tasks (CSV)} =1{Export 1 task (CSV)} other{Export {count} tasks (CSV)}}'**
  String aiExportTasks(int count);

  /// No description provided for @aiFromDocs.
  ///
  /// In en, this message translates to:
  /// **'From {used} of {total} documents'**
  String aiFromDocs(int used, int total);

  /// No description provided for @aiTookMs.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String aiTookMs(int ms);

  /// No description provided for @cropAutoSnap.
  ///
  /// In en, this message translates to:
  /// **'Auto-Snap'**
  String get cropAutoSnap;

  /// No description provided for @cropWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get cropWorkspace;

  /// No description provided for @cropPresets.
  ///
  /// In en, this message translates to:
  /// **'Crop aspect presets'**
  String get cropPresets;

  /// No description provided for @cropCustomRatio.
  ///
  /// In en, this message translates to:
  /// **'Custom ratio'**
  String get cropCustomRatio;

  /// No description provided for @cropRatioWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get cropRatioWidth;

  /// No description provided for @cropRatioHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get cropRatioHeight;

  /// No description provided for @cropTrimHeaders.
  ///
  /// In en, this message translates to:
  /// **'Trim headers / footers'**
  String get cropTrimHeaders;

  /// No description provided for @cropLess.
  ///
  /// In en, this message translates to:
  /// **'1 mm less'**
  String get cropLess;

  /// No description provided for @cropMore.
  ///
  /// In en, this message translates to:
  /// **'1 mm more'**
  String get cropMore;

  /// No description provided for @cropScopeEngine.
  ///
  /// In en, this message translates to:
  /// **'Scope & engine settings'**
  String get cropScopeEngine;

  /// No description provided for @cropCenter.
  ///
  /// In en, this message translates to:
  /// **'Auto-centre the frame on the page'**
  String get cropCenter;

  /// No description provided for @cropCenterSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps equal margins left / right and top / bottom'**
  String get cropCenterSub;

  /// No description provided for @cropVector.
  ///
  /// In en, this message translates to:
  /// **'Vector content preserved'**
  String get cropVector;

  /// No description provided for @cropVectorBadge.
  ///
  /// In en, this message translates to:
  /// **'CropBox'**
  String get cropVectorBadge;

  /// No description provided for @resizeTagOriginal.
  ///
  /// In en, this message translates to:
  /// **'Each page keeps its size'**
  String get resizeTagOriginal;

  /// No description provided for @resizeTagA4.
  ///
  /// In en, this message translates to:
  /// **'Global print standard'**
  String get resizeTagA4;

  /// No description provided for @resizeTagPoster.
  ///
  /// In en, this message translates to:
  /// **'Posters & spreads'**
  String get resizeTagPoster;

  /// No description provided for @resizeTagPocket.
  ///
  /// In en, this message translates to:
  /// **'Pocket & booklets'**
  String get resizeTagPocket;

  /// No description provided for @resizeTagJournal.
  ///
  /// In en, this message translates to:
  /// **'Journals & manuals'**
  String get resizeTagJournal;

  /// No description provided for @resizeTagLetter.
  ///
  /// In en, this message translates to:
  /// **'US standard'**
  String get resizeTagLetter;

  /// No description provided for @resizeTagLegal.
  ///
  /// In en, this message translates to:
  /// **'Contracts & forms'**
  String get resizeTagLegal;

  /// No description provided for @resizeTagMemo.
  ///
  /// In en, this message translates to:
  /// **'Memos & letters'**
  String get resizeTagMemo;

  /// No description provided for @resizeTagPlans.
  ///
  /// In en, this message translates to:
  /// **'Drawings & plans'**
  String get resizeTagPlans;

  /// No description provided for @resizeSimulator.
  ///
  /// In en, this message translates to:
  /// **'Target canvas simulator'**
  String get resizeSimulator;

  /// No description provided for @resizeAspectShift.
  ///
  /// In en, this message translates to:
  /// **'Aspect shift'**
  String get resizeAspectShift;

  /// No description provided for @resizeNoShift.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get resizeNoShift;

  /// No description provided for @resizeTargetSize.
  ///
  /// In en, this message translates to:
  /// **'Target size'**
  String get resizeTargetSize;

  /// No description provided for @resizeScaleFactor.
  ///
  /// In en, this message translates to:
  /// **'Scale factor'**
  String get resizeScaleFactor;

  /// No description provided for @resizeTargetFormat.
  ///
  /// In en, this message translates to:
  /// **'Target standard format'**
  String get resizeTargetFormat;

  /// No description provided for @resizeFamilyIso.
  ///
  /// In en, this message translates to:
  /// **'ISO standard'**
  String get resizeFamilyIso;

  /// No description provided for @resizeFamilyNa.
  ///
  /// In en, this message translates to:
  /// **'North America'**
  String get resizeFamilyNa;

  /// No description provided for @resizeFamilyArch.
  ///
  /// In en, this message translates to:
  /// **'Architectural'**
  String get resizeFamilyArch;

  /// No description provided for @resizeZoom.
  ///
  /// In en, this message translates to:
  /// **'Manual precision zoom'**
  String get resizeZoom;

  /// No description provided for @resizeZoomMin.
  ///
  /// In en, this message translates to:
  /// **'50% (shrink)'**
  String get resizeZoomMin;

  /// No description provided for @resizeZoomMax.
  ///
  /// In en, this message translates to:
  /// **'200% (expand)'**
  String get resizeZoomMax;

  /// No description provided for @resizeAnchor.
  ///
  /// In en, this message translates to:
  /// **'Page anchor & alignment'**
  String get resizeAnchor;

  /// No description provided for @resizeAnchorCenter.
  ///
  /// In en, this message translates to:
  /// **'Centre-anchored'**
  String get resizeAnchorCenter;

  /// No description provided for @resizeAnchorCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom anchor'**
  String get resizeAnchorCustom;

  /// No description provided for @resizeAnchorMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get resizeAnchorMiddle;

  /// No description provided for @resizeAutoCenter.
  ///
  /// In en, this message translates to:
  /// **'Auto-centre'**
  String get resizeAutoCenter;

  /// No description provided for @resizeAutoCenterSub.
  ///
  /// In en, this message translates to:
  /// **'Even space on every side'**
  String get resizeAutoCenterSub;

  /// No description provided for @resizeMirror.
  ///
  /// In en, this message translates to:
  /// **'Mirror gutter'**
  String get resizeMirror;

  /// No description provided for @resizeMirrorSub.
  ///
  /// In en, this message translates to:
  /// **'Flips left / right on even pages'**
  String get resizeMirrorSub;

  /// No description provided for @resizeVector.
  ///
  /// In en, this message translates to:
  /// **'Vector quality protection'**
  String get resizeVector;

  /// No description provided for @resizeApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Resize 1 page} other{Resize {count} pages}}'**
  String resizeApply(int count);

  /// No description provided for @resizeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: {size}'**
  String resizeCurrent(String size);

  /// No description provided for @blankChars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no text} =1{1 character} other{{count} characters}}'**
  String blankChars(int count);

  /// No description provided for @blankMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked for deletion'**
  String get blankMarked;

  /// No description provided for @blankTag.
  ///
  /// In en, this message translates to:
  /// **'BLANK'**
  String get blankTag;

  /// No description provided for @blankInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect'**
  String get blankInspect;

  /// No description provided for @blankSelectAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Auto-select the blank page} other{Auto-select all {count} blank pages}}'**
  String blankSelectAll(int count);

  /// No description provided for @blankTolerance.
  ///
  /// In en, this message translates to:
  /// **'Noise / bleed filter tolerance'**
  String get blankTolerance;

  /// No description provided for @blankTolMin.
  ///
  /// In en, this message translates to:
  /// **'0% (raw scan)'**
  String get blankTolMin;

  /// No description provided for @blankTolMid.
  ///
  /// In en, this message translates to:
  /// **'15% (optimal)'**
  String get blankTolMid;

  /// No description provided for @blankTolMax.
  ///
  /// In en, this message translates to:
  /// **'40% (heavy bleed)'**
  String get blankTolMax;

  /// No description provided for @blankShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String blankShowing(int shown, int total);

  /// No description provided for @blankOnlyBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank only'**
  String get blankOnlyBlank;

  /// No description provided for @blankAllPages.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get blankAllPages;

  /// No description provided for @blankPagesCut.
  ///
  /// In en, this message translates to:
  /// **'Pages cut'**
  String get blankPagesCut;

  /// No description provided for @blankCutOf.
  ///
  /// In en, this message translates to:
  /// **'{removed} of {total}'**
  String blankCutOf(int removed, int total);

  /// No description provided for @blankCleanTotal.
  ///
  /// In en, this message translates to:
  /// **'Clean total'**
  String get blankCleanTotal;

  /// No description provided for @blankThreshold.
  ///
  /// In en, this message translates to:
  /// **'Ink threshold'**
  String get blankThreshold;

  /// No description provided for @blankInkWord.
  ///
  /// In en, this message translates to:
  /// **'ink'**
  String get blankInkWord;

  /// No description provided for @blankSafety.
  ///
  /// In en, this message translates to:
  /// **'Data safety'**
  String get blankSafety;

  /// No description provided for @blankSaveCopy.
  ///
  /// In en, this message translates to:
  /// **'Save as a new clean copy'**
  String get blankSaveCopy;

  /// No description provided for @splitAddRange.
  ///
  /// In en, this message translates to:
  /// **'Add new split range'**
  String get splitAddRange;

  /// No description provided for @splitEditRange.
  ///
  /// In en, this message translates to:
  /// **'Edit range {n}'**
  String splitEditRange(int n);

  /// No description provided for @splitSuite.
  ///
  /// In en, this message translates to:
  /// **'PDF operations'**
  String get splitSuite;

  /// No description provided for @splitChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose pages'**
  String get splitChoose;

  /// No description provided for @splitReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to split'**
  String get splitReady;

  /// No description provided for @splitHeadline.
  ///
  /// In en, this message translates to:
  /// **'Split & segment the file'**
  String get splitHeadline;

  /// No description provided for @splitSub.
  ///
  /// In en, this message translates to:
  /// **'Ranges, equal chunks, single pages or chapters; the pages are copied as they are, without recompression.'**
  String get splitSub;

  /// No description provided for @splitEveryNSub.
  ///
  /// In en, this message translates to:
  /// **'Burst into equal chunks'**
  String get splitEveryNSub;

  /// No description provided for @splitEveryPageSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 PDF file} other{{count} individual PDF files}}'**
  String splitEveryPageSub(int count);

  /// No description provided for @splitBookmarksSub.
  ///
  /// In en, this message translates to:
  /// **'Split at chapter breaks'**
  String get splitBookmarksSub;

  /// No description provided for @splitSelectedSub.
  ///
  /// In en, this message translates to:
  /// **'One PDF with the pages you tap'**
  String get splitSelectedSub;

  /// No description provided for @splitMapShowing.
  ///
  /// In en, this message translates to:
  /// **'(showing {shown} of {total})'**
  String splitMapShowing(int shown, int total);

  /// No description provided for @splitExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand {count}'**
  String splitExpand(int count);

  /// No description provided for @splitCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get splitCollapse;

  /// No description provided for @splitTapToCut.
  ///
  /// In en, this message translates to:
  /// **'Tap a page to start a new range there'**
  String get splitTapToCut;

  /// No description provided for @splitOutputs.
  ///
  /// In en, this message translates to:
  /// **'Configured output files ({count})'**
  String splitOutputs(int count);

  /// No description provided for @splitAllAllocated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The page is allocated} other{All {count} pages allocated}}'**
  String splitAllAllocated(int count);

  /// No description provided for @splitAllocated.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total} pages'**
  String splitAllocated(int used, int total);

  /// No description provided for @splitNaming.
  ///
  /// In en, this message translates to:
  /// **'Dynamic file naming rule'**
  String get splitNaming;

  /// No description provided for @splitTokenName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get splitTokenName;

  /// No description provided for @splitTokenRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get splitTokenRange;

  /// No description provided for @splitTokenDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get splitTokenDate;

  /// No description provided for @splitZip.
  ///
  /// In en, this message translates to:
  /// **'Create ZIP archive'**
  String get splitZip;

  /// No description provided for @splitZipSub.
  ///
  /// In en, this message translates to:
  /// **'Package all split PDFs into a single file'**
  String get splitZipSub;

  /// No description provided for @splitLossless.
  ///
  /// In en, this message translates to:
  /// **'Pages are copied as they are: no recompression, the original stays untouched.'**
  String get splitLossless;

  /// No description provided for @insertAfterN.
  ///
  /// In en, this message translates to:
  /// **'After P. {page}'**
  String insertAfterN(int page);

  /// No description provided for @insertIndex.
  ///
  /// In en, this message translates to:
  /// **'At index {index}'**
  String insertIndex(int index);

  /// No description provided for @insertSelectedOf.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} pages selected for insertion'**
  String insertSelectedOf(int selected, int total);

  /// No description provided for @insertChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get insertChoose;

  /// No description provided for @insertChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get insertChange;

  /// No description provided for @insertBlankPage.
  ///
  /// In en, this message translates to:
  /// **'Blank page'**
  String get insertBlankPage;

  /// No description provided for @insertBlankSub.
  ///
  /// In en, this message translates to:
  /// **'Plain, lined, grid'**
  String get insertBlankSub;

  /// No description provided for @insertFromPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'From PDF'**
  String get insertFromPdfTitle;

  /// No description provided for @insertFromPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Pages of another file'**
  String get insertFromPdfSub;

  /// No description provided for @insertCameraScan.
  ///
  /// In en, this message translates to:
  /// **'Camera scan'**
  String get insertCameraScan;

  /// No description provided for @insertCameraScanSub.
  ///
  /// In en, this message translates to:
  /// **'Scan new pages'**
  String get insertCameraScanSub;

  /// No description provided for @insertGallery.
  ///
  /// In en, this message translates to:
  /// **'Photo gallery'**
  String get insertGallery;

  /// No description provided for @insertTrack.
  ///
  /// In en, this message translates to:
  /// **'Placement visual track'**
  String get insertTrack;

  /// No description provided for @insertRules.
  ///
  /// In en, this message translates to:
  /// **'Integration rules'**
  String get insertRules;

  /// No description provided for @insertConform.
  ///
  /// In en, this message translates to:
  /// **'Auto-conform to the document’s page size'**
  String get insertConform;

  /// No description provided for @insertConformSub.
  ///
  /// In en, this message translates to:
  /// **'Scales the incoming pages, proportions kept, onto the size of the page they follow'**
  String get insertConformSub;

  /// No description provided for @insertConformBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank pages already take the size of the page they follow'**
  String get insertConformBlank;

  /// No description provided for @tplPreviewPdf.
  ///
  /// In en, this message translates to:
  /// **'Preview PDF'**
  String get tplPreviewPdf;

  /// No description provided for @tplCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Symbol or code, e.g. TND'**
  String get tplCurrencyHint;

  /// No description provided for @tplPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get tplPickDate;

  /// No description provided for @tplRowDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get tplRowDescription;

  /// No description provided for @tplRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get tplRowLabel;

  /// No description provided for @tplRowQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get tplRowQty;

  /// No description provided for @tplRowRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get tplRowRate;

  /// No description provided for @tplRowValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get tplRowValue;

  /// No description provided for @tplAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add line item'**
  String get tplAddLine;

  /// No description provided for @tplAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get tplAddRow;

  /// No description provided for @tplUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating'**
  String get tplUpdating;

  /// No description provided for @tplUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get tplUpToDate;

  /// No description provided for @tplMiniPreview.
  ///
  /// In en, this message translates to:
  /// **'Mini preview'**
  String get tplMiniPreview;

  /// No description provided for @tplValid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get tplValid;

  /// No description provided for @tplEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get tplEmpty;

  /// No description provided for @tplSecInfo.
  ///
  /// In en, this message translates to:
  /// **'Document information'**
  String get tplSecInfo;

  /// No description provided for @tplSecInfoSub.
  ///
  /// In en, this message translates to:
  /// **'Titles, numbers and dates'**
  String get tplSecInfoSub;

  /// No description provided for @tplSecPeople.
  ///
  /// In en, this message translates to:
  /// **'Sender & recipient'**
  String get tplSecPeople;

  /// No description provided for @tplSecPeopleSub.
  ///
  /// In en, this message translates to:
  /// **'People, companies and contacts'**
  String get tplSecPeopleSub;

  /// No description provided for @tplSecTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals & instructions'**
  String get tplSecTotals;

  /// No description provided for @tplSecTotalsSub.
  ///
  /// In en, this message translates to:
  /// **'Calculated from the line items'**
  String get tplSecTotalsSub;

  /// No description provided for @tplSecContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get tplSecContent;

  /// No description provided for @tplSecContentSub.
  ///
  /// In en, this message translates to:
  /// **'Text and lists'**
  String get tplSecContentSub;

  /// No description provided for @tplTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tplTaxRate;

  /// No description provided for @tplRowsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String tplRowsCount(int count);

  /// No description provided for @organizeStudio.
  ///
  /// In en, this message translates to:
  /// **'Organize & merge studio'**
  String get organizeStudio;

  /// No description provided for @organizeExtractSelected.
  ///
  /// In en, this message translates to:
  /// **'Extract selected'**
  String get organizeExtractSelected;

  /// No description provided for @organizeInserted.
  ///
  /// In en, this message translates to:
  /// **'Inserted'**
  String get organizeInserted;

  /// No description provided for @organizeInsertPosition.
  ///
  /// In en, this message translates to:
  /// **'Insert position'**
  String get organizeInsertPosition;

  /// No description provided for @tocDetectNone.
  ///
  /// In en, this message translates to:
  /// **'No headings found in the text of this PDF.'**
  String get tocDetectNone;

  /// No description provided for @tocDetectNoNew.
  ///
  /// In en, this message translates to:
  /// **'Every heading found is already in the outline.'**
  String get tocDetectNoNew;

  /// No description provided for @tocDetected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 heading added} other{{count} headings added}}'**
  String tocDetected(int count);

  /// No description provided for @tocReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get tocReorder;

  /// No description provided for @tocChapters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No chapters} =1{1 chapter} other{{count} chapters}}'**
  String tocChapters(int count);

  /// No description provided for @tocOutlineShort.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get tocOutlineShort;

  /// No description provided for @tocDetect.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect from headings'**
  String get tocDetect;

  /// No description provided for @tocDetecting.
  ///
  /// In en, this message translates to:
  /// **'Reading headings…'**
  String get tocDetecting;

  /// No description provided for @protectTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect Document'**
  String get protectTitle;

  /// No description provided for @protectStandard.
  ///
  /// In en, this message translates to:
  /// **'{name} Standard'**
  String protectStandard(String name);

  /// No description provided for @protectChars.
  ///
  /// In en, this message translates to:
  /// **'{count} characters'**
  String protectChars(int count);

  /// No description provided for @protectEntropy.
  ///
  /// In en, this message translates to:
  /// **'Entropy: {bits} bits'**
  String protectEntropy(int bits);

  /// No description provided for @protectPrintNone.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get protectPrintNone;

  /// No description provided for @compareSide.
  ///
  /// In en, this message translates to:
  /// **'Side-by-Side'**
  String get compareSide;

  /// No description provided for @compareHeat.
  ///
  /// In en, this message translates to:
  /// **'Heatmap'**
  String get compareHeat;

  /// No description provided for @compareAddedN.
  ///
  /// In en, this message translates to:
  /// **'{count} Added'**
  String compareAddedN(int count);

  /// No description provided for @compareDeletedN.
  ///
  /// In en, this message translates to:
  /// **'{count} Deleted'**
  String compareDeletedN(int count);

  /// No description provided for @compareReplacedN.
  ///
  /// In en, this message translates to:
  /// **'{count} Replaced'**
  String compareReplacedN(int count);

  /// No description provided for @compareNextChange.
  ///
  /// In en, this message translates to:
  /// **'Next Change ({index}/{total})'**
  String compareNextChange(int index, int total);

  /// No description provided for @compareFilters.
  ///
  /// In en, this message translates to:
  /// **'Inspection Filters'**
  String get compareFilters;

  /// No description provided for @compareEngine.
  ///
  /// In en, this message translates to:
  /// **'On-device word diff'**
  String get compareEngine;

  /// No description provided for @compareFilterAllN.
  ///
  /// In en, this message translates to:
  /// **'All Changes ({count})'**
  String compareFilterAllN(int count);

  /// No description provided for @compareFilterText.
  ///
  /// In en, this message translates to:
  /// **'Text Only ({count})'**
  String compareFilterText(int count);

  /// No description provided for @compareFilterLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout ({count})'**
  String compareFilterLayout(int count);

  /// No description provided for @compareFilterMeta.
  ///
  /// In en, this message translates to:
  /// **'Metadata ({count})'**
  String compareFilterMeta(int count);

  /// No description provided for @compareLayout.
  ///
  /// In en, this message translates to:
  /// **'Page sizes'**
  String get compareLayout;

  /// No description provided for @compareMetadata.
  ///
  /// In en, this message translates to:
  /// **'Document properties'**
  String get compareMetadata;

  /// No description provided for @compareNoLayout.
  ///
  /// In en, this message translates to:
  /// **'Every page has the same size in both files.'**
  String get compareNoLayout;

  /// No description provided for @compareNoMeta.
  ///
  /// In en, this message translates to:
  /// **'Title, author and the other properties match.'**
  String get compareNoMeta;

  /// No description provided for @compareNoChangesPage.
  ///
  /// In en, this message translates to:
  /// **'No changes on this page.'**
  String get compareNoChangesPage;

  /// No description provided for @compareIgnoreFmt.
  ///
  /// In en, this message translates to:
  /// **'Ignore whitespace & formatting'**
  String get compareIgnoreFmt;

  /// No description provided for @compareIgnoreFmtSub.
  ///
  /// In en, this message translates to:
  /// **'Suppresses false line-break modifications'**
  String get compareIgnoreFmtSub;

  /// No description provided for @compareDistribution.
  ///
  /// In en, this message translates to:
  /// **'Page Distribution Map'**
  String get compareDistribution;

  /// No description provided for @compareCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: Page {page}'**
  String compareCurrent(int page);

  /// No description provided for @compareRemovedFrom.
  ///
  /// In en, this message translates to:
  /// **'Removed from baseline'**
  String get compareRemovedFrom;

  /// No description provided for @compareAddedIn.
  ///
  /// In en, this message translates to:
  /// **'Added in revised'**
  String get compareAddedIn;

  /// No description provided for @compareModified.
  ///
  /// In en, this message translates to:
  /// **'Value modified'**
  String get compareModified;

  /// No description provided for @compareExportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF report'**
  String get compareExportPdf;

  /// No description provided for @compareExportTxt.
  ///
  /// In en, this message translates to:
  /// **'Text summary'**
  String get compareExportTxt;

  /// No description provided for @compareShare.
  ///
  /// In en, this message translates to:
  /// **'Share diff report'**
  String get compareShare;

  /// No description provided for @receiptChangePage.
  ///
  /// In en, this message translates to:
  /// **'Choose the page to read'**
  String get receiptChangePage;

  /// No description provided for @receiptKind.
  ///
  /// In en, this message translates to:
  /// **'Receipt & ledger'**
  String get receiptKind;

  /// No description provided for @receiptFirstPages.
  ///
  /// In en, this message translates to:
  /// **'Pages 1–{count} of {total}'**
  String receiptFirstPages(int count, int total);

  /// No description provided for @receiptParserReady.
  ///
  /// In en, this message translates to:
  /// **'On-device parser ready'**
  String get receiptParserReady;

  /// No description provided for @receiptSourceText.
  ///
  /// In en, this message translates to:
  /// **'Text layer'**
  String get receiptSourceText;

  /// No description provided for @receiptSourceOcr.
  ///
  /// In en, this message translates to:
  /// **'On-device OCR'**
  String get receiptSourceOcr;

  /// No description provided for @receiptCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get receiptCategory;

  /// No description provided for @receiptCatTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel & Lodging'**
  String get receiptCatTravel;

  /// No description provided for @receiptCatMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals & Dining'**
  String get receiptCatMeals;

  /// No description provided for @receiptCatFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel & Transport'**
  String get receiptCatFuel;

  /// No description provided for @receiptCatOffice.
  ///
  /// In en, this message translates to:
  /// **'Office & Software'**
  String get receiptCatOffice;

  /// No description provided for @receiptCatUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities & Telecom'**
  String get receiptCatUtilities;

  /// No description provided for @receiptEditVendor.
  ///
  /// In en, this message translates to:
  /// **'Edit vendor'**
  String get receiptEditVendor;

  /// No description provided for @receiptCompleteness.
  ///
  /// In en, this message translates to:
  /// **'Extraction completeness'**
  String get receiptCompleteness;

  /// No description provided for @receiptLevelComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get receiptLevelComplete;

  /// No description provided for @receiptLevelPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial — check it'**
  String get receiptLevelPartial;

  /// No description provided for @receiptLevelLow.
  ///
  /// In en, this message translates to:
  /// **'Low — type the missing fields'**
  String get receiptLevelLow;

  /// No description provided for @receiptItems.
  ///
  /// In en, this message translates to:
  /// **'Itemized grid preview'**
  String get receiptItems;

  /// No description provided for @receiptItemsHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line item parsed. Tap any cell below to modify it.} other{{count} line items parsed. Tap any cell below to modify it.}}'**
  String receiptItemsHint(int count);

  /// No description provided for @receiptNoItems.
  ///
  /// In en, this message translates to:
  /// **'No item lines found. Add rows to itemise this receipt.'**
  String get receiptNoItems;

  /// No description provided for @receiptColDesc.
  ///
  /// In en, this message translates to:
  /// **'Item Description'**
  String get receiptColDesc;

  /// No description provided for @receiptColQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get receiptColQty;

  /// No description provided for @receiptColPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get receiptColPrice;

  /// No description provided for @receiptColAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get receiptColAmount;

  /// No description provided for @receiptSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Calculated subtotal'**
  String get receiptSubtotal;

  /// No description provided for @receiptOutput.
  ///
  /// In en, this message translates to:
  /// **'Output format & destination'**
  String get receiptOutput;

  /// No description provided for @receiptXlsxSub.
  ///
  /// In en, this message translates to:
  /// **'Fields and items as sheets; amounts as number cells'**
  String get receiptXlsxSub;

  /// No description provided for @receiptCsvSub.
  ///
  /// In en, this message translates to:
  /// **'Plain text tables that open anywhere'**
  String get receiptCsvSub;

  /// No description provided for @receiptSheets.
  ///
  /// In en, this message translates to:
  /// **'Google Sheets sync'**
  String get receiptSheets;

  /// No description provided for @receiptSheetsSub.
  ///
  /// In en, this message translates to:
  /// **'Needs a linked Google account — not available in this version'**
  String get receiptSheetsSub;

  /// No description provided for @receiptAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Attach receipt image'**
  String get receiptAttachImage;

  /// No description provided for @receiptAttachImageSub.
  ///
  /// In en, this message translates to:
  /// **'Saves the page as a JPEG next to the table'**
  String get receiptAttachImageSub;

  /// No description provided for @receiptAutoFormat.
  ///
  /// In en, this message translates to:
  /// **'Auto-format currencies & dates'**
  String get receiptAutoFormat;

  /// No description provided for @receiptAutoFormatSub.
  ///
  /// In en, this message translates to:
  /// **'Dates as YYYY-MM-DD, amounts as plain numbers'**
  String get receiptAutoFormatSub;

  /// No description provided for @tablesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tables found} =1{1 table found} other{{count} tables found}}'**
  String tablesFound(int count);

  /// No description provided for @tablesDeleteRow.
  ///
  /// In en, this message translates to:
  /// **'Delete row'**
  String get tablesDeleteRow;

  /// No description provided for @redactUnmarkPage.
  ///
  /// In en, this message translates to:
  /// **'Keep this page'**
  String get redactUnmarkPage;

  /// No description provided for @redactTabPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get redactTabPages;

  /// No description provided for @redactPagesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a page number to blank the whole page; tap it again to keep it. Long-press to view it.'**
  String get redactPagesHint;

  /// No description provided for @redactScanReady.
  ///
  /// In en, this message translates to:
  /// **'Scan ready'**
  String get redactScanReady;

  /// No description provided for @redactPiiFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None found} =1{1 found} other{{count} found}}'**
  String redactPiiFound(int count);

  /// No description provided for @redactPiiCount.
  ///
  /// In en, this message translates to:
  /// **'{kind} ({count})'**
  String redactPiiCount(String kind, int count);

  /// No description provided for @redactMarked.
  ///
  /// In en, this message translates to:
  /// **'marked'**
  String get redactMarked;

  /// No description provided for @redactFlatten.
  ///
  /// In en, this message translates to:
  /// **'Flatten annotations & form fields'**
  String get redactFlatten;

  /// No description provided for @redactFlattenSub.
  ///
  /// In en, this message translates to:
  /// **'Comments and fillable fields on the other pages become part of the page and can no longer be edited'**
  String get redactFlattenSub;

  /// No description provided for @redactMarksTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{nothing marked} =1{1 area marked} other{{count} areas marked}}'**
  String redactMarksTotal(int count);

  /// No description provided for @redactPermanent.
  ///
  /// In en, this message translates to:
  /// **'Permanent removal'**
  String get redactPermanent;

  /// No description provided for @redactMode.
  ///
  /// In en, this message translates to:
  /// **'Mode:'**
  String get redactMode;

  /// No description provided for @redactBlackout.
  ///
  /// In en, this message translates to:
  /// **'Blackout'**
  String get redactBlackout;

  /// No description provided for @redactWhiteout.
  ///
  /// In en, this message translates to:
  /// **'Whiteout'**
  String get redactWhiteout;

  /// No description provided for @translateAcrossNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Add at least one more PDF to compare documents.'**
  String get translateAcrossNeedTwo;

  /// No description provided for @translatePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get translatePreview;

  /// No description provided for @translatePagesAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Translate 1 page} other{Translate {count} pages}}'**
  String translatePagesAction(int count);

  /// No description provided for @translateSourceDetectedName.
  ///
  /// In en, this message translates to:
  /// **'{language} (source detected)'**
  String translateSourceDetectedName(String language);

  /// No description provided for @translateEngineReady.
  ///
  /// In en, this message translates to:
  /// **'Cloud translation ready'**
  String get translateEngineReady;

  /// No description provided for @translateEngineOff.
  ///
  /// In en, this message translates to:
  /// **'Cloud translation off'**
  String get translateEngineOff;

  /// No description provided for @translateEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted in transit'**
  String get translateEncrypted;

  /// No description provided for @translateDirection.
  ///
  /// In en, this message translates to:
  /// **'Language direction'**
  String get translateDirection;

  /// No description provided for @translateAutoDetecting.
  ///
  /// In en, this message translates to:
  /// **'Source detected automatically'**
  String get translateAutoDetecting;

  /// No description provided for @translateAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get translateAuto;

  /// No description provided for @translateSourceDetected.
  ///
  /// In en, this message translates to:
  /// **'Source detected'**
  String get translateSourceDetected;

  /// No description provided for @translateSwap.
  ///
  /// In en, this message translates to:
  /// **'Translate back into the source language'**
  String get translateSwap;

  /// No description provided for @translateTargetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get translateTargetLanguage;

  /// No description provided for @translateArchitecture.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get translateArchitecture;

  /// No description provided for @translateOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On-device model'**
  String get translateOnDevice;

  /// No description provided for @translateOnDeviceSub.
  ///
  /// In en, this message translates to:
  /// **'Private and offline: translated on this phone.'**
  String get translateOnDeviceSub;

  /// No description provided for @translateCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI'**
  String get translateCloud;

  /// No description provided for @translateCloudSub.
  ///
  /// In en, this message translates to:
  /// **'More precise: translated by PDF NOVA\'s AI online.'**
  String get translateCloudSub;

  /// No description provided for @translateHighPrecision.
  ///
  /// In en, this message translates to:
  /// **'High precision'**
  String get translateHighPrecision;

  /// No description provided for @translateRegister.
  ///
  /// In en, this message translates to:
  /// **'Domain & register'**
  String get translateRegister;

  /// No description provided for @translateRegisterGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get translateRegisterGeneral;

  /// No description provided for @translateRegisterLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal & contract'**
  String get translateRegisterLegal;

  /// No description provided for @translateRegisterBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business formal'**
  String get translateRegisterBusiness;

  /// No description provided for @translateRegisterAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get translateRegisterAcademic;

  /// No description provided for @translateRegisterTechnical.
  ///
  /// In en, this message translates to:
  /// **'Technical spec'**
  String get translateRegisterTechnical;

  /// No description provided for @translateScope.
  ///
  /// In en, this message translates to:
  /// **'Scope & output'**
  String get translateScope;

  /// No description provided for @translatePagesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page selected} other{{count} pages selected}}'**
  String translatePagesSelected(int count);

  /// No description provided for @translateAllPagesN.
  ///
  /// In en, this message translates to:
  /// **'All pages (1–{count})'**
  String translateAllPagesN(int count);

  /// No description provided for @translateCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get translateCustomRange;

  /// No description provided for @translateKeepLayout.
  ///
  /// In en, this message translates to:
  /// **'Preserve exact layout'**
  String get translateKeepLayout;

  /// No description provided for @translateBilingual.
  ///
  /// In en, this message translates to:
  /// **'Bilingual dual-column output'**
  String get translateBilingual;

  /// No description provided for @translateBilingualSub.
  ///
  /// In en, this message translates to:
  /// **'The saved PDF puts each original paragraph next to its translation'**
  String get translateBilingualSub;

  /// No description provided for @translateLock.
  ///
  /// In en, this message translates to:
  /// **'Glossary & entity lock'**
  String get translateLock;

  /// No description provided for @translateLockSub.
  ///
  /// In en, this message translates to:
  /// **'Emails, links, amounts and the terms below are kept exactly as written'**
  String get translateLockSub;

  /// No description provided for @translateGlossaryHint.
  ///
  /// In en, this message translates to:
  /// **'Brand names, people… (comma-separated)'**
  String get translateGlossaryHint;

  /// No description provided for @translateLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get translateLivePreview;

  /// No description provided for @translateSourceParagraph.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get translateSourceParagraph;

  /// No description provided for @translateWords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String translateWords(int count);

  /// No description provided for @translateListenSource.
  ///
  /// In en, this message translates to:
  /// **'Listen to the original'**
  String get translateListenSource;

  /// No description provided for @translateListenTranslation.
  ///
  /// In en, this message translates to:
  /// **'Listen to the translation'**
  String get translateListenTranslation;

  /// No description provided for @translatePreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Preview to translate this page only.'**
  String get translatePreviewHint;

  /// No description provided for @translateAcrossSub.
  ///
  /// In en, this message translates to:
  /// **'Questions answered across several documents'**
  String get translateAcrossSub;

  /// No description provided for @translateAddPdf.
  ///
  /// In en, this message translates to:
  /// **'Add PDF'**
  String get translateAddPdf;

  /// No description provided for @translateQueries.
  ///
  /// In en, this message translates to:
  /// **'One-tap questions'**
  String get translateQueries;

  /// No description provided for @translateConflictsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add another PDF, then compare obligations, amounts and deadlines} other{Compares obligations, amounts and deadlines across {count} documents}}'**
  String translateConflictsSub(int count);

  /// No description provided for @aiKeyConflicts.
  ///
  /// In en, this message translates to:
  /// **'Summarize the conflict points between these documents'**
  String get aiKeyConflicts;

  /// No description provided for @extractImagesReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get extractImagesReady;

  /// No description provided for @extractImagesStatFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get extractImagesStatFound;

  /// No description provided for @extractImagesStatVolume.
  ///
  /// In en, this message translates to:
  /// **'Total size'**
  String get extractImagesStatVolume;

  /// No description provided for @extractImagesStatQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get extractImagesStatQuality;

  /// No description provided for @extractImagesAssets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}}'**
  String extractImagesAssets(int count);

  /// No description provided for @extractImagesHighRes.
  ///
  /// In en, this message translates to:
  /// **'High-res'**
  String get extractImagesHighRes;

  /// No description provided for @extractImagesStandardRes.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get extractImagesStandardRes;

  /// No description provided for @extractImagesLowRes.
  ///
  /// In en, this message translates to:
  /// **'Low-res'**
  String get extractImagesLowRes;

  /// No description provided for @extractImagesAll.
  ///
  /// In en, this message translates to:
  /// **'All formats ({count})'**
  String extractImagesAll(int count);

  /// No description provided for @extractImagesPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos · JPG ({count})'**
  String extractImagesPhotos(int count);

  /// No description provided for @extractImagesGraphics.
  ///
  /// In en, this message translates to:
  /// **'Graphics · PNG ({count})'**
  String extractImagesGraphics(int count);

  /// No description provided for @extractImagesLarge.
  ///
  /// In en, this message translates to:
  /// **'Large ≥ 1 MP ({count})'**
  String extractImagesLarge(int count);

  /// No description provided for @extractImagesPreviewAll.
  ///
  /// In en, this message translates to:
  /// **'Preview all'**
  String get extractImagesPreviewAll;

  /// No description provided for @extractImagesLossless.
  ///
  /// In en, this message translates to:
  /// **'Lossless quality'**
  String get extractImagesLossless;

  /// No description provided for @extractImagesReencoded.
  ///
  /// In en, this message translates to:
  /// **'Re-encoded as JPG'**
  String get extractImagesReencoded;

  /// No description provided for @extractImagesAllPng.
  ///
  /// In en, this message translates to:
  /// **'All PNG'**
  String get extractImagesAllPng;

  /// No description provided for @extractImagesAllJpg.
  ///
  /// In en, this message translates to:
  /// **'All JPG'**
  String get extractImagesAllJpg;

  /// No description provided for @extractImagesPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get extractImagesPackaging;

  /// No description provided for @extractImagesZip.
  ///
  /// In en, this message translates to:
  /// **'Single ZIP archive'**
  String get extractImagesZip;

  /// No description provided for @extractImagesZipSub.
  ///
  /// In en, this message translates to:
  /// **'One file, easy to share or send to a cloud drive'**
  String get extractImagesZipSub;

  /// No description provided for @extractImagesSeparate.
  ///
  /// In en, this message translates to:
  /// **'Separate image files'**
  String get extractImagesSeparate;

  /// No description provided for @extractImagesSeparateSub.
  ///
  /// In en, this message translates to:
  /// **'Each image saved on its own in your library and save folder'**
  String get extractImagesSeparateSub;

  /// No description provided for @designApplyWatermark.
  ///
  /// In en, this message translates to:
  /// **'Apply watermark'**
  String get designApplyWatermark;

  /// No description provided for @designApplyNumbers.
  ///
  /// In en, this message translates to:
  /// **'Apply numbers'**
  String get designApplyNumbers;

  /// No description provided for @designBurnIn.
  ///
  /// In en, this message translates to:
  /// **'Burn in & save'**
  String get designBurnIn;

  /// No description provided for @designPreviewAll.
  ///
  /// In en, this message translates to:
  /// **'Preview all'**
  String get designPreviewAll;

  /// No description provided for @designNotInScope.
  ///
  /// In en, this message translates to:
  /// **'Not in scope'**
  String get designNotInScope;

  /// No description provided for @designThisPage.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get designThisPage;

  /// No description provided for @designPagesThrough.
  ///
  /// In en, this message translates to:
  /// **'Pages 1 through {count}'**
  String designPagesThrough(int count);

  /// No description provided for @designStartsAtTwo.
  ///
  /// In en, this message translates to:
  /// **'Starts at page 2'**
  String get designStartsAtTwo;

  /// No description provided for @designFirstOnlySub.
  ///
  /// In en, this message translates to:
  /// **'The title page only'**
  String get designFirstOnlySub;

  /// No description provided for @designRangeExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1-4, 8, 12-18'**
  String get designRangeExample;

  /// No description provided for @designWatermarkType.
  ///
  /// In en, this message translates to:
  /// **'Watermark type'**
  String get designWatermarkType;

  /// No description provided for @designTextStamp.
  ///
  /// In en, this message translates to:
  /// **'Text stamp'**
  String get designTextStamp;

  /// No description provided for @designLogoImage.
  ///
  /// In en, this message translates to:
  /// **'Logo / image'**
  String get designLogoImage;

  /// No description provided for @designScale.
  ///
  /// In en, this message translates to:
  /// **'Scale & coverage'**
  String get designScale;

  /// No description provided for @designWatermarkContent.
  ///
  /// In en, this message translates to:
  /// **'Watermark content'**
  String get designWatermarkContent;

  /// No description provided for @designCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get designCustom;

  /// No description provided for @designAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & geometry'**
  String get designAppearance;

  /// No description provided for @designLiveSynced.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get designLiveSynced;

  /// No description provided for @designPalette.
  ///
  /// In en, this message translates to:
  /// **'Palette accent'**
  String get designPalette;

  /// No description provided for @designOpacityDensity.
  ///
  /// In en, this message translates to:
  /// **'Opacity density'**
  String get designOpacityDensity;

  /// No description provided for @designDiagonal45.
  ///
  /// In en, this message translates to:
  /// **'Diagonal (45°)'**
  String get designDiagonal45;

  /// No description provided for @designHorizontal0.
  ///
  /// In en, this message translates to:
  /// **'Horizontal (0°)'**
  String get designHorizontal0;

  /// No description provided for @designTiledMatrix.
  ///
  /// In en, this message translates to:
  /// **'Tiled matrix'**
  String get designTiledMatrix;

  /// No description provided for @designUnderlay.
  ///
  /// In en, this message translates to:
  /// **'Behind text (multiply)'**
  String get designUnderlay;

  /// No description provided for @designUnderlaySub.
  ///
  /// In en, this message translates to:
  /// **'Blends into the page so text under it stays fully dark and readable'**
  String get designUnderlaySub;

  /// No description provided for @designApplicationScope.
  ///
  /// In en, this message translates to:
  /// **'Page application scope'**
  String get designApplicationScope;

  /// No description provided for @designVectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Vector text, not pixels'**
  String get designVectorTitle;

  /// No description provided for @designVectorBody.
  ///
  /// In en, this message translates to:
  /// **'The watermark is drawn into the PDF as text, so it stays sharp at any zoom and print size. The original content is not modified.'**
  String get designVectorBody;

  /// No description provided for @designLandscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get designLandscape;

  /// No description provided for @designPortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get designPortrait;

  /// No description provided for @posMiddleLeft.
  ///
  /// In en, this message translates to:
  /// **'Middle left'**
  String get posMiddleLeft;

  /// No description provided for @posMiddleRight.
  ///
  /// In en, this message translates to:
  /// **'Middle right'**
  String get posMiddleRight;

  /// No description provided for @commonDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get commonDecrease;

  /// No description provided for @commonIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get commonIncrease;

  /// No description provided for @designActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get designActive;

  /// No description provided for @designReset.
  ///
  /// In en, this message translates to:
  /// **'Reset numbering settings'**
  String get designReset;

  /// No description provided for @designNumberingScope.
  ///
  /// In en, this message translates to:
  /// **'Numbering scope'**
  String get designNumberingScope;

  /// No description provided for @designPositionAlign.
  ///
  /// In en, this message translates to:
  /// **'Position & alignment'**
  String get designPositionAlign;

  /// No description provided for @designPositionAlignSub.
  ///
  /// In en, this message translates to:
  /// **'Tap a spot to pin the page number'**
  String get designPositionAlignSub;

  /// No description provided for @designMarginDistance.
  ///
  /// In en, this message translates to:
  /// **'Page margin distance'**
  String get designMarginDistance;

  /// No description provided for @designMarginTight.
  ///
  /// In en, this message translates to:
  /// **'5 mm (tight)'**
  String get designMarginTight;

  /// No description provided for @designMarginStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (15 mm)'**
  String get designMarginStandard;

  /// No description provided for @designMarginSpacious.
  ///
  /// In en, this message translates to:
  /// **'35 mm (spacious)'**
  String get designMarginSpacious;

  /// No description provided for @designFormatStyle.
  ///
  /// In en, this message translates to:
  /// **'Format & style'**
  String get designFormatStyle;

  /// No description provided for @designFormatStyleSub.
  ///
  /// In en, this message translates to:
  /// **'Number pattern and typography'**
  String get designFormatStyleSub;

  /// No description provided for @designNumberFormat.
  ///
  /// In en, this message translates to:
  /// **'Number format'**
  String get designNumberFormat;

  /// No description provided for @designRoman.
  ///
  /// In en, this message translates to:
  /// **'I, II, III (Roman)'**
  String get designRoman;

  /// No description provided for @designCustomFormat.
  ///
  /// In en, this message translates to:
  /// **'Custom: REF-1…'**
  String get designCustomFormat;

  /// No description provided for @designCustomFormatHelp.
  ///
  /// In en, this message translates to:
  /// **'{n} is the number, {total} the last number'**
  String designCustomFormatHelp(String n, String total);

  /// No description provided for @designStartFrom.
  ///
  /// In en, this message translates to:
  /// **'Start numbering from'**
  String get designStartFrom;

  /// No description provided for @designStartFromSub.
  ///
  /// In en, this message translates to:
  /// **'Counts up across the chosen pages'**
  String get designStartFromSub;

  /// No description provided for @designFontInter.
  ///
  /// In en, this message translates to:
  /// **'Inter (modern)'**
  String get designFontInter;

  /// No description provided for @designFontTimes.
  ///
  /// In en, this message translates to:
  /// **'Times (formal)'**
  String get designFontTimes;

  /// No description provided for @designFontCourier.
  ///
  /// In en, this message translates to:
  /// **'Courier (technical mono)'**
  String get designFontCourier;

  /// No description provided for @designSizePt.
  ///
  /// In en, this message translates to:
  /// **'Size (pt)'**
  String get designSizePt;

  /// No description provided for @designInk.
  ///
  /// In en, this message translates to:
  /// **'Ink color & tint'**
  String get designInk;

  /// No description provided for @designLiveSample.
  ///
  /// In en, this message translates to:
  /// **'Live sheet sample'**
  String get designLiveSample;

  /// No description provided for @designNumbersSafeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your text stays searchable'**
  String get designNumbersSafeTitle;

  /// No description provided for @designNumbersSafe.
  ///
  /// In en, this message translates to:
  /// **'Numbers are added on top; the original vector text of the PDF is untouched.'**
  String get designNumbersSafe;

  /// No description provided for @designExistingNumbers.
  ///
  /// In en, this message translates to:
  /// **'Page numbers added with PDF NOVA'**
  String get designExistingNumbers;

  /// No description provided for @designExistingNumbersSub.
  ///
  /// In en, this message translates to:
  /// **'Change them below; applying replaces them.'**
  String get designExistingNumbersSub;

  /// No description provided for @designForeignNumbers.
  ///
  /// In en, this message translates to:
  /// **'This PDF already seems to have page numbers. They stay as they are.'**
  String get designForeignNumbers;

  /// No description provided for @designChoosePage.
  ///
  /// In en, this message translates to:
  /// **'Choose the page'**
  String get designChoosePage;

  /// No description provided for @designDragStamp.
  ///
  /// In en, this message translates to:
  /// **'Drag the stamp on the page to place it'**
  String get designDragStamp;

  /// No description provided for @designAuditStamps.
  ///
  /// In en, this message translates to:
  /// **'Audit stamps'**
  String get designAuditStamps;

  /// No description provided for @designLetterheadFrame.
  ///
  /// In en, this message translates to:
  /// **'Letterhead & frame'**
  String get designLetterheadFrame;

  /// No description provided for @designStampsAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String designStampsAll(int count);

  /// No description provided for @designStampsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status & approvals'**
  String get designStampsStatus;

  /// No description provided for @designStampsLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal & security'**
  String get designStampsLegal;

  /// No description provided for @designStampsFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial'**
  String get designStampsFinancial;

  /// No description provided for @designStampsCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get designStampsCustom;

  /// No description provided for @designNewStampTile.
  ///
  /// In en, this message translates to:
  /// **'New stamp'**
  String get designNewStampTile;

  /// No description provided for @designStampProperties.
  ///
  /// In en, this message translates to:
  /// **'Stamp properties'**
  String get designStampProperties;

  /// No description provided for @designVectorStamp.
  ///
  /// In en, this message translates to:
  /// **'Vector stamp'**
  String get designVectorStamp;

  /// No description provided for @designDynamicDate.
  ///
  /// In en, this message translates to:
  /// **'Today\'s date'**
  String get designDynamicDate;

  /// No description provided for @designDateIso.
  ///
  /// In en, this message translates to:
  /// **'ISO (2026-10-26)'**
  String get designDateIso;

  /// No description provided for @designDateLocal.
  ///
  /// In en, this message translates to:
  /// **'Local format'**
  String get designDateLocal;

  /// No description provided for @designVerificationId.
  ///
  /// In en, this message translates to:
  /// **'Verification ID'**
  String get designVerificationId;

  /// No description provided for @designVerificationIdHelp.
  ///
  /// In en, this message translates to:
  /// **'Printed under the stamp text, e.g. a file or case number'**
  String get designVerificationIdHelp;

  /// No description provided for @designInkDensity.
  ///
  /// In en, this message translates to:
  /// **'Ink density'**
  String get designInkDensity;

  /// No description provided for @designHandTilt.
  ///
  /// In en, this message translates to:
  /// **'Hand tilt'**
  String get designHandTilt;

  /// No description provided for @designSnapTo.
  ///
  /// In en, this message translates to:
  /// **'Snap to'**
  String get designSnapTo;

  /// No description provided for @letterheadPreset.
  ///
  /// In en, this message translates to:
  /// **'Letterhead preset'**
  String get letterheadPreset;

  /// No description provided for @letterheadAppliedAll.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get letterheadAppliedAll;

  /// No description provided for @letterheadAppliedFirst.
  ///
  /// In en, this message translates to:
  /// **'First page'**
  String get letterheadAppliedFirst;

  /// No description provided for @letterheadHeader.
  ///
  /// In en, this message translates to:
  /// **'Corporate header'**
  String get letterheadHeader;

  /// No description provided for @letterheadHeaderSub.
  ///
  /// In en, this message translates to:
  /// **'Colour band, your organisation name and a rule'**
  String get letterheadHeaderSub;

  /// No description provided for @letterheadOrgHint.
  ///
  /// In en, this message translates to:
  /// **'Organisation name'**
  String get letterheadOrgHint;

  /// No description provided for @letterheadTaglineHint.
  ///
  /// In en, this message translates to:
  /// **'Address, registration no. or tagline (optional)'**
  String get letterheadTaglineHint;

  /// No description provided for @letterheadFrame.
  ///
  /// In en, this message translates to:
  /// **'Geometric frame'**
  String get letterheadFrame;

  /// No description provided for @letterheadFrameSub.
  ///
  /// In en, this message translates to:
  /// **'Double-line border with corner marks'**
  String get letterheadFrameSub;

  /// No description provided for @letterheadWatermark.
  ///
  /// In en, this message translates to:
  /// **'Diagonal security watermark'**
  String get letterheadWatermark;

  /// No description provided for @letterheadWatermarkSub.
  ///
  /// In en, this message translates to:
  /// **'Opens the watermark tool'**
  String get letterheadWatermarkSub;

  /// No description provided for @studyExportDeck.
  ///
  /// In en, this message translates to:
  /// **'Export study deck (Anki / PDF)'**
  String get studyExportDeck;

  /// No description provided for @studyAiReady.
  ///
  /// In en, this message translates to:
  /// **'AI ready'**
  String get studyAiReady;

  /// No description provided for @studyPracticeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Practice quiz'**
  String get studyPracticeQuiz;

  /// No description provided for @studySmartNotes.
  ///
  /// In en, this message translates to:
  /// **'Smart notes'**
  String get studySmartNotes;

  /// No description provided for @studyGenerating.
  ///
  /// In en, this message translates to:
  /// **'Making {kind}…'**
  String studyGenerating(String kind);

  /// No description provided for @studyNewSet.
  ///
  /// In en, this message translates to:
  /// **'New set'**
  String get studyNewSet;

  /// No description provided for @studyStartHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a mode, then tap Generate. Every card and question links to the page it came from.'**
  String get studyStartHint;

  /// No description provided for @studyKeyTopics.
  ///
  /// In en, this message translates to:
  /// **'Key topics in this PDF'**
  String get studyKeyTopics;

  /// No description provided for @studyTopicsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 section} other{{count} sections}}'**
  String studyTopicsCount(int count);

  /// No description provided for @studyExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam simulation & practice quiz'**
  String get studyExamTitle;

  /// No description provided for @studyExamSub.
  ///
  /// In en, this message translates to:
  /// **'Questions sampled from {scope}'**
  String studyExamSub(String scope);

  /// No description provided for @studyMcq.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice (MCQ)'**
  String get studyMcq;

  /// No description provided for @studyQuestionsN.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String studyQuestionsN(int count);

  /// No description provided for @studyMockTest.
  ///
  /// In en, this message translates to:
  /// **'Generate {count}-question mock test'**
  String studyMockTest(int count);

  /// No description provided for @studyMoreModes.
  ///
  /// In en, this message translates to:
  /// **'All study modes & scope'**
  String get studyMoreModes;

  /// No description provided for @studyProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress:'**
  String get studyProgress;

  /// No description provided for @studyCardOf.
  ///
  /// In en, this message translates to:
  /// **'Card {n} of {total}'**
  String studyCardOf(int n, int total);

  /// No description provided for @studyDeckDone.
  ///
  /// In en, this message translates to:
  /// **'Deck complete'**
  String get studyDeckDone;

  /// No description provided for @studyReviewAgainAll.
  ///
  /// In en, this message translates to:
  /// **'Go through the deck again'**
  String get studyReviewAgainAll;

  /// No description provided for @studyFromPage.
  ///
  /// In en, this message translates to:
  /// **'From page {page}'**
  String studyFromPage(int page);

  /// No description provided for @studyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get studyQuestion;

  /// No description provided for @studyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get studyAnswer;

  /// No description provided for @studyHardSub.
  ///
  /// In en, this message translates to:
  /// **'Again in 3 cards'**
  String get studyHardSub;

  /// No description provided for @studyGoodSub.
  ///
  /// In en, this message translates to:
  /// **'Again at the end'**
  String get studyGoodSub;

  /// No description provided for @studyMasteredSub.
  ///
  /// In en, this message translates to:
  /// **'Out of this session'**
  String get studyMasteredSub;

  /// No description provided for @convertPng.
  ///
  /// In en, this message translates to:
  /// **'PNG images'**
  String get convertPng;

  /// No description provided for @convertPngSub.
  ///
  /// In en, this message translates to:
  /// **'Lossless, one picture per page'**
  String get convertPngSub;

  /// No description provided for @convertJpeg.
  ///
  /// In en, this message translates to:
  /// **'JPEG gallery'**
  String get convertJpeg;

  /// No description provided for @convertJpegSub.
  ///
  /// In en, this message translates to:
  /// **'Compressed, photo-friendly pages'**
  String get convertJpegSub;

  /// No description provided for @convertPlainText.
  ///
  /// In en, this message translates to:
  /// **'Plain text (.txt)'**
  String get convertPlainText;

  /// No description provided for @convertContinueTo.
  ///
  /// In en, this message translates to:
  /// **'Continue: {target}'**
  String convertContinueTo(String target);

  /// No description provided for @convertTo.
  ///
  /// In en, this message translates to:
  /// **'Convert to {target}'**
  String convertTo(String target);

  /// No description provided for @convertPdfVersion.
  ///
  /// In en, this message translates to:
  /// **'PDF {version}'**
  String convertPdfVersion(String version);

  /// No description provided for @convertReadable.
  ///
  /// In en, this message translates to:
  /// **'Opens fine'**
  String get convertReadable;

  /// No description provided for @convertChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get convertChoose;

  /// No description provided for @convertChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get convertChange;

  /// No description provided for @convertOnDeviceEngine.
  ///
  /// In en, this message translates to:
  /// **'100% on-device'**
  String get convertOnDeviceEngine;

  /// No description provided for @convertEditable.
  ///
  /// In en, this message translates to:
  /// **'Editable output'**
  String get convertEditable;

  /// No description provided for @convertOcrBadge.
  ///
  /// In en, this message translates to:
  /// **'OCR for scans'**
  String get convertOcrBadge;

  /// No description provided for @convertImagesSection.
  ///
  /// In en, this message translates to:
  /// **'Images & graphics'**
  String get convertImagesSection;

  /// No description provided for @convertRasterize.
  ///
  /// In en, this message translates to:
  /// **'Page rasterization'**
  String get convertRasterize;

  /// No description provided for @convertArchival.
  ///
  /// In en, this message translates to:
  /// **'Archival & plain text'**
  String get convertArchival;

  /// No description provided for @convertComplianceData.
  ///
  /// In en, this message translates to:
  /// **'Compliance & data'**
  String get convertComplianceData;

  /// No description provided for @convertPagesDetected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String convertPagesDetected(int count);

  /// No description provided for @convertEngineConfig.
  ///
  /// In en, this message translates to:
  /// **'Engine configuration'**
  String get convertEngineConfig;

  /// No description provided for @convertOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR for scanned pages'**
  String get convertOcr;

  /// No description provided for @convertOcrSub.
  ///
  /// In en, this message translates to:
  /// **'Pages without a text layer are read on-device so their text stays editable; off, they become pictures'**
  String get convertOcrSub;

  /// No description provided for @convertOnDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Converted on this phone'**
  String get convertOnDeviceTitle;

  /// No description provided for @repairCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get repairCritical;

  /// No description provided for @repairIssueHeader.
  ///
  /// In en, this message translates to:
  /// **'Damaged header'**
  String get repairIssueHeader;

  /// No description provided for @repairIssueEof.
  ///
  /// In en, this message translates to:
  /// **'Truncated end'**
  String get repairIssueEof;

  /// No description provided for @repairIssueOpen.
  ///
  /// In en, this message translates to:
  /// **'Page tree unreadable'**
  String get repairIssueOpen;

  /// No description provided for @repairIssueXref.
  ///
  /// In en, this message translates to:
  /// **'Cross-reference table broken'**
  String get repairIssueXref;

  /// No description provided for @repairChecksPassed.
  ///
  /// In en, this message translates to:
  /// **'{passed} of {total} checks OK'**
  String repairChecksPassed(int passed, int total);

  /// No description provided for @repairViability.
  ///
  /// In en, this message translates to:
  /// **'Reconstruction viability'**
  String get repairViability;

  /// No description provided for @repairViabilityPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page recoverable} other{{count} pages recoverable}}'**
  String repairViabilityPages(int count);

  /// No description provided for @repairViabilityNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to rebuild from'**
  String get repairViabilityNone;

  /// No description provided for @repairFactVectors.
  ///
  /// In en, this message translates to:
  /// **'Keeps vectors & images'**
  String get repairFactVectors;

  /// No description provided for @repairFactText.
  ///
  /// In en, this message translates to:
  /// **'Text stays selectable'**
  String get repairFactText;

  /// No description provided for @repairFactImages.
  ///
  /// In en, this message translates to:
  /// **'Pages as pictures'**
  String get repairFactImages;

  /// No description provided for @repairFactTextOnly.
  ///
  /// In en, this message translates to:
  /// **'Plain text PDF'**
  String get repairFactTextOnly;

  /// No description provided for @repairSalvage.
  ///
  /// In en, this message translates to:
  /// **'Advanced salvage rules'**
  String get repairSalvage;

  /// No description provided for @repairFallback.
  ///
  /// In en, this message translates to:
  /// **'Fallback page rasterization'**
  String get repairFallback;

  /// No description provided for @repairFallbackSub.
  ///
  /// In en, this message translates to:
  /// **'If the structure rebuild fails, pages are redrawn as pictures instead'**
  String get repairFallbackSub;

  /// No description provided for @repairStripMeta.
  ///
  /// In en, this message translates to:
  /// **'Strip broken metadata'**
  String get repairStripMeta;

  /// No description provided for @repairStripMetaSub.
  ///
  /// In en, this message translates to:
  /// **'Removes the document properties, which can crash some viewers'**
  String get repairStripMetaSub;

  /// No description provided for @repairBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Regenerate bookmarks'**
  String get repairBookmarks;

  /// No description provided for @repairBookmarksSub.
  ///
  /// In en, this message translates to:
  /// **'Builds an outline from the headings found in the text'**
  String get repairBookmarksSub;

  /// No description provided for @repairPreview.
  ///
  /// In en, this message translates to:
  /// **'Pages that render'**
  String get repairPreview;

  /// No description provided for @repairPagesRender.
  ///
  /// In en, this message translates to:
  /// **'Rendered on device'**
  String get repairPagesRender;

  /// No description provided for @repairPageRenders.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String repairPageRenders(int page);

  /// No description provided for @repairLocalShort.
  ///
  /// In en, this message translates to:
  /// **'On this device • nothing uploaded'**
  String get repairLocalShort;

  /// No description provided for @webConvertSave.
  ///
  /// In en, this message translates to:
  /// **'Convert & save as PDF'**
  String get webConvertSave;

  /// No description provided for @webEngine.
  ///
  /// In en, this message translates to:
  /// **'Print engine ready (on this phone)'**
  String get webEngine;

  /// No description provided for @webHttps.
  ///
  /// In en, this message translates to:
  /// **'HTTPS fetch'**
  String get webHttps;

  /// No description provided for @webLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get webLoading;

  /// No description provided for @webLoaded.
  ///
  /// In en, this message translates to:
  /// **'Loaded • {seconds} s'**
  String webLoaded(String seconds);

  /// No description provided for @webHint.
  ///
  /// In en, this message translates to:
  /// **'Enter or paste a web address'**
  String get webHint;

  /// No description provided for @webLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get webLivePreview;

  /// No description provided for @webPreviewStale.
  ///
  /// In en, this message translates to:
  /// **'Options changed: tap Preview again'**
  String get webPreviewStale;

  /// No description provided for @webGuides.
  ///
  /// In en, this message translates to:
  /// **'Show print margin guides'**
  String get webGuides;

  /// No description provided for @webGuidesSub.
  ///
  /// In en, this message translates to:
  /// **'Draws the page margins on the preview only'**
  String get webGuidesSub;

  /// No description provided for @webCaptureMode.
  ///
  /// In en, this message translates to:
  /// **'Capture mode'**
  String get webCaptureMode;

  /// No description provided for @webReader.
  ///
  /// In en, this message translates to:
  /// **'Clean reader'**
  String get webReader;

  /// No description provided for @webReaderSub.
  ///
  /// In en, this message translates to:
  /// **'Article only, no menus or ads'**
  String get webReaderSub;

  /// No description provided for @webExact.
  ///
  /// In en, this message translates to:
  /// **'Exact web page'**
  String get webExact;

  /// No description provided for @webExactSub.
  ///
  /// In en, this message translates to:
  /// **'As the site prints it'**
  String get webExactSub;

  /// No description provided for @webCleansing.
  ///
  /// In en, this message translates to:
  /// **'Clean-up'**
  String get webCleansing;

  /// No description provided for @webBanners.
  ///
  /// In en, this message translates to:
  /// **'Hide cookie & consent banners'**
  String get webBanners;

  /// No description provided for @webBannersSub.
  ///
  /// In en, this message translates to:
  /// **'Hidden in the PDF only; nothing is accepted for you'**
  String get webBannersSub;

  /// No description provided for @webLight.
  ///
  /// In en, this message translates to:
  /// **'Print in light colours'**
  String get webLight;

  /// No description provided for @webLightSub.
  ///
  /// In en, this message translates to:
  /// **'White background even on dark-themed sites'**
  String get webLightSub;

  /// No description provided for @webExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand accordions & tabs'**
  String get webExpand;

  /// No description provided for @webExpandSub.
  ///
  /// In en, this message translates to:
  /// **'Opens collapsed sections so their text is printed'**
  String get webExpandSub;

  /// No description provided for @webIso.
  ///
  /// In en, this message translates to:
  /// **'ISO 216 / US'**
  String get webIso;

  /// No description provided for @webMarginWidth.
  ///
  /// In en, this message translates to:
  /// **'Margin width'**
  String get webMarginWidth;

  /// No description provided for @webMarginNarrow.
  ///
  /// In en, this message translates to:
  /// **'Narrow (6 mm)'**
  String get webMarginNarrow;

  /// No description provided for @webMarginNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal (13 mm)'**
  String get webMarginNormal;

  /// No description provided for @webMarginNone.
  ///
  /// In en, this message translates to:
  /// **'None (0 mm)'**
  String get webMarginNone;

  /// No description provided for @formsTabFillComplete.
  ///
  /// In en, this message translates to:
  /// **'Fill & complete'**
  String get formsTabFillComplete;

  /// No description provided for @formsTabExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get formsTabExport;

  /// No description provided for @formsFlattenSave.
  ///
  /// In en, this message translates to:
  /// **'Flatten & save completed form'**
  String get formsFlattenSave;

  /// No description provided for @formsReset.
  ///
  /// In en, this message translates to:
  /// **'Clear my entries'**
  String get formsReset;

  /// No description provided for @formsProgress.
  ///
  /// In en, this message translates to:
  /// **'Completion progress'**
  String get formsProgress;

  /// No description provided for @formsProgressValue.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} fields ({percent}%)'**
  String formsProgressValue(int done, int total, int percent);

  /// No description provided for @formsValid.
  ///
  /// In en, this message translates to:
  /// **'Fillable'**
  String get formsValid;

  /// No description provided for @formsFilledPending.
  ///
  /// In en, this message translates to:
  /// **'{filled} filled • {pending} pending'**
  String formsFilledPending(int filled, int pending);

  /// No description provided for @formsExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export the form data'**
  String get formsExportTitle;

  /// No description provided for @formsExportSub.
  ///
  /// In en, this message translates to:
  /// **'The values as they are now (including your unsaved entries)'**
  String get formsExportSub;

  /// No description provided for @formsExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet (.csv)'**
  String get formsExportCsv;

  /// No description provided for @formsExportCsvSub.
  ///
  /// In en, this message translates to:
  /// **'Field, page and value per row'**
  String get formsExportCsvSub;

  /// No description provided for @formsExportJson.
  ///
  /// In en, this message translates to:
  /// **'Data file (.json)'**
  String get formsExportJson;

  /// No description provided for @formsExportJsonSub.
  ///
  /// In en, this message translates to:
  /// **'Field name → value, for other apps'**
  String get formsExportJsonSub;

  /// No description provided for @formsRemain.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field remains} other{{count} fields remain}}'**
  String formsRemain(int count);

  /// No description provided for @formsNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {field}'**
  String formsNext(String field);

  /// No description provided for @formsJump.
  ///
  /// In en, this message translates to:
  /// **'Jump'**
  String get formsJump;

  /// No description provided for @formsAutofill.
  ///
  /// In en, this message translates to:
  /// **'Autofill profile'**
  String get formsAutofill;

  /// No description provided for @formsOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get formsOnDevice;

  /// No description provided for @formsProfileEmpty.
  ///
  /// In en, this message translates to:
  /// **'No profile yet'**
  String get formsProfileEmpty;

  /// No description provided for @formsProfileEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Save your name, email, address… once to fill matching fields'**
  String get formsProfileEmptySub;

  /// No description provided for @formsProfileMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No empty field matches it} =1{Fills 1 empty field} other{Fills {count} empty fields}}'**
  String formsProfileMatches(int count);

  /// No description provided for @formsApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get formsApply;

  /// No description provided for @formsAutofilled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to fill} =1{1 field filled} other{{count} fields filled}}'**
  String formsAutofilled(int count);

  /// No description provided for @formsProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Autofill profile'**
  String get formsProfileTitle;

  /// No description provided for @formsProfileLocal.
  ///
  /// In en, this message translates to:
  /// **'Stored only on this phone. Only empty fields whose name matches are filled.'**
  String get formsProfileLocal;

  /// No description provided for @formsProfileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get formsProfileFullName;

  /// No description provided for @formsProfileFirst.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get formsProfileFirst;

  /// No description provided for @formsProfileLast.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get formsProfileLast;

  /// No description provided for @formsProfileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get formsProfileEmail;

  /// No description provided for @formsProfilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get formsProfilePhone;

  /// No description provided for @formsProfileCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get formsProfileCompany;

  /// No description provided for @formsProfileAddress.
  ///
  /// In en, this message translates to:
  /// **'Street address'**
  String get formsProfileAddress;

  /// No description provided for @formsProfileCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get formsProfileCity;

  /// No description provided for @formsProfilePostcode.
  ///
  /// In en, this message translates to:
  /// **'Postcode'**
  String get formsProfilePostcode;

  /// No description provided for @formsProfileCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get formsProfileCountry;

  /// No description provided for @formsEditable.
  ///
  /// In en, this message translates to:
  /// **'Editable field'**
  String get formsEditable;

  /// No description provided for @formsSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get formsSelected;

  /// No description provided for @formsToolbox.
  ///
  /// In en, this message translates to:
  /// **'Form builder toolbox'**
  String get formsToolbox;

  /// No description provided for @formsToolboxSub.
  ///
  /// In en, this message translates to:
  /// **'Opens the builder'**
  String get formsToolboxSub;

  /// No description provided for @formsAddText.
  ///
  /// In en, this message translates to:
  /// **'+ Text field'**
  String get formsAddText;

  /// No description provided for @formsAddCheckbox.
  ///
  /// In en, this message translates to:
  /// **'+ Checkbox'**
  String get formsAddCheckbox;

  /// No description provided for @formsAddSignature.
  ///
  /// In en, this message translates to:
  /// **'+ Signature line'**
  String get formsAddSignature;

  /// No description provided for @readSleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get readSleepTimer;

  /// No description provided for @readRemaining.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get readRemaining;

  /// No description provided for @readMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min'**
  String readMinutesShort(int minutes);

  /// No description provided for @readSyncView.
  ///
  /// In en, this message translates to:
  /// **'Live text view'**
  String get readSyncView;

  /// No description provided for @readPageView.
  ///
  /// In en, this message translates to:
  /// **'Page view'**
  String get readPageView;

  /// No description provided for @readTapToJump.
  ///
  /// In en, this message translates to:
  /// **'Tap to jump'**
  String get readTapToJump;

  /// No description provided for @readAutoScrollOn.
  ///
  /// In en, this message translates to:
  /// **'Auto-scroll: on'**
  String get readAutoScrollOn;

  /// No description provided for @readAutoScrollOff.
  ///
  /// In en, this message translates to:
  /// **'Auto-scroll: off'**
  String get readAutoScrollOff;

  /// No description provided for @readSentenceShort.
  ///
  /// In en, this message translates to:
  /// **'Sentence {n}'**
  String readSentenceShort(int n);

  /// No description provided for @readDeviceVoice.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s voice, offline'**
  String get readDeviceVoice;

  /// No description provided for @readSpeed.
  ///
  /// In en, this message translates to:
  /// **'Reading speed'**
  String get readSpeed;

  /// No description provided for @readPauseBetween.
  ///
  /// In en, this message translates to:
  /// **'Pause between sentences'**
  String get readPauseBetween;

  /// No description provided for @readEnhancements.
  ///
  /// In en, this message translates to:
  /// **'Listening options'**
  String get readEnhancements;

  /// No description provided for @readKeepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on'**
  String get readKeepAwake;

  /// No description provided for @readKeepAwakeSub.
  ///
  /// In en, this message translates to:
  /// **'The phone doesn’t lock while it reads'**
  String get readKeepAwakeSub;

  /// No description provided for @readSkipMargins.
  ///
  /// In en, this message translates to:
  /// **'Skip headers & footers'**
  String get readSkipMargins;

  /// No description provided for @readSkipMarginsSub.
  ///
  /// In en, this message translates to:
  /// **'Page numbers and short lines at the very top or bottom of the page are not read'**
  String get readSkipMarginsSub;

  /// No description provided for @readAutoScroll.
  ///
  /// In en, this message translates to:
  /// **'Follow the reading'**
  String get readAutoScroll;

  /// No description provided for @readAutoScrollSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps the sentence being read in view'**
  String get readAutoScrollSub;

  /// No description provided for @hfApplyTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Apply} =1{Apply to 1 page} other{Apply to {count} pages}}'**
  String hfApplyTo(int count);

  /// No description provided for @hfReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get hfReset;

  /// No description provided for @hfPreviewing.
  ///
  /// In en, this message translates to:
  /// **'Previewing page {page} of {total}'**
  String hfPreviewing(int page, int total);

  /// No description provided for @hfPg.
  ///
  /// In en, this message translates to:
  /// **'Pg {page}'**
  String hfPg(int page);

  /// No description provided for @hfLiveRender.
  ///
  /// In en, this message translates to:
  /// **'Live render'**
  String get hfLiveRender;

  /// No description provided for @hfMirrorsCaption.
  ///
  /// In en, this message translates to:
  /// **'Changes show at once on every selected page'**
  String get hfMirrorsCaption;

  /// No description provided for @hfHeaderSetup.
  ///
  /// In en, this message translates to:
  /// **'Header setup'**
  String get hfHeaderSetup;

  /// No description provided for @hfFooterSetup.
  ///
  /// In en, this message translates to:
  /// **'Footer setup'**
  String get hfFooterSetup;

  /// No description provided for @hfTokensRules.
  ///
  /// In en, this message translates to:
  /// **'Tokens & rules'**
  String get hfTokensRules;

  /// No description provided for @hfHeaderSlots.
  ///
  /// In en, this message translates to:
  /// **'3-zone header slots'**
  String get hfHeaderSlots;

  /// No description provided for @hfFooterSlots.
  ///
  /// In en, this message translates to:
  /// **'3-zone footer slots'**
  String get hfFooterSlots;

  /// No description provided for @hfSlotsSub.
  ///
  /// In en, this message translates to:
  /// **'Text and live values, left to right'**
  String get hfSlotsSub;

  /// No description provided for @hfAutoAlign.
  ///
  /// In en, this message translates to:
  /// **'Auto-align'**
  String get hfAutoAlign;

  /// No description provided for @hfLeftSlot.
  ///
  /// In en, this message translates to:
  /// **'Left slot'**
  String get hfLeftSlot;

  /// No description provided for @hfCenterSlot.
  ///
  /// In en, this message translates to:
  /// **'Center slot'**
  String get hfCenterSlot;

  /// No description provided for @hfRightSlot.
  ///
  /// In en, this message translates to:
  /// **'Right slot'**
  String get hfRightSlot;

  /// No description provided for @hfBlankSlot.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this slot'**
  String get hfBlankSlot;

  /// No description provided for @hfValue.
  ///
  /// In en, this message translates to:
  /// **'Value: {value}'**
  String hfValue(String value);

  /// No description provided for @hfDynamic.
  ///
  /// In en, this message translates to:
  /// **'Dynamic'**
  String get hfDynamic;

  /// No description provided for @hfLocalized.
  ///
  /// In en, this message translates to:
  /// **'Localized'**
  String get hfLocalized;

  /// No description provided for @hfTypography.
  ///
  /// In en, this message translates to:
  /// **'Typography & styling'**
  String get hfTypography;

  /// No description provided for @hfTypographySub.
  ///
  /// In en, this message translates to:
  /// **'Font, size, weight and rule'**
  String get hfTypographySub;

  /// No description provided for @hfTypeSize.
  ///
  /// In en, this message translates to:
  /// **'Type size'**
  String get hfTypeSize;

  /// No description provided for @hfWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get hfWeight;

  /// No description provided for @hfRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get hfRegular;

  /// No description provided for @hfInk.
  ///
  /// In en, this message translates to:
  /// **'Ink tone'**
  String get hfInk;

  /// No description provided for @hfTopMargin.
  ///
  /// In en, this message translates to:
  /// **'Top margin offset'**
  String get hfTopMargin;

  /// No description provided for @hfBottomMargin.
  ///
  /// In en, this message translates to:
  /// **'Bottom margin offset'**
  String get hfBottomMargin;

  /// No description provided for @hfTokens.
  ///
  /// In en, this message translates to:
  /// **'Live values'**
  String get hfTokens;

  /// No description provided for @hfTokensSub.
  ///
  /// In en, this message translates to:
  /// **'Tap one to add it to the selected text slot'**
  String get hfTokensSub;

  /// No description provided for @hfTokensHint.
  ///
  /// In en, this message translates to:
  /// **'Values are worked out for every page when the PDF is saved.'**
  String get hfTokensHint;

  /// No description provided for @hfDateFormatSub.
  ///
  /// In en, this message translates to:
  /// **'Used by the date slot and {date}'**
  String hfDateFormatSub(String date);

  /// No description provided for @hfScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Page scope & exceptions'**
  String get hfScopeTitle;

  /// No description provided for @hfScopeSub.
  ///
  /// In en, this message translates to:
  /// **'Where headers and footers are added'**
  String get hfScopeSub;

  /// No description provided for @hfAllPagesSub.
  ///
  /// In en, this message translates to:
  /// **'Off: choose a page range'**
  String get hfAllPagesSub;

  /// No description provided for @hfEffectiveScope.
  ///
  /// In en, this message translates to:
  /// **'Effective scope:'**
  String get hfEffectiveScope;

  /// No description provided for @hfScopePages.
  ///
  /// In en, this message translates to:
  /// **'Pages {pages} ({count} total)'**
  String hfScopePages(String pages, int count);

  /// No description provided for @hfScopeNone.
  ///
  /// In en, this message translates to:
  /// **'No pages'**
  String get hfScopeNone;

  /// No description provided for @ocrRun.
  ///
  /// In en, this message translates to:
  /// **'Run on-device OCR'**
  String get ocrRun;

  /// No description provided for @ocrTestPage.
  ///
  /// In en, this message translates to:
  /// **'Test page {page}'**
  String ocrTestPage(int page);

  /// No description provided for @ocrHasTextLayer.
  ///
  /// In en, this message translates to:
  /// **'Text layer found'**
  String get ocrHasTextLayer;

  /// No description provided for @ocrScanDetected.
  ///
  /// In en, this message translates to:
  /// **'Scanned page (no text)'**
  String get ocrScanDetected;

  /// No description provided for @ocrOnDeviceEngine.
  ///
  /// In en, this message translates to:
  /// **'100% on-device engine'**
  String get ocrOnDeviceEngine;

  /// No description provided for @ocrNoUpload.
  ///
  /// In en, this message translates to:
  /// **'Nothing is uploaded: recognition runs on this phone'**
  String get ocrNoUpload;

  /// No description provided for @ocrProfile.
  ///
  /// In en, this message translates to:
  /// **'Recognition profile'**
  String get ocrProfile;

  /// No description provided for @ocrAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Maximum accuracy'**
  String get ocrAccuracy;

  /// No description provided for @ocrAccuracySub.
  ///
  /// In en, this message translates to:
  /// **'Pages read at 400 DPI: small print and dense tables; slower'**
  String get ocrAccuracySub;

  /// No description provided for @ocrBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get ocrBalanced;

  /// No description provided for @ocrBalancedSub.
  ///
  /// In en, this message translates to:
  /// **'300 DPI: the best choice for most documents'**
  String get ocrBalancedSub;

  /// No description provided for @ocrSpeed.
  ///
  /// In en, this message translates to:
  /// **'Fast draft'**
  String get ocrSpeed;

  /// No description provided for @ocrSpeedSub.
  ///
  /// In en, this message translates to:
  /// **'200 DPI: plain text and large print; quickest'**
  String get ocrSpeedSub;

  /// No description provided for @ocrEnhance.
  ///
  /// In en, this message translates to:
  /// **'Contrast clean-up'**
  String get ocrEnhance;

  /// No description provided for @ocrEnhanceSub.
  ///
  /// In en, this message translates to:
  /// **'Greys and stretches faint or coloured scans before reading'**
  String get ocrEnhanceSub;

  /// No description provided for @ocrTextLayer.
  ///
  /// In en, this message translates to:
  /// **'Interactive text layer'**
  String get ocrTextLayer;

  /// No description provided for @ocrConfidence.
  ///
  /// In en, this message translates to:
  /// **'{percent}% confidence'**
  String ocrConfidence(int percent);

  /// No description provided for @ocrTestHint.
  ///
  /// In en, this message translates to:
  /// **'Tap “Test page” to see what the engine reads on this page before running the whole document.'**
  String get ocrTestHint;

  /// No description provided for @ocrCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get ocrCopyAll;

  /// No description provided for @ocrRawScan.
  ///
  /// In en, this message translates to:
  /// **'Original page'**
  String get ocrRawScan;

  /// No description provided for @ocrExtracted.
  ///
  /// In en, this message translates to:
  /// **'Extracted text'**
  String get ocrExtracted;

  /// No description provided for @ocrNothingRead.
  ///
  /// In en, this message translates to:
  /// **'No text was recognised on this page.'**
  String get ocrNothingRead;

  /// No description provided for @ocrOutput.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get ocrOutput;

  /// No description provided for @ocrEmbedLayer.
  ///
  /// In en, this message translates to:
  /// **'Embed invisible text layer'**
  String get ocrEmbedLayer;

  /// No description provided for @ocrExtractTxt.
  ///
  /// In en, this message translates to:
  /// **'Extract plain text (.txt)'**
  String get ocrExtractTxt;

  /// No description provided for @ocrCopyToo.
  ///
  /// In en, this message translates to:
  /// **'Also copy the text to the clipboard'**
  String get ocrCopyToo;

  /// No description provided for @p2iConvertTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Convert to {format} (1 page)} other{Convert to {format} ({count} pages)}}'**
  String p2iConvertTo(String format, int count);

  /// No description provided for @p2iOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Processed on this device • nothing uploaded'**
  String get p2iOnDevice;

  /// No description provided for @p2iReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to render'**
  String get p2iReady;

  /// No description provided for @p2iReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace file'**
  String get p2iReplace;

  /// No description provided for @p2iInspect.
  ///
  /// In en, this message translates to:
  /// **'Quick inspect'**
  String get p2iInspect;

  /// No description provided for @p2iPngTitle.
  ///
  /// In en, this message translates to:
  /// **'PNG (lossless)'**
  String get p2iPngTitle;

  /// No description provided for @p2iResolutionSub.
  ///
  /// In en, this message translates to:
  /// **'Clarity & file size'**
  String get p2iResolutionSub;

  /// No description provided for @p2iArchival.
  ///
  /// In en, this message translates to:
  /// **'Archival'**
  String get p2iArchival;

  /// No description provided for @p2iArchivalSub.
  ///
  /// In en, this message translates to:
  /// **'Maximum detail; very large files'**
  String get p2iArchivalSub;

  /// No description provided for @p2iFidelity.
  ///
  /// In en, this message translates to:
  /// **'JPG quality'**
  String get p2iFidelity;

  /// No description provided for @p2iSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller files'**
  String get p2iSmaller;

  /// No description provided for @p2iSharper.
  ///
  /// In en, this message translates to:
  /// **'Sharper'**
  String get p2iSharper;

  /// No description provided for @p2iColor.
  ///
  /// In en, this message translates to:
  /// **'Colour profile'**
  String get p2iColor;

  /// No description provided for @p2iGrayscale.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get p2iGrayscale;

  /// No description provided for @p2iZip.
  ///
  /// In en, this message translates to:
  /// **'Pack into one .zip'**
  String get p2iZip;

  /// No description provided for @p2iZipSub.
  ///
  /// In en, this message translates to:
  /// **'One file instead of an image per page, easy to send'**
  String get p2iZipSub;

  /// No description provided for @p2iAssetsOnly.
  ///
  /// In en, this message translates to:
  /// **'Extract embedded images only'**
  String get p2iAssetsOnly;

  /// No description provided for @p2iAssetsOnlySub.
  ///
  /// In en, this message translates to:
  /// **'The photos and logos inside the PDF, not whole pages'**
  String get p2iAssetsOnlySub;

  /// No description provided for @p2iSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all ({count})'**
  String p2iSelectAll(int count);

  /// No description provided for @p2iSelectedN.
  ///
  /// In en, this message translates to:
  /// **'Selected pages ({count})'**
  String p2iSelectedN(int count);

  /// No description provided for @p2iShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} pages'**
  String p2iShowAll(int count);

  /// No description provided for @readingMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min left'**
  String readingMinutesLeft(int minutes);

  /// No description provided for @readingCleanReflow.
  ///
  /// In en, this message translates to:
  /// **'Clean Reflow'**
  String get readingCleanReflow;

  /// No description provided for @readingOriginalPage.
  ///
  /// In en, this message translates to:
  /// **'Original Page'**
  String get readingOriginalPage;

  /// No description provided for @readingMargins.
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get readingMargins;

  /// No description provided for @readingPg.
  ///
  /// In en, this message translates to:
  /// **'Pg {page} / {total}'**
  String readingPg(int page, int total);

  /// No description provided for @studyCrossQa.
  ///
  /// In en, this message translates to:
  /// **'Cross-doc Q&A'**
  String get studyCrossQa;

  /// No description provided for @studyComparative.
  ///
  /// In en, this message translates to:
  /// **'Comparative'**
  String get studyComparative;

  /// No description provided for @studyExamQuiz.
  ///
  /// In en, this message translates to:
  /// **'Exam quiz'**
  String get studyExamQuiz;

  /// No description provided for @studyBundle.
  ///
  /// In en, this message translates to:
  /// **'Active study bundle'**
  String get studyBundle;

  /// No description provided for @studyDocLabel.
  ///
  /// In en, this message translates to:
  /// **'Doc {label}'**
  String studyDocLabel(String label);

  /// No description provided for @studyIndexed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% text'**
  String studyIndexed(int percent);

  /// No description provided for @studyBundleReady.
  ///
  /// In en, this message translates to:
  /// **'Read on this device: {count} passages, ready to cite'**
  String studyBundleReady(int count);

  /// No description provided for @zoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch with two fingers to zoom'**
  String get zoomHint;

  /// No description provided for @moreBelow.
  ///
  /// In en, this message translates to:
  /// **'More options below'**
  String get moreBelow;

  /// No description provided for @savedOk.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully'**
  String get savedOk;

  /// No description provided for @viewFile.
  ///
  /// In en, this message translates to:
  /// **'View file'**
  String get viewFile;

  /// No description provided for @unsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In en, this message translates to:
  /// **'Save your changes before you leave? Discarding keeps the original document as it is.'**
  String get unsavedBody;

  /// No description provided for @unsavedSave.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get unsavedSave;

  /// No description provided for @unsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes'**
  String get unsavedDiscard;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get searchClearHistory;

  /// No description provided for @searchRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {item} from history'**
  String searchRemoveItem(String item);

  /// No description provided for @vaultTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Vault Sync'**
  String get vaultTitle;

  /// No description provided for @vaultOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get vaultOff;

  /// No description provided for @vaultUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get vaultUpToDate;

  /// No description provided for @vaultSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get vaultSyncing;

  /// No description provided for @vaultOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get vaultOffline;

  /// No description provided for @vaultFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get vaultFailed;

  /// No description provided for @vaultRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from vault'**
  String get vaultRemoved;

  /// No description provided for @vaultLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync {time}'**
  String vaultLastSync(String time);

  /// No description provided for @vaultNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get vaultNever;

  /// No description provided for @vaultProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String vaultProgress(String done, String total);

  /// No description provided for @vaultPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to upload} other{{count} changes waiting to upload}}'**
  String vaultPending(int count);

  /// No description provided for @vaultConflicts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document was changed on two devices: both versions were kept} other{{count} documents were changed on two devices: both versions were kept}}'**
  String vaultConflicts(int count);

  /// No description provided for @vaultWhat1.
  ///
  /// In en, this message translates to:
  /// **'Keeps your documents, names, folders and tags the same on all your phones and tablets.'**
  String get vaultWhat1;

  /// No description provided for @vaultWhat2.
  ///
  /// In en, this message translates to:
  /// **'Everything is encrypted on this device (AES-256-GCM) before it is uploaded. The server only stores encrypted data.'**
  String get vaultWhat2;

  /// No description provided for @vaultWhat3.
  ///
  /// In en, this message translates to:
  /// **'Your vault code is the key: PDF NOVA can’t read your documents and can’t recover a lost code.'**
  String get vaultWhat3;

  /// No description provided for @vaultDeviceName.
  ///
  /// In en, this message translates to:
  /// **'Name of this device'**
  String get vaultDeviceName;

  /// No description provided for @vaultDeviceNameDefault.
  ///
  /// In en, this message translates to:
  /// **'My phone'**
  String get vaultDeviceNameDefault;

  /// No description provided for @vaultCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a vault on this device'**
  String get vaultCreate;

  /// No description provided for @vaultConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect to an existing vault'**
  String get vaultConnect;

  /// No description provided for @vaultCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Vault code'**
  String get vaultCodeLabel;

  /// No description provided for @vaultCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste or type the code shown on your other device'**
  String get vaultCodeHint;

  /// No description provided for @vaultCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code is incomplete or has a typo.'**
  String get vaultCodeInvalid;

  /// No description provided for @vaultCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'No vault matches this code.'**
  String get vaultCodeWrong;

  /// No description provided for @vaultConnectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get vaultConnectAction;

  /// No description provided for @vaultCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your vault code'**
  String get vaultCodeTitle;

  /// No description provided for @vaultCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Enter this code on your other device to connect it. Keep it somewhere safe: anyone with this code can open your vault, and it can’t be recovered if you lose it.'**
  String get vaultCodeBody;

  /// No description provided for @vaultCodeSaved.
  ///
  /// In en, this message translates to:
  /// **'I saved my vault code'**
  String get vaultCodeSaved;

  /// No description provided for @vaultCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get vaultCopyCode;

  /// No description provided for @vaultShowCode.
  ///
  /// In en, this message translates to:
  /// **'Show vault code'**
  String get vaultShowCode;

  /// No description provided for @vaultSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get vaultSyncNow;

  /// No description provided for @vaultUsage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}} · {size} of {max} used'**
  String vaultUsage(int count, String size, String max);

  /// No description provided for @vaultDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get vaultDevices;

  /// No description provided for @vaultThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get vaultThisDevice;

  /// No description provided for @vaultLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String vaultLastSeen(String time);

  /// No description provided for @vaultRemoveDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove device'**
  String get vaultRemoveDevice;

  /// No description provided for @vaultRemoveDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'{name} stops syncing. Its documents stay on it.'**
  String vaultRemoveDeviceBody(String name);

  /// No description provided for @vaultTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off on this device'**
  String get vaultTurnOff;

  /// No description provided for @vaultTurnOffBody.
  ///
  /// In en, this message translates to:
  /// **'This device leaves the vault. Your documents stay on this phone and in the vault.'**
  String get vaultTurnOffBody;

  /// No description provided for @vaultDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete vault from server'**
  String get vaultDelete;

  /// No description provided for @vaultDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Everything stored in the vault is deleted and every device stops syncing. Documents on your devices are kept.'**
  String get vaultDeleteBody;

  /// No description provided for @vaultConflictNote.
  ///
  /// In en, this message translates to:
  /// **'A document changed on two devices before they synced is kept twice: nothing is overwritten.'**
  String get vaultConflictNote;

  /// No description provided for @vaultNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Vault Sync needs the PDF NOVA server, which this build doesn’t have.'**
  String get vaultNotAvailable;

  /// No description provided for @vaultRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'This device was removed from the vault on another device. Set it up again to sync.'**
  String get vaultRemovedBody;

  /// No description provided for @vaultSetUpAgain.
  ///
  /// In en, this message translates to:
  /// **'Set up again'**
  String get vaultSetUpAgain;

  /// No description provided for @vaultErrorFull.
  ///
  /// In en, this message translates to:
  /// **'The vault is full.'**
  String get vaultErrorFull;

  /// No description provided for @vaultSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up Vault Sync'**
  String get vaultSetupTitle;

  /// No description provided for @infoWhat.
  ///
  /// In en, this message translates to:
  /// **'What it does'**
  String get infoWhat;

  /// No description provided for @infoStatus.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get infoStatus;

  /// No description provided for @infoRequired.
  ///
  /// In en, this message translates to:
  /// **'What is required'**
  String get infoRequired;

  /// No description provided for @cloudAiWhat1.
  ///
  /// In en, this message translates to:
  /// **'Summaries, answers, translation and study help from the AI.'**
  String get cloudAiWhat1;

  /// No description provided for @cloudAiWhat2.
  ///
  /// In en, this message translates to:
  /// **'Only the text needed for your request is sent, after you agree. Nothing is kept on the server.'**
  String get cloudAiWhat2;

  /// No description provided for @cloudAiReady.
  ///
  /// In en, this message translates to:
  /// **'Ready: cloud processing is on.'**
  String get cloudAiReady;

  /// No description provided for @cloudAiOfflineOn.
  ///
  /// In en, this message translates to:
  /// **'Paused: Offline mode is on, nothing is sent.'**
  String get cloudAiOfflineOn;

  /// No description provided for @cloudAiMissing.
  ///
  /// In en, this message translates to:
  /// **'Not available in this build: no PDF NOVA server is configured.'**
  String get cloudAiMissing;

  /// No description provided for @cloudAiNeeds.
  ///
  /// In en, this message translates to:
  /// **'An internet connection, and Cloud processing on (Offline mode off).'**
  String get cloudAiNeeds;

  /// No description provided for @toolCertSign.
  ///
  /// In en, this message translates to:
  /// **'Certificate Signature'**
  String get toolCertSign;

  /// No description provided for @toolCertSignSub.
  ///
  /// In en, this message translates to:
  /// **'Sign with your .p12 / .pfx certificate'**
  String get toolCertSignSub;

  /// No description provided for @certCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not set up} =1{1 certificate} other{{count} certificates}}'**
  String certCount(int count);

  /// No description provided for @certImport.
  ///
  /// In en, this message translates to:
  /// **'Import certificate (.p12 / .pfx)'**
  String get certImport;

  /// No description provided for @certPassword.
  ///
  /// In en, this message translates to:
  /// **'Certificate password'**
  String get certPassword;

  /// No description provided for @certPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong password, or this file isn’t a certificate.'**
  String get certPasswordWrong;

  /// No description provided for @certIssuedTo.
  ///
  /// In en, this message translates to:
  /// **'Issued to {name}'**
  String certIssuedTo(String name);

  /// No description provided for @certIssuedBy.
  ///
  /// In en, this message translates to:
  /// **'Issued by {name}'**
  String certIssuedBy(String name);

  /// No description provided for @certValidRange.
  ///
  /// In en, this message translates to:
  /// **'Valid {from} – {to}'**
  String certValidRange(String from, String to);

  /// No description provided for @certExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get certExpired;

  /// No description provided for @certDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete certificate'**
  String get certDelete;

  /// No description provided for @certDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The certificate is removed from PDF NOVA. PDFs already signed keep their signature.'**
  String get certDeleteBody;

  /// No description provided for @certSignAction.
  ///
  /// In en, this message translates to:
  /// **'Sign with certificate'**
  String get certSignAction;

  /// No description provided for @certReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get certReason;

  /// No description provided for @certLocation.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get certLocation;

  /// No description provided for @certVisible.
  ///
  /// In en, this message translates to:
  /// **'Show a signature box on the last page'**
  String get certVisible;

  /// No description provided for @certChoose.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get certChoose;

  /// No description provided for @certSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Digitally signed by {name}'**
  String certSignedBy(String name);

  /// No description provided for @certWhat1.
  ///
  /// In en, this message translates to:
  /// **'Proves who signed the PDF and shows whether it was changed afterwards (PAdES/CAdES, SHA-256).'**
  String get certWhat1;

  /// No description provided for @certWhat2.
  ///
  /// In en, this message translates to:
  /// **'Different from Sign PDF, which places a picture of your signature on the page.'**
  String get certWhat2;

  /// No description provided for @certNeeds.
  ///
  /// In en, this message translates to:
  /// **'A certificate file (.p12 or .pfx) from your organisation or a certificate authority, and its password. The password is asked each time you sign and is never stored.'**
  String get certNeeds;

  /// No description provided for @certStoredHere.
  ///
  /// In en, this message translates to:
  /// **'Imported certificates stay in PDF NOVA’s private storage on this device.'**
  String get certStoredHere;

  /// No description provided for @certNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No certificate imported yet.'**
  String get certNoneYet;

  /// No description provided for @translateEngineDevice.
  ///
  /// In en, this message translates to:
  /// **'On-device translation ready'**
  String get translateEngineDevice;

  /// No description provided for @translateStaysHere.
  ///
  /// In en, this message translates to:
  /// **'Stays on this phone'**
  String get translateStaysHere;

  /// No description provided for @translateModelReady.
  ///
  /// In en, this message translates to:
  /// **'{language}: model ready'**
  String translateModelReady(String language);

  /// No description provided for @translateModelMissing.
  ///
  /// In en, this message translates to:
  /// **'{language}: model not downloaded (about 30 MB)'**
  String translateModelMissing(String language);

  /// No description provided for @translateDownloadModels.
  ///
  /// In en, this message translates to:
  /// **'Download models'**
  String get translateDownloadModels;

  /// No description provided for @translateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the {language} model…'**
  String translateDownloading(String language);

  /// No description provided for @translateManageModels.
  ///
  /// In en, this message translates to:
  /// **'Manage language models'**
  String get translateManageModels;

  /// No description provided for @translateModelsBody.
  ///
  /// In en, this message translates to:
  /// **'Each model is about 30 MB. Downloaded models are reused and work without internet. English is built in.'**
  String get translateModelsBody;

  /// No description provided for @translateModelDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get translateModelDownloaded;

  /// No description provided for @translateModelNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get translateModelNotDownloaded;

  /// No description provided for @translateModelBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built in'**
  String get translateModelBuiltIn;

  /// No description provided for @translateModelFailed.
  ///
  /// In en, this message translates to:
  /// **'The model couldn’t be downloaded. Check your connection and try again.'**
  String get translateModelFailed;

  /// No description provided for @translateSourceAuto.
  ///
  /// In en, this message translates to:
  /// **'Detect automatically'**
  String get translateSourceAuto;

  /// No description provided for @translateSourceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Source language'**
  String get translateSourceLanguage;

  /// No description provided for @translateCloudOnly.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI only'**
  String get translateCloudOnly;

  /// No description provided for @translateNeedSource.
  ///
  /// In en, this message translates to:
  /// **'Choose the source language: there is too little text to detect it.'**
  String get translateNeedSource;

  /// No description provided for @translateDeviceProgress.
  ///
  /// In en, this message translates to:
  /// **'Translating on this phone… {done}/{total}'**
  String translateDeviceProgress(int done, int total);

  /// No description provided for @readExportMp3.
  ///
  /// In en, this message translates to:
  /// **'Export as MP3'**
  String get readExportMp3;

  /// No description provided for @readExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Save as an audio file'**
  String get readExportTitle;

  /// No description provided for @readExportBody.
  ///
  /// In en, this message translates to:
  /// **'The pages are read with the voice and speed you chose and saved as an MP3 you can play anywhere. Everything happens on this phone.'**
  String get readExportBody;

  /// No description provided for @readExportThisPage.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get readExportThisPage;

  /// No description provided for @readExportAll.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get readExportAll;

  /// No description provided for @readExportRange.
  ///
  /// In en, this message translates to:
  /// **'Page range'**
  String get readExportRange;

  /// No description provided for @readExportGenerate.
  ///
  /// In en, this message translates to:
  /// **'Create MP3'**
  String get readExportGenerate;

  /// No description provided for @readExportReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the text… {done}/{total}'**
  String readExportReading(int done, int total);

  /// No description provided for @readExportProgress.
  ///
  /// In en, this message translates to:
  /// **'Creating audio… part {done} of {total}'**
  String readExportProgress(int done, int total);

  /// No description provided for @readExportReady.
  ///
  /// In en, this message translates to:
  /// **'MP3 ready · {duration} · {size}'**
  String readExportReady(String duration, String size);

  /// No description provided for @readExportSave.
  ///
  /// In en, this message translates to:
  /// **'Save MP3'**
  String get readExportSave;

  /// No description provided for @readExportNoText.
  ///
  /// In en, this message translates to:
  /// **'These pages have no readable text.'**
  String get readExportNoText;

  /// No description provided for @readExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The audio couldn’t be created with this phone’s voice engine.'**
  String get readExportFailed;

  /// No description provided for @readPreviewPlay.
  ///
  /// In en, this message translates to:
  /// **'Play preview'**
  String get readPreviewPlay;

  /// No description provided for @readPreviewPause.
  ///
  /// In en, this message translates to:
  /// **'Pause preview'**
  String get readPreviewPause;

  /// No description provided for @readingFontFamily.
  ///
  /// In en, this message translates to:
  /// **'Font Family'**
  String get readingFontFamily;

  /// No description provided for @readingDyslexic.
  ///
  /// In en, this message translates to:
  /// **'Dyslexic'**
  String get readingDyslexic;

  /// No description provided for @readingSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get readingSize;

  /// No description provided for @readingLeading.
  ///
  /// In en, this message translates to:
  /// **'Leading'**
  String get readingLeading;

  /// No description provided for @readingMinShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String readingMinShort(int minutes);

  /// No description provided for @readingNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get readingNotes;

  /// No description provided for @readingNoteFor.
  ///
  /// In en, this message translates to:
  /// **'Note for page {page}'**
  String readingNoteFor(int page);

  /// No description provided for @readingNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note…'**
  String get readingNoteHint;

  /// No description provided for @readingNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Notes are kept with the page they belong to.'**
  String get readingNoNotes;

  /// No description provided for @readingSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get readingSaveNote;

  /// No description provided for @readingToc.
  ///
  /// In en, this message translates to:
  /// **'Table of contents'**
  String get readingToc;

  /// No description provided for @readingNightToggle.
  ///
  /// In en, this message translates to:
  /// **'Night reading'**
  String get readingNightToggle;

  /// No description provided for @readingBackToReading.
  ///
  /// In en, this message translates to:
  /// **'Back to Reading Mode'**
  String get readingBackToReading;

  /// No description provided for @readExportNote.
  ///
  /// In en, this message translates to:
  /// **'Audio generation may take about a minute for longer documents.'**
  String get readExportNote;

  /// No description provided for @readExportSections.
  ///
  /// In en, this message translates to:
  /// **'Generating audio… {done} / {total} sections'**
  String readExportSections(int done, int total);

  /// No description provided for @readExportEtaSec.
  ///
  /// In en, this message translates to:
  /// **'Estimated time: ~{seconds} sec'**
  String readExportEtaSec(int seconds);

  /// No description provided for @readExportEtaMin.
  ///
  /// In en, this message translates to:
  /// **'Estimated time: ~{minutes} min'**
  String readExportEtaMin(int minutes);

  /// No description provided for @readVoiceAuto.
  ///
  /// In en, this message translates to:
  /// **'System (Auto)'**
  String get readVoiceAuto;

  /// No description provided for @readVoiceFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get readVoiceFemale;

  /// No description provided for @readVoiceMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get readVoiceMale;

  /// No description provided for @homeCtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore {count}+ PDF tools'**
  String homeCtaTitle(int count);

  /// No description provided for @homeCtaBody.
  ///
  /// In en, this message translates to:
  /// **'Everything you need for your documents: edit, convert, sign and more.'**
  String get homeCtaBody;

  /// No description provided for @homeCtaExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore Tools'**
  String get homeCtaExplore;

  /// No description provided for @homeCtaUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get homeCtaUpgrade;

  /// No description provided for @scanQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Retake this page?'**
  String get scanQualityTitle;

  /// No description provided for @scanQualityBlurry.
  ///
  /// In en, this message translates to:
  /// **'looks blurry'**
  String get scanQualityBlurry;

  /// No description provided for @scanQualityDark.
  ///
  /// In en, this message translates to:
  /// **'too dark'**
  String get scanQualityDark;

  /// No description provided for @scanQualityBright.
  ///
  /// In en, this message translates to:
  /// **'too bright'**
  String get scanQualityBright;

  /// No description provided for @scanQualityCutOff.
  ///
  /// In en, this message translates to:
  /// **'a corner is cut off'**
  String get scanQualityCutOff;

  /// No description provided for @scanQualityPerspective.
  ///
  /// In en, this message translates to:
  /// **'very steep angle'**
  String get scanQualityPerspective;

  /// No description provided for @scanQualityLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'corners uncertain'**
  String get scanQualityLowConfidence;

  /// No description provided for @scanQualityBorder.
  ///
  /// In en, this message translates to:
  /// **'the outline may include the desk'**
  String get scanQualityBorder;

  /// No description provided for @scanAlignPage.
  ///
  /// In en, this message translates to:
  /// **'Align the page'**
  String get scanAlignPage;

  /// No description provided for @editFontDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected: {family} · {style} · {size} pt'**
  String editFontDetected(String family, String style, String size);

  /// No description provided for @editFontRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get editFontRegular;

  /// No description provided for @editFontLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get editFontLight;

  /// No description provided for @editFontThin.
  ///
  /// In en, this message translates to:
  /// **'Thin'**
  String get editFontThin;

  /// No description provided for @editFontExtraLight.
  ///
  /// In en, this message translates to:
  /// **'ExtraLight'**
  String get editFontExtraLight;

  /// No description provided for @editFontMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get editFontMedium;

  /// No description provided for @editFontSemiBold.
  ///
  /// In en, this message translates to:
  /// **'SemiBold'**
  String get editFontSemiBold;

  /// No description provided for @editFontExtraBold.
  ///
  /// In en, this message translates to:
  /// **'ExtraBold'**
  String get editFontExtraBold;

  /// No description provided for @editFontBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get editFontBlack;

  /// No description provided for @editFontSameFamily.
  ///
  /// In en, this message translates to:
  /// **'Same family: {family} (full font)'**
  String editFontSameFamily(String family);

  /// No description provided for @editFontOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original font'**
  String get editFontOriginal;

  /// No description provided for @editFontMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric-compatible: {family}'**
  String editFontMetric(String family);

  /// No description provided for @editFontSubstitute.
  ///
  /// In en, this message translates to:
  /// **'Substitute: {family} (closest match)'**
  String editFontSubstitute(String family);

  /// No description provided for @editFontFailed.
  ///
  /// In en, this message translates to:
  /// **'No available font can write this text, so the original stays.'**
  String get editFontFailed;

  /// No description provided for @editTextLonger.
  ///
  /// In en, this message translates to:
  /// **'Longer than the original:'**
  String get editTextLonger;

  /// No description provided for @editFitSize.
  ///
  /// In en, this message translates to:
  /// **'Fit size'**
  String get editFitSize;

  /// No description provided for @editFitExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get editFitExpand;

  /// No description provided for @editFitWrap.
  ///
  /// In en, this message translates to:
  /// **'Wrap'**
  String get editFitWrap;

  /// No description provided for @editResetStyle.
  ///
  /// In en, this message translates to:
  /// **'Reset to original'**
  String get editResetStyle;

  /// No description provided for @accentCrimson.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Red'**
  String get accentCrimson;

  /// No description provided for @ocrEditNoTextTitle.
  ///
  /// In en, this message translates to:
  /// **'No editable text detected'**
  String get ocrEditNoTextTitle;

  /// No description provided for @ocrEditNoTextBody.
  ///
  /// In en, this message translates to:
  /// **'This page looks like a scan or an image. OCR can turn its words into editable lines; the original stays underneath.'**
  String get ocrEditNoTextBody;

  /// No description provided for @ocrEditAction.
  ///
  /// In en, this message translates to:
  /// **'Make text editable with OCR'**
  String get ocrEditAction;

  /// No description provided for @ocrEditRerun.
  ///
  /// In en, this message translates to:
  /// **'Run OCR again'**
  String get ocrEditRerun;

  /// No description provided for @ocrEditSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Make text editable'**
  String get ocrEditSheetTitle;

  /// No description provided for @ocrEditSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Text is recognized on this device. The scan stays underneath, and nothing changes in your file until you save.'**
  String get ocrEditSheetBody;

  /// No description provided for @ocrEditLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get ocrEditLanguage;

  /// No description provided for @ocrEditPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get ocrEditPages;

  /// No description provided for @ocrEditScopeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current page'**
  String get ocrEditScopeCurrent;

  /// No description provided for @ocrEditScopeSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected pages'**
  String get ocrEditScopeSelected;

  /// No description provided for @ocrEditScopeAll.
  ///
  /// In en, this message translates to:
  /// **'Whole document'**
  String get ocrEditScopeAll;

  /// No description provided for @ocrEditStart.
  ///
  /// In en, this message translates to:
  /// **'Recognize text'**
  String get ocrEditStart;

  /// No description provided for @ocrEditProgress.
  ///
  /// In en, this message translates to:
  /// **'Recognizing text · Page {page} / {total}'**
  String ocrEditProgress(int page, int total);

  /// No description provided for @ocrEditDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line is now editable. Tap it to edit.} other{{count} lines are now editable. Tap one to edit.}}'**
  String ocrEditDone(int count);

  /// No description provided for @ocrEditNone.
  ///
  /// In en, this message translates to:
  /// **'No text was found on these pages.'**
  String get ocrEditNone;

  /// No description provided for @ocrEditCancelled.
  ///
  /// In en, this message translates to:
  /// **'Recognition cancelled. Nothing was changed.'**
  String get ocrEditCancelled;

  /// No description provided for @ocrEditHint.
  ///
  /// In en, this message translates to:
  /// **'Recognized text: tap a line to edit it, or drag it to move.'**
  String get ocrEditHint;

  /// No description provided for @ocrEditRecognized.
  ///
  /// In en, this message translates to:
  /// **'Recognized with OCR · style estimated from the scan'**
  String get ocrEditRecognized;

  /// No description provided for @ocrEditBody.
  ///
  /// In en, this message translates to:
  /// **'The scan stays underneath: this line is covered with matching paper and your text is written over it.'**
  String get ocrEditBody;

  /// No description provided for @cloudConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get cloudConnecting;

  /// No description provided for @cloudConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected · {account}'**
  String cloudConnectedAs(String account);

  /// No description provided for @cloudSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get cloudSyncing;

  /// No description provided for @cloudAuthExpired.
  ///
  /// In en, this message translates to:
  /// **'Authentication expired'**
  String get cloudAuthExpired;

  /// No description provided for @cloudReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get cloudReconnect;

  /// No description provided for @cloudFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get cloudFailed;

  /// No description provided for @cloudOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get cloudOffline;

  /// No description provided for @cloudDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get cloudDisconnect;

  /// No description provided for @cloudDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect {drive}?'**
  String cloudDisconnectTitle(String drive);

  /// No description provided for @cloudDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA removes its access to this account on this device. Files already in your library stay.'**
  String get cloudDisconnectBody;

  /// No description provided for @cloudDisconnected.
  ///
  /// In en, this message translates to:
  /// **'{drive} disconnected'**
  String cloudDisconnected(String drive);

  /// No description provided for @cloudBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get cloudBrowse;

  /// No description provided for @cloudUploadFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Upload a file'**
  String get cloudUploadFromLibrary;

  /// No description provided for @cloudFromDrive.
  ///
  /// In en, this message translates to:
  /// **'From cloud drive'**
  String get cloudFromDrive;

  /// No description provided for @cloudSaveTo.
  ///
  /// In en, this message translates to:
  /// **'Save to cloud drive'**
  String get cloudSaveTo;

  /// No description provided for @cloudPickDrive.
  ///
  /// In en, this message translates to:
  /// **'Choose a drive'**
  String get cloudPickDrive;

  /// No description provided for @cloudNoDrives.
  ///
  /// In en, this message translates to:
  /// **'No cloud drive is connected yet.'**
  String get cloudNoDrives;

  /// No description provided for @cloudSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in {drive}'**
  String cloudSearchHint(String drive);

  /// No description provided for @cloudSupportedOnly.
  ///
  /// In en, this message translates to:
  /// **'PDF, Office & images only'**
  String get cloudSupportedOnly;

  /// No description provided for @cloudEmptyFolder.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get cloudEmptyFolder;

  /// No description provided for @cloudEmptyFolderBody.
  ///
  /// In en, this message translates to:
  /// **'This folder has no files PDF NOVA can open.'**
  String get cloudEmptyFolderBody;

  /// No description provided for @cloudDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}'**
  String cloudDownloading(String name);

  /// No description provided for @cloudUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {name}'**
  String cloudUploading(String name);

  /// No description provided for @cloudImported.
  ///
  /// In en, this message translates to:
  /// **'{name} added to your library'**
  String cloudImported(String name);

  /// No description provided for @cloudSaveHere.
  ///
  /// In en, this message translates to:
  /// **'Save here'**
  String get cloudSaveHere;

  /// No description provided for @cloudPickLibrary.
  ///
  /// In en, this message translates to:
  /// **'Open a document library to save in it'**
  String get cloudPickLibrary;

  /// No description provided for @cloudSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {drive}'**
  String cloudSavedTo(String drive);

  /// No description provided for @cloudConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'“{name}” already exists'**
  String cloudConflictTitle(String name);

  /// No description provided for @cloudConflictBody.
  ///
  /// In en, this message translates to:
  /// **'A file with this name is already in this folder.'**
  String get cloudConflictBody;

  /// No description provided for @cloudKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get cloudKeepBoth;

  /// No description provided for @cloudReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get cloudReplace;

  /// No description provided for @cloudRootFiles.
  ///
  /// In en, this message translates to:
  /// **'My files'**
  String get cloudRootFiles;

  /// No description provided for @cloudRootSites.
  ///
  /// In en, this message translates to:
  /// **'Sites'**
  String get cloudRootSites;

  /// No description provided for @cloudLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get cloudLoadMore;

  /// No description provided for @cloudCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. Nothing was changed.'**
  String get cloudCancelled;

  /// No description provided for @cloudErrAuth.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in expired. Reconnect to continue.'**
  String get cloudErrAuth;

  /// No description provided for @cloudErrOffline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline, or Offline mode is on. Nothing was sent.'**
  String get cloudErrOffline;

  /// No description provided for @cloudErrRate.
  ///
  /// In en, this message translates to:
  /// **'The drive is busy. Try again in a moment.'**
  String get cloudErrRate;

  /// No description provided for @cloudErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists on the drive.'**
  String get cloudErrNotFound;

  /// No description provided for @cloudErrScope.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA doesn’t have permission for this. Reconnect and allow access.'**
  String get cloudErrScope;

  /// No description provided for @cloudErrUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the drive. Try again.'**
  String get cloudErrUnknown;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA account'**
  String get accountTitle;

  /// No description provided for @accountOptionalBody.
  ///
  /// In en, this message translates to:
  /// **'Optional. Every local tool works without an account. Sign in to keep Pro and your preferences across devices.'**
  String get accountOptionalBody;

  /// No description provided for @accountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignIn;

  /// No description provided for @accountCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountCreate;

  /// No description provided for @accountContinueWithout.
  ///
  /// In en, this message translates to:
  /// **'Continue without account'**
  String get accountContinueWithout;

  /// No description provided for @accountConfigRequired.
  ///
  /// In en, this message translates to:
  /// **'Configuration required'**
  String get accountConfigRequired;

  /// No description provided for @accountConfigRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Accounts aren’t set up in this build of PDF NOVA. Every local tool keeps working without one.'**
  String get accountConfigRequiredBody;

  /// No description provided for @accountProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get accountProfile;

  /// No description provided for @accountEmailUnverified.
  ///
  /// In en, this message translates to:
  /// **'E-mail not verified'**
  String get accountEmailUnverified;

  /// No description provided for @accountResendVerification.
  ///
  /// In en, this message translates to:
  /// **'Resend verification e-mail'**
  String get accountResendVerification;

  /// No description provided for @accountVerificationSent.
  ///
  /// In en, this message translates to:
  /// **'Verification e-mail sent'**
  String get accountVerificationSent;

  /// No description provided for @accountSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get accountSubscription;

  /// No description provided for @accountPlanPro.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Pro'**
  String get accountPlanPro;

  /// No description provided for @accountPlanFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get accountPlanFree;

  /// No description provided for @accountProFromAccount.
  ///
  /// In en, this message translates to:
  /// **'Pro restored from your account'**
  String get accountProFromAccount;

  /// No description provided for @accountManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get accountManage;

  /// No description provided for @accountCloudDrives.
  ///
  /// In en, this message translates to:
  /// **'Connected cloud drives'**
  String get accountCloudDrives;

  /// No description provided for @accountSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get accountSync;

  /// No description provided for @accountSyncBody.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted Vault Sync'**
  String get accountSyncBody;

  /// No description provided for @accountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get accountSecurity;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Local tools keep working.'**
  String get accountSignedOut;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get accountEmail;

  /// No description provided for @accountPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPassword;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get accountName;

  /// No description provided for @accountShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get accountShowPassword;

  /// No description provided for @accountForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get accountForgotPassword;

  /// No description provided for @accountResetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a reset link is on its way.'**
  String accountResetSent(String email);

  /// No description provided for @accountOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get accountOr;

  /// No description provided for @accountContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get accountContinueGoogle;

  /// No description provided for @accountContinueMicrosoft.
  ///
  /// In en, this message translates to:
  /// **'Continue with Microsoft'**
  String get accountContinueMicrosoft;

  /// No description provided for @accountNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Create one'**
  String get accountNoAccount;

  /// No description provided for @accountHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get accountHaveAccount;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created. Check your inbox to verify your e-mail.'**
  String get accountCreated;

  /// No description provided for @accountPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get accountPasswordRule;

  /// No description provided for @accountEmailInvalidField.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail address'**
  String get accountEmailInvalidField;

  /// No description provided for @accountErrWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong e-mail or password.'**
  String get accountErrWrongPassword;

  /// No description provided for @accountErrEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this e-mail.'**
  String get accountErrEmailInUse;

  /// No description provided for @accountErrWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak. Use at least 8 characters.'**
  String get accountErrWeakPassword;

  /// No description provided for @accountErrInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'This e-mail address isn’t valid.'**
  String get accountErrInvalidEmail;

  /// No description provided for @accountErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your network and try again.'**
  String get accountErrNetwork;

  /// No description provided for @accountErrCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in cancelled.'**
  String get accountErrCancelled;

  /// No description provided for @accountErrExpired.
  ///
  /// In en, this message translates to:
  /// **'Authentication expired. Sign in again to continue.'**
  String get accountErrExpired;

  /// No description provided for @accountErrNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Not enabled for this app.'**
  String get accountErrNotEnabled;

  /// No description provided for @accountErrDifferentProvider.
  ///
  /// In en, this message translates to:
  /// **'This e-mail already uses another sign-in method. Sign in with that one first.'**
  String get accountErrDifferentProvider;

  /// No description provided for @accountErrTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get accountErrTooMany;

  /// No description provided for @accountErrUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get accountErrUnknown;

  /// No description provided for @accountChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get accountChangePassword;

  /// No description provided for @accountChangePasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Also signs you out on your other devices.'**
  String get accountChangePasswordBody;

  /// No description provided for @accountCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get accountCurrentPassword;

  /// No description provided for @accountNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get accountNewPassword;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get accountPasswordChanged;

  /// No description provided for @accountSendReset.
  ///
  /// In en, this message translates to:
  /// **'Send password reset e-mail'**
  String get accountSendReset;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Deletes your PDF NOVA account and the settings synced with it. Files on this device and your Play purchases are kept.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleteReauth.
  ///
  /// In en, this message translates to:
  /// **'You’ll be asked to sign in again to confirm.'**
  String get accountDeleteReauth;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @accountSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get accountSigningIn;

  /// No description provided for @accountServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach the PDF NOVA server. Your account still works on this device.'**
  String get accountServerUnreachable;

  /// No description provided for @accountSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use this.'**
  String get accountSignInRequired;

  /// No description provided for @vaultSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in required'**
  String get vaultSignedOut;

  /// No description provided for @vaultSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use Vault Sync'**
  String get vaultSignInTitle;

  /// No description provided for @vaultSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Vault Sync runs on your PDF NOVA account. Documents are encrypted on this device before upload, and the files on this device stay where they are.'**
  String get vaultSignInBody;

  /// No description provided for @vaultWrongAccount.
  ///
  /// In en, this message translates to:
  /// **'This vault belongs to another PDF NOVA account. Sign in with that account, or turn Vault Sync off on this device.'**
  String get vaultWrongAccount;

  /// No description provided for @vaultLimitReached.
  ///
  /// In en, this message translates to:
  /// **'This account already has 3 vaults. Delete one from a device that uses it, then try again.'**
  String get vaultLimitReached;

  /// No description provided for @vaultPausedOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline mode is on: Vault Sync is paused and your changes wait on this device.'**
  String get vaultPausedOffline;

  /// No description provided for @accountEditName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get accountEditName;

  /// No description provided for @accountNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get accountNameSaved;

  /// No description provided for @accountDeleteLocal.
  ///
  /// In en, this message translates to:
  /// **'On this device, Vault Sync is turned off and connected cloud drives are disconnected. Your documents stay on this device.'**
  String get accountDeleteLocal;

  /// No description provided for @cloudErrTimeout.
  ///
  /// In en, this message translates to:
  /// **'The drive didn’t answer in time. Check your connection and try again.'**
  String get cloudErrTimeout;

  /// No description provided for @editLongPressMore.
  ///
  /// In en, this message translates to:
  /// **'Long-press to select more'**
  String get editLongPressMore;

  /// No description provided for @toolStalled.
  ///
  /// In en, this message translates to:
  /// **'This was taking too long, so it was stopped. Your original file is unchanged. Try again, or with fewer pages.'**
  String get toolStalled;

  /// No description provided for @scanPartlySearchableTitle.
  ///
  /// In en, this message translates to:
  /// **'Some pages aren\'t searchable'**
  String get scanPartlySearchableTitle;

  /// Scan saved: some pages got no text layer. pages = page numbers, e.g. "3" or "2, 5"
  ///
  /// In en, this message translates to:
  /// **'The text read on page {pages} could not be checked (handwriting, for example), so it was left out. The other pages are searchable.'**
  String scanOcrPartly(String pages);

  /// No description provided for @accountCheckVerification.
  ///
  /// In en, this message translates to:
  /// **'Refresh verification status'**
  String get accountCheckVerification;

  /// No description provided for @accountStillUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. Open the link in the e-mail, then try again.'**
  String get accountStillUnverified;

  /// No description provided for @accountNowVerified.
  ///
  /// In en, this message translates to:
  /// **'E-mail verified'**
  String get accountNowVerified;

  /// No description provided for @accountResendWait.
  ///
  /// In en, this message translates to:
  /// **'You can send another e-mail in {seconds} s'**
  String accountResendWait(int seconds);

  /// No description provided for @accountContinueFacebook.
  ///
  /// In en, this message translates to:
  /// **'Continue with Facebook'**
  String get accountContinueFacebook;

  /// No description provided for @accountContinueEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get accountContinueEmail;

  /// No description provided for @filesShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get filesShowMore;

  /// No description provided for @redactAreas.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 area} other{{count} areas}}'**
  String redactAreas(int count);

  /// No description provided for @redactHowTo.
  ///
  /// In en, this message translates to:
  /// **'Drag to mark content. Tap a box to move, resize or delete.'**
  String get redactHowTo;

  /// No description provided for @redactConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove marked content?'**
  String get redactConfirmTitle;

  /// No description provided for @redactConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone after the new PDF is saved.'**
  String get redactConfirmBody;

  /// No description provided for @redactConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Permanently redact'**
  String get redactConfirmAction;

  /// No description provided for @redactColor.
  ///
  /// In en, this message translates to:
  /// **'Redaction colour'**
  String get redactColor;

  /// No description provided for @redactConfirmApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply redaction?'**
  String get redactConfirmApplyTitle;

  /// No description provided for @redactConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Redaction permanently removes the selected content and cannot be undone after saving.'**
  String get redactConfirmMessage;

  /// No description provided for @redactConfirmApply.
  ///
  /// In en, this message translates to:
  /// **'Apply Redaction'**
  String get redactConfirmApply;

  /// No description provided for @signNotDigitalShort.
  ///
  /// In en, this message translates to:
  /// **'Image signature · not certificate-based'**
  String get signNotDigitalShort;

  /// No description provided for @signSaveToVault.
  ///
  /// In en, this message translates to:
  /// **'Save to Vault'**
  String get signSaveToVault;

  /// No description provided for @signAddDate.
  ///
  /// In en, this message translates to:
  /// **'Add Date'**
  String get signAddDate;

  /// No description provided for @convertUploadPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose / Upload PDF'**
  String get convertUploadPdf;

  /// No description provided for @convertChooseWord.
  ///
  /// In en, this message translates to:
  /// **'Choose Word document'**
  String get convertChooseWord;

  /// No description provided for @toolExcelToPdf.
  ///
  /// In en, this message translates to:
  /// **'Excel to PDF'**
  String get toolExcelToPdf;

  /// No description provided for @toolExcelToPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheets to PDF on this phone'**
  String get toolExcelToPdfSub;

  /// No description provided for @convertChooseExcel.
  ///
  /// In en, this message translates to:
  /// **'Choose Excel spreadsheet'**
  String get convertChooseExcel;

  /// No description provided for @docFocusEnter.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get docFocusEnter;

  /// No description provided for @docFocusExit.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get docFocusExit;

  /// No description provided for @aiAdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock this AI action'**
  String get aiAdsTitle;

  /// No description provided for @aiAdsBody.
  ///
  /// In en, this message translates to:
  /// **'Free plan: each AI action unlocks after two short ads. PDF NOVA Pro: every AI tool, no ads.'**
  String get aiAdsBody;

  /// No description provided for @aiAdsStep.
  ///
  /// In en, this message translates to:
  /// **'Ad {current} of {total}'**
  String aiAdsStep(int current, int total);

  /// No description provided for @aiAdsWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get aiAdsWatch;

  /// No description provided for @aiAdsDismissedBody.
  ///
  /// In en, this message translates to:
  /// **'The ad closed before it finished, so nothing was sent to PDF NOVA AI. What you typed is kept.'**
  String get aiAdsDismissedBody;

  /// No description provided for @aiAdsUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'No ad could be loaded right now, so nothing was sent. What you typed is kept. Try again, or go Pro for AI without ads.'**
  String get aiAdsUnavailableBody;

  /// No description provided for @aiProOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask PDF and AI Study are Pro'**
  String get aiProOnlyTitle;

  /// No description provided for @aiProOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA Pro includes Ask PDF and AI Study, with no ads. On the free plan, the other AI tools (summaries, tasks, translation) unlock after two short ads.'**
  String get aiProOnlyBody;

  /// No description provided for @proRowAiPro.
  ///
  /// In en, this message translates to:
  /// **'Ask PDF & AI Study'**
  String get proRowAiPro;

  /// No description provided for @proCellAiAds.
  ///
  /// In en, this message translates to:
  /// **'2 ads each'**
  String get proCellAiAds;

  /// No description provided for @settingsQuickBar.
  ///
  /// In en, this message translates to:
  /// **'Quick actions notification'**
  String get settingsQuickBar;

  /// No description provided for @settingsQuickBarSub.
  ///
  /// In en, this message translates to:
  /// **'Scan, edit, sign or ask AI from your notifications'**
  String get settingsQuickBarSub;

  /// No description provided for @quickBarDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for PDF NOVA to show the quick actions.'**
  String get quickBarDenied;

  /// No description provided for @scanObjectsFound.
  ///
  /// In en, this message translates to:
  /// **'{objects} over the page'**
  String scanObjectsFound(String objects);

  /// No description provided for @scanObjectsRemoved.
  ///
  /// In en, this message translates to:
  /// **'{objects} removed'**
  String scanObjectsRemoved(String objects);

  /// No description provided for @scanObjectsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get scanObjectsRemove;

  /// No description provided for @scanObjectFinger.
  ///
  /// In en, this message translates to:
  /// **'Finger'**
  String get scanObjectFinger;

  /// No description provided for @scanObjectPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get scanObjectPen;

  /// No description provided for @scanObjectClip.
  ///
  /// In en, this message translates to:
  /// **'Clip'**
  String get scanObjectClip;

  /// No description provided for @errProNotVerified.
  ///
  /// In en, this message translates to:
  /// **'PDF NOVA couldn\'t confirm your Pro plan with Google Play. Check your connection or restore your purchase, then try again.'**
  String get errProNotVerified;

  /// No description provided for @premiumLapsedEnded.
  ///
  /// In en, this message translates to:
  /// **'Your Pro plan has ended (expired, cancelled or refunded in Google Play). Your documents are untouched; ads and limits are back.'**
  String get premiumLapsedEnded;

  /// No description provided for @premiumLapsedUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Pro is paused: Google Play hasn\'t confirmed your plan for more than 14 days. Connect to the internet and reopen PDF NOVA, or restore your purchase.'**
  String get premiumLapsedUnconfirmed;

  /// No description provided for @premiumAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment pending: Pro starts as soon as Google Play confirms it, even if you close the app.'**
  String get premiumAwaitingPayment;

  /// No description provided for @premiumOfflineGrace.
  ///
  /// In en, this message translates to:
  /// **'Last confirmed by Google Play on {checked}. Without a connection, Pro stays on until {until}.'**
  String premiumOfflineGrace(String checked, String until);

  /// No description provided for @myDesigns.
  ///
  /// In en, this message translates to:
  /// **'My designs'**
  String get myDesigns;

  /// No description provided for @myDesignsSub.
  ///
  /// In en, this message translates to:
  /// **'Your own letterhead or background (PDF, picture or Word), used like a template'**
  String get myDesignsSub;

  /// No description provided for @myDesignsImport.
  ///
  /// In en, this message translates to:
  /// **'Import design'**
  String get myDesignsImport;

  /// No description provided for @myDesignsImported.
  ///
  /// In en, this message translates to:
  /// **'Design added to My designs'**
  String get myDesignsImported;

  /// No description provided for @myDesignsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No designs yet'**
  String get myDesignsEmpty;

  /// No description provided for @myDesignsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Import a PDF, a picture (PNG, JPEG) or a Word document. It stays on this phone and becomes the background of new documents, or a letterhead for your PDFs.'**
  String get myDesignsEmptyBody;

  /// No description provided for @myDesignsProTitle.
  ///
  /// In en, this message translates to:
  /// **'My designs are Pro'**
  String get myDesignsProTitle;

  /// No description provided for @myDesignsProBody.
  ///
  /// In en, this message translates to:
  /// **'With PDF NOVA Pro, import your own letterhead or background and use it like a built-in template. Built-in free templates stay available.'**
  String get myDesignsProBody;

  /// No description provided for @myDesignsUseAs.
  ///
  /// In en, this message translates to:
  /// **'Create a document on this design'**
  String get myDesignsUseAs;

  /// No description provided for @myDesignsRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename design'**
  String get myDesignsRenameTitle;

  /// No description provided for @myDesignsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Design name'**
  String get myDesignsNameHint;

  /// No description provided for @myDesignsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this design?'**
  String get myDesignsDeleteTitle;

  /// No description provided for @myDesignsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed from My designs. Documents you already created with it are not affected.'**
  String myDesignsDeleteBody(String name);

  /// No description provided for @letterheadMyDesignSub.
  ///
  /// In en, this message translates to:
  /// **'A design saved in My designs, placed behind every page'**
  String get letterheadMyDesignSub;

  /// No description provided for @settingsCloudOffInOffline.
  ///
  /// In en, this message translates to:
  /// **'Off while Offline mode is on'**
  String get settingsCloudOffInOffline;

  /// No description provided for @settingsCertSignSub.
  ///
  /// In en, this message translates to:
  /// **'Your .p12 / .pfx certificates'**
  String get settingsCertSignSub;

  /// No description provided for @rewardOfferDocs.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to unlock {count} more document operations'**
  String rewardOfferDocs(int count);

  /// No description provided for @rewardDocsUnlocked.
  ///
  /// In en, this message translates to:
  /// **'{count} document operations unlocked'**
  String rewardDocsUnlocked(int count);

  /// No description provided for @aiAdsUnlocked.
  ///
  /// In en, this message translates to:
  /// **'AI access unlocked'**
  String get aiAdsUnlocked;

  /// No description provided for @rewardOffline.
  ///
  /// In en, this message translates to:
  /// **'Internet connection is required to unlock this operation.'**
  String get rewardOffline;

  /// No description provided for @rewardAdNotNow.
  ///
  /// In en, this message translates to:
  /// **'Ad isn\'t available right now.'**
  String get rewardAdNotNow;

  /// No description provided for @rewardVerifying.
  ///
  /// In en, this message translates to:
  /// **'Still verifying your ad. Check again in a moment — you won\'t have to watch it again.'**
  String get rewardVerifying;

  /// No description provided for @rewardCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get rewardCheckAgain;

  /// No description provided for @rewardRejected.
  ///
  /// In en, this message translates to:
  /// **'This ad couldn\'t be verified, so nothing was unlocked.'**
  String get rewardRejected;

  /// No description provided for @settingsSecAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & Plan'**
  String get settingsSecAccount;

  /// No description provided for @settingsSecAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSecAppearance;

  /// No description provided for @settingsSecDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents & Viewer'**
  String get settingsSecDocuments;

  /// No description provided for @settingsSecScan.
  ///
  /// In en, this message translates to:
  /// **'Scan & OCR'**
  String get settingsSecScan;

  /// No description provided for @settingsSecStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get settingsSecStorage;

  /// No description provided for @settingsSecNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Quick Actions'**
  String get settingsSecNotifications;

  /// No description provided for @settingsSecAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSecAbout;

  /// No description provided for @settingsAccountOptionalSub.
  ///
  /// In en, this message translates to:
  /// **'Optional. Local tools never need it.'**
  String get settingsAccountOptionalSub;

  /// No description provided for @settingsManageAccount.
  ///
  /// In en, this message translates to:
  /// **'Manage account'**
  String get settingsManageAccount;

  /// No description provided for @settingsConnectedAccount.
  ///
  /// In en, this message translates to:
  /// **'Connected account'**
  String get settingsConnectedAccount;

  /// No description provided for @settingsQuickBarBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for PDF NOVA.'**
  String get settingsQuickBarBlocked;

  /// No description provided for @premiumRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t restore purchases. Try again.'**
  String get premiumRestoreFailed;

  /// No description provided for @fontLibSearch.
  ///
  /// In en, this message translates to:
  /// **'Search fonts…'**
  String get fontLibSearch;

  /// No description provided for @fontLibDocument.
  ///
  /// In en, this message translates to:
  /// **'Document fonts'**
  String get fontLibDocument;

  /// No description provided for @fontLibRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get fontLibRecent;

  /// No description provided for @fontLibSans.
  ///
  /// In en, this message translates to:
  /// **'Sans serif'**
  String get fontLibSans;

  /// No description provided for @fontLibSerif.
  ///
  /// In en, this message translates to:
  /// **'Serif'**
  String get fontLibSerif;

  /// No description provided for @fontLibMono.
  ///
  /// In en, this message translates to:
  /// **'Monospace'**
  String get fontLibMono;

  /// No description provided for @fontLibArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get fontLibArabic;

  /// No description provided for @fontLibDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display / handwriting'**
  String get fontLibDisplay;

  /// No description provided for @fontLibCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get fontLibCustom;

  /// No description provided for @fontLibImport.
  ///
  /// In en, this message translates to:
  /// **'Import font'**
  String get fontLibImport;

  /// No description provided for @fontLibCompatible.
  ///
  /// In en, this message translates to:
  /// **'Compatible with {fonts} (same widths)'**
  String fontLibCompatible(String fonts);

  /// No description provided for @fontLibSimilar.
  ///
  /// In en, this message translates to:
  /// **'Similar to {fonts}'**
  String fontLibSimilar(String fonts);

  /// No description provided for @fontLibDownload.
  ///
  /// In en, this message translates to:
  /// **'Downloads on first use'**
  String get fontLibDownload;

  /// No description provided for @fontLibOffline.
  ///
  /// In en, this message translates to:
  /// **'{family} isn\'t downloaded yet and there\'s no connection. Connect once to use it; it then stays available offline.'**
  String fontLibOffline(String family);

  /// No description provided for @fontLibIntegrity.
  ///
  /// In en, this message translates to:
  /// **'{family} couldn\'t be verified, so it wasn\'t used. Try again.'**
  String fontLibIntegrity(String family);

  /// No description provided for @fontLibImported.
  ///
  /// In en, this message translates to:
  /// **'Font added: {family}'**
  String fontLibImported(String family);

  /// No description provided for @fontLibImportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This font file is larger than 15 MB.'**
  String get fontLibImportTooLarge;

  /// No description provided for @fontLibImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a valid TTF or OTF font.'**
  String get fontLibImportInvalid;

  /// No description provided for @fontLibImportCollection.
  ///
  /// In en, this message translates to:
  /// **'Font collections (.ttc) aren\'t supported. Choose a single TTF or OTF file.'**
  String get fontLibImportCollection;

  /// No description provided for @fontLibImportRestricted.
  ///
  /// In en, this message translates to:
  /// **'This font\'s licence doesn\'t allow embedding it in documents.'**
  String get fontLibImportRestricted;

  /// No description provided for @fontLibNoResults.
  ///
  /// In en, this message translates to:
  /// **'No fonts found'**
  String get fontLibNoResults;

  /// No description provided for @fontLibMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get fontLibMedium;

  /// No description provided for @fontLibSemiBold.
  ///
  /// In en, this message translates to:
  /// **'SemiBold'**
  String get fontLibSemiBold;

  /// No description provided for @fontLibExtraBold.
  ///
  /// In en, this message translates to:
  /// **'ExtraBold'**
  String get fontLibExtraBold;

  /// No description provided for @bgIce.
  ///
  /// In en, this message translates to:
  /// **'Ice blue'**
  String get bgIce;

  /// No description provided for @bgIvory.
  ///
  /// In en, this message translates to:
  /// **'Warm ivory'**
  String get bgIvory;

  /// No description provided for @bgBeige.
  ///
  /// In en, this message translates to:
  /// **'Soft beige'**
  String get bgBeige;

  /// No description provided for @bgSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get bgSage;

  /// No description provided for @bgGray.
  ///
  /// In en, this message translates to:
  /// **'Light gray'**
  String get bgGray;

  /// No description provided for @accentBurgundy.
  ///
  /// In en, this message translates to:
  /// **'Burgundy'**
  String get accentBurgundy;

  /// No description provided for @accentCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get accentCoral;

  /// No description provided for @accentCyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get accentCyan;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// No description provided for @accentGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get accentGraphite;

  /// No description provided for @colorMore.
  ///
  /// In en, this message translates to:
  /// **'More colours'**
  String get colorMore;

  /// No description provided for @colorCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get colorCustom;

  /// No description provided for @colorHue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get colorHue;

  /// No description provided for @colorSaturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get colorSaturation;

  /// No description provided for @colorLightness.
  ///
  /// In en, this message translates to:
  /// **'Lightness'**
  String get colorLightness;

  /// No description provided for @scanUseGoogle.
  ///
  /// In en, this message translates to:
  /// **'Switch to Google\'s scanner'**
  String get scanUseGoogle;

  /// No description provided for @scanSwitchingToGoogle.
  ///
  /// In en, this message translates to:
  /// **'Object detected · opening Google\'s scanner'**
  String get scanSwitchingToGoogle;

  /// No description provided for @scanGoogleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google\'s scanner isn\'t available on this phone. Keep scanning with PDF NOVA.'**
  String get scanGoogleUnavailable;

  /// No description provided for @translateLayoutOnSub.
  ///
  /// In en, this message translates to:
  /// **'A copy of this PDF with the translation in place of the text: same fonts, colours and positions. On this phone; scanned pages stay as they are.'**
  String get translateLayoutOnSub;

  /// No description provided for @translateLayoutNeeds.
  ///
  /// In en, this message translates to:
  /// **'For a PDF translated on this phone: choose On-device and a page range or the whole document.'**
  String get translateLayoutNeeds;

  /// No description provided for @translateLayoutNoText.
  ///
  /// In en, this message translates to:
  /// **'Nothing to translate in place: these pages are scans. Turn off “Preserve exact layout” to translate their recognised text.'**
  String get translateLayoutNoText;

  /// No description provided for @translateLayoutScansKept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scanned page kept as it is} other{{count} scanned pages kept as they are}}'**
  String translateLayoutScansKept(int count);

  /// No description provided for @translateLayoutKeptOriginal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 passage could not be written and stays in the original language} other{{count} passages could not be written and stay in the original language}}'**
  String translateLayoutKeptOriginal(int count);

  /// No description provided for @scanEraser.
  ///
  /// In en, this message translates to:
  /// **'Magic eraser'**
  String get scanEraser;

  /// No description provided for @scanEraserHint.
  ///
  /// In en, this message translates to:
  /// **'Paint over a finger, stain, stamp or handwriting: it is replaced by the paper around it.'**
  String get scanEraserHint;

  /// No description provided for @scanEraserBrush.
  ///
  /// In en, this message translates to:
  /// **'Brush size'**
  String get scanEraserBrush;

  /// No description provided for @scanEraserUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get scanEraserUndo;

  /// No description provided for @scanEraserClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get scanEraserClear;

  /// No description provided for @scanEraserApply.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get scanEraserApply;

  /// No description provided for @scanEraserNothing.
  ///
  /// In en, this message translates to:
  /// **'Paint over what you want to remove first.'**
  String get scanEraserNothing;

  /// No description provided for @translateOnDeviceAbout.
  ///
  /// In en, this message translates to:
  /// **'Translated on this phone: nothing is sent anywhere, and it works offline. Each language needs its model (about 30 MB, downloaded once, deletable in Manage models). Needed for “Preserve exact layout”.'**
  String get translateOnDeviceAbout;

  /// No description provided for @translateCloudAbout.
  ///
  /// In en, this message translates to:
  /// **'The selected text is sent to PDF NOVA’s AI service, translated and returned; nothing is kept. Better for long, legal or technical texts, with registers (legal, business, academic, technical) and the glossary lock. Needs an internet connection.'**
  String get translateCloudAbout;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
