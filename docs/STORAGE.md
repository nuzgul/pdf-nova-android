# Where PDF NOVA saves files

Every result is saved twice:

1. **Private library** (`<app documents>/library`, no permission). The app works from this copy: Files tab,
   viewer, tools, search. Deleting or renaming in PDF NOVA changes only this copy.
2. **User-visible copy**, so files can be found in the phone's file manager and other apps:

```
Documents/
  PDF NOVA/            ← AppConfig.storageFolderName (dart-define PDFNOVA_STORAGE_FOLDER, default = app name)
    PDF/  Scans/  Signed/  Word/  Excel/  PowerPoint/  CSV/  Images/  Converted/  Exports/
```

Routing (`lib/core/files/output_folders.dart`, `outputFolderFor`): scans → `Scans`, signed → `Signed`, then by
extension: PDF → `PDF`, DOCX → `Word`, XLSX → `Excel`, PPTX → `PowerPoint`, CSV → `CSV`, JPG/PNG → `Images`,
TXT → `Converted`, anything else → `Exports`. Temporary files never go here (see TEMP_FILE_POLICY.md).

## How it's written (no storage permission)

| Setting (Settings → Default save location) | Android 10+ | Android 7–9 |
|---|---|---|
| **Documents/PDF NOVA** (default) | MediaStore `Files`, `RELATIVE_PATH = Documents/PDF NOVA/<Sub>` (`Download/…` if a device refuses Documents) | not available without a permission: the first save asks once for a folder with the system picker |
| **Choose a folder…** | Storage Access Framework tree, permission persisted; subfolders created inside it | same |
| **Only inside PDF NOVA** | nothing is copied | same |

`MANAGE_EXTERNAL_STORAGE` and `WRITE_EXTERNAL_STORAGE` are not used (the manifest removes the latter).
Native code: `android/app/src/main/kotlin/com/pdfnova/app/PublicStorage.kt`. Dart: `PlatformBridge.publish`,
`lib/features/files/save_location.dart`.

Per file, the result screen's **Save to device** opens the system "Save as" dialog to put a copy anywhere else.

## Renaming the folder (rebranding)

Change `AppConfig.storageFolderName` (or build with `--dart-define=PDFNOVA_STORAGE_FOLDER=NewName`). On the next
launch `migrateStorageFolder` moves the files PDF NOVA created under `Documents/<old>` to `Documents/<new>`
(MediaStore `RELATIVE_PATH` update; Android only lets an app move files it created, so files from before a
reinstall stay where they are). The name last written to is kept in the `publishedFolder` setting.

## Known limits

- The visible copy is a copy: renaming or deleting a document inside PDF NOVA doesn't touch it.
- If the user revokes access to a picked folder (or deletes it), saving says so and asks to choose it again;
  the library copy is always saved.
