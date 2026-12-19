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

/// Today's practice: cards missed earlier today, then cards due for review,
/// then new cards, up to the daily amounts (see LearningRepository.todaysVocab).
/// Each answer moves the card's next review (see Srs). A card answered wrong
/// goes to the end of the queue and comes back until it is answered right.
class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({super.key, required this.type});

  final CardType type;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  final _rng = Random();

  /// Card ids to practise; a missed card is added again at the end. The
  /// cards from [_index] on are the ones still to answer right.
  List<int>? _queue;
  int _index = 0;

  /// Cards in today's practice when it started.
  int _cards = 0;
  final _right = <int>{};
  final _missed = <int>{};
  int _step = 0;
  Future<DrillItem?>? _item;

  LearningRepository get _repo => ref.read(learningRepositoryProvider);

  int get _left => _queue!.length - _index;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final plan = await _repo.todays(widget.type, ref.read(settingsProvider));
    final ids = plan.ids;
    setState(() {
      _queue = ids;
      _cards = ids.length;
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
    final queue = _queue!;
    final id = queue[_index];
    await _repo.recordReview(widget.type, id, correct: correct);
    if (correct) {
      _right.add(id);
    } else {
      _missed.add(id);
      queue.add(id);
    }
    _advance();
  }

  void _advance() {
    setState(() {
      _index++;
      _item = _left > 0 ? _load(_queue![_index]) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.type == CardType.vocab ? 'Vocabulary practice' : 'Conjugation practice';
    final queue = _queue;
    final left = queue == null ? 0 : _left;
    final firstTry = _right.difference(_missed).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (left > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: Text('$left left')),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: _cards == 0 ? 0 : (_cards - left) / _cards),
        ),
      ),
      body: switch (queue) {
        null => const Center(child: CircularProgressIndicator()),
        [] => const _Message(
          icon: Icons.spa_outlined,
          title: 'Nothing to practise right now',
          text: 'Add words, phrases or verbs from Explore and your books, or come back tomorrow.',
        ),
        _ when left == 0 => _Message(
          icon: Icons.emoji_events_outlined,
          title: 'Done for today!',
          text: _missed.isEmpty
              ? 'All ${_right.length} right. Busy bee!'
              : '$firstTry of ${_right.length} right the first time. Missed cards come back tomorrow.',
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
              // A missed card comes back, so only a right answer on the last card finishes.
              nextLabel: (correct) => correct && left == 1 ? 'Finish' : 'Next',
              onDone: _done,
              afterAnswer: (context, correct) => _NextReview(days: correct ? Srs.intervalForStep(_step + 1) : null),
            );
          },
        ),
      },
    );
  }
}

/// When the card comes back: in [days], or later in this practice (null).
class _NextReview extends StatelessWidget {
  const _NextReview({required this.days});

  final int? days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = this.days;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(days == null ? Icons.replay : Icons.event_repeat, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              days == null
                  ? 'Comes back before you finish'
                  : days == 1
                  ? 'Next review: tomorrow'
                  : 'Next review: in $days days',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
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
