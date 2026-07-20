import 'package:flutter/material.dart';

/// Confirmation dialog for destructive inspector actions.
///
/// Adapts to a bottom sheet on narrow screens.
class StorageConfirmationDialog extends StatelessWidget {
  /// Creates a confirmation dialog.
  const StorageConfirmationDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.isDestructive = true,
    super.key,
  });

  /// Dialog title text.
  final String title;

  /// Dialog body text.
  final String message;

  /// Label used for the confirm button.
  final String confirmLabel;

  /// Whether the confirm action should be styled as destructive (red).
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AlertDialog(
      icon:
          isDestructive
              ? Icon(
                Icons.warning_amber_rounded,
                color: colorScheme.error,
                size: 32,
              )
              : null,
      title: Text(title),
      content: Text(message),
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style:
              isDestructive
                  ? FilledButton.styleFrom(
                    backgroundColor: colorScheme.error,
                    foregroundColor: colorScheme.onError,
                  )
                  : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

/// Shows a confirmation dialog or bottom sheet depending on screen width.
Future<bool> showStorageConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool isDestructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder:
        (_) => StorageConfirmationDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          isDestructive: isDestructive,
        ),
  );
  return result ?? false;
}
