/// User-facing text used by reorder handles and accessibility announcements.
///
/// Implement this interface to localize a collection without adding an `intl`
/// dependency to the package.
abstract interface class ReorderMessages {
  /// Text shown when hovering a reorder handle.
  String handleTooltip(String itemLabel);

  /// Hint exposed while an item is idle.
  String idleHint(String itemLabel);

  /// Hint exposed while an item is in keyboard move mode.
  String movingHint(String itemLabel);

  /// Semantic value describing the current position.
  String position(int index, int total);

  /// Announcement emitted when move mode starts.
  String pickedUp(String itemLabel, int index, int total);

  /// Announcement emitted for each keyboard preview move.
  String moved(String itemLabel, int index, int total);

  /// Announcement emitted after committing a move.
  String dropped(String itemLabel, int index, int total);

  /// Announcement emitted after cancelling a move.
  String cancelled(String itemLabel, int index, int total);

  /// Announcement emitted for a rejected pickup or drop.
  String blocked(String itemLabel);

  /// Custom semantics action for moving one position earlier.
  String get moveBeforeAction;

  /// Custom semantics action for moving one position later.
  String get moveAfterAction;

  /// Custom semantics action for moving to the first position.
  String get moveToStartAction;

  /// Custom semantics action for moving to the final position.
  String get moveToEndAction;
}

/// Default English messages for accessible reordering.
class EnglishReorderMessages implements ReorderMessages {
  /// Creates the default English message set.
  const EnglishReorderMessages();

  @override
  String blocked(String itemLabel) => '$itemLabel cannot be moved there.';

  @override
  String cancelled(String itemLabel, int index, int total) {
    return 'Move cancelled. $itemLabel returned to position '
        '${index + 1} of $total.';
  }

  @override
  String dropped(String itemLabel, int index, int total) {
    return '$itemLabel dropped at position ${index + 1} of $total.';
  }

  @override
  String handleTooltip(String itemLabel) => 'Reorder $itemLabel';

  @override
  String idleHint(String itemLabel) {
    return 'Press Space or Enter to pick up $itemLabel.';
  }

  @override
  String get moveAfterAction => 'Move after';

  @override
  String get moveBeforeAction => 'Move before';

  @override
  String moved(String itemLabel, int index, int total) {
    return '$itemLabel moved to position ${index + 1} of $total.';
  }

  @override
  String movingHint(String itemLabel) {
    return 'Moving $itemLabel. Use arrow keys, then press Space or Enter to '
        'drop. Press Escape to cancel.';
  }

  @override
  String pickedUp(String itemLabel, int index, int total) {
    return '$itemLabel picked up at position ${index + 1} of $total.';
  }

  @override
  String position(int index, int total) => 'Position ${index + 1} of $total';

  @override
  String get moveToEndAction => 'Move to end';

  @override
  String get moveToStartAction => 'Move to start';
}
