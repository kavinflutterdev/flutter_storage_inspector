import 'dart:async';

import 'package:flutter_storage_inspector/flutter_storage_inspector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('filters and sorts visible items', () async {
    final adapter = _FakeStorageAdapter(
      snapshot: StorageSnapshot(
        storageId: 'fake',
        storageName: 'Fake',
        items: const <StorageItem>[
          StorageItem(
            storageId: 'fake',
            storageName: 'Fake',
            key: 'beta',
            value: 2,
            kind: StorageValueKind.integer,
          ),
          StorageItem(
            storageId: 'fake',
            storageName: 'Fake',
            key: 'alpha',
            value: '{"flag":true}',
            kind: StorageValueKind.json,
          ),
        ],
        loadedAt: DateTime(2026, 1, 1),
        summary: StorageSummary(
          totalKeys: 2,
          estimatedSizeBytes: 18,
          lastRefresh: DateTime(2026, 1, 1),
        ),
      ),
    );

    final controller = StorageInspectorController(
      adapters: <StorageAdapter>[adapter],
    );
    await controller.initialize();
    controller.setSearchQuery('alpha');
    controller.setSortOption(StorageSortOption.alphabetical);

    expect(controller.visibleItems, hasLength(1));
    expect(controller.visibleItems.single.key, 'alpha');
  });
}

final class _FakeStorageAdapter extends StorageAdapter {
  _FakeStorageAdapter({required this.snapshot});

  final StorageSnapshot snapshot;

  @override
  String get id => snapshot.storageId;

  @override
  String get name => snapshot.storageName;

  @override
  Future<StorageSnapshot> load() async => snapshot;

  @override
  Future<void> write(StorageItemMutation mutation) async {}

  @override
  Future<void> delete(String key) async {}

  @override
  Future<void> clear() async {}

  @override
  Stream<void> watch() => const Stream<void>.empty();
}
