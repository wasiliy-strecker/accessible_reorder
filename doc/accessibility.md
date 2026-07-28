# Accessibility contract

Accessibility is a primary interaction contract in `accessible_reorder`, not a
secondary representation of pointer dragging.

## Keyboard workflow

Each item builder receives an `AccessibleReorderHandle`. The handle is a focusable
control with a minimum 48 × 48 logical-pixel target.

1. Focus the handle with normal keyboard navigation.
2. Press `Space` or `Enter` to pick up the item.
3. Use arrow keys to preview a new position.
4. Use `Home` or `End` to preview the first or last valid position.
5. Press `Space` or `Enter` again to commit one `ReorderMove<T>`.
6. Press `Escape` to cancel and restore the baseline order.

Vertical lists use Up and Down. Horizontal lists and grids use Left and Right
according to the current `TextDirection`; grid Up and Down move by a row. A move
blocked by `ReorderPolicy` is not committed.

## Screen-reader workflow

The handle exposes:

- A button role and enabled state
- A concise label derived from `semanticLabelBuilder`
- A position value such as “Position 2 of 5”
- Pickup or active-move instructions
- Available custom actions for moving before, after, to start, or to end

Unavailable and policy-rejected actions are omitted. Invoking a custom action
commits one move through the same coordinator and policy used by other inputs.

## Announcements

Pickup, preview, drop, cancellation, and blocked operations produce localized
messages through `ReorderMessages`. On platforms that support direct
announcements, the package uses Flutter's announcement service. It otherwise
updates a small assertive live region so the visual layout is unaffected.

Applications should provide short, unique labels. Do not include the position in
`semanticLabelBuilder`; the package supplies it separately.

## Preferences and visuals

- Focus is shown with a theme-colored border rather than color alone.
- High-contrast mode increases the focus-border width.
- Reduced-motion mode removes the focus animation.
- Dragged content remains represented in place with reduced opacity.
- The caller controls item visuals and remains responsible for sufficient text
  contrast and text-scaling-safe layouts.

## Policy parity

`ReorderPolicy` applies equally to pointer, touch, keyboard, and semantics
actions. A locked item is disabled rather than merely made undraggable. Drop
constraints are checked against final indexes for all input mechanisms.

## Automated coverage

The suite verifies keyboard commit and cancel behavior, semantics labels and
actions, locked handles, pointer and long-press dragging, RTL grid navigation,
large lazy collections, announcement support, and light/dark/high-contrast
golden states.

Automated semantics tests do not replace real assistive-technology testing.

## Manual publication matrix

Before publishing a GitHub release to pub.dev, validate at least:

| Platform | Input or service | Scenarios |
| --- | --- | --- |
| Android | TalkBack and touch | Discover actions, reorder, blocked drop, cancel |
| iOS | VoiceOver and touch | Discover actions, reorder, announcements |
| Web | Keyboard and screen reader | Focus order, pickup, arrows, commit, cancel |
| macOS | VoiceOver, keyboard, mouse | Actions, focus, immediate drag |
| Windows | Narrator, keyboard, mouse | Actions, focus, immediate drag |
| Linux | Keyboard and mouse | Focus, immediate drag, RTL |

Also test large text, high contrast, reduced motion, dark mode, LTR, and RTL.

## Known boundaries

- Assistive technologies may phrase custom semantics actions differently by
  platform and version.
- The current grid uses a fixed cross-axis count and one logical position per
  tile; variable spans are not supported.
- Cross-collection transfers and multi-item moves are outside the current API.
- The package cannot guarantee that custom item content is itself accessible;
  audit everything placed around the supplied handle.
