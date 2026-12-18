import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/normalize.dart';
import '../../core/srs.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import '../drill/drill_repository.dart';
import '../settings/settings.dart';
import 'learning_repository.dart';
import 'list_widgets.dart';
import 'today_header.dart';

/// My learning → Vocabulary.
class VocabListTab extends ConsumerWidget {
  const VocabListTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(vocabCardsProvider);
    final today = dayNumber();
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add a card',
        onPressed: () => showDialog(context: context, builder: (_) => const AddVocabDialog()),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const TodayHeader(type: CardType.vocab),
          Expanded(
            child: cards.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) => list.isEmpty
                  ? const EmptyMessage(
                      'No words yet.\nAfter a wrong answer in Explore, tap “Add”. In a book, long-press a word.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final c = list[i];
                        return Dismissible(
                          key: ValueKey(c.id),
                          direction: DismissDirection.endToStart,
                          background: const DeleteBackground(),
                          onDismissed: (_) => _delete(context, ref, c),
                          child: ListTile(
                            title: Text(c.spanish),
                            subtitle: Text(
                              c.kind == 'custom' ? c.english.replaceAll(';', ', ') : c.english,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: DueChip(label: dueLabel(c.dueDay, today)),
                            onTap: () => _details(context, c, today),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _delete(BuildContext context, WidgetRef ref, VocabCard card) {
    final repo = ref.read(learningRepositoryProvider);
    repo.deleteVocab(card.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed “${card.spanish}”'),
        action: SnackBarAction(label: 'Undo', onPressed: () => repo.restoreVocab(card)),
      ),
    );
  }

  void _details(BuildContext context, VocabCard c, int today) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(c.spanish, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              SelectableText(c.english.replaceAll(';', ', '), style: theme.textTheme.titleMedium),
              if (c.context != null) ...[
                const SizedBox(height: 12),
                Text('“${c.context}”', style: const TextStyle(fontStyle: FontStyle.italic)),
              ],
              const SizedBox(height: 16),
              Text(
                [
                  if (c.source != null) 'From ${c.source}',
                  'Reviewed ${c.reviews}×',
                  if (c.lapses > 0) 'missed ${c.lapses}×',
                  'next: ${dueLabel(c.dueDay, today)}',
                ].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Adds a word by hand: words from the dictionary need no English; anything
/// else gets the English answers typed here.
class AddVocabDialog extends ConsumerStatefulWidget {
  const AddVocabDialog({super.key, this.spanish = '', this.context, this.source});

  final String spanish;
  final String? context;
  final String? source;

  @override
  ConsumerState<AddVocabDialog> createState() => _AddVocabDialogState();
}

class _AddVocabDialogState extends ConsumerState<AddVocabDialog> {
  late final _spanish = TextEditingController(text: widget.spanish);
  final _english = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _spanish.dispose();
    _english.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final spanish = _spanish.text.trim();
    final english = _english.text.trim();
    if (spanish.isEmpty) return;
    final repo = ref.read(learningRepositoryProvider);
    final s = ref.read(settingsProvider);
    bool added;
    if (english.isEmpty) {
      final content = ref.read(contentDbProvider);
      final key = normalizeSpanish(spanish, dropLeading: const {});
      final word =
          (await content.wordsByText(key).get()).firstOrNull ?? (await content.wordsByForm(key).get()).firstOrNull;
      if (word == null) {
        setState(() => _error = 'Not in the dictionary: type the English meaning.');
        return;
      }
      final summary = await ref.read(drillRepositoryProvider).wordSummary(word.id, s.regions);
      added = await repo.addWord(word.id, word.word, summary, source: widget.source, context: widget.context);
    } else {
      added = await repo.addCustom(spanish, english, source: widget.source, context: widget.context);
    }
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(added ? 'Added to My learning' : 'Already in My learning')));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add vocabulary'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _spanish,
            autofocus: widget.spanish.isEmpty,
            decoration: const InputDecoration(labelText: 'Spanish'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _english,
            autofocus: widget.spanish.isNotEmpty,
            decoration: InputDecoration(
              labelText: 'English',
              helperText: 'Optional for dictionary words. Separate answers with ;',
              helperMaxLines: 2,
              errorText: _error,
              errorMaxLines: 2,
            ),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Add')),
      ],
    );
  }
}
