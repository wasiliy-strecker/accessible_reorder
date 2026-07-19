# Add GitHub repository metadata

Prepared the package for its first public GitHub release.

## Changed

- Added homepage, repository, and issue tracker URLs to `pubspec.yaml`.
- Added the GitHub Actions status badge to the README.
- Documented installation from the immutable `v0.1.0` Git tag.
- Kept pub.dev publication explicitly disabled for this release.

## Verification

- `dart format --output=none --set-exit-if-changed lib test example/lib example/test`
- `flutter analyze`
- `flutter test --coverage`
- `cd example && flutter analyze && flutter test`
- `dart doc`
