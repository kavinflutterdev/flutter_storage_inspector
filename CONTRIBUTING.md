# Contributing

Thanks for contributing to `flutter_storage_inspector`.

## Development Setup

1. Install the Flutter SDK version used by this repository.
2. Clone the repository and switch to a feature branch from `main`.
3. Run `flutter pub get`.
4. Run the example app if your change touches UI or adapter behavior.

## Validation

Before opening a pull request, run:

```bash
dart format .
flutter analyze
flutter test
```

Also verify the example app:

```bash
cd example
flutter test
flutter build web
```

## Pull Requests

- Keep changes focused and easy to review.
- Add or update tests when behavior changes.
- Update the README and changelog when user-facing behavior changes.
- Prefer backward-compatible public API changes whenever possible.

## Reporting Issues

Use the issue templates once the public repository is configured. Include the
storage backend, platform, Flutter version, expected behavior, and actual
behavior when possible.
