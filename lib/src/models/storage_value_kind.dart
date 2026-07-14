/// Supported value categories shown in the inspector UI.
enum StorageValueKind {
  /// A plain string value.
  string,

  /// An integer value.
  integer,

  /// A boolean value.
  boolean,

  /// A floating-point value.
  decimal,

  /// A list-like value.
  list,

  /// A map-like value.
  map,

  /// A JSON string that decodes to a map or list.
  json,

  /// An explicit `null` value.
  nullValue,

  /// A value that does not fit a known category.
  unknown,
}

/// Labels for [StorageValueKind] values.
extension StorageValueKindX on StorageValueKind {
  /// Human-readable label for the value kind.
  String get label {
    switch (this) {
      case StorageValueKind.string:
        return 'String';
      case StorageValueKind.integer:
        return 'int';
      case StorageValueKind.boolean:
        return 'bool';
      case StorageValueKind.decimal:
        return 'double';
      case StorageValueKind.list:
        return 'List';
      case StorageValueKind.map:
        return 'Map';
      case StorageValueKind.json:
        return 'JSON';
      case StorageValueKind.nullValue:
        return 'Null';
      case StorageValueKind.unknown:
        return 'Unknown';
    }
  }
}
