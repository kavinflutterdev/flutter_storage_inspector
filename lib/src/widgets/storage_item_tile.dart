import 'package:flutter/material.dart';

import '../models/storage_item.dart';
import '../utils/storage_metrics.dart';
import '../utils/storage_value_codec.dart';
import 'type_badge.dart';

/// A list tile representing one storage key/value pair.
class StorageItemTile extends StatelessWidget {
  /// Creates a list tile for a storage item.
  const StorageItemTile({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.onCopy,
    super.key,
  });

  /// Item displayed by the tile.
  final StorageItem item;

  /// Whether the tile is currently selected.
  final bool selected;

  /// Callback invoked when the tile body is tapped.
  final VoidCallback onTap;

  /// Callback invoked when the copy action is pressed.
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final preview = StorageValueCodec.preview(item.value);
    final sizeLabel = StorageMetrics.formatBytes(
      StorageValueCodec.estimatedSizeBytes(item.value),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color:
            selected
                ? colorScheme.secondaryContainer
                : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: key + value preview
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Key name
                      Text(
                        item.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color:
                              selected
                                  ? colorScheme.onSecondaryContainer
                                  : colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Value preview
                      Text(
                        preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color:
                              selected
                                  ? colorScheme.onSecondaryContainer.withValues(
                                    alpha: 0.75,
                                  )
                                  : colorScheme.onSurfaceVariant,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Type + source + size badges
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          TypeBadge(kind: item.kind),
                          _MetaBadge(label: item.storageName),
                          _MetaBadge(label: sizeLabel),
                        ],
                      ),
                    ],
                  ),
                ),
                // Right: copy action — 48×48 min touch target
                SizedBox(
                  width: 48,
                  height: 48,
                  child: IconButton(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    tooltip: 'Copy value',
                    style: IconButton.styleFrom(
                      foregroundColor:
                          selected
                              ? colorScheme.onSecondaryContainer
                              : colorScheme.onSurfaceVariant,
                    ),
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

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
