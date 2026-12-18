import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:busy_bee/features/books/book_text.dart';
import 'package:busy_bee/features/books/epub.dart';
import 'package:busy_bee/features/books/paginator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('plain text', () {
    test('blank lines separate paragraphs, wrapped lines are joined', () {
      final blocks = plainTextBlocks('CAPÍTULO I\n\nEra una\nnoche oscura.\n\n—¿Quién es?\n');
      expect(blocks.map((b) => b.text), ['CAPÍTULO I', 'Era una noche oscura.', '—¿Quién es?']);
      expect(blocks.map((b) => b.heading), [true, false, false]);
    });

    test('without blank lines every line is a paragraph', () {
      final text = List.generate(30, (i) => 'Línea número $i de un texto.').join('\n');
      expect(plainTextBlocks(text), hasLength(30));
    });

    test('Latin-1 files are decoded', () {
      expect(decodeText([0x63, 0x61, 0x6E, 0x63, 0x69, 0xF3, 0x6E]), 'canción');
      expect(decodeText([0xEF, 0xBB, 0xBF, 0x61]), 'a');
    });
  });

  test('HTML chapters become paragraphs and headings', () {
    const html = '''<html><head><title>x</title><style>p{}</style></head><body>
      <h2>Capítulo <em>1</em></h2>
      <p>Hola,&nbsp;mundo &amp; amigos.</p><p>Dos<br/>líneas &#233; &#xF1;</p>
      <!-- note --></body></html>''';
    final blocks = htmlBlocks(html);
    expect(blocks.map((b) => b.text), ['Capítulo 1', 'Hola, mundo & amigos.', 'Dos', 'líneas é ñ']);
    expect(blocks.first.heading, isTrue);
  });

  test('EPUB: metadata and chapters in spine order', () {
    ArchiveFile file(String name, String text) => ArchiveFile.bytes(name, utf8.encode(text));
    final archive = Archive()
      ..addFile(file('mimetype', 'application/epub+zip'))
      ..addFile(
        file('META-INF/container.xml', '''<?xml version="1.0"?>
<container xmlns="urn:oasis:names:tc:opendocument:xmlns:container" version="1.0">
  <rootfiles><rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/></rootfiles>
</container>'''),
      )
      ..addFile(
        file('OEBPS/content.opf', '''<?xml version="1.0"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>Cuentos</dc:title><dc:creator>Ana Pérez</dc:creator></metadata>
  <manifest>
    <item id="b" href="text/dos.xhtml" media-type="application/xhtml+xml"/>
    <item id="a" href="text/uno%20a.xhtml" media-type="application/xhtml+xml"/>
  </manifest>
  <spine><itemref idref="a"/><itemref idref="b"/></spine>
</package>'''),
      )
      ..addFile(file('OEBPS/text/uno a.xhtml', '<html><body><h1>Uno</h1><p>Primero.</p></body></html>'))
      ..addFile(file('OEBPS/text/dos.xhtml', '<html><body><p>Segundo.</p></body></html>'));
    final epub = EpubFile.parse(ZipEncoder().encodeBytes(archive));
    expect(epub.title, 'Cuentos');
    expect(epub.author, 'Ana Pérez');
    expect(epub.chapters.expand(htmlBlocks).map((b) => b.text), ['Uno', 'Primero.', 'Segundo.']);
    expect(() => EpubFile.parse(utf8.encode('not a zip')), throwsFormatException);
  });

  test('paragraph offsets', () {
    final book = BookText([(text: 'abc', heading: false), (text: 'de', heading: false), (text: 'fgh', heading: false)]);
    expect(book.paragraphs.map((p) => p.start), [0, 4, 7]);
    expect(book.length, 10);
    expect(book.paragraphAt(0), 0);
    expect(book.paragraphAt(5), 1);
    expect(book.paragraphAt(9), 2);
  });

  testWidgets('pagination covers the text and every page fits', (tester) async {
    final words = 'uno dos tres cuatro cinco seis siete ocho nueve diez once doce'.split(' ');
    final blocks = [
      for (var i = 0; i < 40; i++)
        (
          text: i % 7 == 0 ? 'Capítulo $i' : List.generate(5 + i * 3, (j) => words[(i + j) % 12]).join(' '),
          heading: i % 7 == 0,
        ),
    ];
    final book = BookText(blocks);
    const body = TextStyle(fontSize: 14, height: 1.5);
    final layout = PageLayout(
      size: const Size(300, 400),
      body: body,
      heading: body.copyWith(fontSize: 18),
      textScaler: TextScaler.noScaling,
      paragraphGap: 8,
    );
    final pages = (await paginate(book, layout))!;
    expect(pages.length, greaterThan(3));

    // Slices of each paragraph follow each other; only spaces are skipped.
    final next = List.filled(book.paragraphs.length, 0);
    for (final page in pages) {
      for (final s in page.slices) {
        final text = book.paragraphs[s.paragraph].text;
        expect(text.substring(next[s.paragraph], s.from).trim(), isEmpty);
        next[s.paragraph] = s.to;
      }
    }
    for (var i = 0; i < book.paragraphs.length; i++) {
      expect(next[i], book.paragraphs[i].text.length);
    }

    // Laid out again on their own, the slices fit the page height.
    for (final page in pages) {
      var height = 0.0;
      for (final (i, s) in page.slices.indexed) {
        final p = book.paragraphs[s.paragraph];
        final painter = TextPainter(
          text: TextSpan(text: p.text.substring(s.from, s.to), style: p.heading ? layout.heading : layout.body),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: layout.size.width);
        height += painter.height + (i == 0 ? 0 : layout.gapBefore(p));
        painter.dispose();
      }
      expect(height, lessThanOrEqualTo(layout.size.height));
    }
  });
}
