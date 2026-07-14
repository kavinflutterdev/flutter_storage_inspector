import 'package:flutter/material.dart';

/// Confirmation dialog for destructive inspector actions.
class StorageConfirmationDialog extends StatelessWidget {
  /// Creates a confirmation dialog.
  const StorageConfirmationDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    super.key,
  });

  /// Dialog title text.
  final String title;

  /// Dialog body text.
  final String message;

  /// Label used for the confirm button.
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
