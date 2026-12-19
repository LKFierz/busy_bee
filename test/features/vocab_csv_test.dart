import 'package:busy_bee/features/learning/vocab_csv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a header naming the languages picks the columns and is not a card', () {
    final csv = VocabCsv.parse(
      'English,Spanish\n'
      'The cliff,El acantilado\n'
      '"The corner (eye, mouth)",El rabillo\n'
      'Full,"Lleno, repleto, pleno"\n',
    );
    expect(csv.cards, [
      (spanish: 'El acantilado', english: 'The cliff'),
      (spanish: 'El rabillo', english: 'The corner (eye, mouth)'),
      (spanish: 'Lleno, repleto, pleno', english: 'Full'),
    ]);
    expect(csv.incomplete, 0);
  });

  test('headers in other languages and with more columns', () {
    final csv = VocabCsv.parse('Español;Notiz;Englisch\nla casa;fem.;the house\n');
    expect(csv.cards, [(spanish: 'la casa', english: 'the house')]);
  });

  test('without a header the more Spanish-looking column is the Spanish one', () {
    const text =
        'The cliff,El acantilado\n'
        'The mailbox,El buzón\n'
        'Rocky,Rocoso\n';
    final csv = VocabCsv.parse(text);
    expect(csv.cards.first, (spanish: 'El acantilado', english: 'The cliff'));
    expect(csv.cards, hasLength(3));
    expect(csv.swapped().cards.first, (spanish: 'The cliff', english: 'El acantilado'));

    final spanishFirst = VocabCsv.parse('el buzón,the mailbox\ncantar,to sing\n');
    expect(spanishFirst.cards.first, (spanish: 'el buzón', english: 'the mailbox'));
  });

  test('a first card that only names a language is still a card', () {
    final csv = VocabCsv.parse('Español,Spanish\nInglés,English\n');
    expect(csv.cards.map((c) => c.spanish), ['Español', 'Inglés']);
  });

  test('generic headers and # lines are skipped', () {
    final csv = VocabCsv.parse('#separator:tab\n#html:false\nFront\tBack\nel buzón\tthe mailbox\n');
    expect(csv.cards, [(spanish: 'el buzón', english: 'the mailbox')]);
  });

  test('rows with the same Spanish become one card; incomplete rows are counted', () {
    final csv = VocabCsv.parse(
      'English,Spanish\n'
      'To burst out,Estallar\n'
      'To catch someone,Coger a alguien\n'
      'To burst / explode,estallar\n'
      'To burst out,Estallar\n'
      ',Sin inglés\n'
      'No Spanish,\n'
      '\n'
      '"  Spread \n  over lines ",  Pie  \n',
    );
    expect(csv.cards, [
      (spanish: 'Estallar', english: 'To burst out; To burst / explode'),
      (spanish: 'Coger a alguien', english: 'To catch someone'),
      (spanish: 'Pie', english: 'Spread over lines'),
    ]);
    expect(csv.incomplete, 2);
  });

  test('an empty file has no cards', () {
    expect(VocabCsv.parse('').cards, isEmpty);
    expect(VocabCsv.parse('English,Spanish\n').cards, isEmpty);
  });
}
