/// A write request for a storage adapter.
final class StorageItemMutation {
  const StorageItemMutation({required this.key, required this.value});

  final String key;
  final Object? value;
}
