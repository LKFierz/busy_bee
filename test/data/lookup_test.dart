import 'dart:io';

import 'package:busy_bee/core/tenses.dart';
import 'package:busy_bee/data/content/content_db.dart';
import 'package:busy_bee/data/content/lookup.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Selection lookups against the database built by tools/build_db.py.
void main() {
  final file = File('tools/.cache/content.db');
  late ContentDb db;

  setUpAll(() => db = ContentDb(NativeDatabase(file)));
  tearDownAll(() => db.close());

  Future<String?> verb(String text) async => (await findVerb(db, text))?.toString();

  test('cleanSelection strips punctuation and case', () {
    expect(cleanSelection(' ¿Dónde\n estás? '), 'dónde estás');
    expect(cleanSelection('«Casa»,'), 'casa');
  });

  test('words: lemma, inflected form, article, accents kept', () async {
    expect((await findWord(db, 'Canción'))?.word, 'canción');
    expect((await findWord(db, 'casas.'))?.word, 'casa');
    expect((await findWord(db, 'la ciudad'))?.word, 'ciudad');
    expect((await findWord(db, 'levantarse'))?.word, isNotNull);
    expect(await findWord(db, 'xyzzy'), isNull);
  });

  test('expressions: as written, plural, with a conjugated verb', () async {
    Future<String?> find(String text) async => (await findWord(db, text))?.word;
    for (final e in ['todo aquello', 'desde luego', 'hasta entonces', 'sin embargo', 'lo siento']) {
      expect(await find(e), e);
    }
    expect(await find('¡Desde luego!'), 'desde luego');
    expect(await find('fines de semana'), 'fin de semana');
    expect(await find('la echo de menos'), 'echar de menos');
    expect(await find('me doy cuenta'), 'darse cuenta');
    expect(await find('no me había dado cuenta'), 'darse cuenta');
    expect(await find('dándose cuenta'), 'darse cuenta');
    expect(await find('fuimos de compras'), 'ir de compras');
    expect(await find('tuvieron que'), 'tener que');
    // Not the slang meaning of "la vida".
    expect(await find('la vida'), 'vida');
    expect(await find('perro come verde'), isNull);
  });

  test('expressions by English', () async {
    Future<List<String>> words(String text) async => [for (final w in await findWordsByEnglish(db, text, 3)) w.word];
    expect(await words('of course'), containsAll(['desde luego', 'por supuesto']));
    expect(await words('until then'), contains('hasta entonces'));
    expect(await words('all that'), contains('todo aquello'));
  });

  test('words by English: likeliest first, articles, plurals, regions', () async {
    Future<List<String>> words(String text, [int regions = 3]) async => [
      for (final w in await findWordsByEnglish(db, text, regions)) w.word,
    ];
    expect((await words('house')).first, 'casa');
    expect((await words('The House ')).first, 'casa');
    expect((await words('to speak')).first, 'hablar');
    expect((await words('hello')).first, 'hola');
    expect((await words('dog')).first, 'perro');
    expect(await words('cars'), containsAll(['coche', 'auto']));
    expect((await words('cities')).first, 'ciudad');
    expect((await words('xyzzy; house')).first, 'casa');
    expect(await words('computer', 1), allOf(contains('ordenador'), isNot(contains('computadora'))));
    expect(await words('light'), hasLength(6));
    expect(await words('xyzzy'), isEmpty);
    expect(await words(' ; '), isEmpty);
  });

  test('simple verb forms', () async {
    expect(await verb('tuvieron'), 'tener preterite ellos');
    expect(await verb('hablaba'), startsWith('hablar imperfect'));
    expect(await verb('hable'), startsWith('hablar present_subjunctive'));
    expect(await verb('no hables'), 'hablar imperative_negative tu');
    expect(await verb('comer'), 'comer present');
    expect(await verb('visto'), 'ver present_perfect');
  });

  test('compound tenses', () async {
    expect(await verb('había visto'), 'ver pluperfect');
    expect(await verb('he hablado'), 'hablar present_perfect');
    expect(await verb('hubiera dicho'), 'decir pluperfect_subjunctive');
    expect(await verb('se lo habían dado'), 'dar pluperfect');
  });

  test('attached pronouns', () async {
    expect(await verb('dámelo'), startsWith('dar '));
    expect(await verb('diciéndole'), 'decir present');
    expect(await verb('levantarse'), 'levantar present');
    expect((await findVerb(db, 'sentaos'))?.tense, Tense.imperative);
  });

  test('not verbs', () async {
    expect(await verb('la casa grande'), isNull);
    expect(await verb('xyzzy'), isNull);
  });

  test('sentenceAround finds the sentence', () {
    const text = 'Llegó tarde. Ella tenía un perro negro y grande. Luego se fue.';
    expect(sentenceAround(text, 'perro'), 'Ella tenía un perro negro y grande.');
    expect(sentenceAround(text, 'gato'), isNull);
    expect(sentenceAround('—¿Vienes? —dijo.', 'Vienes'), '¿Vienes?');
    // Whole words only: "carruaje" is not found inside "carruajes".
    expect(sentenceAround('Los carruajes pasaban. Vi un carruaje rojo.', 'carruaje'), 'Vi un carruaje rojo.');
    expect(findWhole('carruajes, carruaje', 'carruaje'), 11);
  });
}
