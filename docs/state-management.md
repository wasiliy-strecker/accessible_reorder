# State-management recipes

`accessible_reorder` is controlled: pass the current items, then apply the
committed `ReorderMove<T>` in your own state layer. The package never changes the
caller's collection in place.

## setState

```dart
onReorder: (move) {
  setState(() {
    tasks = reorderedCopy(tasks, move);
  });
},
```

## Riverpod

Keep Flutter widgets outside the notifier and expose a domain-level operation:

```dart
class TasksNotifier extends Notifier<List<Task>> {
  @override
  List<Task> build() => loadInitialTasks();

  void reorder(ReorderMove<Task> move) {
    state = reorderedCopy(state, move);
  }
}
```

Then forward the callback:

```dart
AccessibleReorderableListView<Task>(
  items: ref.watch(tasksProvider),
  itemId: (task) => task.id,
  semanticLabelBuilder: (task) => task.title,
  onReorder: ref.read(tasksProvider.notifier).reorder,
  itemBuilder: buildTask,
)
```

## BLoC

Translate the package event into an application event:

```dart
sealed class TasksEvent {}

final class TaskReordered extends TasksEvent {
  TaskReordered(this.move);

  final ReorderMove<Task> move;
}

on<TaskReordered>((event, emit) {
  emit(state.copyWith(tasks: reorderedCopy(state.tasks, event.move)));
});
```

Widget integration remains a single line:

```dart
onReorder: (move) => context.read<TasksBloc>().add(TaskReordered(move)),
```

## Persisting order

Optimistic updates usually give the best interaction:

1. Apply the move immediately to local state.
2. Persist stable item IDs and their resulting ranks.
3. Roll back or refresh from the authoritative source if persistence fails.

Do not persist only `fromIndex` and `toIndex` when concurrent edits are
possible. Use `move.itemId` plus application-specific ordering or version data.

## Analytics

`move.inputKind` distinguishes mouse, touch, stylus, keyboard, and assistive
technology. Treat this as interaction telemetry, not as identity or sensitive
user data. Analytics must never be required for the reorder operation to work.

## Derived or filtered collections

Indexes refer to the exact `items` collection passed to the widget. If the UI is
filtered or grouped, translate the move using stable IDs before modifying the
source collection. Avoid applying display indexes directly to a differently
ordered domain list.
