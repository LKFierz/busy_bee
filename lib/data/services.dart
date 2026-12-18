import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/app_paths.dart';
import 'content/content_db.dart';
import 'user/user_db.dart';

/// Everything opened once at start-up.
class AppServices {
  AppServices({required this.paths, required this.content, required this.user, required this.settings});

  final AppPaths paths;
  final ContentDb content;
  final UserDb user;

  /// Settings as stored at start-up (the settings provider owns them afterwards).
  final Map<String, String> settings;

  static Future<AppServices> open() async {
    final paths = await AppPaths.resolve();
    final contentFile = await _prepareContent(paths);
    final content = ContentDb(
      NativeDatabase.createInBackground(contentFile, setup: (db) => db.execute('PRAGMA query_only = ON')),
    );
    final user = UserDb(NativeDatabase.createInBackground(paths.userDb));
    final rows = await user.select(user.settings).get();
    return AppServices(paths: paths, content: content, user: user, settings: {for (final r in rows) r.name: r.value});
  }

  Future<void> close() async {
    await content.close();
    await user.close();
  }

  /// The content database ships gzipped in the assets. It is unpacked once
  /// per content version into the app's support folder.
  static Future<File> _prepareContent(AppPaths paths) async {
    final version = (await rootBundle.loadString('assets/db/content.version')).trim();
    final file = paths.contentDb(version);
    if (await file.exists()) return file;

    final data = await rootBundle.load('assets/db/content.db.gz');
    final packed = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final target = file.path;
    await Isolate.run(() async {
      final tmp = File('$target.tmp');
      await tmp.writeAsBytes(gzip.decode(packed), flush: true);
      await tmp.rename(target);
    });
    // Remove databases of older app versions.
    await for (final f in paths.support.list()) {
      final name = f.uri.pathSegments.last;
      if (f is File && name.startsWith('content-') && f.path != file.path) {
        await f.delete();
      }
    }
    return file;
  }
}

final servicesProvider = Provider<AppServices>((ref) => throw UnimplementedError('overridden at start-up'));
final contentDbProvider = Provider<ContentDb>((ref) => ref.watch(servicesProvider).content);
final userDbProvider = Provider<UserDb>((ref) => ref.watch(servicesProvider).user);
final appPathsProvider = Provider<AppPaths>((ref) => ref.watch(servicesProvider).paths);

/// Convenience for one-off inserts of the settings table.
extension SettingsWrite on UserDb {
  Future<void> putSetting(String name, String value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(name: name, value: value));

  Future<void> putSettings(Map<String, String> values) => batch((b) {
    for (final e in values.entries) {
      b.insert(
        settings,
        SettingsCompanion.insert(name: e.key, value: e.value),
        mode: InsertMode.insertOrReplace,
      );
    }
  });
}
