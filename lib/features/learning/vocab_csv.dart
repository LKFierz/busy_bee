import '../../core/csv.dart';
import '../../core/normalize.dart';
import 'learning_repository.dart';

/// A vocabulary list from a CSV file, such as a flashcard app's export: one
/// card per row, with a Spanish and an English column.
///
/// A first row naming both languages ("English,Spanish") says which column
/// is which and is not a card. Without one, of the first two columns the one
/// that looks more Spanish (accents, ñ, ¿, el/la…) is the Spanish one;
/// [swapped] turns that around.
class VocabCsv {
  VocabCsv._(this._rows, this.spanishColumn, this.englishColumn);

  factory VocabCsv.parse(String text) {
    // Lines such as "#separator:tab" at the top of a plain-text export.
    text = text.replaceFirst(_commentLines, '');
    var rows = parseCsv(
      text,
      delimiter: guessCsvDelimiter(text),
    ).map((r) => r.map(_tidy).toList()).where((r) => r.any((cell) => cell.isNotEmpty)).toList();
    if (rows.isEmpty) return VocabCsv._(const [], 0, 1);

    // A header names both languages, so a first card such as "Español,Spanish"
    // is not mistaken for one.
    final header = rows.first.map((c) => stripAccents(c.toLowerCase())).toList();
    final es = header.indexWhere(_spanishNames.contains);
    final en = header.indexWhere(_englishNames.contains);
    if (es >= 0 && en >= 0) return VocabCsv._(rows.sublist(1), es, en);
    if (header.every((c) => c.isEmpty || _otherHeaderNames.contains(c))) rows = rows.sublist(1);
    final spanishFirst = _spanishScore(rows, 0) >= _spanishScore(rows, 1);
    return VocabCsv._(rows, spanishFirst ? 0 : 1, spanishFirst ? 1 : 0);
  }

  final List<List<String>> _rows;
  final int spanishColumn;
  final int englishColumn;

  /// The same file with the Spanish and English columns the other way round.
  VocabCsv swapped() => VocabCsv._(_rows, englishColumn, spanishColumn);

  /// One card per Spanish text, in the order of the file. Rows with the same
  /// Spanish (ignoring case, punctuation and a leading article) become one
  /// card with the answers of all of them.
  late final List<ImportedCard> cards = () {
    final english = <String, List<String>>{};
    final spanish = <String, String>{};
    for (final row in _rows) {
      final es = _cell(row, spanishColumn);
      final en = tidyAnswers(_cell(row, englishColumn));
      if (es.isEmpty || en.isEmpty) continue;
      final key = spanishKey(es);
      spanish.putIfAbsent(key, () => es);
      final answers = english.putIfAbsent(key, () => []);
      for (final a in en.split('; ')) {
        if (!answers.contains(a)) answers.add(a);
      }
    }
    return [for (final MapEntry(:key, :value) in spanish.entries) (spanish: value, english: english[key]!.join('; '))];
  }();

  /// Rows left out because their Spanish or English is empty.
  late final int incomplete = _rows
      .where((r) => _cell(r, spanishColumn).isEmpty || tidyAnswers(_cell(r, englishColumn)).isEmpty)
      .length;

  static String _cell(List<String> row, int column) => column < row.length ? row[column] : '';

  /// Single spaces; line breaks inside a cell become spaces.
  static String _tidy(String cell) => cell.replaceAll(RegExp(r'\s+'), ' ').trim();

  static final _commentLines = RegExp(r'^(#[^\r\n]*(\r\n|\r|\n))+');

  static const _spanishNames = {'spanish', 'espanol', 'castellano', 'spanisch', 'es'};
  static const _englishNames = {'english', 'ingles', 'englisch', 'en'};
  static const _otherHeaderNames = {'front', 'back', 'question', 'answer', 'term', 'definition'};

  static final _spanishLetters = RegExp('[áéíóúñ¿¡]');
  static final _spanishStart = RegExp(r'^(el|la|los|las|un|una|unos|unas) ');
  static final _englishStart = RegExp(r'^(the|to|an?) ');

  /// How much more Spanish than English a column looks.
  static int _spanishScore(List<List<String>> rows, int column) {
    var score = 0;
    for (final row in rows) {
      final cell = _cell(row, column).toLowerCase();
      if (_spanishLetters.hasMatch(cell) || _spanishStart.hasMatch(cell)) score++;
      if (_englishStart.hasMatch(cell)) score--;
    }
    return score;
  }
}
