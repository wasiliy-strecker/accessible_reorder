# Contributing

Thanks for helping make reordering in Flutter more inclusive and predictable.

## Before opening a change

- Keep the package state-management agnostic.
- Avoid new runtime dependencies unless they solve a package-level need that
  cannot reasonably be implemented with Flutter itself.
- Preserve parity between pointer, touch, keyboard, and assistive-technology
  workflows.
- Treat stable item IDs and controlled external state as API contracts.
- Never commit user data, credentials, signing material, or private documents.

For substantial API or behavior changes, start with an issue describing the
use case, accessibility impact, alternatives, and migration path.

## Local setup

Install a compatible Flutter SDK, then run:

```sh
flutter pub get
cd example && flutter pub get && cd ..
```

## Required checks

```sh
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test
cd example && flutter analyze && flutter test
```

Run the catalog for behavior that benefits from manual input testing:

```sh
cd example
flutter run
```

## Testing expectations

Every behavior change should include focused automated coverage. Reordering
changes normally require tests for more than one input mechanism. Accessibility
changes should verify the semantics tree and, where possible, announcements,
focus, high contrast, reduced motion, and text scaling.

Before publishing a GitHub release to pub.dev, manually exercise the catalog
with:

- Keyboard-only navigation on desktop or web
- TalkBack on Android
- VoiceOver on iOS or macOS
- Mouse and touch input
- LTR and RTL directionality
- Light, dark, and high-contrast themes

## Pull requests

Keep commits scoped and use an imperative subject. A pull request should explain
the user-facing outcome, API impact, accessibility impact, tests performed, and
include screenshots or recordings for visual changes.
