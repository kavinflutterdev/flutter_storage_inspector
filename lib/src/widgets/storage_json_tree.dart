import 'package:flutter/material.dart';

/// Recursive JSON viewer for nested map and list values.
class StorageJsonTree extends StatelessWidget {
  /// Creates a recursive JSON tree widget.
  const StorageJsonTree({required this.value, this.label, super.key});

  /// Current value rendered by this tree node.
  final Object? value;

  /// Optional label shown for this tree node.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final nodeLabel = label;
    final current = value;
    if (current is Map) {
      return ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(nodeLabel ?? 'Object'),
        initiallyExpanded: true,
        children: current.entries
            .map(
              (entry) => Padding(
                padding: const EdgeInsets.only(left: 16),
                child: StorageJsonTree(
                  label: entry.key.toString(),
                  value: entry.value,
                ),
              ),
            )
            .toList(growable: false),
      );
    }
    if (current is List) {
      return ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(nodeLabel ?? 'Array (${current.length})'),
        initiallyExpanded: true,
        children: [
          for (var index = 0; index < current.length; index++)
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: StorageJsonTree(label: '[$index]', value: current[index]),
            ),
        ],
      );
    }
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(nodeLabel ?? 'Value'),
      subtitle: Text(current?.toString() ?? 'null'),
    );
  }
}
