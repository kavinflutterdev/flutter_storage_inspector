import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/storage_inspector_controller.dart';
import '../models/storage_export_format.dart';
import '../models/storage_item.dart';
import '../models/storage_sort_option.dart';
import '../models/storage_value_kind.dart';
import '../themes/storage_inspector_theme.dart';
import '../utils/storage_metrics.dart';
import '../utils/storage_value_codec.dart';
import '../widgets/storage_confirmation_dialog.dart';
import '../widgets/storage_dashboard_card.dart';
import '../widgets/storage_empty_state.dart';
import '../widgets/storage_item_tile.dart';
import '../widgets/storage_json_tree.dart';
import '../widgets/storage_value_editor_dialog.dart';
import '../widgets/type_badge.dart';

/// Main inspector content used by both overlay and full-screen modes.
class StorageInspectorPanel extends StatelessWidget {
  /// Creates a reusable inspector panel widget.
  const StorageInspectorPanel({
    required this.controller,
    required this.title,
    this.onClose,
    super.key,
  });

  /// Controller that provides inspector state and actions.
  final StorageInspectorController controller;

  /// Title shown in the panel header.
  final String title;

  /// Optional callback used to close the surrounding surface.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final snapshot = controller.currentSnapshot;
        final colorScheme = Theme.of(context).colorScheme;

        return DecoratedBox(
          decoration: StorageInspectorTheme.panelDecoration(colorScheme),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _Header(title: title, controller: controller, onClose: onClose),
                const SizedBox(height: 20),
                SizedBox(
                  height: 142,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.snapshots.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final entry = controller.snapshots[index];
                      return StorageDashboardCard(
                        title: entry.storageName,
                        isSelected: controller.selectedStorageIndex == index,
                        onTap: () => controller.selectStorage(index),
                        metrics: [
                          'Total keys: ${entry.summary.totalKeys}',
                          'Storage size: ${StorageMetrics.formatBytes(entry.summary.estimatedSizeBytes)}',
                          'Last refresh: ${_formatTimestamp(entry.summary.lastRefresh)}',
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                _Toolbar(controller: controller),
                const SizedBox(height: 16),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 1100;
                      final list = _ItemsPane(
                        controller: controller,
                        onShowDetails:
                            (item) => _showDetailsSheet(
                              context,
                              controller: controller,
                              item: item,
                            ),
                        useInlineSelection: wide,
                      );

                      if (!wide) {
                        return list;
                      }

                      return Row(
                        children: [
                          Expanded(flex: 5, child: list),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 4,
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child:
                                  snapshot == null ||
                                          controller.selectedItem == null
                                      ? const StorageEmptyState(
                                        message:
                                            'Select a key to inspect its full value.',
                                      )
                                      : _DetailPane(
                                        controller: controller,
                                        item: controller.selectedItem!,
                                      ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDetailsSheet(
    BuildContext context, {
    required StorageInspectorController controller,
    required StorageItem item,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.88,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _DetailPane(controller: controller, item: item),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.controller, this.onClose});

  final String title;
  final StorageInspectorController controller;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final snapshot = controller.currentSnapshot;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                snapshot == null
                    ? 'No adapters configured.'
                    : '${snapshot.storageName} - ${controller.visibleItems.length} visible item(s)',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        FilledButton.icon(
          onPressed:
              controller.isLoading ? null : () => controller.refreshAll(),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Refresh'),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed:
              snapshot == null
                  ? null
                  : () => _showExportDialog(context, controller),
          icon: const Icon(Icons.ios_share_rounded),
          label: const Text('Export'),
        ),
        if (onClose != null) ...[
          const SizedBox(width: 10),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Close inspector',
          ),
        ],
      ],
    );
  }

  Future<void> _showExportDialog(
    BuildContext context,
    StorageInspectorController controller,
  ) async {
    final format = await showModalBottomSheet<StorageExportFormat>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in StorageExportFormat.values)
                ListTile(
                  title: Text(option.label),
                  subtitle: const Text('Copy to clipboard'),
                  onTap: () => Navigator.of(context).pop(option),
                ),
            ],
          ),
        );
      },
    );
    if (format == null || !context.mounted) {
      return;
    }
    final payload = controller.exportCurrentStorage(format);
    await Clipboard.setData(ClipboardData(text: payload));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${format.label} export copied to clipboard.')),
      );
    }
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.controller});

  final StorageInspectorController controller;

  @override
  Widget build(BuildContext context) {
    final snapshot = controller.currentSnapshot;
    return Wrap(
      runSpacing: 12,
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 340,
          child: TextField(
            onChanged: controller.setSearchQuery,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              labelText: 'Search by key, value, or source',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        DropdownButton<StorageSortOption>(
          value: controller.sortOption,
          onChanged: (value) {
            if (value != null) {
              controller.setSortOption(value);
            }
          },
          items: StorageSortOption.values
              .map(
                (option) => DropdownMenuItem<StorageSortOption>(
                  value: option,
                  child: Text(option.label),
                ),
              )
              .toList(growable: false),
        ),
        for (final kind in StorageValueKind.values.where(
          (kind) => kind != StorageValueKind.unknown,
        ))
          FilterChip(
            label: Text(kind.label),
            selected: controller.activeKinds.contains(kind),
            onSelected: (_) => controller.toggleKind(kind),
          ),
        if (controller.activeKinds.isNotEmpty)
          TextButton(
            onPressed: controller.clearFilters,
            child: const Text('Clear filters'),
          ),
        OutlinedButton.icon(
          onPressed:
              snapshot == null || !snapshot.supportsClearing
                  ? null
                  : () => _confirmClear(context, controller),
          icon: const Icon(Icons.delete_sweep_rounded),
          label: const Text('Clear Storage'),
        ),
      ],
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    StorageInspectorController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return const StorageConfirmationDialog(
          title: 'Clear storage?',
          message: 'This will remove every key from the selected storage.',
          confirmLabel: 'Clear',
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await controller.clearCurrentStorage();
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Storage cleared.')));
      }
    }
  }
}

class _ItemsPane extends StatelessWidget {
  const _ItemsPane({
    required this.controller,
    required this.onShowDetails,
    required this.useInlineSelection,
  });

  final StorageInspectorController controller;
  final Future<void> Function(StorageItem item) onShowDetails;
  final bool useInlineSelection;

  @override
  Widget build(BuildContext context) {
    final snapshot = controller.currentSnapshot;
    if (controller.isLoading && snapshot == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot == null) {
      return const StorageEmptyState(
        message: 'Add one or more storage adapters to start inspecting data.',
      );
    }
    if (snapshot.hasError) {
      return StorageEmptyState(message: snapshot.errorMessage!);
    }
    if (controller.visibleItems.isEmpty) {
      return const StorageEmptyState(
        message:
            'No keys matched the current storage, search, and filter state.',
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: ListView.builder(
        itemCount: controller.visibleItems.length,
        itemBuilder: (context, index) {
          final item = controller.visibleItems[index];
          return StorageItemTile(
            item: item,
            selected:
                controller.selectedItem?.key == item.key &&
                controller.selectedItem?.storageId == item.storageId,
            onTap: () {
              controller.selectItem(item);
              if (!useInlineSelection) {
                onShowDetails(item);
              }
            },
            onCopy: () async {
              await Clipboard.setData(
                ClipboardData(text: StorageValueCodec.formatPretty(item.value)),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Copied ${item.key}.')));
              }
            },
          );
        },
      ),
    );
  }
}

class _DetailPane extends StatelessWidget {
  const _DetailPane({required this.controller, required this.item});

  final StorageInspectorController controller;
  final StorageItem item;

  @override
  Widget build(BuildContext context) {
    final visualValue = StorageValueCodec.visualValue(item);
    final isJson = visualValue is Map || visualValue is List;
    return Padding(
      padding: const EdgeInsets.all(18),
      child: ListView(
        children: [
          Text(
            item.key,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              TypeBadge(kind: item.kind),
              Chip(label: Text(item.storageName)),
              Chip(
                label: Text(
                  'Length: ${StorageValueCodec.valueLength(item.value)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () => _copy(context, item.key, 'Key copied.'),
                icon: const Icon(Icons.key_rounded),
                label: const Text('Copy Key'),
              ),
              OutlinedButton.icon(
                onPressed:
                    () => _copy(
                      context,
                      StorageValueCodec.formatPretty(item.value),
                      'Value copied.',
                    ),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Value'),
              ),
              OutlinedButton.icon(
                onPressed: () => _edit(context),
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit'),
              ),
              OutlinedButton.icon(
                onPressed: () => _delete(context),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Raw Value',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SelectableText(StorageValueCodec.formatCompact(item.value)),
          const SizedBox(height: 20),
          Text(
            isJson ? 'JSON Viewer' : 'Pretty Value',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child:
                  isJson
                      ? StorageJsonTree(value: visualValue)
                      : SelectableText(
                        StorageValueCodec.formatPretty(item.value),
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context, String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _edit(BuildContext context) async {
    final value = await showDialog<Object?>(
      context: context,
      builder: (context) => StorageValueEditorDialog(item: item),
    );
    if (value == null || !context.mounted) {
      return;
    }
    await controller.updateItem(item, value);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Value updated.')));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StorageConfirmationDialog(
          title: 'Delete ${item.key}?',
          message: 'This removes the selected key from ${item.storageName}.',
          confirmLabel: 'Delete',
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await controller.deleteItem(item);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Key deleted.')));
      }
    }
  }
}

String _formatTimestamp(DateTime value) {
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  final second = value.second.toString().padLeft(2, '0');
  return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')} $hour:$minute:$second';
}
