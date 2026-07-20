import 'package:flutter/material.dart';

// How many total nodes before we collapse by default.
const int _kAutoCollapseThreshold = 6;

/// Recursive JSON viewer for nested map and list values.
///
/// Nodes with many children collapse by default to avoid overwhelming the
/// mobile viewport. A vertical indentation guide makes nesting depth clear.
class StorageJsonTree extends StatelessWidget {
  /// Creates a recursive JSON tree widget.
  const StorageJsonTree({
    required this.value,
    this.label,
    this.depth = 0,
    super.key,
  });

  /// Current value rendered by this tree node.
  final Object? value;

  /// Optional label shown for this tree node.
  final String? label;

  /// Current nesting depth — used for indentation guide colour.
  final int depth;

  @override
  Widget build(BuildContext context) {
    final current = value;

    if (current is Map) {
      return _CollapsibleNode(
        label: label ?? 'Object',
        typeHint: '{…} ${current.length} key${current.length == 1 ? '' : 's'}',
        depth: depth,
        initiallyExpanded: _shouldExpand(current.length),
        children: current.entries
            .map(
              (e) => StorageJsonTree(
                label: e.key.toString(),
                value: e.value,
                depth: depth + 1,
              ),
            )
            .toList(growable: false),
      );
    }

    if (current is List) {
      return _CollapsibleNode(
        label: label ?? 'Array',
        typeHint: '[…] ${current.length} item${current.length == 1 ? '' : 's'}',
        depth: depth,
        initiallyExpanded: _shouldExpand(current.length),
        children: [
          for (var i = 0; i < current.length; i++)
            StorageJsonTree(label: '[$i]', value: current[i], depth: depth + 1),
        ],
      );
    }

    return _LeafNode(label: label, value: current, depth: depth);
  }

  bool _shouldExpand(int childCount) =>
      depth == 0 || childCount <= _kAutoCollapseThreshold;
}

// ---------------------------------------------------------------------------

class _CollapsibleNode extends StatefulWidget {
  const _CollapsibleNode({
    required this.label,
    required this.typeHint,
    required this.depth,
    required this.children,
    required this.initiallyExpanded,
  });

  final String label;
  final String typeHint;
  final int depth;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  State<_CollapsibleNode> createState() => _CollapsibleNodeState();
}

class _CollapsibleNodeState extends State<_CollapsibleNode> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final guideColor = _depthColor(colorScheme, widget.depth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header row
        InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                AnimatedRotation(
                  turns: _expanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 2),
                // Key label
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Type hint (grayed)
                Text(
                  widget.typeHint,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Children with indentation guide
        if (_expanded)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Vertical guide line
                Padding(
                  padding: const EdgeInsets.only(left: 9, right: 8),
                  child: VerticalDivider(
                    width: 1,
                    thickness: 1.5,
                    color: guideColor,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: widget.children,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static Color _depthColor(ColorScheme cs, int depth) {
    const colors = [
      Colors.teal,
      Colors.indigo,
      Colors.orange,
      Colors.pink,
      Colors.green,
    ];
    return colors[depth % colors.length].withValues(alpha: 0.5);
  }
}

// ---------------------------------------------------------------------------

class _LeafNode extends StatelessWidget {
  const _LeafNode({
    required this.label,
    required this.value,
    required this.depth,
  });

  final String? label;
  final Object? value;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final valueStr = value?.toString() ?? 'null';
    final valueColor = _valueColor(colorScheme, value);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                '${label!}:',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          if (label != null) const SizedBox(width: 8),
          Expanded(
            child: Text(
              valueStr,
              style: textTheme.bodySmall?.copyWith(
                color: valueColor,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Color _valueColor(ColorScheme cs, Object? v) {
    if (v == null) return cs.onSurfaceVariant.withValues(alpha: 0.5);
    if (v is bool) return v ? Colors.teal : cs.error;
    if (v is num) return const Color(0xFF3F51B5); // indigo 500
    return cs.onSurface;
  }
}
