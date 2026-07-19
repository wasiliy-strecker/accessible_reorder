import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/reorder_coordinator.dart';
import '../core/reorder_messages.dart';
import '../core/reorder_move.dart';
import '../core/reorder_policy.dart';
import 'accessible_reorder_handle.dart';
import 'reorder_announcements.dart';
import 'reorder_builders.dart';
import 'reorder_item_scope.dart';

/// A lazily built, accessible reorderable list.
///
/// The widget owns only transient drag and keyboard-preview state. The caller
/// remains the source of truth and should apply [ReorderMove] in [onReorder].
class AccessibleReorderableListView<T> extends StatefulWidget {
  /// Creates an accessible reorderable list.
  const AccessibleReorderableListView({
    required this.items,
    required this.itemId,
    required this.itemBuilder,
    required this.semanticLabelBuilder,
    required this.onReorder,
    super.key,
    this.policy,
    this.messages = const EnglishReorderMessages(),
    this.handleBuilder,
    this.dragStartMode = ReorderDragStartMode.adaptive,
    this.handleMode = ReorderHandleMode.explicit,
    this.padding,
    this.scrollDirection = Axis.vertical,
    this.scrollController,
    this.physics,
    this.shrinkWrap = false,
    this.itemExtent,
    this.proxyDecorator,
    this.autoScrollerVelocityScalar,
    this.clipBehavior = Clip.hardEdge,
  });

  /// Current items in display order.
  final List<T> items;

  /// Returns a unique, stable identity for an item.
  final Object Function(T item) itemId;

  /// Builds an item and positions its configured reorder handle.
  final AccessibleReorderItemBuilder<T> itemBuilder;

  /// Returns a concise human-readable item name for assistive technology.
  final String Function(T item) semanticLabelBuilder;

  /// Called once after a pointer, keyboard, or semantics move is committed.
  final ValueChanged<ReorderMove<T>> onReorder;

  /// Optional pickup and drop constraints.
  final ReorderPolicy<T>? policy;

  /// Localizable tooltips, hints, actions, and announcements.
  final ReorderMessages messages;

  /// Customizes the visible content of each handle.
  final AccessibleReorderHandleBuilder<T>? handleBuilder;

  /// Controls whether pointer dragging is immediate or long-press activated.
  final ReorderDragStartMode dragStartMode;

  /// Controls whether only the handle or the whole item starts pointer drags.
  final ReorderHandleMode handleMode;

  /// Insets around the scrollable list.
  final EdgeInsets? padding;

  /// The list's main axis.
  final Axis scrollDirection;

  /// Optional external scroll controller.
  final ScrollController? scrollController;

  /// Scroll physics for the list.
  final ScrollPhysics? physics;

  /// Whether the scroll view should size itself to its contents.
  final bool shrinkWrap;

  /// Optional fixed extent for every item.
  final double? itemExtent;

  /// Customizes the visual proxy shown during native pointer dragging.
  final ReorderItemProxyDecorator? proxyDecorator;

  /// Velocity scalar used by Flutter's edge auto-scroller.
  final double? autoScrollerVelocityScalar;

  /// How content is clipped at the scroll view boundary.
  final Clip clipBehavior;

  @override
  State<AccessibleReorderableListView<T>> createState() {
    return _AccessibleReorderableListViewState<T>();
  }
}

class _AccessibleReorderableListViewState<T>
    extends State<AccessibleReorderableListView<T>>
    with ReorderAnnouncements<AccessibleReorderableListView<T>> {
  late ReorderCoordinator<T> _coordinator;
  ReorderInputKind _lastPointerInput = ReorderInputKind.mouse;

  ReorderPolicy<T> get _policy => widget.policy ?? ReorderPolicy<T>();

  @override
  void initState() {
    super.initState();
    _coordinator = ReorderCoordinator<T>(
      items: widget.items,
      itemId: widget.itemId,
      policy: _policy,
    );
  }

  @override
  void didUpdateWidget(AccessibleReorderableListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _coordinator
      ..updateConfiguration(itemId: widget.itemId, policy: _policy)
      ..synchronize(widget.items);
  }

  @override
  Widget build(BuildContext context) {
    final list = ReorderableListView.builder(
      autoScrollerVelocityScalar: widget.autoScrollerVelocityScalar,
      buildDefaultDragHandles: false,
      clipBehavior: widget.clipBehavior,
      itemBuilder: _buildItem,
      itemCount: _coordinator.items.length,
      itemExtent: widget.itemExtent,
      onReorderEnd: _handlePointerReorderEnd,
      onReorderItem: _handlePointerReorder,
      onReorderStart: _handlePointerReorderStart,
      padding: widget.padding,
      physics: widget.physics,
      proxyDecorator: widget.proxyDecorator,
      scrollController: widget.scrollController,
      scrollDirection: widget.scrollDirection,
      shrinkWrap: widget.shrinkWrap,
    );
    return withLiveRegion(list);
  }

  Widget _buildItem(BuildContext context, int index) {
    final item = _coordinator.items[index];
    final itemId = _coordinator.idOf(item);
    final itemLabel = widget.semanticLabelBuilder(item);
    assert(
      itemLabel.trim().isNotEmpty,
      'Semantic item labels cannot be empty.',
    );
    final active = _coordinator.isActiveItem(itemId);
    final canPickUp = _coordinator.allowsPickupAt(index);
    final enabled = canPickUp && (!_coordinator.isActive || active);
    final pointerEnabled =
        canPickUp &&
        (!_coordinator.isActive ||
            (active &&
                _coordinator.inputKind != ReorderInputKind.keyboard &&
                _coordinator.inputKind !=
                    ReorderInputKind.assistiveTechnology));
    final keyboardCommands = _keyboardCommands(context);
    final semanticCommands = _semanticCommands(itemId);

    Widget wrapPointerDrag(Widget child) {
      if (!pointerEnabled) {
        return child;
      }
      final listener = _usesLongPress(context)
          ? ReorderableDelayedDragStartListener(index: index, child: child)
          : ReorderableDragStartListener(index: index, child: child);
      return Listener(
        onPointerDown: (event) {
          _lastPointerInput = _inputKindForPointer(event.kind);
        },
        child: listener,
      );
    }

    final scopeData = ReorderItemScopeData(
      itemLabel: itemLabel,
      index: index,
      total: _coordinator.items.length,
      enabled: enabled,
      active: active,
      anyMoveActive: _coordinator.isActive,
      messages: widget.messages,
      keyboardCommands: keyboardCommands,
      semanticCommands: semanticCommands,
      wrapDragHandle: widget.handleMode == ReorderHandleMode.explicit
          ? wrapPointerDrag
          : (child) => child,
      onToggle: () => _toggleKeyboardMove(itemId),
      onCancel: () => _cancelMove(itemId),
      onKeyboardCommand: (command) {
        _moveKeyboardPreview(itemId, command);
      },
      onSemanticCommand: (command) {
        _commitSemanticMove(itemId, command);
      },
    );
    Widget content = ReorderItemScope(
      data: scopeData,
      child: Builder(
        builder: (scopedContext) {
          final visual =
              widget.handleBuilder?.call(scopedContext, item, index, active) ??
              const Icon(Icons.drag_handle_rounded);
          return widget.itemBuilder(
            scopedContext,
            item,
            index,
            AccessibleReorderHandle(child: visual),
          );
        },
      ),
    );
    if (widget.handleMode == ReorderHandleMode.wholeItem) {
      content = wrapPointerDrag(content);
    }
    return KeyedSubtree(key: ValueKey<Object>(itemId), child: content);
  }

  Map<LogicalKeyboardKey, ReorderCommand> _keyboardCommands(
    BuildContext context,
  ) {
    if (widget.scrollDirection == Axis.vertical) {
      return {
        LogicalKeyboardKey.arrowUp: ReorderCommand.previous,
        LogicalKeyboardKey.arrowDown: ReorderCommand.next,
        LogicalKeyboardKey.home: ReorderCommand.start,
        LogicalKeyboardKey.end: ReorderCommand.end,
      };
    }
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return {
      LogicalKeyboardKey.arrowLeft: isRtl
          ? ReorderCommand.next
          : ReorderCommand.previous,
      LogicalKeyboardKey.arrowRight: isRtl
          ? ReorderCommand.previous
          : ReorderCommand.next,
      LogicalKeyboardKey.home: ReorderCommand.start,
      LogicalKeyboardKey.end: ReorderCommand.end,
    };
  }

  Map<String, ReorderCommand> _semanticCommands(Object itemId) {
    if (_coordinator.isActive && !_coordinator.isActiveItem(itemId)) {
      return const {};
    }
    final commands = <String, ReorderCommand>{};
    if (_canCommitCommand(itemId, ReorderCommand.previous)) {
      commands[widget.messages.moveBeforeAction] = ReorderCommand.previous;
    }
    if (_canCommitCommand(itemId, ReorderCommand.next)) {
      commands[widget.messages.moveAfterAction] = ReorderCommand.next;
    }
    if (_canCommitCommand(itemId, ReorderCommand.start)) {
      commands[widget.messages.moveToStartAction] = ReorderCommand.start;
    }
    if (_canCommitCommand(itemId, ReorderCommand.end)) {
      commands[widget.messages.moveToEndAction] = ReorderCommand.end;
    }
    return commands;
  }

  bool _canCommitCommand(Object itemId, ReorderCommand command) {
    final index = _coordinator.indexOfId(itemId);
    if (index == -1 || !_coordinator.allowsPickupAt(index)) {
      return false;
    }
    final target = _targetForCommand(index, command);
    if (target == index || target < 0 || target >= _coordinator.items.length) {
      return false;
    }
    final item = _coordinator.items[index];
    return _policy.allowsDrop(item, index, target);
  }

  int _targetForCommand(int currentIndex, ReorderCommand command) {
    return switch (command) {
      ReorderCommand.previous => currentIndex - 1,
      ReorderCommand.next => currentIndex + 1,
      ReorderCommand.start => 0,
      ReorderCommand.end => _coordinator.items.length - 1,
      ReorderCommand.up || ReorderCommand.left => currentIndex - 1,
      ReorderCommand.down || ReorderCommand.right => currentIndex + 1,
    };
  }

  void _toggleKeyboardMove(Object itemId) {
    final index = _coordinator.indexOfId(itemId);
    if (index == -1) {
      return;
    }
    final item = _coordinator.items[index];
    final label = widget.semanticLabelBuilder(item);
    if (!_coordinator.isActive) {
      if (!_coordinator.startById(itemId, ReorderInputKind.keyboard)) {
        announce(widget.messages.blocked(label));
        return;
      }
      setState(() {});
      announce(
        widget.messages.pickedUp(label, index, _coordinator.items.length),
      );
      return;
    }
    if (!_coordinator.isActiveItem(itemId)) {
      announce(widget.messages.blocked(label));
      return;
    }
    late ReorderMove<T>? move;
    setState(() => move = _coordinator.commit());
    if (move == null) {
      return;
    }
    if (move!.changed) {
      widget.onReorder(move!);
    }
    announce(
      widget.messages.dropped(label, move!.toIndex, _coordinator.items.length),
    );
  }

  void _moveKeyboardPreview(Object itemId, ReorderCommand command) {
    if (!_coordinator.isActiveItem(itemId)) {
      return;
    }
    final currentIndex = _coordinator.indexOfId(itemId);
    final target = _targetForCommand(currentIndex, command);
    final label = widget.semanticLabelBuilder(_coordinator.items[currentIndex]);
    if (!_coordinator.canMoveTo(target)) {
      announce(widget.messages.blocked(label));
      return;
    }
    setState(() => _coordinator.moveTo(target));
    announce(widget.messages.moved(label, target, _coordinator.items.length));
  }

  void _cancelMove(Object itemId) {
    if (!_coordinator.isActiveItem(itemId)) {
      return;
    }
    final currentIndex = _coordinator.indexOfId(itemId);
    final label = widget.semanticLabelBuilder(_coordinator.items[currentIndex]);
    late int? sourceIndex;
    setState(() => sourceIndex = _coordinator.cancel());
    if (sourceIndex != null) {
      announce(
        widget.messages.cancelled(
          label,
          sourceIndex!,
          _coordinator.items.length,
        ),
      );
    }
  }

  void _commitSemanticMove(Object itemId, ReorderCommand command) {
    if (_coordinator.isActive) {
      setState(() => _coordinator.cancel());
    }
    final index = _coordinator.indexOfId(itemId);
    if (index == -1) {
      return;
    }
    final item = _coordinator.items[index];
    final label = widget.semanticLabelBuilder(item);
    final target = _targetForCommand(index, command);
    if (!_coordinator.startAt(index, ReorderInputKind.assistiveTechnology) ||
        !_coordinator.moveTo(target)) {
      _coordinator.cancel();
      announce(widget.messages.blocked(label));
      return;
    }
    final move = _coordinator.commit()!;
    setState(() {});
    if (move.changed) {
      widget.onReorder(move);
    }
    announce(
      widget.messages.dropped(label, move.toIndex, _coordinator.items.length),
    );
  }

  void _handlePointerReorderStart(int index) {
    if (!_coordinator.startAt(index, _lastPointerInput)) {
      return;
    }
    setState(() {});
    final item = _coordinator.items[index];
    announce(
      widget.messages.pickedUp(
        widget.semanticLabelBuilder(item),
        index,
        _coordinator.items.length,
      ),
    );
  }

  void _handlePointerReorder(int oldIndex, int newIndex) {
    if (!_coordinator.isActive &&
        !_coordinator.startAt(oldIndex, _lastPointerInput)) {
      return;
    }
    final itemId = _coordinator.activeId!;
    final currentIndex = _coordinator.indexOfId(itemId);
    final label = widget.semanticLabelBuilder(_coordinator.items[currentIndex]);
    if (!_coordinator.moveTo(newIndex)) {
      setState(() => _coordinator.cancel());
      announce(widget.messages.blocked(label));
      return;
    }
    final move = _coordinator.commit()!;
    setState(() {});
    if (move.changed) {
      widget.onReorder(move);
    }
    announce(
      widget.messages.dropped(label, move.toIndex, _coordinator.items.length),
    );
  }

  void _handlePointerReorderEnd(int _) {
    if (!_coordinator.isActive) {
      return;
    }
    final itemId = _coordinator.activeId!;
    final index = _coordinator.indexOfId(itemId);
    final label = widget.semanticLabelBuilder(_coordinator.items[index]);
    late int? sourceIndex;
    setState(() => sourceIndex = _coordinator.cancel());
    announce(
      widget.messages.cancelled(label, sourceIndex!, _coordinator.items.length),
    );
  }

  bool _usesLongPress(BuildContext context) {
    return switch (widget.dragStartMode) {
      ReorderDragStartMode.immediate => false,
      ReorderDragStartMode.longPress => true,
      ReorderDragStartMode.adaptive => switch (Theme.of(context).platform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        TargetPlatform.fuchsia ||
        TargetPlatform.linux ||
        TargetPlatform.macOS ||
        TargetPlatform.windows => false,
      },
    };
  }
}

ReorderInputKind _inputKindForPointer(PointerDeviceKind kind) {
  return switch (kind) {
    PointerDeviceKind.touch => ReorderInputKind.touch,
    PointerDeviceKind.stylus ||
    PointerDeviceKind.invertedStylus => ReorderInputKind.stylus,
    PointerDeviceKind.mouse ||
    PointerDeviceKind.trackpad ||
    PointerDeviceKind.unknown => ReorderInputKind.mouse,
  };
}
