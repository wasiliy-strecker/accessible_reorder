import 'package:flutter/foundation.dart';

/// The input mechanism that committed a reorder operation.
enum ReorderInputKind {
  /// A mouse, trackpad, or other indirect pointing device.
  mouse,

  /// A direct touch interaction.
  touch,

  /// A stylus or inverted stylus interaction.
  stylus,

  /// A hardware keyboard interaction.
  keyboard,

  /// A custom semantics action from assistive technology.
  assistiveTechnology,
}

/// An immutable, committed move in a reorderable collection.
///
/// [toIndex] is always the final index after the item has been removed from
/// [fromIndex]. Consumers do not need Flutter's common downward-move index
/// correction.
@immutable
class ReorderMove<T> {
  /// Creates a committed reorder operation.
  const ReorderMove({
    required this.item,
    required this.itemId,
    required this.fromIndex,
    required this.toIndex,
    required this.inputKind,
  });

  /// The item that moved.
  final T item;

  /// The stable identity returned by the collection's `itemId` callback.
  final Object itemId;

  /// The item's index when the interaction began.
  final int fromIndex;

  /// The item's final index when the interaction was committed.
  final int toIndex;

  /// The input mechanism that committed this move.
  final ReorderInputKind inputKind;

  /// Whether this operation changes the list order.
  bool get changed => fromIndex != toIndex;

  @override
  bool operator ==(Object other) {
    return other is ReorderMove<T> &&
        other.item == item &&
        other.itemId == itemId &&
        other.fromIndex == fromIndex &&
        other.toIndex == toIndex &&
        other.inputKind == inputKind;
  }

  @override
  int get hashCode => Object.hash(item, itemId, fromIndex, toIndex, inputKind);

  @override
  String toString() {
    return 'ReorderMove<$T>('
        'itemId: $itemId, '
        'fromIndex: $fromIndex, '
        'toIndex: $toIndex, '
        'inputKind: $inputKind)';
  }
}

/// How a pointer drag is activated.
enum ReorderDragStartMode {
  /// Long press on Android and iOS, immediate drag elsewhere.
  adaptive,

  /// Start dragging as soon as the pointer moves.
  immediate,

  /// Require a long press before dragging.
  longPress,
}

/// Which part of an item starts a pointer drag.
enum ReorderHandleMode {
  /// Only the [AccessibleReorderHandle] starts a pointer drag.
  explicit,

  /// A pointer may drag the whole item; the handle remains the keyboard and
  /// semantics control.
  wholeItem,
}
