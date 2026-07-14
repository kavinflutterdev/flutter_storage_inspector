import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_storage_inspector_example/main.dart';

void main() {
  testWidgets('renders the package scaffold message', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.text('Storage Inspector Example'), findsOneWidget);
    expect(find.text('Package scaffold ready'), findsOneWidget);
    expect(find.text('Package: flutter_storage_inspector'), findsOneWidget);
  });
}
