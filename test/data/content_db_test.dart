import 'dart:io';

import 'package:busy_bee/data/content/content_db.dart';
import 'package:busy_bee/features/theory/theory_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs the drift queries against the database built by tools/build_db.py.
void main() {
  final file = File('tools/.cache/content.db');
  late ContentDb db;

  setUpAll(() => db = ContentDb(NativeDatabase(file)));
  tearDownAll(() => db.close());

  test('words, senses and answers', () async {
    final hablar = (await db.wordsByText('hablar').get()).single;
    final answers = await db.answersForWord(hablar.id).get();
    expect(answers.map((a) => a.answer), containsAll(['speak', 'talk']));
    expect((await db.wordsByForm('casas').get()).map((w) => w.word), contains('casa'));
    final random = await db.randomWord(1000, 3).getSingle();
    expect(random.rank, lessThanOrEqualTo(1000));
  });

  test('English to Spanish answers carry their region', () async {
    final rows = await db.wordsForAnswers(['computer']).get();
    final byWord = {for (final r in rows) r.word: r.region};
    expect(byWord['ordenador'], 1);
    expect(byWord['computadora'], 2);
  });

  test('conjugations and form lookup', () async {
    final tener = (await db.verbByInfinitive('tener').getSingle());
    expect(await db.conjugationCell(tener.id, 'preterite', 5).get(), ['tuvieron']);
    expect(await db.conjugationCell(tener.id, 'imperfect_subjunctive', 0).get(), ['tuviera', 'tuviese']);
    final hits = await db.formsLookup('tuvieron').get();
    expect(hits.first.infinitive, 'tener');
  });

  test('phrases with vosotros belong to Spain only', () async {
    Future<int> region(String s) async => (await db.phrasesByText(s).get()).single.region;
    for (final s in ['¿Habláis catalán?', 'Traed mangos.', '¿Os gustan los africanos?', 'Sed discretos.']) {
      expect(await region(s), 1, reason: s);
    }
    for (final s in ['He estado en París.', 'No tengo sed.', '¿Qué es la libertad?', 'Voy a la oficina de correos.']) {
      expect(await region(s), 3, reason: s);
    }
  });

  test('phrases and starter books', () async {
    final p = await db.randomPhrase(1000, 3).getSingle();
    expect(await db.translationsForPhrase(p.id).get(), isNotEmpty);
    final books = await db.starterBookList().get();
    expect(books, hasLength(5));
  });

  test('theory topics cover every level and their cards parse', () async {
    final topics = await db.allTopics().get();
    expect(topics.map((t) => t.level).toSet(), theoryLevels.keys.toSet());
    for (final topic in topics) {
      final rows = await db.cardsForTopic(topic.id).get();
      expect(rows, hasLength(topic.cards));
      for (final row in rows) {
        final card = TheoryCardData.fromRow(row);
        expect(card.body.split('**').length.isOdd, isTrue, reason: 'unbalanced ** in ${card.title}');
        final table = card.table;
        if (table != null) {
          for (final r in table.rows) {
            expect(r, hasLength(table.columns), reason: 'row length in ${card.title}');
          }
        }
      }
    }
  });
}
