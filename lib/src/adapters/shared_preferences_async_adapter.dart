import 'package:shared_preferences/shared_preferences.dart';

import '../models/storage_item.dart';
import '../models/storage_item_mutation.dart';
import '../models/storage_snapshot.dart';
import '../models/storage_summary.dart';
import '../utils/storage_metrics.dart';
import '../utils/storage_value_codec.dart';
import 'storage_adapter.dart';

/// Adapter for the asynchronous SharedPreferences API.
final class SharedPreferencesAsyncAdapter extends StorageAdapter {
  /// Creates a SharedPreferences Async adapter.
  SharedPreferencesAsyncAdapter() : _preferences = SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  String get id => 'shared_preferences_async';

  @override
  String get name => 'SharedPreferences Async';

  @override
  Future<StorageSnapshot> load() async {
    final loadedAt = DateTime.now();
    final values = await _preferences.getAll();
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
  Future<void> write(StorageItemMutation mutation) async {
    final value = mutation.value;
    if (value == null) {
      await _preferences.setString(mutation.key, 'null');
      return;
    }
    if (value is bool) {
      await _preferences.setBool(mutation.key, value);
      return;
    }
    if (value is int) {
      await _preferences.setInt(mutation.key, value);
      return;
    }
    if (value is double) {
      await _preferences.setDouble(mutation.key, value);
      return;
    }
    if (value is List<String>) {
      await _preferences.setStringList(mutation.key, value);
      return;
    }
    if (value is String) {
      await _preferences.setString(mutation.key, value);
      return;
    }
    await _preferences.setString(
      mutation.key,
      StorageValueCodec.encodeForStringStorage(value),
    );
  }

  @override
  Future<void> delete(String key) => _preferences.remove(key);

  @override
  Future<void> clear() => _preferences.clear();
}
