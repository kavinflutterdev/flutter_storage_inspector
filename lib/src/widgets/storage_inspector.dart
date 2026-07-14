import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../adapters/storage_adapter.dart';
import '../controllers/storage_inspector_controller.dart';
import '../models/storage_inspector_options.dart';
import '../ui/storage_inspector_panel.dart';
import '../ui/storage_inspector_screen.dart';
import 'storage_bubble.dart';

/// Debug-only wrapper that injects a local storage inspector into an app.
class StorageInspector extends StatefulWidget {
  /// Creates a debug-only wrapper around [child].
  const StorageInspector({
    required this.child,
    required this.adapters,
    this.controller,
    this.enabled = true,
    this.options = const StorageInspectorOptions(),
    super.key,
  });

  /// App subtree wrapped by the inspector integration.
  final Widget child;

  /// Storage adapters that should be available in the inspector.
  final List<StorageAdapter> adapters;

  /// Optional externally managed controller instance.
  final StorageInspectorController? controller;

  /// Whether the inspector is active in non-release builds.
  final bool enabled;

  /// Visual and interaction options for the inspector.
  final StorageInspectorOptions options;

  /// Returns a [TransitionBuilder] for attaching the inspector to `MaterialApp`.
  static TransitionBuilder builder({
    required List<StorageAdapter> adapters,
    StorageInspectorController? controller,
    bool enabled = true,
    StorageInspectorOptions options = const StorageInspectorOptions(),
  }) {
    return (context, child) {
      return StorageInspector(
        enabled: enabled,
        options: options,
        adapters: adapters,
        controller: controller,
        child: child ?? const SizedBox.shrink(),
      );
    };
  }

  @override
  State<StorageInspector> createState() => _StorageInspectorState();
}

class _StorageInspectorState extends State<StorageInspector> {
  late final StorageInspectorController _controller;
  late final bool _ownsController;
  bool _isInspectorOpen = false;
  DateTime? _lastTapAt;
  int _tapCount = 0;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        StorageInspectorController(
          adapters: widget.adapters,
          autoRefreshInterval: widget.options.autoRefreshInterval,
        );
    _ownsController = widget.controller == null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.initialize();
    });
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _openInspector() async {
    if (!mounted || _isInspectorOpen) {
      return;
    }
    setState(() {
      _isInspectorOpen = true;
    });
    if (widget.options.useOverlay) {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Storage inspector',
        barrierColor: Colors.black.withValues(alpha: 0.38),
        pageBuilder: (context, _, __) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.center,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1400,
                    maxHeight: 920,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: StorageInspectorPanel(
                      controller: _controller,
                      title: widget.options.title,
                      onClose: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) {
            return StorageInspectorScreen(
              controller: _controller,
              title: widget.options.title,
            );
          },
        ),
      );
    }
    if (mounted) {
      setState(() {
        _isInspectorOpen = false;
      });
    }
  }

  void _handleTapGesture() {
    final requiredTaps = widget.options.tapCountToOpen;
    if (requiredTaps <= 0) {
      return;
    }
    final now = DateTime.now();
    if (_lastTapAt == null ||
        now.difference(_lastTapAt!) > const Duration(seconds: 1)) {
      _tapCount = 1;
    } else {
      _tapCount += 1;
    }
    _lastTapAt = now;
    if (_tapCount >= requiredTaps) {
      _tapCount = 0;
      _openInspector();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || kReleaseMode) {
      return widget.child;
    }

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        widget.options.openShortcut: const ActivateIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<Intent>(
            onInvoke: (intent) {
              _openInspector();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _handleTapGesture,
            onLongPress:
                widget.options.enableLongPressGesture ? _openInspector : null,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  widget.child,
                  if (widget.options.showBubble)
                    StorageBubble(onTap: _openInspector),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
