import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/user/user_db.dart';
import 'learning_repository.dart';

/// Edits a vocabulary card's Spanish, English answers and sentence. Its
/// progress is kept. A dictionary card whose Spanish or English changes
/// becomes the user's own card (see [LearningRepository.updateVocab]).
class EditVocabDialog extends ConsumerStatefulWidget {
  const EditVocabDialog({super.key, required this.card});

  final VocabCard card;

  @override
  ConsumerState<EditVocabDialog> createState() => _EditVocabDialogState();
}

class _EditVocabDialogState extends ConsumerState<EditVocabDialog> {
  late final _spanish = TextEditingController(text: widget.card.spanish);
  late final _english = TextEditingController(text: tidyAnswers(widget.card.english));
  late final _sentence = TextEditingController(text: widget.card.context ?? '');
  String? _spanishError;
  String? _englishError;
  bool _saving = false;

  bool get _fromDictionary => widget.card.kind != 'custom';

  /// True once a dictionary card's Spanish or English is changed.
  bool get _becomesOwn =>
      _fromDictionary &&
      (_spanish.text.trim() != widget.card.spanish || tidyAnswers(_english.text) != tidyAnswers(widget.card.english));

  @override
  void dispose() {
    _spanish.dispose();
    _english.dispose();
    _sentence.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final spanish = _spanish.text.trim();
    final english = tidyAnswers(_english.text);
    final sentence = _sentence.text.trim();
    setState(() {
      _spanishError = spanish.isEmpty ? 'Type the Spanish.' : null;
      _englishError = english.isEmpty ? 'Type at least one English answer.' : null;
    });
    if (spanish.isEmpty || english.isEmpty) return;
    _saving = true;
    final saved = await ref
        .read(learningRepositoryProvider)
        .updateVocab(widget.card, spanish: spanish, english: english, context: sentence.isEmpty ? null : sentence);
    _saving = false;
    if (!mounted) return;
    if (!saved) {
      setState(() => _spanishError = 'You already have a card for “$spanish”.');
      return;
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Card saved')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Edit card'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _spanish,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: 'Spanish', errorText: _spanishError, errorMaxLines: 2),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _english,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'English',
                helperText: 'Separate answers with ;',
                errorText: _englishError,
                errorMaxLines: 2,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _sentence,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Sentence (optional)'),
            ),
            if (_fromDictionary) ...[
              const SizedBox(height: 16),
              Text(
                _becomesOwn
                    ? 'This becomes your own card: only your English answers count, '
                          'not all the dictionary’s meanings. Your progress is kept.'
                    : 'From the dictionary: every meaning it lists counts as an answer.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _becomesOwn ? theme.colorScheme.tertiary : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
