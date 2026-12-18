import 'package:busy_bee/data/user/user_db.dart';
import 'package:busy_bee/features/notes/notes_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late UserDb db;
  late NotesRepository repo;

  setUp(() {
    db = UserDb(NativeDatabase.memory());
    repo = NotesRepository(db);
  });
  tearDown(() => db.close());

  test('a new database has one Notes tab', () async {
    final tabs = await repo.watchTabs().first;
    expect(tabs.map((t) => t.title), ['Notes']);
  });

  test('add, rename, save, delete and restore tabs', () async {
    final id = await repo.add('Verbs');
    await repo.add('Questions');
    expect((await repo.watchTabs().first).map((t) => t.title), ['Notes', 'Verbs', 'Questions']);

    await repo.rename(id, 'Irregular verbs');
    await repo.saveBody(id, 'tener → tuve');
    final tab = (await repo.tab(id))!;
    expect(tab.title, 'Irregular verbs');
    expect(tab.body, 'tener → tuve');

    await repo.delete(id);
    expect((await repo.watchTabs().first).map((t) => t.title), ['Notes', 'Questions']);
    await repo.restore(tab);
    expect((await repo.watchTabs().first).map((t) => t.title), ['Notes', 'Irregular verbs', 'Questions']);
  });
}
