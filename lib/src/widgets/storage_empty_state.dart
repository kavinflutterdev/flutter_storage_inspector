import 'package:flutter/material.dart';

/// Empty state shown when no storage items match the current query.
class StorageEmptyState extends StatelessWidget {
  /// Creates an empty-state message widget.
  const StorageEmptyState({required this.message, super.key});

  /// Message shown beneath the empty-state icon.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.storage_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
