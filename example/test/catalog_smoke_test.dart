import 'dart:ui';

import 'package:accessible_reorder_example/src/catalog_app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('catalog exposes all three destinations', (tester) async {
    await tester.pumpWidget(const AccessibleReorderCatalogApp());
    await tester.pumpAndSettle();

    expect(find.text('accessible_reorder'), findsOneWidget);
    expect(find.text('Priority list'), findsOneWidget);
    expect(find.text('List'), findsOneWidget);
    expect(find.text('Grid'), findsOneWidget);
    expect(find.text('Accessibility'), findsOneWidget);
  });

  testWidgets('mobile catalog tolerates large text on every destination', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const AccessibleReorderCatalogApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Grid'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Accessibility'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
