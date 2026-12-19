import 'dart:convert';
import 'dart:typed_data';

import 'package:busy_bee/core/csv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('quoted fields hold commas, line breaks and doubled quotes', () {
    const text =
        'English,Spanish\r\n'
        '"Full","Lleno, repleto, pleno"\r\n'
        '"Say ""hi""",Saluda\n'
        '"two\nlines",dos líneas\n';
    expect(parseCsv(text), [
      ['English', 'Spanish'],
      ['Full', 'Lleno, repleto, pleno'],
      ['Say "hi"', 'Saluda'],
      ['two\nlines', 'dos líneas'],
    ]);
  });

  test('empty fields and a last line without a line break', () {
    expect(parseCsv('a,,c\n,b,\r\nlast,""'), [
      ['a', '', 'c'],
      ['', 'b', ''],
      ['last', ''],
    ]);
  });

  test('the delimiter is the one the first line uses most, outside quotes', () {
    expect(guessCsvDelimiter('English,Spanish\nx,y'), ',');
    expect(guessCsvDelimiter('Englisch;Spanisch\n"a, b";c'), ';');
    expect(guessCsvDelimiter('"a, b, c"\tx\n'), '\t');
    expect(guessCsvDelimiter('just one column'), ',');
    expect(parseCsv('a;"b; c"', delimiter: ';'), [
      ['a', 'b; c'],
    ]);
  });

  test('UTF-8 with or without a byte order mark, else Latin-1', () {
    expect(decodeCsvBytes(Uint8List.fromList(utf8.encode('\uFEFFaño,year'))), 'año,year');
    expect(decodeCsvBytes(Uint8List.fromList(utf8.encode('año,year'))), 'año,year');
    expect(decodeCsvBytes(Uint8List.fromList(latin1.encode('año,year'))), 'año,year');
  });
}
