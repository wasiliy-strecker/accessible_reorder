import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'reorder_item_scope.dart';

/// The keyboard, screen-reader, and pointer control for one reorderable item.
///
/// Collection item builders receive a configured instance. Place it wherever
/// the drag handle should appear. A manually created handle also works when it
/// is built below the collection's item scope.
class AccessibleReorderHandle extends StatefulWidget {
  /// Creates a handle around [child].
  const AccessibleReorderHandle({required this.child, super.key});

  /// The visible handle content, usually a drag-handle icon.
  final Widget child;

  @override
  State<AccessibleReorderHandle> createState() {
    return _AccessibleReorderHandleState();
  }
}

class _AccessibleReorderHandleState extends State<AccessibleReorderHandle> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'Reorder handle');
  bool _showFocusHighlight = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = ReorderItemScope.of(context);
    final shortcuts = <ShortcutActivator, Intent>{
      const SingleActivator(LogicalKeyboardKey.space): const _ToggleIntent(),
      const SingleActivator(LogicalKeyboardKey.enter): const _ToggleIntent(),
      if (scope.active)
        const SingleActivator(LogicalKeyboardKey.escape): const _CancelIntent(),
      if (scope.active)
        for (final entry in scope.keyboardCommands.entries)
          SingleActivator(entry.key): _MoveIntent(entry.value),
    };
    final actions = <Type, Action<Intent>>{
      _ToggleIntent: CallbackAction<_ToggleIntent>(
        onInvoke: (_) {
          scope.onToggle();
          return null;
        },
      ),
      _CancelIntent: CallbackAction<_CancelIntent>(
        onInvoke: (_) {
          scope.onCancel();
          return null;
        },
      ),
      _MoveIntent: CallbackAction<_MoveIntent>(
        onInvoke: (intent) {
          scope.onKeyboardCommand(intent.command);
          return null;
        },
      ),
    };
    final customActions = <CustomSemanticsAction, VoidCallback>{
      for (final entry in scope.semanticCommands.entries)
        CustomSemanticsAction(label: entry.key): () {
          scope.onSemanticCommand(entry.value);
        },
    };
    final theme = Theme.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final focusColor = theme.colorScheme.primary;
    final handle = Tooltip(
      excludeFromSemantics: true,
      message: scope.messages.handleTooltip(scope.itemLabel),
      triggerMode: TooltipTriggerMode.tap,
      child: Listener(
        onPointerDown: (_) => _focusNode.requestFocus(),
        child: FocusableActionDetector(
          actions: actions,
          enabled: scope.enabled,
          focusNode: _focusNode,
          mouseCursor: scope.enabled
              ? SystemMouseCursors.grab
              : SystemMouseCursors.forbidden,
          onShowFocusHighlight: (value) {
            if (mounted) {
              setState(() => _showFocusHighlight = value);
            }
          },
          shortcuts: shortcuts,
          child: Semantics(
            button: true,
            container: true,
            customSemanticsActions: customActions,
            enabled: scope.enabled,
            focusable: scope.enabled,
            focused: _focusNode.hasFocus,
            hint: scope.active
                ? scope.messages.movingHint(scope.itemLabel)
                : scope.messages.idleHint(scope.itemLabel),
            label: scope.messages.handleTooltip(scope.itemLabel),
            onTap: scope.enabled ? scope.onToggle : null,
            sortKey: OrdinalSortKey(scope.index.toDouble()),
            value: scope.messages.position(scope.index, scope.total),
            child: ExcludeSemantics(
              child: AnimatedContainer(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _showFocusHighlight
                        ? focusColor
                        : Colors.transparent,
                    width: highContrast ? 3 : 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: _showFocusHighlight
                      ? focusColor.withValues(alpha: 0.12)
                      : Colors.transparent,
                ),
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 120),
                alignment: Alignment.center,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
    return scope.wrapDragHandle(handle);
  }
}

class _ToggleIntent extends Intent {
  const _ToggleIntent();
}

class _CancelIntent extends Intent {
  const _CancelIntent();
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.command);

  final ReorderCommand command;
}
