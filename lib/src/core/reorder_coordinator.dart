import 'reorder_move.dart';
import 'reorder_policy.dart';

/// Mutable interaction state shared by the list and grid widgets.
class ReorderCoordinator<T> {
  ReorderCoordinator({
    required List<T> items,
    required Object Function(T item) itemId,
    required ReorderPolicy<T> policy,
  }) : this._(items, itemId, policy);

  ReorderCoordinator._(List<T> items, this._itemId, this._policy)
    : _items = List<T>.of(items) {
    _validateUniqueIds(_items);
  }

  Object Function(T item) _itemId;
  ReorderPolicy<T> _policy;
  List<T> _items;
  List<T>? _baseline;
  Object? _activeId;
  int? _sourceIndex;
  ReorderInputKind? _inputKind;

  List<T> get items => _items;
  bool get isActive => _activeId != null;
  Object? get activeId => _activeId;
  ReorderInputKind? get inputKind => _inputKind;

  void updateConfiguration({
    required Object Function(T item) itemId,
    required ReorderPolicy<T> policy,
  }) {
    _itemId = itemId;
    _policy = policy;
    _validateUniqueIds(_items);
  }

  /// Synchronizes external data and returns whether an active move was ended.
  bool synchronize(List<T> externalItems) {
    _validateUniqueIds(externalItems);
    final wasActive = isActive;
    if (wasActive && !_sameIdOrder(externalItems, _baseline!)) {
      _clearSession();
    }
    if (!isActive) {
      _items = List<T>.of(externalItems);
    }
    return wasActive && !isActive;
  }

  Object idOf(T item) => _itemId(item);

  int indexOfId(Object itemId) {
    return _items.indexWhere((item) => _itemId(item) == itemId);
  }

  bool isActiveItem(Object itemId) => _activeId == itemId;

  bool allowsPickupAt(int index) {
    if (index < 0 || index >= _items.length) {
      return false;
    }
    return _policy.allowsPickup(_items[index], index);
  }

  bool startAt(int index, ReorderInputKind inputKind) {
    if (isActive || !allowsPickupAt(index)) {
      return false;
    }
    _baseline = List<T>.of(_items);
    _activeId = _itemId(_items[index]);
    _sourceIndex = index;
    _inputKind = inputKind;
    return true;
  }

  bool startById(Object itemId, ReorderInputKind inputKind) {
    return startAt(indexOfId(itemId), inputKind);
  }

  bool canMoveTo(int targetIndex) {
    if (!isActive || targetIndex < 0 || targetIndex >= _items.length) {
      return false;
    }
    final currentIndex = indexOfId(_activeId!);
    if (currentIndex == -1) {
      return false;
    }
    final item = _items[currentIndex];
    return _policy.allowsDrop(item, _sourceIndex!, targetIndex);
  }

  bool moveTo(int targetIndex) {
    if (!canMoveTo(targetIndex)) {
      return false;
    }
    final currentIndex = indexOfId(_activeId!);
    if (currentIndex == targetIndex) {
      return true;
    }
    final item = _items.removeAt(currentIndex);
    _items.insert(targetIndex, item);
    return true;
  }

  ReorderMove<T>? commit() {
    if (!isActive) {
      return null;
    }
    final itemId = _activeId!;
    final targetIndex = indexOfId(itemId);
    final item = _items[targetIndex];
    final move = ReorderMove<T>(
      item: item,
      itemId: itemId,
      fromIndex: _sourceIndex!,
      toIndex: targetIndex,
      inputKind: _inputKind!,
    );
    _clearSession();
    return move;
  }

  int? cancel() {
    if (!isActive) {
      return null;
    }
    final sourceIndex = _sourceIndex;
    _items = _baseline!;
    _clearSession();
    return sourceIndex;
  }

  void _clearSession() {
    _baseline = null;
    _activeId = null;
    _sourceIndex = null;
    _inputKind = null;
  }

  bool _sameIdOrder(List<T> first, List<T> second) {
    if (first.length != second.length) {
      return false;
    }
    for (var index = 0; index < first.length; index += 1) {
      if (_itemId(first[index]) != _itemId(second[index])) {
        return false;
      }
    }
    return true;
  }

  void _validateUniqueIds(List<T> values) {
    final ids = <Object>{};
    for (final item in values) {
      final id = _itemId(item);
      if (!ids.add(id)) {
        throw ArgumentError.value(
          id,
          'itemId',
          'Every item must have a unique, stable ID.',
        );
      }
    }
  }
}
