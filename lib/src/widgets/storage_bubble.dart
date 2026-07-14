import 'package:flutter/material.dart';

import '../themes/storage_inspector_theme.dart';

/// Draggable floating launcher bubble for the inspector.
class StorageBubble extends StatefulWidget {
  const StorageBubble({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  State<StorageBubble> createState() => _StorageBubbleState();
}

class _StorageBubbleState extends State<StorageBubble> {
  Offset _offset = const Offset(20, 120);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Positioned(
      left: _offset.dx,
      top: _offset.dy,
      child: Draggable(
        feedback: _BubbleBody(colorScheme: colorScheme, shadow: true),
        childWhenDragging: const SizedBox.shrink(),
        onDragEnd: (details) {
          final box = context.findRenderObject() as RenderBox?;
          final local = box?.globalToLocal(details.offset) ?? details.offset;
          setState(() {
            _offset = Offset(local.dx.clamp(8, 9999), local.dy.clamp(8, 9999));
          });
        },
        child: GestureDetector(
          onTap: widget.onTap,
          child: _BubbleBody(colorScheme: colorScheme),
        ),
      ),
    );
  }
}

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({required this.colorScheme, this.shadow = false});

  final ColorScheme colorScheme;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: StorageInspectorTheme.bubbleGradient(colorScheme),
        ),
        shape: BoxShape.circle,
        boxShadow:
            shadow
                ? <BoxShadow>[
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
                : null,
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Icon(Icons.storage_rounded, color: Colors.white, size: 26),
      ),
    );
  }
}
