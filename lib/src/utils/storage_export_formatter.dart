import '../models/storage_export_format.dart';
import '../models/storage_item.dart';
import '../models/storage_value_kind.dart';
import 'storage_value_codec.dart';

/// Converts storage items into clipboard-friendly export strings.
final class StorageExportFormatter {
  const StorageExportFormatter._();

  /// Formats [items] using the selected export [format].
  static String format(List<StorageItem> items, StorageExportFormat format) {
    switch (format) {
      case StorageExportFormat.json:
        return _toJson(items);
      case StorageExportFormat.csv:
        return _toCsv(items);
      case StorageExportFormat.txt:
        return _toTxt(items);
    }
  }

  static String _toJson(List<StorageItem> items) {
    final buffer = StringBuffer('{\n');
    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      buffer
        ..write('  "${item.key}": ')
        ..write(_jsonValue(item.value))
        ..write(index == items.length - 1 ? '\n' : ',\n');
    }
    buffer.write('}');
    return buffer.toString();
  }

  static String _toCsv(List<StorageItem> items) {
    final rows = <String>[
      'key,type,storage,value',
      for (final item in items)
        '"${_escape(item.key)}","${item.kind.label}","${_escape(item.storageName)}","${_escape(StorageValueCodec.formatCompact(item.value))}"',
    ];
    return rows.join('\n');
  }

  static String _toTxt(List<StorageItem> items) {
    return items
        .map(
          (item) =>
              '${item.key} [${item.kind.label}] = ${StorageValueCodec.formatPretty(item.value)}',
        )
        .join('\n\n');
  }

  static String _jsonValue(Object? value) {
    if (value == null) {
      return 'null';
    }
    if (value is String) {
      final decoded = StorageValueCodec.tryDecodeJson(value);
      if (decoded is List || decoded is Map) {
        return StorageValueCodec.formatPretty(decoded).replaceAll('\n', '\n  ');
      }
      return '"${_escape(value)}"';
    }
    if (value is List || value is Map) {
      return StorageValueCodec.formatPretty(value).replaceAll('\n', '\n  ');
    }
    return value.toString();
  }

  static String _escape(String value) {
    return value.replaceAll('"', '""');
  }
}
