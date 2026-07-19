import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets/demo_header.dart';

class ListDemoPage extends StatefulWidget {
  const ListDemoPage({super.key});

  @override
  State<ListDemoPage> createState() => _ListDemoPageState();
}

class _ListDemoPageState extends State<ListDemoPage> {
  List<PriorityTask> _tasks = const [
    PriorityTask(
      id: 'release',
      title: 'Ship the accessibility release',
      category: 'Pinned milestone',
      icon: Icons.rocket_launch_outlined,
      color: Color(0xFF6750A4),
      locked: true,
    ),
    PriorityTask(
      id: 'keyboard',
      title: 'Verify keyboard move mode',
      category: 'Interaction',
      icon: Icons.keyboard_outlined,
      color: Color(0xFF006A6A),
    ),
    PriorityTask(
      id: 'screen-reader',
      title: 'Test semantics actions',
      category: 'Accessibility',
      icon: Icons.record_voice_over_outlined,
      color: Color(0xFF8C4A60),
    ),
    PriorityTask(
      id: 'rtl',
      title: 'Review horizontal RTL behavior',
      category: 'Internationalization',
      icon: Icons.format_textdirection_r_to_l,
      color: Color(0xFF386A20),
    ),
    PriorityTask(
      id: 'docs',
      title: 'Polish public API examples',
      category: 'Documentation',
      icon: Icons.menu_book_outlined,
      color: Color(0xFF7C5800),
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
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: const SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, 24, 24, 24),
                      child: DemoHeader(
                        eyebrow: 'Controlled collection',
                        title: 'Priority list',
                        description:
                            'Drag by handle, or focus a handle and press '
                            'Space. Arrow keys preview a move; Space commits '
                            'and Escape restores the original order.',
                        tags: [
                          'Mouse + touch',
                          'Keyboard cancel',
                          'Locked destinations',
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
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Builder(
                builder: (context) {
                  return Card(
                    child: AccessibleReorderableListView<PriorityTask>(
                      itemExtent: 88,
                      items: _tasks,
                      itemId: (task) => task.id,
                      semanticLabelBuilder: (task) => task.title,
                      policy: ReorderPolicy<PriorityTask>(
                        canPickUp: (task, _) => !task.locked,
                        canDrop: (_, _, toIndex) => toIndex != 0,
                      ),
                      handleBuilder: (context, task, index, active) {
                        return Icon(
                          task.locked
                              ? Icons.lock_outline
                              : active
                              ? Icons.open_with_rounded
                              : Icons.drag_handle_rounded,
                          color: task.locked
                              ? Theme.of(context).colorScheme.outline
                              : Theme.of(context).colorScheme.primary,
                        );
                      },
                      itemBuilder: (context, task, index, handle) {
                        return _TaskRow(
                          task: task,
                          position: index + 1,
                          handle: handle,
                        );
                      },
                      onReorder: (move) {
                        setState(() => _tasks = reorderedCopy(_tasks, move));
                      },
                      scrollController: PrimaryScrollController.maybeOf(
                        context,
                      ),
                    ),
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

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.position,
    required this.handle,
  });

  final PriorityTask task;
  final int position;
  final Widget handle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: task.color.withValues(alpha: 0.08),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            CircleAvatar(
              backgroundColor: task.color.withValues(alpha: 0.16),
              foregroundColor: task.color,
              child: Icon(task.icon),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    task.category,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '#$position',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            handle,
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
