import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/srs.dart';
import '../../core/tenses.dart';
import '../../data/content/content_db.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import '../drill/drill_repository.dart';
import '../settings/settings.dart';
import 'learning_repository.dart';
import 'today_header.dart';
import 'list_widgets.dart';

/// My learning → Conjugation: verb + tense cards; each review asks a random
/// person. Every card can be looked at, edited or removed.
class ConjListTab extends ConsumerStatefulWidget {
  const ConjListTab({super.key});

  @override
  ConsumerState<ConjListTab> createState() => _ConjListTabState();
}

class _ConjListTabState extends ConsumerState<ConjListTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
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
              data: (all) {
                if (all.isEmpty) {
                  return const EmptyMessage(
                    'No verbs yet.\nAfter a wrong answer in Explore → Conjugation, tap “Add”, or add one with +.',
                  );
                }
                final list = _query.trim().isEmpty
                    ? all
                    : [
                        for (final c in all)
                          if (matchesQuery(c.infinitive, _query) || matchesQuery(_tenseName(c), _query)) c,
                      ];
                final count = all.length == 1 ? '1 card' : '${all.length} cards';
                return Column(
                  children: [
                    ListToolbar(
                      label: _query.trim().isEmpty ? count : '${list.length} of $count',
                      hint: 'Search verbs or tenses',
                      onQuery: (q) => setState(() => _query = q),
                    ),
                    Expanded(
                      child: list.isEmpty
                          ? EmptyMessage('No card matches “${_query.trim()}”.')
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
                                  onDismissed: (_) => _remove(c),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.only(left: 16, right: 4),
                                    title: Text(c.infinitive),
                                    subtitle: Text('${_tenseName(c)}${off ? '  (tense switched off)' : ''}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        DueChip(
                                          label: dueLabel(
                                            c.dueDay,
                                            today,
                                            fresh: c.fresh,
                                            lastReviewed: c.lastReviewed,
                                          ),
                                        ),
                                        CardMenuButton(onEdit: () => _edit(c), onRemove: () => _remove(c)),
                                      ],
                                    ),
                                    onTap: () => _details(c),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _edit(ConjCard card) async {
    final verb = await ref.read(contentDbProvider).verbById(card.verbId).getSingleOrNull();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AddConjDialog(card: card, verb: verb, tense: Tense.byId(card.tense)),
    );
  }

  void _remove(ConjCard card) {
    final repo = ref.read(learningRepositoryProvider);
    repo.deleteConj(card.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed “${card.infinitive}”'),
          // Undo is only offered briefly; the snack bar must not stay until tapped.
          persist: false,
          action: SnackBarAction(label: 'Undo', onPressed: () => repo.restoreConj(card)),
        ),
      );
  }

  void _details(ConjCard c) => showCardSheet(
    context,
    onEdit: () => _edit(c),
    onRemove: () => _remove(c),
    builder: (_) => _ConjDetails(card: c),
  );
}

/// "Preterite · Pretérito".
String _tenseName(ConjCard c) {
  final tense = Tense.byId(c.tense);
  return tense == null ? c.tense : '${tense.english} · ${tense.spanish}';
}

/// A conjugation card's verb, meaning and all forms of its tense.
class _ConjDetails extends ConsumerStatefulWidget {
  const _ConjDetails({required this.card});

  final ConjCard card;

  @override
  ConsumerState<_ConjDetails> createState() => _ConjDetailsState();
}

class _ConjDetailsState extends ConsumerState<_ConjDetails> {
  late final Future<(Verb?, List<(String, String)>)> _data = _load();

  Future<(Verb?, List<(String, String)>)> _load() async {
    final verb = await ref.read(contentDbProvider).verbById(widget.card.verbId).getSingleOrNull();
    final tense = Tense.byId(widget.card.tense);
    if (verb == null || tense == null) return (verb, const <(String, String)>[]);
    return (verb, await ref.read(drillRepositoryProvider).tenseTable(verb, tense, ref.read(settingsProvider)));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.card;
    final theme = Theme.of(context);
    return FutureBuilder(
      future: _data,
      builder: (context, snap) {
        final (verb, rows) = snap.data ?? (null, const <(String, String)>[]);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_tenseName(c), style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
            const SizedBox(height: 4),
            SelectableText(c.infinitive, style: theme.textTheme.headlineSmall),
            if (verb != null) ...[const SizedBox(height: 4), Text(verb.english, style: theme.textTheme.titleMedium)],
            const SizedBox(height: 12),
            if (snap.connectionState != ConnectionState.done)
              const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()))
            else
              for (final (person, form) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(person, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                      ),
                      Expanded(child: SelectableText(form, style: theme.textTheme.bodyLarge)),
                    ],
                  ),
                ),
            const SizedBox(height: 16),
            Text(
              cardFacts(
                source: c.source,
                reviews: c.reviews,
                lapses: c.lapses,
                dueDay: c.dueDay,
                fresh: c.fresh,
                lastReviewed: c.lastReviewed,
              ),
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }
}

/// Pick a verb (searching the dictionary) and a tense. With [card], it edits
/// that card instead of adding one; the card keeps its progress.
class AddConjDialog extends ConsumerStatefulWidget {
  const AddConjDialog({super.key, this.verb, this.tense, this.source, this.card});

  final Verb? verb;
  final Tense? tense;
  final String? source;
  final ConjCard? card;

  @override
  ConsumerState<AddConjDialog> createState() => _AddConjDialogState();
}

class _AddConjDialogState extends ConsumerState<AddConjDialog> {
  late Verb? _verb = widget.verb;
  late Tense _tense = widget.tense ?? Tense.present;
  String? _error;

  Future<void> _save() async {
    final verb = _verb!;
    final repo = ref.read(learningRepositoryProvider);
    final card = widget.card;
    final String message;
    if (card != null) {
      if (!await repo.updateConj(card, verbId: verb.id, infinitive: verb.infinitive, tense: _tense)) {
        if (mounted) setState(() => _error = 'You already have ${verb.infinitive} in this tense.');
        return;
      }
      message = 'Card saved';
    } else {
      final added = await repo.addConjugation(verb.id, verb.infinitive, _tense, source: widget.source);
      message = added ? 'Added to My learning' : 'Already in My learning';
    }
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.read(contentDbProvider);
    final editing = widget.card != null;
    return AlertDialog(
      title: Text(editing ? 'Edit card' : 'Add a verb'),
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
            onSelected: (v) => setState(() {
              _verb = v;
              _error = null;
            }),
            fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
              controller: controller,
              focusNode: focus,
              autofocus: widget.verb == null,
              decoration: InputDecoration(labelText: 'Verb (infinitive)', helperText: _verb?.english),
              onChanged: (_) => setState(() {
                _verb = null;
                _error = null;
              }),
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
            onSelected: (t) => setState(() {
              _tense = t ?? _tense;
              _error = null;
            }),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          if (editing) ...[
            const SizedBox(height: 12),
            Text(
              'The card keeps its progress.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _verb == null ? null : _save, child: Text(editing ? 'Save' : 'Add')),
      ],
    );
  }
}
