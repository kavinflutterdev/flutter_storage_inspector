import 'dart:async';

import 'package:get_storage/get_storage.dart';

import '../models/storage_item.dart';
import '../models/storage_item_mutation.dart';
import '../models/storage_snapshot.dart';
import '../models/storage_summary.dart';
import '../utils/storage_metrics.dart';
import '../utils/storage_value_codec.dart';
import 'storage_adapter.dart';

/// Adapter for GetStorage containers.
final class GetStorageAdapter extends StorageAdapter {
  /// Creates a GetStorage adapter for the given [container].
  GetStorageAdapter({this.container = 'GetStorage'})
    : _storage = GetStorage(container);

  /// The GetStorage container name to inspect.
  final String container;
  final GetStorage _storage;

  @override
  String get id => 'get_storage:$container';

  @override
  String get name =>
      container == 'GetStorage' ? 'GetStorage' : 'GetStorage - $container';

  @override
  bool get supportsLiveUpdates => true;

  /// Ensures the target GetStorage container is initialized.
  Future<void> ensureInitialized() => GetStorage.init(container);

  @override
  Future<StorageSnapshot> load() async {
    await ensureInitialized();
    final loadedAt = DateTime.now();
    final values = Map<String, dynamic>.from(_storage.getValues());
    final keys = values.keys.toList()..sort();
    final items = keys
        .map(
          (key) => StorageItem(
            storageId: id,
            storageName: name,
            key: key,
            value: values[key],
            kind: StorageValueCodec.inferKind(values[key]),
          ),
        )
        .toList(growable: false);

    return StorageSnapshot(
      storageId: id,
      storageName: name,
      items: items,
      loadedAt: loadedAt,
      summary: StorageSummary(
        totalKeys: items.length,
        estimatedSizeBytes: StorageMetrics.totalSize(items),
        lastRefresh: loadedAt,
      ),
      supportsLiveUpdates: true,
    );
  }

  @override
  Future<void> write(StorageItemMutation mutation) async {
    await ensureInitialized();
    await _storage.write(mutation.key, mutation.value);
  }

  @override
  Future<void> delete(String key) async {
    await ensureInitialized();
    await _storage.remove(key);
  }

  @override
  Future<void> clear() async {
    await ensureInitialized();
    await _storage.erase();
  }

  @override
  Stream<void> watch() {
    final controller = StreamController<void>.broadcast();
    final dispose = _storage.listen(() => controller.add(null));
    controller.onCancel = () {
      dispose();
    };
    return controller.stream;
  }
}
