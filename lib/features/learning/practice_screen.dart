import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/srs.dart';
import '../../core/tenses.dart';
import '../drill/drill_card.dart';
import '../drill/drill_item.dart';
import '../drill/drill_repository.dart';
import '../settings/settings.dart';
import 'learning_repository.dart';

/// Today's practice: cards due for review first, then new cards, up to the
/// daily amounts (see LearningRepository.todaysVocab). Each answer moves the
/// card's next review (see Srs).
class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({super.key, required this.type});

  final CardType type;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  final _rng = Random();
  List<int>? _ids;
  int _index = 0;
  int _right = 0;
  int _answered = 0;
  int _step = 0;
  Future<DrillItem?>? _item;

  LearningRepository get _repo => ref.read(learningRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final s = ref.read(settingsProvider);
    final ids = widget.type == CardType.vocab
        ? await _repo.todaysVocab(s.dailyVocab, newPerDay: s.dailyNewVocab)
        : await _repo.todaysConj(s.dailyConj, s.tenses, newPerDay: s.dailyNewConj);
    setState(() {
      _ids = ids;
      if (ids.isNotEmpty) _item = _load(ids.first);
    });
  }

  Future<DrillItem?> _load(int id) async {
    final s = ref.read(settingsProvider);
    final drill = ref.read(drillRepositoryProvider);
    if (widget.type == CardType.vocab) {
      final card = await _repo.vocabCard(id);
      if (card == null) return null;
      _step = card.step;
      final dir = _rng.nextBool() ? Direction.esToEn : Direction.enToEs;
      return switch (card.kind) {
        'word' => drill.wordItemById(card.wordId!, dir, s),
        'phrase' => drill.phraseItemById(card.phraseId!, dir),
        _ => drill.customItem(spanish: card.spanish, answers: card.english, context: card.context, dir: dir),
      };
    }
    final card = await _repo.conjCard(id);
    final tense = card == null ? null : Tense.byId(card.tense);
    if (card == null || tense == null) return null;
    _step = card.step;
    return drill.conjugationItemById(card.verbId, tense, s);
  }

  Future<void> _done(bool correct) async {
    final id = _ids![_index];
    await _repo.recordReview(widget.type, id, correct: correct);
    _advance(counted: true, correct: correct);
  }

  void _advance({bool counted = false, bool correct = false}) {
    setState(() {
      if (counted) {
        _answered++;
        if (correct) _right++;
      }
      _index++;
      _item = _index < _ids!.length ? _load(_ids![_index]) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.type == CardType.vocab ? 'Vocabulary practice' : 'Conjugation practice';
    final ids = _ids;
    final total = ids?.length ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (ids != null && _index < total)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: Text('${_index + 1} / $total')),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: total == 0 ? 0 : _index / total),
        ),
      ),
      body: switch (ids) {
        null => const Center(child: CircularProgressIndicator()),
        [] => const _Message(
          icon: Icons.spa_outlined,
          title: 'Nothing to practise right now',
          text: 'Add words, phrases or verbs from Explore and your books, or come back tomorrow.',
        ),
        _ when _index >= total => _Message(
          icon: Icons.emoji_events_outlined,
          title: 'Done for today!',
          text: _right == _answered
              ? 'All $_answered right. Busy bee!'
              : '$_right of $_answered right. Missed cards come back tomorrow.',
          action: FilledButton(onPressed: () => context.pop(), child: const Text('Back to My learning')),
        ),
        _ => FutureBuilder<DrillItem?>(
          future: _item,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final item = snap.data;
            if (item == null) {
              // The card's word or verb is not available (e.g. a region switched off): skip it.
              WidgetsBinding.instance.addPostFrameCallback((_) => _advance());
              return const SizedBox.shrink();
            }
            return DrillCard(
              key: ValueKey(_index),
              item: item,
              nextLabel: _index + 1 < total ? 'Next' : 'Finish',
              onDone: _done,
              afterAnswer: (context, correct) => _NextReview(days: correct ? Srs.intervalForStep(_step + 1) : 1),
            );
          },
        ),
      },
    );
  }
}

class _NextReview extends StatelessWidget {
  const _NextReview({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(Icons.event_repeat, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            days == 1 ? 'Next review: tomorrow' : 'Next review: in $days days',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.text, this.action});

  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.tertiary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
