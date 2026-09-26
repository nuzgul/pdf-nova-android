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
  /// **'Paperly'**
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
  /// **'Your Paperly'**
  String get profileTooltip;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Paperly'**
  String get profileTitle;

  /// No description provided for @profilePlanFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get profilePlanFree;

  /// No description provided for @profilePlanPremium.
  ///
  /// In en, this message translates to:
  /// **'Paperly Pro'**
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
  /// **'Paperly Library'**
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
  /// **'“{name}” will be permanently removed from Paperly. Copies you saved elsewhere are not affected.'**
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
  /// **'Paperly private library (this device)'**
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
  /// **'Needs the Paperly cloud service (not configured)'**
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
  /// **'Read Aloud'**
  String get toolReadAloud;

  /// No description provided for @toolReadAloudSub.
  ///
  /// In en, this message translates to:
  /// **'Listen to a PDF with device voices'**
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
  /// **'Cover content visually (not secure redaction)'**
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
  /// **'Repair PDF'**
  String get toolRepair;

  /// No description provided for @toolRepairSub.
  ///
  /// In en, this message translates to:
  /// **'Rebuild a damaged file\'s structure'**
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
  /// **'Convert Word, Excel and PowerPoint files to PDF'**
  String get toolOfficeToPdfSub;

  /// No description provided for @toolPdfToOffice.
  ///
  /// In en, this message translates to:
  /// **'PDF to Office'**
  String get toolPdfToOffice;

  /// No description provided for @toolPdfToOfficeSub.
  ///
  /// In en, this message translates to:
  /// **'Convert a PDF to editable Word, Excel or PowerPoint'**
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
  /// **'Black out and permanently remove sensitive content'**
  String get toolRedactSub;

  /// No description provided for @toolMetadata.
  ///
  /// In en, this message translates to:
  /// **'Remove Metadata'**
  String get toolMetadata;

  /// No description provided for @toolMetadataSub.
  ///
  /// In en, this message translates to:
  /// **'View or remove author, title and other properties'**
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
  /// **'Add customizable page numbers to any position'**
  String get toolPageNumbersSub;

  /// No description provided for @toolHeaderFooter.
  ///
  /// In en, this message translates to:
  /// **'Header & Footer'**
  String get toolHeaderFooter;

  /// No description provided for @toolHeaderFooterSub.
  ///
  /// In en, this message translates to:
  /// **'Add text, logos, dates and page numbers to page headers or footers'**
  String get toolHeaderFooterSub;

  /// No description provided for @toolStamp.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get toolStamp;

  /// No description provided for @toolStampSub.
  ///
  /// In en, this message translates to:
  /// **'Place approval, review, draft or custom stamps on your PDF'**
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
  /// **'Ask questions and get answers with page references'**
  String get toolAskPdfSub;

  /// No description provided for @toolSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize PDF'**
  String get toolSummarize;

  /// No description provided for @toolSummarizeSub.
  ///
  /// In en, this message translates to:
  /// **'Key sentences, dates and amounts with their pages'**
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
  /// **'Notes, flashcards, quizzes and exam practice from a PDF'**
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
  /// **'Scan capture quality'**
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
  /// **'Maximum (300 DPI)'**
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
  /// **'Privacy & security'**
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
  /// **'Allow AI and cloud conversion after asking each time'**
  String get settingsCloudProcessingSub;

  /// No description provided for @settingsCloudNote.
  ///
  /// In en, this message translates to:
  /// **'Documents are processed on this device. Content is only sent to the Paperly service when you start an AI or cloud conversion feature and confirm.'**
  String get settingsCloudNote;

  /// No description provided for @settingsAutoPurge.
  ///
  /// In en, this message translates to:
  /// **'Auto-purge temporary files'**
  String get settingsAutoPurge;

  /// No description provided for @settingsAutoPurgeSub.
  ///
  /// In en, this message translates to:
  /// **'Removes Paperly\'s temporary files older than 24 hours when the app starts or reopens'**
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
  /// **'Suggest categories on-device from file names and text'**
  String get settingsSmartCategoriesSub;

  /// No description provided for @settingsAdPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get settingsAdPrivacy;

  /// No description provided for @settingsAdPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'Review your advertising consent'**
  String get settingsAdPrivacySub;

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
  /// **'Paperly cloud (asks before sending)'**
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
  /// **'About Paperly'**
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
  /// **'Dims pages on screen; files are never altered'**
  String get settingsNightReadingSub;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Paperly for Android • v{version}'**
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
  /// **'About Paperly'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Paperly is a local-first document workspace for reading, scanning, editing, signing and converting PDFs.'**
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
  /// **'Choose “Open with” or “Share” in any app and pick Paperly. The file is copied into your private Paperly library.'**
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
  /// **'Yes. Redacted pages are rebuilt as images with the marked areas removed, then Paperly verifies the text can no longer be extracted.'**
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
  /// **'Paperly works on your device. Nothing is uploaded unless you choose a cloud feature, and you\'ll be asked first.'**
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
  /// **'Paperly doesn\'t have permission to do that.'**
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
  /// **'AI is unavailable. The Paperly service isn\'t configured or reachable.'**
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
  /// **'Paperly uses the camera only to scan documents. Photos stay on this device.'**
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
  /// **'Saved to your Paperly library'**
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
  /// **'This PDF is protected. Enter its password to open it. Paperly never stores it.'**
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
  /// **'PAPERLY PRO ACCESS'**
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
  /// **'Subscriptions aren\'t available yet on this build or device. Paperly stays fully usable for free.'**
  String get premiumUnavailable;

  /// No description provided for @premiumWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Paperly Pro'**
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

  /// No description provided for @rewardBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to unlock {count} more document operations. Reading, searching and bookmarking stay free.'**
  String rewardBody(int count);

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
  /// **'Ad-supported Paperly • your document stays open and unchanged'**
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

  /// No description provided for @rewardGranted.
  ///
  /// In en, this message translates to:
  /// **'+{count} operations unlocked'**
  String rewardGranted(int count);

  /// No description provided for @rewardGrantedBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for supporting Paperly. Your export will continue now.'**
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
  /// **'Your original files are never modified — Paperly writes a new document.'**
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
  /// **'Tap to select • long-press and drag to reorder'**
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
  /// **'Fit to image'**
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
  /// **'None'**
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
  /// **'Protect PDF'**
  String get protectAction;

  /// No description provided for @protectInfo.
  ///
  /// In en, this message translates to:
  /// **'Encrypts a new copy with AES-256. Anyone opening it will need the password.'**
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
  /// **'Paperly never stores this password and can\'t recover it. Keep it somewhere safe.'**
  String get protectNoRecovery;

  /// No description provided for @unlockAction.
  ///
  /// In en, this message translates to:
  /// **'Remove password'**
  String get unlockAction;

  /// No description provided for @unlockInfo.
  ///
  /// In en, this message translates to:
  /// **'You entered the correct password. Paperly will save an unprotected copy; the protected original is kept.'**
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
  /// **'Removes title, author, subject, keywords, creator, producer and modification date from a new copy. Some viewers require a creation date, so it may remain.'**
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
  /// **'Flattening reduces editability: fields can no longer be filled and annotations can\'t be edited. Paperly saves a new copy and keeps your original.'**
  String get flattenWarning;

  /// No description provided for @repairAction.
  ///
  /// In en, this message translates to:
  /// **'Repair & save copy'**
  String get repairAction;

  /// No description provided for @repairInfo.
  ///
  /// In en, this message translates to:
  /// **'Paperly re-reads the file with a tolerant PDF engine and writes a clean new structure. This fixes many damaged files (broken cross-reference tables, truncated saves). Files that can\'t be opened at all can\'t be repaired on-device.'**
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
  /// **'Magic Color'**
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
  /// **'ID scans stay on this device. Paperly never uploads or reads identity data from them.'**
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
  /// **'Keeps every page exactly as it looks and adds an invisible text layer, so the PDF becomes searchable and selectable. Paperly checks the result before saving.'**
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
  /// **'Paperly couldn\'t find receipt fields. You can type them in and export anyway.'**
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
  /// **'Drag to cover an area with white.'**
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
  /// **'Changes replace this text in the PDF. Characters the original font doesn\'t include are drawn in Inter.'**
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
  /// **'Original'**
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
  /// **'The text on every page matches. Images and layout are not compared.'**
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
  /// **'Paperly Intelligence'**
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
  /// **'Nothing leaves your phone. Answers are quoted passages with page numbers. Turn on Paperly AI for written answers.'**
  String get aiModeLocalBodyCanEnable;

  /// No description provided for @aiModeCloud.
  ///
  /// In en, this message translates to:
  /// **'Paperly AI is on'**
  String get aiModeCloud;

  /// No description provided for @aiModeCloudBody.
  ///
  /// In en, this message translates to:
  /// **'Only the passages relevant to your question are sent to Paperly\'s server to write a cited answer. They are not stored or used for training. Turn off anytime in Settings.'**
  String get aiModeCloudBody;

  /// No description provided for @aiEnableCloud.
  ///
  /// In en, this message translates to:
  /// **'Turn on Paperly AI'**
  String get aiEnableCloud;

  /// No description provided for @aiConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send passages to Paperly AI?'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentBody.
  ///
  /// In en, this message translates to:
  /// **'To write answers, Paperly sends the parts of your document that match your question (not the whole file) to Paperly\'s server, which uses an AI model to reply. Nothing is kept after the answer is returned, and nothing is used for training or ads. You can turn this off in Settings.'**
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
  /// **'Paperly AI'**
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
  /// **'Your phone downloads the page directly. Paperly\'s servers are not involved.'**
  String get webPrivacy;

  /// No description provided for @webLimits.
  ///
  /// In en, this message translates to:
  /// **'Pages that need a login or build their content with scripts may not render completely. Check the result before sharing.'**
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
  /// **'Office conversion runs on Paperly\'s server. The file is sent over an encrypted connection, converted, returned to you and deleted from the server right away. It is never used for anything else.'**
  String get convertConsentBody;

  /// No description provided for @convertPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Conversion happens on Paperly\'s server after you agree to upload. Everything else in Paperly stays on your phone.'**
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
  /// **'AI features'**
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
  /// **'Local search finds passages, dates, amounts and tasks in your documents on this device. Cloud AI adds written summaries, answers, translation and study tools.'**
  String get settingsAiExplain;

  /// No description provided for @settingsCloudAiInfo.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI sends only the parts of a document needed for your request to the Paperly server, and only after you agree. This build has no Paperly server configured, so cloud features show as unavailable. Everything on this device keeps working.'**
  String get settingsCloudAiInfo;

  /// No description provided for @topUpgrade.
  ///
  /// In en, this message translates to:
  /// **'UPGRADE'**
  String get topUpgrade;

  /// No description provided for @topUpgradeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Paperly Premium'**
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
  /// **'This needs Cloud AI, which isn\'t configured in this version of Paperly yet.'**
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
  /// **'No explicit tasks or deadlines were found in this document.'**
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
  /// **'Read on your device: facts and sentences found in the document, with their pages. Turn on Paperly AI for a written summary.'**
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
  /// **'Paperly Cloud · high fidelity'**
  String get convertCloudHigh;

  /// No description provided for @convertNeedsCloud.
  ///
  /// In en, this message translates to:
  /// **'This conversion requires Paperly Cloud.'**
  String get convertNeedsCloud;

  /// No description provided for @convertFidelityBasic.
  ///
  /// In en, this message translates to:
  /// **'Converted on your phone: text, headings, lists, tables and pictures are kept. Exact fonts and positions may differ (basic layout).'**
  String get convertFidelityBasic;

  /// No description provided for @convertFidelityTables.
  ///
  /// In en, this message translates to:
  /// **'Converted on your phone: the tables in the PDF become sheets, with amounts as numbers. Text outside tables isn\'t included.'**
  String get convertFidelityTables;

  /// No description provided for @convertFidelityHigh.
  ///
  /// In en, this message translates to:
  /// **'High fidelity with Paperly Cloud (Adobe PDF Services): the file is uploaded, converted and then deleted.'**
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
  /// **'Paperly Pro'**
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
  /// **'Get Paperly Pro'**
  String get proGet;

  /// No description provided for @proStoreSoon.
  ///
  /// In en, this message translates to:
  /// **'Purchases open as soon as Paperly is on Google Play. Everything else works for free.'**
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

  /// No description provided for @proCellPerDay.
  ///
  /// In en, this message translates to:
  /// **'{count} a day'**
  String proCellPerDay(int count);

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

  /// No description provided for @aiQuotaTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s free AI actions are used'**
  String get aiQuotaTitle;

  /// No description provided for @aiQuotaBody.
  ///
  /// In en, this message translates to:
  /// **'The free plan includes {count} AI actions a day (summaries, answers, translation, study). Paperly Pro removes the limit, or try again tomorrow.'**
  String aiQuotaBody(int count);

  /// No description provided for @aiQuotaSeePro.
  ///
  /// In en, this message translates to:
  /// **'See Paperly Pro'**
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
  /// **'Add, rename or reorder bookmarks and chapters'**
  String get toolTocSub;

  /// No description provided for @toolLetterhead.
  ///
  /// In en, this message translates to:
  /// **'Letterhead / Background'**
  String get toolLetterhead;

  /// No description provided for @toolLetterheadSub.
  ///
  /// In en, this message translates to:
  /// **'Add a branded letterhead, image or background to PDF pages'**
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
  /// **'Find words and replace them throughout the PDF'**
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
  /// **'Link text or areas to websites, emails or pages'**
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
  /// **'The content of each page is scaled to fit the new size and centred, without distortion.'**
  String get resizeInfo;

  /// No description provided for @extractImagesAction.
  ///
  /// In en, this message translates to:
  /// **'Extract images'**
  String get extractImagesAction;

  /// No description provided for @extractImagesInfo.
  ///
  /// In en, this message translates to:
  /// **'Saves every picture embedded in the PDF as its own image file, at its original quality. Duplicates are skipped.'**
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
  /// **'{id, select, reader{Opens any PDF with smooth zoom, search, bookmarks and page thumbnails, and remembers where you stopped.} read_aloud{Reads the document aloud with your phone’s voices, highlighting each sentence. Choose the voice, speed and starting page.} reading_mode{Shows pages full screen without toolbars, with a night option that is easier on the eyes.} scan{Captures paper documents with the camera: Paperly finds the page edges, straightens the page, cleans the background and saves a PDF.} duplex_scan{Scan all the front sides of a stack, turn it over and scan the backs. Paperly puts every page in order and can drop blank backs.} high_speed_scan{Captures a page automatically each time a new one is held steady under the camera, so you can scan a stack without tapping.} id_scan{Scans the front and back of an ID card and places both at real size on one page.} receipt_scan{Scans long, narrow receipts and reads the store, date, total and tax for expense reports.} book_scan{Scans open books, flattens curved pages and can split a two-page spread into separate pages.} image_to_pdf{Turns photos and pictures (JPG, PNG, WEBP) into one PDF with the order, page size and margins you choose.} text_to_pdf{Creates a clean PDF from text you type or paste.} web_to_pdf{Saves a public web page as a PDF using your phone’s own browser engine.} edit_text{Change existing text, add new text and place images directly on the pages. Fonts are matched as closely as possible.} annotate{Highlight, underline, draw and add notes, shapes and stamps. Annotations stay editable in other PDF readers.} add_image{Places a picture, logo or photo on any page; move, resize and rotate it.} whiteout{Covers content with white boxes to hide it visually. The text underneath can still be found; use Redact to remove it for real.} find_replace{Finds a word or phrase in the PDF and replaces every match, keeping the look of the surrounding text.} add_links{Turns selected text or any area of a page into a link to a website, an email address, a phone number or another page. Links can be moved, resized, edited or removed before saving.} sign{Draw, type or import your signature, then place it on the page and adjust its size, position and angle. It is an image signature, not a certificate-based digital signature.} fill_forms{Fills in the text fields, checkboxes and choice lists of interactive PDF forms and saves the completed form.} create_form{Draws fillable text fields, checkboxes and signature fields onto any PDF so others can fill it in.} merge{Combines several PDFs into one file in the order you choose.} split{Splits a PDF into separate files by page ranges, every page or a fixed number of pages.} organize{Reorder, rotate, duplicate and delete pages using thumbnails.} extract_pages{Copies the pages you select into a new PDF and leaves the original unchanged.} crop_pages{Trims the margins of one page or all pages.} insert_pages{Adds blank pages, pages from another PDF or freshly scanned pages at any position.} remove_blank{Finds empty or nearly empty pages and lets you review them before they are deleted.} resize_pages{Scales every page to A4, Letter, Legal, A5 or A3 with the margin you choose.} toc{Creates and edits the bookmarks (table of contents) that PDF readers show in their side panel.} compress{Makes the PDF smaller by optimising images and structure, and shows the real size before and after.} flatten{Merges annotations and form fields into the page so they can no longer be changed.} repair{Rebuilds the internal structure of a PDF that won’t open or displays incorrectly.} grayscale{Creates a gray or pure black-and-white copy of the PDF and keeps the text selectable.} pdf_to_jpg{Saves each page as a JPG image at the resolution you choose.} pdf_to_png{Saves each page as a lossless PNG image.} pdf_to_text{Exports all the text of the PDF as a plain TXT file.} extract_images{Saves the pictures embedded in a PDF as separate image files, skipping duplicates.} pdfa{Makes a PDF/A copy for long-term archiving, with its appearance fixed so it looks the same in years to come.} office_to_pdf{Converts Word, Excel and PowerPoint files (DOCX, XLSX, PPTX) to PDF on your phone.} pdf_to_office{Converts a PDF into an editable Word document, Excel spreadsheet or PowerPoint presentation. You see what will be kept before converting.} protect{Encrypts the PDF with a password (AES-256) and can block printing or copying.} unlock{Removes the password from a PDF you are allowed to open, using the correct password.} redact{Mark areas or search for words, adjust the black boxes, then permanently remove the content underneath so it can’t be recovered.} metadata{Shows and removes hidden document properties such as author, title, creator app and dates.} watermark{Adds CONFIDENTIAL, DRAFT, COPY or your own text across pages, with the colour, angle and opacity you choose.} page_numbers{Adds page numbers in any corner or the centre, with the format, size and starting number you choose.} header_footer{Builds headers and footers with left, centre and right zones for text, logos, dates, file names and page numbers, with a live preview.} stamp{Places a framed stamp such as APPROVED, REJECTED, REVIEWED, DRAFT or your own text, optionally with today’s date.} letterhead{Places your letterhead PDF or an image behind every page, or only behind the first page.} ocr{Recognises the text in scanned pages and photos on your phone so you can copy and edit it.} searchable_pdf{Adds an invisible text layer to scanned pages so the PDF can be searched and its text copied.} ask_pdf{Ask questions in your own words and get answers based only on the document, with the pages they come from.} summarize{Summarises the document and lists key points, dates and amounts, each linked to its page.} tasks{Lists the tasks, obligations and deadlines in a document, with who is responsible and the page each comes from.} compare{Compares two versions of a PDF and shows the added, removed and changed text.} extract_tables{Detects tables on the pages and exports them to CSV for spreadsheets.} receipt_extract{Reads the vendor, date, total and tax from receipts and exports them as CSV.} translate{Translates the text of the document into another language and saves it as a new PDF.} study{Creates study material from a PDF: notes, flashcards, quizzes, practice and exam questions, glossaries, outlines and more, each linked to its page.} multi_ai{Ask one question across several documents and get an answer that names the document and page for each fact.} other{}}'**
  String toolAbout(String id);

  /// One typical use of a tool, by tool id (info sheet).
  ///
  /// In en, this message translates to:
  /// **'{id, select, reader{Open a contract from your email and search it for “termination”.} read_aloud{Listen to a report on your commute.} reading_mode{Read a long chapter in bed at night.} scan{Scan a signed contract and send it back as a PDF.} duplex_scan{Digitise a pile of double-sided letters in one go.} high_speed_scan{Scan a 20-page handout in a minute.} id_scan{Send a copy of your ID card to a landlord.} receipt_scan{Keep the receipts from a business trip for reimbursement.} book_scan{Scan a chapter of a library book.} image_to_pdf{Combine photos of your homework into one PDF.} text_to_pdf{Turn a quick note into a PDF you can share.} web_to_pdf{Keep an online article to read offline.} edit_text{Fix a typo in a PDF invoice.} annotate{Mark up a draft with comments for a colleague.} add_image{Add your company logo to a quotation.} whiteout{Hide a handwritten note before printing.} find_replace{Change “2025” to “2026” across a price list.} add_links{Make the website address in a brochure clickable.} sign{Sign a rental agreement and send it back.} fill_forms{Complete a job application form on your phone.} create_form{Make a registration form people can fill in on their phones.} merge{Join a cover letter, CV and certificates into one file.} split{Separate the chapters of a manual.} organize{Put scanned pages back in the right order.} extract_pages{Send only page 3 of a long report.} crop_pages{Remove wide white margins before printing.} insert_pages{Add a scanned, signed page into a contract.} remove_blank{Clean up a scan that included blank back sides.} resize_pages{Change a US Letter document to A4 before printing.} toc{Add chapter bookmarks to a long thesis.} compress{Shrink a scan to fit an email attachment limit.} flatten{Lock a completed form before sending it.} repair{Recover a PDF whose download was cut off.} grayscale{Save ink when printing colour slides.} pdf_to_jpg{Post one page of a flyer on social media.} pdf_to_png{Get a sharp image of a diagram.} pdf_to_text{Copy the text of a report into a notes app.} extract_images{Get the product photos out of a catalogue.} pdfa{Archive invoices for your accountant.} office_to_pdf{Turn a Word CV into a PDF before applying for a job.} pdf_to_office{Edit the text of a PDF letter in Word.} protect{Protect a payslip before emailing it.} unlock{Remove the password from a bank statement you open often.} redact{Remove personal data before sharing a document.} metadata{Remove your name from a file before publishing it.} watermark{Mark a proposal as DRAFT.} page_numbers{Number the pages of a printed booklet.} header_footer{Put your logo at the top and “Page 2 of 14” at the bottom.} stamp{Mark an invoice as APPROVED.} letterhead{Put a plain letter on company letterhead.} ocr{Copy a paragraph from a scanned book page.} searchable_pdf{Make a scanned archive searchable.} ask_pdf{Ask “What is the notice period?” about a contract.} summarize{Get the gist of a 40-page report.} tasks{See what you must do, and by when, in a lease.} compare{Check what changed in a revised contract.} extract_tables{Get a price table into Excel.} receipt_extract{Prepare an expense report.} translate{Read a German contract in English.} study{Revise a course chapter with flashcards and a practice quiz.} multi_ai{Compare the prices in three quotes.} other{}}'**
  String toolUseCase(String id);

  /// No description provided for @successSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String successSavedTo(String path);

  /// No description provided for @saveFolderLost.
  ///
  /// In en, this message translates to:
  /// **'Paperly can no longer write to {folder}. Choose the folder again in Settings.'**
  String saveFolderLost(String folder);

  /// No description provided for @saveFolderAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should Paperly save your files?'**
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
  /// **'Only inside Paperly'**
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
  /// **'Converted on your phone into an editable Word document: text keeps its fonts, sizes, weight, colours and place on the page; coloured areas, lines, table borders, pictures (with transparency) and the header/footer are kept, and tables stay real tables. Charts and drawn logos are not redrawn.'**
  String get convertFidelityLayoutDocx;

  /// No description provided for @convertFidelityLayoutPptx.
  ///
  /// In en, this message translates to:
  /// **'Converted on your phone: one slide per page. Pictures, shapes and colours stay as they are, and all the text becomes editable text boxes in place.'**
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
  /// **'Paperly Indigo'**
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

  /// No description provided for @settingsAppLockSub.
  ///
  /// In en, this message translates to:
  /// **'Require fingerprint or face unlock when Paperly opens. Your screen lock works as a fallback.'**
  String get settingsAppLockSub;

  /// No description provided for @settingsAppLockCredential.
  ///
  /// In en, this message translates to:
  /// **'No fingerprint or face is set up: Paperly will ask for your screen lock (PIN, pattern or password).'**
  String get settingsAppLockCredential;

  /// No description provided for @settingsAppLockNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Set up a fingerprint, face or screen lock in Android settings to use this.'**
  String get settingsAppLockNotEnrolled;

  /// No description provided for @settingsAppLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device has no biometric sensor and no screen lock, so Paperly can\'t be locked.'**
  String get settingsAppLockUnavailable;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Paperly'**
  String get appLockReason;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Paperly is locked'**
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
  /// **'Choose a photo or image of your signature. Paperly trims the empty margins around it.'**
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
  /// **'Ads keep Paperly free'**
  String get adPanelNote;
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
