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

// ---------------------------------------------------------------------------
// Breakpoints
// ---------------------------------------------------------------------------

/// Panel switches to two-column layout above this width.
const double _kWideBreakpoint = 720;

/// Toolbar wraps into two rows below this width.
const double _kNarrowBreakpoint = 480;

// ---------------------------------------------------------------------------
// Main panel
// ---------------------------------------------------------------------------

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
        final colorScheme = Theme.of(context).colorScheme;

        return DecoratedBox(
          decoration: StorageInspectorTheme.panelDecoration(colorScheme),
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────
              _PanelHeader(
                title: title,
                controller: controller,
                onClose: onClose,
              ),
              // ── Storage tabs ─────────────────────────────────────────────
              if (controller.snapshots.isNotEmpty)
                _StorageTabBar(controller: controller),
              // ── Toolbar ──────────────────────────────────────────────────
              _Toolbar(controller: controller),
              // ── Content ──────────────────────────────────────────────────
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= _kWideBreakpoint;
                    final list = _ItemsPane(
                      controller: controller,
                      useInlineSelection: wide,
                      onShowDetails:
                          (item) =>
                              _showDetailsSheet(context, controller, item),
                    );

                    if (!wide) return list;

                    final snapshot = controller.currentSnapshot;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 5, child: list),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: colorScheme.outlineVariant,
                        ),
                        Expanded(
                          flex: 4,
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
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _showDetailsSheet(
    BuildContext context,
    StorageInspectorController controller,
    StorageItem item,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        // Listen to controller so the sheet reflects live edits/deletions.
        return AnimatedBuilder(
          animation: controller,
          builder: (_, __) {
            // Re-look up the item in case it was edited.
            final current =
                controller.currentSnapshot?.items
                    .where(
                      (i) => i.key == item.key && i.storageId == item.storageId,
                    )
                    .firstOrNull;

            if (current == null) {
              return const SafeArea(
                child: StorageEmptyState(
                  message: 'This key was deleted.',
                  variant: StorageEmptyStateVariant.error,
                ),
              );
            }

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.6,
              minChildSize: 0.35,
              maxChildSize: 0.95,
              builder:
                  (_, scrollController) => _DetailPane(
                    controller: controller,
                    item: current,
                    scrollController: scrollController,
                  ),
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.title,
    required this.controller,
    this.onClose,
  });

  final String title;
  final StorageInspectorController controller;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final snapshot = controller.currentSnapshot;
    final isNarrow = MediaQuery.of(context).size.width < _kNarrowBreakpoint;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
      child: Row(
        children: [
          // Inspector icon
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.storage_rounded,
                size: 20,
                color: colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Title + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (snapshot != null && !isNarrow)
                  Text(
                    '${controller.visibleItems.length} of '
                    '${snapshot.summary.totalKeys} key'
                    '${snapshot.summary.totalKeys == 1 ? '' : 's'}'
                    ' · ${snapshot.storageName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          // Action buttons
          _RefreshButton(controller: controller),
          _ExportButton(controller: controller),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Close inspector',
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  const _RefreshButton({required this.controller});
  final StorageInspectorController controller;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: controller.isLoading ? null : () => controller.refreshAll(),
      icon:
          controller.isLoading
              ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
              : const Icon(Icons.refresh_rounded),
      tooltip: 'Refresh all',
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ExportButton extends StatelessWidget {
  const _ExportButton({required this.controller});
  final StorageInspectorController controller;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed:
          controller.currentSnapshot == null
              ? null
              : () => _showExportSheet(context),
      icon: const Icon(Icons.ios_share_rounded),
      tooltip: 'Export',
      visualDensity: VisualDensity.compact,
    );
  }

  Future<void> _showExportSheet(BuildContext context) async {
    final format = await showModalBottomSheet<StorageExportFormat>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder:
          (ctx) => SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Text(
                      'Export current view',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final option in StorageExportFormat.values)
                    ListTile(
                      leading: const Icon(Icons.copy_rounded),
                      title: Text(option.label),
                      subtitle: const Text('Copy to clipboard'),
                      onTap: () => Navigator.of(ctx).pop(option),
                    ),
                ],
              ),
            ),
          ),
    );

    if (format == null || !context.mounted) return;
    final payload = controller.exportCurrentStorage(format);
    await Clipboard.setData(ClipboardData(text: payload));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${format.label} export copied to clipboard.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Storage tab bar
// ---------------------------------------------------------------------------

class _StorageTabBar extends StatelessWidget {
  const _StorageTabBar({required this.controller});
  final StorageInspectorController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        itemCount: controller.snapshots.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final entry = controller.snapshots[index];
          return StorageDashboardCard(
            title: entry.storageName,
            isSelected: controller.selectedStorageIndex == index,
            onTap: () => controller.selectStorage(index),
            metrics: [
              'Total keys: ${entry.summary.totalKeys}',
              'Size: ${StorageMetrics.formatBytes(entry.summary.estimatedSizeBytes)}',
              'Refreshed: ${_formatTime(entry.summary.lastRefresh)}',
              if (entry.hasError) 'Error: ${entry.errorMessage}',
            ],
          );
        },
      ),
    );
  }

  static String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }
}

// ---------------------------------------------------------------------------
// Toolbar (search, sort, filter chips, clear)
// ---------------------------------------------------------------------------

class _Toolbar extends StatefulWidget {
  const _Toolbar({required this.controller});
  final StorageInspectorController controller;

  @override
  State<_Toolbar> createState() => _ToolbarState();
}

class _ToolbarState extends State<_Toolbar> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final snapshot = controller.currentSnapshot;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Row 1: search + sort ─────────────────────────────────────────
          Row(
            children: [
              // Search field — takes all available width
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: controller.setSearchQuery,
                  textInputAction: TextInputAction.search,
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Search keys, values…',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    suffixIcon:
                        _search.text.isNotEmpty
                            ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 16),
                              onPressed: () {
                                _search.clear();
                                controller.setSearchQuery('');
                              },
                              visualDensity: VisualDensity.compact,
                            )
                            : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerLow,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Sort dropdown — compact icon button with popup menu
              _SortButton(controller: controller),
              // Clear storage — only when supported
              if (snapshot != null && snapshot.supportsClearing)
                IconButton(
                  onPressed: () => _confirmClear(context, controller),
                  icon: const Icon(Icons.delete_sweep_rounded),
                  tooltip: 'Clear storage',
                  visualDensity: VisualDensity.compact,
                  color: colorScheme.error,
                ),
            ],
          ),
          // ── Row 2: type filter chips ──────────────────────────────────────
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              children: [
                for (final kind in StorageValueKind.values.where(
                  (k) => k != StorageValueKind.unknown,
                ))
                  Padding(
                    padding: const EdgeInsets.only(right: 6, top: 4),
                    child: FilterChip(
                      label: Text(kind.label),
                      selected: controller.activeKinds.contains(kind),
                      onSelected: (_) => controller.toggleKind(kind),
                      visualDensity: VisualDensity.compact,
                      labelStyle: Theme.of(context).textTheme.labelSmall,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                if (controller.activeKinds.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: ActionChip(
                      label: const Text('Clear'),
                      onPressed: controller.clearFilters,
                      visualDensity: VisualDensity.compact,
                      labelStyle: Theme.of(context).textTheme.labelSmall,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    StorageInspectorController controller,
  ) async {
    final confirmed = await showStorageConfirmation(
      context,
      title: 'Clear storage?',
      message:
          'This will permanently remove every key from the selected storage.',
      confirmLabel: 'Clear',
    );
    if (confirmed && context.mounted) {
      await controller.clearCurrentStorage();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Storage cleared.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.controller});
  final StorageInspectorController controller;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<StorageSortOption>(
      tooltip: 'Sort',
      icon: const Icon(Icons.sort_rounded),
      initialValue: controller.sortOption,
      onSelected: controller.setSortOption,
      itemBuilder:
          (_) => StorageSortOption.values
              .map(
                (opt) => PopupMenuItem<StorageSortOption>(
                  value: opt,
                  child: Row(
                    children: [
                      if (controller.sortOption == opt)
                        const Icon(Icons.check_rounded, size: 18)
                      else
                        const SizedBox(width: 18),
                      const SizedBox(width: 8),
                      Text(opt.label),
                    ],
                  ),
                ),
              )
              .toList(growable: false),
    );
  }
}

// ---------------------------------------------------------------------------
// Items pane
// ---------------------------------------------------------------------------

class _ItemsPane extends StatelessWidget {
  const _ItemsPane({
    required this.controller,
    required this.useInlineSelection,
    required this.onShowDetails,
  });

  final StorageInspectorController controller;
  final bool useInlineSelection;
  final Future<void> Function(StorageItem) onShowDetails;

  @override
  Widget build(BuildContext context) {
    final snapshot = controller.currentSnapshot;

    if (controller.isLoading && snapshot == null) {
      return const StorageEmptyState(
        message: 'Loading storage…',
        variant: StorageEmptyStateVariant.loading,
      );
    }

    if (snapshot == null) {
      return const StorageEmptyState(
        message: 'Add one or more storage adapters to begin inspecting data.',
      );
    }

    if (snapshot.hasError) {
      return StorageEmptyState(
        message: snapshot.errorMessage ?? 'An unknown error occurred.',
        variant: StorageEmptyStateVariant.error,
      );
    }

    final items = controller.visibleItems;

    if (items.isEmpty) {
      final hasFilters =
          controller.searchQuery.isNotEmpty ||
          controller.activeKinds.isNotEmpty;
      return StorageEmptyState(
        message:
            hasFilters
                ? 'No keys match your current search or filters.'
                : 'This storage is empty.',
        action:
            hasFilters
                ? TextButton.icon(
                  onPressed: () {
                    controller.setSearchQuery('');
                    controller.clearFilters();
                  },
                  icon: const Icon(Icons.filter_list_off_rounded),
                  label: const Text('Clear filters'),
                )
                : null,
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return StorageItemTile(
            item: item,
            selected:
                useInlineSelection &&
                controller.selectedItem?.key == item.key &&
                controller.selectedItem?.storageId == item.storageId,
            onTap: () {
              controller.selectItem(item);
              if (!useInlineSelection) onShowDetails(item);
            },
            onCopy: () async {
              await Clipboard.setData(
                ClipboardData(text: StorageValueCodec.formatPretty(item.value)),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Copied "${item.key}".'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Detail pane
// ---------------------------------------------------------------------------

class _DetailPane extends StatelessWidget {
  const _DetailPane({
    required this.controller,
    required this.item,
    this.scrollController,
  });

  final StorageInspectorController controller;
  final StorageItem item;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final visualValue = StorageValueCodec.visualValue(item);
    final isJson = visualValue is Map || visualValue is List;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final snapshot = controller.currentSnapshot;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        // ── Key name ─────────────────────────────────────────────────────
        SelectableText(
          item.key,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 10),

        // ── Meta badges ──────────────────────────────────────────────────
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            TypeBadge(kind: item.kind),
            _MetaChip(label: item.storageName),
            _MetaChip(
              label: StorageMetrics.formatBytes(
                StorageValueCodec.estimatedSizeBytes(item.value),
              ),
            ),
            _MetaChip(
              label: 'len ${StorageValueCodec.valueLength(item.value)}',
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Action buttons ───────────────────────────────────────────────
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ActionButton(
              icon: Icons.key_rounded,
              label: 'Copy Key',
              onPressed: () => _copy(context, item.key, 'Key copied.'),
            ),
            _ActionButton(
              icon: Icons.copy_rounded,
              label: 'Copy Value',
              onPressed:
                  () => _copy(
                    context,
                    StorageValueCodec.formatPretty(item.value),
                    'Value copied.',
                  ),
            ),
            if (snapshot?.supportsEditing ?? false)
              _ActionButton(
                icon: Icons.edit_rounded,
                label: 'Edit',
                onPressed: () => _edit(context),
              ),
            if (snapshot?.supportsEditing ?? false)
              _ActionButton(
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                isDestructive: true,
                onPressed: () => _delete(context),
              ),
          ],
        ),
        const SizedBox(height: 20),

        // ── Divider ──────────────────────────────────────────────────────
        Divider(color: colorScheme.outlineVariant),
        const SizedBox(height: 12),

        // ── Value viewer ─────────────────────────────────────────────────
        Text(
          'Value',
          style: textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),

        if (isJson)
          StorageJsonTree(value: visualValue)
        else
          _PlainValueBox(value: visualValue),
      ],
    );
  }

  Future<void> _copy(BuildContext context, String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _edit(BuildContext context) async {
    final newValue = await showStorageValueEditor(context, item);
    if (newValue == null || !context.mounted) return;
    await controller.updateItem(item, newValue);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Value updated.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showStorageConfirmation(
      context,
      title: 'Delete key?',
      message: 'This will permanently remove "${item.key}" from storage.',
      confirmLabel: 'Delete',
    );
    if (confirmed && context.mounted) {
      await controller.deleteItem(item);
      if (context.mounted) Navigator.of(context).maybePop();
    }
  }
}

// ---------------------------------------------------------------------------
// Detail pane helpers
// ---------------------------------------------------------------------------

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (isDestructive) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.error,
          side: BorderSide(color: colorScheme.error.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}

class _PlainValueBox extends StatelessWidget {
  const _PlainValueBox({required this.value});
  final Object? value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final formatted = StorageValueCodec.formatPretty(value);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SelectableText(
          formatted,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: colorScheme.onSurface,
            height: 1.55,
          ),
        ),
      ),
    );
  }
}
