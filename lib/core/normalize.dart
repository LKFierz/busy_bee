/// Text normalisation for answer checking.
///
/// [normalizeEnglish] must stay identical to `norm_en` in tools/build_db.py:
/// the database stores English answers already normalised, and the app
/// compares them with the normalised input.
library;

const _accents = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ñ': 'n', 'ç': 'c',
};

/// English contractions, expanded before comparing ("don't" == "do not").
/// The order matters: whole words first, then endings.
const _contractions = [
  ("won't", 'will not'),
  ("can't", 'can not'),
  ('cannot', 'can not'),
  ("shan't", 'shall not'),
  ("let's", 'let us'),
  ("it's", 'it is'),
  ("that's", 'that is'),
  ("what's", 'what is'),
  ("there's", 'there is'),
  ("here's", 'here is'),
  ("he's", 'he is'),
  ("she's", 'she is'),
  ("who's", 'who is'),
  ("where's", 'where is'),
  ("how's", 'how is'),
  ("n't", ' not'),
  ("'re", ' are'),
  ("'m", ' am'),
  ("'ll", ' will'),
  ("'ve", ' have'),
  ("'d", ' would'),
];

const _englishLeading = {'to', 'a', 'an', 'the'};
const _spanishArticles = {'el', 'la', 'los', 'las', 'un', 'una', 'unos', 'unas', 'lo'};

String stripAccents(String s) {
  final out = StringBuffer();
  for (final ch in s.split('')) {
    out.write(_accents[ch] ?? ch);
  }
  return out.toString();
}

final _leadingPunctuation = RegExp(r'^[^\p{L}\p{N}]+', unicode: true);

/// Orders Spanish text alphabetically: case and accents don't matter, ñ comes
/// after n, and leading punctuation (¿ ¡ “) is skipped. Ties fall back to the
/// plain text, so the order is always the same.
int compareSpanish(String a, String b) {
  final byKey = _spanishSortKey(a).compareTo(_spanishSortKey(b));
  return byKey != 0 ? byKey : a.compareTo(b);
}

/// "¿Qué tal?" → "que tal"; "año" → "an~o" ('~' sorts after every letter).
String _spanishSortKey(String s) =>
    stripAccents(s.trim().toLowerCase().replaceFirst(_leadingPunctuation, '').replaceAll('ñ', 'n~'));

/// Lower case; curly quotes become straight; no accents, no punctuation;
/// contractions expanded; leading "to", "a", "an", "the" removed.
String normalizeEnglish(String s) {
  var t = s.toLowerCase().replaceAll('’', "'").replaceAll('‘', "'");
  t = stripAccents(t);
  for (final (from, to) in _contractions) {
    t = t.replaceAll(from, to);
  }
  t = t.replaceAll("'", '');
  t = t.replaceAll(RegExp(r'[^a-z0-9 ]+'), ' ');
  final words = t.split(' ').where((w) => w.isNotEmpty).toList();
  while (words.length > 1 && _englishLeading.contains(words.first)) {
    words.removeAt(0);
  }
  return words.join(' ');
}

/// Lower case, no punctuation (¿¡.,;!?…), single spaces, no leading article.
/// Accents are kept: they are compared separately.
String normalizeSpanish(String s, {Set<String> dropLeading = _spanishArticles}) {
  var t = s.toLowerCase().replaceAll('’', "'");
  t = t.replaceAll(RegExp(r"[^a-z0-9áàâäãåéèêëíìîïóòôöõúùûüñç' ]+"), ' ');
  final words = t.split(' ').where((w) => w.isNotEmpty).toList();
  while (words.length > 1 && dropLeading.contains(words.first)) {
    words.removeAt(0);
  }
  return words.join(' ');
}

/// Subject pronouns a learner may type in front of a verb form.
const subjectPronouns = {
  'yo', 'tú', 'tu', 'él', 'ella', 'usted', 'ud', 'nosotros', 'nosotras', 'vosotros', 'vosotras', //
  'ellos', 'ellas', 'ustedes', 'uds',
};

/// Optimal string alignment distance (Levenshtein + adjacent swaps).
int editDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  final x = a.split(''), y = b.split('');
  final d = List.generate(x.length + 1, (i) => List<int>.filled(y.length + 1, 0));
  for (var i = 0; i <= x.length; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j <= y.length; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= x.length; i++) {
    for (var j = 1; j <= y.length; j++) {
      final cost = x[i - 1] == y[j - 1] ? 0 : 1;
      var v = [d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + cost].reduce((p, q) => p < q ? p : q);
      if (i > 1 && j > 1 && x[i - 1] == y[j - 2] && x[i - 2] == y[j - 1]) {
        v = v < d[i - 2][j - 2] + 1 ? v : d[i - 2][j - 2] + 1;
      }
      d[i][j] = v;
    }
  }
  return d[x.length][y.length];
}
