// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Paperly';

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
  String get profileTooltip => 'Paperly الخاص بك';

  @override
  String get profileTitle => 'Paperly الخاص بك';

  @override
  String get profilePlanFree => 'الخطة المجانية';

  @override
  String get profilePlanPremium => 'Paperly Pro';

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
  String get homeStorageTitle => 'مكتبة Paperly';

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
    return 'سيُحذف «$name» نهائيًا من Paperly. لا تتأثر النسخ التي حفظتها في مكان آخر.';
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
  String get docDetailsLocationValue => 'مكتبة Paperly الخاصة (هذا الجهاز)';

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
  String get toolDisabledNeedsBackend => 'يتطلب خدمة Paperly السحابية (غير مهيأة)';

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
  String get toolReadAloud => 'القراءة بصوت عالٍ';

  @override
  String get toolReadAloudSub => 'استمع إلى ملف PDF بأصوات الجهاز';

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
  String get toolWhiteoutSub => 'تغطية المحتوى بصريًا (ليست تنقيحًا آمنًا)';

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
  String get toolRepair => 'إصلاح PDF';

  @override
  String get toolRepairSub => 'إعادة بناء بنية ملف تالف';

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
  String get toolOfficeToPdfSub => 'حوّل ملفات Word وExcel وPowerPoint إلى PDF';

  @override
  String get toolPdfToOffice => 'PDF إلى Office';

  @override
  String get toolPdfToOfficeSub => 'حوّل PDF إلى Word أو Excel أو PowerPoint قابل للتعديل';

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
  String get toolRedactSub => 'احجب المحتوى الحساس واحذفه نهائيًا';

  @override
  String get toolMetadata => 'إزالة البيانات الوصفية';

  @override
  String get toolMetadataSub => 'اعرض أو احذف المؤلف والعنوان وخصائص أخرى';

  @override
  String get toolWatermark => 'علامة مائية';

  @override
  String get toolWatermarkSub => 'أضف «سري» أو «مسودة» أو نصك الخاص';

  @override
  String get toolPageNumbers => 'أرقام الصفحات';

  @override
  String get toolPageNumbersSub => 'أضف أرقام صفحات مخصصة في أي موضع';

  @override
  String get toolHeaderFooter => 'الرأس والتذييل';

  @override
  String get toolHeaderFooterSub => 'أضف نصًا وشعارات وتواريخ وأرقام صفحات إلى الرؤوس أو التذييلات';

  @override
  String get toolStamp => 'الأختام';

  @override
  String get toolStampSub => 'ضع أختام اعتماد أو مراجعة أو مسودة أو أختامًا مخصصة على ملفك';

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
  String get toolAskPdfSub => 'اطرح أسئلة واحصل على إجابات مع أرقام الصفحات';

  @override
  String get toolSummarize => 'تلخيص PDF';

  @override
  String get toolSummarizeSub => 'الجمل الأساسية والتواريخ والمبالغ مع صفحاتها';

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
  String get toolStudySub => 'ملاحظات وبطاقات واختبارات وتدريب على الامتحان من ملف PDF';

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
  String get settingsScanQuality => 'جودة الالتقاط';

  @override
  String get scanQualityStandard => 'قياسية (150 DPI)';

  @override
  String get scanQualityHigh => 'عالية (200 DPI)';

  @override
  String get scanQualityMax => 'قصوى (300 DPI)';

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
  String get settingsPrivacy => 'الخصوصية والأمان';

  @override
  String get settingsLocalFirst => 'محلي أولاً';

  @override
  String get settingsCloudProcessing => 'المعالجة السحابية';

  @override
  String get settingsCloudProcessingSub => 'السماح بالذكاء الاصطناعي والتحويل السحابي مع السؤال في كل مرة';

  @override
  String get settingsCloudNote => 'تتم معالجة المستندات على هذا الجهاز. لا يُرسل أي محتوى إلى خدمة Paperly إلا عندما تبدأ ميزة ذكاء اصطناعي أو تحويل سحابي وتؤكد ذلك.';

  @override
  String get settingsAutoPurge => 'حذف الملفات المؤقتة تلقائيًا';

  @override
  String get settingsAutoPurgeSub => 'يحذف ملفات Paperly المؤقتة الأقدم من 24 ساعة عند تشغيل التطبيق أو إعادة فتحه';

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
  String get settingsSmartCategoriesSub => 'اقتراح الفئات على الجهاز من أسماء الملفات ونصوصها';

  @override
  String get settingsAdPrivacy => 'خيارات خصوصية الإعلانات';

  @override
  String get settingsAdPrivacySub => 'راجع موافقتك على الإعلانات';

  @override
  String get settingsAi => 'تفضيلات المساعد الذكي';

  @override
  String get settingsAiEngine => 'محرك الذكاء الاصطناعي';

  @override
  String get settingsAiEngineCloud => 'سحابة Paperly (يسأل قبل الإرسال)';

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
  String get settingsAbout => 'حول Paperly';

  @override
  String get settingsReading => 'القراءة';

  @override
  String get settingsKeepAwake => 'إبقاء الشاشة مضاءة أثناء القراءة';

  @override
  String get settingsNightReading => 'مرشّح القراءة الليلية';

  @override
  String get settingsNightReadingSub => 'يعتّم الصفحات على الشاشة؛ لا تُعدَّل الملفات أبدًا';

  @override
  String settingsVersion(String version) {
    return 'Paperly لأندرويد • الإصدار $version';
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
  String get aboutTitle => 'حول Paperly';

  @override
  String get aboutBody => 'Paperly مساحة عمل محلية للمستندات لقراءة ملفات PDF ومسحها وتعديلها وتوقيعها وتحويلها.';

  @override
  String get aboutLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get helpTitle => 'المساعدة والدعم';

  @override
  String get helpFaqOpen => 'كيف أفتح ملف PDF من تطبيق آخر؟';

  @override
  String get helpFaqOpenA => 'اختر «فتح باستخدام» أو «مشاركة» في أي تطبيق ثم اختر Paperly. يُنسخ الملف إلى مكتبة Paperly الخاصة بك.';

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
  String get helpFaqRedactA => 'نعم. تُعاد بناء الصفحات المنقّحة كصور بعد إزالة المناطق المحددة، ثم يتحقق Paperly من أن النص لم يعد قابلاً للاستخراج.';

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
  String get onbPrivacyBody => 'يعمل Paperly على جهازك. لا يُرفع أي شيء إلا إذا اخترت ميزة سحابية، وسيُطلب منك التأكيد أولاً.';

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
  String get errPermissionDenied => 'لا يملك Paperly إذنًا للقيام بذلك.';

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
  String get errAiUnavailable => 'الذكاء الاصطناعي غير متاح. خدمة Paperly غير مهيأة أو يتعذّر الوصول إليها.';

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
  String get permCameraBody => 'يستخدم Paperly الكاميرا لمسح المستندات فقط. تبقى الصور على هذا الجهاز.';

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
  String get successSavedToLibrary => 'تم الحفظ في مكتبة Paperly';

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
  String get viewerAskAi => 'اسأل الذكاء الاصطناعي';

  @override
  String get passwordTitle => 'كلمة المرور مطلوبة';

  @override
  String get passwordBody => 'ملف PDF هذا محمي. أدخل كلمة المرور لفتحه. لا يحتفظ Paperly بها أبدًا.';

  @override
  String get passwordHint => 'كلمة المرور';

  @override
  String get passwordShow => 'إظهار كلمة المرور';

  @override
  String get passwordHide => 'إخفاء كلمة المرور';

  @override
  String get premiumAccess => 'الوصول إلى PAPERLY PRO';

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
  String get premiumUnavailable => 'الاشتراكات غير متاحة بعد على هذا الإصدار أو الجهاز. يبقى Paperly قابلاً للاستخدام مجانًا بالكامل.';

  @override
  String get premiumWelcome => 'مرحبًا بك في Paperly Pro';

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
  String rewardBody(int count) {
    return 'شاهد إعلانًا قصيرًا لفتح $count عمليات إضافية على المستندات. تبقى القراءة والبحث والإشارات المرجعية مجانية.';
  }

  @override
  String rewardWatch(int count) {
    return 'شاهد الإعلان • افتح $count';
  }

  @override
  String get rewardViewPremium => 'عرض الاشتراك المميز';

  @override
  String get rewardFootnote => 'Paperly مدعوم بالإعلانات • يبقى مستندك مفتوحًا دون تغيير';

  @override
  String get rewardLoading => 'جارٍ تحميل الإعلان…';

  @override
  String get rewardLoadingBody => 'يقدّم Google هذا الإعلان. مدته وزر إغلاقه يتحكم بهما الإعلان.';

  @override
  String rewardGranted(int count) {
    return 'تم فتح $count+ عمليات';
  }

  @override
  String get rewardGrantedBody => 'شكرًا لدعمك Paperly. سيتابع التصدير الآن.';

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
  String get originalsUntouched => 'لا تُعدَّل ملفاتك الأصلية أبدًا — ينشئ Paperly مستندًا جديدًا.';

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
  String get organizeHint => 'انقر للتحديد • اضغط مطولاً واسحب لإعادة الترتيب';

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
  String get imgFitImage => 'مطابقة الصورة';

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
  String get imgNone => 'بلا';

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
  String get protectAction => 'حماية PDF';

  @override
  String get protectInfo => 'يشفّر نسخة جديدة بمعيار AES-256. سيحتاج كل من يفتحها إلى كلمة المرور.';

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
  String get protectNoRecovery => 'لا يحتفظ Paperly بكلمة المرور هذه ولا يمكنه استعادتها. احفظها في مكان آمن.';

  @override
  String get unlockAction => 'إزالة كلمة المرور';

  @override
  String get unlockInfo => 'أدخلت كلمة المرور الصحيحة. سيحفظ Paperly نسخة غير محمية ويحتفظ بالأصل المحمي.';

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
  String get metaInfo => 'يزيل العنوان والمؤلف والموضوع والكلمات المفتاحية والمنشئ والمنتِج وتاريخ التعديل من نسخة جديدة. تتطلب بعض برامج العرض تاريخ الإنشاء، لذا قد يبقى.';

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
  String get flattenWarning => 'يقلّل التسطيح إمكانية التعديل: لا يمكن تعبئة الحقول ولا تعديل التعليقات بعده. يحفظ Paperly نسخة جديدة ويحتفظ بالأصل.';

  @override
  String get repairAction => 'إصلاح وحفظ نسخة';

  @override
  String get repairInfo =>
      'يعيد Paperly قراءة الملف بمحرك PDF متسامح ويكتب بنية جديدة نظيفة. يصلح ذلك كثيرًا من الملفات التالفة (جداول مرجعية معطوبة، حفظ مقطوع). الملفات التي لا يمكن فتحها إطلاقًا لا يمكن إصلاحها على الجهاز.';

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
  String get filterColor => 'ألوان سحرية';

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
  String get scanIdPrivacy => 'تبقى مسوحات الهوية على هذا الجهاز. لا يرفع Paperly بيانات الهوية ولا يقرؤها أبدًا.';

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
  String get ocrSearchableInfo => 'يحافظ على كل صفحة كما تبدو تمامًا ويضيف طبقة نص غير مرئية، فيصبح ملف PDF قابلاً للبحث والتحديد. يتحقق Paperly من النتيجة قبل الحفظ.';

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
  String get receiptNothingFound => 'لم يعثر Paperly على حقول الإيصال. يمكنك إدخالها يدويًا والتصدير على أي حال.';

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
  String get annHintWhiteout => 'اسحب لتغطية منطقة باللون الأبيض.';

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
  String get editExistingBody => 'تستبدل التغييرات هذا النص في ملف PDF. الأحرف غير الموجودة في الخط الأصلي تُرسم بخط Inter أو Noto.';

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
  String get compareOriginal => 'الأصلي';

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
  String get compareIdenticalBody => 'النص متطابق في كل الصفحات. لا تُقارن الصور والتخطيط.';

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
  String get aiName => 'Paperly Intelligence';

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
  String get aiModeLocalBodyCanEnable => 'لا يغادر أي شيء هاتفك. الإجابات مقاطع مقتبسة مع أرقام الصفحات. فعّل Paperly AI للحصول على إجابات مكتوبة.';

  @override
  String get aiModeCloud => 'Paperly AI مفعّل';

  @override
  String get aiModeCloudBody => 'تُرسل فقط المقاطع المتعلقة بسؤالك إلى خادم Paperly لكتابة إجابة موثّقة. لا تُخزَّن ولا تُستخدم للتدريب. يمكنك إيقافه في أي وقت من الإعدادات.';

  @override
  String get aiEnableCloud => 'تفعيل Paperly AI';

  @override
  String get aiConsentTitle => 'إرسال مقاطع إلى Paperly AI؟';

  @override
  String get aiConsentBody =>
      'لكتابة الإجابات، يرسل Paperly أجزاء مستندك المطابقة لسؤالك (وليس الملف كاملاً) إلى خادم Paperly الذي يستخدم نموذج ذكاء اصطناعي للرد. لا يُحتفظ بأي شيء بعد إرجاع الإجابة، ولا يُستخدم شيء للتدريب أو الإعلانات. يمكنك إيقاف ذلك من الإعدادات.';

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
  String get aiTagCloud => 'Paperly AI';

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
  String get webPrivacy => 'ينزّل هاتفك الصفحة مباشرة. لا تُستخدم خوادم Paperly.';

  @override
  String get webLimits => 'قد لا تُعرض كاملةً الصفحاتُ التي تتطلب تسجيل الدخول أو تبني محتواها بالبرمجيات النصية. تحقّق من النتيجة قبل المشاركة.';

  @override
  String get convertRun => 'تحويل';

  @override
  String get convertUploading => 'جارٍ الرفع والتحويل…';

  @override
  String get convertChooseOffice => 'اختر ملف Word أو Excel أو PowerPoint';

  @override
  String get convertConsentTitle => 'رفع هذا الملف لتحويله؟';

  @override
  String get convertConsentBody => 'يجري تحويل Office على خادم Paperly. يُرسل الملف عبر اتصال مشفّر، ويُحوَّل، ويُعاد إليك، ثم يُحذف من الخادم فورًا. لا يُستخدم لأي غرض آخر.';

  @override
  String get convertPrivacy => 'يتم التحويل على خادم Paperly بعد موافقتك على الرفع. كل ما عدا ذلك في Paperly يبقى على هاتفك.';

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
  String get settingsAiFeatures => 'ميزات الذكاء الاصطناعي';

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
  String get settingsAiExplain => 'يعثر البحث المحلي على المقاطع والتواريخ والمبالغ والمهام في مستنداتك على هذا الجهاز. ويضيف الذكاء الاصطناعي السحابي ملخصات مكتوبة وإجابات وترجمة وأدوات دراسة.';

  @override
  String get settingsCloudAiInfo =>
      'يرسل الذكاء الاصطناعي السحابي إلى خادم Paperly فقط أجزاء المستند اللازمة لطلبك، وبعد موافقتك فقط. لا يوجد خادم Paperly مهيأ في هذا الإصدار، لذا تظهر الميزات السحابية كغير متاحة. كل ما يعمل على الجهاز يبقى متاحًا.';

  @override
  String get topUpgrade => 'ترقية';

  @override
  String get topUpgradeSemantics => 'الترقية إلى Paperly Premium';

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
  String get errCloudNotConfigured => 'تتطلب هذه الميزة الذكاء الاصطناعي السحابي، وهو غير مُعدّ بعد في هذا الإصدار من Paperly.';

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
  String get aiTasksNone => 'لم يتم العثور على مهام أو مواعيد نهائية صريحة في هذا المستند.';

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
  String get aiSummaryLocalNote => 'تمت القراءة على جهازك: حقائق وجمل من المستند مع صفحاتها. فعّل Paperly AI للحصول على ملخص مكتوب.';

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
  String get convertCloudHigh => 'Paperly Cloud · دقة عالية';

  @override
  String get convertNeedsCloud => 'يتطلب هذا التحويل Paperly Cloud.';

  @override
  String get convertFidelityBasic => 'تم التحويل على هاتفك: يُحتفظ بالنص والعناوين والقوائم والجداول والصور. قد تختلف الخطوط والمواضع الدقيقة (تخطيط بسيط).';

  @override
  String get convertFidelityTables => 'تم التحويل على هاتفك: تصبح جداول ملف PDF أوراقًا، مع المبالغ كأرقام. لا يُضمَّن النص خارج الجداول.';

  @override
  String get convertFidelityHigh => 'دقة عالية مع Paperly Cloud (خدمات Adobe PDF): يُرفع الملف ويُحوَّل ثم يُحذف.';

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
  String get proTitle => 'Paperly Pro';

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
  String get proGet => 'احصل على Paperly Pro';

  @override
  String get proStoreSoon => 'ستُتاح المشتريات فور توفّر Paperly على Google Play. كل ما عدا ذلك يعمل مجانًا.';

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
  String proCellPerDay(int count) {
    return '$count يوميًا';
  }

  @override
  String get proActive => 'أنت مشترك في Pro';

  @override
  String get proManage => 'إدارة الاشتراك';

  @override
  String get aiQuotaTitle => 'استُهلكت إجراءات الذكاء الاصطناعي المجانية لليوم';

  @override
  String aiQuotaBody(int count) {
    return 'تتضمّن النسخة المجانية $count إجراءات ذكاء اصطناعي يوميًا (ملخّصات، إجابات، ترجمة، مراجعة). يزيل Paperly Pro الحد، أو حاول مجددًا غدًا.';
  }

  @override
  String get aiQuotaSeePro => 'اكتشف Paperly Pro';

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
  String get toolTocSub => 'أضف الإشارات المرجعية والفصول أو أعد تسميتها أو ترتيبها';

  @override
  String get toolLetterhead => 'ورق رسمي / خلفية';

  @override
  String get toolLetterheadSub => 'أضف ورقًا رسميًا أو صورة أو خلفية إلى صفحات PDF';

  @override
  String get toolPdfA => 'أرشيف PDF/A';

  @override
  String get toolPdfASub => 'احفظ نسخة PDF/A للأرشفة';

  @override
  String get toolFindReplace => 'بحث واستبدال';

  @override
  String get toolFindReplaceSub => 'ابحث عن كلمات واستبدلها في الملف كله';

  @override
  String get toolCreateForm => 'إنشاء نموذج قابل للتعبئة';

  @override
  String get toolCreateFormSub => 'حقول نصية ومربعات اختيار وتوقيعات';

  @override
  String get toolAddLinks => 'إضافة رابط';

  @override
  String get toolAddLinksSub => 'اربط نصًا أو مناطق بمواقع أو بريد أو صفحات';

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
  String get resizeInfo => 'يُكبَّر محتوى كل صفحة أو يُصغَّر ليلائم المقاس الجديد ويوضع في المنتصف، دون تشويه.';

  @override
  String get extractImagesAction => 'استخراج الصور';

  @override
  String get extractImagesInfo => 'يحفظ كل صورة مضمّنة في الملف كملف صورة مستقل بجودتها الأصلية. تُتخطّى الصور المكررة.';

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
      'read_aloud': 'يقرأ المستند بصوت عالٍ بأصوات هاتفك ويظلّل كل جملة. اختر الصوت والسرعة وصفحة البدء.',
      'reading_mode': 'يعرض الصفحات بملء الشاشة دون أشرطة أدوات، مع وضع ليلي أريح للعينين.',
      'scan': 'يلتقط المستندات الورقية بالكاميرا: يحدد Paperly حواف الصفحة ويقوّمها وينظف الخلفية ثم يحفظ ملف PDF.',
      'duplex_scan': 'امسح كل الوجوه الأمامية لرزمة، ثم اقلبها وامسح الوجوه الخلفية. يرتب Paperly كل صفحة في مكانها ويمكنه تجاهل الوجوه الخلفية الفارغة.',
      'high_speed_scan': 'يلتقط صفحة تلقائيًا كلما ثبّتّ صفحة جديدة أمام الكاميرا، فتمسح رزمة كاملة دون لمس الشاشة.',
      'id_scan': 'يمسح وجهي بطاقة الهوية ويضعهما بالحجم الحقيقي على صفحة واحدة.',
      'receipt_scan': 'يمسح الإيصالات الطويلة الضيقة ويقرأ اسم المتجر والتاريخ والإجمالي والضريبة لتقارير المصروفات.',
      'book_scan': 'يمسح الكتب المفتوحة ويسطّح الصفحات المنحنية ويمكنه تقسيم الصفحتين المتقابلتين إلى صفحتين منفصلتين.',
      'image_to_pdf': 'يحوّل الصور (JPG وPNG وWEBP) إلى ملف PDF واحد بالترتيب والحجم والهوامش التي تختارها.',
      'text_to_pdf': 'ينشئ ملف PDF نظيفًا من نص تكتبه أو تلصقه.',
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
      'repair': 'يعيد بناء البنية الداخلية لملف PDF لا يفتح أو يُعرض بشكل خاطئ.',
      'grayscale': 'ينشئ نسخة رمادية أو بالأبيض والأسود من الملف مع بقاء النص قابلًا للتحديد.',
      'pdf_to_jpg': 'يحفظ كل صفحة كصورة JPG بالدقة التي تختارها.',
      'pdf_to_png': 'يحفظ كل صفحة كصورة PNG دون فقدان للجودة.',
      'pdf_to_text': 'يصدّر كل نص الملف في ملف TXT.',
      'extract_images': 'يحفظ الصور الموجودة داخل ملف PDF كملفات منفصلة مع تجاهل المكرر.',
      'pdfa': 'ينشئ نسخة PDF/A للأرشفة طويلة الأمد يبقى مظهرها كما هو في المستقبل.',
      'office_to_pdf': 'يحوّل ملفات Word وExcel وPowerPoint (DOCX وXLSX وPPTX) إلى PDF على هاتفك.',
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
      'translate': 'يترجم نص المستند إلى لغة أخرى ويحفظه في ملف PDF جديد.',
      'study': 'ينشئ مواد دراسية من ملف PDF: ملاحظات وبطاقات تعليمية واختبارات وأسئلة تدريب وامتحان ومسارد ومخططات وغيرها، وكل منها مرتبط بصفحته.',
      'multi_ai': 'اطرح سؤالًا واحدًا على عدة مستندات معًا واحصل على إجابة تذكر المستند والصفحة لكل معلومة.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'افتح عقدًا من بريدك وابحث فيه عن «الإنهاء».',
      'read_aloud': 'استمع إلى تقرير في طريقك إلى العمل.',
      'reading_mode': 'اقرأ فصلًا طويلًا في السرير ليلًا.',
      'scan': 'امسح عقدًا موقّعًا وأعده بصيغة PDF.',
      'duplex_scan': 'رقمن رزمة من الرسائل المطبوعة على الوجهين دفعة واحدة.',
      'high_speed_scan': 'امسح مذكرة من 20 صفحة في دقيقة.',
      'id_scan': 'أرسل نسخة من بطاقة هويتك إلى المؤجر.',
      'receipt_scan': 'احتفظ بإيصالات رحلة عمل لاسترداد المصاريف.',
      'book_scan': 'امسح فصلًا من كتاب المكتبة.',
      'image_to_pdf': 'اجمع صور واجباتك المدرسية في ملف PDF واحد.',
      'text_to_pdf': 'حوّل ملاحظة سريعة إلى ملف PDF للمشاركة.',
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
    return 'لم يعد بإمكان Paperly الكتابة في $folder. اختر المجلد مرة أخرى من الإعدادات.';
  }

  @override
  String get saveFolderAskTitle => 'أين يحفظ Paperly ملفاتك؟';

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
  String get settingsSaveLocationAppOnly => 'داخل Paperly فقط';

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
      'تم التحويل على هاتفك إلى مستند Word قابل للتعديل: يحتفظ النص بخطوطه وأحجامه وسماكته وألوانه وموضعه في الصفحة؛ وتُحفظ المناطق الملونة والخطوط وحدود الجداول والصور (مع الشفافية) والرأس والتذييل، وتبقى الجداول جداول حقيقية. لا يُعاد رسم المخططات والشعارات المرسومة.';

  @override
  String get convertFidelityLayoutPptx => 'تم التحويل على هاتفك: شريحة لكل صفحة. تبقى الصور والأشكال والألوان كما هي، ويصبح كل النص مربعات نص قابلة للتعديل في مكانها.';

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
  String get accentIndigo => 'نيلي Paperly';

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
  String get settingsAppLockSub => 'طلب البصمة أو الوجه عند فتح Paperly. قفل الشاشة يعمل كبديل.';

  @override
  String get settingsAppLockCredential => 'لا توجد بصمة أو وجه مسجّل: سيطلب Paperly قفل الشاشة (الرمز أو النقش أو كلمة المرور).';

  @override
  String get settingsAppLockNotEnrolled => 'أعدّ بصمة أو وجهًا أو قفلًا للشاشة في إعدادات Android لاستعمال هذا الخيار.';

  @override
  String get settingsAppLockUnavailable => 'لا يحتوي هذا الجهاز على مستشعر بيومتري ولا على قفل للشاشة، لذا لا يمكن قفل Paperly.';

  @override
  String get appLockReason => 'فتح قفل Paperly';

  @override
  String get appLockTitle => 'Paperly مقفل';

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
  String get signImageBody => 'اختر صورة لتوقيعك. يقصّ Paperly الهوامش الفارغة حوله.';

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
  String get adPanelNote => 'الإعلانات تُبقي Paperly مجانيًا';
}
