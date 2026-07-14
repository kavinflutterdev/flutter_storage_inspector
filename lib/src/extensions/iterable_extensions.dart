/// Adds nullable-first lookup helpers to iterables.
extension IterableFirstWhereOrNullExtension<T> on Iterable<T> {
  /// Returns the first item matching [test], or `null` if none match.
  T? firstWhereOrNull(bool Function(T value) test) {
    for (final value in this) {
      if (test(value)) {
        return value;
      }
    }
    return null;
  }
}
