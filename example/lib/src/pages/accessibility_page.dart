import 'package:flutter/material.dart';

import '../widgets/demo_header.dart';

class AccessibilityPage extends StatelessWidget {
  const AccessibilityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      const _GuideCard(
        number: '01',
        icon: Icons.keyboard_outlined,
        title: 'Keyboard move mode',
        body:
            'Tab to a handle, press Space or Enter, move with arrow keys, '
            'then commit or press Escape to restore the original order.',
      ),
      const _GuideCard(
        number: '02',
        icon: Icons.record_voice_over_outlined,
        title: 'Screen-reader actions',
        body:
            'Each handle exposes its position and device-independent actions '
            'for moving before, after, to the start, or to the end.',
      ),
      const _GuideCard(
        number: '03',
        icon: Icons.animation_outlined,
        title: 'User preferences',
        body:
            'Focus indicators remain visible in high contrast, layouts '
            'tolerate large text, and motion is removed when animations are '
            'disabled.',
      ),
      const _GuideCard(
        number: '04',
        icon: Icons.sync_alt_outlined,
        title: 'Controlled state',
        body:
            'The package reports one immutable move. Your state layer decides '
            'how to apply, persist, validate, or undo that operation.',
      ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DemoHeader(
                  eyebrow: 'Interaction contract',
                  title: 'Accessibility is the primary API',
                  description:
                      'Pointer drag-and-drop is only one input path. The same '
                      'move model powers keyboard previews, semantics actions, '
                      'focus restoration, policy checks, and announcements.',
                  tags: ['48×48 handles', 'Live regions', 'Reduced motion'],
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 760 ? 2 : 1;
                    final cardWidth = columns == 2
                        ? (constraints.maxWidth - 16) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      runSpacing: 16,
                      spacing: 16,
                      children: [
                        for (final step in steps)
                          SizedBox(width: cardWidth, child: step),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Text(
                            'Try both demos without a mouse. The contrast and '
                            'theme controls in the app bar make visual states '
                            'easy to inspect before running TalkBack, '
                            'VoiceOver, or a web screen reader.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
  });

  final String number;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: Icon(icon),
                ),
                const Spacer(),
                Text(
                  number,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
