/// Export formats supported by the inspector.
enum StorageExportFormat {
  /// JavaScript Object Notation export.
  json,

  /// Comma-separated values export.
  csv,

  /// Plain text export.
  txt,
}

/// Labels for [StorageExportFormat] values.
extension StorageExportFormatX on StorageExportFormat {
  /// Human-readable label for the export format.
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
