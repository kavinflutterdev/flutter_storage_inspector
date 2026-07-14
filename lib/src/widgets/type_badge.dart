import 'package:flutter/material.dart';

import '../models/storage_value_kind.dart';

/// Compact badge showing the inferred value type.
class TypeBadge extends StatelessWidget {
  /// Creates a badge for the provided value [kind].
  const TypeBadge({required this.kind, super.key});

  /// Inferred kind displayed by the badge.
  final StorageValueKind kind;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          kind.label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
