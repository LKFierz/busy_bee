import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/normalize.dart';
import '../../core/srs.dart';
import '../../core/tenses.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import '../drill/drill_item.dart';

enum CardType { vocab, conj }

/// Cards in My learning and their spaced-repetition state.
class LearningRepository {
  LearningRepository(this.db);

  final UserDb db;

  // ---- adding -----------------------------------------------------------------

  /// Adds the target of a drill item. Returns false if it was already there.
  Future<bool> addTarget(LearnTarget target, {String? source, String? context}) => switch (target) {
    WordTarget t => addWord(t.wordId, t.spanish, t.english, source: source, context: context),
    PhraseTarget t => addPhrase(t.phraseId, t.spanish, t.english, source: source),
    ConjTarget t => addConjugation(t.verbId, t.infinitive, t.tense, source: source),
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

  Future<bool> addConjugation(int verbId, String infinitive, Tense tense, {String? source}) async {
    final existing = await (db.select(
      db.conjCards,
    )..where((c) => c.verbId.equals(verbId) & c.tense.equals(tense.id))).getSingleOrNull();
    if (existing != null) return false;
    await db
        .into(db.conjCards)
        .insert(
          ConjCardsCompanion.insert(
            verbId: verbId,
            infinitive: infinitive,
            tense: tense.id,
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

  /// Moves a conjugation card to another verb or tense; its progress is kept.
  /// Returns false if that verb and tense is already a card.
  Future<bool> updateConj(
    ConjCard card, {
    required int verbId,
    required String infinitive,
    required Tense tense,
  }) async {
    final clash = await (db.select(
      db.conjCards,
    )..where((c) => c.verbId.equals(verbId) & c.tense.equals(tense.id) & c.id.equals(card.id).not())).getSingleOrNull();
    if (clash != null) return false;
    await (db.update(db.conjCards)..where((c) => c.id.equals(card.id))).write(
      ConjCardsCompanion(verbId: Value(verbId), infinitive: Value(infinitive), tense: Value(tense.id)),
    );
    return true;
  }

  // ---- lists ------------------------------------------------------------------

  /// Every vocabulary card, alphabetically by its Spanish.
  Stream<List<VocabCard>> watchVocab() => db
      .select(db.vocabCards)
      .watch()
      .map((cards) => [...cards]..sort((a, b) => _thenById(compareSpanish(a.spanish, b.spanish), a.id, b.id)));

  /// Every conjugation card, alphabetically by verb; a verb's tenses in the
  /// usual order (present, preterite, …).
  Stream<List<ConjCard>> watchConj() => db
      .select(db.conjCards)
      .watch()
      .map(
        (cards) => [...cards]
          ..sort((a, b) {
            final byVerb = compareSpanish(a.infinitive, b.infinitive);
            if (byVerb != 0) return byVerb;
            return _thenById(_tenseOrder(a.tense).compareTo(_tenseOrder(b.tense)), a.id, b.id);
          }),
      );

  /// Tenses in the order of [Tense]; unknown ones last.
  static int _tenseOrder(String id) => Tense.byId(id)?.index ?? Tense.values.length;

  /// [order], or the card ids when it is a tie, so equal cards keep one order.
  static int _thenById(int order, int idA, int idB) => order != 0 ? order : idA.compareTo(idB);

  Future<void> deleteVocab(int id) => (db.delete(db.vocabCards)..where((c) => c.id.equals(id))).go();
  Future<void> deleteConj(int id) => (db.delete(db.conjCards)..where((c) => c.id.equals(id))).go();

  Future<void> restoreVocab(VocabCard card) => db.into(db.vocabCards).insert(card);
  Future<void> restoreConj(ConjCard card) => db.into(db.conjCards).insert(card);

  // ---- daily practice -----------------------------------------------------------

  /// Cards reviewed today (each card counts once).
  Future<int> reviewedToday(CardType type) async {
    final today = dayNumber();
    final count = db.reviewLog.cardId.count(distinct: true);
    final q = db.selectOnly(db.reviewLog)
      ..addColumns([count])
      ..where(db.reviewLog.cardType.equals(type.name) & db.reviewLog.day.equals(today));
    return (await q.getSingle()).read(count) ?? 0;
  }

  /// Today's list: cards due for review first, then new cards, up to the
  /// daily amount (minus what was already practised today).
  Future<List<int>> todaysVocab(int dailyAmount) async {
    final left = dailyAmount - await reviewedToday(CardType.vocab);
    if (left <= 0) return [];
    final today = dayNumber();
    final due =
        await (db.select(db.vocabCards)
              ..where((c) => c.dueDay.isSmallerOrEqualValue(today))
              ..orderBy([(c) => OrderingTerm.asc(c.dueDay), (c) => OrderingTerm.asc(c.id)])
              ..limit(left))
            .get();
    final fresh =
        await (db.select(db.vocabCards)
              ..where((c) => c.dueDay.isNull())
              // Cards added together (an import) come in the order they were added.
              ..orderBy([(c) => OrderingTerm.asc(c.createdAt), (c) => OrderingTerm.asc(c.id)])
              ..limit(left - due.length))
            .get();
    return [...due.map((c) => c.id), ...fresh.map((c) => c.id)];
  }

  Future<List<int>> todaysConj(int dailyAmount, Set<Tense> enabled) async {
    final left = dailyAmount - await reviewedToday(CardType.conj);
    if (left <= 0) return [];
    final today = dayNumber();
    final ids = enabled.map((t) => t.id).toList();
    final due =
        await (db.select(db.conjCards)
              ..where((c) => c.dueDay.isSmallerOrEqualValue(today) & c.tense.isIn(ids))
              ..orderBy([(c) => OrderingTerm.asc(c.dueDay), (c) => OrderingTerm.asc(c.id)])
              ..limit(left))
            .get();
    final fresh =
        await (db.select(db.conjCards)
              ..where((c) => c.dueDay.isNull() & c.tense.isIn(ids))
              ..orderBy([(c) => OrderingTerm.asc(c.createdAt)])
              ..limit(left - due.length))
            .get();
    return [...due.map((c) => c.id), ...fresh.map((c) => c.id)];
  }

  /// Counts for the "Today" header: (due, new, done today).
  Stream<({int due, int fresh, int done})> watchTodayCounts(CardType type) {
    final today = dayNumber();
    final table = type == CardType.vocab ? 'vocab_cards' : 'conj_cards';
    return db
        .customSelect(
          'SELECT '
          '(SELECT COUNT(*) FROM $table WHERE due_day <= ?) AS due, '
          '(SELECT COUNT(*) FROM $table WHERE due_day IS NULL) AS fresh, '
          '(SELECT COUNT(DISTINCT card_id) FROM review_log WHERE card_type = ? AND day = ?) AS done',
          variables: [Variable.withInt(today), Variable.withString(type.name), Variable.withInt(today)],
          readsFrom: {db.vocabCards, db.conjCards, db.reviewLog},
        )
        .watchSingle()
        .map((r) => (due: r.read<int>('due'), fresh: r.read<int>('fresh'), done: r.read<int>('done')));
  }

  Future<VocabCard?> vocabCard(int id) => (db.select(db.vocabCards)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<ConjCard?> conjCard(int id) => (db.select(db.conjCards)..where((c) => c.id.equals(id))).getSingleOrNull();

  /// Records an answer and moves the card's next review.
  Future<void> recordReview(CardType type, int cardId, {required bool correct}) async {
    final today = dayNumber();
    await db.transaction(() async {
      final step = type == CardType.vocab ? (await vocabCard(cardId))?.step : (await conjCard(cardId))?.step;
      if (step == null) return;
      final next = Srs.schedule(step: step, correct: correct, today: today);
      if (type == CardType.vocab) {
        await db.customUpdate(
          'UPDATE vocab_cards SET step = ?, due_day = ?, reviews = reviews + 1, lapses = lapses + ?, '
          'last_reviewed = ? WHERE id = ?',
          variables: [
            Variable.withInt(next.step),
            Variable.withInt(next.dueDay),
            Variable.withInt(correct ? 0 : 1),
            Variable.withDateTime(DateTime.now()),
            Variable.withInt(cardId),
          ],
          updates: {db.vocabCards},
        );
      } else {
        await db.customUpdate(
          'UPDATE conj_cards SET step = ?, due_day = ?, reviews = reviews + 1, lapses = lapses + ?, '
          'last_reviewed = ? WHERE id = ?',
          variables: [
            Variable.withInt(next.step),
            Variable.withInt(next.dueDay),
            Variable.withInt(correct ? 0 : 1),
            Variable.withDateTime(DateTime.now()),
            Variable.withInt(cardId),
          ],
          updates: {db.conjCards},
        );
      }
      await db
          .into(db.reviewLog)
          .insert(
            ReviewLogCompanion.insert(
              cardType: type.name,
              cardId: cardId,
              day: today,
              correct: correct,
              reviewedAt: DateTime.now(),
            ),
          );
    });
  }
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

final learningRepositoryProvider = Provider<LearningRepository>((ref) => LearningRepository(ref.watch(userDbProvider)));

final vocabCardsProvider = StreamProvider<List<VocabCard>>((ref) => ref.watch(learningRepositoryProvider).watchVocab());
final conjCardsProvider = StreamProvider<List<ConjCard>>((ref) => ref.watch(learningRepositoryProvider).watchConj());
final todayCountsProvider = StreamProvider.family<({int due, int fresh, int done}), CardType>(
  (ref, type) => ref.watch(learningRepositoryProvider).watchTodayCounts(type),
);
