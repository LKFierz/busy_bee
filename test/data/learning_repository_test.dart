import 'package:busy_bee/core/srs.dart';
import 'package:busy_bee/core/tenses.dart';
import 'package:busy_bee/data/user/user_db.dart';
import 'package:busy_bee/features/learning/learning_repository.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late UserDb db;
  late LearningRepository repo;

  setUp(() {
    db = UserDb(NativeDatabase.memory());
    repo = LearningRepository(db);
  });
  tearDown(() => db.close());

  /// Makes card [id] one that was answered right before, due on [dueDay].
  Future<void> review(int id, int dueDay) => (db.update(
    db.vocabCards,
  )..where((c) => c.id.equals(id))).write(VocabCardsCompanion(fresh: const Value(false), dueDay: Value(dueDay)));

  Future<List<String>> spanish(List<int> ids) async => [for (final id in ids) (await repo.vocabCard(id))!.spanish];

  test('daily list: due reviews first, then new cards up to their own amount', () async {
    for (var i = 1; i <= 9; i++) {
      await repo.addCustom('w$i', 'e$i');
    }
    final today = dayNumber();
    // w1–w5 are new. w6 is overdue, w7 and w8 are due today, w9 tomorrow.
    await review(6, today - 2);
    await review(8, today);
    await review(7, today);
    await review(9, today + 1);

    expect(await spanish(await repo.todaysVocab(5, newPerDay: 2)), ['w6', 'w7', 'w8', 'w1', 'w2']);
    // New cards get their share first; reviews make up the rest.
    expect(await spanish(await repo.todaysVocab(3, newPerDay: 2)), ['w6', 'w1', 'w2']);
    // Only so many new cards, even when there are too few reviews to fill the day.
    expect(await spanish(await repo.todaysVocab(20, newPerDay: 2)), ['w6', 'w7', 'w8', 'w1', 'w2']);
    expect(await spanish(await repo.todaysVocab(20, newPerDay: 0)), ['w6', 'w7', 'w8']);
    expect(await repo.todaysVocab(20, newPerDay: 10), hasLength(8));
  });

  test('a card stays new until it is answered right; missed new cards come back first', () async {
    for (final s in ['casa', 'perro', 'gato', 'sol']) {
      await repo.addCustom(s, 'x');
    }
    final ids = await repo.todaysVocab(10, newPerDay: 2);
    expect(await spanish(ids), ['casa', 'perro']);
    await repo.recordReview(CardType.vocab, ids[0], correct: true);
    await repo.recordReview(CardType.vocab, ids[1], correct: false);
    final casa = (await repo.vocabCard(ids[0]))!;
    final perro = (await repo.vocabCard(ids[1]))!;
    expect((casa.fresh, casa.step, casa.dueDay), (false, 1, dayNumber() + 1));
    expect((perro.fresh, perro.step, perro.dueDay, perro.lapses), (true, 0, dayNumber() + 1, 1));
    expect(await repo.doneToday(CardType.vocab), (cards: 2, fresh: 2));
    // Both new cards of the day are used up.
    expect(await repo.todaysVocab(10, newPerDay: 2), isEmpty);
    expect(await spanish(await repo.todaysVocab(10, newPerDay: 3)), ['gato']);

    // The next day: perro, missed yesterday, is new again and comes before gato.
    await db.delete(db.reviewLog).go();
    await (db.update(
      db.vocabCards,
    )..where((c) => c.dueDay.isNotNull())).write(VocabCardsCompanion(dueDay: Value(dayNumber())));
    expect(await spanish(await repo.todaysVocab(10, newPerDay: 1)), ['casa', 'perro']);

    // A card that is no longer new counts towards the day, not the new cards.
    await repo.recordReview(CardType.vocab, ids[0], correct: false);
    expect((await repo.vocabCard(ids[0]))!.fresh, isFalse);
    expect(await repo.doneToday(CardType.vocab), (cards: 1, fresh: 0));
  });

  test('the Today counts match the daily list', () async {
    for (var i = 1; i <= 4; i++) {
      await repo.addCustom('w$i', 'e$i');
    }
    await review(4, dayNumber());
    await repo.recordReview(CardType.vocab, 1, correct: false);
    final counts = await repo.watchTodayCounts(CardType.vocab).first;
    // w1 was missed today (back tomorrow); w2 and w3 are new; w4 is due.
    expect(counts, (due: 1, fresh: 2, done: (cards: 1, fresh: 1)));
    final limits = DailyLimits(perDay: 10, newPerDay: 2, done: counts.done);
    expect(limits.take(fresh: counts.fresh, due: counts.due), 2);
    expect(await spanish(await repo.todaysVocab(10, newPerDay: 2)), ['w4', 'w2']);
  });

  test('daily limits: new cards first, reviews fill the rest', () {
    DailyLimits limits(int perDay, int newPerDay, int done, int freshDone) =>
        DailyLimits(perDay: perDay, newPerDay: newPerDay, done: (cards: done, fresh: freshDone));
    expect(limits(20, 5, 0, 0).take(fresh: 100, due: 100), 20);
    expect(limits(20, 5, 0, 0).take(fresh: 100, due: 3), 8);
    expect(limits(20, 5, 0, 0).take(fresh: 2, due: 100), 20);
    expect(limits(20, 5, 12, 5).take(fresh: 100, due: 100), 8);
    expect(limits(20, 5, 12, 5).take(fresh: 100, due: 0), 0);
    expect(limits(20, 5, 18, 0).newLeft, 2);
    expect(limits(20, 30, 0, 0).newLeft, 20);
    expect(limits(20, 5, 25, 5).left, 0);
  });

  test('answers move the next review and count towards today', () async {
    await repo.addWord(1, 'casa', 'house');
    await repo.addWord(2, 'perro', 'dog');
    final ids = await repo.todaysVocab(10, newPerDay: 10);
    await repo.recordReview(CardType.vocab, ids[0], correct: true);
    await repo.recordReview(CardType.vocab, ids[1], correct: false);
    final a = (await repo.vocabCard(ids[0]))!;
    final b = (await repo.vocabCard(ids[1]))!;
    expect((a.step, a.dueDay), (1, dayNumber() + 1));
    expect((b.step, b.dueDay, b.lapses), (0, dayNumber() + 1, 1));
    expect(await repo.doneToday(CardType.vocab), (cards: 2, fresh: 2));
    expect(await repo.todaysVocab(10, newPerDay: 10), isEmpty);
    expect(await repo.todaysVocab(2, newPerDay: 2), isEmpty);
  });

  test('conjugation cards are unique per verb and tense, filtered by enabled tenses', () async {
    expect(await repo.addConjugation(1, 'tener', Tense.preterite), isTrue);
    expect(await repo.addConjugation(1, 'tener', Tense.preterite), isFalse);
    await repo.addConjugation(1, 'tener', Tense.imperfectSubjunctive);
    expect(await repo.todaysConj(10, {Tense.preterite}, newPerDay: 10), hasLength(1));
    expect(await repo.todaysConj(10, Tense.values.toSet(), newPerDay: 10), hasLength(2));
    expect(await repo.todaysConj(10, Tense.values.toSet(), newPerDay: 1), hasLength(1));
  });

  test('editing a dictionary card: the sentence keeps it, new answers make it your own', () async {
    await repo.addWord(7, 'casa', 'house; home', context: 'Mi casa es grande.');
    final id = (await repo.watchVocab().first).single.id;
    await repo.recordReview(CardType.vocab, id, correct: true);
    var card = (await repo.vocabCard(id))!;

    expect(await repo.updateVocab(card, spanish: 'casa', english: 'house;home ', context: null), isTrue);
    card = (await repo.vocabCard(id))!;
    expect((card.kind, card.context), ('word', null));

    expect(await repo.updateVocab(card, spanish: 'casa', english: 'house; dwelling;', context: 'x'), isTrue);
    card = (await repo.vocabCard(id))!;
    expect((card.kind, card.english, card.wordId, card.step), ('custom', 'house; dwelling', 7, 1));
    // Still counts as having the dictionary word.
    expect(await repo.addWord(7, 'casa', 'house'), isFalse);
  });

  test('an edited card cannot take the Spanish of another card', () async {
    await repo.addCustom('perro', 'dog');
    await repo.addCustom('gato ', 'cat');
    final gato = (await repo.watchVocab().first).firstWhere((c) => c.spanish.startsWith('gato'));
    expect(await repo.updateVocab(gato, spanish: 'perro', english: 'cat'), isFalse);
    expect(await repo.updateVocab(gato, spanish: 'gato', english: 'cat ; tomcat'), isTrue);
    expect((await repo.vocabCard(gato.id))!.english, 'cat; tomcat');
  });

  test('editing a conjugation card keeps progress and refuses duplicates', () async {
    await repo.addConjugation(1, 'tener', Tense.preterite);
    await repo.addConjugation(1, 'tener', Tense.present);
    final cards = await repo.watchConj().first;
    final preterite = cards.firstWhere((c) => c.tense == Tense.preterite.id);
    await repo.recordReview(CardType.conj, preterite.id, correct: true);
    expect(await repo.updateConj(preterite, verbId: 1, infinitive: 'tener', tense: Tense.present), isFalse);
    expect(await repo.updateConj(preterite, verbId: 2, infinitive: 'hacer', tense: Tense.present), isTrue);
    final moved = (await repo.conjCard(preterite.id))!;
    expect((moved.infinitive, moved.tense, moved.step), ('hacer', Tense.present.id, 1));
  });

  test('card lists are alphabetical, not newest first', () async {
    for (final s in ['perro', 'Árbol', 'casa', '¿Qué tal?', 'año', 'anzuelo']) {
      await repo.addCustom(s, 'x');
    }
    expect((await repo.watchVocab().first).map((c) => c.spanish), [
      'anzuelo',
      'año',
      'Árbol',
      'casa',
      'perro',
      '¿Qué tal?',
    ]);

    await repo.addConjugation(2, 'tener', Tense.preterite);
    await repo.addConjugation(1, 'hablar', Tense.future);
    await repo.addConjugation(2, 'tener', Tense.present);
    expect((await repo.watchConj().first).map((c) => (c.infinitive, c.tense)), [
      ('hablar', Tense.future.id),
      ('tener', Tense.present.id),
      ('tener', Tense.preterite.id),
    ]);
  });

  test('import: cards you already have are left out, new ones are practised in file order', () async {
    await repo.addWord(7, 'pie', 'foot');
    await repo.addCustom('El buzón', 'the mailbox');
    final result = await repo.importVocab([
      (spanish: 'El acantilado', english: 'the cliff'),
      (spanish: 'el pie', english: 'the foot'),
      (spanish: 'Rocoso', english: ' rocky ;stony'),
      (spanish: 'el buzón', english: 'mailbox'),
      (spanish: 'Zarpar', english: 'to set sail'),
      (spanish: 'rocoso', english: 'rocky'),
    ], source: 'All decks');
    expect(result, (added: 3, existing: 3));
    final ids = await repo.todaysVocab(10, newPerDay: 10);
    final cards = [for (final id in ids) (await repo.vocabCard(id))!];
    expect(cards.map((c) => c.spanish), ['pie', 'El buzón', 'El acantilado', 'Rocoso', 'Zarpar']);
    final rocoso = cards.firstWhere((c) => c.spanish == 'Rocoso');
    expect((rocoso.kind, rocoso.english, rocoso.source), ('custom', 'rocky; stony', 'All decks'));

    expect(await repo.importVocab([(spanish: 'Zarpar', english: 'to set sail')]), (added: 0, existing: 1));
  });
}
