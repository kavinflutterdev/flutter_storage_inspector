import 'storage_item.dart';
import 'storage_summary.dart';

/// The latest loaded state for one storage adapter.
final class StorageSnapshot {
  /// Creates a snapshot of a storage adapter's current state.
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

  /// Stable adapter identifier for this snapshot.
  final String storageId;

  /// Human-readable storage name shown in the UI.
  final String storageName;

  /// Values currently loaded from the storage backend.
  final List<StorageItem> items;

  /// Timestamp when the snapshot was loaded.
  final DateTime loadedAt;

  /// Summary information displayed in dashboard cards.
  final StorageSummary summary;

  /// Error description when the snapshot could not be loaded.
  final String? errorMessage;

  /// Whether individual values can be edited.
  final bool supportsEditing;

  /// Whether the full storage can be cleared.
  final bool supportsClearing;

  /// Whether the storage supports live update notifications.
  final bool supportsLiveUpdates;

  /// Whether the snapshot represents a load failure.
  bool get hasError => errorMessage != null;
}
