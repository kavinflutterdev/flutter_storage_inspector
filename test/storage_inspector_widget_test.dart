import 'package:flutter/material.dart';
import 'package:flutter_storage_inspector/flutter_storage_inspector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the overlay from the floating bubble', (tester) async {
    final controller = StorageInspectorController(
      adapters: <StorageAdapter>[_WidgetTestAdapter()],
      autoRefreshInterval: Duration.zero,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: StorageInspector(
          adapters: const <StorageAdapter>[_WidgetTestAdapter()],
          controller: controller,
          options: const StorageInspectorOptions(showBubble: true),
          child: const Scaffold(body: Center(child: Text('Demo Child'))),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.storage_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Storage Inspector'), findsOneWidget);
    expect(find.text('demo_key'), findsOneWidget);
  });
}

final class _WidgetTestAdapter extends StorageAdapter {
  const _WidgetTestAdapter();

  @override
  String get id => 'widget';

  @override
  String get name => 'Widget Adapter';

  @override
  Future<StorageSnapshot> load() async {
    return StorageSnapshot(
      storageId: id,
      storageName: name,
      items: const <StorageItem>[
        StorageItem(
          storageId: 'widget',
          storageName: 'Widget Adapter',
          key: 'demo_key',
          value: 'demo-value',
          kind: StorageValueKind.string,
        ),
      ],
      loadedAt: DateTime(2026, 1, 1),
      summary: StorageSummary(
        totalKeys: 1,
        estimatedSizeBytes: 10,
        lastRefresh: DateTime(2026, 1, 1),
      ),
    );
  }

  @override
  Future<void> write(StorageItemMutation mutation) async {}

  @override
  Future<void> delete(String key) async {}

  @override
  Future<void> clear() async {}
}
