/// Aggregate information for a storage adapter snapshot.
final class StorageSummary {
  /// Creates summary metrics for a storage snapshot.
  const StorageSummary({
    required this.totalKeys,
    required this.estimatedSizeBytes,
    required this.lastRefresh,
  });

  /// Number of keys currently loaded.
  final int totalKeys;

  /// Estimated encoded storage size in bytes.
  final int estimatedSizeBytes;

  /// Timestamp of the last successful refresh.
  final DateTime lastRefresh;
}
