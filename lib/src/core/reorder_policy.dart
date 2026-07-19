import 'package:flutter/foundation.dart';

/// Decides which items may be picked up and where they may be dropped.
@immutable
class ReorderPolicy<T> {
  /// Creates a policy from optional pickup and drop predicates.
  const ReorderPolicy({this.canPickUp, this.canDrop});

  /// Whether [item] at [index] may begin a reorder interaction.
  final bool Function(T item, int index)? canPickUp;

  /// Whether [item] may move from [fromIndex] to final [toIndex].
  final bool Function(T item, int fromIndex, int toIndex)? canDrop;

  /// Evaluates [canPickUp], defaulting to `true`.
  bool allowsPickup(T item, int index) => canPickUp?.call(item, index) ?? true;

  /// Evaluates [canDrop], defaulting to `true`.
  bool allowsDrop(T item, int fromIndex, int toIndex) {
    return canDrop?.call(item, fromIndex, toIndex) ?? true;
  }
}
