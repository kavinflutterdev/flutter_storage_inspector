import 'package:flutter_storage_inspector/flutter_storage_inspector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StorageValueCodec', () {
    test('infers json strings as JSON values', () {
      expect(
        StorageValueCodec.inferKind('{"enabled":true}'),
        StorageValueKind.json,
      );
    });

    test('parses edited list values from JSON', () {
      final value = StorageValueCodec.parseEditedValue(
        '["alpha","beta"]',
        StorageValueKind.list,
      );

      expect(value, isA<List<dynamic>>());
      expect((value as List<dynamic>).length, 2);
    });
  });
}
