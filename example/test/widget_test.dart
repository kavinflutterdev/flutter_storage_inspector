import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_storage_inspector/flutter_storage_inspector.dart';
import 'package:flutter_storage_inspector_example/main.dart';

void main() {
  testWidgets('renders the demo app shell', (tester) async {
    final controller = StorageInspectorController(
      adapters: const <StorageAdapter>[],
    );

    await tester.pumpWidget(ExampleApp(controller: controller));

    expect(find.text('Storage Inspector Demo'), findsOneWidget);
    expect(
      find.text('Debug local storage like a first-class tool.'),
      findsOneWidget,
    );
  });
}
