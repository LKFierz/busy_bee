// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_db.dart';

// ignore_for_file: type=lint
class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<Setting> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String name;
  final String value;
  const Setting({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(name: Value(name), value: Value(value));
  }

  factory Setting.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(name: serializer.fromJson<String>(json['name']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'name': serializer.toJson<String>(name), 'value': serializer.toJson<String>(value)};
  }

  Setting copyWith({String? name, String? value}) => Setting(name: name ?? this.name, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Setting && other.name == this.name && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({required String name, required String value, this.rowid = const Value.absent()})
    : name = Value(name),
      value = Value(value);
  static Insertable<Setting> custom({Expression<String>? name, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({Value<String>? name, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(name: name ?? this.name, value: value ?? this.value, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VocabCardsTable extends VocabCards with TableInfo<$VocabCardsTable, VocabCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewsMeta = const VerificationMeta('reviews');
  @override
  late final GeneratedColumn<int> reviews = GeneratedColumn<int>(
    'reviews',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReviewedMeta = const VerificationMeta('lastReviewed');
  @override
  late final GeneratedColumn<DateTime> lastReviewed = GeneratedColumn<DateTime>(
    'last_reviewed',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _freshMeta = const VerificationMeta('fresh');
  @override
  late final GeneratedColumn<bool> fresh = GeneratedColumn<bool>(
    'fresh',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("fresh" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phraseIdMeta = const VerificationMeta('phraseId');
  @override
  late final GeneratedColumn<int> phraseId = GeneratedColumn<int>(
    'phrase_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spanishMeta = const VerificationMeta('spanish');
  @override
  late final GeneratedColumn<String> spanish = GeneratedColumn<String>(
    'spanish',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta('english');
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contextMeta = const VerificationMeta('context');
  @override
  late final GeneratedColumn<String> context = GeneratedColumn<String>(
    'context',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    step,
    dueDay,
    reviews,
    lapses,
    lastReviewed,
    createdAt,
    fresh,
    id,
    kind,
    wordId,
    phraseId,
    spanish,
    english,
    context,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocab_cards';
  @override
  VerificationContext validateIntegrity(Insertable<VocabCard> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('step')) {
      context.handle(_stepMeta, step.isAcceptableOrUnknown(data['step']!, _stepMeta));
    }
    if (data.containsKey('due_day')) {
      context.handle(_dueDayMeta, dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta));
    }
    if (data.containsKey('reviews')) {
      context.handle(_reviewsMeta, reviews.isAcceptableOrUnknown(data['reviews']!, _reviewsMeta));
    }
    if (data.containsKey('lapses')) {
      context.handle(_lapsesMeta, lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta));
    }
    if (data.containsKey('last_reviewed')) {
      context.handle(_lastReviewedMeta, lastReviewed.isAcceptableOrUnknown(data['last_reviewed']!, _lastReviewedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('fresh')) {
      context.handle(_freshMeta, fresh.isAcceptableOrUnknown(data['fresh']!, _freshMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(_wordIdMeta, wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta));
    }
    if (data.containsKey('phrase_id')) {
      context.handle(_phraseIdMeta, phraseId.isAcceptableOrUnknown(data['phrase_id']!, _phraseIdMeta));
    }
    if (data.containsKey('spanish')) {
      context.handle(_spanishMeta, spanish.isAcceptableOrUnknown(data['spanish']!, _spanishMeta));
    } else if (isInserting) {
      context.missing(_spanishMeta);
    }
    if (data.containsKey('english')) {
      context.handle(_englishMeta, english.isAcceptableOrUnknown(data['english']!, _englishMeta));
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('context')) {
      context.handle(_contextMeta, this.context.isAcceptableOrUnknown(data['context']!, _contextMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VocabCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VocabCard(
      step: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}step'])!,
      dueDay: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}due_day']),
      reviews: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}reviews'])!,
      lapses: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}lapses'])!,
      lastReviewed: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_reviewed']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      fresh: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}fresh'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      wordId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}word_id']),
      phraseId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}phrase_id']),
      spanish: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}spanish'])!,
      english: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}english'])!,
      context: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}context']),
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source']),
    );
  }

  @override
  $VocabCardsTable createAlias(String alias) {
    return $VocabCardsTable(attachedDatabase, alias);
  }
}

class VocabCard extends DataClass implements Insertable<VocabCard> {
  final int step;
  final int? dueDay;
  final int reviews;
  final int lapses;
  final DateTime? lastReviewed;
  final DateTime createdAt;

  /// A new card: true until it is answered right for the first time. Only so
  /// many new cards are practised per day (see AppSettings).
  final bool fresh;
  final int id;

  /// 'word', 'phrase' or 'custom'.
  final String kind;
  final int? wordId;
  final int? phraseId;
  final String spanish;

  /// Short meaning for lists. For custom cards: the accepted answers, split by ';'.
  final String english;

  /// The sentence the card came from (book selections).
  final String? context;
  final String? source;
  const VocabCard({
    required this.step,
    this.dueDay,
    required this.reviews,
    required this.lapses,
    this.lastReviewed,
    required this.createdAt,
    required this.fresh,
    required this.id,
    required this.kind,
    this.wordId,
    this.phraseId,
    required this.spanish,
    required this.english,
    this.context,
    this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['step'] = Variable<int>(step);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    map['reviews'] = Variable<int>(reviews);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastReviewed != null) {
      map['last_reviewed'] = Variable<DateTime>(lastReviewed);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['fresh'] = Variable<bool>(fresh);
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || wordId != null) {
      map['word_id'] = Variable<int>(wordId);
    }
    if (!nullToAbsent || phraseId != null) {
      map['phrase_id'] = Variable<int>(phraseId);
    }
    map['spanish'] = Variable<String>(spanish);
    map['english'] = Variable<String>(english);
    if (!nullToAbsent || context != null) {
      map['context'] = Variable<String>(context);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    return map;
  }

  VocabCardsCompanion toCompanion(bool nullToAbsent) {
    return VocabCardsCompanion(
      step: Value(step),
      dueDay: dueDay == null && nullToAbsent ? const Value.absent() : Value(dueDay),
      reviews: Value(reviews),
      lapses: Value(lapses),
      lastReviewed: lastReviewed == null && nullToAbsent ? const Value.absent() : Value(lastReviewed),
      createdAt: Value(createdAt),
      fresh: Value(fresh),
      id: Value(id),
      kind: Value(kind),
      wordId: wordId == null && nullToAbsent ? const Value.absent() : Value(wordId),
      phraseId: phraseId == null && nullToAbsent ? const Value.absent() : Value(phraseId),
      spanish: Value(spanish),
      english: Value(english),
      context: context == null && nullToAbsent ? const Value.absent() : Value(context),
      source: source == null && nullToAbsent ? const Value.absent() : Value(source),
    );
  }

  factory VocabCard.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VocabCard(
      step: serializer.fromJson<int>(json['step']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      reviews: serializer.fromJson<int>(json['reviews']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastReviewed: serializer.fromJson<DateTime?>(json['lastReviewed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      fresh: serializer.fromJson<bool>(json['fresh']),
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      wordId: serializer.fromJson<int?>(json['wordId']),
      phraseId: serializer.fromJson<int?>(json['phraseId']),
      spanish: serializer.fromJson<String>(json['spanish']),
      english: serializer.fromJson<String>(json['english']),
      context: serializer.fromJson<String?>(json['context']),
      source: serializer.fromJson<String?>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'step': serializer.toJson<int>(step),
      'dueDay': serializer.toJson<int?>(dueDay),
      'reviews': serializer.toJson<int>(reviews),
      'lapses': serializer.toJson<int>(lapses),
      'lastReviewed': serializer.toJson<DateTime?>(lastReviewed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'fresh': serializer.toJson<bool>(fresh),
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'wordId': serializer.toJson<int?>(wordId),
      'phraseId': serializer.toJson<int?>(phraseId),
      'spanish': serializer.toJson<String>(spanish),
      'english': serializer.toJson<String>(english),
      'context': serializer.toJson<String?>(context),
      'source': serializer.toJson<String?>(source),
    };
  }

  VocabCard copyWith({
    int? step,
    Value<int?> dueDay = const Value.absent(),
    int? reviews,
    int? lapses,
    Value<DateTime?> lastReviewed = const Value.absent(),
    DateTime? createdAt,
    bool? fresh,
    int? id,
    String? kind,
    Value<int?> wordId = const Value.absent(),
    Value<int?> phraseId = const Value.absent(),
    String? spanish,
    String? english,
    Value<String?> context = const Value.absent(),
    Value<String?> source = const Value.absent(),
  }) => VocabCard(
    step: step ?? this.step,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    reviews: reviews ?? this.reviews,
    lapses: lapses ?? this.lapses,
    lastReviewed: lastReviewed.present ? lastReviewed.value : this.lastReviewed,
    createdAt: createdAt ?? this.createdAt,
    fresh: fresh ?? this.fresh,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    wordId: wordId.present ? wordId.value : this.wordId,
    phraseId: phraseId.present ? phraseId.value : this.phraseId,
    spanish: spanish ?? this.spanish,
    english: english ?? this.english,
    context: context.present ? context.value : this.context,
    source: source.present ? source.value : this.source,
  );
  VocabCard copyWithCompanion(VocabCardsCompanion data) {
    return VocabCard(
      step: data.step.present ? data.step.value : this.step,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      reviews: data.reviews.present ? data.reviews.value : this.reviews,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastReviewed: data.lastReviewed.present ? data.lastReviewed.value : this.lastReviewed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      fresh: data.fresh.present ? data.fresh.value : this.fresh,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      phraseId: data.phraseId.present ? data.phraseId.value : this.phraseId,
      spanish: data.spanish.present ? data.spanish.value : this.spanish,
      english: data.english.present ? data.english.value : this.english,
      context: data.context.present ? data.context.value : this.context,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VocabCard(')
          ..write('step: $step, ')
          ..write('dueDay: $dueDay, ')
          ..write('reviews: $reviews, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('createdAt: $createdAt, ')
          ..write('fresh: $fresh, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('wordId: $wordId, ')
          ..write('phraseId: $phraseId, ')
          ..write('spanish: $spanish, ')
          ..write('english: $english, ')
          ..write('context: $context, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    step,
    dueDay,
    reviews,
    lapses,
    lastReviewed,
    createdAt,
    fresh,
    id,
    kind,
    wordId,
    phraseId,
    spanish,
    english,
    context,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VocabCard &&
          other.step == this.step &&
          other.dueDay == this.dueDay &&
          other.reviews == this.reviews &&
          other.lapses == this.lapses &&
          other.lastReviewed == this.lastReviewed &&
          other.createdAt == this.createdAt &&
          other.fresh == this.fresh &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.wordId == this.wordId &&
          other.phraseId == this.phraseId &&
          other.spanish == this.spanish &&
          other.english == this.english &&
          other.context == this.context &&
          other.source == this.source);
}

class VocabCardsCompanion extends UpdateCompanion<VocabCard> {
  final Value<int> step;
  final Value<int?> dueDay;
  final Value<int> reviews;
  final Value<int> lapses;
  final Value<DateTime?> lastReviewed;
  final Value<DateTime> createdAt;
  final Value<bool> fresh;
  final Value<int> id;
  final Value<String> kind;
  final Value<int?> wordId;
  final Value<int?> phraseId;
  final Value<String> spanish;
  final Value<String> english;
  final Value<String?> context;
  final Value<String?> source;
  const VocabCardsCompanion({
    this.step = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.reviews = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.fresh = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.wordId = const Value.absent(),
    this.phraseId = const Value.absent(),
    this.spanish = const Value.absent(),
    this.english = const Value.absent(),
    this.context = const Value.absent(),
    this.source = const Value.absent(),
  });
  VocabCardsCompanion.insert({
    this.step = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.reviews = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    required DateTime createdAt,
    this.fresh = const Value.absent(),
    this.id = const Value.absent(),
    required String kind,
    this.wordId = const Value.absent(),
    this.phraseId = const Value.absent(),
    required String spanish,
    required String english,
    this.context = const Value.absent(),
    this.source = const Value.absent(),
  }) : createdAt = Value(createdAt),
       kind = Value(kind),
       spanish = Value(spanish),
       english = Value(english);
  static Insertable<VocabCard> custom({
    Expression<int>? step,
    Expression<int>? dueDay,
    Expression<int>? reviews,
    Expression<int>? lapses,
    Expression<DateTime>? lastReviewed,
    Expression<DateTime>? createdAt,
    Expression<bool>? fresh,
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? wordId,
    Expression<int>? phraseId,
    Expression<String>? spanish,
    Expression<String>? english,
    Expression<String>? context,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (step != null) 'step': step,
      if (dueDay != null) 'due_day': dueDay,
      if (reviews != null) 'reviews': reviews,
      if (lapses != null) 'lapses': lapses,
      if (lastReviewed != null) 'last_reviewed': lastReviewed,
      if (createdAt != null) 'created_at': createdAt,
      if (fresh != null) 'fresh': fresh,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (wordId != null) 'word_id': wordId,
      if (phraseId != null) 'phrase_id': phraseId,
      if (spanish != null) 'spanish': spanish,
      if (english != null) 'english': english,
      if (context != null) 'context': context,
      if (source != null) 'source': source,
    });
  }

  VocabCardsCompanion copyWith({
    Value<int>? step,
    Value<int?>? dueDay,
    Value<int>? reviews,
    Value<int>? lapses,
    Value<DateTime?>? lastReviewed,
    Value<DateTime>? createdAt,
    Value<bool>? fresh,
    Value<int>? id,
    Value<String>? kind,
    Value<int?>? wordId,
    Value<int?>? phraseId,
    Value<String>? spanish,
    Value<String>? english,
    Value<String?>? context,
    Value<String?>? source,
  }) {
    return VocabCardsCompanion(
      step: step ?? this.step,
      dueDay: dueDay ?? this.dueDay,
      reviews: reviews ?? this.reviews,
      lapses: lapses ?? this.lapses,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      createdAt: createdAt ?? this.createdAt,
      fresh: fresh ?? this.fresh,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      wordId: wordId ?? this.wordId,
      phraseId: phraseId ?? this.phraseId,
      spanish: spanish ?? this.spanish,
      english: english ?? this.english,
      context: context ?? this.context,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (reviews.present) {
      map['reviews'] = Variable<int>(reviews.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastReviewed.present) {
      map['last_reviewed'] = Variable<DateTime>(lastReviewed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (fresh.present) {
      map['fresh'] = Variable<bool>(fresh.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (phraseId.present) {
      map['phrase_id'] = Variable<int>(phraseId.value);
    }
    if (spanish.present) {
      map['spanish'] = Variable<String>(spanish.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (context.present) {
      map['context'] = Variable<String>(context.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabCardsCompanion(')
          ..write('step: $step, ')
          ..write('dueDay: $dueDay, ')
          ..write('reviews: $reviews, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('createdAt: $createdAt, ')
          ..write('fresh: $fresh, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('wordId: $wordId, ')
          ..write('phraseId: $phraseId, ')
          ..write('spanish: $spanish, ')
          ..write('english: $english, ')
          ..write('context: $context, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $ConjCardsTable extends ConjCards with TableInfo<$ConjCardsTable, ConjCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConjCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewsMeta = const VerificationMeta('reviews');
  @override
  late final GeneratedColumn<int> reviews = GeneratedColumn<int>(
    'reviews',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReviewedMeta = const VerificationMeta('lastReviewed');
  @override
  late final GeneratedColumn<DateTime> lastReviewed = GeneratedColumn<DateTime>(
    'last_reviewed',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _freshMeta = const VerificationMeta('fresh');
  @override
  late final GeneratedColumn<bool> fresh = GeneratedColumn<bool>(
    'fresh',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("fresh" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _verbIdMeta = const VerificationMeta('verbId');
  @override
  late final GeneratedColumn<int> verbId = GeneratedColumn<int>(
    'verb_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _infinitiveMeta = const VerificationMeta('infinitive');
  @override
  late final GeneratedColumn<String> infinitive = GeneratedColumn<String>(
    'infinitive',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenseMeta = const VerificationMeta('tense');
  @override
  late final GeneratedColumn<String> tense = GeneratedColumn<String>(
    'tense',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    step,
    dueDay,
    reviews,
    lapses,
    lastReviewed,
    createdAt,
    fresh,
    id,
    verbId,
    infinitive,
    tense,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conj_cards';
  @override
  VerificationContext validateIntegrity(Insertable<ConjCard> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('step')) {
      context.handle(_stepMeta, step.isAcceptableOrUnknown(data['step']!, _stepMeta));
    }
    if (data.containsKey('due_day')) {
      context.handle(_dueDayMeta, dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta));
    }
    if (data.containsKey('reviews')) {
      context.handle(_reviewsMeta, reviews.isAcceptableOrUnknown(data['reviews']!, _reviewsMeta));
    }
    if (data.containsKey('lapses')) {
      context.handle(_lapsesMeta, lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta));
    }
    if (data.containsKey('last_reviewed')) {
      context.handle(_lastReviewedMeta, lastReviewed.isAcceptableOrUnknown(data['last_reviewed']!, _lastReviewedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('fresh')) {
      context.handle(_freshMeta, fresh.isAcceptableOrUnknown(data['fresh']!, _freshMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('verb_id')) {
      context.handle(_verbIdMeta, verbId.isAcceptableOrUnknown(data['verb_id']!, _verbIdMeta));
    } else if (isInserting) {
      context.missing(_verbIdMeta);
    }
    if (data.containsKey('infinitive')) {
      context.handle(_infinitiveMeta, infinitive.isAcceptableOrUnknown(data['infinitive']!, _infinitiveMeta));
    } else if (isInserting) {
      context.missing(_infinitiveMeta);
    }
    if (data.containsKey('tense')) {
      context.handle(_tenseMeta, tense.isAcceptableOrUnknown(data['tense']!, _tenseMeta));
    } else if (isInserting) {
      context.missing(_tenseMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConjCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConjCard(
      step: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}step'])!,
      dueDay: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}due_day']),
      reviews: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}reviews'])!,
      lapses: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}lapses'])!,
      lastReviewed: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_reviewed']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      fresh: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}fresh'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      verbId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}verb_id'])!,
      infinitive: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}infinitive'])!,
      tense: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tense'])!,
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source']),
    );
  }

  @override
  $ConjCardsTable createAlias(String alias) {
    return $ConjCardsTable(attachedDatabase, alias);
  }
}

class ConjCard extends DataClass implements Insertable<ConjCard> {
  final int step;
  final int? dueDay;
  final int reviews;
  final int lapses;
  final DateTime? lastReviewed;
  final DateTime createdAt;

  /// A new card: true until it is answered right for the first time. Only so
  /// many new cards are practised per day (see AppSettings).
  final bool fresh;
  final int id;
  final int verbId;
  final String infinitive;
  final String tense;
  final String? source;
  const ConjCard({
    required this.step,
    this.dueDay,
    required this.reviews,
    required this.lapses,
    this.lastReviewed,
    required this.createdAt,
    required this.fresh,
    required this.id,
    required this.verbId,
    required this.infinitive,
    required this.tense,
    this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['step'] = Variable<int>(step);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    map['reviews'] = Variable<int>(reviews);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastReviewed != null) {
      map['last_reviewed'] = Variable<DateTime>(lastReviewed);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['fresh'] = Variable<bool>(fresh);
    map['id'] = Variable<int>(id);
    map['verb_id'] = Variable<int>(verbId);
    map['infinitive'] = Variable<String>(infinitive);
    map['tense'] = Variable<String>(tense);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    return map;
  }

  ConjCardsCompanion toCompanion(bool nullToAbsent) {
    return ConjCardsCompanion(
      step: Value(step),
      dueDay: dueDay == null && nullToAbsent ? const Value.absent() : Value(dueDay),
      reviews: Value(reviews),
      lapses: Value(lapses),
      lastReviewed: lastReviewed == null && nullToAbsent ? const Value.absent() : Value(lastReviewed),
      createdAt: Value(createdAt),
      fresh: Value(fresh),
      id: Value(id),
      verbId: Value(verbId),
      infinitive: Value(infinitive),
      tense: Value(tense),
      source: source == null && nullToAbsent ? const Value.absent() : Value(source),
    );
  }

  factory ConjCard.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConjCard(
      step: serializer.fromJson<int>(json['step']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      reviews: serializer.fromJson<int>(json['reviews']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastReviewed: serializer.fromJson<DateTime?>(json['lastReviewed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      fresh: serializer.fromJson<bool>(json['fresh']),
      id: serializer.fromJson<int>(json['id']),
      verbId: serializer.fromJson<int>(json['verbId']),
      infinitive: serializer.fromJson<String>(json['infinitive']),
      tense: serializer.fromJson<String>(json['tense']),
      source: serializer.fromJson<String?>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'step': serializer.toJson<int>(step),
      'dueDay': serializer.toJson<int?>(dueDay),
      'reviews': serializer.toJson<int>(reviews),
      'lapses': serializer.toJson<int>(lapses),
      'lastReviewed': serializer.toJson<DateTime?>(lastReviewed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'fresh': serializer.toJson<bool>(fresh),
      'id': serializer.toJson<int>(id),
      'verbId': serializer.toJson<int>(verbId),
      'infinitive': serializer.toJson<String>(infinitive),
      'tense': serializer.toJson<String>(tense),
      'source': serializer.toJson<String?>(source),
    };
  }

  ConjCard copyWith({
    int? step,
    Value<int?> dueDay = const Value.absent(),
    int? reviews,
    int? lapses,
    Value<DateTime?> lastReviewed = const Value.absent(),
    DateTime? createdAt,
    bool? fresh,
    int? id,
    int? verbId,
    String? infinitive,
    String? tense,
    Value<String?> source = const Value.absent(),
  }) => ConjCard(
    step: step ?? this.step,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    reviews: reviews ?? this.reviews,
    lapses: lapses ?? this.lapses,
    lastReviewed: lastReviewed.present ? lastReviewed.value : this.lastReviewed,
    createdAt: createdAt ?? this.createdAt,
    fresh: fresh ?? this.fresh,
    id: id ?? this.id,
    verbId: verbId ?? this.verbId,
    infinitive: infinitive ?? this.infinitive,
    tense: tense ?? this.tense,
    source: source.present ? source.value : this.source,
  );
  ConjCard copyWithCompanion(ConjCardsCompanion data) {
    return ConjCard(
      step: data.step.present ? data.step.value : this.step,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      reviews: data.reviews.present ? data.reviews.value : this.reviews,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastReviewed: data.lastReviewed.present ? data.lastReviewed.value : this.lastReviewed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      fresh: data.fresh.present ? data.fresh.value : this.fresh,
      id: data.id.present ? data.id.value : this.id,
      verbId: data.verbId.present ? data.verbId.value : this.verbId,
      infinitive: data.infinitive.present ? data.infinitive.value : this.infinitive,
      tense: data.tense.present ? data.tense.value : this.tense,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConjCard(')
          ..write('step: $step, ')
          ..write('dueDay: $dueDay, ')
          ..write('reviews: $reviews, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('createdAt: $createdAt, ')
          ..write('fresh: $fresh, ')
          ..write('id: $id, ')
          ..write('verbId: $verbId, ')
          ..write('infinitive: $infinitive, ')
          ..write('tense: $tense, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(step, dueDay, reviews, lapses, lastReviewed, createdAt, fresh, id, verbId, infinitive, tense, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConjCard &&
          other.step == this.step &&
          other.dueDay == this.dueDay &&
          other.reviews == this.reviews &&
          other.lapses == this.lapses &&
          other.lastReviewed == this.lastReviewed &&
          other.createdAt == this.createdAt &&
          other.fresh == this.fresh &&
          other.id == this.id &&
          other.verbId == this.verbId &&
          other.infinitive == this.infinitive &&
          other.tense == this.tense &&
          other.source == this.source);
}

class ConjCardsCompanion extends UpdateCompanion<ConjCard> {
  final Value<int> step;
  final Value<int?> dueDay;
  final Value<int> reviews;
  final Value<int> lapses;
  final Value<DateTime?> lastReviewed;
  final Value<DateTime> createdAt;
  final Value<bool> fresh;
  final Value<int> id;
  final Value<int> verbId;
  final Value<String> infinitive;
  final Value<String> tense;
  final Value<String?> source;
  const ConjCardsCompanion({
    this.step = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.reviews = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.fresh = const Value.absent(),
    this.id = const Value.absent(),
    this.verbId = const Value.absent(),
    this.infinitive = const Value.absent(),
    this.tense = const Value.absent(),
    this.source = const Value.absent(),
  });
  ConjCardsCompanion.insert({
    this.step = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.reviews = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    required DateTime createdAt,
    this.fresh = const Value.absent(),
    this.id = const Value.absent(),
    required int verbId,
    required String infinitive,
    required String tense,
    this.source = const Value.absent(),
  }) : createdAt = Value(createdAt),
       verbId = Value(verbId),
       infinitive = Value(infinitive),
       tense = Value(tense);
  static Insertable<ConjCard> custom({
    Expression<int>? step,
    Expression<int>? dueDay,
    Expression<int>? reviews,
    Expression<int>? lapses,
    Expression<DateTime>? lastReviewed,
    Expression<DateTime>? createdAt,
    Expression<bool>? fresh,
    Expression<int>? id,
    Expression<int>? verbId,
    Expression<String>? infinitive,
    Expression<String>? tense,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (step != null) 'step': step,
      if (dueDay != null) 'due_day': dueDay,
      if (reviews != null) 'reviews': reviews,
      if (lapses != null) 'lapses': lapses,
      if (lastReviewed != null) 'last_reviewed': lastReviewed,
      if (createdAt != null) 'created_at': createdAt,
      if (fresh != null) 'fresh': fresh,
      if (id != null) 'id': id,
      if (verbId != null) 'verb_id': verbId,
      if (infinitive != null) 'infinitive': infinitive,
      if (tense != null) 'tense': tense,
      if (source != null) 'source': source,
    });
  }

  ConjCardsCompanion copyWith({
    Value<int>? step,
    Value<int?>? dueDay,
    Value<int>? reviews,
    Value<int>? lapses,
    Value<DateTime?>? lastReviewed,
    Value<DateTime>? createdAt,
    Value<bool>? fresh,
    Value<int>? id,
    Value<int>? verbId,
    Value<String>? infinitive,
    Value<String>? tense,
    Value<String?>? source,
  }) {
    return ConjCardsCompanion(
      step: step ?? this.step,
      dueDay: dueDay ?? this.dueDay,
      reviews: reviews ?? this.reviews,
      lapses: lapses ?? this.lapses,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      createdAt: createdAt ?? this.createdAt,
      fresh: fresh ?? this.fresh,
      id: id ?? this.id,
      verbId: verbId ?? this.verbId,
      infinitive: infinitive ?? this.infinitive,
      tense: tense ?? this.tense,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (reviews.present) {
      map['reviews'] = Variable<int>(reviews.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastReviewed.present) {
      map['last_reviewed'] = Variable<DateTime>(lastReviewed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (fresh.present) {
      map['fresh'] = Variable<bool>(fresh.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (verbId.present) {
      map['verb_id'] = Variable<int>(verbId.value);
    }
    if (infinitive.present) {
      map['infinitive'] = Variable<String>(infinitive.value);
    }
    if (tense.present) {
      map['tense'] = Variable<String>(tense.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConjCardsCompanion(')
          ..write('step: $step, ')
          ..write('dueDay: $dueDay, ')
          ..write('reviews: $reviews, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('createdAt: $createdAt, ')
          ..write('fresh: $fresh, ')
          ..write('id: $id, ')
          ..write('verbId: $verbId, ')
          ..write('infinitive: $infinitive, ')
          ..write('tense: $tense, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogTable extends ReviewLog with TableInfo<$ReviewLogTable, ReviewLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _cardTypeMeta = const VerificationMeta('cardType');
  @override
  late final GeneratedColumn<String> cardType = GeneratedColumn<String>(
    'card_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta('correct');
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("correct" IN (0, 1))'),
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta('reviewedAt');
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wasFreshMeta = const VerificationMeta('wasFresh');
  @override
  late final GeneratedColumn<bool> wasFresh = GeneratedColumn<bool>(
    'was_fresh',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("was_fresh" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, cardType, cardId, day, correct, reviewedAt, wasFresh];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_log';
  @override
  VerificationContext validateIntegrity(Insertable<ReviewLogData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_type')) {
      context.handle(_cardTypeMeta, cardType.isAcceptableOrUnknown(data['card_type']!, _cardTypeMeta));
    } else if (isInserting) {
      context.missing(_cardTypeMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(_cardIdMeta, cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta));
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(_correctMeta, correct.isAcceptableOrUnknown(data['correct']!, _correctMeta));
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(_reviewedAtMeta, reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta));
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('was_fresh')) {
      context.handle(_wasFreshMeta, wasFresh.isAcceptableOrUnknown(data['was_fresh']!, _wasFreshMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogData(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cardType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}card_type'])!,
      cardId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}card_id'])!,
      day: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}day'])!,
      correct: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}correct'])!,
      reviewedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}reviewed_at'])!,
      wasFresh: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}was_fresh'])!,
    );
  }

  @override
  $ReviewLogTable createAlias(String alias) {
    return $ReviewLogTable(attachedDatabase, alias);
  }
}

class ReviewLogData extends DataClass implements Insertable<ReviewLogData> {
  final int id;

  /// 'vocab' or 'conj'.
  final String cardType;
  final int cardId;
  final int day;
  final bool correct;
  final DateTime reviewedAt;

  /// Whether the card was new (fresh) when it was answered, so today's new
  /// cards can be counted.
  final bool wasFresh;
  const ReviewLogData({
    required this.id,
    required this.cardType,
    required this.cardId,
    required this.day,
    required this.correct,
    required this.reviewedAt,
    required this.wasFresh,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_type'] = Variable<String>(cardType);
    map['card_id'] = Variable<int>(cardId);
    map['day'] = Variable<int>(day);
    map['correct'] = Variable<bool>(correct);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    map['was_fresh'] = Variable<bool>(wasFresh);
    return map;
  }

  ReviewLogCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogCompanion(
      id: Value(id),
      cardType: Value(cardType),
      cardId: Value(cardId),
      day: Value(day),
      correct: Value(correct),
      reviewedAt: Value(reviewedAt),
      wasFresh: Value(wasFresh),
    );
  }

  factory ReviewLogData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogData(
      id: serializer.fromJson<int>(json['id']),
      cardType: serializer.fromJson<String>(json['cardType']),
      cardId: serializer.fromJson<int>(json['cardId']),
      day: serializer.fromJson<int>(json['day']),
      correct: serializer.fromJson<bool>(json['correct']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      wasFresh: serializer.fromJson<bool>(json['wasFresh']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardType': serializer.toJson<String>(cardType),
      'cardId': serializer.toJson<int>(cardId),
      'day': serializer.toJson<int>(day),
      'correct': serializer.toJson<bool>(correct),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'wasFresh': serializer.toJson<bool>(wasFresh),
    };
  }

  ReviewLogData copyWith({
    int? id,
    String? cardType,
    int? cardId,
    int? day,
    bool? correct,
    DateTime? reviewedAt,
    bool? wasFresh,
  }) => ReviewLogData(
    id: id ?? this.id,
    cardType: cardType ?? this.cardType,
    cardId: cardId ?? this.cardId,
    day: day ?? this.day,
    correct: correct ?? this.correct,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    wasFresh: wasFresh ?? this.wasFresh,
  );
  ReviewLogData copyWithCompanion(ReviewLogCompanion data) {
    return ReviewLogData(
      id: data.id.present ? data.id.value : this.id,
      cardType: data.cardType.present ? data.cardType.value : this.cardType,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      day: data.day.present ? data.day.value : this.day,
      correct: data.correct.present ? data.correct.value : this.correct,
      reviewedAt: data.reviewedAt.present ? data.reviewedAt.value : this.reviewedAt,
      wasFresh: data.wasFresh.present ? data.wasFresh.value : this.wasFresh,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogData(')
          ..write('id: $id, ')
          ..write('cardType: $cardType, ')
          ..write('cardId: $cardId, ')
          ..write('day: $day, ')
          ..write('correct: $correct, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('wasFresh: $wasFresh')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cardType, cardId, day, correct, reviewedAt, wasFresh);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogData &&
          other.id == this.id &&
          other.cardType == this.cardType &&
          other.cardId == this.cardId &&
          other.day == this.day &&
          other.correct == this.correct &&
          other.reviewedAt == this.reviewedAt &&
          other.wasFresh == this.wasFresh);
}

class ReviewLogCompanion extends UpdateCompanion<ReviewLogData> {
  final Value<int> id;
  final Value<String> cardType;
  final Value<int> cardId;
  final Value<int> day;
  final Value<bool> correct;
  final Value<DateTime> reviewedAt;
  final Value<bool> wasFresh;
  const ReviewLogCompanion({
    this.id = const Value.absent(),
    this.cardType = const Value.absent(),
    this.cardId = const Value.absent(),
    this.day = const Value.absent(),
    this.correct = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.wasFresh = const Value.absent(),
  });
  ReviewLogCompanion.insert({
    this.id = const Value.absent(),
    required String cardType,
    required int cardId,
    required int day,
    required bool correct,
    required DateTime reviewedAt,
    this.wasFresh = const Value.absent(),
  }) : cardType = Value(cardType),
       cardId = Value(cardId),
       day = Value(day),
       correct = Value(correct),
       reviewedAt = Value(reviewedAt);
  static Insertable<ReviewLogData> custom({
    Expression<int>? id,
    Expression<String>? cardType,
    Expression<int>? cardId,
    Expression<int>? day,
    Expression<bool>? correct,
    Expression<DateTime>? reviewedAt,
    Expression<bool>? wasFresh,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardType != null) 'card_type': cardType,
      if (cardId != null) 'card_id': cardId,
      if (day != null) 'day': day,
      if (correct != null) 'correct': correct,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (wasFresh != null) 'was_fresh': wasFresh,
    });
  }

  ReviewLogCompanion copyWith({
    Value<int>? id,
    Value<String>? cardType,
    Value<int>? cardId,
    Value<int>? day,
    Value<bool>? correct,
    Value<DateTime>? reviewedAt,
    Value<bool>? wasFresh,
  }) {
    return ReviewLogCompanion(
      id: id ?? this.id,
      cardType: cardType ?? this.cardType,
      cardId: cardId ?? this.cardId,
      day: day ?? this.day,
      correct: correct ?? this.correct,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      wasFresh: wasFresh ?? this.wasFresh,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardType.present) {
      map['card_type'] = Variable<String>(cardType.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (wasFresh.present) {
      map['was_fresh'] = Variable<bool>(wasFresh.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogCompanion(')
          ..write('id: $id, ')
          ..write('cardType: $cardType, ')
          ..write('cardId: $cardId, ')
          ..write('day: $day, ')
          ..write('correct: $correct, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('wasFresh: $wasFresh')
          ..write(')'))
        .toString();
  }
}

class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta('progress');
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _starterIdMeta = const VerificationMeta('starterId');
  @override
  late final GeneratedColumn<int> starterId = GeneratedColumn<int>(
    'starter_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta('lastOpenedAt');
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    author,
    format,
    fileName,
    position,
    progress,
    starterId,
    addedAt,
    lastOpenedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(Insertable<Book> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(_authorMeta, author.isAcceptableOrUnknown(data['author']!, _authorMeta));
    }
    if (data.containsKey('format')) {
      context.handle(_formatMeta, format.isAcceptableOrUnknown(data['format']!, _formatMeta));
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta, fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta, position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    if (data.containsKey('progress')) {
      context.handle(_progressMeta, progress.isAcceptableOrUnknown(data['progress']!, _progressMeta));
    }
    if (data.containsKey('starter_id')) {
      context.handle(_starterIdMeta, starterId.isAcceptableOrUnknown(data['starter_id']!, _starterIdMeta));
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta, addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(_lastOpenedAtMeta, lastOpenedAt.isAcceptableOrUnknown(data['last_opened_at']!, _lastOpenedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      author: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}author']),
      format: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}format'])!,
      fileName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_name'])!,
      position: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      progress: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}progress'])!,
      starterId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}starter_id']),
      addedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}added_at'])!,
      lastOpenedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_opened_at']),
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }
}

class Book extends DataClass implements Insertable<Book> {
  final int id;
  final String title;
  final String? author;

  /// 'txt', 'epub' or 'pdf'.
  final String format;

  /// File name inside the app's books folder.
  final String fileName;

  /// PDF: page number (1-based). EPUB/TXT: character offset of the first
  /// character on the page (stable when the text size changes).
  final int position;
  final double progress;
  final int? starterId;
  final DateTime addedAt;
  final DateTime? lastOpenedAt;
  const Book({
    required this.id,
    required this.title,
    this.author,
    required this.format,
    required this.fileName,
    required this.position,
    required this.progress,
    this.starterId,
    required this.addedAt,
    this.lastOpenedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    map['format'] = Variable<String>(format);
    map['file_name'] = Variable<String>(fileName);
    map['position'] = Variable<int>(position);
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || starterId != null) {
      map['starter_id'] = Variable<int>(starterId);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      id: Value(id),
      title: Value(title),
      author: author == null && nullToAbsent ? const Value.absent() : Value(author),
      format: Value(format),
      fileName: Value(fileName),
      position: Value(position),
      progress: Value(progress),
      starterId: starterId == null && nullToAbsent ? const Value.absent() : Value(starterId),
      addedAt: Value(addedAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent ? const Value.absent() : Value(lastOpenedAt),
    );
  }

  factory Book.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String?>(json['author']),
      format: serializer.fromJson<String>(json['format']),
      fileName: serializer.fromJson<String>(json['fileName']),
      position: serializer.fromJson<int>(json['position']),
      progress: serializer.fromJson<double>(json['progress']),
      starterId: serializer.fromJson<int?>(json['starterId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String?>(author),
      'format': serializer.toJson<String>(format),
      'fileName': serializer.toJson<String>(fileName),
      'position': serializer.toJson<int>(position),
      'progress': serializer.toJson<double>(progress),
      'starterId': serializer.toJson<int?>(starterId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
    };
  }

  Book copyWith({
    int? id,
    String? title,
    Value<String?> author = const Value.absent(),
    String? format,
    String? fileName,
    int? position,
    double? progress,
    Value<int?> starterId = const Value.absent(),
    DateTime? addedAt,
    Value<DateTime?> lastOpenedAt = const Value.absent(),
  }) => Book(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author.present ? author.value : this.author,
    format: format ?? this.format,
    fileName: fileName ?? this.fileName,
    position: position ?? this.position,
    progress: progress ?? this.progress,
    starterId: starterId.present ? starterId.value : this.starterId,
    addedAt: addedAt ?? this.addedAt,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
  );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      format: data.format.present ? data.format.value : this.format,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      position: data.position.present ? data.position.value : this.position,
      progress: data.progress.present ? data.progress.value : this.progress,
      starterId: data.starterId.present ? data.starterId.value : this.starterId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastOpenedAt: data.lastOpenedAt.present ? data.lastOpenedAt.value : this.lastOpenedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('format: $format, ')
          ..write('fileName: $fileName, ')
          ..write('position: $position, ')
          ..write('progress: $progress, ')
          ..write('starterId: $starterId, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, author, format, fileName, position, progress, starterId, addedAt, lastOpenedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.id == this.id &&
          other.title == this.title &&
          other.author == this.author &&
          other.format == this.format &&
          other.fileName == this.fileName &&
          other.position == this.position &&
          other.progress == this.progress &&
          other.starterId == this.starterId &&
          other.addedAt == this.addedAt &&
          other.lastOpenedAt == this.lastOpenedAt);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> author;
  final Value<String> format;
  final Value<String> fileName;
  final Value<int> position;
  final Value<double> progress;
  final Value<int?> starterId;
  final Value<DateTime> addedAt;
  final Value<DateTime?> lastOpenedAt;
  const BooksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.format = const Value.absent(),
    this.fileName = const Value.absent(),
    this.position = const Value.absent(),
    this.progress = const Value.absent(),
    this.starterId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
  });
  BooksCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.author = const Value.absent(),
    required String format,
    required String fileName,
    this.position = const Value.absent(),
    this.progress = const Value.absent(),
    this.starterId = const Value.absent(),
    required DateTime addedAt,
    this.lastOpenedAt = const Value.absent(),
  }) : title = Value(title),
       format = Value(format),
       fileName = Value(fileName),
       addedAt = Value(addedAt);
  static Insertable<Book> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? format,
    Expression<String>? fileName,
    Expression<int>? position,
    Expression<double>? progress,
    Expression<int>? starterId,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? lastOpenedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (format != null) 'format': format,
      if (fileName != null) 'file_name': fileName,
      if (position != null) 'position': position,
      if (progress != null) 'progress': progress,
      if (starterId != null) 'starter_id': starterId,
      if (addedAt != null) 'added_at': addedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
    });
  }

  BooksCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String?>? author,
    Value<String>? format,
    Value<String>? fileName,
    Value<int>? position,
    Value<double>? progress,
    Value<int?>? starterId,
    Value<DateTime>? addedAt,
    Value<DateTime?>? lastOpenedAt,
  }) {
    return BooksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      format: format ?? this.format,
      fileName: fileName ?? this.fileName,
      position: position ?? this.position,
      progress: progress ?? this.progress,
      starterId: starterId ?? this.starterId,
      addedAt: addedAt ?? this.addedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (starterId.present) {
      map['starter_id'] = Variable<int>(starterId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('format: $format, ')
          ..write('fileName: $fileName, ')
          ..write('position: $position, ')
          ..write('progress: $progress, ')
          ..write('starterId: $starterId, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt')
          ..write(')'))
        .toString();
  }
}

class $NoteTabsTable extends NoteTabs with TableInfo<$NoteTabsTable, NoteTab> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteTabsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  @override
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, body, ord, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_tabs';
  @override
  VerificationContext validateIntegrity(Insertable<NoteTab> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('ord')) {
      context.handle(_ordMeta, ord.isAcceptableOrUnknown(data['ord']!, _ordMeta));
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteTab map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteTab(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      ord: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ord'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $NoteTabsTable createAlias(String alias) {
    return $NoteTabsTable(attachedDatabase, alias);
  }
}

class NoteTab extends DataClass implements Insertable<NoteTab> {
  final int id;
  final String title;
  final String body;
  final int ord;
  final DateTime updatedAt;
  const NoteTab({
    required this.id,
    required this.title,
    required this.body,
    required this.ord,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['ord'] = Variable<int>(ord);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NoteTabsCompanion toCompanion(bool nullToAbsent) {
    return NoteTabsCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      ord: Value(ord),
      updatedAt: Value(updatedAt),
    );
  }

  factory NoteTab.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteTab(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      ord: serializer.fromJson<int>(json['ord']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'ord': serializer.toJson<int>(ord),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NoteTab copyWith({int? id, String? title, String? body, int? ord, DateTime? updatedAt}) => NoteTab(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    ord: ord ?? this.ord,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NoteTab copyWithCompanion(NoteTabsCompanion data) {
    return NoteTab(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      ord: data.ord.present ? data.ord.value : this.ord,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteTab(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('ord: $ord, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, body, ord, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteTab &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.ord == this.ord &&
          other.updatedAt == this.updatedAt);
}

class NoteTabsCompanion extends UpdateCompanion<NoteTab> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> body;
  final Value<int> ord;
  final Value<DateTime> updatedAt;
  const NoteTabsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.ord = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  NoteTabsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.body = const Value.absent(),
    required int ord,
    required DateTime updatedAt,
  }) : title = Value(title),
       ord = Value(ord),
       updatedAt = Value(updatedAt);
  static Insertable<NoteTab> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<int>? ord,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (ord != null) 'ord': ord,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  NoteTabsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? body,
    Value<int>? ord,
    Value<DateTime>? updatedAt,
  }) {
    return NoteTabsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      ord: ord ?? this.ord,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteTabsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('ord: $ord, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$UserDb extends GeneratedDatabase {
  _$UserDb(QueryExecutor e) : super(e);
  $UserDbManager get managers => $UserDbManager(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $VocabCardsTable vocabCards = $VocabCardsTable(this);
  late final $ConjCardsTable conjCards = $ConjCardsTable(this);
  late final $ReviewLogTable reviewLog = $ReviewLogTable(this);
  late final $BooksTable books = $BooksTable(this);
  late final $NoteTabsTable noteTabs = $NoteTabsTable(this);
  late final Index conjCardsVerbTense = Index(
    'conj_cards_verb_tense',
    'CREATE UNIQUE INDEX conj_cards_verb_tense ON conj_cards (verb_id, tense)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settings,
    vocabCards,
    conjCards,
    reviewLog,
    books,
    noteTabs,
    conjCardsVerbTense,
  ];
}

typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$UserDb, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer extends Composer<_$UserDb, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer extends Composer<_$UserDb, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$UserDb, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$UserDb db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String name,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(name: name, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$UserDb, $SettingsTable, Setting>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$UserDb, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$VocabCardsTableCreateCompanionBuilder = VocabCardsCompanion Function({
  Value<int> step,
  Value<int?> dueDay,
  Value<int> reviews,
  Value<int> lapses,
  Value<DateTime?> lastReviewed,
  required DateTime createdAt,
  Value<bool> fresh,
  Value<int> id,
  required String kind,
  Value<int?> wordId,
  Value<int?> phraseId,
  required String spanish,
  required String english,
  Value<String?> context,
  Value<String?> source,
});
typedef $$VocabCardsTableUpdateCompanionBuilder = VocabCardsCompanion Function({
  Value<int> step,
  Value<int?> dueDay,
  Value<int> reviews,
  Value<int> lapses,
  Value<DateTime?> lastReviewed,
  Value<DateTime> createdAt,
  Value<bool> fresh,
  Value<int> id,
  Value<String> kind,
  Value<int?> wordId,
  Value<int?> phraseId,
  Value<String> spanish,
  Value<String> english,
  Value<String?> context,
  Value<String?> source,
});

class $$VocabCardsTableFilterComposer extends Composer<_$UserDb, $VocabCardsTable> {
  $$VocabCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get step => $composableBuilder(column: $table.step, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reviews =>
      $composableBuilder(column: $table.reviews, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReviewed =>
      $composableBuilder(column: $table.lastReviewed, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get fresh => $composableBuilder(column: $table.fresh, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get phraseId =>
      $composableBuilder(column: $table.phraseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spanish =>
      $composableBuilder(column: $table.spanish, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get context =>
      $composableBuilder(column: $table.context, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));
}

class $$VocabCardsTableOrderingComposer extends Composer<_$UserDb, $VocabCardsTable> {
  $$VocabCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reviews =>
      $composableBuilder(column: $table.reviews, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReviewed =>
      $composableBuilder(column: $table.lastReviewed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get fresh =>
      $composableBuilder(column: $table.fresh, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get phraseId =>
      $composableBuilder(column: $table.phraseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spanish =>
      $composableBuilder(column: $table.spanish, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get context =>
      $composableBuilder(column: $table.context, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));
}

class $$VocabCardsTableAnnotationComposer extends Composer<_$UserDb, $VocabCardsTable> {
  $$VocabCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get step => $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<int> get dueDay => $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get reviews => $composableBuilder(column: $table.reviews, builder: (column) => column);

  GeneratedColumn<int> get lapses => $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewed =>
      $composableBuilder(column: $table.lastReviewed, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get fresh => $composableBuilder(column: $table.fresh, builder: (column) => column);

  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get wordId => $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<int> get phraseId => $composableBuilder(column: $table.phraseId, builder: (column) => column);

  GeneratedColumn<String> get spanish => $composableBuilder(column: $table.spanish, builder: (column) => column);

  GeneratedColumn<String> get english => $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<String> get context => $composableBuilder(column: $table.context, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$VocabCardsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $VocabCardsTable,
          VocabCard,
          $$VocabCardsTableFilterComposer,
          $$VocabCardsTableOrderingComposer,
          $$VocabCardsTableAnnotationComposer,
          $$VocabCardsTableCreateCompanionBuilder,
          $$VocabCardsTableUpdateCompanionBuilder,
          (VocabCard, BaseReferences<_$UserDb, $VocabCardsTable, VocabCard>),
          VocabCard,
          PrefetchHooks Function()
        > {
  $$VocabCardsTableTableManager(_$UserDb db, $VocabCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$VocabCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$VocabCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$VocabCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> step = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int> reviews = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReviewed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> fresh = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> wordId = const Value.absent(),
                Value<int?> phraseId = const Value.absent(),
                Value<String> spanish = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<String?> context = const Value.absent(),
                Value<String?> source = const Value.absent(),
              }) => VocabCardsCompanion(
                step: step,
                dueDay: dueDay,
                reviews: reviews,
                lapses: lapses,
                lastReviewed: lastReviewed,
                createdAt: createdAt,
                fresh: fresh,
                id: id,
                kind: kind,
                wordId: wordId,
                phraseId: phraseId,
                spanish: spanish,
                english: english,
                context: context,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> step = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int> reviews = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReviewed = const Value.absent(),
                required DateTime createdAt,
                Value<bool> fresh = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String kind,
                Value<int?> wordId = const Value.absent(),
                Value<int?> phraseId = const Value.absent(),
                required String spanish,
                required String english,
                Value<String?> context = const Value.absent(),
                Value<String?> source = const Value.absent(),
              }) => VocabCardsCompanion.insert(
                step: step,
                dueDay: dueDay,
                reviews: reviews,
                lapses: lapses,
                lastReviewed: lastReviewed,
                createdAt: createdAt,
                fresh: fresh,
                id: id,
                kind: kind,
                wordId: wordId,
                phraseId: phraseId,
                spanish: spanish,
                english: english,
                context: context,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VocabCardsTable, VocabCard>(table),
                  BaseReferences<_$UserDb, $VocabCardsTable, VocabCard>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VocabCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $VocabCardsTable,
      VocabCard,
      $$VocabCardsTableFilterComposer,
      $$VocabCardsTableOrderingComposer,
      $$VocabCardsTableAnnotationComposer,
      $$VocabCardsTableCreateCompanionBuilder,
      $$VocabCardsTableUpdateCompanionBuilder,
      (VocabCard, BaseReferences<_$UserDb, $VocabCardsTable, VocabCard>),
      VocabCard,
      PrefetchHooks Function()
    >;
typedef $$ConjCardsTableCreateCompanionBuilder = ConjCardsCompanion Function({
  Value<int> step,
  Value<int?> dueDay,
  Value<int> reviews,
  Value<int> lapses,
  Value<DateTime?> lastReviewed,
  required DateTime createdAt,
  Value<bool> fresh,
  Value<int> id,
  required int verbId,
  required String infinitive,
  required String tense,
  Value<String?> source,
});
typedef $$ConjCardsTableUpdateCompanionBuilder = ConjCardsCompanion Function({
  Value<int> step,
  Value<int?> dueDay,
  Value<int> reviews,
  Value<int> lapses,
  Value<DateTime?> lastReviewed,
  Value<DateTime> createdAt,
  Value<bool> fresh,
  Value<int> id,
  Value<int> verbId,
  Value<String> infinitive,
  Value<String> tense,
  Value<String?> source,
});

class $$ConjCardsTableFilterComposer extends Composer<_$UserDb, $ConjCardsTable> {
  $$ConjCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get step => $composableBuilder(column: $table.step, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reviews =>
      $composableBuilder(column: $table.reviews, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReviewed =>
      $composableBuilder(column: $table.lastReviewed, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get fresh => $composableBuilder(column: $table.fresh, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verbId =>
      $composableBuilder(column: $table.verbId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get infinitive =>
      $composableBuilder(column: $table.infinitive, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tense =>
      $composableBuilder(column: $table.tense, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));
}

class $$ConjCardsTableOrderingComposer extends Composer<_$UserDb, $ConjCardsTable> {
  $$ConjCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reviews =>
      $composableBuilder(column: $table.reviews, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReviewed =>
      $composableBuilder(column: $table.lastReviewed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get fresh =>
      $composableBuilder(column: $table.fresh, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verbId =>
      $composableBuilder(column: $table.verbId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get infinitive =>
      $composableBuilder(column: $table.infinitive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tense =>
      $composableBuilder(column: $table.tense, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));
}

class $$ConjCardsTableAnnotationComposer extends Composer<_$UserDb, $ConjCardsTable> {
  $$ConjCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get step => $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<int> get dueDay => $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get reviews => $composableBuilder(column: $table.reviews, builder: (column) => column);

  GeneratedColumn<int> get lapses => $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewed =>
      $composableBuilder(column: $table.lastReviewed, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get fresh => $composableBuilder(column: $table.fresh, builder: (column) => column);

  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get verbId => $composableBuilder(column: $table.verbId, builder: (column) => column);

  GeneratedColumn<String> get infinitive => $composableBuilder(column: $table.infinitive, builder: (column) => column);

  GeneratedColumn<String> get tense => $composableBuilder(column: $table.tense, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$ConjCardsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $ConjCardsTable,
          ConjCard,
          $$ConjCardsTableFilterComposer,
          $$ConjCardsTableOrderingComposer,
          $$ConjCardsTableAnnotationComposer,
          $$ConjCardsTableCreateCompanionBuilder,
          $$ConjCardsTableUpdateCompanionBuilder,
          (ConjCard, BaseReferences<_$UserDb, $ConjCardsTable, ConjCard>),
          ConjCard,
          PrefetchHooks Function()
        > {
  $$ConjCardsTableTableManager(_$UserDb db, $ConjCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ConjCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ConjCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ConjCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> step = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int> reviews = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReviewed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> fresh = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> verbId = const Value.absent(),
                Value<String> infinitive = const Value.absent(),
                Value<String> tense = const Value.absent(),
                Value<String?> source = const Value.absent(),
              }) => ConjCardsCompanion(
                step: step,
                dueDay: dueDay,
                reviews: reviews,
                lapses: lapses,
                lastReviewed: lastReviewed,
                createdAt: createdAt,
                fresh: fresh,
                id: id,
                verbId: verbId,
                infinitive: infinitive,
                tense: tense,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> step = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int> reviews = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReviewed = const Value.absent(),
                required DateTime createdAt,
                Value<bool> fresh = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int verbId,
                required String infinitive,
                required String tense,
                Value<String?> source = const Value.absent(),
              }) => ConjCardsCompanion.insert(
                step: step,
                dueDay: dueDay,
                reviews: reviews,
                lapses: lapses,
                lastReviewed: lastReviewed,
                createdAt: createdAt,
                fresh: fresh,
                id: id,
                verbId: verbId,
                infinitive: infinitive,
                tense: tense,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConjCardsTable, ConjCard>(table),
                  BaseReferences<_$UserDb, $ConjCardsTable, ConjCard>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConjCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $ConjCardsTable,
      ConjCard,
      $$ConjCardsTableFilterComposer,
      $$ConjCardsTableOrderingComposer,
      $$ConjCardsTableAnnotationComposer,
      $$ConjCardsTableCreateCompanionBuilder,
      $$ConjCardsTableUpdateCompanionBuilder,
      (ConjCard, BaseReferences<_$UserDb, $ConjCardsTable, ConjCard>),
      ConjCard,
      PrefetchHooks Function()
    >;
typedef $$ReviewLogTableCreateCompanionBuilder = ReviewLogCompanion Function({
  Value<int> id,
  required String cardType,
  required int cardId,
  required int day,
  required bool correct,
  required DateTime reviewedAt,
  Value<bool> wasFresh,
});
typedef $$ReviewLogTableUpdateCompanionBuilder = ReviewLogCompanion Function({
  Value<int> id,
  Value<String> cardType,
  Value<int> cardId,
  Value<int> day,
  Value<bool> correct,
  Value<DateTime> reviewedAt,
  Value<bool> wasFresh,
});

class $$ReviewLogTableFilterComposer extends Composer<_$UserDb, $ReviewLogTable> {
  $$ReviewLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get reviewedAt =>
      $composableBuilder(column: $table.reviewedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get wasFresh =>
      $composableBuilder(column: $table.wasFresh, builder: (column) => ColumnFilters(column));
}

class $$ReviewLogTableOrderingComposer extends Composer<_$UserDb, $ReviewLogTable> {
  $$ReviewLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get reviewedAt =>
      $composableBuilder(column: $table.reviewedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get wasFresh =>
      $composableBuilder(column: $table.wasFresh, builder: (column) => ColumnOrderings(column));
}

class $$ReviewLogTableAnnotationComposer extends Composer<_$UserDb, $ReviewLogTable> {
  $$ReviewLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardType => $composableBuilder(column: $table.cardType, builder: (column) => column);

  GeneratedColumn<int> get cardId => $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get correct => $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt =>
      $composableBuilder(column: $table.reviewedAt, builder: (column) => column);

  GeneratedColumn<bool> get wasFresh => $composableBuilder(column: $table.wasFresh, builder: (column) => column);
}

class $$ReviewLogTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $ReviewLogTable,
          ReviewLogData,
          $$ReviewLogTableFilterComposer,
          $$ReviewLogTableOrderingComposer,
          $$ReviewLogTableAnnotationComposer,
          $$ReviewLogTableCreateCompanionBuilder,
          $$ReviewLogTableUpdateCompanionBuilder,
          (ReviewLogData, BaseReferences<_$UserDb, $ReviewLogTable, ReviewLogData>),
          ReviewLogData,
          PrefetchHooks Function()
        > {
  $$ReviewLogTableTableManager(_$UserDb db, $ReviewLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ReviewLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ReviewLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ReviewLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> cardType = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<bool> wasFresh = const Value.absent(),
              }) => ReviewLogCompanion(
                id: id,
                cardType: cardType,
                cardId: cardId,
                day: day,
                correct: correct,
                reviewedAt: reviewedAt,
                wasFresh: wasFresh,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String cardType,
                required int cardId,
                required int day,
                required bool correct,
                required DateTime reviewedAt,
                Value<bool> wasFresh = const Value.absent(),
              }) => ReviewLogCompanion.insert(
                id: id,
                cardType: cardType,
                cardId: cardId,
                day: day,
                correct: correct,
                reviewedAt: reviewedAt,
                wasFresh: wasFresh,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogTable, ReviewLogData>(table),
                  BaseReferences<_$UserDb, $ReviewLogTable, ReviewLogData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewLogTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $ReviewLogTable,
      ReviewLogData,
      $$ReviewLogTableFilterComposer,
      $$ReviewLogTableOrderingComposer,
      $$ReviewLogTableAnnotationComposer,
      $$ReviewLogTableCreateCompanionBuilder,
      $$ReviewLogTableUpdateCompanionBuilder,
      (ReviewLogData, BaseReferences<_$UserDb, $ReviewLogTable, ReviewLogData>),
      ReviewLogData,
      PrefetchHooks Function()
    >;
typedef $$BooksTableCreateCompanionBuilder = BooksCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> author,
  required String format,
  required String fileName,
  Value<int> position,
  Value<double> progress,
  Value<int?> starterId,
  required DateTime addedAt,
  Value<DateTime?> lastOpenedAt,
});
typedef $$BooksTableUpdateCompanionBuilder = BooksCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> author,
  Value<String> format,
  Value<String> fileName,
  Value<int> position,
  Value<double> progress,
  Value<int?> starterId,
  Value<DateTime> addedAt,
  Value<DateTime?> lastOpenedAt,
});

class $$BooksTableFilterComposer extends Composer<_$UserDb, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get starterId =>
      $composableBuilder(column: $table.starterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => ColumnFilters(column));
}

class $$BooksTableOrderingComposer extends Composer<_$UserDb, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get starterId =>
      $composableBuilder(column: $table.starterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => ColumnOrderings(column));
}

class $$BooksTableAnnotationComposer extends Composer<_$UserDb, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author => $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get format => $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get fileName => $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get position => $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<double> get progress => $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get starterId => $composableBuilder(column: $table.starterId, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt => $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => column);
}

class $$BooksTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $BooksTable,
          Book,
          $$BooksTableFilterComposer,
          $$BooksTableOrderingComposer,
          $$BooksTableAnnotationComposer,
          $$BooksTableCreateCompanionBuilder,
          $$BooksTableUpdateCompanionBuilder,
          (Book, BaseReferences<_$UserDb, $BooksTable, Book>),
          Book,
          PrefetchHooks Function()
        > {
  $$BooksTableTableManager(_$UserDb db, $BooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int?> starterId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
              }) => BooksCompanion(
                id: id,
                title: title,
                author: author,
                format: format,
                fileName: fileName,
                position: position,
                progress: progress,
                starterId: starterId,
                addedAt: addedAt,
                lastOpenedAt: lastOpenedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> author = const Value.absent(),
                required String format,
                required String fileName,
                Value<int> position = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int?> starterId = const Value.absent(),
                required DateTime addedAt,
                Value<DateTime?> lastOpenedAt = const Value.absent(),
              }) => BooksCompanion.insert(
                id: id,
                title: title,
                author: author,
                format: format,
                fileName: fileName,
                position: position,
                progress: progress,
                starterId: starterId,
                addedAt: addedAt,
                lastOpenedAt: lastOpenedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$BooksTable, Book>(table), BaseReferences<_$UserDb, $BooksTable, Book>(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BooksTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $BooksTable,
      Book,
      $$BooksTableFilterComposer,
      $$BooksTableOrderingComposer,
      $$BooksTableAnnotationComposer,
      $$BooksTableCreateCompanionBuilder,
      $$BooksTableUpdateCompanionBuilder,
      (Book, BaseReferences<_$UserDb, $BooksTable, Book>),
      Book,
      PrefetchHooks Function()
    >;
typedef $$NoteTabsTableCreateCompanionBuilder = NoteTabsCompanion Function({
  Value<int> id,
  required String title,
  Value<String> body,
  required int ord,
  required DateTime updatedAt,
});
typedef $$NoteTabsTableUpdateCompanionBuilder = NoteTabsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String> body,
  Value<int> ord,
  Value<DateTime> updatedAt,
});

class $$NoteTabsTableFilterComposer extends Composer<_$UserDb, $NoteTabsTable> {
  $$NoteTabsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ord => $composableBuilder(column: $table.ord, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$NoteTabsTableOrderingComposer extends Composer<_$UserDb, $NoteTabsTable> {
  $$NoteTabsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ord => $composableBuilder(column: $table.ord, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$NoteTabsTableAnnotationComposer extends Composer<_$UserDb, $NoteTabsTable> {
  $$NoteTabsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get ord => $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NoteTabsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $NoteTabsTable,
          NoteTab,
          $$NoteTabsTableFilterComposer,
          $$NoteTabsTableOrderingComposer,
          $$NoteTabsTableAnnotationComposer,
          $$NoteTabsTableCreateCompanionBuilder,
          $$NoteTabsTableUpdateCompanionBuilder,
          (NoteTab, BaseReferences<_$UserDb, $NoteTabsTable, NoteTab>),
          NoteTab,
          PrefetchHooks Function()
        > {
  $$NoteTabsTableTableManager(_$UserDb db, $NoteTabsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$NoteTabsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$NoteTabsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$NoteTabsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<int> ord = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) => NoteTabsCompanion(id: id, title: title, body: body, ord: ord, updatedAt: updatedAt),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String> body = const Value.absent(),
            required int ord,
            required DateTime updatedAt,
          }) => NoteTabsCompanion.insert(id: id, title: title, body: body, ord: ord, updatedAt: updatedAt),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteTabsTable, NoteTab>(table),
                  BaseReferences<_$UserDb, $NoteTabsTable, NoteTab>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteTabsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $NoteTabsTable,
      NoteTab,
      $$NoteTabsTableFilterComposer,
      $$NoteTabsTableOrderingComposer,
      $$NoteTabsTableAnnotationComposer,
      $$NoteTabsTableCreateCompanionBuilder,
      $$NoteTabsTableUpdateCompanionBuilder,
      (NoteTab, BaseReferences<_$UserDb, $NoteTabsTable, NoteTab>),
      NoteTab,
      PrefetchHooks Function()
    >;

class $UserDbManager {
  final _$UserDb _db;
  $UserDbManager(this._db);
  $$SettingsTableTableManager get settings => $$SettingsTableTableManager(_db, _db.settings);
  $$VocabCardsTableTableManager get vocabCards => $$VocabCardsTableTableManager(_db, _db.vocabCards);
  $$ConjCardsTableTableManager get conjCards => $$ConjCardsTableTableManager(_db, _db.conjCards);
  $$ReviewLogTableTableManager get reviewLog => $$ReviewLogTableTableManager(_db, _db.reviewLog);
  $$BooksTableTableManager get books => $$BooksTableTableManager(_db, _db.books);
  $$NoteTabsTableTableManager get noteTabs => $$NoteTabsTableTableManager(_db, _db.noteTabs);
}
