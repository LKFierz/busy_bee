import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services.dart';
import '../../data/user/user_db.dart';

/// Note tabs in My learning → Notes: free text, one page per tab.
class NotesRepository {
  NotesRepository(this.db);

  final UserDb db;

  Stream<List<NoteTab>> watchTabs() =>
      (db.select(db.noteTabs)..orderBy([(t) => OrderingTerm.asc(t.ord), (t) => OrderingTerm.asc(t.id)])).watch();

  Future<NoteTab?> tab(int id) => (db.select(db.noteTabs)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Adds a tab at the end and returns its id.
  Future<int> add(String title) async {
    final max = db.noteTabs.ord.max();
    final last = await (db.selectOnly(db.noteTabs)..addColumns([max])).map((r) => r.read(max)).getSingle();
    return db
        .into(db.noteTabs)
        .insert(NoteTabsCompanion.insert(title: title, ord: (last ?? -1) + 1, updatedAt: DateTime.now()));
  }

  Future<void> rename(int id, String title) =>
      (db.update(db.noteTabs)..where((t) => t.id.equals(id))).write(NoteTabsCompanion(title: Value(title)));

  Future<void> saveBody(int id, String body) => (db.update(
    db.noteTabs,
  )..where((t) => t.id.equals(id))).write(NoteTabsCompanion(body: Value(body), updatedAt: Value(DateTime.now())));

  Future<void> delete(int id) => (db.delete(db.noteTabs)..where((t) => t.id.equals(id))).go();

  /// Puts a deleted tab back (for Undo).
  Future<void> restore(NoteTab tab) => db.into(db.noteTabs).insertOnConflictUpdate(tab);
}

final notesRepositoryProvider = Provider<NotesRepository>((ref) => NotesRepository(ref.watch(userDbProvider)));

final noteTabsProvider = StreamProvider<List<NoteTab>>((ref) => ref.watch(notesRepositoryProvider).watchTabs());
