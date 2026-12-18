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
}
