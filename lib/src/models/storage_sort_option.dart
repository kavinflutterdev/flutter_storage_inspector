/// Sorting options for storage items in the inspector.
enum StorageSortOption {
  /// Sort by key in ascending alphabetical order.
  alphabetical,

  /// Sort by update time with the newest values first.
  recentlyUpdated,

  /// Sort by descending encoded value size.
  largestValue,

  /// Sort by ascending encoded value size.
  smallestValue,

  /// Sort by inferred value type label.
  valueType,
}

/// Labels for [StorageSortOption] values.
extension StorageSortOptionX on StorageSortOption {
  /// Human-readable label for the sort option.
  String get label {
    switch (this) {
      case StorageSortOption.alphabetical:
        return 'A-Z';
      case StorageSortOption.recentlyUpdated:
        return 'Recently Updated';
      case StorageSortOption.largestValue:
        return 'Largest Value';
      case StorageSortOption.smallestValue:
        return 'Smallest Value';
      case StorageSortOption.valueType:
        return 'Value Type';
    }
  }
}
