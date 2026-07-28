# Architecture

`accessible_reorder` separates committed application state from short-lived
interaction state. This keeps the package compatible with any state-management
approach and makes every input mechanism produce the same result type.

## Data flow

```text
caller-owned items
       |
       v
list/grid widget ---- stable itemId + policy
       |
       v
transient coordinator preview
       |
       +---- cancel --------> restore interaction baseline
       |
       +---- commit --------> one ReorderMove<T>
                                    |
                                    v
                         caller applies and rebuilds
```

The widget copies the visible order while an interaction is active. It never
mutates the caller's list. On commit, the caller can use `reorderedCopy` or map
the move into an application-specific command.

## Core contracts

### Stable identity

`itemId` must return one unique, stable value per item. The coordinator rejects
duplicates early. Identity allows lazy children and focus state to follow an
item as its index changes.

### Final-index semantics

`ReorderMove.fromIndex` is the position at pickup. `toIndex` is the final
position after removal and insertion. Moving `a` from 0 to 2 in `[a, b, c]`
therefore yields `[b, c, a]`. This rule is shared by list, grid, keyboard,
semantics, and utility APIs.

### Controlled ownership

The package emits one immutable move and waits for new `items` from the caller.
External order changes during an active interaction end the internal session so
stale previews cannot overwrite newer application state.

### Policy

`ReorderPolicy.canPickUp` decides whether an interaction can begin.
`canDrop` evaluates the original index and a candidate final index. Both are
optional and default to allowing the operation.

## Input adapters

- Lists delegate pointer movement and edge auto-scroll to Flutter's native
  reorderable list while normalizing its indexes.
- Grids combine lazy grid children, drag targets, stable-key lookup, and
  viewport-edge scrolling.
- Keyboard input uses a preview session that can be committed or rolled back.
- Custom semantics actions perform atomic moves through the same coordinator.

All adapters end in the same `ReorderMove<T>` callback. `inputKind` records the
mechanism that committed the move for analytics or application behavior without
coupling those concerns to the widgets.

## Rendering and extensibility

Applications own the visual item. The builder receives a fully configured
`AccessibleReorderHandle`, which can be positioned in a list tile, card, stack,
or custom layout. `handleBuilder` changes handle content, `feedbackBuilder`
changes grid drag feedback, and the list exposes Flutter's proxy decorator.

Messages are abstracted by `ReorderMessages`, avoiding an `intl` dependency and
allowing applications to use their existing localization solution.

## Failure handling

- Duplicate IDs throw `ArgumentError` because state preservation would be
  ambiguous.
- Empty semantic labels assert in debug builds.
- Invalid utility indexes throw `RangeError`.
- Rejected policy destinations preserve the current preview and announce that
  the move is blocked.
- External collection changes invalidate an active interaction instead of
  committing against stale indexes.

## Dependency strategy

The runtime depends only on Flutter. This is deliberate: state stores,
localization frameworks, analytics clients, and domain models stay in the host
application. The example app demonstrates integration without defining a shared
application architecture package.
