import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/storage_item.dart';
import '../models/storage_item_mutation.dart';
import '../models/storage_snapshot.dart';
import '../models/storage_summary.dart';
import '../utils/storage_metrics.dart';
import '../utils/storage_value_codec.dart';
import 'storage_adapter.dart';

/// Adapter for a single Hive box.
final class HiveAdapter extends StorageAdapter {
  /// Creates a Hive adapter for the provided [boxName].
  HiveAdapter({required this.boxName});

  /// The Hive box name to inspect.
  final String boxName;
  Box<dynamic>? _box;

  @override
  String get id => 'hive:$boxName';

  @override
  String get name => 'Hive - $boxName';

  @override
  bool get supportsLiveUpdates => true;

  Future<Box<dynamic>> _resolveBox() async {
    if (_box?.isOpen ?? false) {
      return _box!;
    }
    _box =
        Hive.isBoxOpen(boxName)
            ? Hive.box<dynamic>(boxName)
            : await Hive.openBox<dynamic>(boxName);
    return _box!;
  }

  @override
  Future<StorageSnapshot> load() async {
    final box = await _resolveBox();
    final loadedAt = DateTime.now();
    final keys =
        box.keys.toList()
          ..sort((left, right) => left.toString().compareTo(right.toString()));
    final items = keys
        .map(
          (key) => StorageItem(
            storageId: id,
            storageName: name,
            key: key.toString(),
            value: box.get(key),
            kind: StorageValueCodec.inferKind(box.get(key)),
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
    final box = await _resolveBox();
    await box.put(mutation.key, mutation.value);
  }

  @override
  Future<void> delete(String key) async {
    final box = await _resolveBox();
    await box.delete(key);
  }

  @override
  Future<void> clear() async {
    final box = await _resolveBox();
    await box.clear();
  }

  @override
  Stream<void> watch() async* {
    final box = await _resolveBox();
    yield* box.watch().map((_) {});
  }
}
