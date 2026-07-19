import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const variants = [
    (name: 'light', brightness: Brightness.light, highContrast: false),
    (name: 'dark', brightness: Brightness.dark, highContrast: false),
    (name: 'high_contrast', brightness: Brightness.light, highContrast: true),
  ];

  for (final variant in variants) {
    testWidgets('collection showcase ${variant.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _GoldenApp(
          brightness: variant.brightness,
          highContrast: variant.highContrast,
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byKey(const ValueKey('golden-surface')),
        matchesGoldenFile('goldens/collections_${variant.name}.png'),
      );
    }, tags: 'golden');
  }
}

class _GoldenApp extends StatelessWidget {
  const _GoldenApp({required this.brightness, required this.highContrast});

  final Brightness brightness;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6750A4),
      brightness: brightness,
      contrastLevel: highContrast ? 1 : 0,
    );
    return MaterialApp(
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(highContrast: highContrast),
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(colorScheme: scheme, useMaterial3: true),
      home: Scaffold(
        body: RepaintBoundary(
          key: const ValueKey('golden-surface'),
          child: ColoredBox(
            color: scheme.surface,
            child: const Padding(
              padding: EdgeInsets.all(32),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _GoldenList()),
                  SizedBox(width: 28),
                  Expanded(child: _GoldenGrid()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldenList extends StatelessWidget {
  const _GoldenList();

  static const items = ['Pinned release', 'Keyboard pass', 'Semantics audit'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Priority list', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Controlled moves with an explicit handle',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: AccessibleReorderableListView<String>(
              itemExtent: 76,
              items: items,
              itemId: (item) => item,
              semanticLabelBuilder: (item) => item,
              itemBuilder: (context, item, index, handle) {
                return ColoredBox(
                  color: index.isEven
                      ? Theme.of(context).colorScheme.surfaceContainerLow
                      : Theme.of(context).colorScheme.surface,
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      CircleAvatar(child: Text('${index + 1}')),
                      const SizedBox(width: 14),
                      Expanded(child: Text(item)),
                      handle,
                      const SizedBox(width: 8),
                    ],
                  ),
                );
              },
              onReorder: (_) {},
            ),
          ),
        ),
      ],
    );
  }
}

class _GoldenGrid extends StatelessWidget {
  const _GoldenGrid();

  static const items = [
    ('Violet', Color(0xFF6750A4)),
    ('Lagoon', Color(0xFF006A6A)),
    ('Coral', Color(0xFF8C4A60)),
    ('Meadow', Color(0xFF386A20)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Palette grid', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Two-dimensional keyboard navigation',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        Expanded(
          child: AccessibleReorderableGridView<(String, Color)>(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            items: items,
            itemId: (item) => item.$1,
            semanticLabelBuilder: (item) => item.$1,
            handleBuilder: (context, item, index, active) {
              return const Icon(Icons.drag_indicator, color: Colors.white);
            },
            itemBuilder: (context, item, index, handle) {
              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: item.$2,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(alignment: Alignment.topRight, child: handle),
                      const Spacer(),
                      Text(
                        item.$1,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
            onReorder: (_) {},
          ),
        ),
      ],
    );
  }
}
