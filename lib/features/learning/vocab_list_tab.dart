import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/srs.dart';
import '../../data/content/content_db.dart';
import '../../data/content/lookup.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import '../drill/drill_repository.dart';
import '../settings/settings.dart';
import 'edit_vocab_dialog.dart';
import 'import_vocab.dart';
import 'learning_repository.dart';
import 'list_widgets.dart';
import 'today_header.dart';

/// My learning → Vocabulary: today's practice and every card, to look up,
/// edit or remove.
class VocabListTab extends ConsumerStatefulWidget {
  const VocabListTab({super.key});

  @override
  ConsumerState<VocabListTab> createState() => _VocabListTabState();
}

class _VocabListTabState extends ConsumerState<VocabListTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(vocabCardsProvider);
    final today = dayNumber();
    return Scaffold(
      floatingActionButton: FabMenu(
        tooltip: 'Add cards',
        items: [
          MenuItemButton(
            leadingIcon: const Icon(Icons.edit_outlined),
            onPressed: () => showDialog(context: context, builder: (_) => const AddVocabDialog()),
            child: const Text('Add a card'),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.upload_file_outlined),
            onPressed: () => importVocabFile(context, ref),
            child: const Text('Import a CSV file'),
          ),
        ],
      ),
      body: Column(
        children: [
          const TodayHeader(type: CardType.vocab),
          Expanded(
            child: cards.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (all) {
                if (all.isEmpty) {
                  return const EmptyMessage(
                    'No words yet.\nAfter a wrong answer in Explore, tap “Add”. In a book, long-press a word.',
                  );
                }
                final list = _query.trim().isEmpty
                    ? all
                    : [
                        for (final c in all)
                          if (matchesQuery(c.spanish, _query) || matchesQuery(c.english, _query)) c,
                      ];
                final count = all.length == 1 ? '1 card' : '${all.length} cards';
                return Column(
                  children: [
                    ListToolbar(
                      label: _query.trim().isEmpty ? count : '${list.length} of $count',
                      hint: 'Search Spanish or English',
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
                                return Dismissible(
                                  key: ValueKey(c.id),
                                  direction: DismissDirection.endToStart,
                                  background: const DeleteBackground(),
                                  onDismissed: (_) => _remove(c),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.only(left: 16, right: 4),
                                    title: Text(c.spanish),
                                    subtitle: Text(
                                      tidyAnswers(c.english),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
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

  void _edit(VocabCard card) => showDialog(
    context: context,
    builder: (_) => EditVocabDialog(card: card),
  );

  void _remove(VocabCard card) {
    final repo = ref.read(learningRepositoryProvider);
    repo.deleteVocab(card.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed “${card.spanish}”'),
          // Undo is only offered briefly; the snack bar must not stay until tapped.
          persist: false,
          action: SnackBarAction(label: 'Undo', onPressed: () => repo.restoreVocab(card)),
        ),
      );
  }

  void _details(VocabCard c) => showCardSheet(
    context,
    onEdit: () => _edit(c),
    onRemove: () => _remove(c),
    builder: (context) {
      final theme = Theme.of(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (c.kind) {
            'word' => 'Dictionary word',
            'phrase' => 'Phrase',
            _ => 'My card',
          }, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: 4),
          SelectableText(c.spanish, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          SelectableText(tidyAnswers(c.english), style: theme.textTheme.titleMedium),
          if (c.context != null) ...[
            const SizedBox(height: 12),
            Text('“${c.context}”', style: const TextStyle(fontStyle: FontStyle.italic)),
          ],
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

/// The Google search for the English translation of [spanish].
Uri translationSearchUrl(String spanish) =>
    Uri.https('www.google.com', '/search', {'q': '${spanish.trim()} translate Spanish to English'});

/// Adds a word by hand. Spanish or English alone is enough for a word from the
/// dictionary (English may match several: one is chosen); anything else needs
/// both.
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
  Timer? _debounce;
  ({String spanish, String english}) _looked = (spanish: '', english: '');

  /// The dictionary words for what is typed: at most one for Spanish, several
  /// for English on its own.
  List<({Word word, String meaning})> _matches = const [];
  int _chosen = 0;
  String? _spanishError;
  String? _englishError;

  ({Word word, String meaning})? get _found => _matches.isEmpty ? null : _matches[_chosen];

  /// What to look up: the Spanish, or the English while there is no Spanish.
  ({String spanish, String english}) get _typed {
    final spanish = _spanish.text.trim();
    return (spanish: spanish, english: spanish.isEmpty ? _english.text.trim() : '');
  }

  @override
  void initState() {
    super.initState();
    _lookup();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _spanish.dispose();
    _english.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _lookup);
  }

  /// Looks up the Spanish (casas → casa) or, without Spanish, the English
  /// (house → casa, …) in the dictionary.
  Future<void> _lookup() async {
    final typed = _typed;
    if (typed == _looked) return;
    final db = ref.read(contentDbProvider);
    final drills = ref.read(drillRepositoryProvider);
    final regions = ref.read(settingsProvider).regions;
    final List<Word> words;
    if (typed.spanish.isNotEmpty) {
      final word = await findWord(db, typed.spanish);
      words = [?word];
    } else {
      words = await findWordsByEnglish(db, typed.english, regions);
    }
    final matches = [for (final w in words) (word: w, meaning: await drills.wordSummary(w.id, regions))];
    // Something else was typed meanwhile: its own lookup sets the result.
    if (!mounted || _typed != typed) return;
    setState(() {
      _looked = typed;
      _matches = matches;
      _chosen = 0;
      _spanishError = null;
      _englishError = null;
    });
  }

  Future<void> _save() async {
    final spanish = _spanish.text.trim();
    final english = _english.text.trim();
    if (spanish.isEmpty && english.isEmpty) return;
    _debounce?.cancel();
    await _lookup();
    // The text changed during the lookup: what was found is not for it.
    if (!mounted || _looked != _typed) return;
    final repo = ref.read(learningRepositoryProvider);
    bool added;
    if (spanish.isEmpty || english.isEmpty) {
      final found = _found;
      if (found == null) {
        setState(() {
          if (spanish.isEmpty) {
            _spanishError = 'Not in the dictionary: type the Spanish.';
          } else {
            _englishError = 'Not in the dictionary: type the English meaning.';
          }
        });
        return;
      }
      added = await repo.addWord(
        found.word.id,
        found.word.word,
        found.meaning,
        source: widget.source,
        context: widget.context,
      );
    } else {
      added = await repo.addCustom(spanish, english, source: widget.source, context: widget.context);
    }
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(added ? 'Added to My learning' : 'Already in My learning')));
  }

  /// Opens a Google search for the translation in the default browser.
  Future<void> _searchTranslation() async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(translationSearchUrl(_spanish.text), mode: LaunchMode.externalApplication);
    } on PlatformException {
      // No app can open it: reported below.
    }
    if (!opened) messenger.showSnackBar(const SnackBar(content: Text('Could not open the browser')));
  }

  @override
  Widget build(BuildContext context) {
    final found = _found;
    final byEnglish = _looked.english.isNotEmpty;
    final dictionary = found != null
        ? 'Dictionary: ${found.word.word} — ${found.meaning}'
        : _looked == _typed && (byEnglish || _looked.spanish.isNotEmpty)
        ? 'Not in the dictionary'
        : null;
    final offerSearch = widget.source != null && found == null && _looked.spanish.isNotEmpty;
    return AlertDialog(
      title: const Text('Add vocabulary'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _spanish,
              autofocus: widget.spanish.isEmpty,
              onChanged: _onChanged,
              decoration: InputDecoration(
                labelText: 'Spanish',
                helperText: byEnglish ? (found != null ? 'Leave empty to use the dictionary' : null) : dictionary,
                helperMaxLines: 3,
                errorText: _spanishError,
                errorMaxLines: 2,
              ),
            ),
            if (offerSearch)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _searchTranslation,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Search translation on Google'),
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _english,
              autofocus: widget.spanish.isNotEmpty,
              onChanged: _onChanged,
              decoration: InputDecoration(
                labelText: 'English',
                helperText: byEnglish
                    ? dictionary
                    : found != null
                    ? 'Leave empty to use the dictionary. Separate answers with ;'
                    : 'Separate answers with ;',
                helperMaxLines: 3,
                errorText: _englishError,
                errorMaxLines: 2,
              ),
              onSubmitted: (_) => _save(),
            ),
            if (byEnglish && _matches.length > 1) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final (i, m) in _matches.indexed)
                    ChoiceChip(
                      label: Text(m.word.word),
                      selected: i == _chosen,
                      onSelected: (_) => setState(() => _chosen = i),
                    ),
                ],
              ),
            ],
            if (widget.context != null) ...[
              const SizedBox(height: 16),
              Text(
                '“${widget.context}”',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Add')),
      ],
    );
  }
}
