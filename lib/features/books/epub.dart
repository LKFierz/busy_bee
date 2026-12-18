import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// A minimal EPUB reader: an EPUB is a zip file whose package document
/// (found through META-INF/container.xml) lists the chapters in reading
/// order (the spine) and holds the title and author.
class EpubFile {
  EpubFile._(this._archive, this.title, this.author, this._chapterPaths);

  /// Throws [FormatException] if [bytes] is not an EPUB.
  factory EpubFile.parse(List<int> bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const FormatException('This file is not an EPUB book.');
    }
    final opfPath = _packagePath(archive);
    if (opfPath == null) {
      // No package document: read the HTML files in name order.
      final html = archive.files.where((f) => f.isFile && RegExp(r'\.x?html?$').hasMatch(f.name)).map((f) => f.name);
      if (html.isEmpty) throw const FormatException('This file is not an EPUB book.');
      return EpubFile._(archive, null, null, html.toList()..sort());
    }
    final opf = XmlDocument.parse(_text(archive, opfPath)!);
    final base = p.posix.dirname(opfPath);
    String? first(String name) =>
        opf.descendants.whereType<XmlElement>().where((e) => e.localName == name).firstOrNull?.innerText.trim();
    final manifest = {
      for (final item in opf.descendants.whereType<XmlElement>().where((e) => e.localName == 'item'))
        if (item.getAttribute('id') != null && item.getAttribute('href') != null)
          item.getAttribute('id')!: p.posix.normalize(
            p.posix.join(base, Uri.decodeFull(item.getAttribute('href')!.split('#').first)),
          ),
    };
    final spine = [
      for (final ref in opf.descendants.whereType<XmlElement>().where((e) => e.localName == 'itemref'))
        ?manifest[ref.getAttribute('idref')],
    ];
    final title = first('title');
    final author = first('creator');
    return EpubFile._(
      archive,
      title == null || title.isEmpty ? null : title,
      author == null || author.isEmpty ? null : author,
      spine,
    );
  }

  final Archive _archive;
  final String? title;
  final String? author;
  final List<String> _chapterPaths;

  /// The XHTML of each chapter in reading order (missing files skipped).
  Iterable<String> get chapters sync* {
    for (final path in _chapterPaths) {
      final text = _text(_archive, path);
      if (text != null) yield text;
    }
  }

  static String? _packagePath(Archive archive) {
    final container = _text(archive, 'META-INF/container.xml');
    if (container == null) return null;
    try {
      final doc = XmlDocument.parse(container);
      final rootfile = doc.descendants.whereType<XmlElement>().where((e) => e.localName == 'rootfile').firstOrNull;
      final path = rootfile?.getAttribute('full-path');
      return path != null && archive.findFile(path) != null ? path : null;
    } on XmlException {
      return null;
    }
  }

  static String? _text(Archive archive, String path) {
    final file = archive.findFile(path);
    return file == null ? null : utf8.decode(file.content, allowMalformed: true);
  }
}
