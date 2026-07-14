import 'storage_value_kind.dart';

/// A single item loaded from a storage backend.
final class StorageItem {
  const StorageItem({
    required this.storageId,
    required this.storageName,
    required this.key,
    required this.value,
    required this.kind,
    this.updatedAt,
  });

  final String storageId;
  final String storageName;
  final String key;
  final Object? value;
  final StorageValueKind kind;
  final DateTime? updatedAt;

  StorageItem copyWith({
    Object? value = _sentinel,
    StorageValueKind? kind,
    Object? updatedAt = _sentinel,
  }) {
    return StorageItem(
      storageId: storageId,
      storageName: storageName,
      key: key,
      value: identical(value, _sentinel) ? this.value : value,
      kind: kind ?? this.kind,
      updatedAt:
          identical(updatedAt, _sentinel)
              ? this.updatedAt
              : updatedAt as DateTime?,
    );
  }
}

const Object _sentinel = Object();
