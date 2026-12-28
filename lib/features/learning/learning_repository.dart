import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/normalize.dart';
import '../../core/srs.dart';
import '../../data/content/content_db.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import '../drill/drill_item.dart';
import '../settings/settings.dart';

enum CardType { vocab, conj }

/// Cards in My learning and their spaced-repetition state.
class LearningRepository {
  LearningRepository(this.db, {this.content});

  final UserDb db;

  /// Tells which phrases belong to a region that is switched off.
  final ContentDb? content;

  // ---- adding -----------------------------------------------------------------

  /// Adds the target of a drill item. Returns false if it was already there.
  Future<bool> addTarget(LearnTarget target, {String? source, String? context}) => switch (target) {
    WordTarget t => addWord(t.wordId, t.spanish, t.english, source: source, context: context),
    PhraseTarget t => addPhrase(t.phraseId, t.spanish, t.english, source: source),
    ConjTarget t => addVerb(t.verbId, t.infinitive, source: source),
  };

  Future<bool> addWord(int wordId, String spanish, String english, {String? source, String? context}) async {
    final existing = await (db.select(db.vocabCards)..where((c) => c.wordId.equals(wordId))).getSingleOrNull();
    if (existing != null) return false;
    await db
        .into(db.vocabCards)
        .insert(
          VocabCardsCompanion.insert(
            kind: 'word',
            wordId: Value(wordId),
            spanish: spanish,
            english: english,
            source: Value(source),
            context: Value(context),
            createdAt: DateTime.now(),
          ),
        );
    return true;
  }

  Future<bool> addPhrase(int phraseId, String spanish, String english, {String? source}) async {
    final existing = await (db.select(db.vocabCards)..where((c) => c.phraseId.equals(phraseId))).getSingleOrNull();
    if (existing != null) return false;
    await db
        .into(db.vocabCards)
        .insert(
          VocabCardsCompanion.insert(
            kind: 'phrase',
            phraseId: Value(phraseId),
            spanish: spanish,
            english: english,
            source: Value(source),
            createdAt: DateTime.now(),
          ),
        );
    return true;
  }

  /// A self-made card; [answers] are separated by ';'.
  Future<bool> addCustom(String spanish, String answers, {String? source, String? context}) async {
    final existing = await (db.select(
      db.vocabCards,
    )..where((c) => c.kind.equals('custom') & c.spanish.equals(spanish))).getSingleOrNull();
    if (existing != null) return false;
    await db
        .into(db.vocabCards)
        .insert(
          VocabCardsCompanion.insert(
            kind: 'custom',
            spanish: spanish,
            english: tidyAnswers(answers),
            source: Value(source),
            context: Value(context),
            createdAt: DateTime.now(),
          ),
        );
    return true;
  }

  /// Adds self-made cards from an import, in the given order. A card whose
  /// Spanish is already in My learning (see [spanishKey]) is left out.
  Future<({int added, int existing})> importVocab(List<ImportedCard> cards, {String? source}) =>
      db.transaction(() async {
        final known = {for (final c in await db.select(db.vocabCards).get()) spanishKey(c.spanish)};
        final now = DateTime.now();
        final fresh = <VocabCardsCompanion>[];
        for (final card in cards) {
          if (!known.add(spanishKey(card.spanish))) continue;
          fresh.add(
            VocabCardsCompanion.insert(
              kind: 'custom',
              spanish: card.spanish,
              english: tidyAnswers(card.english),
              source: Value(source),
              createdAt: now,
            ),
          );
        }
        await db.batch((b) => b.insertAll(db.vocabCards, fresh));
        return (added: fresh.length, existing: cards.length - fresh.length);
      });

  /// Adds a verb to conjugate; practice asks any of its forms.
  Future<bool> addVerb(int verbId, String infinitive, {String? source}) async {
    final existing = await (db.select(db.conjCards)..where((c) => c.verbId.equals(verbId))).getSingleOrNull();
    if (existing != null) return false;
    await db
        .into(db.conjCards)
        .insert(
          ConjCardsCompanion.insert(
            verbId: verbId,
            infinitive: infinitive,
            source: Value(source),
            createdAt: DateTime.now(),
          ),
        );
    return true;
  }

  // ---- editing ----------------------------------------------------------------

  /// Saves an edited vocabulary card; its progress is kept.
  ///
  /// A dictionary word or phrase whose Spanish or English changes becomes a
  /// card of your own, so practice asks exactly what the card shows. It keeps
  /// its word or phrase id, so adding the same word again still says it is
  /// already there. Returns false if another card already has this Spanish.
  Future<bool> updateVocab(VocabCard card, {required String spanish, required String english, String? context}) async {
    english = tidyAnswers(english);
    final custom = card.kind == 'custom' || spanish != card.spanish || english != tidyAnswers(card.english);
    if (spanish != card.spanish) {
      final clash =
          await (db.select(db.vocabCards)
                ..where((c) => c.spanish.equals(spanish) & c.id.equals(card.id).not())
                ..limit(1))
              .getSingleOrNull();
      if (clash != null) return false;
    }
    await (db.update(db.vocabCards)..where((c) => c.id.equals(card.id))).write(
      VocabCardsCompanion(
        kind: Value(custom ? 'custom' : card.kind),
        spanish: Value(spanish),
        english: Value(english),
        context: Value(context),
      ),
    );
    return true;
  }

  /// Moves a conjugation card to another verb; its progress is kept. Returns
  /// false if that verb is already a card.
  Future<bool> updateConj(ConjCard card, {required int verbId, required String infinitive}) async {
    final clash = await (db.select(
      db.conjCards,
    )..where((c) => c.verbId.equals(verbId) & c.id.equals(card.id).not())).getSingleOrNull();
    if (clash != null) return false;
    await (db.update(db.conjCards)..where((c) => c.id.equals(card.id))).write(
      ConjCardsCompanion(verbId: Value(verbId), infinitive: Value(infinitive)),
    );
    return true;
  }

  // ---- lists ------------------------------------------------------------------

  /// Every vocabulary card, alphabetically by its Spanish.
  Stream<List<VocabCard>> watchVocab() => db
      .select(db.vocabCards)
      .watch()
      .map((cards) => [...cards]..sort((a, b) => _thenById(compareSpanish(a.spanish, b.spanish), a.id, b.id)));

  /// Every conjugation card, alphabetically by verb.
  Stream<List<ConjCard>> watchConj() => db
      .select(db.conjCards)
      .watch()
      .map((cards) => [...cards]..sort((a, b) => _thenById(compareSpanish(a.infinitive, b.infinitive), a.id, b.id)));

  /// [order], or the card ids when it is a tie, so equal cards keep one order.
  static int _thenById(int order, int idA, int idB) => order != 0 ? order : idA.compareTo(idB);

  Future<void> deleteVocab(int id) => (db.delete(db.vocabCards)..where((c) => c.id.equals(id))).go();
  Future<void> deleteConj(int id) => (db.delete(db.conjCards)..where((c) => c.id.equals(id))).go();

  Future<void> restoreVocab(VocabCard card) => db.into(db.vocabCards).insert(card);
  Future<void> restoreConj(ConjCard card) => db.into(db.conjCards).insert(card);

  // ---- daily practice -----------------------------------------------------------

  /// Cards answered today: all of them, those that were new, and those
  /// answered right (each card counts once).
  Future<({int cards, int fresh, int right})> answeredToday(CardType type) async {
    final row = await db
        .customSelect(
          'SELECT COUNT(DISTINCT card_id) AS cards, '
          'COUNT(DISTINCT CASE WHEN was_fresh THEN card_id END) AS fresh, '
          'COUNT(DISTINCT CASE WHEN correct THEN card_id END) AS answered_right '
          'FROM review_log WHERE card_type = ? AND day = ?',
          variables: [Variable.withString(type.name), Variable.withInt(dayNumber())],
          readsFrom: {db.reviewLog},
        )
        .getSingle();
    return (cards: row.read<int>('cards'), fresh: row.read<int>('fresh'), right: row.read<int>('answered_right'));
  }

  /// Cards answered wrong today and not right since, in the order they were
  /// first answered.
  Future<List<int>> _missedToday(CardType type) => db
      .customSelect(
        'SELECT card_id FROM review_log WHERE card_type = ? AND day = ? '
        'GROUP BY card_id HAVING NOT MAX(correct) ORDER BY MIN(id)',
        variables: [Variable.withString(type.name), Variable.withInt(dayNumber())],
        readsFrom: {db.reviewLog},
      )
      .map((r) => r.read<int>('card_id'))
      .get();

  /// Today's practice with the daily amounts from [s] (see [todaysVocab]).
  Future<TodayPlan> todays(CardType type, AppSettings s) async {
    if (type == CardType.conj) return todaysConj(s.dailyConj, newPerDay: s.dailyNewConj);
    final skip = await content?.phraseIdsOutside(s.regions).get() ?? const <int>[];
    return todaysVocab(s.dailyVocab, newPerDay: s.dailyNewVocab, skipPhrases: skip);
  }

  /// [todays], again whenever the cards or today's answers change.
  Stream<TodayPlan> watchToday(CardType type, AppSettings s) {
    final changes = db.tableUpdates(
      TableUpdateQuery.onAllTables([type == CardType.vocab ? db.vocabCards : db.conjCards, db.reviewLog]),
    );
    // Listens to the changes before the first plan is made, so none is missed.
    return Stream<void>.multi((c) {
      c.add(null);
      c.addStream(changes).whenComplete(c.close);
    }).asyncMap((_) => todays(type, s));
  }

  /// Today's practice: cards missed today and not answered right since, then
  /// cards due for review (oldest first), then new cards. At most [newPerDay]
  /// of the [perDay] cards are new; reviews make up the rest. Every card
  /// answered today counts against both (see [DailyLimits]).
  ///
  /// Phrase cards of [skipPhrases] (from a region that is off) are left out.
  Future<TodayPlan> todaysVocab(int perDay, {required int newPerDay, List<int> skipPhrases = const []}) => _todays(
    CardType.vocab,
    db.vocabCards,
    db.vocabCards.id,
    perDay: perDay,
    newPerDay: newPerDay,
    only: skipPhrases.isEmpty
        ? const Constant(true)
        : db.vocabCards.kind.equals('phrase').not() | db.vocabCards.phraseId.isNotIn(skipPhrases),
  );

  /// See [todaysVocab].
  Future<TodayPlan> todaysConj(int perDay, {required int newPerDay}) =>
      _todays(CardType.conj, db.conjCards, db.conjCards.id, perDay: perDay, newPerDay: newPerDay);

  Future<TodayPlan> _todays(
    CardType type,
    TableInfo table,
    GeneratedColumn<int> id, {
    required int perDay,
    required int newPerDay,
    Expression<bool> only = const Constant(true),
  }) async {
    final card = table as SrsColumns;
    final today = dayNumber();
    final answered = await answeredToday(type);
    final limits = DailyLimits(
      perDay: perDay,
      newPerDay: newPerDay,
      answered: answered.cards,
      answeredNew: answered.fresh,
    );

    Future<List<int>> ids(Expression<bool> where, {List<Expression> orderBy = const [], int? limit}) {
      final query = db.selectOnly(table)
        ..addColumns([id])
        ..where(where & only)
        ..orderBy([
          for (final e in [...orderBy, id]) OrderingTerm.asc(e),
        ]);
      if (limit != null) query.limit(limit);
      return query.map((r) => r.read(id)!).get();
    }

    final missedToday = await _missedToday(type);
    // Missed cards that are still there (and not of a region that is off).
    final stillThere = missedToday.isEmpty ? const <int>{} : (await ids(id.isIn(missedToday))).toSet();
    // Missed cards are due today as well; they are counted once, as missed.
    final notMissed = missedToday.isEmpty ? const Constant(true) : id.isNotIn(missedToday);
    final fresh = await ids(
      notMissed & card.fresh & (card.dueDay.isNull() | card.dueDay.isSmallerOrEqualValue(today)),
      orderBy: [
        // Cards missed on an earlier day come back first.
        card.dueDay.isNull(),
        card.dueDay,
        // Cards added together (an import) come in the order they were added.
        card.createdAt,
      ],
    );
    final freshToday = fresh.take(limits.newLeft).toList();
    final due = await ids(
      notMissed & card.fresh.not() & card.dueDay.isSmallerOrEqualValue(today),
      orderBy: [card.dueDay],
      limit: limits.left - freshToday.length,
    );
    return TodayPlan(
      missed: missedToday.where(stillThere.contains).toList(),
      due: due,
      fresh: freshToday,
      done: answered.right,
      freshReady: fresh.length,
    );
  }

  Future<VocabCard?> vocabCard(int id) => (db.select(db.vocabCards)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<ConjCard?> conjCard(int id) => (db.select(db.conjCards)..where((c) => c.id.equals(id))).getSingleOrNull();

  /// Records an answer and moves the card's next review. A right answer
  /// makes a new card an ordinary one. A card answered wrong stays in today's
  /// practice until it is answered right (see [todaysVocab]).
  Future<void> recordReview(CardType type, int cardId, {required bool correct}) async {
    final today = dayNumber();
    final TableInfo table = type == CardType.vocab ? db.vocabCards : db.conjCards;
    await db.transaction(() async {
      final card = await db
          .customSelect(
            'SELECT step, fresh FROM ${table.actualTableName} WHERE id = ?',
            variables: [Variable.withInt(cardId)],
            readsFrom: {table},
          )
          .getSingleOrNull();
      if (card == null) return;
      final fresh = card.read<bool>('fresh');
      final next = Srs.schedule(step: card.read<int>('step'), correct: correct, today: today);
      await db.customUpdate(
        'UPDATE ${table.actualTableName} SET step = ?, due_day = ?, reviews = reviews + 1, lapses = lapses + ?, '
        'last_reviewed = ?, fresh = ? WHERE id = ?',
        variables: [
          Variable.withInt(next.step),
          Variable.withInt(next.dueDay),
          Variable.withInt(correct ? 0 : 1),
          Variable.withDateTime(DateTime.now()),
          Variable.withBool(fresh && !correct),
          Variable.withInt(cardId),
        ],
        updates: {table},
      );
      await db
          .into(db.reviewLog)
          .insert(
            ReviewLogCompanion.insert(
              cardType: type.name,
              cardId: cardId,
              day: today,
              correct: correct,
              reviewedAt: DateTime.now(),
              wasFresh: Value(fresh),
            ),
          );
    });
  }
}

/// How many more cards today's practice may take, besides the cards already
/// answered today: [left] in all, of which at most [newLeft] are new. New
/// cards get their share first; reviews fill the rest of the day.
class DailyLimits {
  factory DailyLimits({required int perDay, required int newPerDay, required int answered, required int answeredNew}) {
    final left = max(0, perDay - answered);
    final newLeft = (min(newPerDay, perDay) - answeredNew).clamp(0, left);
    return DailyLimits._(left, newLeft);
  }

  const DailyLimits._(this.left, this.newLeft);

  final int left;
  final int newLeft;
}

/// Today's practice of one kind of card (see [LearningRepository.todaysVocab]).
/// A card is done for the day once it is answered right; until then it is
/// [left].
class TodayPlan {
  const TodayPlan({
    this.missed = const [],
    this.due = const [],
    this.fresh = const [],
    this.done = 0,
    this.freshReady = 0,
  });

  /// Cards answered wrong today and not right since.
  final List<int> missed;

  /// Reviews still to do today.
  final List<int> due;

  /// New cards still to do today.
  final List<int> fresh;

  /// Cards answered right today.
  final int done;

  /// New cards ready to be practised, today's and those past the new-card
  /// amount.
  final int freshReady;

  /// All cards of the day, by priority: missed, due (oldest first), new.
  List<int> get ids => [...missed, ...due, ...fresh];

  /// The cards in the order they are practised: missed, then due, then new
  /// cards, each group in random order.
  List<int> shuffled(Random rng) => [
    for (final group in [missed, due, fresh]) ...([...group]..shuffle(rng)),
  ];

  /// Cards still to answer right today.
  int get left => missed.length + due.length + fresh.length;
}

/// Answers separated by ';', tidied: "house ;home;" → "house; home".
String tidyAnswers(String answers) => answers.split(';').map((a) => a.trim()).where((a) => a.isNotEmpty).join('; ');

/// A card read from an import: the Spanish and its English answers (';').
typedef ImportedCard = ({String spanish, String english});

/// What makes two cards the same Spanish: case, punctuation and a leading
/// article don't count ("El pie" = "pie"); accents do ("papa" ≠ "papá").
String spanishKey(String spanish) {
  final key = normalizeSpanish(spanish);
  return key.isEmpty ? spanish.trim().toLowerCase() : key;
}

final learningRepositoryProvider = Provider<LearningRepository>(
  (ref) => LearningRepository(ref.watch(userDbProvider), content: ref.watch(contentDbProvider)),
);

final vocabCardsProvider = StreamProvider<List<VocabCard>>((ref) => ref.watch(learningRepositoryProvider).watchVocab());
final conjCardsProvider = StreamProvider<List<ConjCard>>((ref) => ref.watch(learningRepositoryProvider).watchConj());
final todayProvider = StreamProvider.family<TodayPlan, CardType>(
  (ref, type) => ref.watch(learningRepositoryProvider).watchToday(type, ref.watch(settingsProvider)),
);
