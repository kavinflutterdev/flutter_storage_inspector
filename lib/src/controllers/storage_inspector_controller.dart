import 'dart:async';

import 'package:flutter/foundation.dart';

import '../adapters/storage_adapter.dart';
import '../extensions/iterable_extensions.dart';
import '../models/storage_export_format.dart';
import '../models/storage_item.dart';
import '../models/storage_item_mutation.dart';
import '../models/storage_snapshot.dart';
import '../models/storage_sort_option.dart';
import '../models/storage_summary.dart';
import '../models/storage_value_kind.dart';
import '../utils/storage_export_formatter.dart';
import '../utils/storage_value_codec.dart';

/// Coordinates loading, filtering, sorting, and mutations for the UI.
final class StorageInspectorController extends ChangeNotifier {
  StorageInspectorController({
    required List<StorageAdapter> adapters,
    this.autoRefreshInterval = const Duration(seconds: 2),
  }) : _adapters = List<StorageAdapter>.unmodifiable(adapters);

  final List<StorageAdapter> _adapters;
  final Duration autoRefreshInterval;
  final List<StreamSubscription<void>> _subscriptions =
      <StreamSubscription<void>>[];

  Timer? _pollingTimer;
  List<StorageSnapshot> _snapshots = const <StorageSnapshot>[];
  bool _isLoading = false;
  int _selectedStorageIndex = 0;
  String _searchQuery = '';
  Set<StorageValueKind> _activeKinds = <StorageValueKind>{};
  StorageSortOption _sortOption = StorageSortOption.alphabetical;
  StorageItem? _selectedItem;

  List<StorageAdapter> get adapters => _adapters;
  List<StorageSnapshot> get snapshots => _snapshots;
  bool get isLoading => _isLoading;
  int get selectedStorageIndex => _selectedStorageIndex;
  String get searchQuery => _searchQuery;
  Set<StorageValueKind> get activeKinds => _activeKinds;
  StorageSortOption get sortOption => _sortOption;
  StorageItem? get selectedItem => _selectedItem;

  StorageSnapshot? get currentSnapshot =>
      _snapshots.isEmpty
          ? null
          : _snapshots[_selectedStorageIndex.clamp(0, _snapshots.length - 1)];

  List<StorageItem> get visibleItems {
    final items = List<StorageItem>.from(
      currentSnapshot?.items ?? const <StorageItem>[],
    );
    final filtered = items
        .where(_matchesQueryAndFilters)
        .toList(growable: false);
    filtered.sort(_compareItems);
    return filtered;
  }

  Future<void> initialize() async {
    await refreshAll();
    await _bindLiveUpdates();
    if (autoRefreshInterval > Duration.zero) {
      _pollingTimer = Timer.periodic(autoRefreshInterval, (_) {
        unawaited(refreshAll(silent: true));
      });
    }
  }

  Future<void> _bindLiveUpdates() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    for (final adapter in _adapters.where(
      (adapter) => adapter.supportsLiveUpdates,
    )) {
      _subscriptions.add(
        adapter.watch().listen((_) {
          unawaited(refreshStorage(adapter.id, silent: true));
        }),
      );
    }
  }

  Future<void> refreshAll({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    final nextSnapshots = <StorageSnapshot>[];
    for (final adapter in _adapters) {
      try {
        nextSnapshots.add(await adapter.load());
      } catch (error) {
        nextSnapshots.add(
          StorageSnapshot(
            storageId: adapter.id,
            storageName: adapter.name,
            items: const <StorageItem>[],
            loadedAt: DateTime.now(),
            summary: StorageSummary(
              totalKeys: 0,
              estimatedSizeBytes: 0,
              lastRefresh: DateTime.now(),
            ),
            errorMessage: error.toString(),
            supportsEditing: adapter.supportsEditing,
            supportsClearing: adapter.supportsClearing,
            supportsLiveUpdates: adapter.supportsLiveUpdates,
          ),
        );
      }
    }

    _snapshots = nextSnapshots;
    if (_selectedStorageIndex >= _snapshots.length) {
      _selectedStorageIndex = _snapshots.isEmpty ? 0 : _snapshots.length - 1;
    }
    _reselectCurrentItem();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshStorage(String storageId, {bool silent = false}) async {
    final adapter = _adapters.firstWhereOrNull(
      (candidate) => candidate.id == storageId,
    );
    if (adapter == null) {
      return;
    }
    final index = _snapshots.indexWhere(
      (snapshot) => snapshot.storageId == storageId,
    );
    if (index == -1) {
      await refreshAll(silent: silent);
      return;
    }
    try {
      final snapshot = await adapter.load();
      _snapshots = List<StorageSnapshot>.from(_snapshots)..[index] = snapshot;
      _reselectCurrentItem();
      if (!silent) {
        notifyListeners();
      } else {
        notifyListeners();
      }
    } catch (error) {
      _snapshots = List<StorageSnapshot>.from(_snapshots)
        ..[index] = StorageSnapshot(
          storageId: adapter.id,
          storageName: adapter.name,
          items: const <StorageItem>[],
          loadedAt: DateTime.now(),
          summary: StorageSummary(
            totalKeys: 0,
            estimatedSizeBytes: 0,
            lastRefresh: DateTime.now(),
          ),
          errorMessage: error.toString(),
          supportsEditing: adapter.supportsEditing,
          supportsClearing: adapter.supportsClearing,
          supportsLiveUpdates: adapter.supportsLiveUpdates,
        );
      notifyListeners();
    }
  }

  void selectStorage(int index) {
    _selectedStorageIndex = index;
    _selectedItem = null;
    notifyListeners();
  }

  void selectItem(StorageItem? item) {
    _selectedItem = item;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value.trim().toLowerCase();
    notifyListeners();
  }

  void toggleKind(StorageValueKind kind) {
    if (_activeKinds.contains(kind)) {
      _activeKinds = Set<StorageValueKind>.from(_activeKinds)..remove(kind);
    } else {
      _activeKinds = Set<StorageValueKind>.from(_activeKinds)..add(kind);
    }
    notifyListeners();
  }

  void clearFilters() {
    _activeKinds = <StorageValueKind>{};
    notifyListeners();
  }

  void setSortOption(StorageSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  Future<void> updateItem(StorageItem item, Object? value) async {
    final adapter = _adapters.firstWhereOrNull(
      (candidate) => candidate.id == item.storageId,
    );
    if (adapter == null) {
      return;
    }
    await adapter.write(StorageItemMutation(key: item.key, value: value));
    await refreshStorage(item.storageId);
    _selectedItem = visibleItems.firstWhereOrNull(
      (candidate) => candidate.key == item.key,
    );
    notifyListeners();
  }

  Future<void> deleteItem(StorageItem item) async {
    final adapter = _adapters.firstWhereOrNull(
      (candidate) => candidate.id == item.storageId,
    );
    if (adapter == null) {
      return;
    }
    await adapter.delete(item.key);
    _selectedItem = null;
    await refreshStorage(item.storageId);
  }

  Future<void> clearCurrentStorage() async {
    final snapshot = currentSnapshot;
    if (snapshot == null) {
      return;
    }
    final adapter = _adapters.firstWhereOrNull(
      (candidate) => candidate.id == snapshot.storageId,
    );
    if (adapter == null) {
      return;
    }
    await adapter.clear();
    _selectedItem = null;
    await refreshStorage(snapshot.storageId);
  }

  String exportCurrentStorage(StorageExportFormat format) {
    return StorageExportFormatter.format(visibleItems, format);
  }

  bool _matchesQueryAndFilters(StorageItem item) {
    if (_activeKinds.isNotEmpty && !_activeKinds.contains(item.kind)) {
      return false;
    }
    if (_searchQuery.isEmpty) {
      return true;
    }
    final haystacks = <String>[
      item.key.toLowerCase(),
      item.storageName.toLowerCase(),
      StorageValueCodec.formatCompact(item.value).toLowerCase(),
    ];
    return haystacks.any((value) => value.contains(_searchQuery));
  }

  int _compareItems(StorageItem left, StorageItem right) {
    switch (_sortOption) {
      case StorageSortOption.alphabetical:
        return left.key.toLowerCase().compareTo(right.key.toLowerCase());
      case StorageSortOption.recentlyUpdated:
        return (right.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(
              left.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            );
      case StorageSortOption.largestValue:
        return StorageValueCodec.estimatedSizeBytes(
          right.value,
        ).compareTo(StorageValueCodec.estimatedSizeBytes(left.value));
      case StorageSortOption.smallestValue:
        return StorageValueCodec.estimatedSizeBytes(
          left.value,
        ).compareTo(StorageValueCodec.estimatedSizeBytes(right.value));
      case StorageSortOption.valueType:
        return left.kind.label.compareTo(right.kind.label);
    }
  }

  void _reselectCurrentItem() {
    final previous = _selectedItem;
    if (previous == null) {
      return;
    }
    _selectedItem = currentSnapshot?.items.firstWhereOrNull(
      (item) =>
          item.key == previous.key && item.storageId == previous.storageId,
    );
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
