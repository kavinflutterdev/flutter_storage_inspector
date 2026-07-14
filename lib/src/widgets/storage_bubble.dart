import 'package:flutter/material.dart';

import '../themes/storage_inspector_theme.dart';

/// Draggable floating launcher bubble for the inspector.
class StorageBubble extends StatefulWidget {
  /// Creates a floating bubble that opens the inspector.
  const StorageBubble({required this.onTap, super.key});

  /// Callback invoked when the bubble is tapped.
  final VoidCallback onTap;

  @override
  State<StorageBubble> createState() => _StorageBubbleState();
}

class _StorageBubbleState extends State<StorageBubble> {
  Offset _offset = const Offset(20, 120);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenSize = MediaQuery.sizeOf(context);
    const bubbleSize = 58.0;
    return Positioned(
      left: _offset.dx,
      top: _offset.dy,
      child: GestureDetector(
        onTap: widget.onTap,
        onPanUpdate: (details) {
          setState(() {
            _offset = Offset(
              (_offset.dx + details.delta.dx).clamp(
                8.0,
                screenSize.width - bubbleSize,
              ),
              (_offset.dy + details.delta.dy).clamp(
                8.0,
                screenSize.height - bubbleSize,
              ),
            );
          });
        },
        child: _BubbleBody(colorScheme: colorScheme, shadow: true),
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
