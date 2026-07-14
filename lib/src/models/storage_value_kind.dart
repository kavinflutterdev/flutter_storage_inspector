/// Supported value categories shown in the inspector UI.
enum StorageValueKind {
  string,
  integer,
  boolean,
  decimal,
  list,
  map,
  json,
  nullValue,
  unknown,
}

extension StorageValueKindX on StorageValueKind {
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
