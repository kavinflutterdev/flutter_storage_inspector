# flutter_storage_inspector

`flutter_storage_inspector` is a debug-only Flutter package for inspecting,
searching, editing, exporting, and managing local application storage from a
polished Material 3 interface.

## Overview

The package is designed for Flutter developers who want fast visibility into
local data during development without building temporary debug pages or adding
repetitive print statements. Wrap your app, enable the inspector in debug, and
open it through a floating bubble, a keyboard shortcut, or a configurable
gesture.

## Features

- Debug-only wrapper with automatic release-build suppression.
- Overlay inspector with a draggable launcher bubble.
- Optional full-screen inspector page.
- SharedPreferences adapter.
- SharedPreferences Async adapter.
- GetStorage adapter support for one or more containers.
- Flutter Secure Storage adapter support.
- Hive adapter support for configured boxes.
- Search by key, value, or storage source.
- Type filters for `String`, `int`, `bool`, `double`, `List`, `Map`, `JSON`,
  and `null`.
- Sorting by key, value size, type, or recent edits.
- Inline copy, edit, delete, clear, refresh, and clipboard-based export flows.
- JSON tree viewer for structured values.
- Responsive layout for mobile, tablet, and desktop.

## Installation

```yaml
dependencies:
  flutter_storage_inspector: ^0.0.1
```

## Quick Start

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter_storage_inspector/flutter_storage_inspector.dart';

runApp(
  StorageInspector(
    enabled: kDebugMode,
    adapters: StorageInspectorAdapters.defaults(
      getStorageContainers: ['inspector_demo'],
      hiveBoxes: ['inspector_demo_box'],
    ),
    child: const MyApp(),
  ),
);
```

You can also attach it with `MaterialApp.builder`:

```dart
MaterialApp(
  builder: StorageInspector.builder(
    enabled: kDebugMode,
    adapters: StorageInspectorAdapters.defaults(),
  ),
)
```

## Supported Storage

- SharedPreferences
- SharedPreferences Async
- GetStorage
- Flutter Secure Storage
- Hive

## Example

The [`example/`](example) app seeds sample data into supported storage backends
and demonstrates both overlay and full-screen inspector access.

## Screenshots

Screenshot placeholders will be added after the UI is finalized for the first
stable release.

## GIF Demonstration

GIF demonstration placeholder.

## FAQ

**Does this run in release builds?**

No. `StorageInspector` returns the child app unchanged when `kReleaseMode` is
true.

**Do I need to register every key manually?**

No. The built-in adapters read keys directly from their configured storage
backends.

**Why do Hive boxes still need configuration?**

Hive does not expose every possible box globally unless it is opened. The
package inspects the boxes you explicitly register.

## Troubleshooting

- If a storage tab is empty, confirm that the storage backend has been
  initialized before launching the app.
- If secure storage is unsupported on a specific platform target, the adapter
  may surface a backend error message in the inspector tab.
- If you do not see the overlay, confirm `enabled` is `true` and the app is not
  running in release mode.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, validation, and pull request
guidance.

## License

MIT. See [LICENSE](LICENSE).
