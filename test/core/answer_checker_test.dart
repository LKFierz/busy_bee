import 'package:busy_bee/core/answer_checker.dart';
import 'package:busy_bee/core/normalize.dart';
import 'package:busy_bee/core/srs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeEnglish (must match tools/build_db.py norm_en)', () {
    // Expected values produced by the Python implementation.
    final cases = {
      'To Speak': 'speak',
      'the house': 'house',
      "Don't worry!": 'do not worry',
      'I’m tired.': 'i am tired',
      'café': 'cafe',
      'a': 'a',
      'to the': 'the',
      "o'clock": 'oclock',
      'car, automobile': 'car automobile',
    };
    cases.forEach((input, expected) {
      test(input, () => expect(normalizeEnglish(input), expected));
    });
  });

  group('normalizeSpanish', () {
    test('drops punctuation, case and leading article', () {
      expect(normalizeSpanish('¿La Casa?'), 'casa');
      expect(normalizeSpanish('el'), 'el');
      expect(normalizeSpanish('¡Buenos  días!'), 'buenos días');
    });
  });

  test('compareSpanish: alphabetical, ignoring case, accents and leading ¿ ¡; ñ after n', () {
    final words = ['ñu', 'Zapato', 'año', '¿Qué tal?', 'árbol', 'anzuelo', 'ano', 'casa', 'Casa', 'que'];
    expect(words..sort(compareSpanish), [
      'ano',
      'anzuelo',
      'año',
      'árbol',
      'Casa',
      'casa',
      'ñu',
      'que',
      '¿Qué tal?',
      'Zapato',
    ]);
  });

  group('AnswerChecker', () {
    CheckResult es(String input, List<String> accepted, {List<String> other = const []}) =>
        AnswerChecker.check(input: input, accepted: accepted, language: AnswerLanguage.spanish, otherRegion: other);
    CheckResult en(String input, List<String> accepted) =>
        AnswerChecker.check(input: input, accepted: accepted, language: AnswerLanguage.english);

    test('exact answers, ignoring case, punctuation and articles', () {
      expect(es('El coche.', ['coche']).verdict, Verdict.correct);
      expect(en('to speak', ['speak', 'talk']).verdict, Verdict.correct);
      expect(en('A car', ['car']).verdict, Verdict.correct);
    });

    test('missing accent is accepted with a hint', () {
      final r = es('esta', ['está']);
      expect(r.verdict, Verdict.accent);
      expect(r.accepted, isTrue);
      expect(r.closest, 'está');
      expect(es('ano', ['año']).verdict, Verdict.accent);
    });

    test('one or two letters off is a typo', () {
      expect(es('coce', ['coche']).verdict, Verdict.typo);
      expect(es('hablarom', ['hablaron']).verdict, Verdict.typo);
      expect(es('habalron', ['hablaron']).verdict, Verdict.typo); // swapped letters
      expect(en('hosue', ['house']).verdict, Verdict.typo);
      expect(es('xyz', ['casa']).verdict, Verdict.wrong);
      // Short words allow only one letter.
      expect(es('sol', ['sal']).verdict, Verdict.typo);
      expect(es('mar', ['sal']).verdict, Verdict.wrong);
    });

    test('word from a switched-off region gets another try', () {
      final r = es('carro', ['coche', 'auto'], other: ['carro']);
      expect(r.verdict, Verdict.otherRegion);
      expect(r.canRetry, isTrue);
    });

    test('conjugation answers may include the subject pronoun', () {
      final r = AnswerChecker.check(
        input: 'Yo hablo',
        accepted: ['hablo'],
        language: AnswerLanguage.spanish,
        dropLeading: AnswerChecker.conjugationLeading,
      );
      expect(r.verdict, Verdict.correct);
    });

    test('sentences with contractions', () {
      expect(en("We don't have much time", ["We don't have much time."]).verdict, Verdict.correct);
      expect(en('We do not have much time', ["We don't have much time."]).verdict, Verdict.correct);
    });
  });

  group('Srs', () {
    test('intervals grow 1, 3, 7, 16, 35, then ×2.2', () {
      expect([for (var s = 1; s <= 7; s++) Srs.intervalForStep(s)], [1, 3, 7, 16, 35, 77, 169]);
    });

    test('right answer moves the card out, wrong answer resets it', () {
      var r = Srs.schedule(step: 0, correct: true, today: 100);
      expect(r, (step: 1, dueDay: 101));
      r = Srs.schedule(step: r.step, correct: true, today: 101);
      expect(r, (step: 2, dueDay: 104));
      r = Srs.schedule(step: 4, correct: false, today: 200);
      // Due again the same day, until it is answered right.
      expect(r, (step: 0, dueDay: 200));
    });

    test('dayNumber is a local calendar day', () {
      expect(dayNumber(DateTime(1970, 1, 2, 23, 59)), 1);
      expect(dateOfDay(dayNumber(DateTime(2026, 12, 18, 8))), DateTime(2026, 12, 18));
    });
  });
}
