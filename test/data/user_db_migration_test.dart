import 'package:busy_bee/core/srs.dart';
import 'package:busy_bee/data/user/user_db.dart';
import 'package:busy_bee/features/learning/learning_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// The user database as version 1 created it (before the new-card flag).
const _version1 = [
  'CREATE TABLE "settings" ("name" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("name"))',
  'CREATE TABLE "vocab_cards" ("step" INTEGER NOT NULL DEFAULT 0, "due_day" INTEGER NULL, '
      '"reviews" INTEGER NOT NULL DEFAULT 0, "lapses" INTEGER NOT NULL DEFAULT 0, "last_reviewed" INTEGER NULL, '
      '"created_at" INTEGER NOT NULL, "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "kind" TEXT NOT NULL, '
      '"word_id" INTEGER NULL, "phrase_id" INTEGER NULL, "spanish" TEXT NOT NULL, "english" TEXT NOT NULL, '
      '"context" TEXT NULL, "source" TEXT NULL)',
  'CREATE TABLE "conj_cards" ("step" INTEGER NOT NULL DEFAULT 0, "due_day" INTEGER NULL, '
      '"reviews" INTEGER NOT NULL DEFAULT 0, "lapses" INTEGER NOT NULL DEFAULT 0, "last_reviewed" INTEGER NULL, '
      '"created_at" INTEGER NOT NULL, "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"verb_id" INTEGER NOT NULL, "infinitive" TEXT NOT NULL, "tense" TEXT NOT NULL, "source" TEXT NULL)',
  'CREATE TABLE "review_log" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "card_type" TEXT NOT NULL, '
      '"card_id" INTEGER NOT NULL, "day" INTEGER NOT NULL, "correct" INTEGER NOT NULL CHECK ("correct" IN (0, 1)), '
      '"reviewed_at" INTEGER NOT NULL)',
  'CREATE TABLE "books" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "title" TEXT NOT NULL, '
      '"author" TEXT NULL, "format" TEXT NOT NULL, "file_name" TEXT NOT NULL, '
      '"position" INTEGER NOT NULL DEFAULT 0, "progress" REAL NOT NULL DEFAULT 0.0, "starter_id" INTEGER NULL, '
      '"added_at" INTEGER NOT NULL, "last_opened_at" INTEGER NULL)',
  'CREATE TABLE "note_tabs" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "title" TEXT NOT NULL, '
      '"body" TEXT NOT NULL DEFAULT \'\', "ord" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL)',
  'CREATE UNIQUE INDEX conj_cards_verb_tense ON conj_cards (verb_id, tense)',
  'PRAGMA user_version = 1',
];

void main() {
  test('upgrading from version 1 makes every card a new card, progress kept', () async {
    final db = UserDb(
      NativeDatabase.memory(
        setup: (raw) {
          for (final sql in [
            ..._version1,
            "INSERT INTO vocab_cards (step, due_day, reviews, created_at, kind, spanish, english) VALUES "
                "(0, NULL, 0, 0, 'custom', 'casa', 'house'), (3, 30000, 4, 0, 'custom', 'perro', 'dog')",
            "INSERT INTO conj_cards (step, due_day, reviews, created_at, verb_id, infinitive, tense) VALUES "
                "(1, 30000, 1, 0, 1, 'tener', 'preterite')",
            "INSERT INTO review_log (card_type, card_id, day, correct, reviewed_at) VALUES ('vocab', 2, 29990, 1, 0)",
          ]) {
            raw.execute(sql);
          }
        },
      ),
    );
    addTearDown(db.close);

    final vocab = await db.select(db.vocabCards).get();
    expect(vocab.map((c) => (c.spanish, c.fresh, c.step, c.dueDay, c.reviews)), [
      ('casa', true, 0, null, 0),
      ('perro', true, 3, 30000, 4),
    ]);
    final conj = await db.select(db.conjCards).getSingle();
    expect((conj.fresh, conj.step), (true, 1));
    expect((await db.select(db.reviewLog).getSingle()).wasFresh, isFalse);

    // The upgraded database works as usual: an answer clears the flag.
    final repo = LearningRepository(db);
    await repo.recordReview(CardType.vocab, vocab[1].id, correct: true);
    final perro = (await repo.vocabCard(vocab[1].id))!;
    expect((perro.fresh, perro.step), (false, 4));
    expect(await repo.addCustom('gato', 'cat'), isTrue);
    expect((await db.select(db.vocabCards).get()).last.fresh, isTrue);
  });

  test('upgrading merges the cards of a verb into one, with the weakest progress', () async {
    final db = UserDb(
      NativeDatabase.memory(
        setup: (raw) {
          for (final sql in [
            ..._version1,
            // Version 2: the new-card flag.
            'ALTER TABLE vocab_cards ADD COLUMN "fresh" INTEGER NOT NULL DEFAULT 1 CHECK ("fresh" IN (0, 1))',
            'ALTER TABLE conj_cards ADD COLUMN "fresh" INTEGER NOT NULL DEFAULT 1 CHECK ("fresh" IN (0, 1))',
            'ALTER TABLE review_log ADD COLUMN "was_fresh" INTEGER NOT NULL DEFAULT 0 CHECK ("was_fresh" IN (0, 1))',
            'PRAGMA user_version = 2',
            'INSERT INTO conj_cards (id, step, due_day, reviews, lapses, last_reviewed, created_at, verb_id, '
                "infinitive, tense, fresh) VALUES (1, 3, 30000, 4, 1, 500, 20, 7, 'comer', 'present', 0), "
                "(2, 1, 29000, 2, 1, 900, 10, 7, 'comer', 'preterite', 0), "
                "(3, 0, NULL, 0, 0, NULL, 30, 8, 'tener', 'present', 1), "
                "(4, 0, NULL, 0, 0, NULL, 30, 8, 'tener', 'future', 1), "
                "(5, 2, 90000, 2, 0, 500, 30, 9, 'hacer', 'present', 0), "
                "(6, 0, NULL, 0, 0, NULL, 30, 9, 'hacer', 'future', 1), "
                "(7, 2, 30000, 2, 0, 500, 30, 10, 'ir', 'present', 0)",
            "INSERT INTO review_log (card_type, card_id, day, correct, reviewed_at) VALUES ('conj', 2, 29990, 1, 0), "
                "('vocab', 2, 29990, 1, 0), ('conj', 7, 29990, 1, 0)",
          ]) {
            raw.execute(sql);
          }
        },
      ),
    );
    addTearDown(db.close);
    final cards = await db.select(db.conjCards).get();
    expect(cards.map((c) => (c.id, c.infinitive, c.step, c.dueDay, c.reviews, c.lapses, c.fresh)), [
      (1, 'comer', 1, 29000, 6, 2, false),
      (3, 'tener', 0, null, 0, 0, true),
      // One of the two was never practised, so the verb is due today.
      (5, 'hacer', 0, dayNumber(), 2, 0, false),
      (7, 'ir', 2, 30000, 2, 0, false),
    ]);
    final log = await db.select(db.reviewLog).get();
    expect(log.map((r) => (r.cardType, r.cardId)), [('conj', 1), ('vocab', 2), ('conj', 7)]);
    final repo = LearningRepository(db);
    expect(await repo.addVerb(7, 'comer'), isFalse);
    expect(await repo.addVerb(11, 'ver'), isTrue);
    // The database itself refuses a second card for a verb.
    await expectLater(
      db.customStatement("INSERT INTO conj_cards (verb_id, infinitive, created_at) VALUES (7, 'comer', 0)"),
      throwsA(anything),
    );
  });
}
