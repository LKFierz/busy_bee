import '../../core/normalize.dart';
import '../../core/tenses.dart';
import 'content_db.dart';

/// Finds dictionary words and verb forms for text the learner selected,
/// e.g. in a book: "casas" → casa, "dámelo" → dar (command), "había visto" →
/// ver (pluperfect).

const _articles = {'el', 'la', 'los', 'las', 'un', 'una', 'unos', 'unas', 'lo'};
const _clitics = ['nos', 'los', 'las', 'les', 'me', 'te', 'se', 'os', 'lo', 'la', 'le'];

/// Simple tenses in the order a form is attributed to them when it is
/// ambiguous (hable: present subjunctive before command).
const _tensePriority = [
  Tense.present,
  Tense.preterite,
  Tense.imperfect,
  Tense.future,
  Tense.conditional,
  Tense.presentSubjunctive,
  Tense.imperfectSubjunctive,
  Tense.imperative,
  Tense.imperativeNegative,
];

/// Lower case, single spaces, without surrounding punctuation (¿¡«»"., …).
String cleanSelection(String text) {
  final collapsed = text.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();
  return collapsed.replaceAll(RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true), '');
}

String _withoutAcute(String s) =>
    s.replaceAll('á', 'a').replaceAll('é', 'e').replaceAll('í', 'i').replaceAll('ó', 'o').replaceAll('ú', 'u');

/// The dictionary word for [text]: the word itself, an inflected form
/// (casas → casa), the word after an article (la casa → casa) or an expression
/// (desde luego), also with its verb conjugated (me doy cuenta → darse cuenta).
Future<Word?> findWord(ContentDb db, String text) async {
  final key = cleanSelection(text);
  if (key.isEmpty) return null;
  final candidates = [key];
  final parts = key.split(' ');
  if (parts.length > 1 && _articles.contains(parts.first)) candidates.add(parts.skip(1).join(' '));
  for (final c in candidates) {
    final word = (await db.wordsByText(c).get()).firstOrNull ?? (await db.wordsByForm(c).get()).firstOrNull;
    if (word != null) return word;
  }
  // Verb with attached pronouns: levantarse, dámelo.
  if (parts.length == 1) {
    final verb = await findVerb(db, key);
    if (verb != null && verb.verb.wordId != null) return db.wordById(verb.verb.wordId!).getSingleOrNull();
    return null;
  }
  return _findVerbExpression(db, parts);
}

/// The expression behind [tokens] with a conjugated verb: "la echo de menos" →
/// echar de menos, "no me había dado cuenta" → darse cuenta.
Future<Word?> _findVerbExpression(ContentDb db, List<String> tokens) async {
  var rest = tokens;
  while (rest.length > 2 &&
      (rest.first == 'no' || subjectPronouns.contains(rest.first) || _clitics.contains(rest.first))) {
    rest = rest.sublist(1);
  }
  if (rest.length > 2 && (await _infinitives(db, rest.first)).contains('haber')) rest = rest.sublist(1);
  if (rest.length < 2) return null;
  final tail = rest.skip(1).join(' ');
  final found = <Word>[
    for (final infinitive in await _infinitives(db, rest.first))
      for (final verb in [infinitive, '${infinitive}se']) ...await db.wordsByText('$verb $tail').get(),
  ];
  return found.isEmpty ? null : found.reduce((a, b) => b.rank < a.rank ? b : a);
}

/// Every verb that [form] can belong to (fue → ser, ir), also with attached
/// pronouns (dándose → dar).
Future<Set<String>> _infinitives(ContentDb db, String form) async => {
  for (final f in [form, ..._encliticStems(form)]) ...[
    for (final r in await db.formsLookup(f).get()) r.infinitive,
    for (final v in await db.participleLookup(f).get()) v.infinitive,
    for (final v in await db.verbByInfinitive(f).get()) v.infinitive,
  ],
};

/// Dictionary words for the English [text], the likeliest first: "house" →
/// casa, "to speak" → hablar, "cars" → coche. Several answers may be separated
/// by ';'. Only meanings used in [regions] count.
Future<List<Word>> findWordsByEnglish(ContentDb db, String text, int regions, {int limit = 6}) async {
  final found = <int, Word>{};
  for (final part in text.split(';')) {
    final key = normalizeEnglish(part);
    if (key.isEmpty) continue;
    for (final answer in [key, ..._englishSingulars(key)]) {
      final words = await db.wordsByEnglish(regions, answer, '$answer (%', 'to $answer (%', limit).get();
      for (final w in words) {
        found.putIfAbsent(w.id, () => w);
      }
      if (words.isNotEmpty) break;
    }
  }
  return found.values.take(limit).toList();
}

/// What an English plural may be the plural of: cities → city, boxes → box.
Iterable<String> _englishSingulars(String s) sync* {
  if (s.length < 4 || !s.endsWith('s') || s.endsWith('ss')) return;
  if (s.endsWith('ies')) yield '${s.substring(0, s.length - 3)}y';
  yield s.substring(0, s.length - 1);
  if (s.endsWith('es')) yield s.substring(0, s.length - 2);
}

/// A verb found in selected text, with the tense the form belongs to.
class VerbHit {
  const VerbHit(this.verb, this.tense, {this.person});

  final Verb verb;
  final Tense tense;
  final Person? person;

  @override
  String toString() => '${verb.infinitive} ${tense.id}${person == null ? '' : ' ${person!.name}'}';
}

/// The verb behind a conjugated form, if [text] is one (or haber + participle,
/// or a form with attached pronouns).
Future<VerbHit?> findVerb(ContentDb db, String text) async {
  var tokens = cleanSelection(text).split(' ').where((t) => t.isNotEmpty).toList();
  if (tokens.isEmpty || tokens.length > 4) return null;
  var negative = false;
  if (tokens.length > 1 && tokens.first == 'no') {
    negative = true;
    tokens = tokens.sublist(1);
  }
  while (tokens.length > 1 && (subjectPronouns.contains(tokens.first) || _clitics.contains(tokens.first))) {
    tokens = tokens.sublist(1);
  }
  if (tokens.length == 2) return _compound(db, tokens[0], tokens[1]);
  if (tokens.length != 1) return null;
  final form = tokens.single;

  // Reflexive infinitives (levantarse) are only extra Jehle entries: prefer
  // the plain verb found by removing the pronoun.
  final direct = await _lookupForm(db, form, negative);
  if (direct != null && direct.verb.rank < _extraRank) return direct;
  for (final stem in _encliticStems(form)) {
    final hit = await _lookupForm(db, stem, negative);
    if (hit != null) return hit;
  }
  return direct;
}

/// Verbs ranked from here on are only in the conjugation tables, not in the
/// frequency list (see tools/build_db.py).
const _extraRank = 100000;

/// The most frequent verb that [form] can belong to: as a conjugated form,
/// an infinitive, a participle or a gerund (visto → ver, not vestir).
Future<VerbHit?> _lookupForm(ContentDb db, String form, bool negative) async {
  final hits = <VerbHit>[];
  final rows = await db.formsLookup(form).get();
  if (rows.isNotEmpty) {
    final verbId = rows.first.verbId;
    int rank(Tense t) => negative && t == Tense.imperativeNegative ? -1 : _tensePriority.indexOf(t);
    ({Tense tense, int person})? best;
    for (final r in rows.where((r) => r.verbId == verbId)) {
      final tense = Tense.byId(r.tense);
      if (tense == null || (tense == Tense.imperativeNegative && !negative)) continue;
      if (best == null || rank(tense) < rank(best.tense)) best = (tense: tense, person: r.person);
    }
    if (best != null) {
      final verb = await db.verbById(verbId).getSingle();
      hits.add(VerbHit(verb, best.tense, person: Person.values[best.person]));
    }
  }
  final infinitive = await db.verbByInfinitive(form).getSingleOrNull();
  if (infinitive != null) hits.add(VerbHit(infinitive, Tense.present));
  final byParticiple = (await db.participleLookup(form).get()).firstOrNull;
  if (byParticiple != null) {
    hits.add(VerbHit(byParticiple, byParticiple.participle == form ? Tense.presentPerfect : Tense.present));
  }
  if (hits.isEmpty) return null;
  return hits.reduce((a, b) => b.verb.rank < a.verb.rank ? b : a);
}

/// haber + participle: he visto, habíamos comido, hubiera dicho.
Future<VerbHit?> _compound(ContentDb db, String aux, String participle) async {
  final haber = (await db.formsLookup(aux).get()).where((r) => r.infinitive == 'haber');
  Tense? tense;
  for (final h in haber) {
    tense = Tense.values.where((t) => t.haber == h.tense).firstOrNull;
    if (tense != null) break;
  }
  if (tense == null) return null;
  final verb = (await db.participleLookup(participle).get()).where((v) => v.participle == participle).firstOrNull;
  return verb == null ? null : VerbHit(verb, tense);
}

/// Stems left after removing attached pronouns, with the accent they force
/// removed: dámelo → dáme, dame, dá, da; sentaos → senta, sentad.
Iterable<String> _encliticStems(String form) sync* {
  var rest = form;
  for (var i = 0; i < 3; i++) {
    final clitic = _clitics.where((c) => rest.endsWith(c) && rest.length - c.length >= 2).firstOrNull;
    if (clitic == null) return;
    rest = rest.substring(0, rest.length - clitic.length);
    yield rest;
    final plain = _withoutAcute(rest);
    if (plain != rest) yield plain;
    if (clitic == 'os') yield '${plain}d';
    if (clitic == 'nos') yield '${plain}s';
  }
}

final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Where [selection] occurs in [text] as whole words (not inside a longer
/// word), searching from [start]; -1 if it doesn't.
int findWhole(String text, String selection, [int start = 0]) {
  if (selection.isEmpty) return -1;
  var at = text.indexOf(selection, start);
  while (at >= 0) {
    final end = at + selection.length;
    final before = at == 0 || !_letter.hasMatch(text[at - 1]);
    final after = end >= text.length || !_letter.hasMatch(text[end]);
    if (before && after) return at;
    at = text.indexOf(selection, at + 1);
  }
  return -1;
}

/// The sentence of [text] that contains [selection] (or null), with
/// whitespace tidied, at most about 240 characters.
String? sentenceAround(String text, String selection) {
  final sel = selection.trim();
  final at = findWhole(text, sel);
  return at < 0 ? null : sentenceAt(text, at, sel.length);
}

/// The sentence of [text] around characters [at] to [at] + [length].
String? sentenceAt(String text, int at, int length) {
  final sel = text.substring(at, at + length);
  const enders = '.!?…;\n';
  var start = at;
  while (start > 0 && !enders.contains(text[start - 1])) {
    start--;
  }
  var end = at + length;
  while (end < text.length && !enders.contains(text[end])) {
    end++;
  }
  if (end < text.length && text[end] != '\n') end++;
  var sentence = text.substring(start, end).replaceAll(RegExp(r'\s+'), ' ').trim();
  sentence = sentence.replaceAll(RegExp(r'^[—–\-\s]+'), '');
  if (sentence.length > 240) {
    final i = sentence.indexOf(sel);
    final from = (i - 100).clamp(0, sentence.length);
    final to = (i + sel.length + 100).clamp(0, sentence.length);
    sentence = '${from > 0 ? '…' : ''}${sentence.substring(from, to).trim()}${to < sentence.length ? '…' : ''}';
  }
  return sentence.isEmpty || sentence == sel ? null : sentence;
}
