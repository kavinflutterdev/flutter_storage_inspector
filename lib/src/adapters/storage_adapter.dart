import '../models/storage_item_mutation.dart';
import '../models/storage_snapshot.dart';

/// Contract implemented by each supported storage backend.
abstract class StorageAdapter {
  /// Creates a storage adapter contract.
  const StorageAdapter();

  /// Stable identifier used to group values from this adapter.
  String get id;

  /// Human-readable storage name shown in the UI.
  String get name;

  /// Whether the adapter supports editing individual values.
  bool get supportsEditing => true;

  /// Whether the adapter supports clearing the entire storage.
  bool get supportsClearing => true;

  /// Whether the adapter can emit change notifications for live refresh.
  bool get supportsLiveUpdates => false;

  /// Loads the latest storage snapshot for this adapter.
  Future<StorageSnapshot> load();

  /// Writes a new value for the given mutation payload.
  Future<void> write(StorageItemMutation mutation);

  /// Deletes the value associated with [key].
  Future<void> delete(String key);

  /// Removes every value managed by this adapter.
  Future<void> clear();

  /// Emits a notification whenever the underlying storage changes.
  Stream<void> watch() => const Stream<void>.empty();
}
