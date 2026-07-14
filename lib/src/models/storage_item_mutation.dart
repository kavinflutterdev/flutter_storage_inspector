/// A write request for a storage adapter.
final class StorageItemMutation {
  /// Creates a storage write mutation.
  const StorageItemMutation({required this.key, required this.value});

  /// Key that should be written or updated.
  final String key;

  /// New value that should be stored for [key].
  final Object? value;
}
