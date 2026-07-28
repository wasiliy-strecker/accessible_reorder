# accessible_reorder

[![CI](https://github.com/wasiliy-strecker/accessible_reorder/actions/workflows/ci.yml/badge.svg)](https://github.com/wasiliy-strecker/accessible_reorder/actions/workflows/ci.yml)

Accessible, state-management-agnostic reordering for Flutter lists and grids.

`accessible_reorder` gives pointer, touch, keyboard, and assistive-technology
users the same reorder capabilities. The package owns only temporary interaction
state; your application remains the source of truth.

> Version `0.1.1` is released on GitHub first. Publication to pub.dev follows
> manual platform validation of this exact tag.

![The accessible_reorder catalog showing a responsive reorderable palette grid](https://raw.githubusercontent.com/wasiliy-strecker/accessible_reorder/v0.1.1/doc/images/catalog-grid-dark.png)

## Why this package

Flutter offers a strong native reorderable list, but production interfaces often
also need a reorderable grid, explicit keyboard controls, screen-reader actions,
business constraints, and predictable state-management integration. This package
provides those concerns behind one consistent API without adding a runtime
dependency beyond Flutter.

## Features

- Lazy reorderable lists and fixed-column grids
- Mouse, trackpad, touch, and stylus drag support
- Keyboard pickup, preview, commit, and cancel workflow
- Custom semantics actions for screen readers
- Focus indicators, 48 × 48 logical-pixel handles, and live announcements
- LTR and RTL-aware navigation
- Reduced-motion and high-contrast support
- Stable item identity and final-index move semantics
- Optional pickup and drop policies for locked or constrained items
- Custom messages without forcing an internationalization package
- Controlled state that works with `setState`, Riverpod, BLoC, or any store
- Edge auto-scroll and lazy rendering for large collections

## Installation

### GitHub release

Pin the package to the immutable `v0.1.1` release tag:

```yaml
dependencies:
  accessible_reorder:
    git:
      url: https://github.com/wasiliy-strecker/accessible_reorder.git
      ref: v0.1.1
```

### pub.dev

After registry publication, install the same validated version with:

```sh
flutter pub add accessible_reorder
```

For local package development, use a path dependency:

```yaml
dependencies:
  accessible_reorder:
    path: ../accessible_reorder
```

Then run:

```sh
flutter pub get
```

## Quick start

```dart
import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter/material.dart';

class Task {
  const Task(this.id, this.title);

  final String id;
  final String title;
}

class TaskList extends StatefulWidget {
  const TaskList({super.key});

  @override
  State<TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<TaskList> {
  List<Task> tasks = const [
    Task('design', 'Review design'),
    Task('tests', 'Add widget tests'),
    Task('release', 'Prepare release'),
  ];

  @override
  Widget build(BuildContext context) {
    return AccessibleReorderableListView<Task>(
      items: tasks,
      itemId: (task) => task.id,
      semanticLabelBuilder: (task) => task.title,
      onReorder: (move) {
        setState(() => tasks = reorderedCopy(tasks, move));
      },
      itemBuilder: (context, task, index, reorderHandle) {
        return Card(
          child: ListTile(
            title: Text(task.title),
            trailing: reorderHandle,
          ),
        );
      },
    );
  }
}
```

The callback receives exactly one committed `ReorderMove<T>`. Both
`fromIndex` and `toIndex` use final-index semantics, so consumers do not need
Flutter's usual downward-move correction.

## Reorderable grids

Use the same callbacks with a column count:

```dart
AccessibleReorderableGridView<Task>(
  items: tasks,
  itemId: (task) => task.id,
  semanticLabelBuilder: (task) => task.title,
  crossAxisCount: 3,
  onReorder: (move) => setState(() => tasks = reorderedCopy(tasks, move)),
  itemBuilder: (context, task, index, reorderHandle) {
    return Card(
      child: Stack(
        children: [
          Center(child: Text(task.title)),
          Positioned(top: 4, right: 4, child: reorderHandle),
        ],
      ),
    );
  },
)
```

## Input contract

| Input | Action |
| --- | --- |
| Pointer or touch | Drag the handle; touch uses long press in adaptive mode |
| `Space` or `Enter` | Pick up the focused item, then commit it |
| Arrow keys | Preview a move while the item is picked up |
| `Home` / `End` | Preview the first or final valid position |
| `Escape` | Cancel and restore the original order |
| Screen reader | Invoke Move before/after/start/end custom actions |

Horizontal list and grid navigation follows the current text direction.

## Business rules

Use a `ReorderPolicy<T>` to lock items or reject destinations:

```dart
policy: ReorderPolicy<Task>(
  canPickUp: (task, index) => task.id != 'pinned',
  canDrop: (task, fromIndex, toIndex) => toIndex > 0,
),
```

The same policy is enforced for every input mechanism.

## Drag behavior

`ReorderDragStartMode.adaptive` requires a long press on Android and iOS and
starts immediately on desktop and web. Choose `immediate` or `longPress` to
override that behavior. `ReorderHandleMode.explicit` limits pointer dragging to
the supplied handle; `wholeItem` lets the complete item start a drag while the
handle remains its keyboard and semantics control.

## Localization

The default copy is English. Implement `ReorderMessages` and pass it through
`messages` to localize tooltips, hints, semantics actions, and announcements.
No `intl` dependency is imposed on the host application.

## Architecture and accessibility

- [Accessibility contract](https://github.com/wasiliy-strecker/accessible_reorder/blob/v0.1.1/doc/accessibility.md)
- [Architecture and data flow](https://github.com/wasiliy-strecker/accessible_reorder/blob/v0.1.1/doc/architecture.md)
- [State-management recipes](https://github.com/wasiliy-strecker/accessible_reorder/blob/v0.1.1/doc/state-management.md)
- [Release process](https://github.com/wasiliy-strecker/accessible_reorder/blob/v0.1.1/doc/releasing.md)
- [Roadmap](https://github.com/wasiliy-strecker/accessible_reorder/blob/v0.1.1/ROADMAP.md)
- [Contributing](https://github.com/wasiliy-strecker/accessible_reorder/blob/v0.1.1/CONTRIBUTING.md)

## Run the interactive catalog

```sh
cd example
flutter pub get
flutter run
```

The catalog demonstrates a constrained priority list, a responsive palette
grid, high contrast, dark mode, reduced-motion-aware interactions, and an
in-app keyboard guide.

## Quality checks

```sh
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test --coverage --exclude-tags golden
dart run tool/check_coverage.dart coverage/lcov.info 85
dart doc
dart pub publish --dry-run
cd example && flutter test
```

The test suite covers utilities, pointer and long-press drags, keyboard commit
and rollback, RTL grid movement, semantics actions, policies, large lazy data
sets, accessibility preferences, and visual golden states. CI enforces at least
85% line coverage and validates the example on every declared platform.

## Platform support

The package targets Android, iOS, Linux, macOS, web, and Windows with Flutter
`3.44.0` or newer and Dart `3.12.0` or newer. It contains no platform plugin
code.

## License

MIT. See [LICENSE](LICENSE).
