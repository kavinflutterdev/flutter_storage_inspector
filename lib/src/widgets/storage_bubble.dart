import 'package:flutter/material.dart';

import '../controllers/storage_inspector_controller.dart';
import '../themes/storage_inspector_theme.dart';

const double _kBubbleSize = 56.0;
const double _kEdgeMargin = 12.0;

/// Draggable floating launcher bubble for the inspector.
///
/// The bubble is positioned in the bottom-right corner by default, respects
/// safe-area insets, snaps to the nearest vertical edge when released, and
/// shows a key-count badge when storage has data.
class StorageBubble extends StatefulWidget {
  /// Creates a floating bubble that opens the inspector.
  const StorageBubble({
    required this.onTap,
    required this.controller,
    super.key,
  });

  /// Callback invoked when the bubble is tapped.
  final VoidCallback onTap;

  /// Controller used to show the item count badge.
  final StorageInspectorController controller;

  @override
  State<StorageBubble> createState() => _StorageBubbleState();
}

class _StorageBubbleState extends State<StorageBubble> {
  /// Bubble position — lazily initialised on first build.
  Offset? _offset;

  Offset _defaultOffset(Size screen, EdgeInsets padding) {
    return Offset(
      screen.width - _kBubbleSize - _kEdgeMargin - padding.right,
      screen.height - _kBubbleSize - _kEdgeMargin - padding.bottom - 32,
    );
  }

  Offset _clamped(Offset raw, Size screen, EdgeInsets padding) {
    return Offset(
      raw.dx.clamp(
        _kEdgeMargin + padding.left,
        screen.width - _kBubbleSize - _kEdgeMargin - padding.right,
      ),
      raw.dy.clamp(
        _kEdgeMargin + padding.top,
        screen.height - _kBubbleSize - _kEdgeMargin - padding.bottom,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screen = mq.size;
    final padding = mq.padding;
    final colorScheme = Theme.of(context).colorScheme;

    // Initialise position once we know screen dimensions.
    _offset ??= _defaultOffset(screen, padding);

    // Re-clamp after orientation changes without triggering a build loop.
    final clamped = _clamped(_offset!, screen, padding);
    if (clamped != _offset) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _offset = clamped);
      });
    }

    final totalKeys = widget.controller.snapshots.fold<int>(
      0,
      (sum, s) => sum + s.summary.totalKeys,
    );

    return Positioned(
      left: _offset!.dx,
      top: _offset!.dy,
      child: GestureDetector(
        // HitTestBehavior.opaque prevents tap/pan events bubbling to the
        // outer GestureDetector on StorageInspector.
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onPanUpdate: (d) {
          setState(() {
            _offset = _clamped(_offset! + d.delta, screen, padding);
          });
        },
        onPanEnd: (_) {
          // Snap bubble to the nearest vertical screen edge.
          final mid = screen.width / 2;
          final snappedX =
              _offset!.dx + _kBubbleSize / 2 < mid
                  ? _kEdgeMargin + padding.left
                  : screen.width - _kBubbleSize - _kEdgeMargin - padding.right;
          setState(() => _offset = Offset(snappedX, _offset!.dy));
        },
        // One-shot entrance scale — plays forward once and settles, so
        // pumpAndSettle() works correctly in widget tests.
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.elasticOut,
          builder:
              (_, scale, child) => Transform.scale(scale: scale, child: child),
          child: SizedBox(
            width: _kBubbleSize,
            height: _kBubbleSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _BubbleBody(colorScheme: colorScheme),
                if (totalKeys > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: _KeyCountBadge(count: totalKeys),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: StorageInspectorTheme.bubbleGradient(colorScheme),
        ),
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const SizedBox.expand(
        child: Center(
          child: Icon(Icons.storage_rounded, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _KeyCountBadge extends StatelessWidget {
  const _KeyCountBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = count > 99 ? '99+' : count.toString();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.error,
        shape: BoxShape.circle,
        border: Border.all(color: colorScheme.surface, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Text(
          label,
          style: TextStyle(
            color: colorScheme.onError,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ),
    );
  }
}
