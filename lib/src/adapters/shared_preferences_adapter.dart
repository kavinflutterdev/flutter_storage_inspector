import 'package:shared_preferences/shared_preferences.dart';

import '../models/storage_item.dart';
import '../models/storage_item_mutation.dart';
import '../models/storage_snapshot.dart';
import '../models/storage_summary.dart';
import '../utils/storage_metrics.dart';
import '../utils/storage_value_codec.dart';
import 'storage_adapter.dart';

/// Adapter for the legacy cached SharedPreferences API.
final class SharedPreferencesAdapter extends StorageAdapter {
  /// Creates a SharedPreferences adapter.
  const SharedPreferencesAdapter();

  @override
  String get id => 'shared_preferences';

  @override
  String get name => 'SharedPreferences';

  @override
  Future<StorageSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();
    final loadedAt = DateTime.now();
    final items = prefs.getKeys().toList()..sort();

    final storageItems = items
        .map(
          (key) => StorageItem(
            storageId: id,
            storageName: name,
            key: key,
            value: prefs.get(key),
            kind: StorageValueCodec.inferKind(prefs.get(key)),
          ),
        )
        .toList(growable: false);

    return StorageSnapshot(
      storageId: id,
      storageName: name,
      items: storageItems,
      loadedAt: loadedAt,
      summary: StorageSummary(
        totalKeys: storageItems.length,
        estimatedSizeBytes: StorageMetrics.totalSize(storageItems),
        lastRefresh: loadedAt,
      ),
      supportsLiveUpdates: false,
    );
  }

  @override
  Future<void> write(StorageItemMutation mutation) async {
    final prefs = await SharedPreferences.getInstance();
    await _setValue(
      setBool: prefs.setBool,
      setDouble: prefs.setDouble,
      setInt: prefs.setInt,
      setString: prefs.setString,
      setStringList: prefs.setStringList,
      mutation: mutation,
    );
  }

  @override
  Future<void> delete(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

Future<void> _setValue({
  required Future<bool> Function(String key, bool value) setBool,
  required Future<bool> Function(String key, double value) setDouble,
  required Future<bool> Function(String key, int value) setInt,
  required Future<bool> Function(String key, String value) setString,
  required Future<bool> Function(String key, List<String> value) setStringList,
  required StorageItemMutation mutation,
}) async {
  final value = mutation.value;
  if (value == null) {
    await setString(mutation.key, 'null');
    return;
  }
  if (value is bool) {
    await setBool(mutation.key, value);
    return;
  }
  if (value is int) {
    await setInt(mutation.key, value);
    return;
  }
  if (value is double) {
    await setDouble(mutation.key, value);
    return;
  }
  if (value is List<String>) {
    await setStringList(mutation.key, value);
    return;
  }
  if (value is String) {
    await setString(mutation.key, value);
    return;
  }
  await setString(
    mutation.key,
    StorageValueCodec.encodeForStringStorage(value),
  );
}
