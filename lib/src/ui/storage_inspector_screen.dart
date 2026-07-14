import 'package:flutter/material.dart';

import '../controllers/storage_inspector_controller.dart';
import 'storage_inspector_panel.dart';

/// Full-screen route for the inspector.
class StorageInspectorScreen extends StatefulWidget {
  const StorageInspectorScreen({
    required this.controller,
    this.title = 'Storage Inspector',
    super.key,
  });

  final StorageInspectorController controller;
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
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StorageInspectorPanel(
          controller: widget.controller,
          title: widget.title,
        ),
      ),
    );
  }
}
