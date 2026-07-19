import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/reorder_harnesses.dart';

void main() {
  testWidgets(
    'uses direct announcements only when the platform supports them',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(supportsAnnounce: true),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const Scaffold(
            body: SizedBox(width: 600, height: 520, child: StringListHarness()),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Reorder Alpha'));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(
        tester.takeAnnouncements(),
        contains(
          isAccessibilityAnnouncement('Alpha picked up at position 1 of 3.'),
        ),
      );
    },
  );

  testWidgets('long-press touch drag commits a list move', (tester) async {
    final key = GlobalKey<StringListHarnessState>();
    await tester.pumpWidget(
      testApp(
        StringListHarness(
          key: key,
          dragStartMode: ReorderDragStartMode.longPress,
        ),
      ),
    );

    final alpha = find.byTooltip('Reorder Alpha');
    final charlie = find.byTooltip('Reorder Charlie');
    final gesture = await tester.startGesture(tester.getCenter(alpha));
    await tester.pump(kLongPressTimeout + kPressTimeout);
    await gesture.moveTo(tester.getCenter(charlie));
    await tester.pump(kPressTimeout);
    await gesture.up();
    await tester.pumpAndSettle();

    expect(key.currentState!.items, ['Bravo', 'Alpha', 'Charlie']);
    expect(key.currentState!.moves.single.inputKind, ReorderInputKind.touch);
  });
}
