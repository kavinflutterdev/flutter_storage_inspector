import 'package:flutter/material.dart';

import '../models/storage_item.dart';
import '../models/storage_value_kind.dart';
import '../utils/storage_value_codec.dart';

/// Dialog for editing a storage item's value.
///
/// Uses a bottom-sheet-style layout on narrow screens and a centred dialog
/// on wide ones.  The text field scrolls so keyboard appearance never
/// causes overflow.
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
  late final TextEditingController _textController;
  late StorageValueKind _kind;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _kind =
        widget.item.kind == StorageValueKind.unknown
            ? StorageValueKind.string
            : widget.item.kind;
    _textController = TextEditingController(
      text: StorageValueCodec.formatPretty(widget.item.value),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    try {
      final parsed = StorageValueCodec.parseEditedValue(
        _textController.text,
        _kind,
      );
      Navigator.of(context).pop(parsed);
    } on FormatException catch (e) {
      setState(() => _errorText = e.message);
    } catch (e) {
      setState(() => _errorText = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isNarrow = mq.size.width < 600;

    // On narrow screens render as a full-width bottom sheet body.
    // On wide screens render as a centred dialog with max width.
    if (isNarrow) {
      return _MobileEditorSheet(
        item: widget.item,
        kind: _kind,
        textController: _textController,
        errorText: _errorText,
        onKindChanged:
            (k) => setState(() {
              _kind = k;
              _errorText = null;
            }),
        onSubmit: _submit,
      );
    }

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, minWidth: 320),
        child: _EditorBody(
          item: widget.item,
          kind: _kind,
          textController: _textController,
          errorText: _errorText,
          onKindChanged:
              (k) => setState(() {
                _kind = k;
                _errorText = null;
              }),
          onSubmit: _submit,
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared body
// ---------------------------------------------------------------------------

class _EditorBody extends StatelessWidget {
  const _EditorBody({
    required this.item,
    required this.kind,
    required this.textController,
    required this.errorText,
    required this.onKindChanged,
    required this.onSubmit,
    required this.padding,
  });

  final StorageItem item;
  final StorageValueKind kind;
  final TextEditingController textController;
  final String? errorText;
  final ValueChanged<StorageValueKind> onKindChanged;
  final VoidCallback onSubmit;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Edit value',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Cancel',
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Type selector
          DropdownButtonFormField<StorageValueKind>(
            value: kind,
            decoration: const InputDecoration(
              labelText: 'Value type',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: StorageValueKind.values
                .where((k) => k != StorageValueKind.unknown)
                .map(
                  (k) => DropdownMenuItem<StorageValueKind>(
                    value: k,
                    child: Text(k.label),
                  ),
                )
                .toList(growable: false),
            onChanged: (v) {
              if (v != null) onKindChanged(v);
            },
          ),
          const SizedBox(height: 14),
          // Value field — constrained height so it scrolls internally.
          TextField(
            controller: textController,
            maxLines: 8,
            minLines: 3,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              labelText: 'Value',
              alignLabelWithHint: true,
              errorText: errorText,
              errorMaxLines: 3,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: onSubmit, child: const Text('Save')),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mobile sheet wrapper — respects keyboard insets
// ---------------------------------------------------------------------------

class _MobileEditorSheet extends StatelessWidget {
  const _MobileEditorSheet({
    required this.item,
    required this.kind,
    required this.textController,
    required this.errorText,
    required this.onKindChanged,
    required this.onSubmit,
  });

  final StorageItem item;
  final StorageValueKind kind;
  final TextEditingController textController;
  final String? errorText;
  final ValueChanged<StorageValueKind> onKindChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      // Push content above the keyboard.
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        child: SafeArea(
          top: false,
          child: _EditorBody(
            item: item,
            kind: kind,
            textController: textController,
            errorText: errorText,
            onKindChanged: onKindChanged,
            onSubmit: onSubmit,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          ),
        ),
      ),
    );
  }
}

/// Shows the editor as a bottom sheet on mobile or a dialog on wide screens.
Future<Object?> showStorageValueEditor(
  BuildContext context,
  StorageItem item,
) async {
  final mq = MediaQuery.of(context);
  final isNarrow = mq.size.width < 600;

  if (isNarrow) {
    return showModalBottomSheet<Object?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => StorageValueEditorDialog(item: item),
    );
  }

  return showDialog<Object?>(
    context: context,
    builder: (_) => StorageValueEditorDialog(item: item),
  );
}
