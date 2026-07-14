import 'storage_value_kind.dart';

/// A single item loaded from a storage backend.
final class StorageItem {
  /// Creates a storage item model.
  const StorageItem({
    required this.storageId,
    required this.storageName,
    required this.key,
    required this.value,
    required this.kind,
    this.updatedAt,
  });

  /// Stable identifier of the adapter that loaded this item.
  final String storageId;

  /// Human-readable name of the storage source.
  final String storageName;

  /// Key used to access the stored value.
  final String key;

  /// Current raw value loaded from storage.
  final Object? value;

  /// Inferred value kind used for filtering and editing.
  final StorageValueKind kind;

  /// Optional timestamp for the most recent update, when available.
  final DateTime? updatedAt;

  /// Returns a copy of this item with the provided fields replaced.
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
