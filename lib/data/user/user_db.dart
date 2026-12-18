import 'package:drift/drift.dart';

part 'user_db.g.dart';

/// Key/value settings (see lib/features/settings/settings.dart).
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {name};
}

/// Shared spaced-repetition columns. `dueDay` is a local day number (days
/// since 1970-01-01); null means the card is new and has never been reviewed.
mixin SrsColumns on Table {
  IntColumn get step => integer().withDefault(const Constant(0))();
  IntColumn get dueDay => integer().nullable()();
  IntColumn get reviews => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReviewed => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// A word, phrase or self-made card in My learning.
class VocabCards extends Table with SrsColumns {
  IntColumn get id => integer().autoIncrement()();

  /// 'word', 'phrase' or 'custom'.
  TextColumn get kind => text()();
  IntColumn get wordId => integer().nullable()();
  IntColumn get phraseId => integer().nullable()();
  TextColumn get spanish => text()();

  /// Short meaning for lists. For custom cards: the accepted answers, split by ';'.
  TextColumn get english => text()();

  /// The sentence the card came from (book selections).
  TextColumn get context => text().nullable()();
  TextColumn get source => text().nullable()();
}

/// A verb + tense in My learning; each review asks a random person.
@TableIndex(name: 'conj_cards_verb_tense', columns: {#verbId, #tense}, unique: true)
class ConjCards extends Table with SrsColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get verbId => integer()();
  TextColumn get infinitive => text()();
  TextColumn get tense => text()();
  TextColumn get source => text().nullable()();
}

class ReviewLog extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'vocab' or 'conj'.
  TextColumn get cardType => text()();
  IntColumn get cardId => integer()();
  IntColumn get day => integer()();
  BoolColumn get correct => boolean()();
  DateTimeColumn get reviewedAt => dateTime()();
}

class Books extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get author => text().nullable()();

  /// 'txt', 'epub' or 'pdf'.
  TextColumn get format => text()();

  /// File name inside the app's books folder.
  TextColumn get fileName => text()();

  /// PDF: page number (1-based). EPUB/TXT: character offset of the first
  /// character on the page (stable when the text size changes).
  IntColumn get position => integer().withDefault(const Constant(0))();
  RealColumn get progress => real().withDefault(const Constant(0))();
  IntColumn get starterId => integer().nullable()();
  DateTimeColumn get addedAt => dateTime()();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();
}

class NoteTabs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get body => text().withDefault(const Constant(''))();
  IntColumn get ord => integer()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DriftDatabase(tables: [Settings, VocabCards, ConjCards, ReviewLog, Books, NoteTabs])
class UserDb extends _$UserDb {
  UserDb(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(noteTabs).insert(NoteTabsCompanion.insert(title: 'Notes', ord: 0, updatedAt: DateTime.now()));
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
