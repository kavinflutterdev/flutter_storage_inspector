import 'package:flutter/material.dart';

import '../models/storage_item.dart';
import '../utils/storage_metrics.dart';
import '../utils/storage_value_codec.dart';
import 'type_badge.dart';

/// A list tile representing one storage value.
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

  /// Callback invoked when the tile is tapped.
  final VoidCallback onTap;

  /// Callback invoked when the copy action is pressed.
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: selected ? colorScheme.secondaryContainer : null,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        title: Text(
          item.key,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                StorageValueCodec.preview(item.value),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TypeBadge(kind: item.kind),
                  Chip(
                    label: Text(item.storageName),
                    visualDensity: VisualDensity.compact,
                  ),
                  Chip(
                    label: Text(
                      StorageMetrics.formatBytes(
                        StorageValueCodec.estimatedSizeBytes(item.value),
                      ),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
        trailing: IconButton(
          onPressed: onCopy,
          icon: const Icon(Icons.copy_rounded),
          tooltip: 'Copy value',
        ),
      ),
    );
  }
}
