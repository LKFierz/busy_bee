import 'dart:convert';
import 'dart:typed_data';

/// Text of a CSV file: UTF-8, or Latin-1 (older spreadsheet exports) when it
/// is not valid UTF-8. A byte order mark is dropped.
String decodeCsvBytes(Uint8List bytes) {
  String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    text = latin1.decode(bytes);
  }
  return text.startsWith('\uFEFF') ? text.substring(1) : text;
}

/// The separator of [text]: comma, semicolon or tab, whichever its first line
/// holds most often (outside quotes). Comma when there is none.
String guessCsvDelimiter(String text) {
  final counts = {',': 0, ';': 0, '\t': 0};
  var quoted = false;
  for (final ch in text.split('')) {
    if (ch == '"') quoted = !quoted;
    if (quoted) continue;
    if (ch == '\n' || ch == '\r') break;
    if (counts.containsKey(ch)) counts[ch] = counts[ch]! + 1;
  }
  var best = ',';
  for (final MapEntry(:key, :value) in counts.entries) {
    if (value > counts[best]!) best = key;
  }
  return best;
}

/// Reads CSV text into rows of fields (RFC 4180). A quoted field can hold the
/// delimiter, line breaks and quotes written twice (""). Lines end in \n,
/// \r\n or \r. A final line break does not start another row.
List<List<String>> parseCsv(String text, {String delimiter = ','}) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  var i = 0;

  void endField() {
    row.add(field.toString());
    field.clear();
  }

  void endRow() {
    endField();
    rows.add(row);
    row = <String>[];
  }

  while (i < text.length) {
    final ch = text[i];
    if (quoted) {
      if (ch == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        field.write(ch);
      }
    } else if (ch == '"' && field.isEmpty) {
      quoted = true;
    } else if (ch == delimiter) {
      endField();
    } else if (ch == '\r' || ch == '\n') {
      endRow();
      if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
    } else {
      field.write(ch);
    }
    i++;
  }
  if (field.isNotEmpty || row.isNotEmpty || quoted) endRow();
  return rows;
}
