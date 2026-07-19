import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets/demo_header.dart';

class GridDemoPage extends StatefulWidget {
  const GridDemoPage({super.key});

  @override
  State<GridDemoPage> createState() => _GridDemoPageState();
}

class _GridDemoPageState extends State<GridDemoPage> {
  List<PaletteTile> _tiles = const [
    PaletteTile(
      id: 'violet',
      name: 'Electric violet',
      subtitle: 'Product identity',
      colors: [Color(0xFF6750A4), Color(0xFFD0BCFF)],
      icon: Icons.bolt_outlined,
    ),
    PaletteTile(
      id: 'lagoon',
      name: 'Quiet lagoon',
      subtitle: 'Focus state',
      colors: [Color(0xFF006A6A), Color(0xFF9CF1F0)],
      icon: Icons.water_outlined,
    ),
    PaletteTile(
      id: 'coral',
      name: 'Soft coral',
      subtitle: 'Semantic warning',
      colors: [Color(0xFF8C4A60), Color(0xFFFFD9E2)],
      icon: Icons.favorite_border,
    ),
    PaletteTile(
      id: 'meadow',
      name: 'Open meadow',
      subtitle: 'Success state',
      colors: [Color(0xFF386A20), Color(0xFFB8F397)],
      icon: Icons.eco_outlined,
    ),
    PaletteTile(
      id: 'amber',
      name: 'Warm amber',
      subtitle: 'Attention state',
      colors: [Color(0xFF7C5800), Color(0xFFFFDEA6)],
      icon: Icons.wb_sunny_outlined,
    ),
    PaletteTile(
      id: 'slate',
      name: 'Deep slate',
      subtitle: 'Neutral surface',
      colors: [Color(0xFF41484D), Color(0xFFC1C8CD)],
      icon: Icons.layers_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: const SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, 24, 24, 24),
                      child: DemoHeader(
                        eyebrow: 'Two-dimensional interaction',
                        title: 'Adaptive palette grid',
                        description:
                            'The grid keeps stable item identities while its '
                            'column count changes. Arrow keys follow visual '
                            'neighbors and horizontal movement respects text '
                            'direction.',
                        tags: [
                          'Responsive columns',
                          'RTL-aware arrows',
                          'Edge auto-scroll',
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = switch (constraints.maxWidth) {
                    >= 900 => 4,
                    >= 560 => 3,
                    _ => 2,
                  };
                  return AccessibleReorderableGridView<PaletteTile>(
                    childAspectRatio: constraints.maxWidth < 560 ? 0.9 : 1.1,
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    padding: const EdgeInsets.only(bottom: 16),
                    items: _tiles,
                    itemId: (tile) => tile.id,
                    semanticLabelBuilder: (tile) => tile.name,
                    handleBuilder: (context, tile, index, active) {
                      return Icon(
                        active
                            ? Icons.open_with_rounded
                            : Icons.drag_indicator_rounded,
                        color: Colors.white,
                      );
                    },
                    feedbackBuilder: (context, tile, index) {
                      return _PaletteFeedback(tile: tile);
                    },
                    itemBuilder: (context, tile, index, handle) {
                      return _PaletteCard(
                        tile: tile,
                        position: index + 1,
                        handle: handle,
                      );
                    },
                    onReorder: (move) {
                      setState(() => _tiles = reorderedCopy(_tiles, move));
                    },
                    scrollController: PrimaryScrollController.maybeOf(context),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.tile,
    required this.position,
    required this.handle,
  });

  final PaletteTile tile;
  final int position;
  final Widget handle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tile.colors,
        ),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            color: tile.colors.first.withValues(alpha: 0.18),
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(tile.icon, color: Colors.white),
                  ),
                ),
                const Spacer(),
                handle,
              ],
            ),
            const Spacer(),
            Text(
              tile.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${tile.subtitle} · $position',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaletteFeedback extends StatelessWidget {
  const _PaletteFeedback({required this.tile});

  final PaletteTile tile;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      elevation: 12,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: tile.colors),
        ),
        child: SizedBox(
          width: 220,
          height: 120,
          child: Center(
            child: Text(
              tile.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
