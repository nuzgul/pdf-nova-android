/// Typed failures. UI maps these to friendly, localized messages (see failureMessage in l10n helpers);
/// nothing here carries document text, passwords or full paths.
enum FailureKind {
  fileNotFound,
  permissionDenied,
  unsupportedFile,
  corruptPdf,
  encryptedPdf,
  incorrectPassword,
  outOfStorage,
  fileTooLarge,
  processingFailed,
  conversionFailed,
  ocrFailed,
  cameraUnavailable,
  aiUnavailable,
  cloudNotConfigured, // feature needs Cloud AI and none is configured in this build
  adUnavailable,
  networkUnavailable,
  notSmaller,
  cancelled,
  insufficientCredits,
  billingUnavailable,
  redactionVerificationFailed,
  alreadySearchable,
  noTextFound,
}

class PdfNovaFailure implements Exception {
  const PdfNovaFailure(this.kind, {this.detail});
  final FailureKind kind;

  /// Developer-facing detail (exception type / status code). Never user data.
  final String? detail;

  @override
  String toString() => 'PdfNovaFailure(${kind.name}${detail == null ? '' : ': $detail'})';
}

/// Converts arbitrary exceptions into a [PdfNovaFailure] without leaking content.
PdfNovaFailure asFailure(Object e, {FailureKind fallback = FailureKind.processingFailed}) {
  if (e is PdfNovaFailure) return e;
  final s = e.toString().toLowerCase();
  if (s.contains('password')) return PdfNovaFailure(FailureKind.incorrectPassword, detail: e.runtimeType.toString());
  if (s.contains('no space') || s.contains('enospc')) return PdfNovaFailure(FailureKind.outOfStorage, detail: e.runtimeType.toString());
  if (s.contains('filesystemexception') && s.contains('not found')) return PdfNovaFailure(FailureKind.fileNotFound, detail: e.runtimeType.toString());
  if (s.contains('socketexception') || s.contains('failed host lookup')) return PdfNovaFailure(FailureKind.networkUnavailable, detail: e.runtimeType.toString());
  return PdfNovaFailure(fallback, detail: e.runtimeType.toString());
}
