import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter/material.dart';

class StringListHarness extends StatefulWidget {
  const StringListHarness({
    super.key,
    this.initialItems = const ['Alpha', 'Bravo', 'Charlie'],
    this.policy,
    this.dragStartMode = ReorderDragStartMode.immediate,
  });

  final List<String> initialItems;
  final ReorderPolicy<String>? policy;
  final ReorderDragStartMode dragStartMode;

  @override
  State<StringListHarness> createState() => StringListHarnessState();
}

class StringListHarnessState extends State<StringListHarness> {
  late List<String> items = List.of(widget.initialItems);
  final List<ReorderMove<String>> moves = [];

  void replaceItems(List<String> replacement) {
    setState(() => items = List.of(replacement));
  }

  @override
  Widget build(BuildContext context) {
    return AccessibleReorderableListView<String>(
      dragStartMode: widget.dragStartMode,
      itemExtent: 72,
      items: items,
      itemId: (item) => item,
      policy: widget.policy,
      semanticLabelBuilder: (item) => item,
      itemBuilder: (context, item, index, handle) {
        return Material(
          key: ValueKey('row-$item'),
          color: index.isEven
              ? Theme.of(context).colorScheme.surfaceContainerLow
              : Theme.of(context).colorScheme.surface,
          child: Row(
            children: [
              const SizedBox(width: 16),
              Expanded(child: Text(item)),
              handle,
              const SizedBox(width: 8),
            ],
          ),
        );
      },
      onReorder: (move) {
        setState(() {
          moves.add(move);
          items = reorderedCopy(items, move);
        });
      },
    );
  }
}

class StringGridHarness extends StatefulWidget {
  const StringGridHarness({
    super.key,
    this.initialItems = const ['Alpha', 'Bravo', 'Charlie', 'Delta'],
    this.textDirection = TextDirection.ltr,
    this.dragStartMode = ReorderDragStartMode.immediate,
  });

  final List<String> initialItems;
  final TextDirection textDirection;
  final ReorderDragStartMode dragStartMode;

  @override
  State<StringGridHarness> createState() => StringGridHarnessState();
}

class StringGridHarnessState extends State<StringGridHarness> {
  late List<String> items = List.of(widget.initialItems);
  final List<ReorderMove<String>> moves = [];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.textDirection,
      child: AccessibleReorderableGridView<String>(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        dragStartMode: widget.dragStartMode,
        items: items,
        itemId: (item) => item,
        mainAxisSpacing: 8,
        semanticLabelBuilder: (item) => item,
        itemBuilder: (context, item, index, handle) {
          return Material(
            key: ValueKey('tile-$item'),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Stack(
              children: [
                Center(child: Text(item)),
                Positioned.directional(
                  textDirection: widget.textDirection,
                  top: 4,
                  end: 4,
                  child: handle,
                ),
              ],
            ),
          );
        },
        onReorder: (move) {
          setState(() {
            moves.add(move);
            items = reorderedCopy(items, move);
          });
        },
      ),
    );
  }
}

Widget testApp(Widget child) {
  return MaterialApp(
    builder: (context, appChild) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(supportsAnnounce: false),
        child: appChild ?? const SizedBox.shrink(),
      );
    },
    home: Scaffold(body: SizedBox(width: 600, height: 520, child: child)),
  );
}
