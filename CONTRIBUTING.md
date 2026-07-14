# Contributing

Thanks for contributing to `flutter_storage_inspector`.

## Development Setup

1. Install a compatible Flutter SDK.
2. Fork and clone the repository.
3. Create a feature branch from `main`.
4. Run `flutter pub get`.
5. Use the example app to validate UI and adapter changes.

## Local Validation

Run the following commands before opening a pull request:

```bash
dart format .
flutter analyze
flutter test
cd example
flutter test
flutter build web
```

## Pull Requests

- Keep each change focused and easy to review.
- Add or update tests when behavior changes.
- Update package documentation when public APIs or workflows change.
- Prefer backward-compatible API evolution when possible.

## Reporting Issues

Use the issue templates once the public repository is configured. Include the
Flutter version, platform, storage backend, expected behavior, and actual
behavior whenever possible.
