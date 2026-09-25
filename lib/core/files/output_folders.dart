import 'package:path/path.dart' as p;

import '../config/app_config.dart';
import '../settings/app_settings.dart';
import 'document_repository.dart' show SourceType;

/// Subfolders of the user-visible storage folder (Documents/Paperly/…). Names are shown in file managers.
enum OutputFolder {
  pdf('PDF'),
  scans('Scans'),
  word('Word'),
  excel('Excel'),
  powerPoint('PowerPoint'),
  csv('CSV'),
  images('Images'),
  converted('Converted'),
  signed('Signed'),
  exports('Exports');

  const OutputFolder(this.dirName);
  final String dirName;
}

/// Where a saved file goes: scans and signed documents have their own folders, everything else by file type.
OutputFolder outputFolderFor(String fileName, SourceType source) {
  if (source == SourceType.scan) return OutputFolder.scans;
  if (source == SourceType.signed) return OutputFolder.signed;
  return switch (p.extension(fileName).toLowerCase()) {
    '.pdf' => OutputFolder.pdf,
    '.docx' || '.doc' || '.odt' || '.rtf' => OutputFolder.word,
    '.xlsx' || '.xls' || '.ods' => OutputFolder.excel,
    '.pptx' || '.ppt' || '.odp' => OutputFolder.powerPoint,
    '.csv' => OutputFolder.csv,
    '.jpg' || '.jpeg' || '.png' || '.webp' => OutputFolder.images,
    '.txt' || '.md' || '.html' || '.json' => OutputFolder.converted,
    _ => OutputFolder.exports,
  };
}

/// The folder a file is written to, relative to Documents (or to the picked folder): "Paperly/Scans" or "Scans".
String publishDir(AppSettings s, OutputFolder f) => s.saveTarget == SaveTarget.folder ? f.dirName : '${AppConfig.storageFolderName}/${f.dirName}';

/// The save location as shown in Settings, e.g. "Documents/Paperly"; null = only inside the app.
String? saveLocationLabel(AppSettings s) => switch (s.saveTarget) {
  SaveTarget.documents => 'Documents/${AppConfig.storageFolderName}',
  SaveTarget.folder => s.saveFolderUri == null ? null : (s.saveFolderLabel ?? 'Folder'),
  SaveTarget.appOnly => null,
};

/// Android 9 and older have no permission-free Documents folder: the user picks a folder once instead.
bool needsFolderPick(AppSettings s, int sdkInt) => s.saveTarget == SaveTarget.documents && sdkInt > 0 && sdkInt < 29;
