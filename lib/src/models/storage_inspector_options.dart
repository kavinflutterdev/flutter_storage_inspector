import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// UI and behavior configuration for the inspector wrapper.
final class StorageInspectorOptions {
  /// Creates inspector presentation and behavior options.
  const StorageInspectorOptions({
    this.title = 'Storage Inspector',
    this.showBubble = true,
    this.useOverlay = true,
    this.enableLongPressGesture = false,
    this.tapCountToOpen = 0,
    this.autoRefreshInterval = const Duration(seconds: 2),
    this.openShortcut = const SingleActivator(
      LogicalKeyboardKey.keyD,
      control: true,
      shift: true,
    ),
  });

  /// Title used for overlay and full-screen inspector surfaces.
  final String title;

  /// Whether the floating launcher bubble is shown.
  final bool showBubble;

  /// Whether the inspector opens in an overlay instead of a route.
  final bool useOverlay;

  /// Whether a long press opens the inspector.
  final bool enableLongPressGesture;

  /// Number of rapid taps required to open the inspector.
  final int tapCountToOpen;

  /// Periodic refresh interval used when live updates are unavailable.
  final Duration autoRefreshInterval;

  /// Keyboard shortcut used to open the inspector on desktop platforms.
  final ShortcutActivator openShortcut;
}
