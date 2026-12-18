import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../data/content/content_db.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import '../../platform/app_paths.dart';

/// Books in My learning: starter classics and imported files. The files live
/// in the app's books folder; the database keeps titles and reading positions.
class BookRepository {
  BookRepository(this.db, this.content, this.paths);

  final UserDb db;
  final ContentDb content;
  final AppPaths paths;

  static const formats = ['epub', 'txt', 'pdf'];

  Stream<List<Book>> watchBooks() =>
      (db.select(db.books)..orderBy([
            (b) => OrderingTerm(expression: b.lastOpenedAt, mode: OrderingMode.desc, nulls: NullsOrder.last),
            (b) => OrderingTerm.desc(b.addedAt),
          ]))
          .watch();

  Future<Book?> book(int id) => (db.select(db.books)..where((b) => b.id.equals(id))).getSingleOrNull();

  File fileOf(Book book) => paths.book(book.fileName);

  /// Copies a starter classic into the books folder. Returns the book id
  /// (the existing one if it was added before).
  Future<int> addStarter(int starterId) async {
    final existing = await (db.select(db.books)..where((b) => b.starterId.equals(starterId))).getSingleOrNull();
    if (existing != null) return existing.id;
    final starter = await content.starterBookById(starterId).getSingle();
    final fileName = 'starter-$starterId.txt';
    await paths.book(fileName).writeAsString(starter.body, flush: true);
    return db
        .into(db.books)
        .insert(
          BooksCompanion.insert(
            title: starter.title,
            author: Value(starter.author),
            format: 'txt',
            fileName: fileName,
            starterId: Value(starterId),
            addedAt: DateTime.now(),
          ),
        );
  }

  /// Copies an EPUB, TXT or PDF file from phone storage into the app.
  Future<int> importFile({required String name, required Future<void> Function(File target) copyTo}) async {
    final ext = p.extension(name).toLowerCase().replaceFirst('.', '');
    if (!formats.contains(ext)) {
      throw FormatException('Busy Bee can open EPUB, TXT and PDF files, not .$ext');
    }
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '$stamp-${p.basenameWithoutExtension(name).replaceAll(RegExp(r'[^\w\- ]'), '_')}.$ext';
    final target = paths.book(fileName);
    await copyTo(target);
    return db
        .into(db.books)
        .insert(
          BooksCompanion.insert(
            title: p.basenameWithoutExtension(name).replaceAll('_', ' '),
            format: ext,
            fileName: fileName,
            addedAt: DateTime.now(),
          ),
        );
  }

  Future<void> updateDetails(int id, {String? title, String? author}) =>
      (db.update(db.books)..where((b) => b.id.equals(id))).write(
        BooksCompanion(title: Value.absentIfNull(title), author: Value.absentIfNull(author)),
      );

  Future<void> savePosition(int id, int position, double progress) =>
      (db.update(db.books)..where((b) => b.id.equals(id))).write(
        BooksCompanion(position: Value(position), progress: Value(progress), lastOpenedAt: Value(DateTime.now())),
      );

  /// Removes the book and its file.
  Future<void> delete(Book book) async {
    await (db.delete(db.books)..where((b) => b.id.equals(book.id))).go();
    final file = fileOf(book);
    if (await file.exists()) await file.delete();
  }
}

final bookRepositoryProvider = Provider<BookRepository>(
  (ref) => BookRepository(ref.watch(userDbProvider), ref.watch(contentDbProvider), ref.watch(appPathsProvider)),
);

final booksProvider = StreamProvider<List<Book>>((ref) => ref.watch(bookRepositoryProvider).watchBooks());

final starterBooksProvider = FutureProvider<List<StarterBookListResult>>(
  (ref) => ref.watch(contentDbProvider).starterBookList().get(),
);
