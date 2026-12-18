import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../learning/learning_repository.dart';
import 'drill_item.dart';

/// After a wrong answer: "Add to My learning?". After a right one a quieter
/// button, in case the learner still wants to practise it.
class AddToLearningPrompt extends ConsumerStatefulWidget {
  const AddToLearningPrompt({super.key, required this.target, required this.wasWrong, this.source = 'Explore'});

  final LearnTarget target;
  final bool wasWrong;
  final String source;

  @override
  ConsumerState<AddToLearningPrompt> createState() => _AddToLearningPromptState();
}

class _AddToLearningPromptState extends ConsumerState<AddToLearningPrompt> {
  bool _dismissed = false;
  String? _message;

  Future<void> _add() async {
    final added = await ref.read(learningRepositoryProvider).addTarget(widget.target, source: widget.source);
    setState(() => _message = added ? 'Added to My learning' : 'Already in My learning');
  }

  String get _what => switch (widget.target) {
    WordTarget t => '“${t.spanish}”',
    PhraseTarget _ => 'this phrase',
    ConjTarget t => '${t.infinitive} · ${t.tense.english.toLowerCase()}',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (_message != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Icon(Icons.school, color: scheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(_message!, style: TextStyle(color: scheme.primary)),
          ],
        ),
      );
    }
    if (_dismissed) return const SizedBox.shrink();
    if (!widget.wasWrong) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text('Add to My learning'),
          ),
        ),
      );
    }
    return Card(
      margin: const EdgeInsets.only(top: 12),
      color: scheme.secondaryContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add $_what to My learning?', style: TextStyle(color: scheme.onSecondaryContainer)),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => setState(() => _dismissed = true), child: const Text('No thanks')),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
