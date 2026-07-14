import '../adapters/flutter_secure_storage_adapter.dart';
import '../adapters/get_storage_adapter.dart';
import '../adapters/hive_adapter.dart';
import '../adapters/shared_preferences_adapter.dart';
import '../adapters/shared_preferences_async_adapter.dart';
import '../adapters/storage_adapter.dart';

/// Convenience factory methods for common adapter sets.
final class StorageInspectorAdapters {
  const StorageInspectorAdapters._();

  /// Returns a common starter adapter set for the inspector.
  static List<StorageAdapter> defaults({
    bool includeSharedPreferences = true,
    bool includeSharedPreferencesAsync = true,
    bool includeSecureStorage = true,
    List<String> getStorageContainers = const <String>[],
    List<String> hiveBoxes = const <String>[],
  }) {
    return <StorageAdapter>[
      if (includeSharedPreferences) const SharedPreferencesAdapter(),
      if (includeSharedPreferencesAsync) SharedPreferencesAsyncAdapter(),
      for (final container in getStorageContainers)
        GetStorageAdapter(container: container),
      if (includeSecureStorage) FlutterSecureStorageAdapter(),
      for (final boxName in hiveBoxes) HiveAdapter(boxName: boxName),
    ];
  }
}
