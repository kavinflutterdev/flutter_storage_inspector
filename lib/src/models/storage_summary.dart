/// Aggregate information for a storage adapter snapshot.
final class StorageSummary {
  const StorageSummary({
    required this.totalKeys,
    required this.estimatedSizeBytes,
    required this.lastRefresh,
  });

  final int totalKeys;
  final int estimatedSizeBytes;
  final DateTime lastRefresh;
}
