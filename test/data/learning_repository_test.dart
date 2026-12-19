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

  test('daily list: due cards first, then new ones, up to the daily amount', () async {
    for (var i = 1; i <= 5; i++) {
      await repo.addWord(i, 'w$i', 'e$i');
    }
    final today = dayNumber();
    // Card 4 is overdue, card 5 due today, card 3 due tomorrow.
    await (db.update(
      db.vocabCards,
    )..where((c) => c.wordId.equals(4))).write(VocabCardsCompanion(dueDay: Value(today - 2)));
    await (db.update(db.vocabCards)..where((c) => c.wordId.equals(5))).write(VocabCardsCompanion(dueDay: Value(today)));
    await (db.update(
      db.vocabCards,
    )..where((c) => c.wordId.equals(3))).write(VocabCardsCompanion(dueDay: Value(today + 1)));
    final ids = await repo.todaysVocab(3);
    final words = [for (final id in ids) (await repo.vocabCard(id))!.wordId];
    expect(words, [4, 5, 1]);
  });

  test('answers move the next review and count towards today', () async {
    await repo.addWord(1, 'casa', 'house');
    await repo.addWord(2, 'perro', 'dog');
    final ids = await repo.todaysVocab(10);
    await repo.recordReview(CardType.vocab, ids[0], correct: true);
    await repo.recordReview(CardType.vocab, ids[1], correct: false);
    final a = (await repo.vocabCard(ids[0]))!;
    final b = (await repo.vocabCard(ids[1]))!;
    expect((a.step, a.dueDay), (1, dayNumber() + 1));
    expect((b.step, b.dueDay, b.lapses), (0, dayNumber() + 1, 1));
    expect(await repo.reviewedToday(CardType.vocab), 2);
    expect(await repo.todaysVocab(10), isEmpty);
    expect(await repo.todaysVocab(2), isEmpty);
  });

  test('conjugation cards are unique per verb and tense, filtered by enabled tenses', () async {
    expect(await repo.addConjugation(1, 'tener', Tense.preterite), isTrue);
    expect(await repo.addConjugation(1, 'tener', Tense.preterite), isFalse);
    await repo.addConjugation(1, 'tener', Tense.imperfectSubjunctive);
    expect(await repo.todaysConj(10, {Tense.preterite}), hasLength(1));
    expect(await repo.todaysConj(10, Tense.values.toSet()), hasLength(2));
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
    final ids = await repo.todaysVocab(10);
    final cards = [for (final id in ids) (await repo.vocabCard(id))!];
    expect(cards.map((c) => c.spanish), ['pie', 'El buzón', 'El acantilado', 'Rocoso', 'Zarpar']);
    final rocoso = cards.firstWhere((c) => c.spanish == 'Rocoso');
    expect((rocoso.kind, rocoso.english, rocoso.source), ('custom', 'rocky; stony', 'All decks'));

    expect(await repo.importVocab([(spanish: 'Zarpar', english: 'to set sail')]), (added: 0, existing: 1));
  });
}
