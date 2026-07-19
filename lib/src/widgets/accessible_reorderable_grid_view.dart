import 'dart:math' as math;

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

/// A lazily built, accessible reorderable grid.
///
/// Pointer drags use Flutter's drag targets while keyboard and assistive
/// technology share the same controlled preview-and-commit workflow as
/// [AccessibleReorderableListView].
class AccessibleReorderableGridView<T> extends StatefulWidget {
  /// Creates an accessible reorderable grid with [crossAxisCount] columns.
  const AccessibleReorderableGridView({
    required this.items,
    required this.itemId,
    required this.itemBuilder,
    required this.semanticLabelBuilder,
    required this.onReorder,
    required this.crossAxisCount,
    super.key,
    this.policy,
    this.messages = const EnglishReorderMessages(),
    this.handleBuilder,
    this.feedbackBuilder,
    this.dragStartMode = ReorderDragStartMode.adaptive,
    this.handleMode = ReorderHandleMode.explicit,
    this.padding,
    this.mainAxisSpacing = 0,
    this.crossAxisSpacing = 0,
    this.childAspectRatio = 1,
    this.scrollController,
    this.physics,
    this.shrinkWrap = false,
    this.autoScrollEdgeExtent = 72,
    this.autoScrollStep = 18,
    this.clipBehavior = Clip.hardEdge,
  }) : assert(crossAxisCount > 0),
       assert(mainAxisSpacing >= 0),
       assert(crossAxisSpacing >= 0),
       assert(childAspectRatio > 0),
       assert(autoScrollEdgeExtent > 0),
       assert(autoScrollStep > 0);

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

  /// Number of tiles in each row.
  final int crossAxisCount;

  /// Optional pickup and drop constraints.
  final ReorderPolicy<T>? policy;

  /// Localizable tooltips, hints, actions, and announcements.
  final ReorderMessages messages;

  /// Customizes the visible content of each handle.
  final AccessibleReorderHandleBuilder<T>? handleBuilder;

  /// Customizes the overlay shown under a pointer while dragging.
  final AccessibleReorderFeedbackBuilder<T>? feedbackBuilder;

  /// Controls whether pointer dragging is immediate or long-press activated.
  final ReorderDragStartMode dragStartMode;

  /// Controls whether only the handle or the whole tile starts pointer drags.
  final ReorderHandleMode handleMode;

  /// Insets around the scrollable grid.
  final EdgeInsetsGeometry? padding;

  /// Spacing between rows.
  final double mainAxisSpacing;

  /// Spacing between columns.
  final double crossAxisSpacing;

  /// Width divided by height for each tile.
  final double childAspectRatio;

  /// Optional external scroll controller.
  final ScrollController? scrollController;

  /// Scroll physics for the grid.
  final ScrollPhysics? physics;

  /// Whether the scroll view should size itself to its contents.
  final bool shrinkWrap;

  /// Distance from a vertical edge where pointer auto-scroll starts.
  final double autoScrollEdgeExtent;

  /// Maximum scroll delta applied for each pointer update near an edge.
  final double autoScrollStep;

  /// How content is clipped at the scroll view boundary.
  final Clip clipBehavior;

  @override
  State<AccessibleReorderableGridView<T>> createState() {
    return _AccessibleReorderableGridViewState<T>();
  }
}

class _AccessibleReorderableGridViewState<T>
    extends State<AccessibleReorderableGridView<T>>
    with ReorderAnnouncements<AccessibleReorderableGridView<T>> {
  final GlobalKey _viewportKey = GlobalKey(debugLabel: 'Reorder grid viewport');
  late ReorderCoordinator<T> _coordinator;
  late ScrollController _scrollController;
  late bool _ownsScrollController;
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
    _ownsScrollController = widget.scrollController == null;
    _scrollController = widget.scrollController ?? ScrollController();
  }

  @override
  void didUpdateWidget(AccessibleReorderableGridView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _coordinator
      ..updateConfiguration(itemId: widget.itemId, policy: _policy)
      ..synchronize(widget.items);
    if (oldWidget.scrollController != widget.scrollController) {
      if (_ownsScrollController) {
        _scrollController.dispose();
      }
      _ownsScrollController = widget.scrollController == null;
      _scrollController = widget.scrollController ?? ScrollController();
    }
  }

  @override
  void dispose() {
    if (_ownsScrollController) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grid = GridView.builder(
      clipBehavior: widget.clipBehavior,
      controller: _scrollController,
      findChildIndexCallback: _findChildIndex,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: widget.crossAxisSpacing,
        mainAxisSpacing: widget.mainAxisSpacing,
        childAspectRatio: widget.childAspectRatio,
      ),
      itemBuilder: _buildItem,
      itemCount: _coordinator.items.length,
      padding: widget.padding,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
    );
    return withLiveRegion(KeyedSubtree(key: _viewportKey, child: grid));
  }

  int? _findChildIndex(Key key) {
    if (key case ValueKey<Object>(value: final itemId)) {
      final index = _coordinator.indexOfId(itemId);
      return index == -1 ? null : index;
    }
    return null;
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
    final semanticCommands = _semanticCommands(itemId);

    Widget wrapPointerDrag(Widget child) {
      if (!pointerEnabled) {
        return child;
      }
      final payload = _GridDragPayload(itemId);
      final feedback =
          widget.feedbackBuilder?.call(context, item, index) ??
          _defaultFeedback(context, itemLabel);
      Widget draggable;
      if (_usesLongPress(context)) {
        draggable = LongPressDraggable<_GridDragPayload>(
          data: payload,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedback: feedback,
          maxSimultaneousDrags: 1,
          onDragEnd: _finishGridDrag,
          onDragStarted: () => _startGridDrag(itemId),
          onDragUpdate: (details) => _autoScroll(details.globalPosition),
          rootOverlay: true,
          childWhenDragging: Opacity(opacity: 0.45, child: child),
          child: child,
        );
      } else {
        draggable = Draggable<_GridDragPayload>(
          data: payload,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedback: feedback,
          maxSimultaneousDrags: 1,
          onDragEnd: _finishGridDrag,
          onDragStarted: () => _startGridDrag(itemId),
          onDragUpdate: (details) => _autoScroll(details.globalPosition),
          rootOverlay: true,
          childWhenDragging: Opacity(opacity: 0.45, child: child),
          child: child,
        );
      }
      return Listener(
        onPointerDown: (event) {
          _lastPointerInput = _gridInputKindForPointer(event.kind);
        },
        child: draggable,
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
      keyboardCommands: {
        LogicalKeyboardKey.arrowUp: ReorderCommand.up,
        LogicalKeyboardKey.arrowDown: ReorderCommand.down,
        LogicalKeyboardKey.arrowLeft: ReorderCommand.left,
        LogicalKeyboardKey.arrowRight: ReorderCommand.right,
        LogicalKeyboardKey.home: ReorderCommand.start,
        LogicalKeyboardKey.end: ReorderCommand.end,
      },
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
              const Icon(Icons.drag_indicator_rounded);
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
    final target = DragTarget<_GridDragPayload>(
      builder: (context, candidates, rejected) {
        final highlighted = candidates.isNotEmpty;
        return Stack(
          fit: StackFit.expand,
          children: [
            AnimatedOpacity(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 120),
              opacity: active ? 0.55 : 1,
              child: content,
            ),
            if (highlighted)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: MediaQuery.highContrastOf(context) ? 4 : 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      onAcceptWithDetails: (_) {},
      onMove: (details) => _previewGridTarget(details.data.itemId, index),
      onWillAcceptWithDetails: (details) {
        return _canAcceptGridTarget(details.data.itemId, index);
      },
    );
    return KeyedSubtree(key: ValueKey<Object>(itemId), child: target);
  }

  Widget _defaultFeedback(BuildContext context, String itemLabel) {
    final theme = Theme.of(context);
    return Material(
      borderRadius: BorderRadius.circular(16),
      color: theme.colorScheme.surfaceContainerHigh,
      elevation: 8,
      shadowColor: theme.colorScheme.shadow,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Text(itemLabel, style: theme.textTheme.titleMedium),
        ),
      ),
    );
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
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final row = currentIndex ~/ widget.crossAxisCount;
    return switch (command) {
      ReorderCommand.previous => currentIndex - 1,
      ReorderCommand.next => currentIndex + 1,
      ReorderCommand.up => currentIndex - widget.crossAxisCount,
      ReorderCommand.down => currentIndex + widget.crossAxisCount,
      ReorderCommand.left => _horizontalGridTarget(
        currentIndex,
        row,
        isRtl ? 1 : -1,
      ),
      ReorderCommand.right => _horizontalGridTarget(
        currentIndex,
        row,
        isRtl ? -1 : 1,
      ),
      ReorderCommand.start => 0,
      ReorderCommand.end => _coordinator.items.length - 1,
    };
  }

  int _horizontalGridTarget(int currentIndex, int row, int delta) {
    final target = currentIndex + delta;
    if (target < 0 ||
        target >= _coordinator.items.length ||
        target ~/ widget.crossAxisCount != row) {
      return -1;
    }
    return target;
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

  bool _canAcceptGridTarget(Object draggedId, int targetIndex) {
    return _coordinator.isActiveItem(draggedId) &&
        _coordinator.canMoveTo(targetIndex);
  }

  void _startGridDrag(Object itemId) {
    final index = _coordinator.indexOfId(itemId);
    if (index == -1 || !_coordinator.startAt(index, _lastPointerInput)) {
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

  void _previewGridTarget(Object draggedId, int targetIndex) {
    if (!_coordinator.isActiveItem(draggedId)) {
      return;
    }
    final currentIndex = _coordinator.indexOfId(draggedId);
    if (currentIndex == targetIndex || !_coordinator.canMoveTo(targetIndex)) {
      return;
    }
    setState(() => _coordinator.moveTo(targetIndex));
  }

  void _finishGridDrag(DraggableDetails details) {
    if (!mounted || !_coordinator.isActive) {
      return;
    }
    final itemId = _coordinator.activeId!;
    final currentIndex = _coordinator.indexOfId(itemId);
    final label = widget.semanticLabelBuilder(_coordinator.items[currentIndex]);
    if (!details.wasAccepted) {
      late int? sourceIndex;
      setState(() => sourceIndex = _coordinator.cancel());
      announce(
        widget.messages.cancelled(
          label,
          sourceIndex!,
          _coordinator.items.length,
        ),
      );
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

  void _autoScroll(Offset globalPosition) {
    if (!_scrollController.hasClients) {
      return;
    }
    final renderObject = _viewportKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return;
    }
    final local = renderObject.globalToLocal(globalPosition);
    final height = renderObject.size.height;
    double delta = 0;
    if (local.dy < widget.autoScrollEdgeExtent) {
      final strength =
          1 - (math.max(0, local.dy) / widget.autoScrollEdgeExtent).clamp(0, 1);
      delta = -widget.autoScrollStep * strength;
    } else if (local.dy > height - widget.autoScrollEdgeExtent) {
      final distance = math.max(0, height - local.dy);
      final strength = 1 - (distance / widget.autoScrollEdgeExtent).clamp(0, 1);
      delta = widget.autoScrollStep * strength;
    }
    if (delta == 0) {
      return;
    }
    final position = _scrollController.position;
    final target = (_scrollController.offset + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _scrollController.jumpTo(target);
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

class _GridDragPayload {
  const _GridDragPayload(this.itemId);

  final Object itemId;
}

ReorderInputKind _gridInputKindForPointer(PointerDeviceKind kind) {
  return switch (kind) {
    PointerDeviceKind.touch => ReorderInputKind.touch,
    PointerDeviceKind.stylus ||
    PointerDeviceKind.invertedStylus => ReorderInputKind.stylus,
    PointerDeviceKind.mouse ||
    PointerDeviceKind.trackpad ||
    PointerDeviceKind.unknown => ReorderInputKind.mouse,
  };
}
