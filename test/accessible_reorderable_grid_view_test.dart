import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/reorder_harnesses.dart';

void main() {
  group('AccessibleReorderableGridView', () {
    testWidgets('moves between visual columns with the keyboard', (
      tester,
    ) async {
      final key = GlobalKey<StringGridHarnessState>();
      await tester.pumpWidget(testApp(StringGridHarness(key: key)));

      await _focusHandle(tester, 'Alpha');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Reorder Alpha')).hint,
        contains('Moving Alpha'),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(
        tester.getCenter(find.text('Alpha')).dx,
        greaterThan(tester.getCenter(find.text('Bravo')).dx),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(key.currentState!.items, ['Bravo', 'Alpha', 'Charlie', 'Delta']);
      expect(
        key.currentState!.moves.single.inputKind,
        ReorderInputKind.keyboard,
      );
    });

    testWidgets('reverses horizontal keyboard movement in RTL', (tester) async {
      final key = GlobalKey<StringGridHarnessState>();
      await tester.pumpWidget(
        testApp(StringGridHarness(key: key, textDirection: TextDirection.rtl)),
      );

      await _focusHandle(tester, 'Alpha');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(key.currentState!.items, ['Bravo', 'Alpha', 'Charlie', 'Delta']);
    });

    testWidgets('cancels an arrow move that crosses a row boundary', (
      tester,
    ) async {
      final key = GlobalKey<StringGridHarnessState>();
      await tester.pumpWidget(testApp(StringGridHarness(key: key)));

      await _focusHandle(tester, 'Bravo');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(key.currentState!.items, ['Alpha', 'Bravo', 'Charlie', 'Delta']);
      expect(key.currentState!.moves, isEmpty);
    });

    testWidgets('supports immediate mouse dragging between tiles', (
      tester,
    ) async {
      final key = GlobalKey<StringGridHarnessState>();
      await tester.pumpWidget(testApp(StringGridHarness(key: key)));

      final alpha = find.byTooltip('Reorder Alpha');
      final delta = find.byTooltip('Reorder Delta');
      final gesture = await tester.startGesture(
        tester.getCenter(alpha),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.moveTo(tester.getCenter(delta));
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(key.currentState!.items, ['Bravo', 'Charlie', 'Delta', 'Alpha']);
      expect(key.currentState!.moves.single.inputKind, ReorderInputKind.mouse);
    });

    testWidgets('builds large grids lazily', (tester) async {
      var buildCount = 0;
      final items = List.generate(1000, (index) => 'Item $index');
      await tester.pumpWidget(
        testApp(
          AccessibleReorderableGridView<String>(
            crossAxisCount: 4,
            items: items,
            itemId: (item) => item,
            semanticLabelBuilder: (item) => item,
            itemBuilder: (context, item, index, handle) {
              buildCount += 1;
              return Stack(
                children: [
                  Center(child: Text(item)),
                  Align(alignment: Alignment.topRight, child: handle),
                ],
              );
            },
            onReorder: (_) {},
          ),
        ),
      );

      expect(buildCount, lessThan(80));
    });
  });
}

Future<void> _focusHandle(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Reorder $label'));
  await tester.pump();
}
