# Stabilize cross-platform CI

Separated platform-independent tests from visual regression tests after the
first public CI run exposed macOS-to-Linux golden image differences.

## Changed

- Tagged the three screenshot comparisons as `golden` tests.
- Kept logic, accessibility, and example tests on Ubuntu.
- Added a dedicated macOS 15 golden-test job matching the baseline platform.
- Pinned Flutter 3.44.6 across CI jobs for reproducible snapshots.
- Updated `actions/checkout` to the Node 24-based v6 release.

## Verification

- `dart format --output=none --set-exit-if-changed lib test example/lib example/test`
- `flutter analyze`
- `flutter test --coverage --exclude-tags golden`
- `flutter test --tags golden test/accessible_collections_golden_test.dart`
- `cd example && flutter test`
