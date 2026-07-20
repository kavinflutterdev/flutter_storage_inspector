import 'package:flutter/material.dart';

/// Visual variant for the empty / error / loading state.
enum StorageEmptyStateVariant {
  /// Default empty — no items match the current query.
  empty,

  /// An error occurred while loading the storage adapter.
  error,

  /// Data is loading for the first time.
  loading,
}

/// Empty, loading, or error state shown in the inspector item list.
class StorageEmptyState extends StatelessWidget {
  /// Creates a state placeholder widget.
  const StorageEmptyState({
    required this.message,
    this.variant = StorageEmptyStateVariant.empty,
    this.action,
    super.key,
  });

  /// Message shown beneath the icon.
  final String message;

  /// Determines the icon and colour used.
  final StorageEmptyStateVariant variant;

  /// Optional action widget (e.g. a retry button) shown below the message.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (variant == StorageEmptyStateVariant.loading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final (icon, iconColor) = switch (variant) {
      StorageEmptyStateVariant.error => (
        Icons.error_outline_rounded,
        colorScheme.error,
      ),
      StorageEmptyStateVariant.loading => (
        Icons.hourglass_empty_rounded,
        colorScheme.primary,
      ),
      StorageEmptyStateVariant.empty => (
        Icons.inbox_rounded,
        colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
      ),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: iconColor),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}
