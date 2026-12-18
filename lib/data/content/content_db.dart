import 'package:drift/drift.dart';

part 'content_db.g.dart';

/// Read-only content shipped with the app: words, phrases, verbs, theory and
/// starter books. Built by tools/build_db.py from content_schema.drift.
@DriftDatabase(include: {'content_schema.drift', 'content_queries.drift'})
class ContentDb extends _$ContentDb {
  ContentDb(super.executor);

  @override
  int get schemaVersion => 1;

  // The file is created by the Python script, never by the app.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async => throw StateError('The content database must be built by tools/build_db.py'),
    onUpgrade: (m, from, to) async {},
  );
}
