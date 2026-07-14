import '../models/storage_item_mutation.dart';
import '../models/storage_snapshot.dart';

/// Contract implemented by each supported storage backend.
abstract class StorageAdapter {
  const StorageAdapter();

  String get id;
  String get name;
  bool get supportsEditing => true;
  bool get supportsClearing => true;
  bool get supportsLiveUpdates => false;

  Future<StorageSnapshot> load();
  Future<void> write(StorageItemMutation mutation);
  Future<void> delete(String key);
  Future<void> clear();

  Stream<void> watch() => const Stream<void>.empty();
}
