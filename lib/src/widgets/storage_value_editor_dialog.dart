import 'package:flutter/material.dart';

import '../models/storage_item.dart';
import '../models/storage_value_kind.dart';
import '../utils/storage_value_codec.dart';

/// Dialog for editing a storage item's value.
class StorageValueEditorDialog extends StatefulWidget {
  /// Creates a dialog for editing [item].
  const StorageValueEditorDialog({required this.item, super.key});

  /// Item being edited.
  final StorageItem item;

  @override
  State<StorageValueEditorDialog> createState() =>
      _StorageValueEditorDialogState();
}

class _StorageValueEditorDialogState extends State<StorageValueEditorDialog> {
  late final TextEditingController _controller;
  late StorageValueKind _kind;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _kind =
        widget.item.kind == StorageValueKind.unknown
            ? StorageValueKind.string
            : widget.item.kind;
    _controller = TextEditingController(
      text: StorageValueCodec.formatPretty(widget.item.value),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    try {
      final parsed = StorageValueCodec.parseEditedValue(
        _controller.text,
        _kind,
      );
      Navigator.of(context).pop(parsed);
    } on FormatException catch (error) {
      setState(() {
        _errorText = error.message;
      });
    } catch (error) {
      setState(() {
        _errorText = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit ${widget.item.key}'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<StorageValueKind>(
              value: _kind,
              decoration: const InputDecoration(labelText: 'Value type'),
              items: StorageValueKind.values
                  .where((kind) => kind != StorageValueKind.unknown)
                  .map(
                    (kind) => DropdownMenuItem<StorageValueKind>(
                      value: kind,
                      child: Text(kind.label),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  _kind = value;
                  _errorText = null;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              maxLines: 10,
              decoration: InputDecoration(
                labelText: 'Value',
                alignLabelWithHint: true,
                errorText: _errorText,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
