import 'package:flutter/material.dart';

import '../controllers/storage_inspector_controller.dart';
import 'storage_inspector_panel.dart';

/// Full-screen route for the inspector.
///
/// On mobile the panel fills the entire scaffold body with no extra padding
/// so it uses its own internal spacing.  The AppBar provides a back button
/// and the panel's close button is hidden (use the AppBar back instead).
class StorageInspectorScreen extends StatefulWidget {
  /// Creates the full-screen inspector route.
  const StorageInspectorScreen({
    required this.controller,
    this.title = 'Storage Inspector',
    super.key,
  });

  /// Controller used to drive the inspector state.
  final StorageInspectorController controller;

  /// Title shown in the AppBar.
  final String title;

  @override
  State<StorageInspectorScreen> createState() => _StorageInspectorScreenState();
}

class _StorageInspectorScreenState extends State<StorageInspectorScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.controller.snapshots.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.controller.initialize();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Resize the body when the keyboard appears so the content stays
      // accessible (the panel's search field won't be hidden).
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: false,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      body: SafeArea(
        // Bottom safe area handled by the panel's own list padding.
        bottom: false,
        child: StorageInspectorPanel(
          controller: widget.controller,
          title: widget.title,
          // No onClose — the AppBar back button handles navigation.
        ),
      ),
    );
  }
}
