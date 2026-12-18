import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/srs.dart';
import '../../core/tenses.dart';
import '../../data/content/content_db.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import '../settings/settings.dart';
import 'learning_repository.dart';
import 'today_header.dart';
import 'list_widgets.dart';

/// My learning → Conjugation: verb + tense cards; each review asks a random person.
class ConjListTab extends ConsumerWidget {
  const ConjListTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(conjCardsProvider);
    final enabled = ref.watch(settingsProvider).tenses;
    final today = dayNumber();
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add a verb',
        onPressed: () => showDialog(context: context, builder: (_) => const AddConjDialog()),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const TodayHeader(type: CardType.conj),
          Expanded(
            child: cards.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) => list.isEmpty
                  ? const EmptyMessage(
                      'No verbs yet.\nAfter a wrong answer in Explore → Conjugation, tap “Add”, or add one with +.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final c = list[i];
                        final tense = Tense.byId(c.tense);
                        final off = tense != null && !enabled.contains(tense);
                        return Dismissible(
                          key: ValueKey(c.id),
                          direction: DismissDirection.endToStart,
                          background: const DeleteBackground(),
                          onDismissed: (_) => _delete(context, ref, c),
                          child: ListTile(
                            title: Text(c.infinitive),
                            subtitle: Text(
                              '${tense?.english ?? c.tense} · ${tense?.spanish ?? ''}${off ? '  (tense switched off)' : ''}',
                            ),
                            trailing: DueChip(label: dueLabel(c.dueDay, today)),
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

  void _delete(BuildContext context, WidgetRef ref, ConjCard card) {
    final repo = ref.read(learningRepositoryProvider);
    repo.deleteConj(card.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed “${card.infinitive}”'),
        // Undo is only offered briefly; the snack bar must not stay until tapped.
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: () => repo.restoreConj(card)),
      ),
    );
  }
}

/// Pick a verb (searching the dictionary) and a tense.
class AddConjDialog extends ConsumerStatefulWidget {
  const AddConjDialog({super.key, this.verb, this.tense, this.source});

  final Verb? verb;
  final Tense? tense;
  final String? source;

  @override
  ConsumerState<AddConjDialog> createState() => _AddConjDialogState();
}

class _AddConjDialogState extends ConsumerState<AddConjDialog> {
  late Verb? _verb = widget.verb;
  late Tense _tense = widget.tense ?? Tense.present;

  @override
  Widget build(BuildContext context) {
    final db = ref.read(contentDbProvider);
    return AlertDialog(
      title: const Text('Add a verb'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Autocomplete<Verb>(
            initialValue: TextEditingValue(text: widget.verb?.infinitive ?? ''),
            displayStringForOption: (v) => v.infinitive,
            optionsBuilder: (value) async {
              final q = value.text.trim().toLowerCase();
              if (q.isEmpty) return const [];
              return db.searchVerbs('$q%').get();
            },
            onSelected: (v) => setState(() => _verb = v),
            fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
              controller: controller,
              focusNode: focus,
              autofocus: widget.verb == null,
              decoration: InputDecoration(labelText: 'Verb (infinitive)', helperText: _verb?.english),
              onChanged: (_) => setState(() => _verb = null),
            ),
            optionsViewBuilder: (context, onSelected, options) => Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240, maxWidth: 280),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    children: [
                      for (final v in options)
                        ListTile(
                          dense: true,
                          title: Text(v.infinitive),
                          subtitle: Text(v.english, maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () => onSelected(v),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          DropdownMenu<Tense>(
            initialSelection: _tense,
            label: const Text('Tense'),
            expandedInsets: EdgeInsets.zero,
            dropdownMenuEntries: [for (final t in Tense.values) DropdownMenuEntry(value: t, label: t.english)],
            onSelected: (t) => setState(() => _tense = t ?? _tense),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _verb == null
              ? null
              : () async {
                  final added = await ref
                      .read(learningRepositoryProvider)
                      .addConjugation(_verb!.id, _verb!.infinitive, _tense, source: widget.source);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(added ? 'Added to My learning' : 'Already in My learning')));
                },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
