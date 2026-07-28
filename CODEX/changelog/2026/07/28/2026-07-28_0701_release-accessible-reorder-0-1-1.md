# Release accessible_reorder 0.1.1

Prepared `accessible_reorder` 0.1.1 for a GitHub-first release and manual
acceptance before any pub.dev publication.

## Changes

- Standardized package documentation under `doc/` and added release and
  security guidance.
- Added a focused `.pubignore`, screenshot metadata, and warning-free package
  validation.
- Enforced 85% line coverage, Flutter 3.44.0 compatibility, API documentation,
  golden tests, and example builds for all six declared platforms in CI.
- Added a tag workflow that validates release metadata and creates the GitHub
  release from the matching changelog entry.
- Kept the public Dart API and runtime behavior unchanged.

## Verification

- `dart format --output=none --set-exit-if-changed lib test example/lib example/test tool`
- `flutter analyze`
- `flutter test --coverage --exclude-tags golden` — 18 tests, 86.69% line coverage
- `flutter test --tags golden test/accessible_collections_golden_test.dart` — 3 tests
- `dart doc` — 0 warnings and 0 errors
- `dart pub publish --dry-run` — 322 KB archive with no package-content warnings
- `flutter analyze && flutter test` in `example/` — 2 tests
- Local Web release, macOS release, and iOS simulator builds

The GitHub tag is intentionally published before manual device and
assistive-technology validation. pub.dev publication remains a separate,
explicitly approved step.
