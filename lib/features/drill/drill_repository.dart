import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/answer_checker.dart';
import '../../core/tenses.dart';
import '../../data/content/content_db.dart';
import '../../data/services.dart';
import '../settings/settings.dart';
import 'drill_item.dart';

/// Builds drill items (questions) from the content database.
class DrillRepository {
  DrillRepository(this.db, {Random? random}) : _rng = random ?? Random();

  final ContentDb db;
  final Random _rng;
  Verb? _haber;

  // ---------------------------------------------------------------------------
  // Vocabulary
  // ---------------------------------------------------------------------------

  /// A random word or phrase for Explore.
  Future<DrillItem> randomVocab(AppSettings s) async {
    final kind = switch (s.vocabKind) {
      VocabKind.both => _rng.nextInt(3) == 0 ? VocabKind.phrases : VocabKind.words,
      final k => k,
    };
    final dir = _pickDirection(s.direction);
    final maxRank = s.vocabCommonness.maxRank;
    if (kind == VocabKind.phrases) {
      final phrase = await db.randomPhrase(maxRank, s.regions).getSingle();
      return phraseItem(phrase, dir, s);
    }
    for (var attempt = 0; attempt < 5; attempt++) {
      final word = dir == Direction.enToEs
          ? await db.randomPromptableWord(maxRank, s.regions).getSingleOrNull()
          : await db.randomWord(maxRank, s.regions).getSingleOrNull();
      if (word == null) continue;
      final item = await wordItem(word, dir, s);
      if (item != null) return item;
    }
    final word = await db.randomWord(maxRank, s.regions).getSingle();
    return (await wordItem(word, Direction.esToEn, s))!;
  }

  Direction _pickDirection(Direction d) =>
      d == Direction.mixed ? (_rng.nextBool() ? Direction.esToEn : Direction.enToEs) : d;

  Future<DrillItem?> wordItemById(int wordId, Direction direction, AppSettings s) async {
    final word = await db.wordById(wordId).getSingleOrNull();
    if (word == null) return null;
    return await wordItem(word, _pickDirection(direction), s) ?? await wordItem(word, Direction.esToEn, s);
  }

  /// Short English summary of a word, e.g. "speak; talk".
  Future<String> wordSummary(int wordId, int regions) async {
    final senses = await db.sensesForWord(wordId).get();
    final picked = senses.where((x) => x.region & regions != 0 && x.rare == 0 && x.prompt != null).toList();
    final list = (picked.isEmpty ? senses : picked).map((x) => x.prompt ?? x.gloss).toList();
    return list.take(3).join('; ');
  }

  Future<DrillItem?> wordItem(Word word, Direction dir, AppSettings s) async {
    final senses = await db.sensesForWord(word.id).get();
    final meanings = [
      for (final x in senses)
        Meaning(pos: x.pos, gloss: x.gloss, labels: x.labels, inRegion: x.region & s.regions != 0, rare: x.rare == 1),
    ];
    final summary = await wordSummary(word.id, s.regions);
    final target = WordTarget(word.id, word.word, summary);
    final display = _withGender(word);

    if (dir == Direction.esToEn) {
      final answers = await db.answersForWord(word.id).get();
      final accepted = {
        for (final a in answers)
          if (a.region & s.regions != 0) a.answer,
      };
      final other = {
        for (final a in answers)
          if (a.region & s.regions == 0) a.answer,
      }.difference(accepted);
      if (accepted.isEmpty) return null;
      return DrillItem(
        prompt: display,
        kindLabel: 'Spanish → English · ${word.pos}',
        instruction: 'English meaning',
        answerLanguage: AnswerLanguage.english,
        accepted: accepted.toList(),
        otherRegion: other.toList(),
        otherRegionLabel: s.offRegionLabel,
        solution: summary,
        meanings: meanings,
        target: target,
      );
    }

    final sense = senses.where((x) => x.prompt != null && x.rare == 0 && x.region & s.regions != 0).firstOrNull;
    if (sense == null) return null;
    final keys = await db.answersForSense(sense.id).get();
    final rows = await db.wordsForAnswers(keys).get();
    final accepted = <String>{word.word};
    final other = <String>{};
    for (final r in rows) {
      (r.region & s.regions != 0 ? accepted : other).add(r.word);
    }
    other.removeAll(accepted);
    final also = accepted.where((w) => w != word.word).take(4).toList();
    return DrillItem(
      prompt: sense.prompt!,
      kindLabel: 'English → Spanish · ${sense.pos}',
      instruction: word.word.contains(' ') ? 'Spanish expression' : 'Spanish word',
      answerLanguage: AnswerLanguage.spanish,
      accepted: accepted.toList(),
      otherRegion: other.toList(),
      otherRegionLabel: s.offRegionLabel,
      solution: also.isEmpty ? display : '$display  (also: ${also.join(', ')})',
      meanings: meanings,
      target: target,
    );
  }

  String _withGender(Word w) => switch (w.gender) {
    'm' => '${w.word} (m)',
    'f' => '${w.word} (f)',
    'mf' => '${w.word} (m/f)',
    _ => w.word,
  };

  Future<DrillItem?> phraseItemById(int phraseId, Direction direction, AppSettings s) async {
    final phrase = await db.phraseById(phraseId).getSingleOrNull();
    return phrase == null ? null : phraseItem(phrase, _pickDirection(direction), s);
  }

  Future<DrillItem> phraseItem(Phrase phrase, Direction dir, AppSettings s) async {
    final translations = await db.translationsForPhrase(phrase.id).get();
    final target = PhraseTarget(phrase.id, phrase.spanish, translations.first);
    if (dir == Direction.esToEn) {
      return DrillItem(
        prompt: phrase.spanish,
        kindLabel: 'Phrase · Spanish → English',
        instruction: 'English translation',
        answerLanguage: AnswerLanguage.english,
        accepted: translations,
        solution: translations.take(3).join('\n'),
        target: target,
      );
    }
    final english = translations[_rng.nextInt(translations.length)];
    final accepted = {phrase.spanish};
    final other = <String>{};
    for (final p in await db.phrasesForEnglish([english]).get()) {
      (p.region & s.regions != 0 ? accepted : other).add(p.spanish);
    }
    final spanish = accepted.toList();
    return DrillItem(
      prompt: english,
      kindLabel: 'Phrase · English → Spanish',
      instruction: 'Spanish translation',
      answerLanguage: AnswerLanguage.spanish,
      accepted: spanish,
      otherRegion: other.difference(accepted).toList(),
      otherRegionLabel: s.offRegionLabel,
      solution: spanish.take(3).join('\n'),
      target: target,
    );
  }

  /// A self-made card: [answers] are separated by ';'. Alternatives written
  /// with '/' and notes in parentheses are accepted too (see [answerVariants]).
  DrillItem customItem({required String spanish, required String answers, String? context, required Direction dir}) {
    final english = answers.split(';').map((a) => a.trim()).where((a) => a.isNotEmpty).toList();
    if (dir == Direction.enToEs && english.isNotEmpty) {
      return DrillItem(
        prompt: english.join('; '),
        kindLabel: 'My card · English → Spanish',
        instruction: 'Spanish',
        answerLanguage: AnswerLanguage.spanish,
        accepted: answerVariants(spanish),
        solution: spanish,
        context: context,
      );
    }
    return DrillItem(
      prompt: spanish,
      kindLabel: 'My card · Spanish → English',
      instruction: 'English meaning',
      answerLanguage: AnswerLanguage.english,
      accepted: english.isEmpty ? [spanish] : [for (final e in english) ...answerVariants(e)],
      solution: english.join('; '),
      context: context,
    );
  }

  // ---------------------------------------------------------------------------
  // Conjugation
  // ---------------------------------------------------------------------------

  Future<Verb> get haber async => _haber ??= await db.verbByInfinitive('haber').getSingle();

  /// Accepted forms for one cell; compound tenses are haber + participle.
  Future<List<String>> forms(Verb verb, Tense tense, Person person) async {
    if (tense.isCompound) {
      final h = await haber;
      final aux = await db.conjugationCell(h.id, tense.haber!, person.index_).get();
      return [for (final a in aux) '$a ${verb.participle}'];
    }
    return db.conjugationCell(verb.id, tense.id, person.index_).get();
  }

  /// Every person's forms of [verb] in [tense] ("tú", "tienes"), for the
  /// persons the settings practise.
  Future<List<(String, String)>> tenseTable(Verb verb, Tense tense, AppSettings s) async {
    final rows = <(String, String)>[];
    for (final p in s.personsFor(tense)) {
      final f = await forms(verb, tense, p);
      if (f.isNotEmpty) rows.add((p.labelFor(tense), f.join(' / ')));
    }
    return rows;
  }

  /// A random verb, tense and person for Explore.
  Future<DrillItem?> randomConjugation(AppSettings s) async {
    for (var attempt = 0; attempt < 10; attempt++) {
      final verb = await db.randomVerb(s.conjCommonness.maxRank).getSingleOrNull();
      if (verb == null) return null;
      final item = await randomForm(verb, s);
      if (item != null) return item;
    }
    return null;
  }

  Future<DrillItem?> conjugationItemById(int verbId, AppSettings s) async {
    final verb = await db.verbById(verbId).getSingleOrNull();
    return verb == null ? null : randomForm(verb, s);
  }

  /// A question for [verb] in a random tense that is switched on, with a
  /// random allowed person.
  Future<DrillItem?> randomForm(Verb verb, AppSettings s) async {
    final tenses = (s.tenses.isEmpty ? Tense.defaults : s.tenses).toList()..shuffle(_rng);
    for (final tense in tenses) {
      final item = await conjugationItem(verb, tense, s);
      if (item != null) return item;
    }
    return null;
  }

  /// A question for [verb] in [tense], with a random allowed person.
  Future<DrillItem?> conjugationItem(Verb verb, Tense tense, AppSettings s, {Person? person}) async {
    final persons = s.personsFor(tense)..shuffle(_rng);
    for (final p in person == null ? persons : [person]) {
      final accepted = await forms(verb, tense, p);
      if (accepted.isEmpty) continue;
      final row = await tenseTable(verb, tense, s);
      final negative = tense == Tense.imperativeNegative;
      return DrillItem(
        prompt: verb.infinitive,
        kindLabel: '${tense.english} · ${tense.spanish}',
        promptDetail: '${p.labelFor(tense)}   ·   ${verb.english}',
        instruction: negative ? 'Form after "no"' : 'Conjugated form',
        answerLanguage: AnswerLanguage.spanish,
        accepted: accepted,
        dropLeading: negative ? {...AnswerChecker.conjugationLeading, 'no'} : AnswerChecker.conjugationLeading,
        inputPrefix: negative ? 'no' : null,
        solution: negative ? accepted.map((a) => 'no $a').join(' / ') : accepted.join(' / '),
        tenseRow: row,
        target: ConjTarget(verb.id, verb.infinitive),
      );
    }
    return null;
  }
}

final drillRepositoryProvider = Provider<DrillRepository>((ref) => DrillRepository(ref.watch(contentDbProvider)));

/// The ways to answer one answer of a self-made card: itself, each of its
/// alternatives written with '/' ("tirar / arrojar"), and each of these
/// without notes in parentheses ("the temple (head)" → "the temple").
List<String> answerVariants(String answer) {
  final whole = answer.trim();
  final parts = whole.split('/').map((p) => p.trim()).where((p) => p.isNotEmpty);
  final variants = <String>{};
  for (final v in [whole, if (parts.length > 1) ...parts]) {
    variants.add(v);
    final plain = v.replaceAll(_notes, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (plain.isNotEmpty) variants.add(plain);
  }
  return variants.toList();
}

final _notes = RegExp(r'\([^)]*\)');
