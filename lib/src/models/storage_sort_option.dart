/// Sorting options for storage items in the inspector.
enum StorageSortOption {
  alphabetical,
  recentlyUpdated,
  largestValue,
  smallestValue,
  valueType,
}

extension StorageSortOptionX on StorageSortOption {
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
