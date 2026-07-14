import '../models/storage_item.dart';
import 'storage_value_codec.dart';

/// UI-friendly metrics and formatting helpers.
final class StorageMetrics {
  const StorageMetrics._();

  /// Returns the total estimated encoded size for [items].
  static int totalSize(Iterable<StorageItem> items) {
    return items.fold<int>(
      0,
      (sum, item) => sum + StorageValueCodec.estimatedSizeBytes(item.value),
    );
  }

  /// Formats [bytes] into a compact human-readable string.
  static String formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
