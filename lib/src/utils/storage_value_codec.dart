import 'dart:convert';

import '../models/storage_item.dart';
import '../models/storage_value_kind.dart';

/// Helpers for value inference, formatting, and parsing.
final class StorageValueCodec {
  const StorageValueCodec._();

  static StorageValueKind inferKind(Object? value) {
    if (value == null) {
      return StorageValueKind.nullValue;
    }
    if (value is bool) {
      return StorageValueKind.boolean;
    }
    if (value is int) {
      return StorageValueKind.integer;
    }
    if (value is double) {
      return StorageValueKind.decimal;
    }
    if (value is List) {
      return StorageValueKind.list;
    }
    if (value is Map) {
      return StorageValueKind.map;
    }
    if (value is String) {
      final jsonValue = tryDecodeJson(value);
      if (jsonValue is Map || jsonValue is List) {
        return StorageValueKind.json;
      }
      return StorageValueKind.string;
    }
    return StorageValueKind.unknown;
  }

  static Object? tryDecodeJson(String value) {
    try {
      return jsonDecode(value);
    } on FormatException {
      return null;
    }
  }

  static String preview(Object? value) {
    final formatted = formatCompact(value);
    if (formatted.length <= 80) {
      return formatted;
    }
    return '${formatted.substring(0, 77)}...';
  }

  static String formatCompact(Object? value) {
    if (value == null) {
      return 'null';
    }
    if (value is String) {
      return value;
    }
    if (value is List<String>) {
      return '[${value.join(', ')}]';
    }
    if (value is List || value is Map) {
      return jsonEncode(value);
    }
    return value.toString();
  }

  static String formatPretty(Object? value) {
    if (value == null) {
      return 'null';
    }
    if (value is String) {
      final jsonValue = tryDecodeJson(value);
      if (jsonValue is Map || jsonValue is List) {
        return const JsonEncoder.withIndent('  ').convert(jsonValue);
      }
      return value;
    }
    if (value is List || value is Map) {
      return const JsonEncoder.withIndent('  ').convert(value);
    }
    return value.toString();
  }

  static Object? visualValue(StorageItem item) {
    if (item.kind == StorageValueKind.json && item.value is String) {
      return tryDecodeJson(item.value as String) ?? item.value;
    }
    return item.value;
  }

  static int estimatedSizeBytes(Object? value) {
    return utf8.encode(formatCompact(value)).length;
  }

  static int valueLength(Object? value) {
    if (value == null) {
      return 0;
    }
    if (value is String) {
      return value.length;
    }
    if (value is List || value is Map) {
      return utf8.encode(jsonEncode(value)).length;
    }
    return value.toString().length;
  }

  static String encodeForStringStorage(Object? value) {
    if (value == null) {
      return 'null';
    }
    if (value is String) {
      return value;
    }
    if (value is List || value is Map) {
      return jsonEncode(value);
    }
    return value.toString();
  }

  static Object? parseEditedValue(String input, StorageValueKind kind) {
    switch (kind) {
      case StorageValueKind.string:
        return input;
      case StorageValueKind.integer:
        return int.parse(input.trim());
      case StorageValueKind.boolean:
        final normalized = input.trim().toLowerCase();
        if (normalized == 'true') {
          return true;
        }
        if (normalized == 'false') {
          return false;
        }
        throw const FormatException('Boolean values must be true or false.');
      case StorageValueKind.decimal:
        return double.parse(input.trim());
      case StorageValueKind.list:
      case StorageValueKind.map:
      case StorageValueKind.json:
        final decoded = jsonDecode(input);
        if (kind == StorageValueKind.list && decoded is! List) {
          throw const FormatException('Expected a JSON list.');
        }
        if (kind == StorageValueKind.map && decoded is! Map) {
          throw const FormatException('Expected a JSON object.');
        }
        return decoded;
      case StorageValueKind.nullValue:
        return null;
      case StorageValueKind.unknown:
        return input;
    }
  }
}
