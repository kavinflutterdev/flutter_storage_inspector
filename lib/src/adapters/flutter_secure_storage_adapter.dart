import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/storage_item.dart';
import '../models/storage_item_mutation.dart';
import '../models/storage_snapshot.dart';
import '../models/storage_summary.dart';
import '../utils/storage_metrics.dart';
import '../utils/storage_value_codec.dart';
import 'storage_adapter.dart';

/// Adapter for Flutter Secure Storage.
final class FlutterSecureStorageAdapter extends StorageAdapter {
  /// Creates a secure storage adapter.
  FlutterSecureStorageAdapter({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  String get id => 'flutter_secure_storage';

  @override
  String get name => 'Secure Storage';

  @override
  Future<StorageSnapshot> load() async {
    final loadedAt = DateTime.now();
    final values = await _storage.readAll();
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
    );
  }

  @override
  Future<void> write(StorageItemMutation mutation) {
    return _storage.write(
      key: mutation.key,
      value: StorageValueCodec.encodeForStringStorage(mutation.value),
    );
  }

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> clear() => _storage.deleteAll();
}
