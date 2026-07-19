import 'reorder_move.dart';

/// Returns a new list with [move] applied.
///
/// Both indexes use final-index semantics: moving index `0` to index `2` in
/// `[a, b, c]` returns `[b, c, a]`.
List<T> reorderedCopy<T>(List<T> items, ReorderMove<T> move) {
  return reorderedCopyByIndex(
    items,
    fromIndex: move.fromIndex,
    toIndex: move.toIndex,
  );
}

/// Returns a new list with one item moved from [fromIndex] to [toIndex].
List<T> reorderedCopyByIndex<T>(
  List<T> items, {
  required int fromIndex,
  required int toIndex,
}) {
  RangeError.checkValidIndex(fromIndex, items, 'fromIndex');
  RangeError.checkValidIndex(toIndex, items, 'toIndex');

  final result = List<T>.of(items);
  final item = result.removeAt(fromIndex);
  result.insert(toIndex, item);
  return result;
}
