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

  /// Key placed on the child subtree so we can obtain a BuildContext that
  /// lives *inside* any MaterialApp/Navigator the user provides as [child].
  final GlobalKey _childKey = GlobalKey(debugLabel: 'StorageInspector.child');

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

  /// Returns the best available [BuildContext] for showing dialogs/routes.
  ///
  /// Prefers the child context (which lives inside any MaterialApp the caller
  /// wraps) so that a Navigator and Overlay are always available.  Falls back
  /// to the widget's own context when the child has not yet been laid out.
  BuildContext get _navigatorContext {
    return _childKey.currentContext ?? context;
  }

  Future<void> _openInspector() async {
    if (_isInspectorOpen) {
      return;
    }

    // Obtain a context that has a Navigator.  If StorageInspector is placed
    // above MaterialApp (the common pattern in main.dart) the widget's own
    // context has no Navigator; the child key context does.
    final ctx = _navigatorContext;
    final navigator =
        Navigator.maybeOf(ctx, rootNavigator: false) ??
        Navigator.maybeOf(ctx, rootNavigator: true);

    if (navigator == null || !navigator.mounted) {
      // Navigator is not ready yet — ignore this tap.
      return;
    }

    if (!mounted) return;
    setState(() => _isInspectorOpen = true);

    try {
      if (widget.options.useOverlay) {
        await showGeneralDialog<void>(
          context: navigator.context,
          barrierDismissible: true,
          barrierLabel: 'Storage inspector',
          barrierColor: Colors.black.withValues(alpha: 0.38),
          transitionDuration: const Duration(milliseconds: 220),
          transitionBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1.0).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut),
                ),
                child: child,
              ),
            );
          },
          pageBuilder: (context, _, __) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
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
        await navigator.push(
          MaterialPageRoute<void>(
            builder:
                (context) => StorageInspectorScreen(
                  controller: _controller,
                  title: widget.options.title,
                ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isInspectorOpen = false);
      }
    }
  }

  void _handleTapGesture() {
    final requiredTaps = widget.options.tapCountToOpen;
    if (requiredTaps <= 0) return;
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

    // Wrap the child with a Key so we can obtain a BuildContext that lives
    // inside the user's MaterialApp/Navigator subtree.
    final child = KeyedSubtree(key: _childKey, child: widget.child);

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
                  child,
                  if (widget.options.showBubble)
                    StorageBubble(
                      controller: _controller,
                      onTap: _openInspector,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
