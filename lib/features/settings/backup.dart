import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../../data/services.dart';
import '../../platform/app_paths.dart';

/// Backup = one zip file with the user database (cards, progress, notes,
/// settings, reading positions) and the imported books.
class Backup {
  const Backup._();

  static const _manifest = 'busy-bee-backup.json';
  static const _format = 1;

  static String suggestedFileName([DateTime? now]) {
    final d = now ?? DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'busy-bee-backup-${d.year}-${two(d.month)}-${two(d.day)}.zip';
  }

  static Future<Uint8List> create(AppServices services) async {
    final paths = services.paths;
    await paths.temp.create(recursive: true);
    final snapshot = File(p.join(paths.temp.path, 'user-snapshot.db'));
    if (await snapshot.exists()) await snapshot.delete();
    // A consistent copy of the open database.
    await services.user.customStatement('VACUUM INTO ?', [snapshot.path]);

    final archive = Archive();
    final manifest = utf8.encode(jsonEncode({'app': 'busy_bee', 'format': _format, 'created': '${DateTime.now()}'}));
    archive.addFile(ArchiveFile(_manifest, manifest.length, manifest));
    final db = await snapshot.readAsBytes();
    archive.addFile(ArchiveFile('user.db', db.length, db));
    await for (final f in paths.books.list()) {
      if (f is File) {
        final bytes = await f.readAsBytes();
        archive.addFile(ArchiveFile('books/${p.basename(f.path)}', bytes.length, bytes));
      }
    }
    await snapshot.delete();
    return Uint8List.fromList(ZipEncoder().encode(archive)!);
  }

  /// Checks that [bytes] is a Busy Bee backup; returns the archive.
  static Archive open(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const FormatException('This file is not a Busy Bee backup.');
    }
    final manifest = archive.findFile(_manifest);
    if (manifest == null || archive.findFile('user.db') == null) {
      throw const FormatException('This file is not a Busy Bee backup.');
    }
    final info = jsonDecode(utf8.decode(manifest.content as List<int>)) as Map<String, dynamic>;
    if ((info['format'] as int? ?? 0) > _format) {
      throw const FormatException('This backup was made by a newer version of Busy Bee.');
    }
    return archive;
  }

  /// Replaces the user database and books. Call only while the databases are
  /// closed (see Bootstrap.restart).
  static Future<void> restore(Archive archive, AppPaths paths) async {
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final f = File('${paths.userDb.path}$suffix');
      if (await f.exists()) await f.delete();
    }
    await paths.userDb.writeAsBytes(archive.findFile('user.db')!.content as List<int>, flush: true);
    if (await paths.books.exists()) await paths.books.delete(recursive: true);
    await paths.books.create(recursive: true);
    for (final f in archive.files) {
      if (f.isFile && f.name.startsWith('books/')) {
        final name = p.basename(f.name);
        if (name.isEmpty || name.startsWith('.')) continue;
        await paths.book(name).writeAsBytes(f.content as List<int>, flush: true);
      }
    }
  }
}
