import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/reorder_messages.dart';

enum ReorderCommand { previous, next, up, down, left, right, start, end }

class ReorderItemScopeData {
  const ReorderItemScopeData({
    required this.itemLabel,
    required this.index,
    required this.total,
    required this.enabled,
    required this.active,
    required this.anyMoveActive,
    required this.messages,
    required this.keyboardCommands,
    required this.semanticCommands,
    required this.wrapDragHandle,
    required this.onToggle,
    required this.onCancel,
    required this.onKeyboardCommand,
    required this.onSemanticCommand,
  });

  final String itemLabel;
  final int index;
  final int total;
  final bool enabled;
  final bool active;
  final bool anyMoveActive;
  final ReorderMessages messages;
  final Map<LogicalKeyboardKey, ReorderCommand> keyboardCommands;
  final Map<String, ReorderCommand> semanticCommands;
  final Widget Function(Widget child) wrapDragHandle;
  final VoidCallback onToggle;
  final VoidCallback onCancel;
  final ValueChanged<ReorderCommand> onKeyboardCommand;
  final ValueChanged<ReorderCommand> onSemanticCommand;
}

class ReorderItemScope extends InheritedWidget {
  const ReorderItemScope({required this.data, required super.child, super.key});

  final ReorderItemScopeData data;

  static ReorderItemScopeData of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<ReorderItemScope>();
    assert(
      scope != null,
      'AccessibleReorderHandle must be built inside an '
      'AccessibleReorderableListView or AccessibleReorderableGridView item.',
    );
    return scope!.data;
  }

  @override
  bool updateShouldNotify(ReorderItemScope oldWidget) => true;
}
