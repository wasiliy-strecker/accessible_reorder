# Build accessible reorder

Created `accessible_reorder` as an independent Flutter package and local Git
repository with no changes to the existing app-factory applications.

## Delivered

- Added accessible reorderable list and grid widgets with controlled state.
- Added mouse, touch, stylus, keyboard, RTL, and semantics interactions.
- Added stable identity, reorder policies, localization hooks, and auto-scroll.
- Added a responsive multi-platform catalog and publish-ready documentation.
- Added unit, widget, semantics, scale, pointer, and golden coverage.
- Added CI for formatting, analysis, tests, web builds, and Android APK builds.

## Verification

- `dart format --output=none --set-exit-if-changed lib test example/lib example/test`
- `flutter analyze`
- `flutter test --coverage` — 21 tests, 86.7% line coverage
- `cd example && flutter analyze`
- `cd example && flutter test` — 2 tests
- `cd example && flutter build web --release`
- `cd example && flutter build macos --debug`
- `cd example && flutter build ios --simulator --debug`
- Browser inspection at desktop and mobile sizes, including 160% text scaling

The local Android build could not run because this workstation has no Android
SDK. CI performs `flutter build apk --debug` on Ubuntu.
