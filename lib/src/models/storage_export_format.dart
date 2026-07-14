/// Export formats supported by the inspector.
enum StorageExportFormat { json, csv, txt }

extension StorageExportFormatX on StorageExportFormat {
  String get label {
    switch (this) {
      case StorageExportFormat.json:
        return 'JSON';
      case StorageExportFormat.csv:
        return 'CSV';
      case StorageExportFormat.txt:
        return 'TXT';
    }
  }
}
