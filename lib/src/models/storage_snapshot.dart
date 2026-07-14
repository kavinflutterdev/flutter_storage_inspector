import 'storage_item.dart';
import 'storage_summary.dart';

/// The latest loaded state for one storage adapter.
final class StorageSnapshot {
  const StorageSnapshot({
    required this.storageId,
    required this.storageName,
    required this.items,
    required this.loadedAt,
    required this.summary,
    this.errorMessage,
    this.supportsEditing = true,
    this.supportsClearing = true,
    this.supportsLiveUpdates = false,
  });

  final String storageId;
  final String storageName;
  final List<StorageItem> items;
  final DateTime loadedAt;
  final StorageSummary summary;
  final String? errorMessage;
  final bool supportsEditing;
  final bool supportsClearing;
  final bool supportsLiveUpdates;

  bool get hasError => errorMessage != null;
}
