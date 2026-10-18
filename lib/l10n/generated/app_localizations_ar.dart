// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'PDF NOVA';

  @override
  String get tagline => 'كل ما تحتاجه للعمل على مستنداتك.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navFiles => 'الملفات';

  @override
  String get navTools => 'الأدوات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonDone => 'تم';

  @override
  String get commonOpen => 'فتح';

  @override
  String get commonShare => 'مشاركة';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonRename => 'إعادة تسمية';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonApply => 'تطبيق';

  @override
  String get commonCopy => 'نسخ';

  @override
  String get commonCopied => 'تم النسخ إلى الحافظة';

  @override
  String get commonSeeAll => 'عرض الكل';

  @override
  String get commonManage => 'إدارة';

  @override
  String get commonSearch => 'بحث';

  @override
  String get commonNext => 'التالي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonUndo => 'تراجع';

  @override
  String get commonRedo => 'إعادة';

  @override
  String get commonSaveToDevice => 'حفظ على الجهاز';

  @override
  String get commonSavedToDevice => 'تم الحفظ على جهازك';

  @override
  String get commonAllPages => 'كل الصفحات';

  @override
  String commonPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صفحة', few: '$count صفحات', two: 'صفحتان', one: 'صفحة واحدة', zero: 'لا صفحات');
    return '$_temp0';
  }

  @override
  String commonPageOf(int page, int total) {
    return 'الصفحة $page من $total';
  }

  @override
  String get commonNotAvailable => 'غير متاح بعد';

  @override
  String get commonRequiresNetwork => 'يتطلب اتصالاً بالإنترنت';

  @override
  String get commonOnDevice => 'على الجهاز';

  @override
  String get commonLearnMore => 'اعرف المزيد';

  @override
  String get commonYes => 'نعم';

  @override
  String get commonNo => 'لا';

  @override
  String get commonOptional => 'اختياري';

  @override
  String get commonSelectDocument => 'اختر مستندًا';

  @override
  String get commonImportFromDevice => 'استيراد من الجهاز';

  @override
  String get commonNoDocumentsYet => 'لا توجد مستندات في مكتبتك بعد';

  @override
  String commonFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تم تحديد $count عنصرًا', few: 'تم تحديد $count عناصر', two: 'تم تحديد عنصرين', one: 'تم تحديد عنصر واحد');
    return '$_temp0';
  }

  @override
  String get profileTooltip => 'PDF NOVA الخاص بك';

  @override
  String get profileTitle => 'PDF NOVA الخاص بك';

  @override
  String get profilePlanFree => 'الخطة المجانية';

  @override
  String get profilePlanPremium => 'PDF NOVA Pro';

  @override
  String profileCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تتبقى $count عملية مجانية',
      few: 'تتبقى $count عمليات مجانية',
      two: 'تتبقى عمليتان مجانيتان',
      one: 'تتبقى عملية مجانية واحدة',
      zero: 'لم تتبقَّ عمليات مجانية',
    );
    return '$_temp0';
  }

  @override
  String get profileNoAccount => 'لا حاجة إلى حساب. تبقى مستنداتك على هذا الجهاز ما لم تختر ميزة سحابية.';

  @override
  String get homeSearchHint => 'ابحث في المستندات والأدوات والمسوحات...';

  @override
  String get homeQuickActions => 'إجراءات سريعة';

  @override
  String get homeOnDevice => 'على الجهاز';

  @override
  String get qaScan => 'مسح';

  @override
  String get qaOpenPdf => 'فتح PDF';

  @override
  String get qaSign => 'توقيع';

  @override
  String get qaEdit => 'تعديل PDF';

  @override
  String get homeAskTitle => 'اسأل ملف PDF';

  @override
  String get homeAskBody => 'لخّص الملفات المعقدة، واستخرج البنود، أو اطرح أسئلة حول أي مستند.';

  @override
  String get homeAskActions => 'البحث عن المهام المطلوبة';

  @override
  String get homeRecent => 'المستندات الأخيرة';

  @override
  String get homePopularTools => 'أدوات شائعة';

  @override
  String get homeUtilitySuite => 'مجموعة الأدوات';

  @override
  String get homeStorageTitle => 'مكتبة PDF NOVA';

  @override
  String homeStorageUsed(String size) {
    return '$size مستخدمة على هذا الجهاز';
  }

  @override
  String get homeEmptyTitle => 'مساحة عملك جاهزة';

  @override
  String get homeEmptyBody => 'افتح ملف PDF أو امسح مستندك الأول. كل شيء يبقى على هذا الجهاز.';

  @override
  String get filesTitle => 'الملفات';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ملفًا', few: '$count ملفات', two: 'ملفان', one: 'ملف واحد', zero: 'لا ملفات');
    return '$_temp0';
  }

  @override
  String get filesSearchHint => 'ابحث في الملفات والمجلدات والوسوم…';

  @override
  String filesDeviceStorage(String free) {
    return 'تخزين الجهاز ($free متاحة)';
  }

  @override
  String get filesLocalOnly => 'محلي فقط';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterPdfs => 'ملفات PDF';

  @override
  String get filterScans => 'المسوحات';

  @override
  String get filterConverted => 'المحوّلة';

  @override
  String get filterSigned => 'الموقّعة';

  @override
  String get filterFavorites => 'المفضلة';

  @override
  String get filesQuickFolders => 'مجلدات سريعة';

  @override
  String get filesNewFolder => 'مجلد جديد';

  @override
  String get filesFolderName => 'اسم المجلد';

  @override
  String filesFolderFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ملفًا', few: '$count ملفات', two: 'ملفان', one: 'ملف واحد', zero: 'فارغ');
    return '$_temp0';
  }

  @override
  String get filesRecentDocuments => 'المستندات الأخيرة';

  @override
  String get filesAddDocument => 'إضافة مستند';

  @override
  String get filesListView => 'عرض القائمة';

  @override
  String get filesGridView => 'عرض الشبكة';

  @override
  String get filesSort => 'ترتيب';

  @override
  String get sortRecent => 'المفتوحة مؤخرًا';

  @override
  String get sortOldest => 'الأقدم';

  @override
  String get sortNameAz => 'الاسم أ–ي';

  @override
  String get sortNameZa => 'الاسم ي–أ';

  @override
  String get sortLargest => 'الأكبر حجمًا';

  @override
  String get sortSmallest => 'الأصغر حجمًا';

  @override
  String get filesEmptyTitle => 'لا توجد ملفات بعد';

  @override
  String get filesEmptyBody => 'استورد ملف PDF من جهازك أو امسح مستندًا للبدء.';

  @override
  String get filesNoResultsTitle => 'لا نتائج';

  @override
  String filesNoResultsBody(String query) {
    return 'لا شيء يطابق «$query». جرّب اسمًا أو وسمًا أو فئة أخرى.';
  }

  @override
  String get filesAllFolders => 'كل الملفات';

  @override
  String get filesDeleteFolder => 'حذف المجلد';

  @override
  String get filesDeleteFolderBody => 'سيُحذف المجلد. تبقى المستندات التي بداخله في مكتبتك.';

  @override
  String get docActionOpen => 'فتح';

  @override
  String get docActionRename => 'إعادة تسمية';

  @override
  String get docActionFavorite => 'إضافة إلى المفضلة';

  @override
  String get docActionUnfavorite => 'إزالة من المفضلة';

  @override
  String get docActionShare => 'مشاركة';

  @override
  String get docActionDuplicate => 'تكرار';

  @override
  String get docActionMove => 'نقل إلى مجلد';

  @override
  String get docActionTags => 'الفئة والوسوم';

  @override
  String get docActionDetails => 'التفاصيل';

  @override
  String get docActionDelete => 'حذف';

  @override
  String get docActionSaveToDevice => 'حفظ نسخة على الجهاز';

  @override
  String get docRenameTitle => 'إعادة تسمية المستند';

  @override
  String get docRenameHint => 'اسم المستند';

  @override
  String get docDeleteTitle => 'حذف هذا المستند؟';

  @override
  String docDeleteBody(String name) {
    return 'سيُحذف «$name» نهائيًا من PDF NOVA. لا تتأثر النسخ التي حفظتها في مكان آخر.';
  }

  @override
  String get docMoveTitle => 'نقل إلى مجلد';

  @override
  String get docMoveNone => 'بلا مجلد';

  @override
  String get docDuplicated => 'تم إنشاء نسخة';

  @override
  String get docDetailsTitle => 'تفاصيل المستند';

  @override
  String get docDetailsName => 'الاسم';

  @override
  String get docDetailsSize => 'الحجم';

  @override
  String get docDetailsPages => 'الصفحات';

  @override
  String get docDetailsType => 'النوع';

  @override
  String get docDetailsCreated => 'تاريخ الإضافة';

  @override
  String get docDetailsModified => 'آخر تعديل';

  @override
  String get docDetailsOpened => 'آخر فتح';

  @override
  String get docDetailsSource => 'المصدر';

  @override
  String get docDetailsCategory => 'الفئة';

  @override
  String get docDetailsTags => 'الوسوم';

  @override
  String get docDetailsLocation => 'مخزّن في';

  @override
  String get docDetailsLocationValue => 'مكتبة PDF NOVA الخاصة (هذا الجهاز)';

  @override
  String get docTagsTitle => 'الفئة والوسوم';

  @override
  String get docTagsHint => 'أضف وسومًا مفصولة بفواصل';

  @override
  String get docCategoryNone => 'بلا فئة';

  @override
  String docCategorySuggested(String category) {
    return 'مقترح: $category';
  }

  @override
  String get tagEncrypted => 'مشفّر';

  @override
  String get tagSigned => 'موقّع';

  @override
  String get tagOcr => 'جاهز للتعرّف الضوئي';

  @override
  String get tagScanned => 'ممسوح';

  @override
  String get tagConverted => 'محوّل';

  @override
  String get tagEdited => 'معدّل';

  @override
  String get categoryReceipts => 'إيصالات';

  @override
  String get categoryInvoices => 'فواتير';

  @override
  String get categoryContracts => 'عقود';

  @override
  String get categoryIdDocuments => 'وثائق الهوية';

  @override
  String get categorySchool => 'الدراسة';

  @override
  String get categoryWork => 'العمل';

  @override
  String get categoryForms => 'نماذج';

  @override
  String get categoryBooks => 'كتب';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get sourceImported => 'مستورد';

  @override
  String get sourceScan => 'مسح';

  @override
  String get sourceConverted => 'محوّل';

  @override
  String get sourceSigned => 'موقّع';

  @override
  String get sourceEdited => 'معدّل';

  @override
  String get sourceMerged => 'مدمج';

  @override
  String get sourceSplit => 'مقسّم';

  @override
  String get sourceCompressed => 'مضغوط';

  @override
  String get sourceOcr => 'تعرّف ضوئي';

  @override
  String get sourceRedacted => 'منقّح';

  @override
  String get sourceProtected => 'محمي';

  @override
  String get toolsTitle => 'كل الأدوات';

  @override
  String toolsSubtitle(int count) {
    return '$count أداة للمستندات، تعمل دون اتصال أولاً';
  }

  @override
  String get toolsProFree => 'PRO ومجاني';

  @override
  String get toolsSearchHint => 'ابحث عن أداة (مثل ضغط، توقيع، OCR)';

  @override
  String toolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count أداة', few: '$count أدوات', two: 'أداتان', one: 'أداة واحدة');
    return '$_temp0';
  }

  @override
  String get toolsNoResults => 'لا توجد أداة تطابق بحثك';

  @override
  String get toolsRecent => 'المستخدمة مؤخرًا';

  @override
  String get toolDisabledNeedsBackend => 'يتطلب خدمة PDF NOVA السحابية (غير مهيأة)';

  @override
  String get toolDisabledNotReady => 'قريبًا';

  @override
  String get catRead => 'القراءة';

  @override
  String get catCreate => 'الإنشاء والالتقاط';

  @override
  String get catEdit => 'التعديل والتعليق';

  @override
  String get catSign => 'التوقيع والتعبئة';

  @override
  String get catOrganize => 'تنظيم الصفحات';

  @override
  String get catOptimize => 'التحسين والإصلاح';

  @override
  String get catConvert => 'تحويل الملفات';

  @override
  String get catSecurity => 'الخصوصية والأمان';

  @override
  String get catDesign => 'تصميم المستند';

  @override
  String get catSmart => 'الذكاء الاصطناعي والتعرّف الضوئي';

  @override
  String get chipAll => 'الكل';

  @override
  String get chipCreate => 'إنشاء';

  @override
  String get chipEdit => 'تعديل';

  @override
  String get chipConvert => 'تحويل';

  @override
  String get chipOptimize => 'تحسين';

  @override
  String get chipOrganize => 'تنظيم';

  @override
  String get chipSecurity => 'أمان';

  @override
  String get chipSmart => 'ذكي';

  @override
  String get toolReader => 'قارئ PDF';

  @override
  String get toolReaderSub => 'افتح واقرأ أي ملف PDF';

  @override
  String get toolReadAloud => 'القراءة بصوت عالٍ والقارئ الصوتي';

  @override
  String get toolReadAloudSub => 'استمع إلى PDF أو احفظه بصيغة MP3';

  @override
  String get toolReadingMode => 'وضع القراءة';

  @override
  String get toolReadingModeSub => 'قراءة نظيفة بملء الشاشة مع وضع ليلي';

  @override
  String get toolScan => 'مسح إلى PDF';

  @override
  String get toolScanSub => 'امسح مستندات متعددة الصفحات بالكاميرا';

  @override
  String get toolHighSpeedScan => 'مسح سريع';

  @override
  String get toolHighSpeedScanSub => 'التقاط تلقائي لرزمة صفحات دون لمس';

  @override
  String get toolIdScan => 'مسح الهوية';

  @override
  String get toolIdScanSub => 'وجها بطاقة الهوية على صفحة واحدة';

  @override
  String get toolReceiptScan => 'مسح الإيصالات';

  @override
  String get toolReceiptScanSub => 'التقط الإيصالات واستخرج المبالغ';

  @override
  String get toolBookScan => 'مسح الكتب';

  @override
  String get toolBookScanSub => 'امسح الكتب المفتوحة وافصل الصفحات المتقابلة';

  @override
  String get toolImageToPdf => 'صورة إلى PDF';

  @override
  String get toolImageToPdfSub => 'حوّل JPG وPNG وWEBP إلى PDF';

  @override
  String get toolTextToPdf => 'نص إلى PDF';

  @override
  String get toolTextToPdfSub => 'اكتب نصًا أو الصقه في ملف PDF نظيف';

  @override
  String get toolWebToPdf => 'صفحة ويب إلى PDF';

  @override
  String get toolWebToPdfSub => 'احفظ صفحة ويب عامة بصيغة PDF';

  @override
  String get toolEditText => 'تعديل PDF';

  @override
  String get toolEditTextSub => 'غيّر النص وأضف نصًا وصورًا';

  @override
  String get toolAnnotate => 'التعليق على PDF';

  @override
  String get toolAnnotateSub => 'تظليل ورسم وملاحظات وأشكال وأختام';

  @override
  String get toolAddImage => 'إضافة صورة';

  @override
  String get toolAddImageSub => 'ضع الصور على الصفحات وغيّر حجمها';

  @override
  String get toolWhiteout => 'تغطية بالأبيض';

  @override
  String get toolWhiteoutSub => 'تغطية بصرية (غير آمنة)';

  @override
  String get toolSign => 'توقيع PDF';

  @override
  String get toolSignSub => 'ارسم توقيعك أو اكتبه أو استورده';

  @override
  String get toolFillForms => 'تعبئة النماذج';

  @override
  String get toolFillFormsSub => 'أكمل نماذج PDF التفاعلية';

  @override
  String get toolMerge => 'دمج ملفات PDF';

  @override
  String get toolMergeSub => 'اجمع عدة ملفات PDF في ملف واحد';

  @override
  String get toolSplit => 'تقسيم PDF';

  @override
  String get toolSplitSub => 'افصل حسب الصفحات أو النطاقات';

  @override
  String get toolOrganize => 'تنظيم الصفحات';

  @override
  String get toolOrganizeSub => 'أعد الترتيب أو التدوير أو التكرار أو الحذف';

  @override
  String get toolExtractPages => 'استخراج الصفحات';

  @override
  String get toolExtractPagesSub => 'صدّر الصفحات المحددة إلى ملف PDF جديد';

  @override
  String get toolCompress => 'ضغط PDF';

  @override
  String get toolCompressSub => 'صغّر ملف PDF للبريد والرفع';

  @override
  String get toolFlatten => 'تسطيح PDF';

  @override
  String get toolFlattenSub => 'دمج التعليقات والنماذج في الصفحات';

  @override
  String get toolRepair => 'إصلاح وإعادة بناء PDF';

  @override
  String get toolRepairSub => 'أصلح ملف PDF تالفًا';

  @override
  String get toolPdfToJpg => 'PDF إلى JPG';

  @override
  String get toolPdfToJpgSub => 'صدّر الصفحات كصور JPEG';

  @override
  String get toolPdfToPng => 'PDF إلى PNG';

  @override
  String get toolPdfToPngSub => 'صدّر الصفحات كصور PNG دون فقدان';

  @override
  String get toolPdfToText => 'PDF إلى نص';

  @override
  String get toolPdfToTextSub => 'صدّر طبقة النص كملف TXT';

  @override
  String get toolOfficeToPdf => 'Office إلى PDF';

  @override
  String get toolOfficeToPdfSub => 'من Word وExcel وPowerPoint إلى PDF';

  @override
  String get toolPdfToOffice => 'PDF إلى Office';

  @override
  String get toolPdfToOfficeSub => 'PDF إلى Word أو Excel أو PowerPoint قابل للتعديل';

  @override
  String get toolProtect => 'حماية PDF';

  @override
  String get toolProtectSub => 'أضف تشفيرًا بكلمة مرور AES-256';

  @override
  String get toolUnlock => 'فتح قفل PDF';

  @override
  String get toolUnlockSub => 'أزل الحماية باستخدام كلمة المرور الصحيحة';

  @override
  String get toolRedact => 'تنقيح PDF';

  @override
  String get toolRedactSub => 'احذف المحتوى الحساس نهائيًا';

  @override
  String get toolMetadata => 'إزالة البيانات الوصفية';

  @override
  String get toolMetadataSub => 'اعرض أو احذف خصائص المستند';

  @override
  String get toolWatermark => 'علامة مائية';

  @override
  String get toolWatermarkSub => 'أضف «سري» أو «مسودة» أو نصك الخاص';

  @override
  String get toolPageNumbers => 'أرقام الصفحات';

  @override
  String get toolPageNumbersSub => 'أضف أرقام صفحات في أي موضع';

  @override
  String get toolHeaderFooter => 'الرأس والتذييل';

  @override
  String get toolHeaderFooterSub => 'نص وشعارات وتواريخ وأرقام صفحات';

  @override
  String get toolStamp => 'الأختام';

  @override
  String get toolStampSub => 'أختام معتمد أو مسودة أو مخصصة';

  @override
  String get toolOcr => 'التعرّف الضوئي على النص';

  @override
  String get toolOcrSub => 'استخرج نصًا قابلاً للتعديل من المسوحات';

  @override
  String get toolSearchable => 'PDF قابل للبحث';

  @override
  String get toolSearchableSub => 'اجعل الصفحات الممسوحة قابلة للبحث والنسخ';

  @override
  String get toolTranslate => 'ترجمة';

  @override
  String get toolTranslateSub => 'ترجم نص ملف PDF إلى لغة أخرى';

  @override
  String get toolAskPdf => 'اسأل PDF';

  @override
  String get toolAskPdfSub => 'إجابات مع أرقام الصفحات';

  @override
  String get toolSummarize => 'تلخيص PDF';

  @override
  String get toolSummarizeSub => 'النقاط الأساسية والتواريخ والمبالغ مع الصفحات';

  @override
  String get toolCompare => 'مقارنة ملفات PDF';

  @override
  String get toolCompareSub => 'قارن ملفي PDF واعرف ما تغيّر';

  @override
  String get toolExtractTables => 'استخراج الجداول';

  @override
  String get toolExtractTablesSub => 'صدّر جداول ملف PDF بصيغة CSV';

  @override
  String get toolStudy => 'أدوات الدراسة بالذكاء الاصطناعي';

  @override
  String get toolStudySub => 'ملاحظات وبطاقات واختبارات من ملف PDF';

  @override
  String get toolMultiAi => 'اسأل عدة ملفات PDF';

  @override
  String get toolMultiAiSub => 'اطرح سؤالًا على عدة ملفات PDF';

  @override
  String get toolReceiptExtract => 'استخراج بيانات الإيصال';

  @override
  String get toolReceiptExtractSub => 'التاجر والتاريخ والمجموع والضريبة إلى CSV';

  @override
  String get badgeHd => 'HD';

  @override
  String get badgeEsign => 'توقيع إلكتروني';

  @override
  String get badgeOnDevice => 'على الجهاز';

  @override
  String get badgeAes => 'AES-256';

  @override
  String get badgeAi => 'مساعد ذكي';

  @override
  String get badgeCloud => 'سحابي';

  @override
  String get badgeNew => 'جديد';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSubtitle => 'التفضيلات والخصوصية والمعالجة على الجهاز';

  @override
  String get settingsPlanFree => 'مجاني';

  @override
  String get settingsPlanPro => 'عضو Pro';

  @override
  String get settingsStatDocs => 'المستندات';

  @override
  String get settingsStatExports => 'التصديرات';

  @override
  String get settingsStatCloud => 'الرفع إلى السحابة';

  @override
  String get settingsStatCloudValue => 'متوقف';

  @override
  String get settingsStatCloudOn => 'بموافقتك';

  @override
  String get settingsUpgrade => 'الترقية';

  @override
  String get settingsManage => 'إدارة';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsTheme => 'سمة الواجهة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsDocuments => 'المستندات والتحويل';

  @override
  String get settingsViewerMode => 'وضع العرض الافتراضي';

  @override
  String get viewerContinuous => 'تمرير متواصل';

  @override
  String get viewerHorizontal => 'صفحات أفقية';

  @override
  String get viewerSingle => 'صفحة واحدة';

  @override
  String get settingsSaveLocation => 'موقع الحفظ الافتراضي';

  @override
  String get settingsScanQuality => 'إعداد جودة المسح';

  @override
  String get scanQualityStandard => 'قياسية (150 DPI)';

  @override
  String get scanQualityHigh => 'عالية (200 DPI)';

  @override
  String get scanQualityMax => 'فائق الدقة (300 نقطة/بوصة)';

  @override
  String get settingsCompression => 'ضغط PDF الافتراضي';

  @override
  String get compressionLight => 'خفيف';

  @override
  String get compressionBalanced => 'متوازن';

  @override
  String get compressionMaximum => 'أقصى';

  @override
  String get settingsOcrLanguage => 'لغة التعرّف الضوئي';

  @override
  String get ocrAuto => 'تلقائي';

  @override
  String get langEnglish => 'الإنجليزية';

  @override
  String get langFrench => 'الفرنسية';

  @override
  String get langArabic => 'العربية';

  @override
  String get langSpanish => 'الإسبانية';

  @override
  String get langGerman => 'الألمانية';

  @override
  String get langItalian => 'الإيطالية';

  @override
  String get settingsPrivacy => 'الخصوصية والمعالجة';

  @override
  String get settingsLocalFirst => 'محلي أولاً';

  @override
  String get settingsCloudProcessing => 'المعالجة السحابية';

  @override
  String get settingsCloudProcessingSub => 'السؤال قبل كل مهمة سحابية';

  @override
  String get settingsCloudNote => 'تتم المعالجة على هذا الجهاز. لا يُرسل المحتوى إلى PDF NOVA إلا عند تأكيدك مهمة ذكاء اصطناعي أو سحابية.';

  @override
  String get settingsAutoPurge => 'حذف الملفات المؤقتة تلقائيًا';

  @override
  String get settingsAutoPurgeSub => 'يحذف الملفات المؤقتة بعد 24 ساعة';

  @override
  String get settingsStorage => 'المساحة المستخدمة';

  @override
  String settingsStorageSub(String size) {
    return '$size من الملفات المؤقتة';
  }

  @override
  String get settingsClear => 'مسح';

  @override
  String settingsCleared(String size) {
    return 'تم تحرير $size';
  }

  @override
  String get settingsSmartCategories => 'الفئات الذكية';

  @override
  String get settingsSmartCategoriesSub => 'من أسماء الملفات ونصوصها';

  @override
  String get settingsAdPrivacy => 'خيارات خصوصية الإعلانات';

  @override
  String get settingsAi => 'تفضيلات المساعد الذكي';

  @override
  String get settingsAiEngine => 'محرك الذكاء الاصطناعي';

  @override
  String get settingsAiEngineCloud => 'سحابة PDF NOVA (يسأل قبل الإرسال)';

  @override
  String get settingsAiEngineOff => 'غير مهيأ — البحث عن المقاطع على الجهاز فقط';

  @override
  String get settingsAiRetention => 'سياسة الاحتفاظ بالبيانات';

  @override
  String get settingsAiRetentionValue => 'لا تدريب على ملفاتك';

  @override
  String get settingsAiConsentReset => 'إعادة تعيين موافقة الذكاء الاصطناعي';

  @override
  String get settingsGeneral => 'عام وقانوني';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageSystem => 'لغة النظام';

  @override
  String get settingsHelp => 'المساعدة والدعم';

  @override
  String get settingsPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get settingsTerms => 'شروط الخدمة';

  @override
  String get settingsAbout => 'حول PDF NOVA';

  @override
  String get settingsReading => 'القراءة';

  @override
  String get settingsKeepAwake => 'إبقاء الشاشة مضاءة أثناء القراءة';

  @override
  String get settingsNightReading => 'مرشّح القراءة الليلية';

  @override
  String get settingsNightReadingSub => 'يعتّم الشاشة دون تعديل الملفات';

  @override
  String settingsVersion(String version) {
    return 'PDF NOVA لأندرويد • الإصدار $version';
  }

  @override
  String get settingsFooter => 'بنية محلية أولاً • تبقى مستنداتك على جهازك';

  @override
  String get settingsPremiumState => 'الإعلانات والاشتراك المميز';

  @override
  String get settingsPremiumActive => 'Pro مفعّل — بلا إعلانات وعمليات غير محدودة';

  @override
  String get settingsDebugPremium => 'المطوّر: محاكاة Pro';

  @override
  String get aboutTitle => 'حول PDF NOVA';

  @override
  String get aboutBody => 'PDF NOVA مساحة عمل محلية للمستندات لقراءة ملفات PDF ومسحها وتعديلها وتوقيعها وتحويلها.';

  @override
  String get aboutLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get helpTitle => 'المساعدة والدعم';

  @override
  String get helpFaqOpen => 'كيف أفتح ملف PDF من تطبيق آخر؟';

  @override
  String get helpFaqOpenA => 'اختر «فتح باستخدام» أو «مشاركة» في أي تطبيق ثم اختر PDF NOVA. يُنسخ الملف إلى مكتبة PDF NOVA الخاصة بك.';

  @override
  String get helpFaqCredits => 'ما هي العمليات المجانية؟';

  @override
  String get helpFaqCreditsA =>
      'القراءة والبحث والإشارات المرجعية مجانية دائمًا. إنشاء مستند جديد (مسح، دمج، ضغط…) يستهلك عملية مجانية واحدة. تبدأ بثلاث عمليات؛ شاهد إعلانًا قصيرًا لفتح عمليتين إضافيتين، أو اشترك في Pro لاستخدام غير محدود.';

  @override
  String get helpFaqPrivacy => 'هل تُرفع مستنداتي؟';

  @override
  String get helpFaqPrivacyA => 'لا. كل شيء يعمل على جهازك. لا يرسل المحتوى إلا الذكاء الاصطناعي والتحويل السحابي، وبعد تأكيدك فقط.';

  @override
  String get helpFaqRedact => 'هل التنقيح نهائي؟';

  @override
  String get helpFaqRedactA => 'نعم. تُعاد بناء الصفحات المنقّحة كصور بعد إزالة المناطق المحددة، ثم يتحقق PDF NOVA من أن النص لم يعد قابلاً للاستخراج.';

  @override
  String get helpContact => 'التواصل مع الدعم';

  @override
  String get splashLoading => 'جارٍ تجهيز مساحة عملك';

  @override
  String get onbSkip => 'تخطٍّ';

  @override
  String get onbGetStarted => 'ابدأ';

  @override
  String get onbPrivacyTitle => 'مستنداتك تبقى لك';

  @override
  String get onbPrivacyBody => 'يعمل PDF NOVA على جهازك. لا يُرفع أي شيء إلا إذا اخترت ميزة سحابية، وسيُطلب منك التأكيد أولاً.';

  @override
  String get onbScanTitle => 'امسح أي شيء فورًا';

  @override
  String get onbScanBody => 'اكتشاف تلقائي لحواف الصفحة، وتصحيح المنظور، وتنظيف الصورة، وتصدير ملفات PDF واضحة متعددة الصفحات.';

  @override
  String get onbAiTitle => 'اسأل مستنداتك';

  @override
  String get onbAiBody => 'اعثر على الإجابات مع أرقام الصفحات، ولخّص الملفات الطويلة، وادرس بذكاء أكبر.';

  @override
  String get errFileNotFound => 'تعذّر العثور على الملف. ربما نُقل أو حُذف.';

  @override
  String get errPermissionDenied => 'لا يملك PDF NOVA إذنًا للقيام بذلك.';

  @override
  String get errUnsupportedFile => 'نوع الملف هذا غير مدعوم.';

  @override
  String get errCorruptPdf => 'يبدو أن ملف PDF هذا تالف وتعذّر فتحه.';

  @override
  String get errEncryptedPdf => 'ملف PDF هذا محمي بكلمة مرور.';

  @override
  String get errIncorrectPassword => 'كلمة المرور غير صحيحة.';

  @override
  String get errOutOfStorage => 'لا توجد مساحة تخزين كافية على هذا الجهاز.';

  @override
  String get errFileTooLarge => 'الملف كبير جدًا لمعالجته على هذا الجهاز.';

  @override
  String get errProcessingFailed => 'حدث خطأ أثناء المعالجة. لم يتغيّر ملفك الأصلي.';

  @override
  String get errConversionFailed => 'لم يكتمل التحويل. لم يتغيّر ملفك الأصلي.';

  @override
  String get errOcrFailed => 'فشل التعرّف على النص في هذا المستند.';

  @override
  String get errCameraUnavailable => 'الكاميرا غير متاحة حاليًا.';

  @override
  String get errAiUnavailable => 'الذكاء الاصطناعي غير متاح. خدمة PDF NOVA غير مهيأة أو يتعذّر الوصول إليها.';

  @override
  String get errAdUnavailable => 'الإعلان غير متاح.';

  @override
  String get errNetworkUnavailable => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get errNotSmaller => 'ملف PDF هذا محسَّن جيدًا بالفعل — لن يصغر بالضغط. احتُفظ بملفك كما هو.';

  @override
  String get errCancelled => 'تم الإلغاء.';

  @override
  String get errInsufficientCredits => 'نفدت عملياتك المجانية.';

  @override
  String get errBillingUnavailable => 'الاشتراكات غير متاحة على هذا الجهاز حاليًا.';

  @override
  String get errRedactionVerification => 'تعذّر التحقق من التنقيح، لذلك لم يُحفظ أي شيء.';

  @override
  String get errTitle => 'حدث خطأ ما';

  @override
  String get permCameraTitle => 'يلزم الوصول إلى الكاميرا';

  @override
  String get permCameraBody => 'يستخدم PDF NOVA الكاميرا لمسح المستندات فقط. تبقى الصور على هذا الجهاز.';

  @override
  String get permOpenSettings => 'فتح الإعدادات';

  @override
  String get permDeniedTitle => 'تم رفض الإذن';

  @override
  String get pickerTitle => 'اختر مستندًا';

  @override
  String get pickerTitleMulti => 'اختر مستندات';

  @override
  String get pickerLibrary => 'من مكتبتك';

  @override
  String pickerUseSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'استخدام $count مستندًا', few: 'استخدام $count مستندات', two: 'استخدام مستندين', one: 'استخدام مستند واحد');
    return '$_temp0';
  }

  @override
  String get processingTitle => 'جارٍ المعالجة…';

  @override
  String processingPage(int page, int total) {
    return 'معالجة الصفحة $page من $total';
  }

  @override
  String get processingSaving => 'جارٍ حفظ مستندك…';

  @override
  String get successTitle => 'تم!';

  @override
  String get successSavedToLibrary => 'تم الحفظ في مكتبة PDF NOVA';

  @override
  String successFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تم إنشاء $count ملفًا', few: 'تم إنشاء $count ملفات', two: 'تم إنشاء ملفين', one: 'تم إنشاء ملف واحد');
    return '$_temp0';
  }

  @override
  String get viewerGoToPage => 'الانتقال إلى صفحة';

  @override
  String get viewerGo => 'انتقال';

  @override
  String get viewerPages => 'الصفحات';

  @override
  String get viewerBookmarks => 'الإشارات المرجعية';

  @override
  String get viewerOutline => 'الفهرس';

  @override
  String get viewerNoBookmarks => 'لا توجد إشارات مرجعية بعد';

  @override
  String get viewerNoBookmarksBody => 'انقر على رمز الإشارة المرجعية أثناء القراءة لحفظ صفحة.';

  @override
  String get viewerNoOutline => 'لا يحتوي هذا المستند على فهرس';

  @override
  String get viewerExitReading => 'الخروج من وضع القراءة';

  @override
  String get viewerLockOrientation => 'قفل الاتجاه';

  @override
  String get viewerMoreTools => 'مزيد من الأدوات';

  @override
  String get viewerPrint => 'طباعة';

  @override
  String get viewerOpenLink => 'فتح رابط خارجي؟';

  @override
  String get viewerReadingProgress => 'تقدّم القراءة';

  @override
  String get viewerAddBookmark => 'إضافة إشارة مرجعية لهذه الصفحة';

  @override
  String get viewerRemoveBookmark => 'إزالة الإشارة المرجعية';

  @override
  String get viewerMore => 'مزيد من الخيارات';

  @override
  String get viewerSearchHint => 'ابحث في المستند';

  @override
  String get viewerNoMatches => 'لا نتائج';

  @override
  String get viewerPrevMatch => 'النتيجة السابقة';

  @override
  String get viewerNextMatch => 'النتيجة التالية';

  @override
  String get viewerAnnotate => 'تعليق';

  @override
  String get viewerEditPdf => 'تعديل';

  @override
  String get viewerAskAi => 'اسأل الذكاء الاصطناعي';

  @override
  String get passwordTitle => 'كلمة المرور مطلوبة';

  @override
  String get passwordBody => 'ملف PDF هذا محمي. أدخل كلمة المرور لفتحه. لا يحتفظ PDF NOVA بها أبدًا.';

  @override
  String get passwordHint => 'كلمة المرور';

  @override
  String get passwordShow => 'إظهار كلمة المرور';

  @override
  String get passwordHide => 'إخفاء كلمة المرور';

  @override
  String get premiumAccess => 'الوصول إلى PDFNOVA PRO';

  @override
  String get premiumHeadline => 'أنجز المزيد بمستنداتك.';

  @override
  String get premiumSub => 'عمليات غير محدودة على المستندات، بلا إعلانات، مع الوصول إلى المساعد الذكي.';

  @override
  String get premiumBenefitNoAds => 'بلا إعلانات أبدًا';

  @override
  String get premiumBenefitNoAdsBody => 'لا فتح بالإعلانات ولا إعلانات بينية — عملك فقط.';

  @override
  String get premiumBenefitUnlimited => 'عمليات غير محدودة';

  @override
  String get premiumBenefitUnlimitedBody => 'امسح وادمج واضغط ووقّع وحوّل وصدّر كما تشاء.';

  @override
  String get premiumBenefitAi => 'المساعد الذكي';

  @override
  String get premiumBenefitAiBody => 'ملخصات، وأسئلة وأجوبة مع أرقام الصفحات، وأدوات دراسة، وأسئلة عبر عدة ملفات PDF (ضمن حدود الاستخدام العادل).';

  @override
  String get premiumBenefitOcr => 'التعرّف الضوئي وملفات PDF قابلة للبحث';

  @override
  String get premiumBenefitOcrBody => 'حوّل المسوحات إلى مستندات قابلة للبحث والتحديد على الجهاز.';

  @override
  String get premiumBenefitSign => 'توقيع غير محدود';

  @override
  String get premiumBenefitSignBody => 'وقّع واكتب الأحرف الأولى والتاريخ على ما تحتاجه من مستندات.';

  @override
  String get premiumYearly => 'سنوي';

  @override
  String get premiumMonthly => 'شهري';

  @override
  String premiumPerYear(String price) {
    return '$price / سنة';
  }

  @override
  String premiumPerMonth(String price) {
    return '$price / شهر';
  }

  @override
  String premiumSave(int percent) {
    return 'وفّر $percent%';
  }

  @override
  String get premiumCancelAnytime => 'يمكنك الإلغاء في أي وقت من Google Play.';

  @override
  String get premiumSubscribe => 'اشترك';

  @override
  String get premiumProcessing => 'جارٍ المعالجة…';

  @override
  String get premiumContinueFree => 'المتابعة بالإصدار المجاني';

  @override
  String get premiumRestore => 'استعادة المشتريات';

  @override
  String get premiumUnavailable => 'الاشتراكات غير متاحة بعد على هذا الإصدار أو الجهاز. يبقى PDF NOVA قابلاً للاستخدام مجانًا بالكامل.';

  @override
  String get premiumWelcome => 'مرحبًا بك في PDF NOVA Pro';

  @override
  String get premiumWelcomeBody => 'اختفت الإعلانات وأصبحت عملياتك غير محدودة.';

  @override
  String get premiumFailed => 'لم تكتمل عملية الشراء. لم يُخصم منك أي مبلغ.';

  @override
  String get premiumCancelled => 'أُلغيت عملية الشراء.';

  @override
  String get premiumNothingToRestore => 'لم يُعثر على مشتريات سابقة لحساب Google هذا.';

  @override
  String get rewardTitle => 'استخدمت عملياتك المجانية';

  @override
  String rewardWatch(int count) {
    return 'شاهد الإعلان • افتح $count';
  }

  @override
  String get rewardViewPremium => 'عرض الاشتراك المميز';

  @override
  String get rewardFootnote => 'PDF NOVA مدعوم بالإعلانات • يبقى مستندك مفتوحًا دون تغيير';

  @override
  String get rewardLoading => 'جارٍ تحميل الإعلان…';

  @override
  String get rewardLoadingBody => 'يقدّم Google هذا الإعلان. مدته وزر إغلاقه يتحكم بهما الإعلان.';

  @override
  String get rewardGrantedBody => 'شكرًا لدعمك PDF NOVA. سيتابع التصدير الآن.';

  @override
  String get rewardDismissed => 'أُغلق الإعلان مبكرًا';

  @override
  String get rewardDismissedBody => 'أُغلق الإعلان قبل انتهائه، لذلك لم تُفتح أي عمليات.';

  @override
  String get rewardUnavailableBody => 'تعذّر تحميل إعلان حاليًا. يُحتفظ بمستندك وتعديلاتك — أعد المحاولة، أو اشترك في Pro لعمليات غير محدودة.';

  @override
  String creditHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يستهلك عملية مجانية • تتبقى $count',
      few: 'يستهلك عملية مجانية • تتبقى $count',
      two: 'يستهلك عملية مجانية • تتبقى اثنتان',
      one: 'يستهلك عملية مجانية • تتبقى واحدة',
      zero: 'لم تتبقَّ عمليات مجانية — شاهد إعلانًا لفتح المزيد',
    );
    return '$_temp0';
  }

  @override
  String get outputName => 'اسم الملف الناتج';

  @override
  String get originalsUntouched => 'لا تُعدَّل ملفاتك الأصلية أبدًا — ينشئ PDF NOVA مستندًا جديدًا.';

  @override
  String get reorderHandle => 'اسحب لإعادة الترتيب';

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String get selectNone => 'مسح';

  @override
  String get pagesLabel => 'الصفحات';

  @override
  String mergeAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'دمج $count ملفًا', few: 'دمج $count ملفات', two: 'دمج ملفين', one: 'أضف ملفًا آخر', zero: 'دمج ملفات PDF');
    return '$_temp0';
  }

  @override
  String get mergeSuccess => 'تم دمج ملفات PDF';

  @override
  String get mergeFiles => 'الملفات';

  @override
  String get mergeOrder => 'ترتيب الدمج';

  @override
  String get mergeDragHint => 'اسحب لإعادة الترتيب';

  @override
  String get mergeEmpty => 'أضف ملفّي PDF على الأقل';

  @override
  String get mergeEmptyBody => 'اختر مستندات من مكتبتك أو استوردها من جهازك.';

  @override
  String get mergeRemove => 'إزالة من الدمج';

  @override
  String get mergeAddFiles => 'إضافة ملفات';

  @override
  String get splitRanges => 'نطاقات الصفحات';

  @override
  String get splitEveryN => 'كل N صفحات';

  @override
  String get splitEveryPage => 'كل صفحة';

  @override
  String get splitSelected => 'الصفحات المحددة';

  @override
  String get splitRangesLabel => 'النطاقات';

  @override
  String get splitRangesHelp => 'يصبح كل نطاق ملف PDF منفصلاً';

  @override
  String get splitEveryLabel => 'عدد الصفحات لكل ملف';

  @override
  String get splitEveryInvalid => 'أدخل رقمًا يساوي 1 أو أكثر';

  @override
  String get splitSelectPages => 'حدد صفحة واحدة على الأقل';

  @override
  String get splitTapPages => 'انقر على الصفحات لتحديدها';

  @override
  String splitPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'سيُنشأ $count ملفًا', few: 'ستُنشأ $count ملفات', two: 'سيُنشأ ملفان', one: 'سيُنشأ ملف واحد');
    return '$_temp0';
  }

  @override
  String splitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'إنشاء $count ملف PDF', few: 'إنشاء $count ملفات PDF', two: 'إنشاء ملفّي PDF', one: 'إنشاء ملف PDF واحد');
    return '$_temp0';
  }

  @override
  String get rangeSyntax => 'استخدم أرقامًا ونطاقات مثل 1-3، 5، 8-12';

  @override
  String rangeOutOfBounds(int count) {
    return 'يجب أن تكون الصفحات بين 1 و$count';
  }

  @override
  String get rangeReversed => 'يجب أن يكون النطاق من الأصغر إلى الأكبر (مثل 3-7)';

  @override
  String get organizeHint => 'انقر للتحديد • اضغط مطولًا واسحب لإعادة الترتيب. تُضاف الصفحات الجديدة بعد التحديد.';

  @override
  String get organizeSave => 'حفظ ملف PDF المنظّم';

  @override
  String organizeExtract(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استخراج $count صفحة',
      few: 'استخراج $count صفحات',
      two: 'استخراج صفحتين',
      one: 'استخراج صفحة واحدة',
      zero: 'حدد صفحات لاستخراجها',
    );
    return '$_temp0';
  }

  @override
  String get organizeExtractOnly => 'تصدير الصفحات المحددة فقط';

  @override
  String get organizeKeepOne => 'يجب أن يحتوي ملف PDF على صفحة واحدة على الأقل.';

  @override
  String get organizeRotateLeft => 'تدوير لليسار';

  @override
  String get organizeRotateRight => 'تدوير لليمين';

  @override
  String get organizeDuplicate => 'تكرار';

  @override
  String imgCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صورة', few: '$count صور', two: 'صورتان', one: 'صورة واحدة', zero: 'لا صور');
    return '$_temp0';
  }

  @override
  String get imgCreate => 'إنشاء PDF';

  @override
  String get imgEmpty => 'أضف صورًا';

  @override
  String get imgEmptyBody => 'تصبح كل صورة JPG أو PNG أو WEBP صفحة مستقلة.';

  @override
  String get imgAdd => 'إضافة صور';

  @override
  String get imgReorderHint => 'اضغط مطولاً واسحب لإعادة الترتيب';

  @override
  String get imgPaper => 'حجم الورق';

  @override
  String get imgFitImage => 'ملاءمة الصورة';

  @override
  String get imgOrientation => 'الاتجاه';

  @override
  String get imgAuto => 'تلقائي';

  @override
  String get imgPortrait => 'عمودي';

  @override
  String get imgLandscape => 'أفقي';

  @override
  String get imgMargin => 'الهامش';

  @override
  String get imgNone => 'أضف صورة من المعرض أو الكاميرا أو الملفات، ثم اسحبها إلى مكانها.';

  @override
  String get imgSmall => 'صغير';

  @override
  String get imgMedium => 'متوسط';

  @override
  String get imgLarge => 'كبير';

  @override
  String get imgFit => 'ملاءمة الصورة';

  @override
  String get imgFitContain => 'احتواء';

  @override
  String get imgFitCover => 'ملء الصفحة';

  @override
  String get imgFitStretch => 'تمديد';

  @override
  String get imgQuality => 'الجودة';

  @override
  String get imgQualityHigh => 'عالية';

  @override
  String get imgQualityBalanced => 'متوازنة';

  @override
  String get imgQualitySmall => 'ملف أصغر';

  @override
  String get p2iExport => 'تصدير الصور';

  @override
  String p2iExportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تصدير $count صورة', few: 'تصدير $count صور', two: 'تصدير صورتين', one: 'تصدير صورة واحدة');
    return '$_temp0';
  }

  @override
  String get p2iFormat => 'الصيغة';

  @override
  String get p2iPages => 'الصفحات';

  @override
  String p2iCurrent(int page) {
    return 'الصفحة الحالية ($page)';
  }

  @override
  String get p2iResolution => 'الدقة';

  @override
  String get p2iScreen => 'شاشة';

  @override
  String get p2iStandard => 'قياسية';

  @override
  String get p2iPrint => 'طباعة';

  @override
  String get compressAbout => 'كيف يعمل الضغط';

  @override
  String get compressAboutBody =>
      'الخفيف يعيد تنظيم الملف دون فقدان، فيبقى النص قابلاً للتحديد. أما الموصى به والأقصى فيعيدان رسم كل صفحة كصورة محسّنة — حجم أصغر بكثير، لكن النص لا يعود قابلاً للتحديد أو البحث. ترى دائمًا الحجم النهائي الحقيقي، وإذا تعذّر تصغير الملف يبقى كما هو.';

  @override
  String get compressAction => 'ضغط PDF';

  @override
  String get compressSuccess => 'تم ضغط PDF';

  @override
  String compressOriginal(String size) {
    return 'الأصلي: $size';
  }

  @override
  String get compressMode => 'اختر وضع الضغط';

  @override
  String get compressLight => 'خفيف';

  @override
  String get compressRecommended => 'موصى به';

  @override
  String get compressMaximum => 'أقصى';

  @override
  String get compressLightBody => 'إعادة تنظيم دون فقدان. الأفضل للطباعة وللمستندات التي ما زلت تبحث فيها أو تنسخ منها.';

  @override
  String get compressBalancedBody => 'أفضل توازن للبريد الإلكتروني والرفع دون تراجع ملحوظ على الشاشة.';

  @override
  String get compressMaximumBody => 'تقليل شديد لحدود الرفع الصارمة والاتصالات البطيئة.';

  @override
  String get compressKeepsText => 'يحافظ على النص';

  @override
  String get compressRasterTag => 'الصفحات كصور';

  @override
  String get compressLightDetail => 'أقصى ضغط للتدفقات • إعادة بناء البنية';

  @override
  String get compressBalancedDetail => 'صور صفحات 150 DPI • جودة JPEG 70';

  @override
  String get compressMaximumDetail => 'صور صفحات 100 DPI • جودة JPEG 50';

  @override
  String get compressRasterWarning => 'لن يعود النص قابلاً للتحديد أو البحث، ولن تُنقل الروابط والإشارات المرجعية والنماذج وحماية كلمة المرور. يُحتفظ بملفك الأصلي.';

  @override
  String get compressAdvanced => 'قواعد ضغط متقدمة';

  @override
  String get compressStripMetadata => 'إزالة البيانات الوصفية';

  @override
  String get compressStripMetadataBody => 'يحذف معلومات المؤلف والمنشئ والمنتِج';

  @override
  String compressSavedPct(int pct) {
    return 'تم توفير $pct%';
  }

  @override
  String compressFreed(String size, String pct) {
    return 'تم تحرير $size (تقليل بنسبة $pct%)';
  }

  @override
  String get compressNewDoc => 'مستند جديد';

  @override
  String get compressReclaimed => 'المساحة المستعادة';

  @override
  String get protectAction => 'قفل وحماية الملف';

  @override
  String get protectInfo => 'تُنشأ نسخة مشفّرة جديدة على هذا الجهاز. لا يتم رفع كلمة المرور أو المستند أبدًا.';

  @override
  String get protectPassword => 'كلمة المرور';

  @override
  String get protectMinLength => '6 أحرف على الأقل';

  @override
  String get protectConfirm => 'تأكيد كلمة المرور';

  @override
  String get protectMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get protectWeak => 'ضعيفة';

  @override
  String get protectFair => 'مقبولة';

  @override
  String get protectStrong => 'قوية';

  @override
  String get protectAllowPrint => 'السماح بالطباعة';

  @override
  String get protectAllowCopy => 'السماح بنسخ النص';

  @override
  String get protectNoRecovery => 'لا يحتفظ PDF NOVA بكلمة المرور هذه ولا يمكنه استعادتها. احفظها في مكان آمن.';

  @override
  String get unlockAction => 'إزالة كلمة المرور';

  @override
  String get unlockInfo => 'أدخلت كلمة المرور الصحيحة. سيحفظ PDF NOVA نسخة غير محمية ويحتفظ بالأصل المحمي.';

  @override
  String get unlockNotProtected => 'ملف PDF هذا غير محمي بكلمة مرور';

  @override
  String get unlockNotProtectedBody => 'لا يوجد ما يُفتح.';

  @override
  String get metaAction => 'إزالة البيانات الوصفية';

  @override
  String get metaBefore => 'الخصائص الحالية';

  @override
  String get metaAfter => 'الخصائص بعد التنظيف';

  @override
  String get metaNone => 'لم يُعثر على خصائص تعريفية.';

  @override
  String get metaInfo => 'تُقرأ النسخة النظيفة مجددًا وتعرض شاشة النتيجة كل خاصية متبقية فيها. لا يتغير الأصل. النص المخفي والتعليقات وبيانات النماذج ليست بيانات وصفية: استخدم الحجب أو التسطيح لها.';

  @override
  String get metaTitle => 'العنوان';

  @override
  String get metaAuthor => 'المؤلف';

  @override
  String get metaSubject => 'الموضوع';

  @override
  String get metaKeywords => 'الكلمات المفتاحية';

  @override
  String get metaCreator => 'المنشئ';

  @override
  String get metaProducer => 'المنتِج';

  @override
  String get metaCreated => 'تاريخ الإنشاء';

  @override
  String get metaModified => 'تاريخ التعديل';

  @override
  String get designApply => 'تطبيق وحفظ نسخة';

  @override
  String get designPageWord => 'صفحة';

  @override
  String get designPreset => 'قالب جاهز';

  @override
  String get designCustomText => 'نص مخصص';

  @override
  String get designAddDate => 'إضافة تاريخ اليوم';

  @override
  String get designColor => 'اللون';

  @override
  String get designPosition => 'الموضع';

  @override
  String get designOpacity => 'العتامة';

  @override
  String get designAngle => 'الزاوية';

  @override
  String get designFontSize => 'الحجم';

  @override
  String get designFormat => 'التنسيق';

  @override
  String get designStartPage => 'البدء من الصفحة';

  @override
  String get designStartNumber => 'الرقم الأول';

  @override
  String get designHeader => 'الرأس';

  @override
  String get designFooter => 'التذييل';

  @override
  String get designTokenPage => '+ رقم الصفحة';

  @override
  String get designTokenTotal => '+ عدد الصفحات';

  @override
  String get designTokenDate => '+ التاريخ';

  @override
  String get designTokenFile => '+ اسم الملف';

  @override
  String get designAlignment => 'المحاذاة';

  @override
  String get alignLeft => 'يسار';

  @override
  String get alignCenter => 'وسط';

  @override
  String get alignRight => 'يمين';

  @override
  String get posTopLeft => 'أعلى اليسار';

  @override
  String get posTopCenter => 'أعلى الوسط';

  @override
  String get posTopRight => 'أعلى اليمين';

  @override
  String get posCenter => 'الوسط';

  @override
  String get posBottomLeft => 'أسفل اليسار';

  @override
  String get posBottomCenter => 'أسفل الوسط';

  @override
  String get posBottomRight => 'أسفل اليمين';

  @override
  String get flattenAction => 'تسطيح وحفظ نسخة';

  @override
  String get flattenInfo => 'يدمج حقول النماذج والتعليقات والتوقيعات في الصفحة لتظهر بالشكل نفسه في كل مكان ولا يمكن تغييرها.';

  @override
  String get flattenWarning => 'يقلّل التسطيح إمكانية التعديل: لا يمكن تعبئة الحقول ولا تعديل التعليقات بعده. يحفظ PDF NOVA نسخة جديدة ويحتفظ بالأصل.';

  @override
  String get repairAction => 'إصلاح وحفظ نسخة';

  @override
  String get repairInfo =>
      'يعيد PDF NOVA قراءة الملف بمحرك PDF متسامح ويكتب بنية جديدة نظيفة. يصلح ذلك كثيرًا من الملفات التالفة (جداول مرجعية معطوبة، حفظ مقطوع). الملفات التي لا يمكن فتحها إطلاقًا لا يمكن إصلاحها على الجهاز.';

  @override
  String get pdfToTextAction => 'تصدير النص';

  @override
  String get pdfToTextInfo => 'يصدّر نص المستند إلى ملف ‎.txt صفحةً بصفحة. تُقرأ الصفحات الممسوحة بالتعرّف الضوئي على هاتفك.';

  @override
  String get textToPdfHint => 'اكتب نصك أو الصقه…';

  @override
  String get textToPdfPaste => 'لصق';

  @override
  String get alignJustify => 'ضبط';

  @override
  String get errAlreadySearchable => 'يحتوي هذا المستند بالفعل على نص قابل للتحديد في الصفحات المختارة — لا حاجة إلى التعرّف الضوئي.';

  @override
  String get errNoTextFound => 'لم يُعثر على نص. جرّب لغة أخرى، أو أعد مسح الصفحة بإضاءة أفضل.';

  @override
  String get scanModeDocument => 'مستند';

  @override
  String get scanModeBatch => 'دفعة / صفحات متعددة';

  @override
  String get scanModeReceipt => 'إيصال';

  @override
  String get scanModeId => 'بطاقة هوية';

  @override
  String get scanModeBook => 'كتاب';

  @override
  String get scanModeBusinessCard => 'بطاقة عمل';

  @override
  String get scanModeWhiteboard => 'سبورة';

  @override
  String get scanFlashAuto => 'تلقائي';

  @override
  String get scanFlashOn => 'تشغيل';

  @override
  String get scanFlashOff => 'إيقاف';

  @override
  String get scanAutoScan => 'مسح تلقائي';

  @override
  String get scanGrid => 'شبكة';

  @override
  String get scanCapture => 'التقاط الصفحة';

  @override
  String get scanImportGallery => 'استيراد من المعرض';

  @override
  String get scanImportInstead => 'استيراد صور بدلاً من ذلك';

  @override
  String scanReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'مراجعة ($count)', one: 'مراجعة (1)');
    return '$_temp0';
  }

  @override
  String get scanLookingForEdges => 'وجّه الكاميرا نحو مستند';

  @override
  String get scanAlign => 'ثبّت الهاتف…';

  @override
  String scanDocumentDetected(int page) {
    return 'تم اكتشاف مستند (الصفحة $page)';
  }

  @override
  String scanHoldSteadyAuto(int page) {
    return 'ثبّت الهاتف • جارٍ التقاط الصفحة $page';
  }

  @override
  String get scanIdFront => 'ضع الوجه الأمامي للبطاقة داخل الإطار';

  @override
  String get scanIdBack => 'اقلب البطاقة الآن: ضع الوجه الخلفي داخل الإطار';

  @override
  String get scanIdFrontLabel => 'الأمام';

  @override
  String get scanIdBackLabel => 'الخلف';

  @override
  String get scanDiscardTitle => 'تجاهل هذا المسح؟';

  @override
  String scanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستُحذف $count صفحة ملتقطة.',
      few: 'ستُحذف $count صفحات ملتقطة.',
      two: 'ستُحذف صفحتان ملتقطتان.',
      one: 'ستُحذف صفحة ملتقطة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get scanDiscard => 'تجاهل';

  @override
  String get scanReviewTitle => 'مراجعة المسح';

  @override
  String get scanNoPages => 'لا صفحات بعد';

  @override
  String get scanRetake => 'إعادة الالتقاط';

  @override
  String get scanSmartFilters => 'مرشّحات ذكية';

  @override
  String get scanAdjust => 'ضبط';

  @override
  String get scanBrightness => 'السطوع';

  @override
  String get scanContrast => 'التباين';

  @override
  String get scanSharpen => 'توضيح النص';

  @override
  String get scanReset => 'إعادة تعيين';

  @override
  String get filterOriginal => 'الأصل';

  @override
  String get filterEnhanced => 'محسّن';

  @override
  String get filterBw => 'مستند أبيض وأسود';

  @override
  String get filterGrayscale => 'تدرج رمادي';

  @override
  String get filterColor => 'ألوان';

  @override
  String get scanFilterAppliedAll => 'تم تطبيق المرشّح على كل الصفحات';

  @override
  String get scanCrop => 'قص';

  @override
  String get scanRotate => 'تدوير';

  @override
  String get scanCleanUp => 'تنظيف';

  @override
  String get scanAddPage => 'إضافة صفحة';

  @override
  String get scanExportPdf => 'تصدير كـ PDF';

  @override
  String get scanDeletePageTitle => 'حذف هذه الصفحة؟';

  @override
  String get scanDeletePageBody => 'ستُزال الصورة الملتقطة من هذا المسح.';

  @override
  String get scanAutoRectified => 'تم التقويم تلقائيًا';

  @override
  String get scanPinchHint => 'قرّب بإصبعين أو انقر مرتين للفحص';

  @override
  String scanCorner(int n) {
    return 'الزاوية $n';
  }

  @override
  String get scanFullPage => 'الصفحة كاملة';

  @override
  String get scanDetectEdges => 'اكتشاف الحواف';

  @override
  String get scanNoEdges => 'لم يُعثر على حواف الصفحة — اضبط الزوايا يدويًا.';

  @override
  String get scanExportTitle => 'حفظ المسح';

  @override
  String get scanIdLayout => 'التخطيط';

  @override
  String get scanIdOnePage => 'الوجهان في صفحة واحدة';

  @override
  String get scanIdTwoPages => 'صفحتان';

  @override
  String get scanIdPrivacy => 'تبقى مسوحات الهوية على هذا الجهاز. لا يرفع PDF NOVA بيانات الهوية ولا يقرؤها أبدًا.';

  @override
  String get scanMakeSearchable => 'جعله قابلاً للبحث (OCR)';

  @override
  String get scanMakeSearchableBody => 'يضيف نصًا مخفيًا قابلاً للتحديد لتتمكن من البحث والنسخ.';

  @override
  String get scanOcrNotForIdCompose => 'غير متاح لتخطيط الهوية المدمج.';

  @override
  String get scanOnDeviceNote => 'تتم المعالجة والتعرّف على النص على هذا الجهاز.';

  @override
  String get scanExtractReceipt => 'استخراج التاجر والتاريخ والمجموع والضريبة';

  @override
  String get ocrRecognizing => 'جارٍ التعرّف على النص…';

  @override
  String get ocrAddingLayer => 'جارٍ إضافة طبقة نص قابلة للبحث…';

  @override
  String get ocrCreateSearchable => 'إنشاء PDF قابل للبحث';

  @override
  String get ocrExtractText => 'استخراج النص';

  @override
  String get ocrModeText => 'استخراج النص';

  @override
  String get ocrModeSearchable => 'PDF قابل للبحث';

  @override
  String get ocrTextInfo => 'يتعرّف على النص في كل صفحة ويحفظه في ملف ‎.txt يمكنك نسخه أو مشاركته أو البحث فيه.';

  @override
  String get ocrSearchableInfo => 'يحافظ على كل صفحة كما تبدو تمامًا ويضيف طبقة نص غير مرئية، فيصبح ملف PDF قابلاً للبحث والتحديد. يتحقق PDF NOVA من النتيجة قبل الحفظ.';

  @override
  String get ocrOnDevice => 'يعمل على هذا الجهاز — لا يُرسَل أي شيء. تُقرأ الإنجليزية والفرنسية والإسبانية والألمانية والإيطالية بمتعرّف الحروف اللاتينية من Google ML Kit، والعربية بـ Tesseract.';

  @override
  String get ocrVerified => 'تم التحقق من البحث والتحديد';

  @override
  String ocrSummary(int recognized, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      recognized,
      locale: localeName,
      other: 'تم التعرّف على $recognized صفحة',
      few: 'تم التعرّف على $recognized صفحات',
      two: 'تم التعرّف على صفحتين',
      one: 'تم التعرّف على صفحة واحدة',
    );
    return '$_temp0 • $skipped كانت تحتوي على نص مسبقًا';
  }

  @override
  String get ocrResult => 'النص المُتعرَّف عليه';

  @override
  String get receiptExportCsv => 'تصدير CSV';

  @override
  String get receiptReading => 'جارٍ قراءة الإيصال…';

  @override
  String get receiptReview => 'راجع الحقول المستخرجة وصحّح ما هو خاطئ. إنها اقتراحات وليست بيانات مؤكدة.';

  @override
  String get receiptNothingFound => 'لم يعثر PDF NOVA على حقول الإيصال. يمكنك إدخالها يدويًا والتصدير على أي حال.';

  @override
  String get receiptVendor => 'التاجر';

  @override
  String get receiptDate => 'التاريخ';

  @override
  String get receiptTotal => 'المجموع';

  @override
  String get receiptTax => 'الضريبة';

  @override
  String get receiptCurrency => 'العملة';

  @override
  String get receiptInvoiceNo => 'رقم الفاتورة';

  @override
  String get annHighlight => 'تظليل';

  @override
  String get annUnderline => 'تسطير';

  @override
  String get annStrike => 'شطب';

  @override
  String get annPen => 'قلم';

  @override
  String get annMarker => 'قلم تحديد';

  @override
  String get annNote => 'ملاحظة';

  @override
  String get annTextBox => 'مربع نص';

  @override
  String get annRect => 'مستطيل';

  @override
  String get annCircle => 'شكل بيضاوي';

  @override
  String get annLine => 'خط';

  @override
  String get annArrow => 'سهم';

  @override
  String get annStamp => 'ختم';

  @override
  String get annWidth => 'السُّمك';

  @override
  String get annHintMarkup => 'اسحب فوق النص لتمييزه. في الصفحات الممسوحة تُميَّز المنطقة المسحوبة.';

  @override
  String get annHintDraw => 'ارسم بإصبعك.';

  @override
  String get annHintTap => 'انقر على الصفحة في المكان المطلوب.';

  @override
  String get annHintWhiteout => 'اسحب لتغطية منطقة. انقر غطاءً لنقله أو تغيير حجمه أو لونه أو تكراره أو حذفه.';

  @override
  String get annHintShape => 'اسحب على الصفحة للرسم.';

  @override
  String get editTabEditText => 'تعديل النص';

  @override
  String get editTabAddText => 'إضافة نص';

  @override
  String get editTabImage => 'صورة';

  @override
  String get editTabErase => 'مسح';

  @override
  String get editTabShape => 'شكل';

  @override
  String get editTabSelect => 'نقل';

  @override
  String get editAddTextTitle => 'إضافة نص';

  @override
  String get editTextHint => 'اكتب نصك';

  @override
  String get editNoteTitle => 'ملاحظة لاصقة';

  @override
  String get editNoteHint => 'اكتب تعليقًا';

  @override
  String get editExistingTitle => 'تعديل النص';

  @override
  String get editExistingBody => 'يحلّ نصك محلّ هذا النص في ملف PDF بنفس الخط والحجم واللون.';

  @override
  String get editDeleteText => 'حذف هذا النص';

  @override
  String get editExistingHint => 'انقر على نص محاط بإطار لتغييره، أو اسحبه لنقله.';

  @override
  String get editLoadingText => 'جارٍ البحث عن النص القابل للتعديل…';

  @override
  String get editNoTextObjects => 'لا يوجد نص قابل للتعديل في هذه الصفحة (قد تكون ممسوحة). استخدم «إضافة نص» بدلاً من ذلك.';

  @override
  String get editWhiteoutWarning => 'التغطية بالأبيض تخفي المحتوى بصريًا فقط. لإزالته نهائيًا استخدم التنقيح.';

  @override
  String get editSave => 'حفظ كملف PDF جديد';

  @override
  String get editSelectionHint => 'اسحب للتحريك. المقابض لتغيير الحجم والتدوير.';

  @override
  String get editTypography => 'الطباعة';

  @override
  String get editEditText => 'تعديل';

  @override
  String get editBold => 'غامق';

  @override
  String get editItalic => 'مائل';

  @override
  String get editSerif => 'بزوائد';

  @override
  String get editSmaller => 'أصغر';

  @override
  String get editLarger => 'أكبر';

  @override
  String get editPrevPage => 'الصفحة السابقة';

  @override
  String get editNextPage => 'الصفحة التالية';

  @override
  String get formsSave => 'حفظ PDF المعبّأ';

  @override
  String get formsFlatten => 'تسطيح بعد التعبئة';

  @override
  String get formsFlattenBody => 'تصبح الحقول جزءًا من الصفحة ولا يمكن تعديلها بعد ذلك.';

  @override
  String get formsNoneTitle => 'لا توجد حقول للتعبئة';

  @override
  String get formsNoneBody => 'لا يحتوي ملف PDF هذا على حقول نماذج. يمكنك مع ذلك الكتابة عليه بأداة «إضافة نص».';

  @override
  String get formsOther => 'حقول أخرى';

  @override
  String get formsReadOnly => 'حقل للقراءة فقط';

  @override
  String formsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count حقلاً للتعبئة', few: '$count حقول للتعبئة', two: 'حقلان للتعبئة', one: 'حقل واحد للتعبئة');
    return '$_temp0';
  }

  @override
  String commonPageN(int n) {
    return 'الصفحة $n';
  }

  @override
  String get redactInfo => 'تُحذف المناطق المحددة نهائيًا. تُعاد بناء الصفحات المحددة كصور، فلا يعود نصها قابلاً للتحديد.';

  @override
  String get redactSearchHint => 'ابحث عن نص لتنقيحه (اسم، رقم…)';

  @override
  String get redactMarkAll => 'تحديد كل التطابقات';

  @override
  String get redactClearAll => 'مسح كل التحديدات';

  @override
  String get redactHint => 'اسحب على الصفحة لإضافة مربع. انقر على مربع لتحريكه أو تغيير حجمه أو حذفه.';

  @override
  String get redactProcessing => 'جارٍ تنقيح الصفحات…';

  @override
  String get redactVerifying => 'جارٍ التحقق من التنقيح…';

  @override
  String redactApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تطبيق $count عمليات حجب', one: 'تطبيق حجب واحد', zero: 'تطبيق الحجب');
    return '$_temp0';
  }

  @override
  String redactMatches(int count, String term) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $count تطابقًا لـ «$term»',
      few: 'تم تحديد $count تطابقات لـ «$term»',
      two: 'تم تحديد تطابقين لـ «$term»',
      one: 'تم تحديد تطابق واحد لـ «$term»',
    );
    return '$_temp0';
  }

  @override
  String redactNoMatches(String term) {
    return 'لا يوجد نص قابل للتحديد يطابق «$term». تحتاج الصفحات الممسوحة إلى التعرّف الضوئي أولاً، أو حدّد المنطقة يدويًا.';
  }

  @override
  String get signApply => 'تطبيق وحفظ';

  @override
  String get signType => 'كتابة';

  @override
  String get signClear => 'مسح';

  @override
  String get signUse => 'وضعه على الصفحة';

  @override
  String get signTypeHint => 'اكتب اسمك';

  @override
  String get signPadLabel => 'لوحة التوقيع. ارسم توقيعك بإصبع واحد.';

  @override
  String get signInkColor => 'لون الحبر';

  @override
  String get signKindSignature => 'توقيع';

  @override
  String get signKindInitials => 'الأحرف الأولى';

  @override
  String get signFieldDate => 'التاريخ';

  @override
  String get signFieldText => 'نص';

  @override
  String get signFieldCheck => 'علامة صح';

  @override
  String get signDeleteSaved => 'حذف التوقيع المحفوظ؟';

  @override
  String get signDeleteSavedBody => 'سيُحذف من هذا الجهاز. لا تتغير المستندات الموقّعة مسبقًا.';

  @override
  String get signAddNew => 'إضافة جديد';

  @override
  String get signAddNewBody => 'رسم أو كتابة أو صورة';

  @override
  String get signNotDigital => 'توقيع على شكل صورة — وليس توقيعًا رقميًا قائمًا على شهادة.';

  @override
  String get editDiscardTitle => 'تجاهل التغييرات؟';

  @override
  String get editDiscardBody => 'لم تُحفظ تعديلاتك. لا يتغير ملف PDF الأصلي أبدًا.';

  @override
  String get readPlay => 'تشغيل';

  @override
  String get readPause => 'إيقاف مؤقت';

  @override
  String get readPrevSentence => 'الجملة السابقة';

  @override
  String get readNextSentence => 'الجملة التالية';

  @override
  String get readNoText => 'لا تحتوي هذه الصفحة على طبقة نص (قد تكون ممسوحة). شغّل التعرّف الضوئي لجعلها مقروءة.';

  @override
  String readNoVoice(String lang) {
    return 'لا يوجد صوت مثبّت للغة «$lang». أضف صوتًا من إعدادات أندرويد ← تحويل النص إلى كلام.';
  }

  @override
  String readSentenceOf(int n, int total) {
    return 'الجملة $n من $total';
  }

  @override
  String get compareOriginal => 'الأساس';

  @override
  String get compareRevised => 'المنقّح';

  @override
  String get compareChoose => 'اختر ملف PDF';

  @override
  String get compareRun => 'مقارنة';

  @override
  String get comparePagesChanged => 'الصفحات المتغيرة';

  @override
  String get compareWordsAdded => 'كلمات مضافة';

  @override
  String get compareWordsRemoved => 'كلمات محذوفة';

  @override
  String get compareIdentical => 'لا توجد اختلافات في النص';

  @override
  String get compareIdenticalBody => 'نص كل صفحة متطابق. لا تُقارن الصور والألوان.';

  @override
  String get compareNoTextTitle => 'لا شيء للمقارنة';

  @override
  String get compareNoTextBody => 'أحد ملفّي PDF على الأقل بلا طبقة نص (قد يكون ممسوحًا). شغّل التعرّف الضوئي عليه أولاً.';

  @override
  String get compareOnlyOriginal => 'في الأصلي فقط';

  @override
  String get compareOnlyRevised => 'في المنقّح فقط';

  @override
  String compareChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count تغييرًا', few: '$count تغييرات', two: 'تغييران', one: 'تغيير واحد');
    return '$_temp0';
  }

  @override
  String get compareSemantics => 'الاختلافات: النص المضاف مظلل بالأخضر، والنص المحذوف مشطوب بالأحمر.';

  @override
  String tablesScanning(int n, int total) {
    return 'جارٍ البحث عن الجداول… الصفحة $n من $total';
  }

  @override
  String tablesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصدير $count جدولاً كـ CSV',
      few: 'تصدير $count جداول كـ CSV',
      two: 'تصدير جدولين كـ CSV',
      one: 'تصدير جدول واحد كـ CSV',
      zero: 'تصدير CSV',
    );
    return '$_temp0';
  }

  @override
  String tablesTableLabel(int page, int rows, int cols) {
    return 'الصفحة $page · $rows صفوف × $cols أعمدة';
  }

  @override
  String tablesMoreRows(int count) {
    return '+$count صفوف أخرى في ملف CSV';
  }

  @override
  String get tablesHint => 'تُكتشف الجداول من محاذاة النص. راجع المعاينة وانقر على جدول لتضمينه أو استبعاده.';

  @override
  String get tablesNoneTitle => 'لم يُعثر على جداول';

  @override
  String get tablesNoneBody => 'لم تُكتشف صفوف وأعمدة متحاذية في نص ملف PDF هذا.';

  @override
  String get tablesNoTextTitle => 'لا يوجد نص لتحليله';

  @override
  String get tablesNoTextBody => 'لا يحتوي ملف PDF هذا على طبقة نص (قد يكون ممسوحًا). شغّل التعرّف الضوئي أولاً ثم أعد المحاولة.';

  @override
  String get aiTitle => 'اسأل ملف PDF';

  @override
  String get aiSubtitle => 'ابحث واستشهد ولخّص';

  @override
  String get aiName => 'PDF NOVA Intelligence';

  @override
  String get aiIndexed => 'تمت فهرسة النص';

  @override
  String get aiNoTextLayer => 'لا توجد طبقة نص';

  @override
  String aiIndexing(int n, int total) {
    return 'جارٍ قراءة الصفحات… $n من $total';
  }

  @override
  String get aiModeLocal => 'بحث خاص على الجهاز';

  @override
  String get aiModeLocalBody => 'لا يغادر أي شيء هاتفك. الإجابات مقاطع مقتبسة من المستند مع أرقام صفحاتها — وليست نصًا مولّدًا بالذكاء الاصطناعي.';

  @override
  String get aiModeLocalBodyCanEnable => 'لا يغادر أي شيء هاتفك. الإجابات مقاطع مقتبسة مع أرقام الصفحات. فعّل PDF NOVA AI للحصول على إجابات مكتوبة.';

  @override
  String get aiModeCloud => 'PDF NOVA AI مفعّل';

  @override
  String get aiModeCloudBody => 'تُرسل فقط المقاطع المتعلقة بسؤالك إلى خادم PDF NOVA لكتابة إجابة موثّقة. لا تُخزَّن ولا تُستخدم للتدريب. يمكنك إيقافه في أي وقت من الإعدادات.';

  @override
  String get aiEnableCloud => 'تفعيل PDF NOVA AI';

  @override
  String get aiConsentTitle => 'إرسال مقاطع إلى PDF NOVA AI؟';

  @override
  String get aiConsentBody =>
      'لكتابة الإجابات، يرسل PDF NOVA أجزاء مستندك المطابقة لسؤالك (وليس الملف كاملاً) إلى خادم PDF NOVA الذي يستخدم نموذج ذكاء اصطناعي للرد. لا يُحتفظ بأي شيء بعد إرجاع الإجابة، ولا يُستخدم شيء للتدريب أو الإعلانات. يمكنك إيقاف ذلك من الإعدادات.';

  @override
  String get aiConsentAllow => 'سماح';

  @override
  String get aiConsentNotNow => 'ليس الآن';

  @override
  String get aiInsights => 'رؤى المستند';

  @override
  String get aiSummarize => 'تلخيص';

  @override
  String get aiKeyRisks => 'المخاطر الرئيسية';

  @override
  String get aiStudyCards => 'بطاقات الدراسة';

  @override
  String get aiTranslate => 'ترجمة';

  @override
  String get aiKeySentences => 'الجمل الأساسية';

  @override
  String get aiFindDates => 'البحث عن التواريخ';

  @override
  String get aiFindAmounts => 'البحث عن المبالغ';

  @override
  String get aiFindNone => 'لم يُعثر على شيء.';

  @override
  String get aiPromptSummary => 'لخّص هذا المستند في بضع فقرات قصيرة.';

  @override
  String get aiPromptRisks => 'ما المخاطر والالتزامات والمواعيد النهائية الرئيسية في هذا المستند؟';

  @override
  String get aiPromptStudy => 'أنشئ بطاقات دراسة (سؤال وجواب) من هذا المستند.';

  @override
  String get aiPromptTranslate => 'ترجم المحتوى الأساسي لهذا المستند.';

  @override
  String get aiInputHint => 'اسأل أي شيء عن هذا المستند';

  @override
  String get aiInputHintLocal => 'ابحث في هذا المستند (مثل: تأخر الدفع)';

  @override
  String get aiSend => 'إرسال';

  @override
  String get aiTagLocal => 'على الجهاز';

  @override
  String get aiTagCloud => 'PDF NOVA AI';

  @override
  String get aiPassagesIntro => 'أفضل المقاطع المطابقة:';

  @override
  String get aiNoMatches => 'لا يوجد مقطع يطابق هذه الكلمات. جرّب كلمات أخرى.';

  @override
  String get aiNoTextTitle => 'لا يوجد نص للبحث';

  @override
  String get aiNoTextBody => 'تعذّرت قراءة أي نص من ملف PDF هذا، حتى بالتعرّف الضوئي. جرّب التعرّف الضوئي بلغة أخرى.';

  @override
  String get aiGeneratedNote => 'أُنشئ بالذكاء الاصطناعي من الصفحات المُستشهد بها. تحقّق من التفاصيل المهمة في المستند.';

  @override
  String get aiListen => 'استماع';

  @override
  String aiOpenPage(String label) {
    return 'فتح $label';
  }

  @override
  String get webConvert => 'حفظ الصفحة كـ PDF';

  @override
  String get webDownloading => 'جارٍ تنزيل الصفحة وعرضها…';

  @override
  String get webInvalidUrl => 'أدخل عنوان ويب، مثل example.com/page';

  @override
  String get webPrivacy => 'ينزّل هاتفك الصفحة مباشرة. لا تُستخدم خوادم PDF NOVA.';

  @override
  String get webLimits =>
      'تُطبع الصفحة كما يعرضها الموقع على هذا الهاتف. لا يتجاوز PDF NOVA أبدًا تسجيلات الدخول أو جدران الدفع أو قيود المواقع، لذا قد تكون هذه الصفحات ناقصة. قد لا تظهر الصفحات المبنية بالبرمجيات بالكامل: تحقّق من النتيجة قبل مشاركتها.';

  @override
  String get convertRun => 'تحويل';

  @override
  String get convertUploading => 'جارٍ الرفع والتحويل…';

  @override
  String get convertChooseOffice => 'اختر ملف Word أو Excel أو PowerPoint';

  @override
  String get convertConsentTitle => 'رفع هذا الملف لتحويله؟';

  @override
  String get convertConsentBody => 'يجري تحويل Office على خادم PDF NOVA. يُرسل الملف عبر اتصال مشفّر، ويُحوَّل، ويُعاد إليك، ثم يُحذف من الخادم فورًا. لا يُستخدم لأي غرض آخر.';

  @override
  String get convertPrivacy => 'يتم التحويل على خادم PDF NOVA بعد موافقتك على الرفع. كل ما عدا ذلك في PDF NOVA يبقى على هاتفك.';

  @override
  String get toolCropPages => 'قص الصفحات';

  @override
  String get toolCropPagesSub => 'قص الهوامش في صفحة واحدة أو كل الصفحات';

  @override
  String get cropApply => 'قص وحفظ نسخة';

  @override
  String get cropAllPages => 'كل الصفحات';

  @override
  String get cropThisPage => 'هذه الصفحة';

  @override
  String get cropInfo => 'اسحب الإطار أو زواياه. يخفي القص ما هو خارج الإطار؛ ويبقى ذلك المحتوى داخل الملف.';

  @override
  String get cropReset => 'الصفحة كاملة';

  @override
  String get settingsAiFeatures => 'المعالجة والذكاء الاصطناعي';

  @override
  String get settingsCloudAi => 'الذكاء الاصطناعي السحابي';

  @override
  String get settingsNotConfigured => 'غير مهيأ';

  @override
  String get settingsConfigured => 'متصل';

  @override
  String get settingsLocalSearch => 'البحث المحلي في المستندات';

  @override
  String get settingsAvailable => 'متاح';

  @override
  String get settingsAiExplain => 'ملخصات وإجابات وترجمة';

  @override
  String get topUpgrade => 'ترقية';

  @override
  String get topUpgradeSemantics => 'الترقية إلى PDF NOVA Premium';

  @override
  String get shapeRoundRect => 'مستدير';

  @override
  String get shapeTriangle => 'مثلث';

  @override
  String get shapeCheck => 'علامة صح';

  @override
  String get shapeCross => 'علامة خطأ';

  @override
  String get editStroke => 'الحدود';

  @override
  String get editFill => 'التعبئة';

  @override
  String get editNoFill => 'بلا تعبئة';

  @override
  String get editBringForward => 'إحضار للأمام';

  @override
  String get editSendBackward => 'إرسال للخلف';

  @override
  String get filterAuto => 'تلقائي';

  @override
  String get filterDocument => 'مستند';

  @override
  String get filterObject => 'عنصر';

  @override
  String get scanCapturing => 'جارٍ الالتقاط…';

  @override
  String get scanNextSteps => 'خطوات تالية اختيارية';

  @override
  String get scanContactTitle => 'بيانات الاتصال';

  @override
  String get scanCopyContact => 'نسخ جهة الاتصال';

  @override
  String get scanContactCopied => 'تم نسخ جهة الاتصال. الصقها في تطبيق جهات الاتصال.';

  @override
  String get scanNoContactFields => 'لم يتم التعرف على بيانات اتصال في هذه البطاقة.';

  @override
  String get errCloudNotConfigured => 'تتطلب هذه الميزة الذكاء الاصطناعي السحابي، وهو غير مُعدّ بعد في هذا الإصدار من PDF NOVA.';

  @override
  String get toolTasks => 'المهام والمواعيد النهائية';

  @override
  String get toolTasksSub => 'اعرض المهام والمواعيد النهائية والمسؤولين';

  @override
  String aiDocType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'invoice': 'فاتورة',
      'receipt': 'إيصال',
      'contract': 'عقد',
      'cv': 'سيرة ذاتية',
      'letter': 'رسالة',
      'report': 'تقرير',
      'bankStatement': 'كشف حساب بنكي',
      'specification': 'دفتر شروط',
      'meetingNotes': 'محضر اجتماع',
      'academic': 'ورقة علمية',
      'legal': 'وثيقة قانونية',
      'other': 'مستند',
    });
    return '$_temp0';
  }

  @override
  String aiField(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'العنوان',
      'docDate': 'التاريخ',
      'author': 'المؤلف',
      'pages': 'الصفحات',
      'invoiceNumber': 'رقم الفاتورة',
      'issueDate': 'تاريخ الإصدار',
      'dueDate': 'تاريخ الاستحقاق',
      'seller': 'البائع',
      'buyer': 'الفاتورة باسم',
      'subtotal': 'المجموع الفرعي',
      'tax': 'الضريبة',
      'total': 'الإجمالي',
      'currency': 'العملة',
      'paymentTerms': 'شروط الدفع',
      'merchant': 'التاجر',
      'paymentMethod': 'طريقة الدفع',
      'parties': 'الأطراف',
      'effectiveDate': 'تاريخ السريان',
      'term': 'المدة',
      'termination': 'الفسخ',
      'governingLaw': 'القانون المطبق',
      'payment': 'الدفع',
      'name': 'الاسم',
      'email': 'البريد الإلكتروني',
      'phone': 'الهاتف',
      'role': 'المنصب',
      'skills': 'المهارات',
      'education': 'التعليم',
      'experience': 'الخبرة',
      'sender': 'المرسل',
      'recipient': 'المرسل إليه',
      'subject': 'الموضوع',
      'accountHolder': 'صاحب الحساب',
      'accountNumber': 'الحساب',
      'period': 'الفترة',
      'openingBalance': 'الرصيد الافتتاحي',
      'closingBalance': 'الرصيد الختامي',
      'attendees': 'الحاضرون',
      'decisions': 'القرارات',
      'abstract': 'الملخص',
      'keywords': 'الكلمات المفتاحية',
      'court': 'المحكمة',
      'caseNumber': 'رقم القضية',
      'other': 'حقل',
    });
    return '$_temp0';
  }

  @override
  String get aiNotSpecified => 'غير محدد';

  @override
  String get aiOverview => 'نظرة عامة';

  @override
  String get aiKeyFacts => 'معلومات أساسية';

  @override
  String get aiKeyPoints => 'النقاط الرئيسية';

  @override
  String get aiFactFound => 'موجود في المستند';

  @override
  String get aiTasksNone => 'لم يُعثر على مهام أو مواعيد نهائية صريحة.';

  @override
  String aiTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تم العثور على $count مهام', one: 'تم العثور على مهمة واحدة');
    return '$_temp0';
  }

  @override
  String get aiTaskResponsible => 'المسؤول';

  @override
  String get aiTaskDeadline => 'الموعد النهائي';

  @override
  String get aiTaskAmount => 'المبلغ';

  @override
  String get aiTaskSource => 'المصدر';

  @override
  String get aiSummaryLocalNote => 'تمت القراءة على جهازك: حقائق وجمل من المستند مع صفحاتها. فعّل PDF NOVA AI للحصول على ملخص مكتوب.';

  @override
  String get aiSummaryLocalNoCloud => 'تمت القراءة على جهازك: حقائق وجمل من المستند مع صفحاتها. يتطلب الملخص المكتوب الذكاء الاصطناعي السحابي، وهو غير مُعدّ بعد.';

  @override
  String get aiInputHintMulti => 'اسأل عبر هذه المستندات';

  @override
  String get settingsDevKey => 'مفتاح مطوّر (غير آمن)';

  @override
  String get cloudConfigure => 'إعداد';

  @override
  String get cloudLearnMore => 'معرفة المزيد';

  @override
  String get translateNotConfigured => 'الترجمة السحابية غير مُعدّة بعد.';

  @override
  String get translateScopeText => 'نص';

  @override
  String get translateScopePage => 'صفحة';

  @override
  String get translateScopeDocument => 'المستند كاملًا';

  @override
  String get translateTo => 'الترجمة إلى';

  @override
  String get translateAction => 'ترجمة';

  @override
  String get translateHintText => 'الصق أو اكتب النص المراد ترجمته';

  @override
  String get translateWorking => 'جارٍ الترجمة…';

  @override
  String get translateSaveAsPdf => 'حفظ كملف PDF';

  @override
  String get studyNotConfigured => 'تتطلب أدوات الدراسة الذكاء الاصطناعي السحابي، وهو غير مُعدّ بعد.';

  @override
  String get studyNotes => 'ملاحظات دراسية';

  @override
  String get studyFlashcards => 'بطاقات تعليمية';

  @override
  String get studyQuiz => 'اختبار';

  @override
  String get studyQa => 'أسئلة تدريبية';

  @override
  String get studyGlossary => 'مسرد';

  @override
  String get studyExplain => 'شرح مبسّط';

  @override
  String get studyScopePage => 'هذه الصفحة';

  @override
  String get studyScopeRange => 'نطاق صفحات';

  @override
  String studyPagesRange(int from, int to) {
    return 'الصفحات $from–$to';
  }

  @override
  String get studyGenerate => 'إنشاء';

  @override
  String get studyFlip => 'المس لرؤية الإجابة';

  @override
  String get studyFlipBack => 'المس لرؤية السؤال';

  @override
  String get studyCorrect => 'صحيح';

  @override
  String studyIncorrect(String answer) {
    return 'ليس تمامًا. الإجابة هي: $answer';
  }

  @override
  String studyScore(int score, int total) {
    return '$score من $total صحيحة';
  }

  @override
  String get convertOnDevice => 'على الجهاز';

  @override
  String get convertCloudHigh => 'PDF NOVA Cloud · دقة عالية';

  @override
  String get convertNeedsCloud => 'يتطلب هذا التحويل PDF NOVA Cloud.';

  @override
  String get convertFidelityBasic => 'تم التحويل على هاتفك: يُحتفظ بالنص والعناوين والقوائم والجداول والصور. قد تختلف الخطوط والمواضع الدقيقة (تخطيط بسيط).';

  @override
  String get convertFidelityTables =>
      'تم التحويل على هاتفك: تصبح جداول كل صفحة ورقة بخلايا حقيقية. تُحفظ الأرقام والنسب المئوية والتواريخ الواضحة كقيم؛ ويُحتفظ بالخط العريض والألوان وتعبئة الخلايا والحدود والعناوين المدمجة. يذهب النص خارج الجداول إلى ورقة «نص». الصور والمخططات غير مضمّنة.';

  @override
  String get convertFidelityHigh => 'دقة عالية مع PDF NOVA Cloud (خدمات Adobe PDF): يُرفع الملف ويُحوَّل ثم يُحذف.';

  @override
  String get convertUnsupported => 'لا يمكن تحويل هذا النوع من الملفات.';

  @override
  String get convertConverting => 'جارٍ التحويل…';

  @override
  String get scanDetectingPage => 'جارٍ اكتشاف الصفحة…';

  @override
  String get scanProcessing => 'جارٍ تسوية الصفحة وتحسينها…';

  @override
  String get scanProcessFailed => 'تعذّرت معالجة هذه الصفحة. عدّل الزوايا وحاول مرة أخرى.';

  @override
  String get scanHoldCompare => 'اضغط مطوّلاً لرؤية الصورة الأصلية';

  @override
  String get proTitle => 'PDF NOVA Pro';

  @override
  String get proSubtitle => 'افتح مساحة العمل الكاملة لمستنداتك.';

  @override
  String get proBenefitNoAds => 'بلا إعلانات';

  @override
  String get proBenefitOperations => 'عمليات PDF غير محدودة';

  @override
  String get proBenefitSigning => 'توقيع غير محدود';

  @override
  String get proBenefitOcr => 'التعرّف الضوئي وملفات PDF قابلة للبحث';

  @override
  String get proBenefitAi => 'كل ميزات الذكاء الاصطناعي';

  @override
  String get proBenefitTools => 'أدوات التحويل والتحرير';

  @override
  String get proPlanLifetime => 'مدى الحياة';

  @override
  String get proBestValue => 'أفضل قيمة';

  @override
  String get proLaunchOffer => 'عرض الإطلاق';

  @override
  String proOneTime(String price) {
    return '$price دفعة واحدة';
  }

  @override
  String proPerMonthEquivalent(String price) {
    return '≈ $price / شهر';
  }

  @override
  String get proGet => 'احصل على PDF NOVA Pro';

  @override
  String get proStoreSoon => 'ستُتاح المشتريات فور توفّر PDF NOVA على Google Play. كل ما عدا ذلك يعمل مجانًا.';

  @override
  String get proUsdNote => 'الأسعار بالدولار الأمريكي؛ يعرض Google Play السعر بعملتك قبل الدفع.';

  @override
  String get proRenewal => 'تتجدّد الخطتان الشهرية والسنوية تلقائيًا حتى تلغيهما في Google Play. خطة مدى الحياة دفعة واحدة.';

  @override
  String get proCompareTitle => 'المجاني أم Pro';

  @override
  String get proColFree => 'مجاني';

  @override
  String get proColPro => 'Pro';

  @override
  String get proRowBasics => 'فتح وقراءة وبحث وتنظيم';

  @override
  String get proRowAds => 'الإعلانات';

  @override
  String get proRowOperations => 'عمليات PDF';

  @override
  String get proRowRewarded => 'إعلانات بمكافأة لفتح المزيد';

  @override
  String get proRowSigning => 'التوقيع';

  @override
  String get proRowOcr => 'التعرّف الضوئي وPDF قابل للبحث';

  @override
  String get proRowAi => 'ميزات الذكاء الاصطناعي';

  @override
  String get proRowTools => 'التحويل والتحرير';

  @override
  String get proRowScanner => 'الماسح والأدوات المتقدمة';

  @override
  String get proCellIncluded => 'مضمَّن';

  @override
  String get proCellShown => 'تظهر';

  @override
  String get proCellNone => 'لا شيء';

  @override
  String get proCellLimited => 'محدود';

  @override
  String get proCellUnlimited => 'غير محدود';

  @override
  String get proCellRequired => 'مطلوبة';

  @override
  String get proCellNever => 'أبدًا';

  @override
  String get proActive => 'أنت مشترك في Pro';

  @override
  String get proManage => 'إدارة الاشتراك';

  @override
  String get aiQuotaSeePro => 'اكتشف PDF NOVA Pro';

  @override
  String get toolInsertPages => 'إدراج صفحات';

  @override
  String get toolInsertPagesSub => 'صفحات فارغة أو ملف PDF آخر أو مسح ضوئي';

  @override
  String get toolRemoveBlank => 'حذف الصفحات الفارغة';

  @override
  String get toolRemoveBlankSub => 'البحث عن الصفحات الفارغة وحذفها';

  @override
  String get toolGrayscale => 'تدرّج رمادي / أبيض وأسود';

  @override
  String get toolGrayscaleSub => 'نسخة رمادية أو بالأبيض والأسود';

  @override
  String get toolResizePages => 'تغيير حجم الصفحات';

  @override
  String get toolResizePagesSub => 'ملاءمة الصفحات لمقاس A4 وLetter وغيرها';

  @override
  String get toolExtractImages => 'استخراج الصور';

  @override
  String get toolExtractImagesSub => 'حفظ الصور الموجودة داخل ملف PDF';

  @override
  String get toolToc => 'جدول المحتويات';

  @override
  String get toolTocSub => 'عدّل الإشارات المرجعية والفصول';

  @override
  String get toolLetterhead => 'ورق رسمي / خلفية';

  @override
  String get toolLetterheadSub => 'أضف ورقًا رسميًا أو خلفية إلى الصفحات';

  @override
  String get toolPdfA => 'أرشيف PDF/A';

  @override
  String get toolPdfASub => 'احفظ نسخة PDF/A للأرشفة';

  @override
  String get toolFindReplace => 'بحث واستبدال';

  @override
  String get toolFindReplaceSub => 'استبدل كلمات في الملف كله';

  @override
  String get toolCreateForm => 'إنشاء نموذج قابل للتعبئة';

  @override
  String get toolCreateFormSub => 'حقول نصية ومربعات اختيار وتوقيعات';

  @override
  String get toolAddLinks => 'إضافة رابط';

  @override
  String get toolAddLinksSub => 'اربط نصًا أو مناطق بموقع أو صفحة';

  @override
  String get toolDuplexScan => 'مسح على الوجهين';

  @override
  String get toolDuplexScanSub => 'امسح الوجوه الأمامية ثم الخلفية بالترتيب';

  @override
  String get scanModeDuplex => 'على الوجهين';

  @override
  String get duplexHint => 'امسح كل الوجوه الأمامية أولاً';

  @override
  String get duplexScanBacks => 'انتهيت من الوجوه الأمامية؟ اضغط هنا ثم اقلب الرزمة';

  @override
  String duplexBacks(int done, int total) {
    return 'الوجوه الخلفية $done من $total';
  }

  @override
  String get bookTwoPages => 'صفحتان في كل صورة';

  @override
  String get scanRemoveBlank => 'حذف الصفحات الفارغة';

  @override
  String get scanRemoveBlankBody => 'تخطّي الوجوه الفارغة، مثل ظهر ورقة مطبوعة على وجه واحد';

  @override
  String get scanAllBlank => 'تبدو كل الصفحات فارغة. أوقف «حذف الصفحات الفارغة» للاحتفاظ بها.';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get insertAction => 'إدراج الصفحات';

  @override
  String get insertScanAction => 'فتح الماسح';

  @override
  String get insertPosition => 'الموضع';

  @override
  String get insertAtStart => 'في البداية';

  @override
  String insertAfterPage(int page) {
    return 'بعد الصفحة $page';
  }

  @override
  String get insertWhat => 'ماذا تريد أن تدرج؟';

  @override
  String get insertBlank => 'فارغة';

  @override
  String get insertFromPdf => 'PDF';

  @override
  String get insertScan => 'مسح';

  @override
  String insertBlankCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صفحة فارغة', few: '$count صفحات فارغة', two: 'صفحتان فارغتان', one: 'صفحة فارغة واحدة');
    return '$_temp0';
  }

  @override
  String get insertChoosePdf => 'اختر ملف PDF';

  @override
  String get insertWhichPages => 'الصفحات المراد إدراجها (فارغ = الكل)';

  @override
  String get insertScanInfo => 'امسح الصفحات الجديدة بالكاميرا. عند التصدير تُدرج في هذا الملف في الموضع المختار ضمن نسخة جديدة، ويبقى الأصل دون تغيير.';

  @override
  String blankAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'حذف $count صفحة', few: 'حذف $count صفحات', two: 'حذف صفحتين', one: 'حذف صفحة واحدة', zero: 'حذف الصفحات');
    return '$_temp0';
  }

  @override
  String get blankScanning => 'جارٍ البحث عن الصفحات الفارغة…';

  @override
  String get blankNone => 'لم يتم العثور على صفحات فارغة';

  @override
  String blankFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُثر على $count صفحة فارغة. اضغط على صفحة للاحتفاظ بها.',
      few: 'عُثر على $count صفحات فارغة. اضغط على صفحة للاحتفاظ بها.',
      two: 'عُثر على صفحتين فارغتين. اضغط على صفحة للاحتفاظ بها.',
      one: 'عُثر على صفحة فارغة واحدة. اضغط عليها للاحتفاظ بها.',
    );
    return '$_temp0';
  }

  @override
  String get recolorAction => 'تحويل';

  @override
  String get recolorGray => 'تدرّج رمادي';

  @override
  String get recolorBw => 'أبيض وأسود';

  @override
  String get recolorInfo => 'يُعاد رسم الصفحات بدقة 200 نقطة في البوصة بالرمادي أو بالأبيض والأسود الخالص، وهو مثالي للطباعة. يبقى النص قابلاً للبحث.';

  @override
  String get resizeAction => 'تغيير الحجم';

  @override
  String get resizeSize => 'مقاس الصفحة';

  @override
  String get resizeMargin => 'الهامش';

  @override
  String get marginNone => 'بلا هامش';

  @override
  String get marginSmall => 'صغير (1 سم)';

  @override
  String get marginLarge => 'كبير (2 سم)';

  @override
  String get resizeInfo => 'تأخذ كل صفحة الحجم الجديد ويُنقل محتواها ويُحجَّم. تبقى التعليقات والروابط وحقول النماذج في موضعها الأصلي.';

  @override
  String get extractImagesAction => 'استخراج الصور';

  @override
  String get extractImagesInfo =>
      'تُستخرج فقط الصور المضمّنة في ملف PDF (صور فوتوغرافية، شعارات، صفحات ممسوحة) بجودتها الأصلية، وتُتجاهل الصور المكررة. النص والرسومات المتجهية ليست صورًا: لالتقاط صفحات كاملة كما تظهر، حوّلها إلى JPG أو PNG.';

  @override
  String get extractImagesNone => 'لا يحتوي هذا الملف على صور مضمّنة.';

  @override
  String get tocAction => 'حفظ المحتويات';

  @override
  String get tocEmpty => 'لا يحتوي هذا الملف على جدول محتويات بعد. أضف عناصر أدناه.';

  @override
  String get tocTitle => 'العنوان';

  @override
  String get tocPage => 'الصفحة';

  @override
  String get tocOutdent => 'إنقاص المسافة البادئة';

  @override
  String get tocIndent => 'زيادة المسافة البادئة';

  @override
  String get tocMoveUp => 'نقل لأعلى';

  @override
  String get tocMoveDown => 'نقل لأسفل';

  @override
  String get tocAdd => 'إضافة عنصر';

  @override
  String tocNewEntry(int number) {
    return 'الفصل $number';
  }

  @override
  String get letterheadAction => 'تطبيق الترويسة';

  @override
  String get letterheadChoosePdf => 'ملف PDF للترويسة';

  @override
  String get letterheadChooseImage => '…أو صورة';

  @override
  String get letterheadFirstOnly => 'الصفحة الأولى فقط';

  @override
  String get letterheadInfo => 'توضع ترويستك خلف محتوى كل صفحة، كالورق المطبوع مسبقاً.';

  @override
  String get pdfaAction => 'إنشاء PDF/A';

  @override
  String get pdfaInfo => 'ينشئ نسخة أرشيفية PDF/A-2b: تُحفظ كل صفحة كصورة مع نص غير مرئي قابل للبحث. لا تُحفظ الروابط والنماذج والطبقات.';

  @override
  String get replaceAction => 'استبدال الكل';

  @override
  String replaceDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استبدال $count تطابقاً',
      few: 'تم استبدال $count تطابقات',
      two: 'تم استبدال تطابقين',
      one: 'تم استبدال تطابق واحد',
      zero: 'لم يُستبدل شيء',
    );
    return '$_temp0';
  }

  @override
  String get findLabel => 'بحث';

  @override
  String get replaceLabel => 'استبدال بـ';

  @override
  String get matchCase => 'مطابقة حالة الأحرف';

  @override
  String get findCountAction => 'عدّ التطابقات';

  @override
  String get findNone => 'لا توجد تطابقات';

  @override
  String findCount(int count, int pages) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count تطابقاً', few: '$count تطابقات', two: 'تطابقان', one: 'تطابق واحد');
    String _temp1 = intl.Intl.pluralLogic(pages, locale: localeName, other: '$pages صفحة', few: '$pages صفحات', two: 'صفحتين', one: 'صفحة واحدة');
    return '$_temp0 في $_temp1';
  }

  @override
  String findSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تطابقات موزّعة على أجزاء نص متعددة ولا يمكن استبدالها.',
      one: 'تطابق واحد موزّع على أجزاء نص متعددة ولا يمكن استبداله.',
    );
    return '$_temp0';
  }

  @override
  String formAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إنشاء النموذج ($count حقلاً)',
      few: 'إنشاء النموذج ($count حقول)',
      two: 'إنشاء النموذج (حقلان)',
      one: 'إنشاء النموذج (حقل واحد)',
      zero: 'إنشاء النموذج',
    );
    return '$_temp0';
  }

  @override
  String formFieldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count حقلاً', few: '$count حقول', two: 'حقلان', one: 'حقل واحد');
    return '$_temp0';
  }

  @override
  String get formFieldText => 'نص';

  @override
  String get formFieldMultiline => 'فقرة';

  @override
  String get formFieldCheckbox => 'مربع اختيار';

  @override
  String get formFieldSignature => 'توقيع';

  @override
  String get formDrawHint => 'اسحب على الصفحة لرسم حقل. انقر على حقل لتحريكه أو تغيير حجمه أو حذفه.';

  @override
  String get linkTargetTitle => 'الربط إلى';

  @override
  String get linkWebsite => 'موقع ويب';

  @override
  String get linkEmail => 'بريد إلكتروني';

  @override
  String get linkPhone => 'هاتف';

  @override
  String get linkPage => 'صفحة';

  @override
  String linkToPage(int page) {
    return 'الصفحة $page';
  }

  @override
  String linksAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'إضافة $count رابطاً', few: 'إضافة $count روابط', two: 'إضافة رابطين', one: 'إضافة رابط واحد', zero: 'إضافة روابط');
    return '$_temp0';
  }

  @override
  String get linkDrawHint => 'اضغط مطولًا أو انقر مرتين على النص لتحديده، أو اسحب فوق أي منطقة. انقر على رابط لتحريكه أو تغيير حجمه أو تعديله أو حذفه.';

  @override
  String get toolTypicalUse => 'استخدام نموذجي';

  @override
  String get toolOpen => 'فتح الأداة';

  @override
  String toolInfoFor(String tool) {
    return 'حول $tool';
  }

  @override
  String toolAbout(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'يفتح أي ملف PDF مع تكبير سلس وبحث وإشارات مرجعية وصور مصغرة للصفحات، ويتذكر أين توقفت.',
      'read_aloud': 'يقرأ المستند بصوت عالٍ بأصوات هاتفك مع تمييز كل جملة، ويمكنه حفظ القراءة بصيغة MP3. اختر الصوت والسرعة والصفحات.',
      'reading_mode': 'يعرض الصفحات بملء الشاشة دون أشرطة أدوات، مع وضع ليلي أريح للعينين.',
      'scan': 'يلتقط المستندات الورقية بالكاميرا: يحدد PDF NOVA حواف الصفحة ويقوّمها وينظف الخلفية ثم يحفظ ملف PDF.',
      'duplex_scan': 'امسح كل الوجوه الأمامية لرزمة، ثم اقلبها وامسح الوجوه الخلفية. يرتب PDF NOVA كل صفحة في مكانها ويمكنه تجاهل الوجوه الخلفية الفارغة.',
      'high_speed_scan': 'يلتقط صفحة تلقائيًا كلما ثبّتّ صفحة جديدة أمام الكاميرا، فتمسح رزمة كاملة دون لمس الشاشة.',
      'id_scan': 'يمسح وجهي بطاقة الهوية ويضعهما بالحجم الحقيقي على صفحة واحدة.',
      'receipt_scan': 'يمسح الإيصالات الطويلة الضيقة ويقرأ اسم المتجر والتاريخ والإجمالي والضريبة لتقارير المصروفات.',
      'book_scan': 'يمسح الكتب المفتوحة ويسطّح الصفحات المنحنية ويمكنه تقسيم الصفحتين المتقابلتين إلى صفحتين منفصلتين.',
      'image_to_pdf': 'يحوّل الصور (JPG وPNG وWEBP) إلى ملف PDF واحد بالترتيب والحجم والهوامش التي تختارها.',
      'text_to_pdf': 'ينشئ ملف PDF نظيفًا من نص تكتبه أو تلصقه.',
      'create_pdf': 'يملأ قالبًا جاهزًا (سيرة ذاتية، فاتورة، رسالة، مخطط، تقرير وغيرها) ببياناتك ويصدّر ملف PDF جاهزًا للطباعة.',
      'web_to_pdf': 'يحفظ صفحة ويب عامة بصيغة PDF باستخدام محرك المتصفح في هاتفك.',
      'edit_text': 'عدّل النص الموجود وأضف نصًا جديدًا وضع الصور مباشرة على الصفحات. تتم مطابقة الخطوط بأقرب شكل ممكن.',
      'annotate': 'ظلّل وسطّر وارسم وأضف ملاحظات وأشكالًا وأختامًا. تبقى التعليقات قابلة للتعديل في برامج قراءة PDF الأخرى.',
      'add_image': 'يضع صورة أو شعارًا على أي صفحة، ثم يمكنك تحريكه وتغيير حجمه وتدويره.',
      'whiteout': 'يغطي المحتوى بمربعات بيضاء لإخفائه بصريًا فقط، ويظل النص تحته قابلًا للبحث؛ استخدم «الحجب» لحذفه فعليًا.',
      'find_replace': 'يبحث عن كلمة أو عبارة في الملف ويستبدل كل تطابق مع الحفاظ على مظهر النص المحيط.',
      'add_links': 'يحوّل نصًا محددًا أو أي منطقة من الصفحة إلى رابط لموقع ويب أو بريد إلكتروني أو رقم هاتف أو صفحة أخرى. يمكن تحريك الروابط وتغيير حجمها وتعديلها أو حذفها قبل الحفظ.',
      'sign': 'ارسم توقيعك أو اكتبه أو استورده، ثم ضعه على الصفحة واضبط حجمه وموضعه وزاويته. هذا توقيع بصورة وليس توقيعًا رقميًا بشهادة.',
      'fill_forms': 'يملأ الحقول النصية ومربعات الاختيار والقوائم في نماذج PDF التفاعلية ويحفظ النموذج المكتمل.',
      'create_form': 'يرسم حقولًا نصية ومربعات اختيار وحقول توقيع قابلة للتعبئة على أي ملف PDF.',
      'merge': 'يجمع عدة ملفات PDF في ملف واحد بالترتيب الذي تختاره.',
      'split': 'يقسّم ملف PDF إلى ملفات منفصلة حسب نطاقات الصفحات أو كل صفحة أو عدد ثابت من الصفحات.',
      'organize': 'أعد ترتيب الصفحات ودوّرها وكرّرها واحذفها باستخدام الصور المصغرة.',
      'extract_pages': 'ينسخ الصفحات التي تختارها إلى ملف PDF جديد دون تغيير الأصل.',
      'crop_pages': 'يقص هوامش صفحة واحدة أو كل الصفحات.',
      'insert_pages': 'يضيف صفحات فارغة أو صفحات من ملف PDF آخر أو صفحات ممسوحة حديثًا في أي موضع.',
      'remove_blank': 'يعثر على الصفحات الفارغة أو شبه الفارغة ويتيح لك مراجعتها قبل حذفها.',
      'resize_pages': 'يغيّر حجم كل الصفحات إلى A4 أو Letter أو Legal أو A5 أو A3 بالهامش الذي تختاره.',
      'toc': 'ينشئ ويعدّل الإشارات المرجعية (الفهرس) التي تعرضها برامج قراءة PDF في لوحتها الجانبية.',
      'compress': 'يصغّر ملف PDF بتحسين الصور والبنية، ويعرض الحجم الحقيقي قبل وبعد.',
      'flatten': 'يدمج التعليقات وحقول النماذج في الصفحة بحيث لا يمكن تغييرها بعد ذلك.',
      'repair': 'يُصلح ملف PDF لا يُفتح أو يُعرض بشكل خاطئ ويعيد بناء بنيته الداخلية مع الحفاظ على أكبر قدر من المحتوى.',
      'grayscale': 'ينشئ نسخة رمادية أو بالأبيض والأسود من الملف مع بقاء النص قابلًا للتحديد.',
      'pdf_to_jpg': 'يحفظ كل صفحة كصورة JPG بالدقة التي تختارها.',
      'pdf_to_png': 'يحفظ كل صفحة كصورة PNG دون فقدان للجودة.',
      'pdf_to_text': 'يصدّر كل نص الملف في ملف TXT.',
      'extract_images': 'يحفظ الصور الموجودة داخل ملف PDF كملفات منفصلة مع تجاهل المكرر.',
      'pdfa': 'ينشئ نسخة PDF/A للأرشفة طويلة الأمد يبقى مظهرها كما هو في المستقبل.',
      'office_to_pdf': 'يحوّل ملفات Word وExcel وPowerPoint (DOCX وXLSX وPPTX) إلى PDF على هاتفك.',
      'excel_to_pdf': 'يحوّل جداول Excel ‏(XLSX وXLS وODS) إلى PDF على هاتفك: الخلايا والأعمدة والأوراق في صفحات.',
      'pdf_to_office': 'يحوّل ملف PDF إلى مستند Word أو جدول Excel أو عرض PowerPoint قابل للتعديل، وترى قبل التحويل ما سيتم الاحتفاظ به.',
      'protect': 'يشفّر الملف بكلمة مرور (AES-256) ويمكنه منع الطباعة أو النسخ.',
      'unlock': 'يزيل كلمة المرور من ملف يحق لك فتحه، باستخدام كلمة المرور الصحيحة.',
      'redact': 'حدّد مناطق أو ابحث عن كلمات، واضبط المربعات السوداء، ثم احذف المحتوى تحتها نهائيًا بحيث لا يمكن استرجاعه.',
      'metadata': 'يعرض ويحذف خصائص المستند المخفية مثل المؤلف والعنوان والتطبيق المنشئ والتواريخ.',
      'watermark': 'يضيف «سري» أو «مسودة» أو «نسخة» أو نصك الخاص على الصفحات، باللون والزاوية والشفافية التي تختارها.',
      'page_numbers': 'يضيف أرقام الصفحات في أي زاوية أو في الوسط، بالتنسيق والحجم ورقم البدء الذي تختاره.',
      'header_footer': 'ينشئ رؤوسًا وتذييلات بمناطق يسار ووسط ويمين للنص والشعارات والتاريخ واسم الملف وأرقام الصفحات، مع معاينة مباشرة.',
      'stamp': 'يضع ختمًا بإطار مثل «معتمد» أو «مرفوض» أو «تمت المراجعة» أو «مسودة» أو نصك الخاص، مع تاريخ اليوم إن شئت.',
      'letterhead': 'يضع ورقتك الرسمية بصيغة PDF أو صورة خلف كل صفحة، أو خلف الصفحة الأولى فقط.',
      'ocr': 'يتعرف على النص في الصفحات الممسوحة والصور على هاتفك لتتمكن من نسخه وتعديله.',
      'searchable_pdf': 'يضيف طبقة نص غير مرئية إلى الصفحات الممسوحة ليصبح الملف قابلًا للبحث ونسخ النص.',
      'ask_pdf': 'اطرح أسئلة بكلماتك واحصل على إجابات مبنية على المستند فقط، مع الصفحات التي جاءت منها.',
      'summarize': 'يلخّص المستند ويعدّد النقاط الرئيسية والتواريخ والمبالغ، وكل منها مرتبط بصفحته.',
      'tasks': 'يعدّد المهام والالتزامات والمواعيد النهائية في المستند مع المسؤول عنها والصفحة التي وردت فيها.',
      'compare': 'يقارن نسختين من ملف PDF ويعرض النص المضاف والمحذوف والمعدّل.',
      'extract_tables': 'يكتشف الجداول في الصفحات ويصدّرها بصيغة CSV لبرامج الجداول.',
      'receipt_extract': 'يقرأ اسم البائع والتاريخ والإجمالي والضريبة من الإيصالات ويصدّرها بصيغة CSV.',
      'translate': 'يترجم نص المستند إلى لغة أخرى على هذا الهاتف بنماذج لغوية منزّلة أو بالذكاء الاصطناعي السحابي، ويحفظه كملف PDF جديد.',
      'study': 'ينشئ مواد دراسية من ملف PDF: ملاحظات وبطاقات تعليمية واختبارات وأسئلة تدريب وامتحان ومسارد ومخططات وغيرها، وكل منها مرتبط بصفحته.',
      'multi_ai': 'اطرح سؤالًا واحدًا على عدة مستندات معًا واحصل على إجابة تذكر المستند والصفحة لكل معلومة.',
      'cert_sign': 'يوقّع ملف PDF رقميًا بشهادتك (‎.p12 / .pfx). يثبت التوقيع هوية الموقّع ويُظهر إن عُدّل الملف بعد ذلك.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'افتح عقدًا من بريدك وابحث فيه عن «الإنهاء».',
      'read_aloud': 'حوّل تقريرًا إلى MP3 لتستمع إليه في طريقك.',
      'reading_mode': 'اقرأ فصلًا طويلًا في السرير ليلًا.',
      'scan': 'امسح عقدًا موقّعًا وأعده بصيغة PDF.',
      'duplex_scan': 'رقمن رزمة من الرسائل المطبوعة على الوجهين دفعة واحدة.',
      'high_speed_scan': 'امسح مذكرة من 20 صفحة في دقيقة.',
      'id_scan': 'أرسل نسخة من بطاقة هويتك إلى المؤجر.',
      'receipt_scan': 'احتفظ بإيصالات رحلة عمل لاسترداد المصاريف.',
      'book_scan': 'امسح فصلًا من كتاب المكتبة.',
      'image_to_pdf': 'اجمع صور واجباتك المدرسية في ملف PDF واحد.',
      'text_to_pdf': 'حوّل ملاحظة سريعة إلى ملف PDF للمشاركة.',
      'create_pdf': 'إعداد فاتورة أنيقة لعميل في دقيقتين.',
      'web_to_pdf': 'احفظ مقالًا من الإنترنت لقراءته دون اتصال.',
      'edit_text': 'صحّح خطأً مطبعيًا في فاتورة PDF.',
      'annotate': 'علّق على مسودة لزميلك.',
      'add_image': 'أضف شعار شركتك إلى عرض سعر.',
      'whiteout': 'أخفِ ملاحظة مكتوبة بخط اليد قبل الطباعة.',
      'find_replace': 'غيّر «2025» إلى «2026» في قائمة أسعار كاملة.',
      'add_links': 'اجعل عنوان الموقع في كتيّب قابلًا للنقر.',
      'sign': 'وقّع عقد إيجار وأعد إرساله.',
      'fill_forms': 'املأ طلب توظيف من هاتفك.',
      'create_form': 'أنشئ نموذج تسجيل يملؤه الناس على هواتفهم.',
      'merge': 'اجمع خطاب التقديم والسيرة الذاتية والشهادات في ملف واحد.',
      'split': 'افصل فصول دليل الاستخدام.',
      'organize': 'أعد الصفحات الممسوحة إلى ترتيبها الصحيح.',
      'extract_pages': 'أرسل الصفحة 3 فقط من تقرير طويل.',
      'crop_pages': 'أزل الهوامش البيضاء العريضة قبل الطباعة.',
      'insert_pages': 'أضف صفحة موقّعة وممسوحة إلى عقد.',
      'remove_blank': 'نظّف مسحًا يحتوي على وجوه خلفية فارغة.',
      'resize_pages': 'حوّل مستندًا بمقاس Letter إلى A4 قبل الطباعة.',
      'toc': 'أضف إشارات مرجعية للفصول إلى رسالة جامعية طويلة.',
      'compress': 'صغّر ملفًا ممسوحًا ليناسب حد مرفقات البريد.',
      'flatten': 'اقفل نموذجًا مكتملًا قبل إرساله.',
      'repair': 'استعد ملف PDF انقطع تنزيله.',
      'grayscale': 'وفّر الحبر عند طباعة شرائح ملونة.',
      'pdf_to_jpg': 'انشر صفحة من منشور إعلاني على وسائل التواصل.',
      'pdf_to_png': 'احصل على صورة واضحة لمخطط.',
      'pdf_to_text': 'انسخ نص تقرير إلى تطبيق الملاحظات.',
      'extract_images': 'استخرج صور المنتجات من كتالوج.',
      'pdfa': 'أرشف الفواتير لمحاسبك.',
      'office_to_pdf': 'حوّل سيرتك الذاتية من Word إلى PDF قبل التقديم.',
      'excel_to_pdf': 'إرسال قائمة أسعار أو ميزانية بصيغة PDF يفتحها الجميع.',
      'pdf_to_office': 'عدّل نص رسالة PDF في Word.',
      'protect': 'احمِ كشف راتب قبل إرساله بالبريد.',
      'unlock': 'أزل كلمة المرور من كشف حساب تفتحه كثيرًا.',
      'redact': 'احذف البيانات الشخصية قبل مشاركة مستند.',
      'metadata': 'أزل اسمك من ملف قبل نشره.',
      'watermark': 'علّم مقترحًا بأنه «مسودة».',
      'page_numbers': 'رقّم صفحات كتيّب مطبوع.',
      'header_footer': 'ضع شعارك في الأعلى و«صفحة 2 من 14» في الأسفل.',
      'stamp': 'علّم فاتورة بأنها «معتمدة».',
      'letterhead': 'ضع رسالة عادية على الورق الرسمي للشركة.',
      'ocr': 'انسخ فقرة من صفحة كتاب ممسوحة.',
      'searchable_pdf': 'اجعل أرشيفًا ممسوحًا قابلًا للبحث.',
      'ask_pdf': 'اسأل «ما مدة الإشعار؟» عن عقد.',
      'summarize': 'اعرف خلاصة تقرير من 40 صفحة.',
      'tasks': 'اعرف ما عليك فعله ومتى في عقد إيجار.',
      'compare': 'تحقق مما تغيّر في عقد معدّل.',
      'extract_tables': 'انقل جدول أسعار إلى Excel.',
      'receipt_extract': 'جهّز تقرير مصروفات.',
      'translate': 'اقرأ عقدًا ألمانيًا بالعربية.',
      'study': 'راجع فصلًا من المقرر ببطاقات تعليمية واختبار تدريبي.',
      'multi_ai': 'قارن الأسعار في ثلاثة عروض أسعار.',
      'cert_sign': 'توقيع ملف مناقصة بشهادة شركتك.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String successSavedTo(String path) {
    return 'تم الحفظ في $path';
  }

  @override
  String saveFolderLost(String folder) {
    return 'لم يعد بإمكان PDF NOVA الكتابة في $folder. اختر المجلد مرة أخرى من الإعدادات.';
  }

  @override
  String get saveFolderAskTitle => 'أين يحفظ PDF NOVA ملفاتك؟';

  @override
  String saveFolderAskBody(String folder) {
    return 'اختر مجلدًا مرة واحدة، وستُحفظ فيه ملفات PDF والمسوحات والتحويلات وتظهر في مدير الملفات. نصيحة: أنشئ مجلدًا باسم $folder داخل Documents.';
  }

  @override
  String get saveFolderChoose => 'اختيار مجلد';

  @override
  String get saveFolderNotNow => 'ليس الآن';

  @override
  String get settingsSaveLocationDocumentsBody => 'موصى به. يظهر في تطبيق الملفات والتطبيقات الأخرى، مرتبًا في PDF وScans وWord وExcel وغيرها.';

  @override
  String get settingsSaveLocationPick => 'اختيار مجلد…';

  @override
  String settingsSaveLocationChange(String folder) {
    return 'تغيير المجلد ($folder)';
  }

  @override
  String get settingsSaveLocationPickBody => 'الحفظ في مجلد تختاره على الهاتف أو بطاقة SD.';

  @override
  String get settingsSaveLocationAppOnly => 'داخل PDF NOVA فقط';

  @override
  String get settingsSaveLocationAppOnlyBody => 'تبقى الملفات في المكتبة الخاصة بالتطبيق. استخدم «مشاركة» أو «حفظ على الجهاز» لنسخ ملف منها.';

  @override
  String settingsSaveLocationNow(String path) {
    return 'ستُحفظ الملفات الجديدة في $path';
  }

  @override
  String get commonEdit => 'تعديل';

  @override
  String get linkHighlight => 'تظليل';

  @override
  String get linkAddLink => 'إضافة رابط';

  @override
  String linksSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'حفظ $count تغييرات', one: 'حفظ تغيير واحد', zero: 'حفظ');
    return '$_temp0';
  }

  @override
  String get redactPreviewBanner => 'معاينة: لم يُحذف شيء بعد. اضبط المربعات، ثم انقر «تطبيق الحجب» لحذف المحتوى نهائيًا.';

  @override
  String get redactPreviewLabel => 'معاينة';

  @override
  String get redactDone => 'تم تطبيق الحجب';

  @override
  String get signAddSignature => 'إضافة توقيع';

  @override
  String get signPlacingHint => 'اسحب للتحريك · اسحب زاوية لتغيير الحجم · المقبض العلوي للتدوير';

  @override
  String get hfContent => 'المحتوى';

  @override
  String get hfBlank => 'فارغ';

  @override
  String get hfText => 'نص';

  @override
  String get hfPageNumber => 'رقم الصفحة';

  @override
  String get hfPageOfTotalLabel => 'صفحة X من Y';

  @override
  String get hfTotalPages => 'عدد الصفحات';

  @override
  String get hfDate => 'التاريخ';

  @override
  String get hfFileName => 'اسم الملف';

  @override
  String get hfImage => 'صورة / شعار';

  @override
  String hfPageOfTotal(String page, String total) {
    return 'صفحة $page من $total';
  }

  @override
  String get hfTextHint => 'مثل: سري أو اسم مشروع';

  @override
  String get hfChooseImage => 'اختيار صورة';

  @override
  String get hfChangeImage => 'تغيير الصورة';

  @override
  String get hfImageSize => 'حجم الشعار';

  @override
  String get hfFont => 'الخط';

  @override
  String get hfMargin => 'الهامش';

  @override
  String get hfSkipFirst => 'صفحة أولى مختلفة';

  @override
  String get hfSkipFirstBody => 'بدون رأس أو تذييل في الصفحة 1 (صفحة الغلاف)';

  @override
  String get hfMirror => 'عكس في الصفحات الزوجية';

  @override
  String get hfMirrorBody => 'تبديل اليسار واليمين في الصفحات الزوجية للكتيبات المطبوعة';

  @override
  String get convertFidelityLayoutDocx =>
      'تم التحويل على هاتفك إلى مستند Word قابل للتعديل: حجم الصفحة، والنص بخطه (يستبدل Word الخط غير المثبت) وحجمه ووزنه ومائله ولونه ومحاذاته وتباعد أسطره وموضعه؛ والقوائم وأعمدة النص والجداول (تعبئة الخلايا والحدود والعناوين المدمجة) والمساحات الملونة والخطوط والصور (مع الشفافية) والرأس/التذييل. لا يُعاد إنتاج تباعد الأحرف والمخططات والمنحنيات والشعارات المرسومة.';

  @override
  String get convertFidelityLayoutPptx =>
      'تم التحويل على هاتفك: شريحة لكل صفحة بحجم الصفحة. تصبح المستطيلات والخطوط والصور أشكالًا قابلة للتعديل فوق صورة لبقية رسومات الصفحة (المنحنيات والمخططات)؛ ويصبح كل النص مربعات نص قابلة للتعديل في مكانها بخطوطها وأحجامها ووزنها وألوانها. تُقرأ الصفحات الممسوحة بـ OCR عند تفعيله.';

  @override
  String get studyConcepts => 'المفاهيم الأساسية';

  @override
  String get studySummary => 'ملخص القسم';

  @override
  String get studyOutline => 'مخطط دراسي';

  @override
  String get studyMindmap => 'خريطة ذهنية';

  @override
  String get studyFormulas => 'الصيغ';

  @override
  String get studyCompare => 'مقارنة مفاهيم';

  @override
  String get studyExam => 'وضع الامتحان';

  @override
  String get studyLikely => 'أسئلة امتحان محتملة';

  @override
  String get studyReview => 'مراجعة للذاكرة';

  @override
  String get studyAskMe => 'اسألني';

  @override
  String get studyLearn => 'تعلّم';

  @override
  String get studyPractise => 'تدرّب';

  @override
  String get studyScope => 'من';

  @override
  String get studyCompareHint => 'ما الذي تريد مقارنته، مثل TCP و UDP';

  @override
  String studySource(int page) {
    return 'المصدر: صفحة $page';
  }

  @override
  String get studyAskMeStart => 'ابدأ الأسئلة';

  @override
  String get studyNothingFound => 'لم يُعثر على شيء من هذا النوع في الصفحات المختارة.';

  @override
  String get studyRegenerate => 'إعادة الإنشاء';

  @override
  String get studySave => 'حفظ المجموعة';

  @override
  String get studySaved => 'حُفظت المجموعة على هذا الجهاز';

  @override
  String get studySavedSets => 'المجموعات المحفوظة';

  @override
  String get studyNoSavedSets => 'لا توجد مجموعات محفوظة لهذا المستند بعد.';

  @override
  String get studyShowAnswer => 'إظهار الإجابة';

  @override
  String get studyShowAllAnswers => 'إظهار كل الإجابات';

  @override
  String get studyHideAllAnswers => 'إخفاء الإجابات';

  @override
  String studyReviewProgress(int done, int total) {
    return 'تمت مراجعة $done من $total';
  }

  @override
  String studyReviewDone(int known, int total) {
    return 'عرفت $known من $total';
  }

  @override
  String get studyReviewAgain => 'مراجعة ما فاتك';

  @override
  String get studyGotIt => 'كنت أعرفها';

  @override
  String get studyAgain => 'مرة أخرى';

  @override
  String studyQuestionOf(int n, int total) {
    return 'السؤال $n من $total';
  }

  @override
  String get studyYourAnswer => 'إجابتك';

  @override
  String get studyCheckAnswer => 'تحقق من إجابتي';

  @override
  String get studyVerdictCorrect => 'صحيح';

  @override
  String get studyVerdictPartly => 'صحيح جزئيًا';

  @override
  String get studyVerdictIncorrect => 'ليس تمامًا';

  @override
  String get studyMissing => 'نقاط ناقصة';

  @override
  String get studyModelAnswer => 'الإجابة المتوقعة';

  @override
  String get studyNextQuestion => 'السؤال التالي';

  @override
  String studyAskMeDone(int n) {
    return 'انتهى: أجبت عن $n أسئلة';
  }

  @override
  String studyAverageScore(int score) {
    return 'متوسط الدرجة: $score/100';
  }

  @override
  String get commonShowInFolder => 'عرض في المجلد';

  @override
  String showInFolderManual(String folder) {
    return 'افتح تطبيق الملفات: الملف موجود في $folder';
  }

  @override
  String get hfEnterHeaderText => 'أدخل نص الرأس';

  @override
  String get hfEnterFooterText => 'أدخل نص التذييل';

  @override
  String get hfFontDefault => 'الافتراضي';

  @override
  String hfFontCompatible(String font) {
    return 'متوافق مع $font';
  }

  @override
  String get hfBold => 'عريض';

  @override
  String get aiPeopleOrgs => 'الأشخاص والمؤسسات';

  @override
  String get aiTimeline => 'التسلسل الزمني للمستند';

  @override
  String get aiKeyTerms => 'المصطلحات والبنود الرئيسية';

  @override
  String get aiTypePerson => 'شخص';

  @override
  String get aiTypeOrganization => 'مؤسسة';

  @override
  String get aiTypeClause => 'بند';

  @override
  String get aiTypeTerm => 'مصطلح';

  @override
  String get ocrAutoNote => 'يكتشف تلقائيًا الصفحات العربية واللاتينية والمختلطة (عربي/لاتيني).';

  @override
  String get ocrArabicNote => 'يُقرأ بـ Tesseract (العربية والإنجليزية في الصفحة نفسها).';

  @override
  String get ocrLatinNote => 'الإنجليزية والفرنسية والإسبانية والألمانية والإيطالية تستعمل متعرّفًا واحدًا للحروف اللاتينية: أيّ منها يقرأ اللغات الخمس.';

  @override
  String ocrPagesWithoutText(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صفحات بلا نص مقروء وتبقى صورًا فقط.', one: 'صفحة واحدة بلا نص مقروء وتبقى صورة فقط.');
    return '$_temp0';
  }

  @override
  String get scanNotSearchableTitle => 'هذا الملف غير قابل للبحث';

  @override
  String get scanOcrNoText => 'لم يُتعرّف على أي نص في الصفحات الممسوحة، فحُفظ المسح دون طبقة نص. أعد المحاولة بإضاءة أفضل أو اختر لغة المستند.';

  @override
  String get scanOcrFailed => 'تم التعرّف على النص لكن تعذّرت إضافته كطبقة قابلة للبحث، فحُفظ المسح دونها. شغّل «PDF قابل للبحث» عليه لإعادة المحاولة.';

  @override
  String get qaImportPdf => 'استيراد PDF';

  @override
  String get qaScanSub => 'الكاميرا والتعرّف';

  @override
  String get qaImportSub => 'السحابة والجهاز';

  @override
  String get qaEditSub => 'النصوص والعناصر';

  @override
  String get qaToolsSuite => 'مجموعة الأدوات';

  @override
  String qaToolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count أداة', one: 'أداة واحدة');
    return '$_temp0';
  }

  @override
  String get homeAiStudy => 'الدراسة بالذكاء';

  @override
  String get categoryTax => 'الضرائب والجباية';

  @override
  String get filesViewAll => 'عرض الكل';

  @override
  String get filesAllFoldersTitle => 'كل المجلدات';

  @override
  String get searchFolders => 'المجلدات';

  @override
  String get searchDocuments => 'المستندات';

  @override
  String get settingsAccent => 'لون التمييز';

  @override
  String get accentIndigo => 'نيلي PDF NOVA';

  @override
  String get accentViolet => 'بنفسجي';

  @override
  String get accentEmerald => 'زمردي';

  @override
  String get accentBlue => 'أزرق';

  @override
  String get accentRose => 'وردي';

  @override
  String get settingsAppLock => 'القفل البيومتري';

  @override
  String get settingsAppLockCredential => 'الفتح بقفل الشاشة';

  @override
  String get settingsAppLockNotEnrolled => 'اضبط قفل الشاشة أولًا';

  @override
  String get settingsAppLockUnavailable => 'غير متاح على هذا الجهاز';

  @override
  String get appLockReason => 'فتح قفل PDF NOVA';

  @override
  String get appLockTitle => 'PDF NOVA مقفل';

  @override
  String get appLockBody => 'افتح القفل ببصمتك أو وجهك أو قفل الشاشة.';

  @override
  String get appLockUnlock => 'فتح القفل';

  @override
  String get hfShowPage => 'عرض الصفحة كاملة';

  @override
  String get hfZoomHeader => 'تكبير الرأس';

  @override
  String get hfZoomFooter => 'تكبير التذييل';

  @override
  String get signVault => 'الخزنة';

  @override
  String get signDrawTab => 'رسم';

  @override
  String get signImageTab => 'صورة';

  @override
  String get signImageBody => 'اختر صورة لتوقيعك. يقصّ PDF NOVA الهوامش الفارغة حوله.';

  @override
  String get signRemoveBackground => 'إزالة الخلفية البيضاء';

  @override
  String get signRemoveBackgroundBody => 'تصبح الورقة شفافة ويحتفظ الحبر بلونه';

  @override
  String get signChooseImage => 'اختيار صورة';

  @override
  String get signAutoSave => 'الحفظ التلقائي في الخزنة';

  @override
  String get signAutoSaveBody => 'تُحفظ التوقيعات الجديدة لإعادة استعمالها بلمسة';

  @override
  String get signDateStamp => 'إضافة التاريخ';

  @override
  String get signDateStampBody => 'تاريخ اليوم تحت التوقيع';

  @override
  String get signVaultTitle => 'التوقيعات المحفوظة';

  @override
  String get signVaultPrivate => 'على الجهاز';

  @override
  String get signDefault => 'افتراضي';

  @override
  String get signSetDefault => 'تعيين كافتراضي';

  @override
  String get adPanelNote => 'الإعلانات تُبقي PDF NOVA مجانيًا';

  @override
  String get settingsCloudStorage => 'السحابة والتخزين';

  @override
  String get settingsVaultSync => 'PDF NOVA Vault Sync';

  @override
  String get settingsVaultSyncSub => 'مزامنة مشفّرة من طرف إلى طرف';

  @override
  String get settingsStorageCleaner => 'منظّف التخزين';

  @override
  String get settingsStorageCleanerSub => 'الملفات المؤقتة وذاكرة التخزين';

  @override
  String settingsCleanSize(String size) {
    return 'تنظيف $size';
  }

  @override
  String get settingsNothingToClean => 'لا شيء للتنظيف';

  @override
  String get settingsSecurityBiometrics => 'أمان المستندات والقياسات الحيوية';

  @override
  String get settingsCryptoSignatures => 'التوقيعات التشفيرية';

  @override
  String get settingsScanner => 'الماسح الضوئي';

  @override
  String get settingsAutoRectify => 'التقويم والمنظور التلقائي';

  @override
  String get settingsAutoRectifySub => 'كشف الحواف والتقويم والقص';

  @override
  String get settingsScanQualitySub => 'أوضح لكن تستهلك ذاكرة أكثر';

  @override
  String get scanQualityFast => 'سريع (120 نقطة/بوصة)';

  @override
  String get settingsOfflineMode => 'وضع عدم الاتصال';

  @override
  String get settingsOfflineModeSub => 'كل المعالجة على هذا الجهاز';

  @override
  String get offlineModeBlocked => 'وضع عدم الاتصال مفعّل. تحتاج هذه الأداة إلى خدمة سحابية، لذا لا يمكن تشغيلها ما دامت المعالجة على هذا الجهاز.';

  @override
  String get offlineModeOpenSettings => 'إعدادات وضع عدم الاتصال';

  @override
  String get settingsVersionBuild => 'الإصدار والبناء';

  @override
  String settingsVersionValue(String version, String build) {
    return 'PDF NOVA الإصدار $version • البناء $build';
  }

  @override
  String get settingsVersionUpdates => 'تصل التحديثات عبر Google Play.';

  @override
  String get protectLocalTitle => 'مشفّر على هذا الجهاز';

  @override
  String get protectProtectedTag => 'محمي بكلمة مرور';

  @override
  String get protectUnprotectedTag => 'غير محمي';

  @override
  String get protectEncryption => 'معيار التشفير';

  @override
  String get protectRecommended => 'موصى به';

  @override
  String get protectAes256Sub => 'أقوى حماية، تدعمها قارئات PDF الحالية.';

  @override
  String get protectAes128Sub => 'لقارئات PDF القديمة (Acrobat 7 وما قبله).';

  @override
  String get protectOpenPassword => 'كلمة مرور فتح المستند';

  @override
  String get protectOpenPasswordSub => 'مطلوبة في كل مرة يُفتح فيها المستند.';

  @override
  String protectStrengthDetail(int count, int bits) {
    return '$count حرفًا • حوالي $bits بت';
  }

  @override
  String get protectRestrict => 'تقييد التعديل والنسخ';

  @override
  String get protectRestrictSub => 'اختر ما يمكن لمن يفتح الملف فعله.';

  @override
  String get protectPrintSub => 'دقة الطباعة المسموح بها';

  @override
  String get protectPrintHigh => 'دقة عالية';

  @override
  String get protectPrintLow => 'دقة منخفضة';

  @override
  String get protectCopy => 'نسخ المحتوى واستخراجه';

  @override
  String get protectCopySub => 'نسخ النصوص والصور إلى تطبيقات أخرى. تحتفظ قارئات الشاشة دائمًا بالوصول.';

  @override
  String get protectAnnotations => 'التعليقات التوضيحية وتعبئة النماذج';

  @override
  String get protectAnnotationsSub => 'التعليقات والتمييز وتعبئة حقول النماذج';

  @override
  String get protectAssembly => 'إعادة ترتيب الصفحات وتجميعها';

  @override
  String get protectAssemblySub => 'إدراج الصفحات أو تدويرها أو حذفها أو استخراجها';

  @override
  String get protectOwnerPassword => 'كلمة مرور الأذونات (اختيارية)';

  @override
  String get protectOwnerPasswordHelp => 'مطلوبة لتغيير الأذونات لاحقًا. بدونها، يمكن لأي شخص يعرف كلمة مرور الفتح رفع القيود.';

  @override
  String get protectOwnerSame => 'استخدم كلمة مرور مختلفة عن كلمة مرور الفتح، وإلا يمكن لأي شخص يفتح الملف رفع القيود.';

  @override
  String get redactTabAreas => 'نص / منطقة';

  @override
  String get redactTabFind => 'بحث';

  @override
  String get redactTabSanitize => 'تنظيف';

  @override
  String redactOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر محدد في هذه الصفحة',
      many: '$count عنصرًا محددًا في هذه الصفحة',
      few: '$count عناصر محددة في هذه الصفحة',
      two: 'عنصران محددان في هذه الصفحة',
      one: 'عنصر واحد محدد في هذه الصفحة',
      zero: 'لا شيء محدد في هذه الصفحة',
    );
    return '$_temp0';
  }

  @override
  String get redactWholePage => 'حجب الصفحة بالكامل';

  @override
  String get redactPiiTitle => 'اكتشاف البيانات الشخصية';

  @override
  String get redactPiiSub =>
      'يعثر على عناوين البريد الإلكتروني وأرقام البطاقات وأرقام IBAN وأرقام الضمان الاجتماعي الأمريكية وأرقام الهاتف حسب النمط، على هذا الجهاز. تحتاج الصفحات الممسوحة إلى التعرّف الضوئي أولًا.';

  @override
  String get redactPiiScan => 'فحص المستند';

  @override
  String get redactPiiNone => 'لم يتم العثور على بيانات شخصية في نص هذا المستند.';

  @override
  String redactPiiMark(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تحديد $count عنصر',
      many: 'تحديد $count عنصرًا',
      few: 'تحديد $count عناصر',
      two: 'تحديد عنصرين',
      one: 'تحديد عنصر واحد',
      zero: 'اختر ما تريد حجبه',
    );
    return '$_temp0';
  }

  @override
  String redactPiiMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $count منطقة. تحقّق منها في الصفحات قبل التطبيق.',
      many: 'تم تحديد $count منطقة. تحقّق منها في الصفحات قبل التطبيق.',
      few: 'تم تحديد $count مناطق. تحقّق منها في الصفحات قبل التطبيق.',
      two: 'تم تحديد منطقتين. تحقّق منهما في الصفحات قبل التطبيق.',
      one: 'تم تحديد منطقة واحدة. تحقّق منها في الصفحة قبل التطبيق.',
    );
    return '$_temp0';
  }

  @override
  String get redactPiiEmail => 'عناوين البريد الإلكتروني';

  @override
  String get redactPiiCard => 'أرقام البطاقات';

  @override
  String get redactPiiIban => 'أرقام IBAN';

  @override
  String get redactPiiSsn => 'أرقام الضمان الاجتماعي الأمريكية';

  @override
  String get redactPiiPhone => 'أرقام الهاتف';

  @override
  String get redactSanitizeSub => 'يتم دائمًا عند تطبيق الحجب:';

  @override
  String get redactSanitizeMeta => 'إزالة بيانات المستند الوصفية';

  @override
  String get redactSanitizeMetaSub => 'لا يُنسخ العنوان والمؤلف وتطبيق الإنشاء والتواريخ إلى الملف المحجوب.';

  @override
  String get redactSanitizeOutline => 'إزالة الإشارات المرجعية والمرفقات';

  @override
  String get redactSanitizeOutlineSub => 'لا يُنسخ الفهرس والإشارات المرجعية والملفات المضمّنة.';

  @override
  String get redactSanitizePages => 'إزالة المحتوى المخفي تحت العلامات';

  @override
  String get redactSanitizePagesSub => 'تُعاد بناء الصفحات المحددة كصور: يختفي نصها ومحتواها المتجهي وتعليقاتها وحقول نماذجها. تُنسخ الصفحات الأخرى دون تغيير.';

  @override
  String get redactSanitizeVerify => 'التحقق من النتيجة';

  @override
  String get redactSanitizeVerifySub => 'يُعاد فتح الملف الجديد وفحصه: لا تحتوي الصفحات المحجوبة على نص وتختفي الكلمات المبحوث عنها. لا يُحفظ شيء إذا فشل أي فحص.';

  @override
  String organizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تطبيق التغييرات والتصدير ($count صفحة)',
      many: 'تطبيق التغييرات والتصدير ($count صفحة)',
      few: 'تطبيق التغييرات والتصدير ($count صفحات)',
      two: 'تطبيق التغييرات والتصدير (صفحتان)',
      one: 'تطبيق التغييرات والتصدير (صفحة واحدة)',
    );
    return '$_temp0';
  }

  @override
  String get organizeAddFiles => 'إضافة ملفات / دمج';

  @override
  String get organizeInsertBlank => 'إدراج صفحة فارغة';

  @override
  String get organizeRotateAll => 'تدوير الكل';

  @override
  String organizeSelectedOf(int count, int total) {
    return '$count من $total محددة';
  }

  @override
  String get organizeBlankPage => 'صفحة فارغة';

  @override
  String get organizeExtractShort => 'استخراج';

  @override
  String get tocOutline => 'فهرس المستند';

  @override
  String get tocPageBookmarks => 'إشارات الصفحات';

  @override
  String get tocOpenPage => 'فتح هذه الصفحة';

  @override
  String get tocExpandAll => 'توسيع الكل';

  @override
  String get tocCollapseAll => 'طي الكل';

  @override
  String get tocNoMatch => 'لا يوجد إدخال يطابق بحثك.';

  @override
  String tocPageChip(int page) {
    return 'ص. $page';
  }

  @override
  String get tocBookmarkPage => 'وضع إشارة على هذه الصفحة في PDF NOVA';

  @override
  String get tocNoBookmarks => 'لا توجد إشارات صفحات بعد. أضف إشارات أثناء القراءة أو بالنجمة بجانب إدخال الفهرس. تبقى الإشارات في PDF NOVA، ويُحفظ الفهرس داخل ملف PDF.';

  @override
  String get tocAddToOutline => 'إضافة إلى الفهرس';

  @override
  String tocEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count إدخال', many: '$count إدخالًا', few: '$count إدخالات', two: 'إدخالان', one: 'إدخال واحد', zero: 'لا توجد إدخالات');
    return '$_temp0';
  }

  @override
  String get tocAddShort => 'إدخال';

  @override
  String get tocSearchHint => 'ابحث في العناوين أو الإشارات…';

  @override
  String get extractImagesEmbeddedTitle => 'صور مضمّنة، وليست صفحات كاملة';

  @override
  String get extractImagesWholePages => 'تحويل صفحات كاملة إلى صور بدلًا من ذلك';

  @override
  String get extractImagesZoom => 'تكبير';

  @override
  String extractImagesPage(int page) {
    return 'الصفحة $page';
  }

  @override
  String extractImagesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصدير $count صورة',
      many: 'تصدير $count صورة',
      few: 'تصدير $count صور',
      two: 'تصدير صورتين',
      one: 'تصدير صورة واحدة',
      zero: 'اختر صورًا للتصدير',
    );
    return '$_temp0';
  }

  @override
  String extractImagesSelected(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صورة محددة • $size',
      many: '$count صورة محددة • $size',
      few: '$count صور محددة • $size',
      two: 'صورتان محددتان • $size',
      one: 'صورة واحدة محددة • $size',
    );
    return '$_temp0';
  }

  @override
  String get extractImagesScanning => 'جارٍ البحث عن الصور…';

  @override
  String extractImagesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count صورة',
      many: 'تم العثور على $count صورة',
      few: 'تم العثور على $count صور',
      two: 'تم العثور على صورتين',
      one: 'تم العثور على صورة واحدة',
      zero: 'لا توجد صور',
    );
    return '$_temp0';
  }

  @override
  String get extractImagesNoneBody => 'تتكون صفحاته من نص ورسومات متجهية فقط. للحصول على صور للصفحات، حوّلها إلى JPG أو PNG.';

  @override
  String extractImagesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صورة', many: '$count صورة', few: '$count صور', two: 'صورتان', one: 'صورة واحدة');
    return '$_temp0';
  }

  @override
  String get extractImagesSettings => 'إعدادات التصدير';

  @override
  String get extractImagesFormat => 'الصيغة';

  @override
  String get extractImagesOriginal => 'الأصلية';

  @override
  String get extractImagesSkipSmall => 'تجاهل الصور الصغيرة جدًا';

  @override
  String get extractImagesSkipSmallSub => 'الفواصل والنقاط والأيقونات الأصغر من 100 بكسل';

  @override
  String extractImagesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count مخفية', many: '$count مخفية', few: '$count مخفية', two: 'اثنتان مخفيتان', one: 'واحدة مخفية');
    return '$_temp0';
  }

  @override
  String get designScope => 'التطبيق على';

  @override
  String get designSkipFirst => 'الكل ما عدا الغلاف';

  @override
  String get designFirstOnly => 'الصفحة الأولى فقط';

  @override
  String get designCustomRange => 'نطاق مخصص';

  @override
  String get designType => 'النوع';

  @override
  String get designTypeText => 'نص';

  @override
  String get designTypeLogo => 'شعار';

  @override
  String get designPickLogo => 'اختر صورة الشعار';

  @override
  String get designPickLogoSub => 'صورة PNG بخلفية شفافة تعطي أفضل نتيجة';

  @override
  String get designStampPresets => 'الأختام';

  @override
  String get designNewStamp => 'نص الختم الجديد';

  @override
  String get designLayout => 'التخطيط';

  @override
  String get designSingle => 'مفرد';

  @override
  String get designTiled => 'متكرر';

  @override
  String get designOrientation => 'الاتجاه';

  @override
  String get designDiagonal => 'قطري';

  @override
  String get designHorizontal => 'أفقي';

  @override
  String get designTilt => 'الميل';

  @override
  String get letterheadSource => 'ورق رسمي أو خلفية';

  @override
  String get letterheadPdfSub => 'الصفحة الأولى من ملف PDF، توضع خلف كل صفحة';

  @override
  String get letterheadImageSub => 'صورة (PNG أو JPEG) توضع خلف كل صفحة';

  @override
  String get compareActive => 'المقارنة الحالية';

  @override
  String get compareSwap => 'تبديل';

  @override
  String get compareExport => 'تصدير تقرير الفروق (PDF / ملخص)';

  @override
  String comparePageCounts(int a, int b) {
    return 'عدد الصفحات مختلف: $a مقابل $b';
  }

  @override
  String get compareListView => 'قائمة';

  @override
  String get comparePageMap => 'خريطة الصفحات';

  @override
  String get compareFilterAll => 'كل التغييرات';

  @override
  String get compareFilterAdded => 'الإضافات';

  @override
  String get compareFilterRemoved => 'الحذف';

  @override
  String get compareBoth => 'كلاهما';

  @override
  String get compareOnePdfOnly => 'في ملف واحد فقط';

  @override
  String get compareUnchanged => 'دون تغيير';

  @override
  String comparePagesAnalyzed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحليل $count صفحة',
      many: 'تم تحليل $count صفحة',
      few: 'تم تحليل $count صفحات',
      two: 'تم تحليل صفحتين',
      one: 'تم تحليل صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get compareScopeTitle => 'ما تتم مقارنته';

  @override
  String get compareScopeBody =>
      'نص كل صفحة كلمة بكلمة، والصفحات الموجودة في ملف واحد فقط، وأحجام الصفحات وخصائص المستند. مع «تجاهل المسافات والتنسيق» لا تُحتسب الكلمات المقسومة بين سطرين ولا علامات الاقتباس أو الشرطات الطباعية تغييرات. لا تُقارن الصور والألوان.';

  @override
  String get extractTabReceipts => 'الإيصالات والفواتير';

  @override
  String get extractTabTables => 'جداول البيانات';

  @override
  String get tablesEditCell => 'تعديل الخلية';

  @override
  String get tablesHintEdit => 'تُكتشف الجداول من محاذاة النص: تحقّق منها. انقر عنوان الجدول لتضمينه أو تخطيه، وانقر أي خلية لتصحيحها.';

  @override
  String get tablesAddRow => 'إضافة صف';

  @override
  String get tablesOutput => 'صيغة الإخراج';

  @override
  String get tablesCsv => 'قيم مفصولة بفواصل (.csv)';

  @override
  String get tablesCsvSub => 'ملف لكل جدول، يُفتح في أي مكان';

  @override
  String get tablesXlsx => 'Microsoft Excel (.xlsx)';

  @override
  String get tablesXlsxSub => 'مصنف واحد بورقة لكل جدول، وتُحفظ المبالغ كأرقام';

  @override
  String tablesExportXlsx(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصدير $count جدول إلى Excel',
      many: 'تصدير $count جدولًا إلى Excel',
      few: 'تصدير $count جداول إلى Excel',
      two: 'تصدير جدولين إلى Excel',
      one: 'تصدير جدول واحد إلى Excel',
      zero: 'اختر جداول للتصدير',
    );
    return '$_temp0';
  }

  @override
  String get receiptExportXlsx => 'تصدير إلى Excel ‏(.xlsx)';

  @override
  String get receiptExtracted => 'الحقول المستخرجة';

  @override
  String receiptFieldsFound(int count, int total) {
    return 'تم العثور على $count من $total حقول';
  }

  @override
  String get repairChecking => 'جارٍ الفحص…';

  @override
  String get repairUnreadable => 'غير قابل للقراءة';

  @override
  String get repairHealthy => 'لا يوجد تلف';

  @override
  String get repairIssues => 'تم العثور على مشكلات';

  @override
  String get repairDiagnostics => 'فحص البنية';

  @override
  String get repairDiagnosticsSub => 'ما يستطيع PDF NOVA قراءته في هذا الملف، مفحوص على هذا الجهاز';

  @override
  String get repairHeader => 'ترويسة PDF';

  @override
  String get repairEof => 'علامة نهاية الملف';

  @override
  String get repairEngine => 'يُفتح في محرك الإصلاح';

  @override
  String get repairStrict => 'المحلّل الصارم';

  @override
  String get repairMissing => 'مفقودة';

  @override
  String get repairFound => 'موجودة';

  @override
  String get repairFailed => 'فشل';

  @override
  String get repairOk => 'قابل للقراءة';

  @override
  String get repairCantTitle => 'لا يمكن إصلاح هذا الملف هنا';

  @override
  String get repairCantBody =>
      'لا يستطيع محرك PDF NOVA فتحه إطلاقًا، لذا لا يوجد ما يُعاد بناؤه. قد يكون الملف مقطوعًا أو ليس PDF أو تالفًا بدرجة تتجاوز الإصلاح على الجهاز. حاول الحصول على نسخة جديدة من مصدره.';

  @override
  String get repairHealthyTitle => 'يبدو ملف PDF هذا سليمًا';

  @override
  String get repairHealthyBody => 'لم يُعثر على تلف في البنية. إعادة بنائه مع ذلك تعيد كتابة بنيته، مما قد يساعد التطبيقات التي لا تزال ترفض فتحه.';

  @override
  String get repairMode => 'وضع إعادة البناء';

  @override
  String get repairRebuild => 'إعادة بناء البنية';

  @override
  String get repairRebuildSub => 'يعيد كتابة جدول المراجع وشجرة الصفحات في ملف جديد. يحتفظ بالنص والصور وجودة الرسومات المتجهية.';

  @override
  String get repairRaster => 'إعادة بناء الصفحات كصور';

  @override
  String get repairRasterSub => 'يعيد رسم كل صفحة لا تزال قابلة للعرض كصورة. للمحتوى الرسومي شديد التلف؛ لا يعود النص قابلًا للتحديد وتُتخطى الصفحات التي تفشل.';

  @override
  String get repairText => 'استرجاع النص فقط';

  @override
  String get repairTextSub => 'يسترجع النص المقروء في ملف PDF بسيط جديد. يضيع التخطيط والصور.';

  @override
  String get repairVerifying => 'جارٍ فحص الملف المُصلح…';

  @override
  String get repairLocal => 'يُصلح على هذا الجهاز ولا يُرفع الملف أبدًا. يبقى الأصل دون تغيير.';

  @override
  String get webAddress => 'عنوان الويب';

  @override
  String get webLayout => 'تخطيط الصفحة';

  @override
  String get webOrientation => 'الاتجاه';

  @override
  String get webPortrait => 'عمودي';

  @override
  String get webLandscape => 'أفقي';

  @override
  String get webMargins => 'الهوامش';

  @override
  String get webMarginsSub => 'نحو 1.3 سم حول الصفحة؛ أوقفها للطباعة حتى الحواف';

  @override
  String get webStampSource => 'إضافة عنوان المصدر والتاريخ';

  @override
  String get webStampSourceSub => 'سطر صغير أسفل كل صفحة';

  @override
  String get webPrivacyTitle => 'يُحمّلها هاتفك';

  @override
  String get webLimitsTitle => 'ما الذي يُلتقط';

  @override
  String get convertTabFromPdf => 'PDF إلى صيغ أخرى';

  @override
  String get convertTabToPdf => 'مستندات إلى PDF';

  @override
  String convertAccepted(String formats) {
    return 'الصيغ المقبولة: $formats';
  }

  @override
  String get convertOfficeFormats => 'صيغ Office';

  @override
  String get convertWord => 'Word (.docx)';

  @override
  String get convertWordSub => 'نص وتخطيط قابلان للتعديل في Word';

  @override
  String get convertExcel => 'Excel (.xlsx)';

  @override
  String get convertExcelSub => 'الجداول والنص كخلايا جدول بيانات';

  @override
  String get convertPowerPoint => 'PowerPoint (.pptx)';

  @override
  String get convertPowerPointSub => 'كل صفحة كشريحة';

  @override
  String get convertOtherTools => 'تحويلات أخرى';

  @override
  String get convertImages => 'صور (JPG / PNG)';

  @override
  String get convertImagesSub => 'كل صفحة كصورة';

  @override
  String get convertCsv => 'الجداول إلى CSV / Excel';

  @override
  String get convertCsvSub => 'الجداول المكتشفة، قابلة للتعديل قبل التصدير';

  @override
  String get convertPickFirst => 'اختر ملف PDF أولًا';

  @override
  String get readPlaying => 'قيد التشغيل';

  @override
  String get readPaused => 'متوقف مؤقتًا';

  @override
  String readMinutesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نحو $count دقيقة متبقية في هذه الصفحة',
      many: 'نحو $count دقيقة متبقية في هذه الصفحة',
      few: 'نحو $count دقائق متبقية في هذه الصفحة',
      two: 'نحو دقيقتين متبقيتين في هذه الصفحة',
      one: 'نحو دقيقة متبقية في هذه الصفحة',
      zero: 'أقل من دقيقة متبقية في هذه الصفحة',
    );
    return '$_temp0';
  }

  @override
  String readSleepAt(String time) {
    return 'يتوقف عند $time';
  }

  @override
  String get readTapHint => 'انقر جملة في الصفحة للقراءة منها';

  @override
  String get readVoice => 'الصوت';

  @override
  String get readNoVoices => 'لم يُعثر على أصوات لهذه اللغة. ثبّت صوتًا من إعدادات Android ← تحويل النص إلى كلام.';

  @override
  String get readVoiceSpeed => 'الصوت والسرعة';

  @override
  String get readPitch => 'طبقة الصوت';

  @override
  String get readVoiceDefault => 'الصوت الافتراضي';

  @override
  String get readSleepOff => 'بدون مؤقت نوم';

  @override
  String readSleepMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String get formsTabFill => 'التعبئة والإكمال';

  @override
  String get formsTabBuild => 'منشئ النماذج';

  @override
  String formsCompleted(int done, int total) {
    return 'تم إكمال $done من $total حقول';
  }

  @override
  String get formsJumpEmpty => 'الحقل الفارغ التالي';

  @override
  String get formsSignTitle => 'توقيع هذا المستند';

  @override
  String get formsSignSub => 'تُوقَّع حقول التوقيع في أداة توقيع PDF (توقيع مرسوم أو مكتوب أو صورة)';

  @override
  String get formFieldDropdown => 'قائمة منسدلة';

  @override
  String get formDropdownOptions => 'خيارات القائمة';

  @override
  String get formDropdownOptionsHint => 'نعم، لا، ربما';

  @override
  String get formRename => 'إعادة التسمية';

  @override
  String get studyReading => 'جارٍ القراءة…';

  @override
  String get studyTextReady => 'النص جاهز';

  @override
  String get studyHowMany => 'العدد';

  @override
  String get studyShuffle => 'خلط';

  @override
  String get studyExportAnki => 'مجموعة Anki (CSV)';

  @override
  String get studyExportPdf => 'تصدير PDF';

  @override
  String studyCardsRated(int done, int total) {
    return 'تم تقييم $done من $total بطاقات';
  }

  @override
  String studyMastery(int percent) {
    return 'الإتقان $percent%';
  }

  @override
  String get studyHard => 'صعبة';

  @override
  String get studyGood => 'جيدة';

  @override
  String get studyMastered => 'متقنة';

  @override
  String get translateSingle => 'مستند واحد';

  @override
  String get translateAcross => 'عدة مستندات';

  @override
  String get translateWhat => 'ما الذي يُترجم';

  @override
  String get translateFromAuto => 'المصدر: يُكتشف تلقائيًا';

  @override
  String get translateOnly => 'الترجمة';

  @override
  String get translateSideBySide => 'جنبًا إلى جنب';

  @override
  String get translateOriginal => 'الأصل';

  @override
  String get translateSaveBilingual => 'حفظ PDF ثنائي اللغة';

  @override
  String get translateLayoutNote => 'تحتوي ملفات PDF المحفوظة على النص فقط، ولا يُحتفظ بالتخطيط الأصلي.';

  @override
  String get findWholeWord => 'مطابقة الكلمة كاملة';

  @override
  String get replaceCaseAsTyped => 'كما كُتب';

  @override
  String get replaceCaseMatch => 'الإبقاء على حالة الأحرف';

  @override
  String get replaceCaseUpper => 'أحرف كبيرة';

  @override
  String get replaceCaseTitle => 'أول حرف كبير';

  @override
  String get findOptions => 'معايير البحث';

  @override
  String get findPagePreview => 'معاينة الصفحة';

  @override
  String get findPrev => 'النتيجة السابقة';

  @override
  String get findNext => 'النتيجة التالية';

  @override
  String findMatchOf(int n, int total) {
    return 'النتيجة $n من $total';
  }

  @override
  String get findShowOriginal => 'الأصل مع التمييز';

  @override
  String get findShowReplaced => 'معاينة الاستبدال';

  @override
  String get replaceScope => 'نطاق الاستبدال';

  @override
  String get replaceScopeAll => 'استبدال كل النتائج';

  @override
  String get replaceScopeCurrent => 'استبدال النتيجة الحالية فقط';

  @override
  String get replaceScopePages => 'الصفحات المحددة فقط';

  @override
  String get replaceScopePagesSub => 'نطاق مخصص، مثل 1-5، 12';

  @override
  String get findByPage => 'التكرارات حسب الصفحة';

  @override
  String findPageMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count نتيجة', many: '$count نتيجة', few: '$count نتائج', two: 'نتيجتان', one: 'نتيجة واحدة');
    return '$_temp0';
  }

  @override
  String replaceConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استبدال $count تكرار؟',
      many: 'استبدال $count تكرارًا؟',
      few: 'استبدال $count تكرارات؟',
      two: 'استبدال تكرارين؟',
      one: 'استبدال تكرار واحد؟',
    );
    return '$_temp0';
  }

  @override
  String replaceConfirmBody(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'في $pages صفحة من نسخة جديدة. يبقى الأصل دون تغيير.',
      many: 'في $pages صفحة من نسخة جديدة. يبقى الأصل دون تغيير.',
      few: 'في $pages صفحات من نسخة جديدة. يبقى الأصل دون تغيير.',
      two: 'في صفحتين من نسخة جديدة. يبقى الأصل دون تغيير.',
      one: 'في صفحة واحدة من نسخة جديدة. يبقى الأصل دون تغيير.',
    );
    return '$_temp0';
  }

  @override
  String get replaceConfirmAction => 'استبدال';

  @override
  String replaceActionAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استبدال الكل ($count تكرار)',
      many: 'استبدال الكل ($count تكرارًا)',
      few: 'استبدال الكل ($count تكرارات)',
      two: 'استبدال الكل (تكراران)',
      one: 'استبدال تكرار واحد',
      zero: 'لا شيء للاستبدال',
    );
    return '$_temp0';
  }

  @override
  String get replaceActionCurrent => 'استبدال هذه النتيجة';

  @override
  String replaceActionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استبدال $count تكرار',
      many: 'استبدال $count تكرارًا',
      few: 'استبدال $count تكرارات',
      two: 'استبدال تكرارين',
      one: 'استبدال تكرار واحد',
      zero: 'لا نتائج في هذه الصفحات',
    );
    return '$_temp0';
  }

  @override
  String get insertNew => 'جديد';

  @override
  String insertResult(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُدرجت $count صفحة • $total صفحة إجمالًا',
      many: 'أُدرجت $count صفحة • $total صفحة إجمالًا',
      few: 'أُدرجت $count صفحات • $total صفحة إجمالًا',
      two: 'أُدرجت صفحتان • $total صفحة إجمالًا',
      one: 'أُدرجت صفحة واحدة • $total صفحة إجمالًا',
    );
    return '$_temp0';
  }

  @override
  String get insertResultScan => 'تُدرج الصفحات التي تمسحها هنا.';

  @override
  String insertActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إدراج $count صفحة',
      many: 'إدراج $count صفحة',
      few: 'إدراج $count صفحات',
      two: 'إدراج صفحتين',
      one: 'إدراج صفحة واحدة',
      zero: 'إدراج صفحات',
    );
    return '$_temp0';
  }

  @override
  String get insertImages => 'صور';

  @override
  String get insertChooseImages => 'اختيار صور';

  @override
  String insertImagesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم اختيار $count صورة',
      many: 'تم اختيار $count صورة',
      few: 'تم اختيار $count صور',
      two: 'تم اختيار صورتين',
      one: 'تم اختيار صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get insertImagesSub => 'تصبح كل صورة صفحة A4 (JPG وPNG وWEBP؛ تُعرض الشفافية على خلفية بيضاء).';

  @override
  String get insertPlain => 'فارغة';

  @override
  String get insertLined => 'مسطّرة';

  @override
  String get insertGrid => 'مربعات';

  @override
  String get insertBefore => 'قبل الصفحة…';

  @override
  String get insertAfter => 'بعد الصفحة…';

  @override
  String get insertAtEnd => 'في النهاية';

  @override
  String get insertOrder => 'الترتيب الناتج';

  @override
  String blankFoundShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة فارغة محتملة',
      many: '$count صفحة فارغة محتملة',
      few: '$count صفحات فارغة محتملة',
      two: 'صفحتان فارغتان محتملتان',
      one: 'صفحة فارغة محتملة',
      zero: 'لا توجد صفحات فارغة',
    );
    return '$_temp0';
  }

  @override
  String get blankMarkedRemove => 'حذف';

  @override
  String get blankKeep => 'إبقاء';

  @override
  String blankInk(String percent) {
    return 'الحبر $percent%';
  }

  @override
  String get blankSensitivity => 'حساسية الاكتشاف';

  @override
  String get blankStrict => 'صارمة';

  @override
  String get blankStrictSub => 'الصفحات التي لا تحتوي أي حبر أو نص فقط.';

  @override
  String get blankSmart => 'ذكية';

  @override
  String get blankSmartSub => 'تتجاهل غبار الماسح وثقوب الدبابيس والظلال الخفيفة من الوجه الخلفي.';

  @override
  String get blankAggressive => 'مشددة';

  @override
  String get blankAggressiveSub => 'تحدد أيضًا الصفحات التي تحتوي فقط على ترويسة أو سطر تذييل أو رقم صفحة.';

  @override
  String get blankCandidates => 'الصفحات المكتشفة';

  @override
  String get blankKeepAll => 'إبقاء الكل';

  @override
  String get blankRemoveAll => 'حذف الكل';

  @override
  String get blankReviewHint => 'لا يُحذف شيء قبل التطبيق. انقر صفحة لإبقائها أو حذفها.';

  @override
  String get blankImpact => 'النتيجة';

  @override
  String blankImpactBody(int removed, int total, int left) {
    return 'حُذفت $removed من $total صفحة • تبقى $left صفحة';
  }

  @override
  String get blankSaveRemoved => 'حفظ الصفحات المحذوفة أيضًا';

  @override
  String get blankSaveRemovedSub => 'في ملف PDF منفصل للأرشيف.';

  @override
  String get recolorPreview => 'معاينة';

  @override
  String get recolorCompare => 'المقارنة مع الأصل';

  @override
  String get recolorMode => 'وضع التحويل';

  @override
  String get recolorGraySub => 'تدرجات رمادية ناعمة للصور والرسوم البيانية والرسوم التوضيحية.';

  @override
  String get recolorBwSub => 'حبر أسود واضح على ورق أبيض. تكيفي، فيبقى النص الباهت والتوقيعات.';

  @override
  String get recolorAuto => 'مستند تلقائي';

  @override
  String get recolorAutoSub => 'يبيّض الورق ويغمّق الحبر مع الإبقاء على درجات الرمادي. الأفضل للمسوحات وصور الصفحات.';

  @override
  String get recolorFineTune => 'ضبط دقيق';

  @override
  String get recolorReset => 'إعادة الضبط';

  @override
  String get recolorContrast => 'التباين';

  @override
  String get recolorBrightness => 'السطوع';

  @override
  String get recolorThreshold => 'عتبة الأبيض والأسود';

  @override
  String get recolorLighter => 'أفتح';

  @override
  String get recolorDarker => 'أغمق (يبقي العلامات الباهتة)';

  @override
  String get recolorBalanced => 'متوازن';

  @override
  String get recolorNoteTitle => 'قابل للبحث وجاهز للطباعة';

  @override
  String get resizeOriginal => 'الحجم الأصلي';

  @override
  String get resizeFrom => 'من';

  @override
  String get resizeTo => 'إلى';

  @override
  String get resizeCustom => 'مخصص';

  @override
  String get resizeWidth => 'العرض';

  @override
  String get resizeHeight => 'الارتفاع';

  @override
  String get resizeCustomRange => 'بين 20 و2000 مم';

  @override
  String get resizeAsPage => 'مثل كل صفحة';

  @override
  String get resizeScaling => 'تحجيم المحتوى';

  @override
  String get resizeFit => 'ملاءمة';

  @override
  String get resizeFitSub => 'يحافظ على النسب؛ هوامش بيضاء تملأ الباقي.';

  @override
  String get resizeFill => 'تمديد للملء';

  @override
  String get resizeFillSub => 'يملأ الورقة من حافة لأخرى؛ قد يبدو المحتوى ممدودًا.';

  @override
  String get resizeCenter => 'الإبقاء على 100% والتوسيط';

  @override
  String get resizeCenterSub => 'بدون تحجيم: تُضاف مساحة أو تُقص الحواف.';

  @override
  String get splitMethod => 'طريقة التقسيم';

  @override
  String get splitBookmarks => 'عند إشارات الفصول';

  @override
  String get splitNoChapters => 'لا توجد فصول للتقسيم عندها';

  @override
  String get splitNoChaptersBody => 'يحتوي ملف PDF هذا على أقل من إشارتين مرجعيتين من المستوى الأول. أضفها من جدول المحتويات، أو قسّم حسب نطاقات الصفحات.';

  @override
  String get splitNamePrefix => 'اسم الملفات الناتجة';

  @override
  String get splitPageMap => 'خريطة الصفحات';

  @override
  String splitPartShort(int n) {
    return 'الجزء $n';
  }

  @override
  String cropApplyN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قص $count صفحة',
      many: 'قص $count صفحة',
      few: 'قص $count صفحات',
      two: 'قص صفحتين',
      one: 'قص صفحة واحدة',
      zero: 'اختر الصفحات للقص',
    );
    return '$_temp0';
  }

  @override
  String cropConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'قص $count صفحة؟', many: 'قص $count صفحة؟', few: 'قص $count صفحات؟', two: 'قص صفحتين؟', one: 'قص صفحة واحدة؟');
    return '$_temp0';
  }

  @override
  String get cropNoContent => 'لم يُعثر على محتوى في هذه الصفحة.';

  @override
  String get cropAspect => 'النسبة';

  @override
  String get cropFreeform => 'حر';

  @override
  String get cropSquare => 'مربع 1:1';

  @override
  String get cropSnap => 'ملاءمة المحتوى';

  @override
  String get cropMargins => 'الهوامش';

  @override
  String get cropLinked => 'مرتبطة';

  @override
  String get cropUnlinked => 'لكل جانب';

  @override
  String get cropTop => 'أعلى';

  @override
  String get cropBottom => 'أسفل';

  @override
  String get cropLeft => 'يسار';

  @override
  String get cropRight => 'يمين';

  @override
  String get cropScope => 'التطبيق على';

  @override
  String get cropOdd => 'الصفحات الفردية';

  @override
  String get cropEven => 'الصفحات الزوجية';

  @override
  String metaExifCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لا تزال $count صورة تحتوي على بيانات EXIF',
      many: 'لا تزال $count صورة تحتوي على بيانات EXIF',
      few: 'لا تزال $count صور تحتوي على بيانات EXIF',
      two: 'لا تزال صورتان تحتويان على بيانات EXIF',
      one: 'لا تزال صورة واحدة تحتوي على بيانات EXIF',
      zero: 'لا تحتوي أي صورة على بيانات EXIF',
    );
    return '$_temp0';
  }

  @override
  String metaActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إزالة $count عنصر',
      many: 'إزالة $count عنصرًا',
      few: 'إزالة $count عناصر',
      two: 'إزالة عنصرين',
      one: 'إزالة عنصر واحد',
      zero: 'لم يُحدد شيء',
    );
    return '$_temp0';
  }

  @override
  String metaFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُثر على $count عنصر',
      many: 'عُثر على $count عنصرًا',
      few: 'عُثر على $count عناصر',
      two: 'عُثر على عنصرين',
      one: 'عُثر على عنصر واحد',
      zero: 'لم يُعثر على شيء',
    );
    return '$_temp0';
  }

  @override
  String get metaPresets => 'إعدادات جاهزة';

  @override
  String get metaPresetAll => 'إزالة كل شيء';

  @override
  String get metaPresetKeepTitle => 'الإبقاء على العنوان والمؤلف';

  @override
  String get metaCreatedNote => 'لا يمكن حذف تاريخ إنشاء ملف PDF؛ عند تحديده يُعاد ضبطه إلى 1 يناير 1970.';

  @override
  String get metaExif => 'بيانات EXIF للصور';

  @override
  String get metaExifNone => 'لا تحتوي أي صورة مضمّنة على بيانات EXIF.';

  @override
  String metaExifStrip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إزالة EXIF من $count صورة',
      many: 'إزالة EXIF من $count صورة',
      few: 'إزالة EXIF من $count صور',
      two: 'إزالة EXIF من صورتين',
      one: 'إزالة EXIF من صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get metaExifStripSub => 'طراز الكاميرا وموقع GPS ووقت الالتقاط. تُضمَّن الصور من جديد بدونها؛ قد يكبر حجم الملف.';

  @override
  String get metaVerifyTitle => 'يُفحص بعد التنظيف';

  @override
  String editPageItems(int count) {
    return 'في هذه الصفحة ($count)';
  }

  @override
  String get editPageItemsNone => 'لم تُضف أي عناصر إلى هذه الصفحة بعد.';

  @override
  String get editPageItemsTip => 'عناصر هذه الصفحة';

  @override
  String get annFlattenOnSave => 'تسطيح التعليقات عند الحفظ';

  @override
  String get annFlattenOnSaveSub => 'تُدمج في الصفحة: لا يمكن تعديلها أو إزالتها بعد ذلك.';

  @override
  String get editUseRedact => 'استخدام الحجب';

  @override
  String get editCoverColor => 'لون الغطاء';

  @override
  String get editSwapImage => 'استبدال الصورة';

  @override
  String get editImageAspectHint => 'مقابض الزوايا تحافظ على النسب.';

  @override
  String get coverWhite => 'أبيض';

  @override
  String get coverPaper => 'لون الورق';

  @override
  String get coverGray => 'رمادي فاتح';

  @override
  String get coverBlack => 'أسود';

  @override
  String get linkCantOpen => 'لا يمكن فتح هذا الرابط على هذا الهاتف.';

  @override
  String linkPageLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رابط في هذه الصفحة',
      many: '$count رابطًا في هذه الصفحة',
      few: '$count روابط في هذه الصفحة',
      two: 'رابطان في هذه الصفحة',
      one: 'رابط واحد في هذه الصفحة',
      zero: 'لا روابط في هذه الصفحة',
    );
    return '$_temp0';
  }

  @override
  String get linkVisibleFrame => 'إطار ظاهر';

  @override
  String get linkNew => 'جديد';

  @override
  String get linkEdited => 'معدّل';

  @override
  String get linkExisting => 'موجود في ملف PDF';

  @override
  String get linkTest => 'تجربة الرابط';

  @override
  String get duplexOrderTitle => 'كيف قلبت رزمة الأوراق؟';

  @override
  String get duplexOrderBody => 'تُوضع الوجوه الخلفية بعد وجوهها الأمامية تلقائيًا. اختر طريقة قلب الرزمة لتقع على الأوراق الصحيحة.';

  @override
  String get duplexSameOrder => 'الترتيب نفسه';

  @override
  String get duplexSameOrderSub => 'قُلبت كصفحة كتاب: الورقة 1 في الأعلى، والخلفيات تأتي 2، 4، 6…';

  @override
  String get duplexReverseOrder => 'ترتيب معكوس';

  @override
  String get duplexReverseOrderSub => 'قُلبت من الطرف إلى الطرف: الورقة الأخيرة في الأعلى، والخلفيات تأتي …6، 4، 2.';

  @override
  String get duplexReviewHint => 'الوجوه الأمامية والخلفية متداخلة. هل الصفحات بترتيب خاطئ؟';

  @override
  String get duplexFixOrder => 'عكس الخلفيات';

  @override
  String get duplexFixed => 'أُعيد ترتيب الوجوه الخلفية بالعكس.';

  @override
  String get scanSpeedCareful => 'متأنٍّ';

  @override
  String get scanSpeedBalanced => 'متوازن';

  @override
  String get scanSpeedFast => 'سريع';

  @override
  String get scanIdCard => 'بطاقة هوية • وجهان';

  @override
  String get scanIdPassport => 'صفحة جواز السفر';

  @override
  String get aiSearchAll => 'البحث في كل ملفات PDF';

  @override
  String get aiSearchAllHint => 'كلمة أو عبارة';

  @override
  String get aiSearchAllAction => 'بحث';

  @override
  String get aiCompareDocs => 'مقارنة المستندات';

  @override
  String get aiConflicts => 'إيجاد التناقضات';

  @override
  String get aiCommonPoints => 'النقاط المشتركة';

  @override
  String get aiPromptCompare => 'قارن هذه المستندات: اذكر أهم أوجه التشابه والاختلاف بينها، مع ذكر المستند والصفحة لكل نقطة.';

  @override
  String get aiPromptConflicts => 'أين تتعارض هذه المستندات أو تختلف؟ قارن الالتزامات وحدود المسؤولية والمبالغ والتواريخ والمواعيد، واذكر أي مستند يقول ماذا.';

  @override
  String get aiPromptCommon => 'ما القواسم المشتركة بين هذه المستندات؟ اذكر النقاط المشتركة مع مراجع المستند والصفحة.';

  @override
  String get aiCorpusTitle => 'مستندات هذه المحادثة';

  @override
  String aiCorpusMeta(int docs, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      docs,
      locale: localeName,
      other: '$docs ملف PDF • $pages صفحة',
      many: '$docs ملف PDF • $pages صفحة',
      few: '$docs ملفات PDF • $pages صفحة',
      two: 'ملفا PDF • $pages صفحة',
      one: 'ملف PDF واحد • $pages صفحة',
    );
    return '$_temp0';
  }

  @override
  String get aiAddPdf => 'إضافة ملف PDF';

  @override
  String get hfMarginTight => 'ضيّق';

  @override
  String get hfMarginStandard => 'قياسي';

  @override
  String get hfMarginSpacious => 'واسع';

  @override
  String get hfDividerHeader => 'خط أسفل الرأس';

  @override
  String get hfDividerFooter => 'خط أعلى التذييل';

  @override
  String get hfDividerSub => 'خط رفيع بلون النص في كل صفحة تحمل رأسًا أو تذييلًا';

  @override
  String get hfDateFormat => 'تنسيق التاريخ';

  @override
  String get pnTypeface => 'نوع الخط';

  @override
  String get pnMargin => 'المسافة من الحافة';

  @override
  String get p2iJpgSub => 'ملفات أصغر، الأفضل للصور والمشاركة';

  @override
  String get p2iPngSub => 'بدون فقدان، نص وخطوط حادة';

  @override
  String get p2iScreenSub => 'للهواتف والشاشات، أصغر الملفات';

  @override
  String get p2iStandardSub => 'واضح على أي شاشة، حجم متوازن';

  @override
  String get p2iPrintSub => 'جودة الطباعة، ملفات كبيرة';

  @override
  String get p2iGray => 'تدرّج رمادي';

  @override
  String get p2iGraySub => 'صور بالأبيض والأسود، ملفات أصغر';

  @override
  String get p2iTapHint => 'أو المس الصفحات أدناه';

  @override
  String get p2iDestination => 'الوجهة';

  @override
  String get p2iDestinationSub => 'وأيضًا في مكتبة PDF NOVA. المس لتغيير المجلد';

  @override
  String get convertPageScope => 'الصفحات المراد تحويلها';

  @override
  String get convertEngine => 'محرك التحويل';

  @override
  String get convertEngineLocalSub => 'على هذا الهاتف دون رفع أي شيء. تمر الصفحات الممسوحة عبر التعرف الضوئي على الجهاز';

  @override
  String get convertEngineLocalNone => 'غير متاح على هذا الجهاز لهذا التنسيق';

  @override
  String get convertEngineCloudSub => 'دقة تخطيط أفضل. يُرفع الملف بعد موافقتك';

  @override
  String get convertEngineCloudNone => 'PDF NOVA Cloud غير مُعدّ في هذا الإصدار';

  @override
  String get ocrSource => 'المصدر';

  @override
  String get ocrPhotos => 'صور';

  @override
  String get ocrPhotosSub => 'اختر صور JPG أو PNG لقراءتها بدلًا من ذلك';

  @override
  String ocrPhotosPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تم اختيار $count صور. المس للتغيير', one: 'تم اختيار صورة واحدة. المس للتغيير');
    return '$_temp0';
  }

  @override
  String ocrPhotoN(int n) {
    return 'الصورة $n';
  }

  @override
  String ocrTextStats(int words, int parts) {
    String _temp0 = intl.Intl.pluralLogic(parts, locale: localeName, other: '$parts صفحات', one: 'صفحة واحدة');
    return '$words كلمة من $_temp0';
  }

  @override
  String get ocrSearchHint => 'ابحث في النص المتعرَّف عليه';

  @override
  String ocrMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count نتائج', one: 'نتيجة واحدة', zero: 'لا نتائج');
    return '$_temp0';
  }

  @override
  String get aiTasksWithDeadline => 'بموعد نهائي';

  @override
  String get aiTasksWithAmount => 'بمبلغ';

  @override
  String get aiTasksUnassigned => 'بلا مسؤول';

  @override
  String get aiTasksExportCsv => 'تصدير CSV';

  @override
  String aiTasksExportCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'إضافة $count تواريخ إلى التقويم (.ics)', one: 'إضافة تاريخ واحد إلى التقويم (.ics)', zero: 'التقويم (.ics): لا تواريخ');
    return '$_temp0';
  }

  @override
  String get aiTasksFileName => 'المهام';

  @override
  String get aiTaskTask => 'المهمة';

  @override
  String get aiSourcePages => 'صفحات المصدر';

  @override
  String get aiSaveAsPdf => 'حفظ كملف PDF';

  @override
  String get aiSummaryFileName => 'ملخص';

  @override
  String studyAllDocs(int count) {
    return '$count مستندات';
  }

  @override
  String get studyAddPdf => 'إضافة PDF';

  @override
  String get studyAskAcross => 'اسأل عبر هذه المستندات';

  @override
  String get studyAskDoc => 'اسأل هذا الملف';

  @override
  String get aiStudyThese => 'مراجعة واختبار';

  @override
  String get readingPrefs => 'تفضيلات القراءة';

  @override
  String get readingPaper => 'لوحة الورق';

  @override
  String get readingDay => 'نهاري';

  @override
  String get readingSepia => 'بني داكن';

  @override
  String get readingDusk => 'غسق';

  @override
  String get readingOled => 'OLED';

  @override
  String get readingReflow => 'نص معاد التدفق';

  @override
  String get readingReflowSub => 'يعرض نص الصفحة بحجم يناسب شاشتك. لا يتغير ملف PDF نفسه';

  @override
  String get readingTextSize => 'حجم النص';

  @override
  String get readingLineSpacing => 'تباعد الأسطر';

  @override
  String get readingNoText => 'لا يوجد نص في هذه الصفحة (قد تكون ممسوحة ضوئيًا). أوقف إعادة التدفق لرؤية الصفحة الأصلية.';

  @override
  String get translateScopePages => 'صفحات';

  @override
  String get translateOutputText => 'هذا نص مترجم، وليس نسخة مترجمة من ملف PDF.';

  @override
  String get editFont => 'الخط';

  @override
  String get editStyle => 'النمط';

  @override
  String get editChangeText => 'تعديل النص';

  @override
  String get toolCreatePdf => 'إنشاء PDF';

  @override
  String get toolCreatePdfSub => 'ملفات PDF احترافية من قوالب جاهزة';

  @override
  String get settingsBackground => 'الخلفية';

  @override
  String get settingsBackgroundSub => 'لشاشات التطبيق فقط، لا المستندات';

  @override
  String get bgStandard => 'الافتراضي';

  @override
  String get bgLavender => 'خزامى';

  @override
  String get bgMist => 'أزرق ضبابي';

  @override
  String get bgPearl => 'لؤلؤي';

  @override
  String get bgLinen => 'كتّاني';

  @override
  String get bgBlush => 'وردي هادئ';

  @override
  String get bgGradient => 'شفق';

  @override
  String get tplTitle => 'قوالب المستندات';

  @override
  String get tplAllTemplates => 'كل القوالب';

  @override
  String get tplSubtitle => 'تصاميم جاهزة للطباعة تملؤها ثم تصدّرها بصيغة PDF.';

  @override
  String get tplSearchHint => 'ابحث عن سيرة ذاتية، فواتير، رسائل…';

  @override
  String get tplFreeFilter => 'مجانية';

  @override
  String get tplFree => 'مجاني';

  @override
  String get tplNoResults => 'لم يُعثر على قوالب';

  @override
  String get tplNoResultsBody => 'جرّب كلمة أخرى أو تصفّح كل الفئات.';

  @override
  String get tplResetFilters => 'إعادة ضبط الفلاتر';

  @override
  String get tplBlank => 'مستند فارغ';

  @override
  String get tplBlankSub => 'ابدأ بنص فارغ بدل القالب';

  @override
  String get tplProTitle => 'قالب Pro';

  @override
  String get tplProBody => 'هذا التصميم جزء من PDF NOVA Pro. تبقى قوالب مجانية متاحة في كل فئة.';

  @override
  String get tplUpgrade => 'الترقية إلى Pro';

  @override
  String get tplFormatA4 => 'A4 · PDF متجهي';

  @override
  String tplEditableFields(int count) {
    return '$count حقول قابلة للتعديل';
  }

  @override
  String get tplSampleNote => 'تعرض المعاينة محتوى نموذجيًا. ستستبدله حقلًا بحقل في الخطوة التالية.';

  @override
  String get tplUse => 'استخدام القالب';

  @override
  String get tplProIncluded => 'مضمَّن في PDF NOVA Pro';

  @override
  String get tplExport => 'تصدير PDF';

  @override
  String get tplHidePreview => 'إخفاء المعاينة';

  @override
  String get tplShowPreview => 'إظهار المعاينة';

  @override
  String get tplHintList => 'عنصر في كل سطر';

  @override
  String get tplHintRows => 'سطر لكل بند: الوصف | الكمية | السعر';

  @override
  String get tplHintFigures => 'سطر لكل رقم: التسمية | القيمة';

  @override
  String get tplHintEntries => 'سطر فارغ بين العناصر؛ السطر الأول من كل عنصر هو عنوانه';

  @override
  String get tplCatCv => 'السيرة الذاتية';

  @override
  String get tplCatBusiness => 'أعمال';

  @override
  String get tplCatInvoice => 'فاتورة';

  @override
  String get tplCatLetter => 'رسالة';

  @override
  String get tplCatPlanner => 'مخطط';

  @override
  String get tplCatReport => 'تقرير';

  @override
  String get tplCatForms => 'نماذج';

  @override
  String get tplCatEducation => 'تعليم';

  @override
  String get tplCatPersonal => 'شخصي';

  @override
  String get tplCatChecklist => 'قائمة تحقق';

  @override
  String get tplInvoiceWord => 'فاتورة';

  @override
  String get tplDescription => 'الوصف';

  @override
  String get tplQty => 'الكمية';

  @override
  String get tplPrice => 'السعر';

  @override
  String get tplAmount => 'المبلغ';

  @override
  String get tplSubtotal => 'المجموع الفرعي';

  @override
  String get tplTax => 'الضريبة';

  @override
  String get tplTotal => 'الإجمالي المستحق';

  @override
  String get tplPreparedFor => 'مُعدّ لـ';

  @override
  String get filesCloudDrives => 'التخزين السحابي';

  @override
  String get cloudManage => 'إدارة';

  @override
  String get cloudTitle => 'التخزين السحابي';

  @override
  String get cloudSubGoogle => 'ملفات شخصية وWorkspace';

  @override
  String get cloudSubDropbox => 'مجلدات وروابط مشتركة';

  @override
  String get cloudSubOneDrive => 'شخصي وMicrosoft 365';

  @override
  String get cloudSubSharePoint => 'مكتبات الفرق';

  @override
  String get cloudProTitle => 'التخزين السحابي ميزة Pro';

  @override
  String get cloudProBody => 'افتح ملفات PDF واحفظها في Google Drive وDropbox وOneDrive وSharePoint مع PDF NOVA Pro. تبقى مكتبتك المحلية مجانية.';

  @override
  String get cloudNotConfigured => 'الإعداد مطلوب';

  @override
  String cloudNotConfiguredBody(String drive) {
    return 'لا يتضمن هذا الإصدار من PDF NOVA إعداد تسجيل الدخول إلى $drive، لذا لا يمكن الاتصال. لم يُرسَل أي شيء؛ تبقى ملفاتك على هذا الجهاز.';
  }

  @override
  String cloudConnected(String drive, String account) {
    return 'تم ربط $drive: $account';
  }

  @override
  String get cloudConnect => 'ربط';

  @override
  String get cloudHeroTitle => 'افتح واحفظ في أي مكان';

  @override
  String get cloudHeroBody => 'تصفّح حساباتك السحابية وافتح ملفات PDF واحفظ النتائج فيها دون تنزيل يدوي.';

  @override
  String get cloudProviders => 'مزودو التخزين';

  @override
  String get cloudLocalFirst => 'المحلي أولًا';

  @override
  String get cloudLocalFirstBody => 'تبقى مكتبتك على هذا الجهاز. لا يُستخدم التخزين السحابي إلا للملفات التي تختارها.';

  @override
  String get tplFieldName => 'الاسم الكامل';

  @override
  String get tplFieldJobTitle => 'المسمى الوظيفي';

  @override
  String get tplFieldEmail => 'البريد الإلكتروني';

  @override
  String get tplFieldPhone => 'الهاتف';

  @override
  String get tplFieldLocation => 'الموقع';

  @override
  String get tplFieldSummary => 'الملخص';

  @override
  String get tplFieldExperience => 'الخبرة';

  @override
  String get tplFieldEducation => 'التعليم';

  @override
  String get tplFieldSkills => 'المهارات';

  @override
  String get tplFieldLanguages => 'اللغات';

  @override
  String get tplFieldTitle => 'العنوان';

  @override
  String get tplFieldCompany => 'الشركة';

  @override
  String get tplFieldClient => 'العميل';

  @override
  String get tplFieldDate => 'التاريخ';

  @override
  String get tplFieldOverview => 'نظرة عامة';

  @override
  String get tplFieldScope => 'نطاق العمل';

  @override
  String get tplFieldPricing => 'الأسعار';

  @override
  String get tplFieldCurrency => 'رمز العملة';

  @override
  String get tplFieldTerms => 'الشروط';

  @override
  String get tplFieldContact => 'التواصل';

  @override
  String get tplFieldFrom => 'من';

  @override
  String get tplFieldBillTo => 'فاتورة إلى';

  @override
  String get tplFieldInvoiceNo => 'رقم الفاتورة';

  @override
  String get tplFieldDueDate => 'تاريخ الاستحقاق';

  @override
  String get tplFieldItems => 'البنود';

  @override
  String get tplFieldTaxRate => 'نسبة الضريبة (%)';

  @override
  String get tplFieldNotes => 'ملاحظات';

  @override
  String get tplFieldTo => 'إلى';

  @override
  String get tplFieldSubject => 'الموضوع';

  @override
  String get tplFieldBody => 'نص الرسالة';

  @override
  String get tplFieldClosing => 'الختام';

  @override
  String get tplFieldSignature => 'التوقيع';

  @override
  String get tplFieldPeriod => 'الفترة';

  @override
  String get tplFieldGoals => 'الأهداف';

  @override
  String get tplFieldTasks => 'المهام';

  @override
  String get tplFieldSubtitle => 'العنوان الفرعي';

  @override
  String get tplFieldAuthor => 'المؤلف';

  @override
  String get tplFieldFigures => 'أرقام رئيسية';

  @override
  String get tplFieldConclusion => 'الخلاصة';

  @override
  String get tplFieldOrganization => 'الجهة';

  @override
  String get tplFieldIntro => 'التعليمات';

  @override
  String get tplFieldFormFields => 'حقول النموذج';

  @override
  String get tplFieldConsent => 'الموافقة';

  @override
  String get tplFieldCourse => 'المادة';

  @override
  String get tplFieldGrade => 'الصف / المستوى';

  @override
  String get tplFieldTeacher => 'المعلم';

  @override
  String get tplFieldObjectives => 'الأهداف التعليمية';

  @override
  String get tplFieldQuestions => 'الأسئلة';

  @override
  String get tplFieldHighlights => 'أبرز اللحظات';

  @override
  String get tplFieldOwner => 'المسؤول';

  @override
  String get tplFieldChecklist => 'عناصر القائمة';

  @override
  String get tplFieldProfile => 'نبذة';

  @override
  String get settingsSecCloud => 'التخزين السحابي والمزامنة';

  @override
  String get settingsCloudDrives => 'التخزين السحابي المتصل';

  @override
  String settingsDrivesConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count متصلة', one: 'واحد متصل', zero: 'لا شيء متصل');
    return '$_temp0';
  }

  @override
  String settingsLibraryUsage(String size, String free) {
    return 'المكتبة $size · $free متاحة على هذا الجهاز';
  }

  @override
  String get settingsSecSecurity => 'الأمان والخصوصية';

  @override
  String get settingsLocalFirstBadge => 'محلي أولًا';

  @override
  String get settingsOnDeviceOcr => 'تعرف ضوئي على الجهاز';

  @override
  String get settingsPageFormat => 'حجم الصفحة الافتراضي';

  @override
  String get settingsPageFormatSub => 'حجم صفحات ملفات PDF التي تنشئها';

  @override
  String get settingsPageA4 => 'ISO A4 (210×297 مم)';

  @override
  String get settingsPageLetter => 'US Letter (8.5×11 بوصة)';

  @override
  String get settingsCompressionSub => 'المستوى الافتراضي لأداة الضغط';

  @override
  String get settingsSecSupport => 'الدعم';

  @override
  String get settingsHelpSub => 'أدلة وأسئلة شائعة';

  @override
  String get settingsQaBuild => 'نسخة اختبار · Pro مفعّل';

  @override
  String get settingsStatLocal => 'محلي';

  @override
  String get settingsStatCloudMode => 'سحابي';

  @override
  String get settingsStatProcessing => 'المعالجة';

  @override
  String get toolsAllTools => 'كل الأدوات';

  @override
  String get toolsNoResultsBody => 'لا توجد أداة مطابقة. جرّب «ضغط» أو «دمج» أو «مسح».';

  @override
  String get toolsViewAll => 'عرض كل الأدوات';

  @override
  String get toolsSuggestTitle => 'لم تجد أداة؟';

  @override
  String get toolsSuggestBody => 'أخبرنا بالأداة أو سير العمل الذي تحتاجه.';

  @override
  String get toolsSuggest => 'اقتراح';

  @override
  String get findRegexInvalid => 'تعبير نمطي غير صالح';

  @override
  String get findSearchParams => 'معايير البحث';

  @override
  String get findRegex => 'تعبير نمطي';

  @override
  String get findIncludeComments => 'تضمين التعليقات';

  @override
  String get findCurrentOriginal => 'الحالي: الأصلي';

  @override
  String get findCurrentReplaced => 'الحالي: بعد الاستبدال';

  @override
  String get replaceBatch => 'معالجة دفعية';

  @override
  String get replaceRecommended => 'موصى به';

  @override
  String get findBackupTitle => 'الحفظ كنسخة جديدة';

  @override
  String findCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count تطابقات في التعليقات', one: 'تطابق واحد في التعليقات');
    return '$_temp0';
  }

  @override
  String get findReviewEach => 'مراجعة كل تطابق';

  @override
  String get findIndexed => 'مفهرس';

  @override
  String get woStudio => 'استوديو التغطية';

  @override
  String get woApply => 'تطبيق التغطية والحفظ';

  @override
  String get woLayerOnly => 'طبقة تغطية مرئية فقط';

  @override
  String get woLayerBody => 'تغطي الأقنعة المحتوى على الشاشة وفي الطباعة، لكن النص والبيانات تحتها لا تُحذف.';

  @override
  String get woSwitchRedact => 'التبديل إلى الحجب الآمن';

  @override
  String get woVector => 'متجه';

  @override
  String get woScan => 'مسح ضوئي';

  @override
  String get woShowMasks => 'إظهار الأقنعة';

  @override
  String get woHideMasks => 'إخفاء الأقنعة للمقارنة';

  @override
  String get woMaskingStyle => 'نمط التغطية';

  @override
  String get woDragToDraw => 'اسحب على الصفحة للرسم';

  @override
  String get woBox => 'قناع مستطيل';

  @override
  String get woStrip => 'شريط نصي';

  @override
  String get woFreeform => 'مسح حر';

  @override
  String get woSurface => 'مطابقة لون القناع';

  @override
  String get woSampled => 'لون مأخوذ';

  @override
  String get woEyedropper => 'أخذ لون الصفحة';

  @override
  String get woGrain => 'محاكاة ملمس الورق / المسح';

  @override
  String get woGrainSub => 'يضيف تشويشًا خفيفًا ليندمج القناع مع الصفحات الممسوحة';

  @override
  String get woFeather => 'نعومة الحواف';

  @override
  String woActive(int count) {
    return 'الأقنعة في الصفحة ($count)';
  }

  @override
  String get woNewMask => 'قناع جديد';

  @override
  String get woSelected => 'محدد';

  @override
  String get woShowMask => 'إظهار القناع';

  @override
  String get woHideMask => 'إخفاء القناع (لا يُطبَّق)';

  @override
  String get woNoMasks => 'لا توجد أقنعة في هذه الصفحة بعد. اسحب على الصفحة أو أضف قناعًا.';

  @override
  String get woZoomIn => 'تكبير';

  @override
  String get woZoomOut => 'تصغير';

  @override
  String get woZoomFit => 'ملاءمة الصفحة';

  @override
  String get annAddNote => 'إضافة ملاحظة إلى هذا التمييز';

  @override
  String get annCallout => 'تعليق';

  @override
  String get annColAmber => 'كهرماني';

  @override
  String get annColCoral => 'وردي مرجاني';

  @override
  String get annColGreen => 'أخضر';

  @override
  String get annColIndigo => 'نيلي';

  @override
  String get annColInk => 'أسود حبر';

  @override
  String get annColLavender => 'خزامى';

  @override
  String get annColMint => 'أخضر نعناعي';

  @override
  String get annColRed => 'أحمر';

  @override
  String get annColSky => 'أزرق سماوي';

  @override
  String get annColYellow => 'أصفر فسفوري';

  @override
  String get annCustomColor => 'لون مخصص';

  @override
  String get annErase => 'مسح';

  @override
  String get annEraseHint => 'انقر أو اسحب فوق تعليق لإزالته. التراجع يعيده.';

  @override
  String get annFilterAll => 'الكل';

  @override
  String get annFilterMarks => 'علامات';

  @override
  String get annFilterNotes => 'ملاحظات';

  @override
  String get annFlattenSave => 'دمج التعليقات وحفظها';

  @override
  String get annMultiply => 'وضع الدمج (Multiply)';

  @override
  String get annMultiplySub => 'تُظهر خطوط القلم العريض النص تحتها بوضوح';

  @override
  String get annPalm => 'رفض راحة اليد';

  @override
  String get annPalmSub => 'بعد أن يلمس القلم الرقمي الصفحة، يرسم القلم وحده؛ الأصابع للتمرير والتكبير';

  @override
  String get annSave => 'حفظ التعليقات';

  @override
  String get annShapes => 'أشكال';

  @override
  String get annStraighten => 'تقويم الأشكال تلقائيًا';

  @override
  String get annStraightenSub => 'يحوّل المربعات والدوائر والخطوط المرسومة باليد إلى أشكال دقيقة';

  @override
  String get annStrokeWidth => 'سُمك الخط';

  @override
  String get annWidthBold => 'خط عريض';

  @override
  String get annWidthFine => 'خط رفيع';

  @override
  String get annWidthHair => 'خط شعري';

  @override
  String get annWidthStd => 'خط قياسي';

  @override
  String annColorOf(String tool) {
    return 'لون $tool';
  }

  @override
  String annOnPage(int count, int page) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count تعليقات في الصفحة $page', one: 'تعليق واحد في الصفحة $page', zero: 'لا تعليقات في الصفحة $page');
    return '$_temp0';
  }

  @override
  String get imgCrop => 'قص';

  @override
  String imgZoom(int percent) {
    return 'التكبير: $percent%';
  }

  @override
  String get imgResetView => 'إعادة ضبط العرض';

  @override
  String get imgStudio => 'استوديو إضافة الصور';

  @override
  String get imgEmbed => 'دمج الصورة وتضمينها';

  @override
  String get imgDiscard => 'تجاهل';

  @override
  String get imgDiscardTitle => 'تجاهل الصور؟';

  @override
  String get imgDiscardBody => 'ستُزال الصور التي وضعتها. لن يتغير ملف PDF.';

  @override
  String imgActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صور نشطة', one: 'صورة واحدة نشطة', zero: 'لا صور في هذه الصفحة');
    return '$_temp0';
  }

  @override
  String get imgSnapOn => 'الالتقاط مفعّل';

  @override
  String get imgSnapOff => 'الالتقاط متوقف';

  @override
  String get imgTapToEdit => 'انقر على صورة في الصفحة لتعديلها.';

  @override
  String get imgSwap => 'تبديل';

  @override
  String get imgCorners => 'تدوير الزوايا';

  @override
  String get imgCircle => 'دائرة';

  @override
  String get imgSquare => 'مربع';

  @override
  String imgRounded(int points) {
    return 'تدوير $points نقطة';
  }

  @override
  String get imgBorder => 'الإطار والحد';

  @override
  String get imgBorderNone => 'بلا إطار';

  @override
  String get imgBlend => 'نمط المزج';

  @override
  String get imgBlendNormal => 'عادي';

  @override
  String get imgBlendMultiply => 'ضرب';

  @override
  String get imgBlendDarken => 'تغميق';

  @override
  String get imgBlendScreen => 'تفتيح (Screen)';

  @override
  String get imgBlendOverlay => 'تراكب';

  @override
  String get imgArrange => 'الترتيب والمحاذاة';

  @override
  String get imgToFront => 'إلى الأمام';

  @override
  String get imgToBack => 'إلى الخلف';

  @override
  String get imgAlignTop => 'محاذاة للأعلى';

  @override
  String get imgAlignMiddle => 'محاذاة للوسط';

  @override
  String get imgAlignBottom => 'محاذاة للأسفل';

  @override
  String get imgCropReset => 'الصورة كاملة';

  @override
  String get linkActive => 'نشط';

  @override
  String get linkAppearance => 'المظهر عند التصدير';

  @override
  String get linkCanvas => 'مناطق الروابط وموضعها';

  @override
  String get linkConfig => 'إعداد الرابط';

  @override
  String get linkConfigSub => 'خصائص وجهة المنطقة';

  @override
  String get linkDeselect => 'إلغاء التحديد';

  @override
  String get linkDestType => 'نوع الوجهة';

  @override
  String get linkDiscardBody => 'ستُزال الروابط الجديدة وتعود الروابط المعدّلة كما كانت.';

  @override
  String get linkDiscardTitle => 'تجاهل تغييرات الروابط؟';

  @override
  String get linkDrawNew => 'رسم منطقة رابط جديدة';

  @override
  String get linkExternal => 'الفتح في متصفح خارجي';

  @override
  String get linkExternalSub => 'اختبار روابط الويب في تطبيق المتصفح';

  @override
  String get linkHttps => 'HTTPS';

  @override
  String get linkInteractive => 'الوضع التفاعلي';

  @override
  String get linkInternalPage => 'صفحة داخلية';

  @override
  String get linkInvalid => 'تحقق من العنوان';

  @override
  String get linkLookBox => 'إطار خفيف';

  @override
  String get linkLookInvisible => 'منطقة غير مرئية';

  @override
  String get linkLookLine => 'خط خفيف';

  @override
  String get linkMoveDown => 'نقل للأسفل';

  @override
  String get linkMoveUp => 'نقل للأعلى';

  @override
  String get linkPageSub => 'انتقال إلى صفحة';

  @override
  String get linkPresentation => 'عرض المنطقة';

  @override
  String get linkPulse => 'تأثير الضغط';

  @override
  String get linkPulseSub => 'تُظهر قارئات PDF الرابط مضغوطًا عند النقر';

  @override
  String get linkReorder => 'إعادة الترتيب';

  @override
  String get linkSelectHint => 'اختر رابطًا أو ارسم منطقة على الصفحة لتحديد وجهته.';

  @override
  String get linkTapToResize => 'انقر على إطار لتحريكه أو تغيير حجمه';

  @override
  String get linkTargetEmail => 'البريد الإلكتروني';

  @override
  String get linkTargetPage => 'صفحة الوجهة';

  @override
  String get linkTargetPhone => 'رقم الهاتف';

  @override
  String get linkTargetUrl => 'عنوان URL للوجهة';

  @override
  String get linkValid => 'عنوان صالح';

  @override
  String get linkWebSub => 'موقع خارجي';

  @override
  String linkActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count روابط', one: 'رابط واحد', zero: 'لا روابط');
    return '$_temp0';
  }

  @override
  String linkJumpTo(int page) {
    return 'الانتقال إلى الصفحة $page';
  }

  @override
  String linkPageList(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'روابط الصفحة $page ($count)', zero: 'روابط الصفحة $page');
    return '$_temp0';
  }

  @override
  String linksSaveEmbed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'حفظ $count تغييرات', one: 'حفظ تغيير واحد', zero: 'حفظ الروابط وتضمينها');
    return '$_temp0';
  }

  @override
  String get batchAssembly => 'التخزين والتجميع';

  @override
  String get batchAssemblyCompact => 'أرشيف عالي الضغط';

  @override
  String get batchAssemblyCompactBadge => 'ويب / بريد';

  @override
  String get batchAssemblyCompactSub => 'ملف PDF قابل للبحث أصغر للمشاركة';

  @override
  String get batchAssemblyImages => 'الحفظ كمجموعة صور';

  @override
  String get batchAssemblyImagesSub => 'صورة معالجة لكل صفحة، دون PDF';

  @override
  String get batchAssemblyPdf => 'تجميع PDF فوري';

  @override
  String get batchAssemblyPdfBadge => 'قابل للبحث';

  @override
  String get batchAssemblyPdfSub => 'إعداد جودة المسح مع طبقة نص OCR';

  @override
  String get batchBlank => 'تجاهل الأوراق الفارغة تلقائيًا';

  @override
  String get batchBlankSub => 'تُستبعد الصفحات الفاصلة الفارغة من النتيجة';

  @override
  String get batchBurstOff => 'الالتقاط المتتابع متوقف';

  @override
  String get batchBurstOn => 'التقاط متتابع تلقائي';

  @override
  String get batchEmpty => 'تظهر الصفحات الملتقطة هنا.';

  @override
  String get batchFeeder => 'شريط الصفحات';

  @override
  String get batchHandsFreeOff => 'بدون استخدام اليدين متوقف';

  @override
  String get batchHandsFreeOn => 'التقاط تلقائي بدون يدين مفعّل';

  @override
  String get batchHaptic => 'اهتزاز عند التقاط الصفحة';

  @override
  String get batchHapticSub => 'اهتزاز قصير عند التقاط كل صفحة';

  @override
  String get batchHeader => 'تغذية سريعة والتقاط دفعي';

  @override
  String get batchPause => 'إيقاف مؤقت';

  @override
  String get batchResume => 'استئناف';

  @override
  String get batchSensitivity => 'مدة ثبات الصفحة قبل الالتقاط';

  @override
  String get batchSound => 'تنبيه صوتي';

  @override
  String get batchSoundSub => 'صوت نقرة لكل صفحة';

  @override
  String get batchTelemetry => 'قياس مباشر';

  @override
  String get batchTrigger => 'مشغّل الالتقاط بالثبات';

  @override
  String get duplexAutoCollate => 'ترتيب تلقائي';

  @override
  String get duplexAutoShutter => 'التقاط تلقائي عند الثبات';

  @override
  String get duplexAutoShutterSub => 'يلتقط الصفحة عند ثبات حوافها';

  @override
  String get duplexBackToFronts => 'العودة إلى الوجوه الأمامية';

  @override
  String get duplexBacksCaps => 'الظهر (زوجية)';

  @override
  String get duplexEngine => 'المعالجة التلقائية';

  @override
  String get duplexFeedOrder => 'ترتيب رزمة الظهر';

  @override
  String get duplexFeedOrderSub => 'طريقة قلب الرزمة تحدد ترتيب صفحات الظهر.';

  @override
  String get duplexFronts => 'الوجوه (فردية)';

  @override
  String get duplexOrientationTip => 'أبقِ الورق بالاتجاه نفسه واقلب الرزمة كاملة مرة واحدة.';

  @override
  String get duplexOutput => 'الناتج';

  @override
  String get duplexPhase1 => 'المرحلة 1: الوجوه الأمامية';

  @override
  String get duplexPhase1Done => 'المرحلة 1: اكتملت الوجوه';

  @override
  String get duplexPhase2 => 'المرحلة 2: الظهر';

  @override
  String get duplexPipeline => 'الدمج المتناوب المباشر';

  @override
  String get duplexReorderInReview => 'إعادة الترتيب';

  @override
  String get duplexRotateBacks => 'تدوير الظهر المقلوب تلقائيًا';

  @override
  String get duplexRotateBacksSub => 'يدير صفحات الظهر 180° (رزمة مقلوبة رأسًا على عقب)';

  @override
  String get duplexSkipBlank => 'تخطي الصفحات الفارغة';

  @override
  String get duplexSkipBlankSub => 'يحذف الظهر الفارغ للأوراق ذات الوجه الواحد';

  @override
  String get duplexStrip => 'ترتيب الصفحات';

  @override
  String get scanAuto => 'تلقائي';

  @override
  String get scanAutoEdge => 'كشف الحواف مفعّل';

  @override
  String get scanAutoOff => 'الالتقاط التلقائي متوقف';

  @override
  String get scanAutoOn => 'الالتقاط التلقائي مفعّل';

  @override
  String get scanBookOnly => 'للكتب فقط';

  @override
  String get scanDeskew => 'تقويم الميل والمنظور';

  @override
  String get scanDeskewSub => 'يقوّم الصور المائلة من زواياها الأربع';

  @override
  String get scanEdgeActive => 'كشف الحواف نشط';

  @override
  String get scanLocalOnly => 'تتم المعالجة على هذا الجهاز';

  @override
  String get scanOnDevice => 'على الجهاز';

  @override
  String get scanOutputLayout => 'تخطيط الصفحة الناتجة';

  @override
  String get scanOutputProcessing => 'الناتج والمعالجة التلقائية';

  @override
  String get scanPrintReady => 'جاهز للطباعة';

  @override
  String get scanReady => 'جاهز';

  @override
  String get scanRetakeFront => 'إعادة التقاط الأمام';

  @override
  String get scanScanned => 'تم المسح';

  @override
  String get scanScanning => 'جارٍ المسح…';

  @override
  String get scanSeparatePages => 'صفحتان منفصلتان';

  @override
  String get scanSeparatePagesSub => 'وجه واحد لكل صفحة';

  @override
  String get scanSide1 => 'الوجه 1 • الأمام';

  @override
  String get scanSide2 => 'الوجه 2 • الخلف';

  @override
  String get scanSingleSheet => 'ورقة واحدة';

  @override
  String get scanSingleSheetSub => 'الأمام والخلف بالحجم الحقيقي للبطاقة';

  @override
  String get scanSpine => 'تسطيح الكعب وانحناء الصفحات';

  @override
  String get scanSpineSub => 'يقوّم الأسطر المنحنية قرب التجليد';

  @override
  String get scanStabilized => 'التقاط مستقر';

  @override
  String get scanStudio => 'استوديو المسح';

  @override
  String get scanTabBook => 'كتاب مفتوح';

  @override
  String get scanTabIdCard => 'بطاقة هوية (وجهان)';

  @override
  String get scanTabPassport => 'جواز سفر';

  @override
  String get scanTipBook => 'اضغط الكتاب بأطراف أصابعك عند الحواف؛ تُفصل الصفحتان عند منتصف التجليد.';

  @override
  String get scanTipId => 'أمسك الهاتف على بعد 20–30 سم فوق سطح داكن وأمِله قليلًا لتجنب الانعكاسات.';

  @override
  String get scanTipReceipt => 'افرد الإيصالات الطويلة واملأ الإطار؛ الورق الحراري الباهت يُقرأ أفضل دون فلاش.';

  @override
  String get scanTipTitle => 'تريد نصًا واضحًا؟';

  @override
  String get scanTwoPagesSub => 'كل صورة لكتاب مفتوح تصبح صفحتين';

  @override
  String get scanWaiting => 'في الانتظار';

  @override
  String batchAcquired(int page) {
    return 'تم التقاط الصفحة $page';
  }

  @override
  String batchCached(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تم التقاط $count صفحات', one: 'تم التقاط صفحة واحدة', zero: 'لا صفحات بعد');
    return '$_temp0';
  }

  @override
  String batchFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'إنهاء ومعالجة $count صفحات', one: 'إنهاء ومعالجة صفحة واحدة', zero: 'إنهاء ومعالجة');
    return '$_temp0';
  }

  @override
  String batchItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count عناصر', one: 'عنصر واحد');
    return '$_temp0';
  }

  @override
  String batchRate(String seconds, int ppm) {
    return '$seconds ث / ورقة • $ppm صفحة/د';
  }

  @override
  String duplexBacksSub(String list) {
    return 'الظهر: الصفحات $list';
  }

  @override
  String duplexCollate(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تجميع $count صفحات', one: 'تجميع صفحة واحدة', zero: 'تجميع PDF');
    return '$_temp0';
  }

  @override
  String duplexCollated(int percent) {
    return 'تم ترتيب $percent%';
  }

  @override
  String duplexFrontsSub(String list) {
    return 'الوجوه: الصفحات $list';
  }

  @override
  String duplexOf(int done, int total) {
    return '$done من $total';
  }

  @override
  String duplexRetakeN(int page) {
    return 'إعادة $page';
  }

  @override
  String duplexScannedCount(int count) {
    return 'تم مسح $count';
  }

  @override
  String duplexSheets(int sheets, int pages) {
    return 'الأوراق: $sheets • الصفحات: $pages';
  }

  @override
  String duplexStitched(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صفحات مجمعة', one: 'صفحة واحدة مجمعة');
    return '$_temp0';
  }

  @override
  String scanConfidence(int percent) {
    return 'الحواف $percent%';
  }

  @override
  String scanPagesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صفحات ممسوحة', one: 'صفحة واحدة ممسوحة', zero: 'لا صفحات بعد');
    return '$_temp0';
  }

  @override
  String scanReviewCombine(int done) {
    return 'مراجعة ودمج ($done/2)';
  }

  @override
  String get duplexStartBacks => 'انتهت الوجوه: امسح الظهر';

  @override
  String get metaAudit => 'إنشاء سجل تدقيق (.json، SHA-256)';

  @override
  String get metaDiff => 'فروقات القاموس';

  @override
  String get metaDiffHeader => 'الخصائص بعد التنظيف';

  @override
  String get metaExifPhotos => 'صور تحمل بيانات الكاميرا';

  @override
  String get metaExposureHigh => 'تعرّض مرتفع';

  @override
  String get metaExposureLow => 'تعرّض منخفض';

  @override
  String get metaFieldControls => 'العناصر المكتشفة والتحكم';

  @override
  String get metaGroupDevice => 'آثار البرامج';

  @override
  String get metaGroupExif => 'الموقع الجغرافي وEXIF';

  @override
  String get metaGroupIdentity => 'المؤلف والوصف';

  @override
  String get metaGroupTimes => 'الطوابع الزمنية';

  @override
  String get metaHideDiff => 'إخفاء';

  @override
  String get metaLevel => 'مستوى التنظيف';

  @override
  String get metaLocal => 'يتم التنظيف على هذا الجهاز. لا يُرفع أي شيء.';

  @override
  String get metaPreserve => 'يبقى الأصل كما هو (يُحفظ PDF النظيف كنسخة جديدة)';

  @override
  String get metaPresetComplete => 'إزالة كاملة';

  @override
  String get metaPresetCompleteSub => 'يمسح كل الخصائص وEXIF الصور؛ ويُعاد تاريخ الإنشاء إلى 1970-01-01.';

  @override
  String get metaPresetLegal => 'إيداع قضائي';

  @override
  String get metaPresetLegalBadge => 'يُبقي العنوان';

  @override
  String get metaPresetLegalSub => 'يُبقي العنوان والموضوع؛ ويزيل المؤلف والبرامج والكلمات المفتاحية والتواريخ وEXIF.';

  @override
  String get metaPresetSelective => 'انتقائي';

  @override
  String get metaPresetSelectiveSub => 'يُبقي العنوان والمؤلف؛ ويزيل آثار البرامج والكلمات المفتاحية والتواريخ وEXIF.';

  @override
  String get metaShowDiff => 'عرض';

  @override
  String get metaSpoof => 'استبدال';

  @override
  String get metaSpoofBody => 'بدلًا من تفريغها، تأخذ الخاصية هذه القيمة المحايدة.';

  @override
  String get metaSpoofClear => 'الإزالة بدلًا من ذلك';

  @override
  String get metaSpoofHint => 'مثال: مستند';

  @override
  String get metaSpoofHintAuthor => 'مثال: مجهول';

  @override
  String get metaWipeAll => 'مسح كل البيانات الوصفية (بنقرة)';

  @override
  String metaApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تطبيق $count تغييرات', one: 'تطبيق تغيير واحد', zero: 'تطبيق التغييرات');
    return '$_temp0';
  }

  @override
  String metaExposure(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count عناصر', one: 'عنصر واحد');
    return '$level • $_temp0';
  }

  @override
  String metaPresetCount(int count) {
    return '$count إعدادات';
  }

  @override
  String metaSelectedOf(int selected, int total) {
    return '$selected / $total محدد';
  }

  @override
  String metaSpoofTitle(String field) {
    return 'استبدال $field';
  }

  @override
  String get recolorApplyTo => 'التطبيق على:';

  @override
  String get recolorBleed => 'إزالة النفاذ من الخلف';

  @override
  String get recolorBleedSub => 'يبيّض الظلال الخفيفة من ظهر الورقة (المسح على الوجهين).';

  @override
  String get recolorChangeFile => 'اختيار مستند آخر';

  @override
  String get recolorColorBlind => 'مُحسّن لعمى الألوان';

  @override
  String get recolorColorBlindSub => 'أوزان سطوع مختلفة كي لا يتحول الأحمر والأخضر في المخططات إلى الرمادي نفسه.';

  @override
  String get recolorColour => 'اللون';

  @override
  String get recolorDarkerEnd => 'أغمق (حبر عريض)';

  @override
  String get recolorDither => 'تنقيط نصف لوني';

  @override
  String get recolorDitherSub => 'يحافظ على الدرجات المتوسطة كنقاط دقيقة بالأبيض والأسود، للطابعات الحرارية والفاكس.';

  @override
  String get recolorEstSize => 'الحجم التقديري';

  @override
  String get recolorFit => 'ملاءمة';

  @override
  String get recolorFromColour => 'من الألوان';

  @override
  String get recolorGrayShort => 'رمادي';

  @override
  String get recolorInk => 'تغطية الحبر';

  @override
  String get recolorInkSub => 'هذه الصفحة';

  @override
  String get recolorInvert => 'عكس (أبيض على أسود)';

  @override
  String get recolorInvertSub => 'للقراءة الليلية';

  @override
  String get recolorLighterEnd => 'أفتح (ورق نظيف)';

  @override
  String get recolorOneBit => '1 بت';

  @override
  String get recolorOriginal => 'الأصل';

  @override
  String get recolorProof => 'معاينة مقارنة';

  @override
  String get recolorStamps => 'الحفاظ على قتامة الأختام';

  @override
  String get recolorStampsSub => 'يمنع بهتان الحبر الأحمر والأزرق';

  @override
  String recolorAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'كل الصفحات (1–$count)', one: 'كل الصفحات (1)');
    return '$_temp0';
  }

  @override
  String recolorApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تحويل $count صفحات', one: 'تحويل صفحة واحدة');
    return '$_temp0';
  }

  @override
  String recolorBleedValue(int percent) {
    return 'تنظيف $percent%';
  }

  @override
  String recolorCurrentPage(int page) {
    return 'هذه الصفحة ($page)';
  }

  @override
  String recolorLarger(int percent) {
    return 'أكبر بـ $percent%';
  }

  @override
  String recolorModesCount(int count) {
    return '$count أوضاع';
  }

  @override
  String recolorOriginalInfo(String size) {
    return 'الأصل: ملوّن • $size';
  }

  @override
  String recolorSaved(int percent) {
    return 'توفير $percent%';
  }

  @override
  String get aiActions => 'بنود العمل';

  @override
  String get aiActiveCorpus => 'المستندات النشطة';

  @override
  String get aiAddToCalendar => 'إضافة إلى التقويم';

  @override
  String get aiAllTasks => 'كل المهام';

  @override
  String get aiAskCopilot => 'اسأل المساعد';

  @override
  String get aiCopyText => 'نسخ النص';

  @override
  String get aiCrossDoc => 'تلخيص عبر المستندات';

  @override
  String get aiDirectRefs => 'مراجع مباشرة:';

  @override
  String get aiDueToday => 'اليوم';

  @override
  String get aiEngineCloud => 'PDF NOVA AI (سحابي)';

  @override
  String get aiEngineCloudSub => 'تُرسل المقاطع ذات الصلة';

  @override
  String get aiEngineLocal => 'محرك على الجهاز';

  @override
  String get aiEngineLocalSub => 'لا شيء يغادر هذا الجهاز';

  @override
  String get aiExportCsvSub => 'أعمدة: المسؤول، الموعد، المبلغ، الصفحة';

  @override
  String get aiExportIcal => 'ملف تقويم (.ics)';

  @override
  String get aiExportIntegrations => 'التصدير والتكامل';

  @override
  String get aiExportNote => 'تصدير ملاحظة';

  @override
  String get aiExtractionDone => 'اكتمل الاستخراج';

  @override
  String get aiFigures => 'الأرقام المالية';

  @override
  String get aiFilterUpcoming => 'قادمة';

  @override
  String get aiFilterUrgent => 'عاجلة / متأخرة';

  @override
  String get aiFollowUps => 'متابعات مقترحة';

  @override
  String get aiFooterCloud => 'PDF NOVA AI مفعّل • تُرسل المقاطع ذات الصلة فقط';

  @override
  String get aiFooterLocal => 'بحث على الجهاز • لا يُرفع أي شيء';

  @override
  String get aiGroupDue => 'الموعد';

  @override
  String get aiGroupOwner => 'المسؤول';

  @override
  String get aiGroupPage => 'الصفحة';

  @override
  String get aiGroupedView => 'الترتيب حسب';

  @override
  String get aiKeyDates => 'التواريخ والمواعيد المهمة';

  @override
  String get aiLenBalanced => 'متوازن';

  @override
  String get aiLenConcise => 'موجز';

  @override
  String get aiLenDeep => 'مفصّل';

  @override
  String get aiModeBrief => 'ملخص تنفيذي';

  @override
  String get aiModeBullets => 'نقاط وإجراءات';

  @override
  String get aiNoteFileName => 'ملاحظة';

  @override
  String get aiOverdue => 'متأخرة';

  @override
  String get aiPin => 'تثبيت';

  @override
  String get aiPinned => 'مثبّت';

  @override
  String get aiReadAloud => 'قراءة بصوت';

  @override
  String get aiReading => 'جارٍ القراءة…';

  @override
  String get aiReady => 'جاهز';

  @override
  String get aiRegenerate => 'إعادة الإنشاء';

  @override
  String get aiRescan => 'إعادة الفحص';

  @override
  String get aiSaveBrief => 'حفظ الملخص وتصديره';

  @override
  String get aiShareList => 'مشاركة قائمة المهام';

  @override
  String get aiShareListSub => 'كنص إلى البريد أو المحادثة أو تطبيق المهام';

  @override
  String get aiSummaryCaps => 'ملخص بالذكاء الاصطناعي';

  @override
  String get aiSummaryCapsLocal => 'ملخص مستخرج';

  @override
  String get aiSynthesisMode => 'نمط التلخيص';

  @override
  String aiDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: 'خلال $days أيام', two: 'خلال يومين', one: 'خلال يوم');
    return '$_temp0';
  }

  @override
  String aiExportTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تصدير $count مهام (CSV)', one: 'تصدير مهمة واحدة (CSV)', zero: 'تصدير المهام (CSV)');
    return '$_temp0';
  }

  @override
  String aiFromDocs(int used, int total) {
    return 'من $used من أصل $total مستندات';
  }

  @override
  String aiTookMs(int ms) {
    return '$ms مللي ثانية';
  }

  @override
  String get cropAutoSnap => 'التقاط تلقائي';

  @override
  String get cropWorkspace => 'مساحة العمل';

  @override
  String get cropPresets => 'نسب القص الجاهزة';

  @override
  String get cropCustomRatio => 'نسبة مخصصة';

  @override
  String get cropRatioWidth => 'العرض';

  @override
  String get cropRatioHeight => 'الارتفاع';

  @override
  String get cropTrimHeaders => 'قص الرؤوس والتذييلات';

  @override
  String get cropLess => 'أقل بـ 1 مم';

  @override
  String get cropMore => 'أكثر بـ 1 مم';

  @override
  String get cropScopeEngine => 'النطاق وإعدادات المحرك';

  @override
  String get cropCenter => 'توسيط الإطار في الصفحة';

  @override
  String get cropCenterSub => 'يُبقي الهوامش متساوية يمينًا ويسارًا وأعلى وأسفل';

  @override
  String get cropVector => 'المحتوى المتجهي محفوظ';

  @override
  String get cropVectorBadge => 'CropBox';

  @override
  String get resizeTagOriginal => 'تحتفظ كل صفحة بحجمها';

  @override
  String get resizeTagA4 => 'معيار الطباعة العالمي';

  @override
  String get resizeTagPoster => 'ملصقات وصفحات مزدوجة';

  @override
  String get resizeTagPocket => 'جيب وكتيبات';

  @override
  String get resizeTagJournal => 'مجلات وأدلة';

  @override
  String get resizeTagLetter => 'المعيار الأمريكي';

  @override
  String get resizeTagLegal => 'عقود ونماذج';

  @override
  String get resizeTagMemo => 'مذكرات ورسائل';

  @override
  String get resizeTagPlans => 'رسومات ومخططات';

  @override
  String get resizeSimulator => 'محاكي الصفحة الهدف';

  @override
  String get resizeAspectShift => 'فرق التناسب';

  @override
  String get resizeNoShift => 'لا يوجد';

  @override
  String get resizeTargetSize => 'الحجم الهدف';

  @override
  String get resizeScaleFactor => 'معامل التحجيم';

  @override
  String get resizeTargetFormat => 'التنسيق القياسي الهدف';

  @override
  String get resizeFamilyIso => 'معيار ISO';

  @override
  String get resizeFamilyNa => 'أمريكا الشمالية';

  @override
  String get resizeFamilyArch => 'معماري';

  @override
  String get resizeZoom => 'تكبير يدوي دقيق';

  @override
  String get resizeZoomMin => '50% (تصغير)';

  @override
  String get resizeZoomMax => '200% (تكبير)';

  @override
  String get resizeAnchor => 'نقطة الارتكاز والمحاذاة';

  @override
  String get resizeAnchorCenter => 'مرتكز في الوسط';

  @override
  String get resizeAnchorCustom => 'ارتكاز مخصص';

  @override
  String get resizeAnchorMiddle => 'الوسط';

  @override
  String get resizeAutoCenter => 'توسيط تلقائي';

  @override
  String get resizeAutoCenterSub => 'مسافة متساوية من كل جانب';

  @override
  String get resizeMirror => 'هامش التجليد المتناوب';

  @override
  String get resizeMirrorSub => 'يعكس اليمين واليسار في الصفحات الزوجية';

  @override
  String get resizeVector => 'حماية الجودة المتجهية';

  @override
  String resizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تغيير حجم $count صفحات', one: 'تغيير حجم صفحة واحدة');
    return '$_temp0';
  }

  @override
  String resizeCurrent(String size) {
    return 'الحالي: $size';
  }

  @override
  String blankChars(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count أحرف', one: 'حرف واحد', zero: 'لا نص');
    return '$_temp0';
  }

  @override
  String get blankMarked => 'محددة للحذف';

  @override
  String get blankTag => 'فارغة';

  @override
  String get blankInspect => 'فحص';

  @override
  String blankSelectAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تحديد كل الصفحات الفارغة ($count)', one: 'تحديد الصفحة الفارغة');
    return '$_temp0';
  }

  @override
  String get blankTolerance => 'تحمّل التشويش / النفاذ';

  @override
  String get blankTolMin => '0% (مسح خام)';

  @override
  String get blankTolMid => '15% (الأمثل)';

  @override
  String get blankTolMax => '40% (نفاذ شديد)';

  @override
  String blankShowing(int shown, int total) {
    return 'عرض $shown من $total';
  }

  @override
  String get blankOnlyBlank => 'الفارغة فقط';

  @override
  String get blankAllPages => 'كل الصفحات';

  @override
  String get blankPagesCut => 'الصفحات المحذوفة';

  @override
  String blankCutOf(int removed, int total) {
    return '$removed من $total';
  }

  @override
  String get blankCleanTotal => 'الإجمالي بعد التنظيف';

  @override
  String get blankThreshold => 'عتبة الحبر';

  @override
  String get blankInkWord => 'حبر';

  @override
  String get blankSafety => 'سلامة البيانات';

  @override
  String get blankSaveCopy => 'الحفظ كنسخة نظيفة جديدة';

  @override
  String get splitAddRange => 'إضافة نطاق تقسيم';

  @override
  String splitEditRange(int n) {
    return 'تعديل النطاق $n';
  }

  @override
  String get splitSuite => 'عمليات PDF';

  @override
  String get splitChoose => 'اختر الصفحات';

  @override
  String get splitReady => 'جاهز للتقسيم';

  @override
  String get splitHeadline => 'تقسيم الملف وتجزئته';

  @override
  String get splitSub => 'نطاقات، أجزاء متساوية، صفحات مفردة أو فصول؛ تُنسخ الصفحات كما هي دون إعادة ضغط.';

  @override
  String get splitEveryNSub => 'تقسيم إلى أجزاء متساوية';

  @override
  String splitEveryPageSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ملفات PDF منفردة', one: 'ملف PDF واحد');
    return '$_temp0';
  }

  @override
  String get splitBookmarksSub => 'التقسيم عند فواصل الفصول';

  @override
  String get splitSelectedSub => 'ملف PDF واحد بالصفحات التي تنقرها';

  @override
  String splitMapShowing(int shown, int total) {
    return '(عرض $shown من $total)';
  }

  @override
  String splitExpand(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get splitCollapse => 'طيّ';

  @override
  String get splitTapToCut => 'انقر على صفحة لبدء نطاق جديد عندها';

  @override
  String splitOutputs(int count) {
    return 'ملفات الإخراج ($count)';
  }

  @override
  String splitAllAllocated(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'كل الصفحات ($count) مخصصة', one: 'الصفحة مخصصة');
    return '$_temp0';
  }

  @override
  String splitAllocated(int used, int total) {
    return '$used من $total صفحات';
  }

  @override
  String get splitNaming => 'قاعدة تسمية الملفات';

  @override
  String get splitTokenName => 'الاسم';

  @override
  String get splitTokenRange => 'النطاق';

  @override
  String get splitTokenDate => 'التاريخ';

  @override
  String get splitZip => 'إنشاء أرشيف ZIP';

  @override
  String get splitZipSub => 'يجمع كل ملفات PDF المقسمة في ملف واحد';

  @override
  String get splitLossless => 'تُنسخ الصفحات كما هي: دون إعادة ضغط، ويبقى الأصل كما هو.';

  @override
  String insertAfterN(int page) {
    return 'بعد ص. $page';
  }

  @override
  String insertIndex(int index) {
    return 'عند الموضع $index';
  }

  @override
  String insertSelectedOf(int selected, int total) {
    return 'تم تحديد $selected من $total صفحات للإدراج';
  }

  @override
  String get insertChoose => 'اختيار';

  @override
  String get insertChange => 'تغيير';

  @override
  String get insertBlankPage => 'صفحة فارغة';

  @override
  String get insertBlankSub => 'سادة، مسطّرة، مربعات';

  @override
  String get insertFromPdfTitle => 'من ملف PDF';

  @override
  String get insertFromPdfSub => 'صفحات من ملف آخر';

  @override
  String get insertCameraScan => 'مسح بالكاميرا';

  @override
  String get insertCameraScanSub => 'مسح صفحات جديدة';

  @override
  String get insertGallery => 'معرض الصور';

  @override
  String get insertTrack => 'موضع الإدراج';

  @override
  String get insertRules => 'قواعد الدمج';

  @override
  String get insertConform => 'مطابقة حجم صفحات المستند تلقائيًا';

  @override
  String get insertConformSub => 'يغيّر حجم الصفحات المضافة، مع حفظ التناسب، إلى حجم الصفحة التي تسبقها';

  @override
  String get insertConformBlank => 'الصفحات الفارغة تأخذ تلقائيًا حجم الصفحة السابقة';

  @override
  String get tplPreviewPdf => 'معاينة PDF';

  @override
  String get tplCurrencyHint => 'رمز أو كود، مثل TND';

  @override
  String get tplPickDate => 'اختيار تاريخ';

  @override
  String get tplRowDescription => 'الوصف';

  @override
  String get tplRowLabel => 'التسمية';

  @override
  String get tplRowQty => 'الكمية';

  @override
  String get tplRowRate => 'السعر';

  @override
  String get tplRowValue => 'القيمة';

  @override
  String get tplAddLine => 'إضافة بند';

  @override
  String get tplAddRow => 'إضافة صف';

  @override
  String get tplUpdating => 'جارٍ التحديث';

  @override
  String get tplUpToDate => 'محدّث';

  @override
  String get tplMiniPreview => 'معاينة مصغرة';

  @override
  String get tplValid => 'صالح';

  @override
  String get tplEmpty => 'فارغ';

  @override
  String get tplSecInfo => 'معلومات المستند';

  @override
  String get tplSecInfoSub => 'العناوين والأرقام والتواريخ';

  @override
  String get tplSecPeople => 'المرسل والمستلم';

  @override
  String get tplSecPeopleSub => 'الأشخاص والشركات وجهات الاتصال';

  @override
  String get tplSecTotals => 'الإجماليات والتعليمات';

  @override
  String get tplSecTotalsSub => 'تُحسب من البنود';

  @override
  String get tplSecContent => 'المحتوى';

  @override
  String get tplSecContentSub => 'النصوص والقوائم';

  @override
  String get tplTaxRate => 'الضريبة';

  @override
  String tplRowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count بنود', one: 'بند واحد');
    return '$_temp0';
  }

  @override
  String get organizeStudio => 'استوديو التنظيم والدمج';

  @override
  String get organizeExtractSelected => 'استخراج المحدد';

  @override
  String get organizeInserted => 'مُدرجة';

  @override
  String get organizeInsertPosition => 'موضع الإدراج';

  @override
  String get tocDetectNone => 'لم يُعثر على عناوين في نص هذا الملف.';

  @override
  String get tocDetectNoNew => 'كل العناوين الموجودة مدرجة بالفعل.';

  @override
  String tocDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'أُضيفت $count عناوين', one: 'أُضيف عنوان واحد');
    return '$_temp0';
  }

  @override
  String get tocReorder => 'اسحب لإعادة الترتيب';

  @override
  String tocChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count فصول', one: 'فصل واحد', zero: 'لا فصول');
    return '$_temp0';
  }

  @override
  String get tocOutlineShort => 'المخطط';

  @override
  String get tocDetect => 'اكتشاف تلقائي من العناوين';

  @override
  String get tocDetecting => 'جارٍ قراءة العناوين…';

  @override
  String get protectTitle => 'حماية المستند';

  @override
  String protectStandard(String name) {
    return 'معيار $name';
  }

  @override
  String protectChars(int count) {
    return '$count حرفًا';
  }

  @override
  String protectEntropy(int bits) {
    return 'الإنتروبيا: $bits بت';
  }

  @override
  String get protectPrintNone => 'غير مسموح';

  @override
  String get compareSide => 'جنبًا إلى جنب';

  @override
  String get compareHeat => 'خريطة حرارية';

  @override
  String compareAddedN(int count) {
    return '$count مضافة';
  }

  @override
  String compareDeletedN(int count) {
    return '$count محذوفة';
  }

  @override
  String compareReplacedN(int count) {
    return '$count مستبدلة';
  }

  @override
  String compareNextChange(int index, int total) {
    return 'التغيير التالي ($index/$total)';
  }

  @override
  String get compareFilters => 'عوامل التصفية';

  @override
  String get compareEngine => 'مقارنة على الجهاز';

  @override
  String compareFilterAllN(int count) {
    return 'كل التغييرات ($count)';
  }

  @override
  String compareFilterText(int count) {
    return 'النص فقط ($count)';
  }

  @override
  String compareFilterLayout(int count) {
    return 'التخطيط ($count)';
  }

  @override
  String compareFilterMeta(int count) {
    return 'البيانات الوصفية ($count)';
  }

  @override
  String get compareLayout => 'أحجام الصفحات';

  @override
  String get compareMetadata => 'خصائص المستند';

  @override
  String get compareNoLayout => 'كل الصفحات بالحجم نفسه في الملفين.';

  @override
  String get compareNoMeta => 'العنوان والمؤلف وبقية الخصائص متطابقة.';

  @override
  String get compareNoChangesPage => 'لا تغييرات في هذه الصفحة.';

  @override
  String get compareIgnoreFmt => 'تجاهل المسافات والتنسيق';

  @override
  String get compareIgnoreFmtSub => 'يتجاهل تغييرات فواصل الأسطر الوهمية';

  @override
  String get compareDistribution => 'خريطة توزيع الصفحات';

  @override
  String compareCurrent(int page) {
    return 'الحالية: صفحة $page';
  }

  @override
  String get compareRemovedFrom => 'محذوف من الأساس';

  @override
  String get compareAddedIn => 'مضاف في المراجَع';

  @override
  String get compareModified => 'قيمة معدلة';

  @override
  String get compareExportPdf => 'تقرير PDF';

  @override
  String get compareExportTxt => 'ملخص نصي';

  @override
  String get compareShare => 'مشاركة التقرير';

  @override
  String get receiptChangePage => 'اختر الصفحة المراد قراءتها';

  @override
  String get receiptKind => 'إيصال وسجل';

  @override
  String receiptFirstPages(int count, int total) {
    return 'الصفحات 1–$count من $total';
  }

  @override
  String get receiptParserReady => 'المحلل على الجهاز جاهز';

  @override
  String get receiptSourceText => 'طبقة النص';

  @override
  String get receiptSourceOcr => 'OCR على الجهاز';

  @override
  String get receiptCategory => 'الفئة';

  @override
  String get receiptCatTravel => 'سفر وإقامة';

  @override
  String get receiptCatMeals => 'وجبات وطعام';

  @override
  String get receiptCatFuel => 'وقود ونقل';

  @override
  String get receiptCatOffice => 'مكتب وبرمجيات';

  @override
  String get receiptCatUtilities => 'خدمات واتصالات';

  @override
  String get receiptEditVendor => 'تعديل المورد';

  @override
  String get receiptCompleteness => 'اكتمال الاستخراج';

  @override
  String get receiptLevelComplete => 'مكتمل';

  @override
  String get receiptLevelPartial => 'جزئي — تحقق منه';

  @override
  String get receiptLevelLow => 'منخفض — أكمل الحقول';

  @override
  String get receiptItems => 'معاينة البنود';

  @override
  String receiptItemsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تم تحليل $count بنود. انقر على أي خلية لتعديلها.', one: 'تم تحليل بند واحد. انقر على أي خلية لتعديلها.');
    return '$_temp0';
  }

  @override
  String get receiptNoItems => 'لم يُعثر على بنود. أضف صفوفًا لتفصيل الإيصال.';

  @override
  String get receiptColDesc => 'الوصف';

  @override
  String get receiptColQty => 'الكمية';

  @override
  String get receiptColPrice => 'السعر';

  @override
  String get receiptColAmount => 'المبلغ';

  @override
  String get receiptSubtotal => 'المجموع الفرعي المحسوب';

  @override
  String get receiptOutput => 'صيغة الإخراج والوجهة';

  @override
  String get receiptXlsxSub => 'الحقول والبنود كأوراق؛ المبالغ كخلايا رقمية';

  @override
  String get receiptCsvSub => 'جداول نصية تفتح في أي مكان';

  @override
  String get receiptSheets => 'مزامنة Google Sheets';

  @override
  String get receiptSheetsSub => 'يتطلب حساب Google مرتبطًا — غير متاح في هذا الإصدار';

  @override
  String get receiptAttachImage => 'إرفاق صورة الإيصال';

  @override
  String get receiptAttachImageSub => 'يحفظ الصفحة كصورة JPEG بجانب الجدول';

  @override
  String get receiptAutoFormat => 'تنسيق العملات والتواريخ تلقائيًا';

  @override
  String get receiptAutoFormatSub => 'التواريخ بصيغة YYYY-MM-DD والمبالغ كأرقام';

  @override
  String tablesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count جداول', one: 'جدول واحد', zero: 'لا جداول');
    return '$_temp0';
  }

  @override
  String get tablesDeleteRow => 'حذف الصف';

  @override
  String get redactUnmarkPage => 'الإبقاء على هذه الصفحة';

  @override
  String get redactTabPages => 'الصفحات';

  @override
  String get redactPagesHint => 'انقر على رقم صفحة لحجبها بالكامل؛ وانقر مجددًا للإبقاء عليها. اضغط مطولًا لعرضها.';

  @override
  String get redactScanReady => 'جاهز للفحص';

  @override
  String redactPiiFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count موجودة', one: '1 موجود', zero: 'لا شيء');
    return '$_temp0';
  }

  @override
  String redactPiiCount(String kind, int count) {
    return '$kind ($count)';
  }

  @override
  String get redactMarked => 'محدد';

  @override
  String get redactFlatten => 'تسطيح التعليقات وحقول النماذج';

  @override
  String get redactFlattenSub => 'تصبح التعليقات والحقول في الصفحات الأخرى جزءًا من الصفحة ولا يمكن تعديلها';

  @override
  String redactMarksTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count مناطق محددة', one: 'منطقة واحدة محددة', zero: 'لا شيء محدد');
    return '$_temp0';
  }

  @override
  String get redactPermanent => 'إزالة دائمة';

  @override
  String get redactMode => 'الوضع:';

  @override
  String get redactBlackout => 'أسود';

  @override
  String get redactWhiteout => 'أبيض';

  @override
  String get translateAcrossNeedTwo => 'أضف ملف PDF آخر على الأقل للمقارنة.';

  @override
  String get translatePreview => 'معاينة';

  @override
  String translatePagesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'ترجمة $count صفحات', one: 'ترجمة صفحة واحدة');
    return '$_temp0';
  }

  @override
  String translateSourceDetectedName(String language) {
    return '$language (المصدر المكتشف)';
  }

  @override
  String get translateEngineReady => 'الترجمة السحابية جاهزة';

  @override
  String get translateEngineOff => 'الترجمة السحابية متوقفة';

  @override
  String get translateEncrypted => 'مشفّر أثناء النقل';

  @override
  String get translateDirection => 'اتجاه اللغة';

  @override
  String get translateAutoDetecting => 'يُكتشف المصدر تلقائيًا';

  @override
  String get translateAuto => 'تلقائي';

  @override
  String get translateSourceDetected => 'المصدر المكتشف';

  @override
  String get translateSwap => 'الترجمة إلى لغة المصدر';

  @override
  String get translateTargetLanguage => 'اللغة الهدف';

  @override
  String get translateArchitecture => 'المعالجة';

  @override
  String get translateOnDevice => 'نموذج على الجهاز';

  @override
  String get translateOnDeviceSub => 'خاص ودون اتصال: يُترجم على هذا الهاتف.';

  @override
  String get translateCloud => 'الذكاء الاصطناعي السحابي';

  @override
  String get translateCloudSub => 'أدق: يُترجم عبر الإنترنت بالذكاء الاصطناعي لـ PDF NOVA.';

  @override
  String get translateHighPrecision => 'دقة عالية';

  @override
  String get translateRegister => 'المجال والأسلوب';

  @override
  String get translateRegisterGeneral => 'عام';

  @override
  String get translateRegisterLegal => 'قانوني وعقود';

  @override
  String get translateRegisterBusiness => 'أعمال رسمي';

  @override
  String get translateRegisterAcademic => 'أكاديمي';

  @override
  String get translateRegisterTechnical => 'تقني';

  @override
  String get translateScope => 'النطاق والإخراج';

  @override
  String translatePagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صفحات محددة', one: 'صفحة واحدة محددة');
    return '$_temp0';
  }

  @override
  String translateAllPagesN(int count) {
    return 'كل الصفحات (1–$count)';
  }

  @override
  String get translateCustomRange => 'نطاق مخصص';

  @override
  String get translateKeepLayout => 'الحفاظ على التخطيط';

  @override
  String get translateBilingual => 'إخراج ثنائي اللغة بعمودين';

  @override
  String get translateBilingualSub => 'يضع ملف PDF المحفوظ كل فقرة بجانب ترجمتها';

  @override
  String get translateLock => 'قفل المصطلحات والكيانات';

  @override
  String get translateLockSub => 'تبقى الرسائل والروابط والمبالغ والمصطلحات أدناه كما هي';

  @override
  String get translateGlossaryHint => 'العلامات والأسماء… (مفصولة بفواصل)';

  @override
  String get translateLivePreview => 'معاينة مباشرة';

  @override
  String get translateSourceParagraph => 'المصدر';

  @override
  String translateWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count كلمة', one: 'كلمة واحدة');
    return '$_temp0';
  }

  @override
  String get translateListenSource => 'استمع إلى الأصل';

  @override
  String get translateListenTranslation => 'استمع إلى الترجمة';

  @override
  String get translatePreviewHint => 'انقر على معاينة لترجمة هذه الصفحة فقط.';

  @override
  String get translateAcrossSub => 'أسئلة عبر عدة مستندات';

  @override
  String get translateAddPdf => 'إضافة PDF';

  @override
  String get translateQueries => 'أسئلة بنقرة واحدة';

  @override
  String translateConflictsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'يقارن الالتزامات والمبالغ والمواعيد عبر $count مستندات', one: 'أضف ملف PDF آخر ثم قارن الالتزامات والمبالغ والمواعيد');
    return '$_temp0';
  }

  @override
  String get aiKeyConflicts => 'لخّص نقاط التعارض بين هذه المستندات';

  @override
  String get extractImagesReady => 'جاهز';

  @override
  String get extractImagesStatFound => 'موجودة';

  @override
  String get extractImagesStatVolume => 'الحجم الكلي';

  @override
  String get extractImagesStatQuality => 'الجودة';

  @override
  String extractImagesAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صور', one: 'صورة واحدة');
    return '$_temp0';
  }

  @override
  String get extractImagesHighRes => 'دقة عالية';

  @override
  String get extractImagesStandardRes => 'قياسية';

  @override
  String get extractImagesLowRes => 'دقة منخفضة';

  @override
  String extractImagesAll(int count) {
    return 'كل الصيغ ($count)';
  }

  @override
  String extractImagesPhotos(int count) {
    return 'صور · JPG ($count)';
  }

  @override
  String extractImagesGraphics(int count) {
    return 'رسومات · PNG ($count)';
  }

  @override
  String extractImagesLarge(int count) {
    return 'كبيرة ≥ 1 ميغابكسل ($count)';
  }

  @override
  String get extractImagesPreviewAll => 'معاينة الكل';

  @override
  String get extractImagesLossless => 'جودة دون فقد';

  @override
  String get extractImagesReencoded => 'مُعاد ترميزه JPG';

  @override
  String get extractImagesAllPng => 'الكل PNG';

  @override
  String get extractImagesAllJpg => 'الكل JPG';

  @override
  String get extractImagesPackaging => 'التجميع';

  @override
  String get extractImagesZip => 'أرشيف ZIP واحد';

  @override
  String get extractImagesZipSub => 'ملف واحد يسهل مشاركته أو إرساله إلى السحابة';

  @override
  String get extractImagesSeparate => 'ملفات صور منفصلة';

  @override
  String get extractImagesSeparateSub => 'تُحفظ كل صورة منفردة في المكتبة ومجلد الحفظ';

  @override
  String get designApplyWatermark => 'تطبيق العلامة المائية';

  @override
  String get designApplyNumbers => 'تطبيق الترقيم';

  @override
  String get designBurnIn => 'دمج وحفظ';

  @override
  String get designPreviewAll => 'معاينة الكل';

  @override
  String get designNotInScope => 'خارج النطاق';

  @override
  String get designThisPage => 'هذه الصفحة';

  @override
  String designPagesThrough(int count) {
    return 'الصفحات 1 إلى $count';
  }

  @override
  String get designStartsAtTwo => 'يبدأ من الصفحة 2';

  @override
  String get designFirstOnlySub => 'صفحة العنوان فقط';

  @override
  String get designRangeExample => 'مثال: 1-4، 8، 12-18';

  @override
  String get designWatermarkType => 'نوع العلامة المائية';

  @override
  String get designTextStamp => 'نص';

  @override
  String get designLogoImage => 'شعار / صورة';

  @override
  String get designScale => 'الحجم والتغطية';

  @override
  String get designWatermarkContent => 'محتوى العلامة المائية';

  @override
  String get designCustom => 'مخصص';

  @override
  String get designAppearance => 'المظهر والهندسة';

  @override
  String get designLiveSynced => 'معاينة مباشرة';

  @override
  String get designPalette => 'اللون';

  @override
  String get designOpacityDensity => 'الشفافية';

  @override
  String get designDiagonal45 => 'قطري (45°)';

  @override
  String get designHorizontal0 => 'أفقي (0°)';

  @override
  String get designTiledMatrix => 'مصفوفة متكررة';

  @override
  String get designUnderlay => 'خلف النص (ضرب)';

  @override
  String get designUnderlaySub => 'يندمج مع الصفحة فيبقى النص أسفله داكنًا ومقروءًا';

  @override
  String get designApplicationScope => 'نطاق التطبيق';

  @override
  String get designVectorTitle => 'نص متجهي وليس بكسلات';

  @override
  String get designVectorBody => 'تُرسم العلامة المائية في PDF كنص فتبقى حادة بأي تكبير أو طباعة. لا يُعدّل المحتوى الأصلي.';

  @override
  String get designLandscape => 'أفقي';

  @override
  String get designPortrait => 'عمودي';

  @override
  String get posMiddleLeft => 'الوسط يسارًا';

  @override
  String get posMiddleRight => 'الوسط يمينًا';

  @override
  String get commonDecrease => 'إنقاص';

  @override
  String get commonIncrease => 'زيادة';

  @override
  String get designActive => 'نشط';

  @override
  String get designReset => 'إعادة ضبط الترقيم';

  @override
  String get designNumberingScope => 'نطاق الترقيم';

  @override
  String get designPositionAlign => 'الموضع والمحاذاة';

  @override
  String get designPositionAlignSub => 'انقر على موضع لتثبيت رقم الصفحة';

  @override
  String get designMarginDistance => 'المسافة من الحافة';

  @override
  String get designMarginTight => '5 مم (ضيق)';

  @override
  String get designMarginStandard => 'قياسي (15 مم)';

  @override
  String get designMarginSpacious => '35 مم (واسع)';

  @override
  String get designFormatStyle => 'التنسيق والنمط';

  @override
  String get designFormatStyleSub => 'نمط الرقم والخط';

  @override
  String get designNumberFormat => 'تنسيق الرقم';

  @override
  String get designRoman => 'I، II، III (روماني)';

  @override
  String get designCustomFormat => 'مخصص: REF-1…';

  @override
  String designCustomFormatHelp(String n, String total) {
    return '$n هو الرقم و$total آخر رقم';
  }

  @override
  String get designStartFrom => 'بدء الترقيم من';

  @override
  String get designStartFromSub => 'يتزايد عبر الصفحات المختارة';

  @override
  String get designFontInter => 'Inter (حديث)';

  @override
  String get designFontTimes => 'Times (رسمي)';

  @override
  String get designFontCourier => 'Courier (أحادي المسافة)';

  @override
  String get designSizePt => 'الحجم (نقطة)';

  @override
  String get designInk => 'لون الحبر والدرجة';

  @override
  String get designLiveSample => 'معاينة الصفحة';

  @override
  String get designNumbersSafeTitle => 'يبقى نصك قابلًا للبحث';

  @override
  String get designNumbersSafe => 'تُضاف الأرقام فوق الصفحة ويبقى النص المتجهي الأصلي كما هو.';

  @override
  String get designExistingNumbers => 'أرقام صفحات أُضيفت باستخدام PDF NOVA';

  @override
  String get designExistingNumbersSub => 'عدّلها أدناه؛ التطبيق يستبدلها.';

  @override
  String get designForeignNumbers => 'يبدو أن هذا الملف مرقّم مسبقًا. تبقى أرقامه كما هي.';

  @override
  String get designChoosePage => 'اختر الصفحة';

  @override
  String get designDragStamp => 'اسحب الختم على الصفحة لوضعه';

  @override
  String get designAuditStamps => 'أختام التدقيق';

  @override
  String get designLetterheadFrame => 'ترويسة وإطار';

  @override
  String designStampsAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String get designStampsStatus => 'الحالة والموافقات';

  @override
  String get designStampsLegal => 'قانوني وأمني';

  @override
  String get designStampsFinancial => 'مالي';

  @override
  String get designStampsCustom => 'مخصص';

  @override
  String get designNewStampTile => 'ختم جديد';

  @override
  String get designStampProperties => 'خصائص الختم';

  @override
  String get designVectorStamp => 'ختم متجهي';

  @override
  String get designDynamicDate => 'تاريخ اليوم';

  @override
  String get designDateIso => 'ISO ‏(2026-10-26)';

  @override
  String get designDateLocal => 'التنسيق المحلي';

  @override
  String get designVerificationId => 'رمز التحقق';

  @override
  String get designVerificationIdHelp => 'يُطبع تحت نص الختم، مثل رقم الملف';

  @override
  String get designInkDensity => 'كثافة الحبر';

  @override
  String get designHandTilt => 'الميل';

  @override
  String get designSnapTo => 'محاذاة إلى';

  @override
  String get letterheadPreset => 'نموذج الترويسة';

  @override
  String get letterheadAppliedAll => 'كل الصفحات';

  @override
  String get letterheadAppliedFirst => 'الصفحة الأولى';

  @override
  String get letterheadHeader => 'ترويسة رسمية';

  @override
  String get letterheadHeaderSub => 'شريط ملون واسم مؤسستك وخط';

  @override
  String get letterheadOrgHint => 'اسم المؤسسة';

  @override
  String get letterheadTaglineHint => 'العنوان أو رقم السجل أو شعار (اختياري)';

  @override
  String get letterheadFrame => 'إطار هندسي';

  @override
  String get letterheadFrameSub => 'حد مزدوج مع علامات في الزوايا';

  @override
  String get letterheadWatermark => 'علامة مائية أمنية قطرية';

  @override
  String get letterheadWatermarkSub => 'يفتح أداة العلامة المائية';

  @override
  String get studyExportDeck => 'تصدير المجموعة (Anki / PDF)';

  @override
  String get studyAiReady => 'الذكاء الاصطناعي جاهز';

  @override
  String get studyPracticeQuiz => 'اختبار تدريبي';

  @override
  String get studySmartNotes => 'ملاحظات ذكية';

  @override
  String studyGenerating(String kind) {
    return 'جارٍ إنشاء $kind…';
  }

  @override
  String get studyNewSet => 'مجموعة جديدة';

  @override
  String get studyStartHint => 'اختر وضعًا ثم انقر إنشاء. كل بطاقة وسؤال يرتبط بصفحته.';

  @override
  String get studyKeyTopics => 'المواضيع الرئيسية';

  @override
  String studyTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count أقسام', one: 'قسم واحد');
    return '$_temp0';
  }

  @override
  String get studyExamTitle => 'محاكاة الامتحان والاختبار';

  @override
  String studyExamSub(String scope) {
    return 'أسئلة من: $scope';
  }

  @override
  String get studyMcq => 'اختيار من متعدد';

  @override
  String studyQuestionsN(int count) {
    return '$count أسئلة';
  }

  @override
  String studyMockTest(int count) {
    return 'إنشاء اختبار من $count أسئلة';
  }

  @override
  String get studyMoreModes => 'كل الأوضاع والنطاق';

  @override
  String get studyProgress => 'التقدم:';

  @override
  String studyCardOf(int n, int total) {
    return 'البطاقة $n من $total';
  }

  @override
  String get studyDeckDone => 'اكتملت المجموعة';

  @override
  String get studyReviewAgainAll => 'مراجعة المجموعة مجددًا';

  @override
  String studyFromPage(int page) {
    return 'من الصفحة $page';
  }

  @override
  String get studyQuestion => 'سؤال';

  @override
  String get studyAnswer => 'إجابة';

  @override
  String get studyHardSub => 'تعود بعد 3 بطاقات';

  @override
  String get studyGoodSub => 'تعود في النهاية';

  @override
  String get studyMasteredSub => 'تخرج من هذه الجلسة';

  @override
  String get convertPng => 'صور PNG';

  @override
  String get convertPngSub => 'دون فقد، صورة لكل صفحة';

  @override
  String get convertJpeg => 'معرض JPEG';

  @override
  String get convertJpegSub => 'صفحات مضغوطة مناسبة للصور';

  @override
  String get convertPlainText => 'نص عادي (.txt)';

  @override
  String convertContinueTo(String target) {
    return 'متابعة: $target';
  }

  @override
  String convertTo(String target) {
    return 'تحويل إلى $target';
  }

  @override
  String convertPdfVersion(String version) {
    return 'PDF $version';
  }

  @override
  String get convertReadable => 'يفتح بشكل صحيح';

  @override
  String get convertChoose => 'اختيار';

  @override
  String get convertChange => 'تغيير';

  @override
  String get convertOnDeviceEngine => '100% على الجهاز';

  @override
  String get convertEditable => 'ناتج قابل للتعديل';

  @override
  String get convertOcrBadge => 'OCR للممسوحات';

  @override
  String get convertImagesSection => 'الصور والرسومات';

  @override
  String get convertRasterize => 'تحويل الصفحات إلى صور';

  @override
  String get convertArchival => 'الأرشفة والنص';

  @override
  String get convertComplianceData => 'الامتثال والبيانات';

  @override
  String convertPagesDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صفحات', one: 'صفحة واحدة');
    return '$_temp0';
  }

  @override
  String get convertEngineConfig => 'إعدادات المحرك';

  @override
  String get convertOcr => 'OCR للصفحات الممسوحة';

  @override
  String get convertOcrSub => 'تُقرأ الصفحات دون طبقة نص على الجهاز لتبقى قابلة للتعديل؛ عند الإيقاف تصبح صورًا';

  @override
  String get convertOnDeviceTitle => 'التحويل على هذا الهاتف';

  @override
  String get repairCritical => 'حرج';

  @override
  String get repairIssueHeader => 'رأس تالف';

  @override
  String get repairIssueEof => 'نهاية مقطوعة';

  @override
  String get repairIssueOpen => 'شجرة الصفحات غير مقروءة';

  @override
  String get repairIssueXref => 'جدول المراجع تالف';

  @override
  String repairChecksPassed(int passed, int total) {
    return '$passed من $total فحوصات سليمة';
  }

  @override
  String get repairViability => 'إمكانية الإصلاح';

  @override
  String repairViabilityPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count صفحات قابلة للاسترداد', one: 'صفحة واحدة قابلة للاسترداد');
    return '$_temp0';
  }

  @override
  String get repairViabilityNone => 'لا شيء لإعادة البناء';

  @override
  String get repairFactVectors => 'يحافظ على المتجهات والصور';

  @override
  String get repairFactText => 'يبقى النص قابلًا للتحديد';

  @override
  String get repairFactImages => 'الصفحات كصور';

  @override
  String get repairFactTextOnly => 'PDF نص عادي';

  @override
  String get repairSalvage => 'قواعد الاسترداد المتقدمة';

  @override
  String get repairFallback => 'الرجوع إلى الصور';

  @override
  String get repairFallbackSub => 'إذا فشلت إعادة البناء تُعاد رسم الصفحات كصور';

  @override
  String get repairStripMeta => 'إزالة البيانات الوصفية التالفة';

  @override
  String get repairStripMetaSub => 'يزيل خصائص المستند التي قد تعطل بعض العارضات';

  @override
  String get repairBookmarks => 'إعادة إنشاء الإشارات المرجعية';

  @override
  String get repairBookmarksSub => 'ينشئ فهرسًا من العناوين الموجودة في النص';

  @override
  String get repairPreview => 'الصفحات القابلة للعرض';

  @override
  String get repairPagesRender => 'عرض على الجهاز';

  @override
  String repairPageRenders(int page) {
    return 'صفحة $page';
  }

  @override
  String get repairLocalShort => 'على هذا الجهاز • لا يُرفع شيء';

  @override
  String get webConvertSave => 'تحويل وحفظ كـ PDF';

  @override
  String get webEngine => 'محرك الطباعة جاهز (على الهاتف)';

  @override
  String get webHttps => 'جلب HTTPS';

  @override
  String get webLoading => 'جارٍ التحميل…';

  @override
  String webLoaded(String seconds) {
    return 'تم التحميل • $seconds ث';
  }

  @override
  String get webHint => 'أدخل أو الصق عنوان ويب';

  @override
  String get webLivePreview => 'معاينة مباشرة';

  @override
  String get webPreviewStale => 'تغيرت الخيارات: انقر معاينة مجددًا';

  @override
  String get webGuides => 'إظهار هوامش الطباعة';

  @override
  String get webGuidesSub => 'يرسم الهوامش على المعاينة فقط';

  @override
  String get webCaptureMode => 'وضع الالتقاط';

  @override
  String get webReader => 'قارئ نظيف';

  @override
  String get webReaderSub => 'المقال فقط دون قوائم أو إعلانات';

  @override
  String get webExact => 'صفحة الويب كما هي';

  @override
  String get webExactSub => 'كما يطبعها الموقع';

  @override
  String get webCleansing => 'التنظيف';

  @override
  String get webBanners => 'إخفاء لافتات ملفات تعريف الارتباط';

  @override
  String get webBannersSub => 'تُخفى في PDF فقط ولا يُقبل شيء نيابة عنك';

  @override
  String get webLight => 'الطباعة بألوان فاتحة';

  @override
  String get webLightSub => 'خلفية بيضاء حتى في المواقع الداكنة';

  @override
  String get webExpand => 'توسيع الأقسام المطوية';

  @override
  String get webExpandSub => 'يفتح الأقسام المطوية لطباعة نصها';

  @override
  String get webIso => 'ISO 216 / US';

  @override
  String get webMarginWidth => 'عرض الهامش';

  @override
  String get webMarginNarrow => 'ضيقة (6 مم)';

  @override
  String get webMarginNormal => 'عادية (13 مم)';

  @override
  String get webMarginNone => 'بلا (0 مم)';

  @override
  String get formsTabFillComplete => 'تعبئة وإكمال';

  @override
  String get formsTabExport => 'تصدير';

  @override
  String get formsFlattenSave => 'تسطيح وحفظ النموذج';

  @override
  String get formsReset => 'مسح إدخالاتي';

  @override
  String get formsProgress => 'تقدم الإكمال';

  @override
  String formsProgressValue(int done, int total, int percent) {
    return '$done / $total حقول ($percent%)';
  }

  @override
  String get formsValid => 'قابل للتعبئة';

  @override
  String formsFilledPending(int filled, int pending) {
    return '$filled معبأة • $pending متبقية';
  }

  @override
  String get formsExportTitle => 'تصدير بيانات النموذج';

  @override
  String get formsExportSub => 'القيم الحالية (بما فيها الإدخالات غير المحفوظة)';

  @override
  String get formsExportCsv => 'جدول (.csv)';

  @override
  String get formsExportCsvSub => 'الحقل والصفحة والقيمة في كل صف';

  @override
  String get formsExportJson => 'ملف بيانات (.json)';

  @override
  String get formsExportJsonSub => 'اسم الحقل ← القيمة لتطبيقات أخرى';

  @override
  String formsRemain(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'يتبقى $count حقول', one: 'يتبقى حقل واحد');
    return '$_temp0';
  }

  @override
  String formsNext(String field) {
    return 'التالي: $field';
  }

  @override
  String get formsJump => 'انتقال';

  @override
  String get formsAutofill => 'ملف التعبئة التلقائية';

  @override
  String get formsOnDevice => 'على هذا الجهاز';

  @override
  String get formsProfileEmpty => 'لا يوجد ملف بعد';

  @override
  String get formsProfileEmptySub => 'احفظ اسمك وبريدك وعنوانك… لتعبئة الحقول المطابقة';

  @override
  String formsProfileMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'يعبئ $count حقول فارغة', one: 'يعبئ حقلًا فارغًا واحدًا', zero: 'لا حقول فارغة مطابقة');
    return '$_temp0';
  }

  @override
  String get formsApply => 'تطبيق';

  @override
  String formsAutofilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تمت تعبئة $count حقول', one: 'تمت تعبئة حقل واحد', zero: 'لا شيء للتعبئة');
    return '$_temp0';
  }

  @override
  String get formsProfileTitle => 'ملف التعبئة التلقائية';

  @override
  String get formsProfileLocal => 'يُخزن على هذا الهاتف فقط. تُعبأ الحقول الفارغة المطابقة فقط.';

  @override
  String get formsProfileFullName => 'الاسم الكامل';

  @override
  String get formsProfileFirst => 'الاسم الأول';

  @override
  String get formsProfileLast => 'اسم العائلة';

  @override
  String get formsProfileEmail => 'البريد الإلكتروني';

  @override
  String get formsProfilePhone => 'الهاتف';

  @override
  String get formsProfileCompany => 'الشركة';

  @override
  String get formsProfileAddress => 'العنوان';

  @override
  String get formsProfileCity => 'المدينة';

  @override
  String get formsProfilePostcode => 'الرمز البريدي';

  @override
  String get formsProfileCountry => 'البلد';

  @override
  String get formsEditable => 'حقل قابل للتعديل';

  @override
  String get formsSelected => 'محدد';

  @override
  String get formsToolbox => 'أدوات إنشاء النماذج';

  @override
  String get formsToolboxSub => 'يفتح المنشئ';

  @override
  String get formsAddText => '+ حقل نصي';

  @override
  String get formsAddCheckbox => '+ مربع اختيار';

  @override
  String get formsAddSignature => '+ سطر توقيع';

  @override
  String get readSleepTimer => 'مؤقت الإيقاف';

  @override
  String get readRemaining => 'هذه الصفحة';

  @override
  String readMinutesShort(int minutes) {
    return '~$minutes د';
  }

  @override
  String get readSyncView => 'عرض النص المتزامن';

  @override
  String get readPageView => 'عرض الصفحة';

  @override
  String get readTapToJump => 'انقر للانتقال';

  @override
  String get readAutoScrollOn => 'التمرير التلقائي: مفعل';

  @override
  String get readAutoScrollOff => 'التمرير التلقائي: متوقف';

  @override
  String readSentenceShort(int n) {
    return 'الجملة $n';
  }

  @override
  String get readDeviceVoice => 'صوت الهاتف، دون اتصال';

  @override
  String get readSpeed => 'سرعة القراءة';

  @override
  String get readPauseBetween => 'التوقف بين الجمل';

  @override
  String get readEnhancements => 'خيارات الاستماع';

  @override
  String get readKeepAwake => 'إبقاء الشاشة مضاءة';

  @override
  String get readKeepAwakeSub => 'لا يُقفل الهاتف أثناء القراءة';

  @override
  String get readSkipMargins => 'تخطي الرؤوس والتذييلات';

  @override
  String get readSkipMarginsSub => 'لا تُقرأ أرقام الصفحات والأسطر القصيرة في أعلى الصفحة أو أسفلها';

  @override
  String get readAutoScroll => 'متابعة القراءة';

  @override
  String get readAutoScrollSub => 'يُبقي الجملة المقروءة ظاهرة';

  @override
  String hfApplyTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تطبيق على $count صفحات', one: 'تطبيق على صفحة واحدة', zero: 'تطبيق');
    return '$_temp0';
  }

  @override
  String get hfReset => 'إعادة ضبط';

  @override
  String hfPreviewing(int page, int total) {
    return 'معاينة الصفحة $page من $total';
  }

  @override
  String hfPg(int page) {
    return 'ص $page';
  }

  @override
  String get hfLiveRender => 'عرض مباشر';

  @override
  String get hfMirrorsCaption => 'تظهر التغييرات فورًا على كل الصفحات المحددة';

  @override
  String get hfHeaderSetup => 'إعداد الرأس';

  @override
  String get hfFooterSetup => 'إعداد التذييل';

  @override
  String get hfTokensRules => 'الرموز والقواعد';

  @override
  String get hfHeaderSlots => 'رأس من 3 مناطق';

  @override
  String get hfFooterSlots => 'تذييل من 3 مناطق';

  @override
  String get hfSlotsSub => 'نص وقيم ديناميكية من اليسار إلى اليمين';

  @override
  String get hfAutoAlign => 'محاذاة تلقائية';

  @override
  String get hfLeftSlot => 'المنطقة اليسرى';

  @override
  String get hfCenterSlot => 'المنطقة الوسطى';

  @override
  String get hfRightSlot => 'المنطقة اليمنى';

  @override
  String get hfBlankSlot => 'لا شيء في هذه المنطقة';

  @override
  String hfValue(String value) {
    return 'القيمة: $value';
  }

  @override
  String get hfDynamic => 'ديناميكي';

  @override
  String get hfLocalized => 'محلي';

  @override
  String get hfTypography => 'الخط والتنسيق';

  @override
  String get hfTypographySub => 'الخط والحجم والسماكة والخط الفاصل';

  @override
  String get hfTypeSize => 'حجم الخط';

  @override
  String get hfWeight => 'السماكة';

  @override
  String get hfRegular => 'عادي';

  @override
  String get hfInk => 'لون الحبر';

  @override
  String get hfTopMargin => 'الهامش العلوي';

  @override
  String get hfBottomMargin => 'الهامش السفلي';

  @override
  String get hfTokens => 'القيم الديناميكية';

  @override
  String get hfTokensSub => 'انقر لإضافتها إلى منطقة النص المحددة';

  @override
  String get hfTokensHint => 'تُحسب القيم لكل صفحة عند حفظ الملف.';

  @override
  String hfDateFormatSub(String date) {
    return 'يُستخدم في منطقة التاريخ و$date';
  }

  @override
  String get hfScopeTitle => 'نطاق الصفحات والاستثناءات';

  @override
  String get hfScopeSub => 'أين تُضاف الرؤوس والتذييلات';

  @override
  String get hfAllPagesSub => 'عند الإيقاف: اختر نطاقًا';

  @override
  String get hfEffectiveScope => 'النطاق الفعلي:';

  @override
  String hfScopePages(String pages, int count) {
    return 'الصفحات $pages ($count إجمالًا)';
  }

  @override
  String get hfScopeNone => 'لا صفحات';

  @override
  String get ocrRun => 'تشغيل OCR على الجهاز';

  @override
  String ocrTestPage(int page) {
    return 'اختبار الصفحة $page';
  }

  @override
  String get ocrHasTextLayer => 'توجد طبقة نص';

  @override
  String get ocrScanDetected => 'صفحة ممسوحة (دون نص)';

  @override
  String get ocrOnDeviceEngine => 'محرك على الجهاز 100%';

  @override
  String get ocrNoUpload => 'لا يُرفع شيء: يتم التعرف على هذا الهاتف';

  @override
  String get ocrProfile => 'ملف التعرف';

  @override
  String get ocrAccuracy => 'أعلى دقة';

  @override
  String get ocrAccuracySub => 'قراءة بدقة 400 نقطة: خط صغير وجداول كثيفة؛ أبطأ';

  @override
  String get ocrBalanced => 'متوازن';

  @override
  String get ocrBalancedSub => '300 نقطة: الخيار الأفضل لمعظم المستندات';

  @override
  String get ocrSpeed => 'مسودة سريعة';

  @override
  String get ocrSpeedSub => '200 نقطة: نص بسيط وخط كبير؛ الأسرع';

  @override
  String get ocrEnhance => 'تنظيف التباين';

  @override
  String get ocrEnhanceSub => 'يحوّل الممسوحات الباهتة أو الملونة إلى رمادي ويقوي تباينها قبل القراءة';

  @override
  String get ocrTextLayer => 'طبقة النص التفاعلية';

  @override
  String ocrConfidence(int percent) {
    return 'ثقة $percent%';
  }

  @override
  String get ocrTestHint => 'انقر «اختبار الصفحة» لترى ما يقرؤه المحرك قبل معالجة المستند كله.';

  @override
  String get ocrCopyAll => 'نسخ الكل';

  @override
  String get ocrRawScan => 'الصفحة الأصلية';

  @override
  String get ocrExtracted => 'النص المستخرج';

  @override
  String get ocrNothingRead => 'لم يُتعرف على نص في هذه الصفحة.';

  @override
  String get ocrOutput => 'الناتج';

  @override
  String get ocrEmbedLayer => 'تضمين طبقة نص غير مرئية';

  @override
  String get ocrExtractTxt => 'استخراج نص عادي (.txt)';

  @override
  String get ocrCopyToo => 'نسخ النص إلى الحافظة أيضًا';

  @override
  String p2iConvertTo(String format, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تحويل إلى $format ($count صفحات)', one: 'تحويل إلى $format (صفحة واحدة)');
    return '$_temp0';
  }

  @override
  String get p2iOnDevice => 'المعالجة على هذا الجهاز • لا يُرفع شيء';

  @override
  String get p2iReady => 'جاهز للعرض';

  @override
  String get p2iReplace => 'استبدال الملف';

  @override
  String get p2iInspect => 'فحص سريع';

  @override
  String get p2iPngTitle => 'PNG (دون فقد)';

  @override
  String get p2iResolutionSub => 'الوضوح والحجم';

  @override
  String get p2iArchival => 'أرشيفي';

  @override
  String get p2iArchivalSub => 'أقصى تفاصيل؛ ملفات كبيرة جدًا';

  @override
  String get p2iFidelity => 'جودة JPG';

  @override
  String get p2iSmaller => 'ملفات أصغر';

  @override
  String get p2iSharper => 'أوضح';

  @override
  String get p2iColor => 'ملف الألوان';

  @override
  String get p2iGrayscale => 'تدرج رمادي';

  @override
  String get p2iZip => 'تجميع في ملف ‎.zip واحد';

  @override
  String get p2iZipSub => 'ملف واحد بدل صورة لكل صفحة، سهل الإرسال';

  @override
  String get p2iAssetsOnly => 'استخراج الصور المضمنة فقط';

  @override
  String get p2iAssetsOnlySub => 'الصور والشعارات داخل الملف لا الصفحات كاملة';

  @override
  String p2iSelectAll(int count) {
    return 'تحديد الكل ($count)';
  }

  @override
  String p2iSelectedN(int count) {
    return 'الصفحات المحددة ($count)';
  }

  @override
  String p2iShowAll(int count) {
    return 'إظهار كل الصفحات الـ $count';
  }

  @override
  String readingMinutesLeft(int minutes) {
    return 'يتبقى ~$minutes د';
  }

  @override
  String get readingCleanReflow => 'نص منساب';

  @override
  String get readingOriginalPage => 'الصفحة الأصلية';

  @override
  String get readingMargins => 'الهوامش';

  @override
  String readingPg(int page, int total) {
    return 'ص $page / $total';
  }

  @override
  String get studyCrossQa => 'أسئلة عبر المستندات';

  @override
  String get studyComparative => 'مقارنة';

  @override
  String get studyExamQuiz => 'اختبار امتحان';

  @override
  String get studyBundle => 'مجموعة الدراسة النشطة';

  @override
  String studyDocLabel(String label) {
    return 'مستند $label';
  }

  @override
  String studyIndexed(int percent) {
    return 'نص $percent%';
  }

  @override
  String studyBundleReady(int count) {
    return 'قُرئ على هذا الجهاز: $count مقطعًا جاهزًا للاستشهاد';
  }

  @override
  String get zoomHint => 'باعد بإصبعين للتكبير';

  @override
  String get moreBelow => 'خيارات أخرى بالأسفل';

  @override
  String get savedOk => 'تم الحفظ بنجاح';

  @override
  String get viewFile => 'عرض الملف';

  @override
  String get unsavedTitle => 'تغييرات غير محفوظة';

  @override
  String get unsavedBody => 'هل تريد حفظ تغييراتك قبل المغادرة؟ عند التجاهل يبقى المستند الأصلي كما هو.';

  @override
  String get unsavedSave => 'حفظ ومتابعة';

  @override
  String get unsavedDiscard => 'تجاهل التغييرات';

  @override
  String get searchRecent => 'عمليات البحث الأخيرة';

  @override
  String get searchClearHistory => 'مسح السجل';

  @override
  String searchRemoveItem(String item) {
    return 'إزالة $item من السجل';
  }

  @override
  String get vaultTitle => 'مزامنة خزنة PDF NOVA';

  @override
  String get vaultOff => 'متوقفة';

  @override
  String get vaultUpToDate => 'محدّثة';

  @override
  String get vaultSyncing => 'جارٍ المزامنة…';

  @override
  String get vaultOffline => 'غير متصل';

  @override
  String get vaultFailed => 'فشلت المزامنة';

  @override
  String get vaultRemoved => 'أُزيل من الخزنة';

  @override
  String vaultLastSync(String time) {
    return 'آخر مزامنة $time';
  }

  @override
  String get vaultNever => 'لم تتم المزامنة بعد';

  @override
  String vaultProgress(String done, String total) {
    return '$done من $total';
  }

  @override
  String vaultPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count تغييرات بانتظار الرفع', one: 'تغيير واحد بانتظار الرفع');
    return '$_temp0';
  }

  @override
  String vaultConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count مستندات عُدّلت على جهازين: احتُفظ بالنسختين', one: 'مستند واحد عُدّل على جهازين: احتُفظ بالنسختين');
    return '$_temp0';
  }

  @override
  String get vaultWhat1 => 'يُبقي مستنداتك وأسماءها ومجلداتها ووسومها متطابقة على كل هواتفك وأجهزتك اللوحية.';

  @override
  String get vaultWhat2 => 'يُشفَّر كل شيء على هذا الجهاز (AES-256-GCM) قبل رفعه. لا يخزّن الخادم إلا بيانات مشفّرة.';

  @override
  String get vaultWhat3 => 'رمز الخزنة هو المفتاح: لا يستطيع PDF NOVA قراءة مستنداتك ولا استعادة رمز مفقود.';

  @override
  String get vaultDeviceName => 'اسم هذا الجهاز';

  @override
  String get vaultDeviceNameDefault => 'هاتفي';

  @override
  String get vaultCreate => 'إنشاء خزنة على هذا الجهاز';

  @override
  String get vaultConnect => 'الاتصال بخزنة موجودة';

  @override
  String get vaultCodeLabel => 'رمز الخزنة';

  @override
  String get vaultCodeHint => 'الصق أو اكتب الرمز الظاهر على جهازك الآخر';

  @override
  String get vaultCodeInvalid => 'هذا الرمز ناقص أو فيه خطأ في الكتابة.';

  @override
  String get vaultCodeWrong => 'لا توجد خزنة تطابق هذا الرمز.';

  @override
  String get vaultConnectAction => 'اتصال';

  @override
  String get vaultCodeTitle => 'رمز خزنتك';

  @override
  String get vaultCodeBody => 'أدخل هذا الرمز على جهازك الآخر لربطه. احفظه في مكان آمن: يستطيع أي شخص يملكه فتح خزنتك، ولا يمكن استعادته إن فقدته.';

  @override
  String get vaultCodeSaved => 'لقد حفظت رمز الخزنة';

  @override
  String get vaultCopyCode => 'نسخ الرمز';

  @override
  String get vaultShowCode => 'إظهار رمز الخزنة';

  @override
  String get vaultSyncNow => 'مزامنة الآن';

  @override
  String vaultUsage(int count, String size, String max) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count مستند', many: '$count مستندًا', few: '$count مستندات', two: 'مستندان', one: 'مستند واحد', zero: 'لا مستندات');
    return '$_temp0 · $size مستخدمة من $max';
  }

  @override
  String get vaultDevices => 'الأجهزة';

  @override
  String get vaultThisDevice => 'هذا الجهاز';

  @override
  String vaultLastSeen(String time) {
    return 'آخر ظهور $time';
  }

  @override
  String get vaultRemoveDevice => 'إزالة الجهاز';

  @override
  String vaultRemoveDeviceBody(String name) {
    return 'يتوقف $name عن المزامنة. تبقى مستنداته عليه.';
  }

  @override
  String get vaultTurnOff => 'إيقاف على هذا الجهاز';

  @override
  String get vaultTurnOffBody => 'يغادر هذا الجهاز الخزنة. تبقى مستنداتك على هذا الهاتف وفي الخزنة.';

  @override
  String get vaultDelete => 'حذف الخزنة من الخادم';

  @override
  String get vaultDeleteBody => 'يُحذف كل ما في الخزنة وتتوقف كل الأجهزة عن المزامنة. تبقى المستندات على أجهزتك.';

  @override
  String get vaultConflictNote => 'المستند الذي يُعدَّل على جهازين قبل مزامنتهما يُحتفظ به مرتين: لا يُستبدل شيء.';

  @override
  String get vaultNotAvailable => 'تحتاج مزامنة الخزنة إلى خادم PDF NOVA غير المتوفر في هذا الإصدار.';

  @override
  String get vaultRemovedBody => 'أُزيل هذا الجهاز من الخزنة من جهاز آخر. أعد إعداده للمزامنة.';

  @override
  String get vaultSetUpAgain => 'إعادة الإعداد';

  @override
  String get vaultErrorFull => 'الخزنة ممتلئة.';

  @override
  String get vaultSetupTitle => 'إعداد مزامنة الخزنة';

  @override
  String get infoWhat => 'ما الذي يفعله';

  @override
  String get infoStatus => 'الحالة الحالية';

  @override
  String get infoRequired => 'ما المطلوب';

  @override
  String get cloudAiWhat1 => 'ملخصات وإجابات وترجمة ومساعدة في الدراسة بالذكاء الاصطناعي.';

  @override
  String get cloudAiWhat2 => 'يُرسل النص اللازم لطلبك فقط بعد موافقتك. لا يُحتفظ بشيء على الخادم.';

  @override
  String get cloudAiReady => 'جاهز: المعالجة السحابية مفعّلة.';

  @override
  String get cloudAiOfflineOn => 'متوقف مؤقتًا: الوضع دون اتصال مفعّل، لا يُرسل شيء.';

  @override
  String get cloudAiMissing => 'غير متاح في هذا الإصدار: لا يوجد خادم PDF NOVA مُعدّ.';

  @override
  String get cloudAiNeeds => 'اتصال بالإنترنت وتفعيل المعالجة السحابية (إيقاف الوضع دون اتصال).';

  @override
  String get toolCertSign => 'التوقيع بالشهادة';

  @override
  String get toolCertSignSub => 'وقّع بشهادتك ‎.p12 / .pfx';

  @override
  String certCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count شهادات', one: 'شهادة واحدة', zero: 'غير مُعد');
    return '$_temp0';
  }

  @override
  String get certImport => 'استيراد شهادة (‎.p12 / .pfx)';

  @override
  String get certPassword => 'كلمة مرور الشهادة';

  @override
  String get certPasswordWrong => 'كلمة مرور خاطئة، أو أن هذا الملف ليس شهادة.';

  @override
  String certIssuedTo(String name) {
    return 'صادرة لـ $name';
  }

  @override
  String certIssuedBy(String name) {
    return 'صادرة عن $name';
  }

  @override
  String certValidRange(String from, String to) {
    return 'صالحة من $from إلى $to';
  }

  @override
  String get certExpired => 'منتهية الصلاحية';

  @override
  String get certDelete => 'حذف الشهادة';

  @override
  String get certDeleteBody => 'تُزال الشهادة من PDF NOVA. تحتفظ ملفات PDF الموقّعة بتوقيعها.';

  @override
  String get certSignAction => 'التوقيع بالشهادة';

  @override
  String get certReason => 'السبب (اختياري)';

  @override
  String get certLocation => 'المكان (اختياري)';

  @override
  String get certVisible => 'إظهار مربع توقيع في الصفحة الأخيرة';

  @override
  String get certChoose => 'الشهادة';

  @override
  String certSignedBy(String name) {
    return 'موقّع رقميًا بواسطة $name';
  }

  @override
  String get certWhat1 => 'يثبت من وقّع ملف PDF ويُظهر إن عُدّل بعد ذلك (PAdES/CAdES، SHA-256).';

  @override
  String get certWhat2 => 'يختلف عن توقيع PDF الذي يضع صورة لتوقيعك على الصفحة.';

  @override
  String get certNeeds => 'ملف شهادة (‎.p12 أو ‎.pfx) من مؤسستك أو من جهة تصديق، وكلمة مروره. تُطلب كلمة المرور عند كل توقيع ولا تُحفظ أبدًا.';

  @override
  String get certStoredHere => 'تبقى الشهادات المستوردة في التخزين الخاص بـ PDF NOVA على هذا الجهاز.';

  @override
  String get certNoneYet => 'لم تُستورد أي شهادة بعد.';

  @override
  String get translateEngineDevice => 'الترجمة على الجهاز جاهزة';

  @override
  String get translateStaysHere => 'يبقى على هذا الهاتف';

  @override
  String translateModelReady(String language) {
    return '$language: النموذج جاهز';
  }

  @override
  String translateModelMissing(String language) {
    return '$language: النموذج غير منزّل (نحو 30 م.ب)';
  }

  @override
  String get translateDownloadModels => 'تنزيل النماذج';

  @override
  String translateDownloading(String language) {
    return 'جارٍ تنزيل نموذج $language…';
  }

  @override
  String get translateManageModels => 'إدارة نماذج اللغات';

  @override
  String get translateModelsBody => 'حجم كل نموذج نحو 30 م.ب. تُعاد استخدام النماذج المنزّلة وتعمل دون إنترنت. الإنجليزية مدمجة.';

  @override
  String get translateModelDownloaded => 'منزّل';

  @override
  String get translateModelNotDownloaded => 'غير منزّل';

  @override
  String get translateModelBuiltIn => 'مدمج';

  @override
  String get translateModelFailed => 'تعذّر تنزيل النموذج. تحقّق من اتصالك وحاول مجددًا.';

  @override
  String get translateSourceAuto => 'كشف تلقائي';

  @override
  String get translateSourceLanguage => 'لغة المصدر';

  @override
  String get translateCloudOnly => 'الذكاء السحابي فقط';

  @override
  String get translateNeedSource => 'اختر لغة المصدر: النص قصير جدًا لاكتشافها.';

  @override
  String translateDeviceProgress(int done, int total) {
    return 'جارٍ الترجمة على هذا الهاتف… $done/$total';
  }

  @override
  String get readExportMp3 => 'تصدير بصيغة MP3';

  @override
  String get readExportTitle => 'حفظ كملف صوتي';

  @override
  String get readExportBody => 'تُقرأ الصفحات بالصوت والسرعة اللذين اخترتهما وتُحفظ بصيغة MP3 يمكن تشغيلها في أي مكان. كل شيء يتم على هذا الهاتف.';

  @override
  String get readExportThisPage => 'هذه الصفحة';

  @override
  String get readExportAll => 'كل الصفحات';

  @override
  String get readExportRange => 'نطاق صفحات';

  @override
  String get readExportGenerate => 'إنشاء MP3';

  @override
  String readExportReading(int done, int total) {
    return 'جارٍ قراءة النص… $done/$total';
  }

  @override
  String readExportProgress(int done, int total) {
    return 'جارٍ إنشاء الصوت… الجزء $done من $total';
  }

  @override
  String readExportReady(String duration, String size) {
    return 'ملف MP3 جاهز · $duration · $size';
  }

  @override
  String get readExportSave => 'حفظ MP3';

  @override
  String get readExportNoText => 'لا يوجد نص مقروء في هذه الصفحات.';

  @override
  String get readExportFailed => 'تعذّر إنشاء الصوت بمحرك الصوت في هذا الهاتف.';

  @override
  String get readPreviewPlay => 'تشغيل المعاينة';

  @override
  String get readPreviewPause => 'إيقاف المعاينة مؤقتًا';

  @override
  String get readingFontFamily => 'نوع الخط';

  @override
  String get readingDyslexic => 'عُسر القراءة';

  @override
  String get readingSize => 'الحجم';

  @override
  String get readingLeading => 'تباعد الأسطر';

  @override
  String readingMinShort(int minutes) {
    return '$minutes د';
  }

  @override
  String get readingNotes => 'ملاحظات';

  @override
  String readingNoteFor(int page) {
    return 'ملاحظة للصفحة $page';
  }

  @override
  String get readingNoteHint => 'اكتب ملاحظة…';

  @override
  String get readingNoNotes => 'لا توجد ملاحظات بعد. تُحفظ كل ملاحظة مع صفحتها.';

  @override
  String get readingSaveNote => 'حفظ الملاحظة';

  @override
  String get readingToc => 'جدول المحتويات';

  @override
  String get readingNightToggle => 'القراءة الليلية';

  @override
  String get readingBackToReading => 'العودة إلى وضع القراءة';

  @override
  String get readExportNote => 'قد يستغرق إنشاء الصوت نحو دقيقة للمستندات الطويلة.';

  @override
  String readExportSections(int done, int total) {
    return 'جارٍ إنشاء الصوت… $done / $total أقسام';
  }

  @override
  String readExportEtaSec(int seconds) {
    return 'الوقت المقدّر: ~$seconds ث';
  }

  @override
  String readExportEtaMin(int minutes) {
    return 'الوقت المقدّر: ~$minutes د';
  }

  @override
  String get readVoiceAuto => 'النظام (تلقائي)';

  @override
  String get readVoiceFemale => 'أنثى';

  @override
  String get readVoiceMale => 'ذكر';

  @override
  String homeCtaTitle(int count) {
    return 'استكشف أكثر من $count أداة PDF';
  }

  @override
  String get homeCtaBody => 'كل ما تحتاجه لمستنداتك: تعديل وتحويل وتوقيع والمزيد.';

  @override
  String get homeCtaExplore => 'استكشاف الأدوات';

  @override
  String get homeCtaUpgrade => 'الترقية إلى Pro';

  @override
  String get scanQualityTitle => 'إعادة التقاط هذه الصفحة؟';

  @override
  String get scanQualityBlurry => 'تبدو ضبابية';

  @override
  String get scanQualityDark => 'داكنة جدًا';

  @override
  String get scanQualityBright => 'ساطعة جدًا';

  @override
  String get scanQualityCutOff => 'أحد الأركان مقطوع';

  @override
  String get scanQualityPerspective => 'زاوية حادة جدًا';

  @override
  String get scanQualityLowConfidence => 'الأركان غير مؤكدة';

  @override
  String get scanQualityBorder => 'قد يشمل الإطار سطح المكتب';

  @override
  String get scanAlignPage => 'حاذِ الصفحة';

  @override
  String editFontDetected(String family, String style, String size) {
    return 'المكتشف: $family · $style · $size نقطة';
  }

  @override
  String get editFontRegular => 'عادي';

  @override
  String get editFontLight => 'خفيف';

  @override
  String get editFontThin => 'رفيع';

  @override
  String get editFontExtraLight => 'خفيف جدًا';

  @override
  String get editFontMedium => 'متوسط';

  @override
  String get editFontSemiBold => 'شبه عريض';

  @override
  String get editFontExtraBold => 'عريض جدًا';

  @override
  String get editFontBlack => 'أسود';

  @override
  String editFontSameFamily(String family) {
    return 'العائلة نفسها: $family (خط كامل)';
  }

  @override
  String get editFontOriginal => 'الخط الأصلي';

  @override
  String editFontMetric(String family) {
    return 'متوافق في المقاسات: $family';
  }

  @override
  String editFontSubstitute(String family) {
    return 'بديل: $family (الأقرب)';
  }

  @override
  String get editFontFailed => 'لا يوجد خط متاح يمكنه كتابة هذا النص، لذا يبقى الأصل.';

  @override
  String get editTextLonger => 'أطول من الأصل:';

  @override
  String get editFitSize => 'ملاءمة الحجم';

  @override
  String get editFitExpand => 'توسيع';

  @override
  String get editFitWrap => 'التفاف';

  @override
  String get editResetStyle => 'استعادة الأصل';

  @override
  String get accentCrimson => 'أحمر PDF NOVA';

  @override
  String get ocrEditNoTextTitle => 'لم يُكتشف نص قابل للتعديل';

  @override
  String get ocrEditNoTextBody => 'تبدو هذه الصفحة مسحًا ضوئيًا أو صورة. يمكن للتعرّف الضوئي تحويل كلماتها إلى أسطر قابلة للتعديل، ويبقى الأصل تحتها.';

  @override
  String get ocrEditAction => 'اجعل النص قابلًا للتعديل بالتعرّف الضوئي';

  @override
  String get ocrEditRerun => 'إعادة التعرّف الضوئي على النص';

  @override
  String get ocrEditSheetTitle => 'اجعل النص قابلًا للتعديل';

  @override
  String get ocrEditSheetBody => 'يُتعرَّف على النص على هذا الجهاز. يبقى المسح الضوئي تحته، ولا يتغير شيء في ملفك حتى تحفظ.';

  @override
  String get ocrEditLanguage => 'اللغة';

  @override
  String get ocrEditPages => 'الصفحات';

  @override
  String get ocrEditScopeCurrent => 'الصفحة الحالية';

  @override
  String get ocrEditScopeSelected => 'صفحات محددة';

  @override
  String get ocrEditScopeAll => 'المستند كاملًا';

  @override
  String get ocrEditStart => 'التعرّف على النص';

  @override
  String ocrEditProgress(int page, int total) {
    return 'جارٍ التعرّف على النص · الصفحة $page / $total';
  }

  @override
  String ocrEditDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'أصبح $count من الأسطر قابلًا للتعديل. انقر على سطر لتعديله.', one: 'أصبح سطر واحد قابلًا للتعديل. انقر عليه لتعديله.');
    return '$_temp0';
  }

  @override
  String get ocrEditNone => 'لم يُعثر على نص في هذه الصفحات.';

  @override
  String get ocrEditCancelled => 'أُلغي التعرّف. لم يتغير شيء.';

  @override
  String get ocrEditHint => 'نص مُتعرَّف عليه: انقر على سطر لتعديله أو اسحبه لنقله.';

  @override
  String get ocrEditRecognized => 'مُتعرَّف عليه بالتعرّف الضوئي · النمط مُقدَّر من المسح';

  @override
  String get ocrEditBody => 'يبقى المسح الضوئي تحته: يُغطّى هذا السطر بلون يطابق الورق ويُكتب نصك فوقه.';

  @override
  String get cloudConnecting => 'جارٍ الاتصال…';

  @override
  String cloudConnectedAs(String account) {
    return 'متصل · $account';
  }

  @override
  String get cloudSyncing => 'جارٍ المزامنة…';

  @override
  String get cloudAuthExpired => 'انتهت صلاحية المصادقة';

  @override
  String get cloudReconnect => 'إعادة الاتصال';

  @override
  String get cloudFailed => 'فشل الاتصال';

  @override
  String get cloudOffline => 'غير متصل';

  @override
  String get cloudDisconnect => 'قطع الاتصال';

  @override
  String cloudDisconnectTitle(String drive) {
    return 'قطع الاتصال بـ $drive؟';
  }

  @override
  String get cloudDisconnectBody => 'يزيل PDF NOVA وصوله إلى هذا الحساب على هذا الجهاز. تبقى الملفات الموجودة في مكتبتك.';

  @override
  String cloudDisconnected(String drive) {
    return 'تم قطع الاتصال بـ $drive';
  }

  @override
  String get cloudBrowse => 'تصفّح';

  @override
  String get cloudUploadFromLibrary => 'رفع ملف';

  @override
  String get cloudFromDrive => 'من التخزين السحابي';

  @override
  String get cloudSaveTo => 'حفظ في التخزين السحابي';

  @override
  String get cloudPickDrive => 'اختر خدمة تخزين';

  @override
  String get cloudNoDrives => 'لم يُتصل بأي تخزين سحابي بعد.';

  @override
  String cloudSearchHint(String drive) {
    return 'ابحث في $drive';
  }

  @override
  String get cloudSupportedOnly => 'PDF وOffice والصور فقط';

  @override
  String get cloudEmptyFolder => 'لا يوجد شيء هنا';

  @override
  String get cloudEmptyFolderBody => 'لا يحتوي هذا المجلد على ملفات يمكن لـ PDF NOVA فتحها.';

  @override
  String cloudDownloading(String name) {
    return 'جارٍ تنزيل $name';
  }

  @override
  String cloudUploading(String name) {
    return 'جارٍ رفع $name';
  }

  @override
  String cloudImported(String name) {
    return 'أُضيف $name إلى مكتبتك';
  }

  @override
  String get cloudSaveHere => 'احفظ هنا';

  @override
  String get cloudPickLibrary => 'افتح مكتبة مستندات للحفظ فيها';

  @override
  String cloudSavedTo(String drive) {
    return 'تم الحفظ في $drive';
  }

  @override
  String cloudConflictTitle(String name) {
    return '«$name» موجود بالفعل';
  }

  @override
  String get cloudConflictBody => 'يوجد ملف بهذا الاسم في هذا المجلد بالفعل.';

  @override
  String get cloudKeepBoth => 'الاحتفاظ بالاثنين';

  @override
  String get cloudReplace => 'استبدال';

  @override
  String get cloudRootFiles => 'ملفاتي';

  @override
  String get cloudRootSites => 'المواقع';

  @override
  String get cloudLoadMore => 'تحميل المزيد';

  @override
  String get cloudCancelled => 'أُلغي. لم يتغير شيء.';

  @override
  String get cloudErrAuth => 'انتهت صلاحية تسجيل دخولك. أعد الاتصال للمتابعة.';

  @override
  String get cloudErrOffline => 'أنت غير متصل أو وضع عدم الاتصال مفعّل. لم يُرسَل شيء.';

  @override
  String get cloudErrRate => 'الخدمة مشغولة. حاول مرة أخرى بعد قليل.';

  @override
  String get cloudErrNotFound => 'لم يعد هذا العنصر موجودًا في التخزين.';

  @override
  String get cloudErrScope => 'لا يملك PDF NOVA إذنًا لذلك. أعد الاتصال واسمح بالوصول.';

  @override
  String get cloudErrUnknown => 'حدث خطأ في التخزين السحابي. حاول مرة أخرى.';

  @override
  String get accountTitle => 'حساب PDF NOVA';

  @override
  String get accountOptionalBody => 'اختياري. تعمل كل الأدوات المحلية دون حساب. سجّل الدخول للاحتفاظ بـ Pro وتفضيلاتك على أجهزتك.';

  @override
  String get accountSignIn => 'تسجيل الدخول';

  @override
  String get accountCreate => 'إنشاء حساب';

  @override
  String get accountContinueWithout => 'المتابعة دون حساب';

  @override
  String get accountConfigRequired => 'الإعداد مطلوب';

  @override
  String get accountConfigRequiredBody => 'الحسابات غير مُعدّة في هذا الإصدار من PDF NOVA. تواصل كل الأدوات المحلية العمل دون حساب.';

  @override
  String get accountProfile => 'الملف الشخصي';

  @override
  String get accountEmailUnverified => 'البريد الإلكتروني غير موثَّق';

  @override
  String get accountResendVerification => 'إعادة إرسال رسالة التحقق';

  @override
  String get accountVerificationSent => 'تم إرسال رسالة التحقق';

  @override
  String get accountSubscription => 'الاشتراك';

  @override
  String get accountPlanPro => 'PDF NOVA Pro';

  @override
  String get accountPlanFree => 'الخطة المجانية';

  @override
  String get accountProFromAccount => 'تمت استعادة Pro من حسابك';

  @override
  String get accountManage => 'إدارة';

  @override
  String get accountCloudDrives => 'خدمات التخزين السحابي المتصلة';

  @override
  String get accountSync => 'المزامنة';

  @override
  String get accountSyncBody => 'مزامنة الخزنة مشفّرة من طرف إلى طرف';

  @override
  String get accountSecurity => 'الأمان';

  @override
  String get accountSignOut => 'تسجيل الخروج';

  @override
  String get accountSignedOut => 'تم تسجيل الخروج. تواصل الأدوات المحلية العمل.';

  @override
  String get accountEmail => 'البريد الإلكتروني';

  @override
  String get accountPassword => 'كلمة المرور';

  @override
  String get accountName => 'الاسم (اختياري)';

  @override
  String get accountShowPassword => 'إظهار كلمة المرور';

  @override
  String get accountForgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String accountResetSent(String email) {
    return 'إذا كان هناك حساب لـ $email فسيصلك رابط إعادة التعيين.';
  }

  @override
  String get accountOr => 'أو';

  @override
  String get accountContinueGoogle => 'المتابعة باستخدام Google';

  @override
  String get accountContinueMicrosoft => 'المتابعة باستخدام Microsoft';

  @override
  String get accountNoAccount => 'ليس لديك حساب؟ أنشئ واحدًا';

  @override
  String get accountHaveAccount => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get accountCreated => 'تم إنشاء الحساب. تحقق من بريدك الوارد لتوثيق بريدك الإلكتروني.';

  @override
  String get accountPasswordRule => '8 أحرف على الأقل';

  @override
  String get accountEmailInvalidField => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get accountErrWrongPassword => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get accountErrEmailInUse => 'يوجد حساب بالفعل لهذا البريد الإلكتروني.';

  @override
  String get accountErrWeakPassword => 'كلمة المرور هذه ضعيفة جدًا. استخدم 8 أحرف على الأقل.';

  @override
  String get accountErrInvalidEmail => 'عنوان البريد الإلكتروني هذا غير صالح.';

  @override
  String get accountErrNetwork => 'لا يوجد اتصال. تحقق من الشبكة وحاول مرة أخرى.';

  @override
  String get accountErrCancelled => 'أُلغي تسجيل الدخول.';

  @override
  String get accountErrExpired => 'انتهت صلاحية المصادقة. سجّل الدخول مجددًا للمتابعة.';

  @override
  String get accountErrNotEnabled => 'غير مفعّل لهذا التطبيق.';

  @override
  String get accountErrDifferentProvider => 'يستخدم هذا البريد الإلكتروني طريقة تسجيل دخول أخرى. سجّل الدخول بها أولًا.';

  @override
  String get accountErrTooMany => 'محاولات كثيرة جدًا. حاول لاحقًا.';

  @override
  String get accountErrUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get accountChangePassword => 'تغيير كلمة المرور';

  @override
  String get accountChangePasswordBody => 'يسجّل خروجك أيضًا من أجهزتك الأخرى.';

  @override
  String get accountCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get accountNewPassword => 'كلمة المرور الجديدة';

  @override
  String get accountPasswordChanged => 'تم تغيير كلمة المرور';

  @override
  String get accountSendReset => 'إرسال رسالة إعادة تعيين كلمة المرور';

  @override
  String get accountDelete => 'حذف الحساب';

  @override
  String get accountDeleteBody => 'يحذف حساب PDF NOVA والإعدادات المتزامنة معه. تبقى الملفات على هذا الجهاز ومشترياتك في Play.';

  @override
  String get accountDeleteReauth => 'سيُطلب منك تسجيل الدخول مجددًا للتأكيد.';

  @override
  String get accountDeleted => 'تم حذف الحساب';

  @override
  String get accountSigningIn => 'جارٍ تسجيل الدخول…';

  @override
  String get accountServerUnreachable => 'تعذّر الوصول إلى خادم PDF NOVA. لا يزال حسابك يعمل على هذا الجهاز.';

  @override
  String get accountSignInRequired => 'سجّل الدخول لاستخدام هذه الميزة.';

  @override
  String get vaultSignedOut => 'يلزم تسجيل الدخول';

  @override
  String get vaultSignInTitle => 'سجّل الدخول لاستخدام Vault Sync';

  @override
  String get vaultSignInBody => 'يعمل Vault Sync بحسابك في PDF NOVA. تُشفَّر المستندات على هذا الجهاز قبل رفعها، وتبقى الملفات الموجودة على هذا الجهاز في مكانها.';

  @override
  String get vaultWrongAccount => 'هذه الخزنة تخص حساب PDF NOVA آخر. سجّل الدخول بذلك الحساب، أو أوقف Vault Sync على هذا الجهاز.';

  @override
  String get vaultLimitReached => 'لدى هذا الحساب 3 خزنات بالفعل. احذف إحداها من جهاز يستخدمها، ثم حاول مرة أخرى.';

  @override
  String get vaultPausedOffline => 'وضع عدم الاتصال مفعّل: Vault Sync متوقف مؤقتًا وتنتظر تغييراتك على هذا الجهاز.';

  @override
  String get accountEditName => 'تعديل الاسم';

  @override
  String get accountNameSaved => 'تم تحديث الاسم';

  @override
  String get accountDeleteLocal => 'على هذا الجهاز، يُوقَف Vault Sync ويُفصل التخزين السحابي المتصل. تبقى مستنداتك على هذا الجهاز.';

  @override
  String get cloudErrTimeout => 'لم يستجب التخزين في الوقت المحدد. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get editLongPressMore => 'اضغط مطولاً لتحديد المزيد';

  @override
  String get toolStalled => 'استغرقت العملية وقتًا طويلًا جدًا فتم إيقافها. لم يتغير ملفك الأصلي. حاول مرة أخرى، أو بعدد أقل من الصفحات.';

  @override
  String get scanPartlySearchableTitle => 'بعض الصفحات غير قابلة للبحث';

  @override
  String scanOcrPartly(String pages) {
    return 'تعذّر التحقق من النص المقروء في الصفحة $pages (خط يدوي مثلاً)، لذلك لم يُضَف. الصفحات الأخرى قابلة للبحث.';
  }

  @override
  String get accountCheckVerification => 'تحديث حالة التحقق';

  @override
  String get accountStillUnverified => 'لم يتم التحقق بعد. افتح الرابط في البريد الإلكتروني ثم حاول مرة أخرى.';

  @override
  String get accountNowVerified => 'تم التحقق من البريد الإلكتروني';

  @override
  String accountResendWait(int seconds) {
    return 'يمكنك إرسال رسالة أخرى بعد $seconds ث';
  }

  @override
  String get accountContinueFacebook => 'المتابعة باستخدام Facebook';

  @override
  String get accountContinueEmail => 'المتابعة باستخدام البريد الإلكتروني';

  @override
  String get filesShowMore => 'عرض المزيد';

  @override
  String redactAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count مناطق', one: 'منطقة واحدة');
    return '$_temp0';
  }

  @override
  String get redactHowTo => 'اسحب لتحديد المحتوى. انقر على مربع لنقله أو تغيير حجمه أو حذفه.';

  @override
  String get redactConfirmTitle => 'إزالة المحتوى المحدد نهائيًا؟';

  @override
  String get redactConfirmBody => 'لا يمكن التراجع عن ذلك بعد حفظ ملف PDF الجديد.';

  @override
  String get redactConfirmAction => 'إخفاء نهائي';

  @override
  String get redactColor => 'لون الحجب';

  @override
  String get redactConfirmApplyTitle => 'تطبيق الحجب؟';

  @override
  String get redactConfirmMessage => 'يزيل الحجب المحتوى المحدد نهائيًا ولا يمكن التراجع عنه بعد الحفظ.';

  @override
  String get redactConfirmApply => 'تطبيق الحجب';

  @override
  String get signNotDigitalShort => 'توقيع صورة · بدون شهادة';

  @override
  String get signSaveToVault => 'حفظ في الخزنة';

  @override
  String get signAddDate => 'إضافة التاريخ';

  @override
  String get convertUploadPdf => 'اختيار / رفع ملف PDF';

  @override
  String get convertChooseWord => 'اختيار مستند Word';

  @override
  String get toolExcelToPdf => 'Excel إلى PDF';

  @override
  String get toolExcelToPdfSub => 'جداول البيانات إلى PDF على هذا الهاتف';

  @override
  String get convertChooseExcel => 'اختيار جدول Excel';

  @override
  String get docFocusEnter => 'ملء الشاشة';

  @override
  String get docFocusExit => 'الخروج من ملء الشاشة';

  @override
  String get aiAdsTitle => 'افتح هذا الإجراء بالذكاء الاصطناعي';

  @override
  String get aiAdsBody => 'الخطة المجانية: يُفتح كل إجراء بالذكاء الاصطناعي بعد إعلانين قصيرين. PDF NOVA Pro: كل أدوات الذكاء الاصطناعي بلا إعلانات.';

  @override
  String aiAdsStep(int current, int total) {
    return 'الإعلان $current من $total';
  }

  @override
  String get aiAdsWatch => 'شاهد الإعلان';

  @override
  String get aiAdsDismissedBody => 'أُغلق الإعلان قبل نهايته، لذلك لم يُرسل أي شيء إلى PDF NOVA AI. يبقى ما كتبته محفوظًا.';

  @override
  String get aiAdsUnavailableBody => 'تعذّر تحميل إعلان الآن، لذلك لم يُرسل أي شيء. يبقى ما كتبته محفوظًا. أعد المحاولة، أو انتقل إلى Pro لاستخدام الذكاء الاصطناعي بلا إعلانات.';

  @override
  String get aiProOnlyTitle => 'اسأل PDF وأدوات الدراسة ضمن Pro';

  @override
  String get aiProOnlyBody =>
      'يتضمن PDF NOVA Pro ميزتي اسأل PDF وأدوات الدراسة بالذكاء الاصطناعي، بلا إعلانات. في الخطة المجانية، تُفتح أدوات الذكاء الاصطناعي الأخرى (الملخصات والمهام والترجمة) بعد إعلانين قصيرين.';

  @override
  String get proRowAiPro => 'اسأل PDF وأدوات الدراسة';

  @override
  String get proCellAiAds => 'إعلانان لكل مرة';

  @override
  String get settingsQuickBar => 'إشعار الإجراءات السريعة';

  @override
  String get settingsQuickBarSub => 'مسح وتعديل وتوقيع وسؤال الذكاء الاصطناعي';

  @override
  String get quickBarDenied => 'اسمح بإشعارات PDF NOVA لعرض الإجراءات السريعة.';

  @override
  String scanObjectsFound(String objects) {
    return '$objects فوق الصفحة';
  }

  @override
  String scanObjectsRemoved(String objects) {
    return 'تمت الإزالة: $objects';
  }

  @override
  String get scanObjectsRemove => 'إزالة';

  @override
  String get scanObjectFinger => 'إصبع';

  @override
  String get scanObjectPen => 'قلم';

  @override
  String get scanObjectClip => 'مشبك';

  @override
  String get errProNotVerified => 'تعذّر على PDF NOVA تأكيد اشتراك Pro لدى Google Play. تحقّق من اتصالك أو استعِد عملية الشراء، ثم حاول مجددًا.';

  @override
  String get premiumLapsedEnded => 'انتهى اشتراك Pro (منتهي الصلاحية أو مُلغى أو مُسترد في Google Play). مستنداتك لم تُمس؛ وعادت الإعلانات والحدود.';

  @override
  String get premiumLapsedUnconfirmed => 'Pro متوقف مؤقتًا: لم يؤكد Google Play اشتراكك منذ أكثر من 14 يومًا. اتصل بالإنترنت وأعد فتح PDF NOVA، أو استعِد عملية الشراء.';

  @override
  String get premiumAwaitingPayment => 'الدفع قيد الانتظار: يبدأ Pro فور تأكيد Google Play له، حتى لو أغلقت التطبيق.';

  @override
  String premiumOfflineGrace(String checked, String until) {
    return 'آخر تأكيد من Google Play في $checked. بدون اتصال، يبقى Pro مفعّلًا حتى $until.';
  }

  @override
  String get myDesigns => 'تصاميمي';

  @override
  String get myDesignsSub => 'ترويستك أو خلفيتك الخاصة (PDF أو صورة أو Word)، تُستخدم مثل القالب';

  @override
  String get myDesignsImport => 'استيراد تصميم';

  @override
  String get myDesignsImported => 'أُضيف التصميم إلى تصاميمي';

  @override
  String get myDesignsEmpty => 'لا توجد تصاميم بعد';

  @override
  String get myDesignsEmptyBody => 'استورد ملف PDF أو صورة (PNG، JPEG) أو مستند Word. يبقى على هذا الهاتف ويصبح خلفية لمستندات جديدة، أو ترويسة لملفات PDF.';

  @override
  String get myDesignsProTitle => 'تصاميمي ضمن Pro';

  @override
  String get myDesignsProBody => 'مع PDF NOVA Pro، استورد ترويستك أو خلفيتك الخاصة واستخدمها مثل قالب مدمج. تبقى القوالب المجانية متاحة.';

  @override
  String get myDesignsUseAs => 'إنشاء مستند على هذا التصميم';

  @override
  String get myDesignsRenameTitle => 'إعادة تسمية التصميم';

  @override
  String get myDesignsNameHint => 'اسم التصميم';

  @override
  String get myDesignsDeleteTitle => 'حذف هذا التصميم؟';

  @override
  String myDesignsDeleteBody(String name) {
    return 'ستتم إزالة «$name» من تصاميمي. لن تتأثر المستندات التي أنشأتها به.';
  }

  @override
  String get letterheadMyDesignSub => 'تصميم محفوظ في تصاميمي، يوضع خلف كل صفحة';

  @override
  String get settingsCloudOffInOffline => 'متوقف في وضع عدم الاتصال';

  @override
  String get settingsCertSignSub => 'شهاداتك ‎.p12 / .pfx';

  @override
  String rewardOfferDocs(int count) {
    return 'شاهد إعلانًا لفتح $count عمليات إضافية على المستندات';
  }

  @override
  String rewardDocsUnlocked(int count) {
    return 'تم فتح $count عمليات على المستندات';
  }

  @override
  String get aiAdsUnlocked => 'تم فتح الوصول إلى الذكاء الاصطناعي';

  @override
  String get rewardOffline => 'يلزم الاتصال بالإنترنت لفتح هذه العملية.';

  @override
  String get rewardAdNotNow => 'الإعلان غير متاح حاليًا.';

  @override
  String get rewardVerifying => 'ما زلنا نتحقق من إعلانك. أعد المحاولة بعد لحظة، ولن تحتاج إلى مشاهدته مرة أخرى.';

  @override
  String get rewardCheckAgain => 'تحقق مرة أخرى';

  @override
  String get rewardRejected => 'تعذّر التحقق من هذا الإعلان، لذلك لم يُفتح أي شيء.';

  @override
  String get settingsSecAccount => 'الحساب والخطة';

  @override
  String get settingsSecAppearance => 'المظهر';

  @override
  String get settingsSecDocuments => 'المستندات والعارض';

  @override
  String get settingsSecScan => 'المسح الضوئي وOCR';

  @override
  String get settingsSecStorage => 'التخزين';

  @override
  String get settingsSecNotifications => 'الإشعارات والإجراءات السريعة';

  @override
  String get settingsSecAbout => 'حول';

  @override
  String get settingsAccountOptionalSub => 'اختياري. الأدوات المحلية لا تحتاج إليه.';

  @override
  String get settingsManageAccount => 'إدارة الحساب';

  @override
  String get settingsConnectedAccount => 'الحساب المتصل';

  @override
  String get settingsQuickBarBlocked => 'الإشعارات محظورة لتطبيق PDF NOVA.';

  @override
  String get premiumRestoreFailed => 'تعذّرت استعادة المشتريات. حاول مرة أخرى.';

  @override
  String get fontLibSearch => 'ابحث عن خط…';

  @override
  String get fontLibDocument => 'خطوط المستند';

  @override
  String get fontLibRecent => 'المستخدمة مؤخرًا';

  @override
  String get fontLibSans => 'بدون زوائد (Sans serif)';

  @override
  String get fontLibSerif => 'بزوائد (Serif)';

  @override
  String get fontLibMono => 'أحادي المسافة';

  @override
  String get fontLibArabic => 'عربي';

  @override
  String get fontLibDisplay => 'زخرفي / بخط اليد';

  @override
  String get fontLibCustom => 'مخصّص';

  @override
  String get fontLibImport => 'استيراد خط';

  @override
  String fontLibCompatible(String fonts) {
    return 'متوافق مع $fonts (نفس العروض)';
  }

  @override
  String fontLibSimilar(String fonts) {
    return 'مشابه لـ $fonts';
  }

  @override
  String get fontLibDownload => 'يُنزَّل عند أول استخدام';

  @override
  String fontLibOffline(String family) {
    return 'لم يُنزَّل $family بعد ولا يوجد اتصال. اتصل مرة واحدة لاستخدامه، وبعدها يبقى متاحًا دون اتصال.';
  }

  @override
  String fontLibIntegrity(String family) {
    return 'تعذّر التحقق من $family لذلك لم يُستخدم. حاول مرة أخرى.';
  }

  @override
  String fontLibImported(String family) {
    return 'تمت إضافة الخط: $family';
  }

  @override
  String get fontLibImportTooLarge => 'ملف الخط هذا أكبر من 15 ميغابايت.';

  @override
  String get fontLibImportInvalid => 'هذا الملف ليس خط TTF أو OTF صالحًا.';

  @override
  String get fontLibImportCollection => 'مجموعات الخطوط (.ttc) غير مدعومة. اختر ملف TTF أو OTF واحدًا.';

  @override
  String get fontLibImportRestricted => 'ترخيص هذا الخط لا يسمح بتضمينه في المستندات.';

  @override
  String get fontLibNoResults => 'لم يُعثر على خطوط';

  @override
  String get fontLibMedium => 'متوسط';

  @override
  String get fontLibSemiBold => 'شبه عريض';

  @override
  String get fontLibExtraBold => 'عريض جدًا';

  @override
  String get bgIce => 'أزرق جليدي';

  @override
  String get bgIvory => 'عاجي دافئ';

  @override
  String get bgBeige => 'بيج ناعم';

  @override
  String get bgSage => 'أخضر مريمية';

  @override
  String get bgGray => 'رمادي فاتح';

  @override
  String get accentBurgundy => 'خمري';

  @override
  String get accentCoral => 'مرجاني';

  @override
  String get accentCyan => 'سماوي';

  @override
  String get accentTeal => 'أزرق مخضر';

  @override
  String get accentAmber => 'كهرماني';

  @override
  String get accentGraphite => 'جرافيت';

  @override
  String get colorMore => 'مزيد من الألوان';

  @override
  String get colorCustom => 'مخصص';

  @override
  String get colorHue => 'درجة اللون';

  @override
  String get colorSaturation => 'التشبع';

  @override
  String get colorLightness => 'السطوع';

  @override
  String get scanUseGoogle => 'التبديل إلى ماسح Google';

  @override
  String get scanSwitchingToGoogle => 'تم اكتشاف جسم · جارٍ فتح ماسح Google';

  @override
  String get scanGoogleUnavailable => 'ماسح Google غير متوفر على هذا الهاتف. تابع المسح باستخدام PDF NOVA.';

  @override
  String get translateLayoutOnSub => 'نسخة من ملف PDF هذا تحلّ فيها الترجمة محل النص: نفس الخطوط والألوان والمواضع. على هذا الهاتف؛ تبقى الصفحات الممسوحة كما هي.';

  @override
  String get translateLayoutNeeds => 'لترجمة ملف PDF على هذا الهاتف: اختر «على الجهاز» ونطاق صفحات أو المستند كله.';

  @override
  String get translateLayoutNoText => 'لا يوجد ما يُترجم في مكانه: هذه الصفحات ممسوحة ضوئيًا. أوقف «الحفاظ على التخطيط الدقيق» لترجمة نصها المتعرَّف عليه.';

  @override
  String translateLayoutScansKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'بقيت $count صفحات ممسوحة كما هي', one: 'بقيت صفحة ممسوحة واحدة كما هي');
    return '$_temp0';
  }

  @override
  String translateLayoutKeptOriginal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'تعذّرت كتابة $count مقاطع فبقيت باللغة الأصلية', one: 'تعذّرت كتابة مقطع واحد فبقي باللغة الأصلية');
    return '$_temp0';
  }

  @override
  String get scanEraser => 'الممحاة السحرية';

  @override
  String get scanEraserHint => 'لوّن فوق إصبع أو بقعة أو ختم أو كتابة يدوية: يحلّ محلها الورق المحيط بها.';

  @override
  String get scanEraserBrush => 'حجم الفرشاة';

  @override
  String get scanEraserUndo => 'تراجع';

  @override
  String get scanEraserClear => 'مسح الكل';

  @override
  String get scanEraserApply => 'امسح';

  @override
  String get scanEraserNothing => 'لوّن أولًا فوق ما تريد إزالته.';

  @override
  String get translateOnDeviceAbout =>
      'يُترجم على هذا الهاتف: لا يُرسل شيء، ويعمل دون اتصال. تحتاج كل لغة إلى نموذجها (نحو 30 ميغابايت، يُنزَّل مرة واحدة ويمكن حذفه من «إدارة النماذج»). مطلوب لـ«الحفاظ على التخطيط الدقيق».';

  @override
  String get translateCloudAbout =>
      'يُرسل النص المحدد إلى خدمة الذكاء الاصطناعي في PDF NOVA ليُترجم ويُعاد؛ ولا يُحتفظ بشيء. أفضل للنصوص الطويلة أو القانونية أو التقنية، مع الأساليب (قانوني، أعمال، أكاديمي، تقني) وقفل المسرد. يتطلب اتصالًا بالإنترنت.';
}
