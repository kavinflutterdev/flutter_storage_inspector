import 'package:flutter/material.dart';

/// Compact tab chip used to select a storage backend.
///
/// Replaces the old fixed-height card strip with a horizontally scrollable
/// row of compact chips that work well on both narrow mobile and wide desktop.
class StorageDashboardCard extends StatelessWidget {
  /// Creates a storage selection chip.
  const StorageDashboardCard({
    required this.title,
    required this.metrics,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  /// Storage backend name shown on the chip label.
  final String title;

  /// Summary strings (keys, size, refresh) shown in a tooltip.
  final List<String> metrics;

  /// Whether this backend is currently selected.
  final bool isSelected;

  /// Callback invoked when the chip is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final bgColor =
        isSelected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerLow;
    final borderColor =
        isSelected ? colorScheme.primary : colorScheme.outlineVariant;
    final labelColor =
        isSelected
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSurfaceVariant;

    return Tooltip(
      message: metrics.join('\n'),
      preferBelow: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[
                  Icon(
                    Icons.storage_rounded,
                    size: 14,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                    color: labelColor,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
