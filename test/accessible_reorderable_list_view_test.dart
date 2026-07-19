import 'dart:ui' as ui;

import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/reorder_harnesses.dart';

void main() {
  group('AccessibleReorderableListView', () {
    testWidgets('commits a keyboard preview with final-index semantics', (
      tester,
    ) async {
      final key = GlobalKey<StringListHarnessState>();
      await tester.pumpWidget(testApp(StringListHarness(key: key)));

      await _focusHandle(tester, 'Alpha');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(key.currentState!.items, ['Bravo', 'Alpha', 'Charlie']);
      expect(key.currentState!.moves, hasLength(1));
      expect(
        key.currentState!.moves.single,
        const ReorderMove<String>(
          item: 'Alpha',
          itemId: 'Alpha',
          fromIndex: 0,
          toIndex: 1,
          inputKind: ReorderInputKind.keyboard,
        ),
      );
    });

    testWidgets('Escape restores the order without emitting a move', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final key = GlobalKey<StringListHarnessState>();
      await tester.pumpWidget(testApp(StringListHarness(key: key)));

      await _focusHandle(tester, 'Alpha');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(key.currentState!.items, ['Alpha', 'Bravo', 'Charlie']);
      expect(key.currentState!.moves, isEmpty);
      expect(
        find.bySemanticsLabel(RegExp('Move cancelled.*Alpha')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('exposes position, hint, and device-independent actions', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final key = GlobalKey<StringListHarnessState>();
      await tester.pumpWidget(testApp(StringListHarness(key: key)));

      final handle = find.bySemanticsLabel('Reorder Alpha');
      final semanticHandle = find.semantics.byLabel('Reorder Alpha');
      final data = tester.getSemantics(handle).getSemanticsData();
      final actionLabels = data.customSemanticsActionIds!
          .map<CustomSemanticsAction?>(CustomSemanticsAction.getAction)
          .map((action) => action!.label)
          .toSet();

      expect(data.value, 'Position 1 of 3');
      expect(data.hint, contains('Space or Enter'));
      expect(actionLabels, containsAll(['Move after', 'Move to end']));
      expect(actionLabels, isNot(contains('Move before')));

      tester.semantics.customAction(
        semanticHandle,
        const CustomSemanticsAction(label: 'Move after'),
      );
      await tester.pumpAndSettle();

      expect(key.currentState!.items, ['Bravo', 'Alpha', 'Charlie']);
      expect(
        key.currentState!.moves.single.inputKind,
        ReorderInputKind.assistiveTechnology,
      );
      semantics.dispose();
    });

    testWidgets('keeps locked items disabled and action-free', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          StringListHarness(
            policy: ReorderPolicy<String>(
              canPickUp: (item, _) => item != 'Alpha',
            ),
          ),
        ),
      );

      final data = tester
          .getSemantics(find.bySemanticsLabel('Reorder Alpha'))
          .getSemanticsData();
      expect(data.flagsCollection.isEnabled, ui.Tristate.isFalse);
      expect(data.customSemanticsActionIds, isEmpty);
      semantics.dispose();
    });

    testWidgets('supports immediate mouse dragging by the handle', (
      tester,
    ) async {
      final key = GlobalKey<StringListHarnessState>();
      await tester.pumpWidget(testApp(StringListHarness(key: key)));

      final alpha = find.byTooltip('Reorder Alpha');
      final charlie = find.byTooltip('Reorder Charlie');
      final gesture = await tester.startGesture(
        tester.getCenter(alpha),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.moveTo(tester.getCenter(charlie));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(key.currentState!.items, ['Bravo', 'Alpha', 'Charlie']);
      expect(key.currentState!.moves.single.inputKind, ReorderInputKind.mouse);
    });

    testWidgets('builds long collections lazily', (tester) async {
      var buildCount = 0;
      final items = List.generate(1000, (index) => 'Item $index');
      await tester.pumpWidget(
        testApp(
          AccessibleReorderableListView<String>(
            itemExtent: 56,
            items: items,
            itemId: (item) => item,
            semanticLabelBuilder: (item) => item,
            itemBuilder: (context, item, index, handle) {
              buildCount += 1;
              return Row(
                children: [
                  Expanded(child: Text(item)),
                  handle,
                ],
              );
            },
            onReorder: (_) {},
          ),
        ),
      );

      expect(buildCount, lessThan(40));
    });

    testWidgets('rejects duplicate stable IDs', (tester) async {
      await tester.pumpWidget(
        testApp(
          AccessibleReorderableListView<String>(
            items: const ['Alpha', 'Alpha'],
            itemId: (item) => item,
            semanticLabelBuilder: (item) => item,
            itemBuilder: (context, item, index, handle) => handle,
            onReorder: (_) {},
          ),
        ),
      );

      expect(tester.takeException(), isArgumentError);
    });
  });
}

Future<void> _focusHandle(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Reorder $label'));
  await tester.pump();
}
