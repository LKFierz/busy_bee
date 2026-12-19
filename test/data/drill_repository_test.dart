import 'dart:io';
import 'dart:math';

import 'package:busy_bee/core/answer_checker.dart';
import 'package:busy_bee/core/tenses.dart';
import 'package:busy_bee/data/content/content_db.dart';
import 'package:busy_bee/features/drill/drill_repository.dart';
import 'package:busy_bee/features/settings/settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ContentDb db;
  late DrillRepository repo;
  const both = AppSettings(tenses: {Tense.present});

  setUpAll(() {
    db = ContentDb(NativeDatabase(File('tools/.cache/content.db')));
    repo = DrillRepository(db, random: Random(1));
  });
  tearDownAll(() => db.close());

  Future<Word> word(String w) async => (await db.wordsByText(w).get()).single;

  test('Spanish → English accepts any meaning', () async {
    final item = (await repo.wordItem(await word('hablar'), Direction.esToEn, both))!;
    final r = AnswerChecker.check(input: 'to talk', accepted: item.accepted, language: item.answerLanguage);
    expect(r.verdict, Verdict.correct);
  });

  test('English → Spanish: Latin American words count only when Latin America is on', () async {
    final w = await word('computadora');
    final on = (await repo.wordItem(w, Direction.enToEs, both))!;
    expect(on.prompt, 'computer');
    expect(on.accepted, containsAll(['computadora', 'ordenador']));

    final spainOnly = both.copyWith(latam: false);
    final ordenador = (await repo.wordItem(await word('ordenador'), Direction.enToEs, spainOnly))!;
    expect(ordenador.accepted, contains('ordenador'));
    expect(ordenador.accepted, isNot(contains('computadora')));
    expect(ordenador.otherRegion, contains('computadora'));
    final r = AnswerChecker.check(
      input: 'computadora',
      accepted: ordenador.accepted,
      otherRegion: ordenador.otherRegion,
      language: AnswerLanguage.spanish,
    );
    expect(r.verdict, Verdict.otherRegion);
  });

  test('random vocab and phrases', () async {
    for (var i = 0; i < 30; i++) {
      final item = await repo.randomVocab(both);
      expect(item.accepted, isNotEmpty, reason: item.prompt);
    }
  });

  test('compound tenses are built from haber + participle', () async {
    final hablar = await db.verbByInfinitive('hablar').getSingle();
    expect(await repo.forms(hablar, Tense.presentPerfect, Person.ellos), ['han hablado']);
    expect(await repo.forms(hablar, Tense.pluperfectSubjunctive, Person.yo), ['hubiera hablado', 'hubiese hablado']);
    expect(await repo.forms(hablar, Tense.imperativeNegative, Person.tu), ['hables']);
  });

  test('vosotros only when Spain is on', () async {
    final s = AppSettings(spain: false, latam: true, tenses: Tense.values.toSet());
    for (var i = 0; i < 40; i++) {
      final item = (await repo.randomConjugation(s))!;
      expect(item.promptDetail, isNot(startsWith('vosotros')));
      expect(item.tenseRow.map((r) => r.$1), isNot(contains('vosotros')));
    }
  });

  test('own cards accept alternatives written with / and answers without notes in parentheses', () {
    expect(answerVariants('Sombría / lóbrega'), ['Sombría / lóbrega', 'Sombría', 'lóbrega']);
    expect(answerVariants('Cambiar(se) de rumbo'), ['Cambiar(se) de rumbo', 'Cambiar de rumbo']);
    expect(answerVariants('el pie'), ['el pie']);

    CheckResult check(Direction dir, String input) {
      final item = repo.customItem(spanish: 'Sombría / lóbrega', answers: 'Gloomy / dark; The temple (head)', dir: dir);
      return AnswerChecker.check(input: input, accepted: item.accepted, language: item.answerLanguage);
    }

    expect(check(Direction.enToEs, 'lóbrega').verdict, Verdict.correct);
    expect(check(Direction.enToEs, 'sombria').verdict, Verdict.accent);
    expect(check(Direction.enToEs, 'sombría / lóbrega').verdict, Verdict.correct);
    expect(check(Direction.esToEn, 'dark').verdict, Verdict.correct);
    expect(check(Direction.esToEn, 'the temple').verdict, Verdict.correct);
    expect(check(Direction.esToEn, 'temple (head)').verdict, Verdict.correct);
    expect(check(Direction.esToEn, 'head').verdict, Verdict.wrong);
  });
}
