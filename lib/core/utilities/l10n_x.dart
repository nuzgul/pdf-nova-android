import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';
import '../errors/pdf_nova_failure.dart';
import '../files/document_repository.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var v = bytes / 1024;
  var i = 0;
  while (v >= 1024 && i < units.length - 1) {
    v /= 1024;
    i++;
  }
  return '${v.toStringAsFixed(v >= 100 ? 0 : 1)} ${units[i]}';
}

String relativeTime(BuildContext context, DateTime t) {
  final d = DateTime.now().difference(t);
  final locale = Localizations.localeOf(context).toLanguageTag();
  if (d.inMinutes < 1) return DateFormat.jm(locale).format(t);
  if (d.inHours < 1) return '${d.inMinutes}m';
  if (d.inDays < 1) return '${d.inHours}h';
  if (d.inDays < 7) return DateFormat.E(locale).format(t);
  return DateFormat.yMMMd(locale).format(t);
}

String failureMessage(AppLocalizations l, Object error) {
  final f = asFailure(error);
  return switch (f.kind) {
    FailureKind.fileNotFound => l.errFileNotFound,
    FailureKind.permissionDenied => l.errPermissionDenied,
    FailureKind.unsupportedFile => l.errUnsupportedFile,
    FailureKind.corruptPdf => l.errCorruptPdf,
    FailureKind.encryptedPdf => l.errEncryptedPdf,
    FailureKind.incorrectPassword => l.errIncorrectPassword,
    FailureKind.outOfStorage => l.errOutOfStorage,
    FailureKind.fileTooLarge => l.errFileTooLarge,
    FailureKind.processingFailed => l.errProcessingFailed,
    FailureKind.conversionFailed => l.errConversionFailed,
    FailureKind.ocrFailed => l.errOcrFailed,
    FailureKind.cameraUnavailable => l.errCameraUnavailable,
    FailureKind.aiUnavailable => l.errAiUnavailable,
    FailureKind.cloudNotConfigured => l.errCloudNotConfigured,
    FailureKind.adUnavailable => l.errAdUnavailable,
    FailureKind.networkUnavailable => l.errNetworkUnavailable,
    FailureKind.notSmaller => l.errNotSmaller,
    FailureKind.cancelled => l.errCancelled,
    FailureKind.insufficientCredits => l.errInsufficientCredits,
    FailureKind.billingUnavailable => f.detail == 'pro not verified' ? l.errProNotVerified : l.errBillingUnavailable,
    FailureKind.redactionVerificationFailed => l.errRedactionVerification,
    FailureKind.alreadySearchable => l.errAlreadySearchable,
    FailureKind.noTextFound => switch (f.detail) {
      'no tables' => l.tablesNoneBody,
      'no images' => l.extractImagesNone,
      'all blank' => l.scanAllBlank,
      'nothing replaced' => l.findNone,
      _ => l.errNoTextFound, // OCR found nothing
    },
  };
}

String categoryLabel(AppLocalizations l, String? c) => switch (c) {
  'receipts' => l.categoryReceipts,
  'invoices' => l.categoryInvoices,
  'tax' => l.categoryTax,
  'contracts' => l.categoryContracts,
  'id_documents' => l.categoryIdDocuments,
  'school' => l.categorySchool,
  'work' => l.categoryWork,
  'forms' => l.categoryForms,
  'books' => l.categoryBooks,
  'other' => l.categoryOther,
  _ => l.docCategoryNone,
};

String sourceLabel(AppLocalizations l, String s) => switch (SourceType.values.where((e) => e.name == s).firstOrNull) {
  SourceType.scan => l.sourceScan,
  SourceType.converted => l.sourceConverted,
  SourceType.signed => l.sourceSigned,
  SourceType.edited => l.sourceEdited,
  SourceType.merged => l.sourceMerged,
  SourceType.split => l.sourceSplit,
  SourceType.compressed => l.sourceCompressed,
  SourceType.ocr => l.sourceOcr,
  SourceType.redacted => l.sourceRedacted,
  SourceType.protected => l.sourceProtected,
  _ => l.sourceImported,
};
