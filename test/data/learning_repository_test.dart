import 'dart:io';
import 'dart:math';

import 'package:busy_bee/core/srs.dart';
import 'package:busy_bee/data/content/content_db.dart';
import 'package:busy_bee/data/user/user_db.dart';
import 'package:busy_bee/features/learning/learning_repository.dart';
import 'package:busy_bee/features/learning/today_header.dart';
import 'package:busy_bee/features/settings/settings.dart';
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

  test('practice order: random within missed, due and new cards', () {
    final plan = TodayPlan(
      missed: [for (var i = 0; i < 20; i++) i],
      due: [for (var i = 20; i < 40; i++) i],
      fresh: [for (var i = 40; i < 60; i++) i],
    );
    final order = plan.shuffled(Random(1));
    for (final (start, group) in [(0, plan.missed), (20, plan.due), (40, plan.fresh)]) {
      final part = order.sublist(start, start + 20);
      expect(part, unorderedEquals(group));
      expect(part, isNot(orderedEquals(group)));
    }
  });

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

    expect(await spanish((await repo.todaysVocab(5, newPerDay: 2)).ids), ['w6', 'w7', 'w8', 'w1', 'w2']);
    // New cards get their share first; reviews make up the rest.
    expect(await spanish((await repo.todaysVocab(3, newPerDay: 2)).ids), ['w6', 'w1', 'w2']);
    // Only so many new cards, even when there are too few reviews to fill the day.
    expect(await spanish((await repo.todaysVocab(20, newPerDay: 2)).ids), ['w6', 'w7', 'w8', 'w1', 'w2']);
    expect(await spanish((await repo.todaysVocab(20, newPerDay: 0)).ids), ['w6', 'w7', 'w8']);
    final plan = await repo.todaysVocab(20, newPerDay: 10);
    expect((plan.left, plan.due.length, plan.fresh.length, plan.freshReady), (8, 3, 5, 5));
  });

  test('a card stays new until it is answered right; missed new cards come back first', () async {
    for (final s in ['casa', 'perro', 'gato', 'sol']) {
      await repo.addCustom(s, 'x');
    }
    final ids = (await repo.todaysVocab(10, newPerDay: 2)).ids;
    expect(await spanish(ids), ['casa', 'perro']);
    await repo.recordReview(CardType.vocab, ids[0], correct: true);
    await repo.recordReview(CardType.vocab, ids[1], correct: false);
    final casa = (await repo.vocabCard(ids[0]))!;
    final perro = (await repo.vocabCard(ids[1]))!;
    expect((casa.fresh, casa.step, casa.dueDay), (false, 1, dayNumber() + 1));
    expect((perro.fresh, perro.step, perro.dueDay, perro.lapses), (true, 0, dayNumber(), 1));
    expect(await repo.answeredToday(CardType.vocab), (cards: 2, fresh: 2, right: 1));
    // Both new cards of the day are used up; perro is left until it is answered right.
    expect(await spanish((await repo.todaysVocab(10, newPerDay: 2)).ids), ['perro']);
    expect(await spanish((await repo.todaysVocab(10, newPerDay: 3)).ids), ['perro', 'gato']);

    // The next day: perro, missed yesterday, is new again and comes before gato.
    await db.delete(db.reviewLog).go();
    await (db.update(
      db.vocabCards,
    )..where((c) => c.dueDay.isNotNull())).write(VocabCardsCompanion(dueDay: Value(dayNumber())));
    expect(await spanish((await repo.todaysVocab(10, newPerDay: 1)).ids), ['casa', 'perro']);

    // A card that is no longer new counts towards the day, not the new cards.
    await repo.recordReview(CardType.vocab, ids[0], correct: false);
    expect((await repo.vocabCard(ids[0]))!.fresh, isFalse);
    expect(await repo.answeredToday(CardType.vocab), (cards: 1, fresh: 0, right: 0));
  });

  test('a missed card stays in today\'s practice until it is answered right', () async {
    for (var i = 1; i <= 4; i++) {
      await repo.addCustom('w$i', 'e$i');
    }
    await review(4, dayNumber());
    var plan = await repo.todaysVocab(3, newPerDay: 2);
    expect(await spanish(plan.ids), ['w4', 'w1', 'w2']);

    await repo.recordReview(CardType.vocab, 1, correct: false);
    plan = await repo.todaysVocab(3, newPerDay: 2);
    // w1 comes first and still counts as left; it took one of the day's cards.
    expect(
      [plan.missed, plan.due, plan.fresh],
      [
        [1],
        [4],
        [2],
      ],
    );
    expect((plan.left, plan.done), (3, 0));

    await repo.recordReview(CardType.vocab, 1, correct: false);
    await repo.recordReview(CardType.vocab, 1, correct: true);
    final w1 = (await repo.vocabCard(1))!;
    expect((w1.fresh, w1.step, w1.dueDay, w1.reviews, w1.lapses), (false, 1, dayNumber() + 1, 3, 2));
    plan = await repo.todaysVocab(3, newPerDay: 2);
    expect(plan.ids, [4, 2]);
    expect((plan.left, plan.done), (2, 1));

    // A missed card that is removed is not left any more.
    await repo.recordReview(CardType.vocab, 2, correct: false);
    await repo.deleteVocab(2);
    plan = await repo.todaysVocab(3, newPerDay: 2);
    expect(plan.ids, [4]);
  });

  test('a card shows when it comes back: a missed card today, until it is right', () async {
    await repo.addCustom('casa', 'house');
    await repo.addCustom('perro', 'dog');
    final today = dayNumber();
    Future<String> label(int id) async {
      final c = (await repo.vocabCard(id))!;
      return dueLabel(c.dueDay, today, fresh: c.fresh, lastReviewed: c.lastReviewed);
    }

    expect(await label(1), 'new');
    await repo.recordReview(CardType.vocab, 1, correct: false);
    expect(await label(1), 'today');
    await repo.recordReview(CardType.vocab, 1, correct: true);
    expect(await label(1), 'tomorrow');

    // Missed but not retried: due again, and still new for a new card.
    await repo.recordReview(CardType.vocab, 2, correct: false);
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    await (db.update(db.vocabCards)..where((c) => c.id.isIn([1, 2]))).write(
      VocabCardsCompanion(dueDay: Value(today - 1), lastReviewed: Value(yesterday)),
    );
    expect((await label(1), await label(2)), ('due', 'new'));
  });

  test('the Today box follows the answers', () async {
    await repo.addCustom('casa', 'house');
    await repo.addCustom('perro', 'dog');
    final plans = <TodayPlan>[];
    final sub = repo.watchToday(CardType.vocab, AppSettings.fromMap(const {})).listen(plans.add);
    addTearDown(sub.cancel);
    await pumpEventQueue();
    expect((plans.last.left, plans.last.done), (2, 0));

    // Only a right answer takes a card off what is left.
    await repo.recordReview(CardType.vocab, 1, correct: false);
    await pumpEventQueue();
    expect(
      [plans.last.missed, plans.last.fresh],
      [
        [1],
        [2],
      ],
    );
    expect(plans.last.left, 2);
    await repo.recordReview(CardType.vocab, 1, correct: true);
    await pumpEventQueue();
    expect((plans.last.left, plans.last.done), (1, 1));
    await repo.recordReview(CardType.vocab, 2, correct: true);
    await pumpEventQueue();
    expect((plans.last.left, plans.last.done), (0, 2));
  });

  test('daily limits: new cards first, reviews fill the rest', () {
    DailyLimits limits(int perDay, int newPerDay, int answered, int answeredNew) =>
        DailyLimits(perDay: perDay, newPerDay: newPerDay, answered: answered, answeredNew: answeredNew);
    expect((limits(20, 5, 0, 0).left, limits(20, 5, 0, 0).newLeft), (20, 5));
    expect((limits(20, 5, 12, 5).left, limits(20, 5, 12, 5).newLeft), (8, 0));
    expect(limits(20, 5, 18, 0).newLeft, 2);
    expect(limits(20, 30, 0, 0).newLeft, 20);
    expect((limits(20, 5, 25, 5).left, limits(20, 5, 25, 5).newLeft), (0, 0));
  });

  test('answers move the next review and count towards today', () async {
    await repo.addWord(1, 'casa', 'house');
    await repo.addWord(2, 'perro', 'dog');
    final ids = (await repo.todaysVocab(10, newPerDay: 10)).ids;
    await repo.recordReview(CardType.vocab, ids[0], correct: true);
    await repo.recordReview(CardType.vocab, ids[1], correct: false);
    final a = (await repo.vocabCard(ids[0]))!;
    final b = (await repo.vocabCard(ids[1]))!;
    expect((a.step, a.dueDay), (1, dayNumber() + 1));
    expect((b.step, b.dueDay, b.lapses), (0, dayNumber(), 1));
    expect(await repo.answeredToday(CardType.vocab), (cards: 2, fresh: 2, right: 1));
    // The missed card is left, even when the day is full.
    expect((await repo.todaysVocab(10, newPerDay: 10)).ids, [ids[1]]);
    expect((await repo.todaysVocab(2, newPerDay: 2)).ids, [ids[1]]);
    await repo.recordReview(CardType.vocab, ids[1], correct: true);
    expect((await repo.todaysVocab(10, newPerDay: 10)).ids, isEmpty);
  });

  test('conjugation: one card per verb', () async {
    expect(await repo.addVerb(1, 'tener'), isTrue);
    expect(await repo.addVerb(1, 'tener'), isFalse);
    await repo.addVerb(2, 'hacer');
    expect((await repo.todaysConj(10, newPerDay: 10)).ids, hasLength(2));
    expect((await repo.todaysConj(10, newPerDay: 1)).ids, hasLength(1));
    final first = (await repo.todaysConj(10, newPerDay: 10)).ids.first;
    await repo.recordReview(CardType.conj, first, correct: false);
    expect((await repo.todaysConj(10, newPerDay: 10)).missed, [first]);
  });

  test('phrases of a region that is off are kept but not practised', () async {
    final content = ContentDb(NativeDatabase(File('tools/.cache/content.db')));
    addTearDown(content.close);
    final withContent = LearningRepository(db, content: content);
    final phrase = (await content.phrasesByText('¿Habláis catalán?').get()).single;
    await repo.addPhrase(phrase.id, phrase.spanish, 'Do you speak Catalan?');
    await repo.addCustom('perro', 'dog');
    final both = AppSettings.fromMap(const {});
    final latam = both.copyWith(spain: false);
    expect((await withContent.todays(CardType.vocab, both)).ids, hasLength(2));
    expect(await spanish((await withContent.todays(CardType.vocab, latam)).ids), ['perro']);

    // Missed today, then Spain is switched off: not left for today either.
    final id = (await repo.watchVocab().first).firstWhere((c) => c.kind == 'phrase').id;
    await repo.recordReview(CardType.vocab, id, correct: false);
    expect((await withContent.todays(CardType.vocab, both)).missed, [id]);
    expect((await withContent.todays(CardType.vocab, latam)).missed, isEmpty);
    expect(await repo.watchVocab().first, hasLength(2));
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
    await repo.addVerb(1, 'tener');
    await repo.addVerb(2, 'hacer');
    final tener = (await repo.watchConj().first).firstWhere((c) => c.infinitive == 'tener');
    await repo.recordReview(CardType.conj, tener.id, correct: true);
    expect(await repo.updateConj(tener, verbId: 2, infinitive: 'hacer'), isFalse);
    expect(await repo.updateConj(tener, verbId: 3, infinitive: 'poner'), isTrue);
    final moved = (await repo.conjCard(tener.id))!;
    expect((moved.verbId, moved.infinitive, moved.step), (3, 'poner', 1));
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

    await repo.addVerb(2, 'tener');
    await repo.addVerb(1, 'hablar');
    expect((await repo.watchConj().first).map((c) => c.infinitive), ['hablar', 'tener']);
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
    final ids = (await repo.todaysVocab(10, newPerDay: 10)).ids;
    final cards = [for (final id in ids) (await repo.vocabCard(id))!];
    expect(cards.map((c) => c.spanish), ['pie', 'El buzón', 'El acantilado', 'Rocoso', 'Zarpar']);
    final rocoso = cards.firstWhere((c) => c.spanish == 'Rocoso');
    expect((rocoso.kind, rocoso.english, rocoso.source), ('custom', 'rocky; stony', 'All decks'));

    expect(await repo.importVocab([(spanish: 'Zarpar', english: 'to set sail')]), (added: 0, existing: 1));
  });
}
