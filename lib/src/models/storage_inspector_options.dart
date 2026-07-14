import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// UI and behavior configuration for the inspector wrapper.
final class StorageInspectorOptions {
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

  final String title;
  final bool showBubble;
  final bool useOverlay;
  final bool enableLongPressGesture;
  final int tapCountToOpen;
  final Duration autoRefreshInterval;
  final ShortcutActivator openShortcut;
}
