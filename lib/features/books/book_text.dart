import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'epub.dart';

/// A paragraph of a reflowed book; [start] is its offset in the whole text
/// (paragraphs are counted as if joined by one newline).
class BookParagraph {
  const BookParagraph(this.start, this.text, {this.heading = false});

  final int start;
  final String text;
  final bool heading;

  int get end => start + text.length;
}

/// The text of an EPUB or TXT book, split into paragraphs.
class BookText {
  BookText(List<({String text, bool heading})> blocks) : paragraphs = _index(blocks);

  final List<BookParagraph> paragraphs;

  int get length => paragraphs.isEmpty ? 0 : paragraphs.last.end;

  static List<BookParagraph> _index(List<({String text, bool heading})> blocks) {
    final result = <BookParagraph>[];
    var offset = 0;
    for (final b in blocks) {
      result.add(BookParagraph(offset, b.text, heading: b.heading));
      offset += b.text.length + 1;
    }
    return result;
  }

  /// Index of the paragraph that contains [offset].
  int paragraphAt(int offset) {
    var lo = 0, hi = paragraphs.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (paragraphs[mid].start <= offset) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// Reads a book file in a background isolate.
  static Future<BookText> load(String path, String format) =>
      Isolate.run(() async => format == 'epub' ? _fromEpub(await File(path).readAsBytes()) : _fromTxtFile(path));

  static Future<BookText> _fromTxtFile(String path) async =>
      BookText(plainTextBlocks(decodeText(await File(path).readAsBytes())));

  static Future<BookText> _fromEpub(List<int> bytes) async {
    final epub = EpubFile.parse(bytes);
    return BookText([for (final chapter in epub.chapters) ...htmlBlocks(chapter)]);
  }
}

/// UTF-8 (with or without BOM), falling back to Latin-1 for older files.
String decodeText(List<int> bytes) {
  var start = 0;
  if (bytes.length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF) start = 3;
  try {
    return utf8.decode(bytes.sublist(start));
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Splits plain text into paragraphs. Blank lines separate paragraphs and
/// the line breaks inside one are joined, unless the file has (almost) no
/// blank lines, in which case every line is a paragraph.
List<({String text, bool heading})> plainTextBlocks(String text) {
  final lines = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
  final blank = lines.where((l) => l.trim().isEmpty).length;
  final linePerParagraph = blank < lines.length / 20;
  final result = <({String text, bool heading})>[];
  final current = <String>[];
  void flush() {
    if (current.isEmpty) return;
    final joined = current.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (joined.isNotEmpty) result.add((text: joined, heading: looksLikeHeading(joined)));
    current.clear();
  }

  for (final line in lines) {
    if (line.trim().isEmpty) {
      flush();
    } else {
      current.add(line.trim());
      if (linePerParagraph) flush();
    }
  }
  flush();
  return result;
}

/// Short lines without closing punctuation, such as "CAPÍTULO I" or
/// "Primavera", are shown as headings.
bool looksLikeHeading(String paragraph) =>
    paragraph.length <= 60 &&
    !paragraph.startsWith('—') &&
    paragraph.split(' ').length <= 8 &&
    !RegExp(r'[.,;:!?…»"”]$').hasMatch(paragraph);

final _dropElements = RegExp(r'<(head|style|script|title)\b[^>]*>.*?</\1\s*>', caseSensitive: false, dotAll: true);
final _headingOpen = RegExp(r'<h[1-6]\b[^>]*>', caseSensitive: false);
final _headingClose = RegExp(r'</h[1-6]\s*>', caseSensitive: false);
final _blockTag = RegExp(
  r'</?(p|div|br|li|ul|ol|tr|table|blockquote|section|article|header|footer|hr|dt|dd|pre)\b[^>]*>',
  caseSensitive: false,
);
final _anyTag = RegExp(r'<[^>]+>');

/// Turns an XHTML chapter into paragraphs; h1–h6 become headings.
List<({String text, bool heading})> htmlBlocks(String html) {
  var s = html.replaceAll(_dropElements, ' ');
  s = s.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), ' ');
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  s = s.replaceAll(_headingOpen, '\n\u0001').replaceAll(_headingClose, '\n');
  s = s.replaceAll(_blockTag, '\n').replaceAll(_anyTag, '');
  final result = <({String text, bool heading})>[];
  for (final raw in s.split('\n')) {
    final heading = raw.startsWith('\u0001');
    final text = decodeEntities(raw.replaceAll('\u0001', '')).replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isNotEmpty) result.add((text: text, heading: heading));
  }
  return result;
}

const _entities = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': ' ',
  'mdash': '—',
  'ndash': '–',
  'hellip': '…',
  'laquo': '«',
  'raquo': '»',
  'lsquo': '‘',
  'rsquo': '’',
  'ldquo': '“',
  'rdquo': '”',
  'iexcl': '¡',
  'iquest': '¿',
  'aacute': 'á',
  'eacute': 'é',
  'iacute': 'í',
  'oacute': 'ó',
  'uacute': 'ú',
  'ntilde': 'ñ',
  'uuml': 'ü',
  'Aacute': 'Á',
  'Eacute': 'É',
  'Iacute': 'Í',
  'Oacute': 'Ó',
  'Uacute': 'Ú',
  'Ntilde': 'Ñ',
  'Uuml': 'Ü',
  'shy': '',
};

String decodeEntities(String s) => s.replaceAllMapped(RegExp(r'&(#x[0-9a-fA-F]+|#\d+|\w+);'), (m) {
  final name = m[1]!;
  if (name.startsWith('#x') || name.startsWith('#X')) {
    return String.fromCharCode(int.tryParse(name.substring(2), radix: 16) ?? 0x20);
  }
  if (name.startsWith('#')) return String.fromCharCode(int.tryParse(name.substring(1)) ?? 0x20);
  return _entities[name] ?? m[0]!;
});
