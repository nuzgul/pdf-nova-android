import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/files/output_folders.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';

void main() {
  test('outputs are routed to their subfolder', () {
    expect(outputFolderFor('Scan.pdf', SourceType.scan), OutputFolder.scans);
    expect(outputFolderFor('Contract signed.pdf', SourceType.signed), OutputFolder.signed);
    expect(outputFolderFor('Report compressed.pdf', SourceType.compressed), OutputFolder.pdf);
    expect(outputFolderFor('Photos.pdf', SourceType.converted), OutputFolder.pdf);
    expect(outputFolderFor('Letter.docx', SourceType.converted), OutputFolder.word);
    expect(outputFolderFor('Prices.XLSX', SourceType.converted), OutputFolder.excel);
    expect(outputFolderFor('Deck.pptx', SourceType.converted), OutputFolder.powerPoint);
    expect(outputFolderFor('Table page 2.csv', SourceType.converted), OutputFolder.csv);
    expect(outputFolderFor('Page 1.jpg', SourceType.converted), OutputFolder.images);
    expect(outputFolderFor('Page 1.png', SourceType.converted), OutputFolder.images);
    expect(outputFolderFor('Report.txt', SourceType.converted), OutputFolder.converted);
    expect(outputFolderFor('archive.zip', SourceType.edited), OutputFolder.exports);
  });

  test('folder names come from one setting, never hardcoded per call site', () {
    const s = AppSettings();
    expect(s.saveTarget, SaveTarget.documents, reason: 'visible Documents folder by default');
    expect(publishDir(s, OutputFolder.scans), '${AppConfig.storageFolderName}/Scans');
    expect(saveLocationLabel(s), 'Documents/${AppConfig.storageFolderName}');
    final picked = s.copyWith(saveTarget: SaveTarget.folder, saveFolderUri: () => 'content://tree/x', saveFolderLabel: () => 'Documents/Work');
    expect(publishDir(picked, OutputFolder.word), 'Word', reason: 'subfolders go straight into the picked folder');
    expect(saveLocationLabel(picked), 'Documents/Work');
    expect(saveLocationLabel(s.copyWith(saveTarget: SaveTarget.appOnly)), isNull);
  });

  test('default save location survives a settings round trip', () {
    final s = const AppSettings().copyWith(saveTarget: SaveTarget.folder, saveFolderUri: () => 'content://t', saveFolderLabel: () => 'SD card/Scans', publishedFolder: 'PDF NOVA');
    final back = AppSettings.fromMap(s.toMap());
    expect((back.saveTarget, back.saveFolderUri, back.saveFolderLabel, back.publishedFolder), (SaveTarget.folder, 'content://t', 'SD card/Scans', 'PDF NOVA'));
    expect(AppSettings.fromMap(const {}).saveTarget, SaveTarget.documents);
  });

  test('Android 9 and older pick a folder once instead of Documents', () {
    const s = AppSettings();
    expect(needsFolderPick(s, 28), isTrue);
    expect(needsFolderPick(s, 29), isFalse);
    expect(needsFolderPick(s, 0), isFalse, reason: 'not Android');
    expect(needsFolderPick(s.copyWith(saveTarget: SaveTarget.folder), 26), isFalse);
  });
}
