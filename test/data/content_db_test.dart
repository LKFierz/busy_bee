import 'dart:io';

import 'package:busy_bee/data/content/content_db.dart';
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

  test('phrases and starter books', () async {
    final p = await db.randomPhrase(1000).getSingle();
    expect(await db.translationsForPhrase(p.id).get(), isNotEmpty);
    final books = await db.starterBookList().get();
    expect(books, hasLength(5));
  });
}
