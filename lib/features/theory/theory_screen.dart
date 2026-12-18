import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/bee_app_bar.dart';
import 'theory_repository.dart';

/// Theory: pick a level, then a topic.
class TheoryScreen extends ConsumerStatefulWidget {
  const TheoryScreen({super.key});

  @override
  ConsumerState<TheoryScreen> createState() => _TheoryScreenState();
}

class _TheoryScreenState extends ConsumerState<TheoryScreen> {
  String _level = theoryLevels.keys.first;

  @override
  Widget build(BuildContext context) {
    final topics = ref.watch(theoryTopicsProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: const BeeAppBar(title: 'Theory'),
      body: switch (topics) {
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [for (final level in theoryLevels.keys) ButtonSegment(value: level, label: Text(level))],
              selected: {_level},
              onSelectionChanged: (s) => setState(() => _level = s.first),
            ),
            const SizedBox(height: 16),
            Text(theoryLevels[_level]!, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final (i, topic) in value.where((t) => t.level == _level).indexed)
              _TopicTile(number: i + 1, topic: topic),
          ],
        ),
        AsyncError(:final error) => Center(child: Text('Could not load the theory cards: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({required this.number, required this.topic});

  final int number;
  final TheoryTopicInfo topic;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Text('$number'),
        ),
        title: Text(topic.title),
        subtitle: Text(topic.summary),
        trailing: Text(
          topic.cards == 1 ? '1 card' : '${topic.cards} cards',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        onTap: () => context.go('/theory/${topic.id}'),
      ),
    );
  }
}
