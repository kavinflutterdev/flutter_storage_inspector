import 'package:flutter/material.dart';

/// Shared visual tokens for the inspector UI.
final class StorageInspectorTheme {
  const StorageInspectorTheme._();

  static List<Color> bubbleGradient(ColorScheme colorScheme) {
    return <Color>[colorScheme.primary, colorScheme.tertiary];
  }

  static BoxDecoration panelDecoration(ColorScheme colorScheme) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          colorScheme.surface,
          colorScheme.surfaceContainerLowest,
        ],
      ),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: colorScheme.outlineVariant),
    );
  }
}
