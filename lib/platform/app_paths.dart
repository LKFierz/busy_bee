import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Every file location the app uses. path_provider gives the right folders
/// on Android and iOS; nothing else in the app builds platform paths.
class AppPaths {
  AppPaths._(this.support, this.documents);

  /// Databases (not visible to the user).
  final Directory support;

  /// Imported books.
  final Directory documents;

  static Future<AppPaths> resolve() async {
    final support = await getApplicationSupportDirectory();
    final documents = await getApplicationDocumentsDirectory();
    final paths = AppPaths._(support, documents);
    await paths.books.create(recursive: true);
    return paths;
  }

  File get userDb => File(p.join(support.path, 'user.db'));

  File contentDb(String version) => File(p.join(support.path, 'content-$version.db'));

  Directory get books => Directory(p.join(documents.path, 'books'));

  File book(String fileName) => File(p.join(books.path, fileName));

  Directory get temp => Directory(p.join(support.path, 'tmp'));
}
