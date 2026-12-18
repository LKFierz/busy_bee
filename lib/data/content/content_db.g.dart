// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_db.dart';

// ignore_for_file: type=lint
class Words extends Table with TableInfo<Words, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Words(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _posMeta = const VerificationMeta('pos');
  late final GeneratedColumn<String> pos = GeneratedColumn<String>(
    'pos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  late final GeneratedColumn<int> region = GeneratedColumn<int>(
    'region',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _promptableMeta = const VerificationMeta(
    'promptable',
  );
  late final GeneratedColumn<int> promptable = GeneratedColumn<int>(
    'promptable',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    word,
    rank,
    pos,
    gender,
    region,
    promptable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(
    Insertable<Word> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('pos')) {
      context.handle(
        _posMeta,
        pos.isAcceptableOrUnknown(data['pos']!, _posMeta),
      );
    } else if (isInserting) {
      context.missing(_posMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    } else if (isInserting) {
      context.missing(_regionMeta);
    }
    if (data.containsKey('promptable')) {
      context.handle(
        _promptableMeta,
        promptable.isAcceptableOrUnknown(data['promptable']!, _promptableMeta),
      );
    } else if (isInserting) {
      context.missing(_promptableMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      pos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pos'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}region'],
      )!,
      promptable: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}promptable'],
      )!,
    );
  }

  @override
  Words createAlias(String alias) {
    return Words(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Word extends DataClass implements Insertable<Word> {
  final int id;
  final String word;
  final int rank;
  final String pos;
  final String? gender;
  final int region;
  final int promptable;
  const Word({
    required this.id,
    required this.word,
    required this.rank,
    required this.pos,
    this.gender,
    required this.region,
    required this.promptable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word'] = Variable<String>(word);
    map['rank'] = Variable<int>(rank);
    map['pos'] = Variable<String>(pos);
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    map['region'] = Variable<int>(region);
    map['promptable'] = Variable<int>(promptable);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      word: Value(word),
      rank: Value(rank),
      pos: Value(pos),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      region: Value(region),
      promptable: Value(promptable),
    );
  }

  factory Word.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      id: serializer.fromJson<int>(json['id']),
      word: serializer.fromJson<String>(json['word']),
      rank: serializer.fromJson<int>(json['rank']),
      pos: serializer.fromJson<String>(json['pos']),
      gender: serializer.fromJson<String?>(json['gender']),
      region: serializer.fromJson<int>(json['region']),
      promptable: serializer.fromJson<int>(json['promptable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'word': serializer.toJson<String>(word),
      'rank': serializer.toJson<int>(rank),
      'pos': serializer.toJson<String>(pos),
      'gender': serializer.toJson<String?>(gender),
      'region': serializer.toJson<int>(region),
      'promptable': serializer.toJson<int>(promptable),
    };
  }

  Word copyWith({
    int? id,
    String? word,
    int? rank,
    String? pos,
    Value<String?> gender = const Value.absent(),
    int? region,
    int? promptable,
  }) => Word(
    id: id ?? this.id,
    word: word ?? this.word,
    rank: rank ?? this.rank,
    pos: pos ?? this.pos,
    gender: gender.present ? gender.value : this.gender,
    region: region ?? this.region,
    promptable: promptable ?? this.promptable,
  );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      id: data.id.present ? data.id.value : this.id,
      word: data.word.present ? data.word.value : this.word,
      rank: data.rank.present ? data.rank.value : this.rank,
      pos: data.pos.present ? data.pos.value : this.pos,
      gender: data.gender.present ? data.gender.value : this.gender,
      region: data.region.present ? data.region.value : this.region,
      promptable: data.promptable.present
          ? data.promptable.value
          : this.promptable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('rank: $rank, ')
          ..write('pos: $pos, ')
          ..write('gender: $gender, ')
          ..write('region: $region, ')
          ..write('promptable: $promptable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, word, rank, pos, gender, region, promptable);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.id == this.id &&
          other.word == this.word &&
          other.rank == this.rank &&
          other.pos == this.pos &&
          other.gender == this.gender &&
          other.region == this.region &&
          other.promptable == this.promptable);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<int> id;
  final Value<String> word;
  final Value<int> rank;
  final Value<String> pos;
  final Value<String?> gender;
  final Value<int> region;
  final Value<int> promptable;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.word = const Value.absent(),
    this.rank = const Value.absent(),
    this.pos = const Value.absent(),
    this.gender = const Value.absent(),
    this.region = const Value.absent(),
    this.promptable = const Value.absent(),
  });
  WordsCompanion.insert({
    this.id = const Value.absent(),
    required String word,
    required int rank,
    required String pos,
    this.gender = const Value.absent(),
    required int region,
    required int promptable,
  }) : word = Value(word),
       rank = Value(rank),
       pos = Value(pos),
       region = Value(region),
       promptable = Value(promptable);
  static Insertable<Word> custom({
    Expression<int>? id,
    Expression<String>? word,
    Expression<int>? rank,
    Expression<String>? pos,
    Expression<String>? gender,
    Expression<int>? region,
    Expression<int>? promptable,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (word != null) 'word': word,
      if (rank != null) 'rank': rank,
      if (pos != null) 'pos': pos,
      if (gender != null) 'gender': gender,
      if (region != null) 'region': region,
      if (promptable != null) 'promptable': promptable,
    });
  }

  WordsCompanion copyWith({
    Value<int>? id,
    Value<String>? word,
    Value<int>? rank,
    Value<String>? pos,
    Value<String?>? gender,
    Value<int>? region,
    Value<int>? promptable,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      word: word ?? this.word,
      rank: rank ?? this.rank,
      pos: pos ?? this.pos,
      gender: gender ?? this.gender,
      region: region ?? this.region,
      promptable: promptable ?? this.promptable,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (pos.present) {
      map['pos'] = Variable<String>(pos.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (region.present) {
      map['region'] = Variable<int>(region.value);
    }
    if (promptable.present) {
      map['promptable'] = Variable<int>(promptable.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('rank: $rank, ')
          ..write('pos: $pos, ')
          ..write('gender: $gender, ')
          ..write('region: $region, ')
          ..write('promptable: $promptable')
          ..write(')'))
        .toString();
  }
}

class WordForms extends Table with TableInfo<WordForms, WordForm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  WordForms(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [form, wordId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_forms';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordForm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('form')) {
      context.handle(
        _formMeta,
        form.isAcceptableOrUnknown(data['form']!, _formMeta),
      );
    } else if (isInserting) {
      context.missing(_formMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  WordForm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordForm(
      form: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
    );
  }

  @override
  WordForms createAlias(String alias) {
    return WordForms(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class WordForm extends DataClass implements Insertable<WordForm> {
  final String form;
  final int wordId;
  const WordForm({required this.form, required this.wordId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['form'] = Variable<String>(form);
    map['word_id'] = Variable<int>(wordId);
    return map;
  }

  WordFormsCompanion toCompanion(bool nullToAbsent) {
    return WordFormsCompanion(form: Value(form), wordId: Value(wordId));
  }

  factory WordForm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordForm(
      form: serializer.fromJson<String>(json['form']),
      wordId: serializer.fromJson<int>(json['word_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'form': serializer.toJson<String>(form),
      'word_id': serializer.toJson<int>(wordId),
    };
  }

  WordForm copyWith({String? form, int? wordId}) =>
      WordForm(form: form ?? this.form, wordId: wordId ?? this.wordId);
  WordForm copyWithCompanion(WordFormsCompanion data) {
    return WordForm(
      form: data.form.present ? data.form.value : this.form,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordForm(')
          ..write('form: $form, ')
          ..write('wordId: $wordId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(form, wordId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordForm &&
          other.form == this.form &&
          other.wordId == this.wordId);
}

class WordFormsCompanion extends UpdateCompanion<WordForm> {
  final Value<String> form;
  final Value<int> wordId;
  final Value<int> rowid;
  const WordFormsCompanion({
    this.form = const Value.absent(),
    this.wordId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordFormsCompanion.insert({
    required String form,
    required int wordId,
    this.rowid = const Value.absent(),
  }) : form = Value(form),
       wordId = Value(wordId);
  static Insertable<WordForm> custom({
    Expression<String>? form,
    Expression<int>? wordId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (form != null) 'form': form,
      if (wordId != null) 'word_id': wordId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordFormsCompanion copyWith({
    Value<String>? form,
    Value<int>? wordId,
    Value<int>? rowid,
  }) {
    return WordFormsCompanion(
      form: form ?? this.form,
      wordId: wordId ?? this.wordId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordFormsCompanion(')
          ..write('form: $form, ')
          ..write('wordId: $wordId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Senses extends Table with TableInfo<Senses, Sense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Senses(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _posMeta = const VerificationMeta('pos');
  late final GeneratedColumn<String> pos = GeneratedColumn<String>(
    'pos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _glossMeta = const VerificationMeta('gloss');
  late final GeneratedColumn<String> gloss = GeneratedColumn<String>(
    'gloss',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _labelsMeta = const VerificationMeta('labels');
  late final GeneratedColumn<String> labels = GeneratedColumn<String>(
    'labels',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  late final GeneratedColumn<int> region = GeneratedColumn<int>(
    'region',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rareMeta = const VerificationMeta('rare');
  late final GeneratedColumn<int> rare = GeneratedColumn<int>(
    'rare',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
    'prompt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    ord,
    pos,
    gloss,
    labels,
    region,
    rare,
    prompt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'senses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('pos')) {
      context.handle(
        _posMeta,
        pos.isAcceptableOrUnknown(data['pos']!, _posMeta),
      );
    } else if (isInserting) {
      context.missing(_posMeta);
    }
    if (data.containsKey('gloss')) {
      context.handle(
        _glossMeta,
        gloss.isAcceptableOrUnknown(data['gloss']!, _glossMeta),
      );
    } else if (isInserting) {
      context.missing(_glossMeta);
    }
    if (data.containsKey('labels')) {
      context.handle(
        _labelsMeta,
        labels.isAcceptableOrUnknown(data['labels']!, _labelsMeta),
      );
    } else if (isInserting) {
      context.missing(_labelsMeta);
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    } else if (isInserting) {
      context.missing(_regionMeta);
    }
    if (data.containsKey('rare')) {
      context.handle(
        _rareMeta,
        rare.isAcceptableOrUnknown(data['rare']!, _rareMeta),
      );
    } else if (isInserting) {
      context.missing(_rareMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      pos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pos'],
      )!,
      gloss: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gloss'],
      )!,
      labels: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}labels'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}region'],
      )!,
      rare: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rare'],
      )!,
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      ),
    );
  }

  @override
  Senses createAlias(String alias) {
    return Senses(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Sense extends DataClass implements Insertable<Sense> {
  final int id;
  final int wordId;
  final int ord;
  final String pos;
  final String gloss;
  final String labels;
  final int region;
  final int rare;
  final String? prompt;
  const Sense({
    required this.id,
    required this.wordId,
    required this.ord,
    required this.pos,
    required this.gloss,
    required this.labels,
    required this.region,
    required this.rare,
    this.prompt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word_id'] = Variable<int>(wordId);
    map['ord'] = Variable<int>(ord);
    map['pos'] = Variable<String>(pos);
    map['gloss'] = Variable<String>(gloss);
    map['labels'] = Variable<String>(labels);
    map['region'] = Variable<int>(region);
    map['rare'] = Variable<int>(rare);
    if (!nullToAbsent || prompt != null) {
      map['prompt'] = Variable<String>(prompt);
    }
    return map;
  }

  SensesCompanion toCompanion(bool nullToAbsent) {
    return SensesCompanion(
      id: Value(id),
      wordId: Value(wordId),
      ord: Value(ord),
      pos: Value(pos),
      gloss: Value(gloss),
      labels: Value(labels),
      region: Value(region),
      rare: Value(rare),
      prompt: prompt == null && nullToAbsent
          ? const Value.absent()
          : Value(prompt),
    );
  }

  factory Sense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sense(
      id: serializer.fromJson<int>(json['id']),
      wordId: serializer.fromJson<int>(json['word_id']),
      ord: serializer.fromJson<int>(json['ord']),
      pos: serializer.fromJson<String>(json['pos']),
      gloss: serializer.fromJson<String>(json['gloss']),
      labels: serializer.fromJson<String>(json['labels']),
      region: serializer.fromJson<int>(json['region']),
      rare: serializer.fromJson<int>(json['rare']),
      prompt: serializer.fromJson<String?>(json['prompt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'word_id': serializer.toJson<int>(wordId),
      'ord': serializer.toJson<int>(ord),
      'pos': serializer.toJson<String>(pos),
      'gloss': serializer.toJson<String>(gloss),
      'labels': serializer.toJson<String>(labels),
      'region': serializer.toJson<int>(region),
      'rare': serializer.toJson<int>(rare),
      'prompt': serializer.toJson<String?>(prompt),
    };
  }

  Sense copyWith({
    int? id,
    int? wordId,
    int? ord,
    String? pos,
    String? gloss,
    String? labels,
    int? region,
    int? rare,
    Value<String?> prompt = const Value.absent(),
  }) => Sense(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    ord: ord ?? this.ord,
    pos: pos ?? this.pos,
    gloss: gloss ?? this.gloss,
    labels: labels ?? this.labels,
    region: region ?? this.region,
    rare: rare ?? this.rare,
    prompt: prompt.present ? prompt.value : this.prompt,
  );
  Sense copyWithCompanion(SensesCompanion data) {
    return Sense(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      ord: data.ord.present ? data.ord.value : this.ord,
      pos: data.pos.present ? data.pos.value : this.pos,
      gloss: data.gloss.present ? data.gloss.value : this.gloss,
      labels: data.labels.present ? data.labels.value : this.labels,
      region: data.region.present ? data.region.value : this.region,
      rare: data.rare.present ? data.rare.value : this.rare,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sense(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('ord: $ord, ')
          ..write('pos: $pos, ')
          ..write('gloss: $gloss, ')
          ..write('labels: $labels, ')
          ..write('region: $region, ')
          ..write('rare: $rare, ')
          ..write('prompt: $prompt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, wordId, ord, pos, gloss, labels, region, rare, prompt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sense &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.ord == this.ord &&
          other.pos == this.pos &&
          other.gloss == this.gloss &&
          other.labels == this.labels &&
          other.region == this.region &&
          other.rare == this.rare &&
          other.prompt == this.prompt);
}

class SensesCompanion extends UpdateCompanion<Sense> {
  final Value<int> id;
  final Value<int> wordId;
  final Value<int> ord;
  final Value<String> pos;
  final Value<String> gloss;
  final Value<String> labels;
  final Value<int> region;
  final Value<int> rare;
  final Value<String?> prompt;
  const SensesCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.ord = const Value.absent(),
    this.pos = const Value.absent(),
    this.gloss = const Value.absent(),
    this.labels = const Value.absent(),
    this.region = const Value.absent(),
    this.rare = const Value.absent(),
    this.prompt = const Value.absent(),
  });
  SensesCompanion.insert({
    this.id = const Value.absent(),
    required int wordId,
    required int ord,
    required String pos,
    required String gloss,
    required String labels,
    required int region,
    required int rare,
    this.prompt = const Value.absent(),
  }) : wordId = Value(wordId),
       ord = Value(ord),
       pos = Value(pos),
       gloss = Value(gloss),
       labels = Value(labels),
       region = Value(region),
       rare = Value(rare);
  static Insertable<Sense> custom({
    Expression<int>? id,
    Expression<int>? wordId,
    Expression<int>? ord,
    Expression<String>? pos,
    Expression<String>? gloss,
    Expression<String>? labels,
    Expression<int>? region,
    Expression<int>? rare,
    Expression<String>? prompt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (ord != null) 'ord': ord,
      if (pos != null) 'pos': pos,
      if (gloss != null) 'gloss': gloss,
      if (labels != null) 'labels': labels,
      if (region != null) 'region': region,
      if (rare != null) 'rare': rare,
      if (prompt != null) 'prompt': prompt,
    });
  }

  SensesCompanion copyWith({
    Value<int>? id,
    Value<int>? wordId,
    Value<int>? ord,
    Value<String>? pos,
    Value<String>? gloss,
    Value<String>? labels,
    Value<int>? region,
    Value<int>? rare,
    Value<String?>? prompt,
  }) {
    return SensesCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      ord: ord ?? this.ord,
      pos: pos ?? this.pos,
      gloss: gloss ?? this.gloss,
      labels: labels ?? this.labels,
      region: region ?? this.region,
      rare: rare ?? this.rare,
      prompt: prompt ?? this.prompt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (pos.present) {
      map['pos'] = Variable<String>(pos.value);
    }
    if (gloss.present) {
      map['gloss'] = Variable<String>(gloss.value);
    }
    if (labels.present) {
      map['labels'] = Variable<String>(labels.value);
    }
    if (region.present) {
      map['region'] = Variable<int>(region.value);
    }
    if (rare.present) {
      map['rare'] = Variable<int>(rare.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SensesCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('ord: $ord, ')
          ..write('pos: $pos, ')
          ..write('gloss: $gloss, ')
          ..write('labels: $labels, ')
          ..write('region: $region, ')
          ..write('rare: $rare, ')
          ..write('prompt: $prompt')
          ..write(')'))
        .toString();
  }
}

class Answers extends Table with TableInfo<Answers, Answer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Answers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _senseIdMeta = const VerificationMeta(
    'senseId',
  );
  late final GeneratedColumn<int> senseId = GeneratedColumn<int>(
    'sense_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [answer, senseId, wordId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Answer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('sense_id')) {
      context.handle(
        _senseIdMeta,
        senseId.isAcceptableOrUnknown(data['sense_id']!, _senseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senseIdMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  Answer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Answer(
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      senseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sense_id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
    );
  }

  @override
  Answers createAlias(String alias) {
    return Answers(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Answer extends DataClass implements Insertable<Answer> {
  final String answer;
  final int senseId;
  final int wordId;
  const Answer({
    required this.answer,
    required this.senseId,
    required this.wordId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['answer'] = Variable<String>(answer);
    map['sense_id'] = Variable<int>(senseId);
    map['word_id'] = Variable<int>(wordId);
    return map;
  }

  AnswersCompanion toCompanion(bool nullToAbsent) {
    return AnswersCompanion(
      answer: Value(answer),
      senseId: Value(senseId),
      wordId: Value(wordId),
    );
  }

  factory Answer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Answer(
      answer: serializer.fromJson<String>(json['answer']),
      senseId: serializer.fromJson<int>(json['sense_id']),
      wordId: serializer.fromJson<int>(json['word_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'answer': serializer.toJson<String>(answer),
      'sense_id': serializer.toJson<int>(senseId),
      'word_id': serializer.toJson<int>(wordId),
    };
  }

  Answer copyWith({String? answer, int? senseId, int? wordId}) => Answer(
    answer: answer ?? this.answer,
    senseId: senseId ?? this.senseId,
    wordId: wordId ?? this.wordId,
  );
  Answer copyWithCompanion(AnswersCompanion data) {
    return Answer(
      answer: data.answer.present ? data.answer.value : this.answer,
      senseId: data.senseId.present ? data.senseId.value : this.senseId,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Answer(')
          ..write('answer: $answer, ')
          ..write('senseId: $senseId, ')
          ..write('wordId: $wordId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(answer, senseId, wordId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Answer &&
          other.answer == this.answer &&
          other.senseId == this.senseId &&
          other.wordId == this.wordId);
}

class AnswersCompanion extends UpdateCompanion<Answer> {
  final Value<String> answer;
  final Value<int> senseId;
  final Value<int> wordId;
  final Value<int> rowid;
  const AnswersCompanion({
    this.answer = const Value.absent(),
    this.senseId = const Value.absent(),
    this.wordId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnswersCompanion.insert({
    required String answer,
    required int senseId,
    required int wordId,
    this.rowid = const Value.absent(),
  }) : answer = Value(answer),
       senseId = Value(senseId),
       wordId = Value(wordId);
  static Insertable<Answer> custom({
    Expression<String>? answer,
    Expression<int>? senseId,
    Expression<int>? wordId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (answer != null) 'answer': answer,
      if (senseId != null) 'sense_id': senseId,
      if (wordId != null) 'word_id': wordId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnswersCompanion copyWith({
    Value<String>? answer,
    Value<int>? senseId,
    Value<int>? wordId,
    Value<int>? rowid,
  }) {
    return AnswersCompanion(
      answer: answer ?? this.answer,
      senseId: senseId ?? this.senseId,
      wordId: wordId ?? this.wordId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (senseId.present) {
      map['sense_id'] = Variable<int>(senseId.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnswersCompanion(')
          ..write('answer: $answer, ')
          ..write('senseId: $senseId, ')
          ..write('wordId: $wordId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Phrases extends Table with TableInfo<Phrases, Phrase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Phrases(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _spanishMeta = const VerificationMeta(
    'spanish',
  );
  late final GeneratedColumn<String> spanish = GeneratedColumn<String>(
    'spanish',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, spanish, rank];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phrases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Phrase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('spanish')) {
      context.handle(
        _spanishMeta,
        spanish.isAcceptableOrUnknown(data['spanish']!, _spanishMeta),
      );
    } else if (isInserting) {
      context.missing(_spanishMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Phrase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Phrase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      spanish: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spanish'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
    );
  }

  @override
  Phrases createAlias(String alias) {
    return Phrases(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Phrase extends DataClass implements Insertable<Phrase> {
  final int id;
  final String spanish;
  final int rank;
  const Phrase({required this.id, required this.spanish, required this.rank});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['spanish'] = Variable<String>(spanish);
    map['rank'] = Variable<int>(rank);
    return map;
  }

  PhrasesCompanion toCompanion(bool nullToAbsent) {
    return PhrasesCompanion(
      id: Value(id),
      spanish: Value(spanish),
      rank: Value(rank),
    );
  }

  factory Phrase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Phrase(
      id: serializer.fromJson<int>(json['id']),
      spanish: serializer.fromJson<String>(json['spanish']),
      rank: serializer.fromJson<int>(json['rank']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'spanish': serializer.toJson<String>(spanish),
      'rank': serializer.toJson<int>(rank),
    };
  }

  Phrase copyWith({int? id, String? spanish, int? rank}) => Phrase(
    id: id ?? this.id,
    spanish: spanish ?? this.spanish,
    rank: rank ?? this.rank,
  );
  Phrase copyWithCompanion(PhrasesCompanion data) {
    return Phrase(
      id: data.id.present ? data.id.value : this.id,
      spanish: data.spanish.present ? data.spanish.value : this.spanish,
      rank: data.rank.present ? data.rank.value : this.rank,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Phrase(')
          ..write('id: $id, ')
          ..write('spanish: $spanish, ')
          ..write('rank: $rank')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, spanish, rank);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Phrase &&
          other.id == this.id &&
          other.spanish == this.spanish &&
          other.rank == this.rank);
}

class PhrasesCompanion extends UpdateCompanion<Phrase> {
  final Value<int> id;
  final Value<String> spanish;
  final Value<int> rank;
  const PhrasesCompanion({
    this.id = const Value.absent(),
    this.spanish = const Value.absent(),
    this.rank = const Value.absent(),
  });
  PhrasesCompanion.insert({
    this.id = const Value.absent(),
    required String spanish,
    required int rank,
  }) : spanish = Value(spanish),
       rank = Value(rank);
  static Insertable<Phrase> custom({
    Expression<int>? id,
    Expression<String>? spanish,
    Expression<int>? rank,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spanish != null) 'spanish': spanish,
      if (rank != null) 'rank': rank,
    });
  }

  PhrasesCompanion copyWith({
    Value<int>? id,
    Value<String>? spanish,
    Value<int>? rank,
  }) {
    return PhrasesCompanion(
      id: id ?? this.id,
      spanish: spanish ?? this.spanish,
      rank: rank ?? this.rank,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (spanish.present) {
      map['spanish'] = Variable<String>(spanish.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhrasesCompanion(')
          ..write('id: $id, ')
          ..write('spanish: $spanish, ')
          ..write('rank: $rank')
          ..write(')'))
        .toString();
  }
}

class PhraseTranslations extends Table
    with TableInfo<PhraseTranslations, PhraseTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PhraseTranslations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _phraseIdMeta = const VerificationMeta(
    'phraseId',
  );
  late final GeneratedColumn<int> phraseId = GeneratedColumn<int>(
    'phrase_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [phraseId, english];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phrase_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhraseTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('phrase_id')) {
      context.handle(
        _phraseIdMeta,
        phraseId.isAcceptableOrUnknown(data['phrase_id']!, _phraseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_phraseIdMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  PhraseTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhraseTranslation(
      phraseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}phrase_id'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
    );
  }

  @override
  PhraseTranslations createAlias(String alias) {
    return PhraseTranslations(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PhraseTranslation extends DataClass
    implements Insertable<PhraseTranslation> {
  final int phraseId;
  final String english;
  const PhraseTranslation({required this.phraseId, required this.english});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['phrase_id'] = Variable<int>(phraseId);
    map['english'] = Variable<String>(english);
    return map;
  }

  PhraseTranslationsCompanion toCompanion(bool nullToAbsent) {
    return PhraseTranslationsCompanion(
      phraseId: Value(phraseId),
      english: Value(english),
    );
  }

  factory PhraseTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhraseTranslation(
      phraseId: serializer.fromJson<int>(json['phrase_id']),
      english: serializer.fromJson<String>(json['english']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'phrase_id': serializer.toJson<int>(phraseId),
      'english': serializer.toJson<String>(english),
    };
  }

  PhraseTranslation copyWith({int? phraseId, String? english}) =>
      PhraseTranslation(
        phraseId: phraseId ?? this.phraseId,
        english: english ?? this.english,
      );
  PhraseTranslation copyWithCompanion(PhraseTranslationsCompanion data) {
    return PhraseTranslation(
      phraseId: data.phraseId.present ? data.phraseId.value : this.phraseId,
      english: data.english.present ? data.english.value : this.english,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhraseTranslation(')
          ..write('phraseId: $phraseId, ')
          ..write('english: $english')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(phraseId, english);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhraseTranslation &&
          other.phraseId == this.phraseId &&
          other.english == this.english);
}

class PhraseTranslationsCompanion extends UpdateCompanion<PhraseTranslation> {
  final Value<int> phraseId;
  final Value<String> english;
  final Value<int> rowid;
  const PhraseTranslationsCompanion({
    this.phraseId = const Value.absent(),
    this.english = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhraseTranslationsCompanion.insert({
    required int phraseId,
    required String english,
    this.rowid = const Value.absent(),
  }) : phraseId = Value(phraseId),
       english = Value(english);
  static Insertable<PhraseTranslation> custom({
    Expression<int>? phraseId,
    Expression<String>? english,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (phraseId != null) 'phrase_id': phraseId,
      if (english != null) 'english': english,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhraseTranslationsCompanion copyWith({
    Value<int>? phraseId,
    Value<String>? english,
    Value<int>? rowid,
  }) {
    return PhraseTranslationsCompanion(
      phraseId: phraseId ?? this.phraseId,
      english: english ?? this.english,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (phraseId.present) {
      map['phrase_id'] = Variable<int>(phraseId.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhraseTranslationsCompanion(')
          ..write('phraseId: $phraseId, ')
          ..write('english: $english, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Verbs extends Table with TableInfo<Verbs, Verb> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Verbs(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _infinitiveMeta = const VerificationMeta(
    'infinitive',
  );
  late final GeneratedColumn<String> infinitive = GeneratedColumn<String>(
    'infinitive',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _gerundMeta = const VerificationMeta('gerund');
  late final GeneratedColumn<String> gerund = GeneratedColumn<String>(
    'gerund',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _participleMeta = const VerificationMeta(
    'participle',
  );
  late final GeneratedColumn<String> participle = GeneratedColumn<String>(
    'participle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    infinitive,
    wordId,
    english,
    rank,
    gerund,
    participle,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'verbs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Verb> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('infinitive')) {
      context.handle(
        _infinitiveMeta,
        infinitive.isAcceptableOrUnknown(data['infinitive']!, _infinitiveMeta),
      );
    } else if (isInserting) {
      context.missing(_infinitiveMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('gerund')) {
      context.handle(
        _gerundMeta,
        gerund.isAcceptableOrUnknown(data['gerund']!, _gerundMeta),
      );
    } else if (isInserting) {
      context.missing(_gerundMeta);
    }
    if (data.containsKey('participle')) {
      context.handle(
        _participleMeta,
        participle.isAcceptableOrUnknown(data['participle']!, _participleMeta),
      );
    } else if (isInserting) {
      context.missing(_participleMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Verb map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Verb(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      infinitive: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}infinitive'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      ),
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      gerund: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gerund'],
      )!,
      participle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}participle'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  Verbs createAlias(String alias) {
    return Verbs(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Verb extends DataClass implements Insertable<Verb> {
  final int id;
  final String infinitive;
  final int? wordId;
  final String english;
  final int rank;
  final String gerund;
  final String participle;
  final String source;
  const Verb({
    required this.id,
    required this.infinitive,
    this.wordId,
    required this.english,
    required this.rank,
    required this.gerund,
    required this.participle,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['infinitive'] = Variable<String>(infinitive);
    if (!nullToAbsent || wordId != null) {
      map['word_id'] = Variable<int>(wordId);
    }
    map['english'] = Variable<String>(english);
    map['rank'] = Variable<int>(rank);
    map['gerund'] = Variable<String>(gerund);
    map['participle'] = Variable<String>(participle);
    map['source'] = Variable<String>(source);
    return map;
  }

  VerbsCompanion toCompanion(bool nullToAbsent) {
    return VerbsCompanion(
      id: Value(id),
      infinitive: Value(infinitive),
      wordId: wordId == null && nullToAbsent
          ? const Value.absent()
          : Value(wordId),
      english: Value(english),
      rank: Value(rank),
      gerund: Value(gerund),
      participle: Value(participle),
      source: Value(source),
    );
  }

  factory Verb.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Verb(
      id: serializer.fromJson<int>(json['id']),
      infinitive: serializer.fromJson<String>(json['infinitive']),
      wordId: serializer.fromJson<int?>(json['word_id']),
      english: serializer.fromJson<String>(json['english']),
      rank: serializer.fromJson<int>(json['rank']),
      gerund: serializer.fromJson<String>(json['gerund']),
      participle: serializer.fromJson<String>(json['participle']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'infinitive': serializer.toJson<String>(infinitive),
      'word_id': serializer.toJson<int?>(wordId),
      'english': serializer.toJson<String>(english),
      'rank': serializer.toJson<int>(rank),
      'gerund': serializer.toJson<String>(gerund),
      'participle': serializer.toJson<String>(participle),
      'source': serializer.toJson<String>(source),
    };
  }

  Verb copyWith({
    int? id,
    String? infinitive,
    Value<int?> wordId = const Value.absent(),
    String? english,
    int? rank,
    String? gerund,
    String? participle,
    String? source,
  }) => Verb(
    id: id ?? this.id,
    infinitive: infinitive ?? this.infinitive,
    wordId: wordId.present ? wordId.value : this.wordId,
    english: english ?? this.english,
    rank: rank ?? this.rank,
    gerund: gerund ?? this.gerund,
    participle: participle ?? this.participle,
    source: source ?? this.source,
  );
  Verb copyWithCompanion(VerbsCompanion data) {
    return Verb(
      id: data.id.present ? data.id.value : this.id,
      infinitive: data.infinitive.present
          ? data.infinitive.value
          : this.infinitive,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      english: data.english.present ? data.english.value : this.english,
      rank: data.rank.present ? data.rank.value : this.rank,
      gerund: data.gerund.present ? data.gerund.value : this.gerund,
      participle: data.participle.present
          ? data.participle.value
          : this.participle,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Verb(')
          ..write('id: $id, ')
          ..write('infinitive: $infinitive, ')
          ..write('wordId: $wordId, ')
          ..write('english: $english, ')
          ..write('rank: $rank, ')
          ..write('gerund: $gerund, ')
          ..write('participle: $participle, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    infinitive,
    wordId,
    english,
    rank,
    gerund,
    participle,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Verb &&
          other.id == this.id &&
          other.infinitive == this.infinitive &&
          other.wordId == this.wordId &&
          other.english == this.english &&
          other.rank == this.rank &&
          other.gerund == this.gerund &&
          other.participle == this.participle &&
          other.source == this.source);
}

class VerbsCompanion extends UpdateCompanion<Verb> {
  final Value<int> id;
  final Value<String> infinitive;
  final Value<int?> wordId;
  final Value<String> english;
  final Value<int> rank;
  final Value<String> gerund;
  final Value<String> participle;
  final Value<String> source;
  const VerbsCompanion({
    this.id = const Value.absent(),
    this.infinitive = const Value.absent(),
    this.wordId = const Value.absent(),
    this.english = const Value.absent(),
    this.rank = const Value.absent(),
    this.gerund = const Value.absent(),
    this.participle = const Value.absent(),
    this.source = const Value.absent(),
  });
  VerbsCompanion.insert({
    this.id = const Value.absent(),
    required String infinitive,
    this.wordId = const Value.absent(),
    required String english,
    required int rank,
    required String gerund,
    required String participle,
    required String source,
  }) : infinitive = Value(infinitive),
       english = Value(english),
       rank = Value(rank),
       gerund = Value(gerund),
       participle = Value(participle),
       source = Value(source);
  static Insertable<Verb> custom({
    Expression<int>? id,
    Expression<String>? infinitive,
    Expression<int>? wordId,
    Expression<String>? english,
    Expression<int>? rank,
    Expression<String>? gerund,
    Expression<String>? participle,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (infinitive != null) 'infinitive': infinitive,
      if (wordId != null) 'word_id': wordId,
      if (english != null) 'english': english,
      if (rank != null) 'rank': rank,
      if (gerund != null) 'gerund': gerund,
      if (participle != null) 'participle': participle,
      if (source != null) 'source': source,
    });
  }

  VerbsCompanion copyWith({
    Value<int>? id,
    Value<String>? infinitive,
    Value<int?>? wordId,
    Value<String>? english,
    Value<int>? rank,
    Value<String>? gerund,
    Value<String>? participle,
    Value<String>? source,
  }) {
    return VerbsCompanion(
      id: id ?? this.id,
      infinitive: infinitive ?? this.infinitive,
      wordId: wordId ?? this.wordId,
      english: english ?? this.english,
      rank: rank ?? this.rank,
      gerund: gerund ?? this.gerund,
      participle: participle ?? this.participle,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (infinitive.present) {
      map['infinitive'] = Variable<String>(infinitive.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (gerund.present) {
      map['gerund'] = Variable<String>(gerund.value);
    }
    if (participle.present) {
      map['participle'] = Variable<String>(participle.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VerbsCompanion(')
          ..write('id: $id, ')
          ..write('infinitive: $infinitive, ')
          ..write('wordId: $wordId, ')
          ..write('english: $english, ')
          ..write('rank: $rank, ')
          ..write('gerund: $gerund, ')
          ..write('participle: $participle, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class Conjugations extends Table with TableInfo<Conjugations, Conjugation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Conjugations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _verbIdMeta = const VerificationMeta('verbId');
  late final GeneratedColumn<int> verbId = GeneratedColumn<int>(
    'verb_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _tenseMeta = const VerificationMeta('tense');
  late final GeneratedColumn<String> tense = GeneratedColumn<String>(
    'tense',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _personMeta = const VerificationMeta('person');
  late final GeneratedColumn<int> person = GeneratedColumn<int>(
    'person',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _altMeta = const VerificationMeta('alt');
  late final GeneratedColumn<int> alt = GeneratedColumn<int>(
    'alt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [verbId, tense, person, alt, form];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conjugations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conjugation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('verb_id')) {
      context.handle(
        _verbIdMeta,
        verbId.isAcceptableOrUnknown(data['verb_id']!, _verbIdMeta),
      );
    } else if (isInserting) {
      context.missing(_verbIdMeta);
    }
    if (data.containsKey('tense')) {
      context.handle(
        _tenseMeta,
        tense.isAcceptableOrUnknown(data['tense']!, _tenseMeta),
      );
    } else if (isInserting) {
      context.missing(_tenseMeta);
    }
    if (data.containsKey('person')) {
      context.handle(
        _personMeta,
        person.isAcceptableOrUnknown(data['person']!, _personMeta),
      );
    } else if (isInserting) {
      context.missing(_personMeta);
    }
    if (data.containsKey('alt')) {
      context.handle(
        _altMeta,
        alt.isAcceptableOrUnknown(data['alt']!, _altMeta),
      );
    } else if (isInserting) {
      context.missing(_altMeta);
    }
    if (data.containsKey('form')) {
      context.handle(
        _formMeta,
        form.isAcceptableOrUnknown(data['form']!, _formMeta),
      );
    } else if (isInserting) {
      context.missing(_formMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {verbId, tense, person, alt};
  @override
  Conjugation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conjugation(
      verbId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verb_id'],
      )!,
      tense: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tense'],
      )!,
      person: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person'],
      )!,
      alt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alt'],
      )!,
      form: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form'],
      )!,
    );
  }

  @override
  Conjugations createAlias(String alias) {
    return Conjugations(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (verb_id, tense, person, alt)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Conjugation extends DataClass implements Insertable<Conjugation> {
  final int verbId;
  final String tense;
  final int person;
  final int alt;
  final String form;
  const Conjugation({
    required this.verbId,
    required this.tense,
    required this.person,
    required this.alt,
    required this.form,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['verb_id'] = Variable<int>(verbId);
    map['tense'] = Variable<String>(tense);
    map['person'] = Variable<int>(person);
    map['alt'] = Variable<int>(alt);
    map['form'] = Variable<String>(form);
    return map;
  }

  ConjugationsCompanion toCompanion(bool nullToAbsent) {
    return ConjugationsCompanion(
      verbId: Value(verbId),
      tense: Value(tense),
      person: Value(person),
      alt: Value(alt),
      form: Value(form),
    );
  }

  factory Conjugation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conjugation(
      verbId: serializer.fromJson<int>(json['verb_id']),
      tense: serializer.fromJson<String>(json['tense']),
      person: serializer.fromJson<int>(json['person']),
      alt: serializer.fromJson<int>(json['alt']),
      form: serializer.fromJson<String>(json['form']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'verb_id': serializer.toJson<int>(verbId),
      'tense': serializer.toJson<String>(tense),
      'person': serializer.toJson<int>(person),
      'alt': serializer.toJson<int>(alt),
      'form': serializer.toJson<String>(form),
    };
  }

  Conjugation copyWith({
    int? verbId,
    String? tense,
    int? person,
    int? alt,
    String? form,
  }) => Conjugation(
    verbId: verbId ?? this.verbId,
    tense: tense ?? this.tense,
    person: person ?? this.person,
    alt: alt ?? this.alt,
    form: form ?? this.form,
  );
  Conjugation copyWithCompanion(ConjugationsCompanion data) {
    return Conjugation(
      verbId: data.verbId.present ? data.verbId.value : this.verbId,
      tense: data.tense.present ? data.tense.value : this.tense,
      person: data.person.present ? data.person.value : this.person,
      alt: data.alt.present ? data.alt.value : this.alt,
      form: data.form.present ? data.form.value : this.form,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conjugation(')
          ..write('verbId: $verbId, ')
          ..write('tense: $tense, ')
          ..write('person: $person, ')
          ..write('alt: $alt, ')
          ..write('form: $form')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(verbId, tense, person, alt, form);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conjugation &&
          other.verbId == this.verbId &&
          other.tense == this.tense &&
          other.person == this.person &&
          other.alt == this.alt &&
          other.form == this.form);
}

class ConjugationsCompanion extends UpdateCompanion<Conjugation> {
  final Value<int> verbId;
  final Value<String> tense;
  final Value<int> person;
  final Value<int> alt;
  final Value<String> form;
  const ConjugationsCompanion({
    this.verbId = const Value.absent(),
    this.tense = const Value.absent(),
    this.person = const Value.absent(),
    this.alt = const Value.absent(),
    this.form = const Value.absent(),
  });
  ConjugationsCompanion.insert({
    required int verbId,
    required String tense,
    required int person,
    required int alt,
    required String form,
  }) : verbId = Value(verbId),
       tense = Value(tense),
       person = Value(person),
       alt = Value(alt),
       form = Value(form);
  static Insertable<Conjugation> custom({
    Expression<int>? verbId,
    Expression<String>? tense,
    Expression<int>? person,
    Expression<int>? alt,
    Expression<String>? form,
  }) {
    return RawValuesInsertable({
      if (verbId != null) 'verb_id': verbId,
      if (tense != null) 'tense': tense,
      if (person != null) 'person': person,
      if (alt != null) 'alt': alt,
      if (form != null) 'form': form,
    });
  }

  ConjugationsCompanion copyWith({
    Value<int>? verbId,
    Value<String>? tense,
    Value<int>? person,
    Value<int>? alt,
    Value<String>? form,
  }) {
    return ConjugationsCompanion(
      verbId: verbId ?? this.verbId,
      tense: tense ?? this.tense,
      person: person ?? this.person,
      alt: alt ?? this.alt,
      form: form ?? this.form,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (verbId.present) {
      map['verb_id'] = Variable<int>(verbId.value);
    }
    if (tense.present) {
      map['tense'] = Variable<String>(tense.value);
    }
    if (person.present) {
      map['person'] = Variable<int>(person.value);
    }
    if (alt.present) {
      map['alt'] = Variable<int>(alt.value);
    }
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConjugationsCompanion(')
          ..write('verbId: $verbId, ')
          ..write('tense: $tense, ')
          ..write('person: $person, ')
          ..write('alt: $alt, ')
          ..write('form: $form')
          ..write(')'))
        .toString();
  }
}

class TheoryTopics extends Table with TableInfo<TheoryTopics, TheoryTopic> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TheoryTopics(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, level, ord, title, summary];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'theory_topics';
  @override
  VerificationContext validateIntegrity(
    Insertable<TheoryTopic> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TheoryTopic map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TheoryTopic(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
    );
  }

  @override
  TheoryTopics createAlias(String alias) {
    return TheoryTopics(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TheoryTopic extends DataClass implements Insertable<TheoryTopic> {
  final String id;
  final String level;
  final int ord;
  final String title;
  final String summary;
  const TheoryTopic({
    required this.id,
    required this.level,
    required this.ord,
    required this.title,
    required this.summary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['level'] = Variable<String>(level);
    map['ord'] = Variable<int>(ord);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    return map;
  }

  TheoryTopicsCompanion toCompanion(bool nullToAbsent) {
    return TheoryTopicsCompanion(
      id: Value(id),
      level: Value(level),
      ord: Value(ord),
      title: Value(title),
      summary: Value(summary),
    );
  }

  factory TheoryTopic.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TheoryTopic(
      id: serializer.fromJson<String>(json['id']),
      level: serializer.fromJson<String>(json['level']),
      ord: serializer.fromJson<int>(json['ord']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'level': serializer.toJson<String>(level),
      'ord': serializer.toJson<int>(ord),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
    };
  }

  TheoryTopic copyWith({
    String? id,
    String? level,
    int? ord,
    String? title,
    String? summary,
  }) => TheoryTopic(
    id: id ?? this.id,
    level: level ?? this.level,
    ord: ord ?? this.ord,
    title: title ?? this.title,
    summary: summary ?? this.summary,
  );
  TheoryTopic copyWithCompanion(TheoryTopicsCompanion data) {
    return TheoryTopic(
      id: data.id.present ? data.id.value : this.id,
      level: data.level.present ? data.level.value : this.level,
      ord: data.ord.present ? data.ord.value : this.ord,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TheoryTopic(')
          ..write('id: $id, ')
          ..write('level: $level, ')
          ..write('ord: $ord, ')
          ..write('title: $title, ')
          ..write('summary: $summary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, level, ord, title, summary);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TheoryTopic &&
          other.id == this.id &&
          other.level == this.level &&
          other.ord == this.ord &&
          other.title == this.title &&
          other.summary == this.summary);
}

class TheoryTopicsCompanion extends UpdateCompanion<TheoryTopic> {
  final Value<String> id;
  final Value<String> level;
  final Value<int> ord;
  final Value<String> title;
  final Value<String> summary;
  final Value<int> rowid;
  const TheoryTopicsCompanion({
    this.id = const Value.absent(),
    this.level = const Value.absent(),
    this.ord = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TheoryTopicsCompanion.insert({
    required String id,
    required String level,
    required int ord,
    required String title,
    required String summary,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       level = Value(level),
       ord = Value(ord),
       title = Value(title),
       summary = Value(summary);
  static Insertable<TheoryTopic> custom({
    Expression<String>? id,
    Expression<String>? level,
    Expression<int>? ord,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (level != null) 'level': level,
      if (ord != null) 'ord': ord,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TheoryTopicsCompanion copyWith({
    Value<String>? id,
    Value<String>? level,
    Value<int>? ord,
    Value<String>? title,
    Value<String>? summary,
    Value<int>? rowid,
  }) {
    return TheoryTopicsCompanion(
      id: id ?? this.id,
      level: level ?? this.level,
      ord: ord ?? this.ord,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TheoryTopicsCompanion(')
          ..write('id: $id, ')
          ..write('level: $level, ')
          ..write('ord: $ord, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TheoryCards extends Table with TableInfo<TheoryCards, TheoryCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TheoryCards(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _tableJsonMeta = const VerificationMeta(
    'tableJson',
  );
  late final GeneratedColumn<String> tableJson = GeneratedColumn<String>(
    'table_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _examplesJsonMeta = const VerificationMeta(
    'examplesJson',
  );
  late final GeneratedColumn<String> examplesJson = GeneratedColumn<String>(
    'examples_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    topicId,
    ord,
    title,
    body,
    tableJson,
    examplesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'theory_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<TheoryCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('table_json')) {
      context.handle(
        _tableJsonMeta,
        tableJson.isAcceptableOrUnknown(data['table_json']!, _tableJsonMeta),
      );
    }
    if (data.containsKey('examples_json')) {
      context.handle(
        _examplesJsonMeta,
        examplesJson.isAcceptableOrUnknown(
          data['examples_json']!,
          _examplesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_examplesJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TheoryCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TheoryCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      tableJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_json'],
      ),
      examplesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}examples_json'],
      )!,
    );
  }

  @override
  TheoryCards createAlias(String alias) {
    return TheoryCards(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TheoryCard extends DataClass implements Insertable<TheoryCard> {
  final int id;
  final String topicId;
  final int ord;
  final String title;
  final String body;
  final String? tableJson;
  final String examplesJson;
  const TheoryCard({
    required this.id,
    required this.topicId,
    required this.ord,
    required this.title,
    required this.body,
    this.tableJson,
    required this.examplesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['topic_id'] = Variable<String>(topicId);
    map['ord'] = Variable<int>(ord);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || tableJson != null) {
      map['table_json'] = Variable<String>(tableJson);
    }
    map['examples_json'] = Variable<String>(examplesJson);
    return map;
  }

  TheoryCardsCompanion toCompanion(bool nullToAbsent) {
    return TheoryCardsCompanion(
      id: Value(id),
      topicId: Value(topicId),
      ord: Value(ord),
      title: Value(title),
      body: Value(body),
      tableJson: tableJson == null && nullToAbsent
          ? const Value.absent()
          : Value(tableJson),
      examplesJson: Value(examplesJson),
    );
  }

  factory TheoryCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TheoryCard(
      id: serializer.fromJson<int>(json['id']),
      topicId: serializer.fromJson<String>(json['topic_id']),
      ord: serializer.fromJson<int>(json['ord']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      tableJson: serializer.fromJson<String?>(json['table_json']),
      examplesJson: serializer.fromJson<String>(json['examples_json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'topic_id': serializer.toJson<String>(topicId),
      'ord': serializer.toJson<int>(ord),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'table_json': serializer.toJson<String?>(tableJson),
      'examples_json': serializer.toJson<String>(examplesJson),
    };
  }

  TheoryCard copyWith({
    int? id,
    String? topicId,
    int? ord,
    String? title,
    String? body,
    Value<String?> tableJson = const Value.absent(),
    String? examplesJson,
  }) => TheoryCard(
    id: id ?? this.id,
    topicId: topicId ?? this.topicId,
    ord: ord ?? this.ord,
    title: title ?? this.title,
    body: body ?? this.body,
    tableJson: tableJson.present ? tableJson.value : this.tableJson,
    examplesJson: examplesJson ?? this.examplesJson,
  );
  TheoryCard copyWithCompanion(TheoryCardsCompanion data) {
    return TheoryCard(
      id: data.id.present ? data.id.value : this.id,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      ord: data.ord.present ? data.ord.value : this.ord,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      tableJson: data.tableJson.present ? data.tableJson.value : this.tableJson,
      examplesJson: data.examplesJson.present
          ? data.examplesJson.value
          : this.examplesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TheoryCard(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('ord: $ord, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('tableJson: $tableJson, ')
          ..write('examplesJson: $examplesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, topicId, ord, title, body, tableJson, examplesJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TheoryCard &&
          other.id == this.id &&
          other.topicId == this.topicId &&
          other.ord == this.ord &&
          other.title == this.title &&
          other.body == this.body &&
          other.tableJson == this.tableJson &&
          other.examplesJson == this.examplesJson);
}

class TheoryCardsCompanion extends UpdateCompanion<TheoryCard> {
  final Value<int> id;
  final Value<String> topicId;
  final Value<int> ord;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> tableJson;
  final Value<String> examplesJson;
  const TheoryCardsCompanion({
    this.id = const Value.absent(),
    this.topicId = const Value.absent(),
    this.ord = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.tableJson = const Value.absent(),
    this.examplesJson = const Value.absent(),
  });
  TheoryCardsCompanion.insert({
    this.id = const Value.absent(),
    required String topicId,
    required int ord,
    required String title,
    required String body,
    this.tableJson = const Value.absent(),
    required String examplesJson,
  }) : topicId = Value(topicId),
       ord = Value(ord),
       title = Value(title),
       body = Value(body),
       examplesJson = Value(examplesJson);
  static Insertable<TheoryCard> custom({
    Expression<int>? id,
    Expression<String>? topicId,
    Expression<int>? ord,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? tableJson,
    Expression<String>? examplesJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topicId != null) 'topic_id': topicId,
      if (ord != null) 'ord': ord,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (tableJson != null) 'table_json': tableJson,
      if (examplesJson != null) 'examples_json': examplesJson,
    });
  }

  TheoryCardsCompanion copyWith({
    Value<int>? id,
    Value<String>? topicId,
    Value<int>? ord,
    Value<String>? title,
    Value<String>? body,
    Value<String?>? tableJson,
    Value<String>? examplesJson,
  }) {
    return TheoryCardsCompanion(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      ord: ord ?? this.ord,
      title: title ?? this.title,
      body: body ?? this.body,
      tableJson: tableJson ?? this.tableJson,
      examplesJson: examplesJson ?? this.examplesJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (tableJson.present) {
      map['table_json'] = Variable<String>(tableJson.value);
    }
    if (examplesJson.present) {
      map['examples_json'] = Variable<String>(examplesJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TheoryCardsCompanion(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('ord: $ord, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('tableJson: $tableJson, ')
          ..write('examplesJson: $examplesJson')
          ..write(')'))
        .toString();
  }
}

class StarterBooks extends Table with TableInfo<StarterBooks, StarterBook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  StarterBooks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  late final GeneratedColumn<String> year = GeneratedColumn<String>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ord,
    title,
    author,
    year,
    level,
    description,
    source,
    body,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'starter_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<StarterBook> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    } else if (isInserting) {
      context.missing(_authorMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StarterBook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StarterBook(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}year'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  StarterBooks createAlias(String alias) {
    return StarterBooks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class StarterBook extends DataClass implements Insertable<StarterBook> {
  final int id;
  final int ord;
  final String title;
  final String author;
  final String year;
  final String level;
  final String description;
  final String source;
  final String body;
  const StarterBook({
    required this.id,
    required this.ord,
    required this.title,
    required this.author,
    required this.year,
    required this.level,
    required this.description,
    required this.source,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ord'] = Variable<int>(ord);
    map['title'] = Variable<String>(title);
    map['author'] = Variable<String>(author);
    map['year'] = Variable<String>(year);
    map['level'] = Variable<String>(level);
    map['description'] = Variable<String>(description);
    map['source'] = Variable<String>(source);
    map['body'] = Variable<String>(body);
    return map;
  }

  StarterBooksCompanion toCompanion(bool nullToAbsent) {
    return StarterBooksCompanion(
      id: Value(id),
      ord: Value(ord),
      title: Value(title),
      author: Value(author),
      year: Value(year),
      level: Value(level),
      description: Value(description),
      source: Value(source),
      body: Value(body),
    );
  }

  factory StarterBook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StarterBook(
      id: serializer.fromJson<int>(json['id']),
      ord: serializer.fromJson<int>(json['ord']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String>(json['author']),
      year: serializer.fromJson<String>(json['year']),
      level: serializer.fromJson<String>(json['level']),
      description: serializer.fromJson<String>(json['description']),
      source: serializer.fromJson<String>(json['source']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ord': serializer.toJson<int>(ord),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String>(author),
      'year': serializer.toJson<String>(year),
      'level': serializer.toJson<String>(level),
      'description': serializer.toJson<String>(description),
      'source': serializer.toJson<String>(source),
      'body': serializer.toJson<String>(body),
    };
  }

  StarterBook copyWith({
    int? id,
    int? ord,
    String? title,
    String? author,
    String? year,
    String? level,
    String? description,
    String? source,
    String? body,
  }) => StarterBook(
    id: id ?? this.id,
    ord: ord ?? this.ord,
    title: title ?? this.title,
    author: author ?? this.author,
    year: year ?? this.year,
    level: level ?? this.level,
    description: description ?? this.description,
    source: source ?? this.source,
    body: body ?? this.body,
  );
  StarterBook copyWithCompanion(StarterBooksCompanion data) {
    return StarterBook(
      id: data.id.present ? data.id.value : this.id,
      ord: data.ord.present ? data.ord.value : this.ord,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      year: data.year.present ? data.year.value : this.year,
      level: data.level.present ? data.level.value : this.level,
      description: data.description.present
          ? data.description.value
          : this.description,
      source: data.source.present ? data.source.value : this.source,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StarterBook(')
          ..write('id: $id, ')
          ..write('ord: $ord, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('year: $year, ')
          ..write('level: $level, ')
          ..write('description: $description, ')
          ..write('source: $source, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ord,
    title,
    author,
    year,
    level,
    description,
    source,
    body,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StarterBook &&
          other.id == this.id &&
          other.ord == this.ord &&
          other.title == this.title &&
          other.author == this.author &&
          other.year == this.year &&
          other.level == this.level &&
          other.description == this.description &&
          other.source == this.source &&
          other.body == this.body);
}

class StarterBooksCompanion extends UpdateCompanion<StarterBook> {
  final Value<int> id;
  final Value<int> ord;
  final Value<String> title;
  final Value<String> author;
  final Value<String> year;
  final Value<String> level;
  final Value<String> description;
  final Value<String> source;
  final Value<String> body;
  const StarterBooksCompanion({
    this.id = const Value.absent(),
    this.ord = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.year = const Value.absent(),
    this.level = const Value.absent(),
    this.description = const Value.absent(),
    this.source = const Value.absent(),
    this.body = const Value.absent(),
  });
  StarterBooksCompanion.insert({
    this.id = const Value.absent(),
    required int ord,
    required String title,
    required String author,
    required String year,
    required String level,
    required String description,
    required String source,
    required String body,
  }) : ord = Value(ord),
       title = Value(title),
       author = Value(author),
       year = Value(year),
       level = Value(level),
       description = Value(description),
       source = Value(source),
       body = Value(body);
  static Insertable<StarterBook> custom({
    Expression<int>? id,
    Expression<int>? ord,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? year,
    Expression<String>? level,
    Expression<String>? description,
    Expression<String>? source,
    Expression<String>? body,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ord != null) 'ord': ord,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (year != null) 'year': year,
      if (level != null) 'level': level,
      if (description != null) 'description': description,
      if (source != null) 'source': source,
      if (body != null) 'body': body,
    });
  }

  StarterBooksCompanion copyWith({
    Value<int>? id,
    Value<int>? ord,
    Value<String>? title,
    Value<String>? author,
    Value<String>? year,
    Value<String>? level,
    Value<String>? description,
    Value<String>? source,
    Value<String>? body,
  }) {
    return StarterBooksCompanion(
      id: id ?? this.id,
      ord: ord ?? this.ord,
      title: title ?? this.title,
      author: author ?? this.author,
      year: year ?? this.year,
      level: level ?? this.level,
      description: description ?? this.description,
      source: source ?? this.source,
      body: body ?? this.body,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (year.present) {
      map['year'] = Variable<String>(year.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StarterBooksCompanion(')
          ..write('id: $id, ')
          ..write('ord: $ord, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('year: $year, ')
          ..write('level: $level, ')
          ..write('description: $description, ')
          ..write('source: $source, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }
}

class Meta extends Table with TableInfo<Meta, MetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Meta(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  MetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaData(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  Meta createAlias(String alias) {
    return Meta(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class MetaData extends DataClass implements Insertable<MetaData> {
  final String name;
  final String value;
  const MetaData({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  MetaCompanion toCompanion(bool nullToAbsent) {
    return MetaCompanion(name: Value(name), value: Value(value));
  }

  factory MetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaData(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  MetaData copyWith({String? name, String? value}) =>
      MetaData(name: name ?? this.name, value: value ?? this.value);
  MetaData copyWithCompanion(MetaCompanion data) {
    return MetaData(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaData(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetaData &&
          other.name == this.name &&
          other.value == this.value);
}

class MetaCompanion extends UpdateCompanion<MetaData> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const MetaCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<MetaData> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetaCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return MetaCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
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
    return (StringBuffer('MetaCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ContentDb extends GeneratedDatabase {
  _$ContentDb(QueryExecutor e) : super(e);
  $ContentDbManager get managers => $ContentDbManager(this);
  late final Words words = Words(this);
  late final WordForms wordForms = WordForms(this);
  late final Senses senses = Senses(this);
  late final Answers answers = Answers(this);
  late final Phrases phrases = Phrases(this);
  late final PhraseTranslations phraseTranslations = PhraseTranslations(this);
  late final Verbs verbs = Verbs(this);
  late final Conjugations conjugations = Conjugations(this);
  late final TheoryTopics theoryTopics = TheoryTopics(this);
  late final TheoryCards theoryCards = TheoryCards(this);
  late final StarterBooks starterBooks = StarterBooks(this);
  late final Meta meta = Meta(this);
  late final Index wordsWord = Index(
    'words_word',
    'CREATE INDEX words_word ON words (word)',
  );
  late final Index wordsRank = Index(
    'words_rank',
    'CREATE INDEX words_rank ON words (rank)',
  );
  late final Index sensesWord = Index(
    'senses_word',
    'CREATE INDEX senses_word ON senses (word_id)',
  );
  late final Index answersAnswer = Index(
    'answers_answer',
    'CREATE INDEX answers_answer ON answers (answer)',
  );
  late final Index answersSense = Index(
    'answers_sense',
    'CREATE INDEX answers_sense ON answers (sense_id)',
  );
  late final Index wordFormsForm = Index(
    'word_forms_form',
    'CREATE INDEX word_forms_form ON word_forms (form)',
  );
  late final Index phrasesRank = Index(
    'phrases_rank',
    'CREATE INDEX phrases_rank ON phrases (rank)',
  );
  late final Index phraseTranslationsPhrase = Index(
    'phrase_translations_phrase',
    'CREATE INDEX phrase_translations_phrase ON phrase_translations (phrase_id)',
  );
  late final Index phraseTranslationsEnglish = Index(
    'phrase_translations_english',
    'CREATE INDEX phrase_translations_english ON phrase_translations (english)',
  );
  late final Index verbsInfinitive = Index(
    'verbs_infinitive',
    'CREATE INDEX verbs_infinitive ON verbs (infinitive)',
  );
  late final Index verbsRank = Index(
    'verbs_rank',
    'CREATE INDEX verbs_rank ON verbs (rank)',
  );
  late final Index conjugationsForm = Index(
    'conjugations_form',
    'CREATE INDEX conjugations_form ON conjugations (form)',
  );
  late final Index theoryCardsTopic = Index(
    'theory_cards_topic',
    'CREATE INDEX theory_cards_topic ON theory_cards (topic_id)',
  );
  Selectable<Word> wordById(int id) {
    return customSelect(
      'SELECT * FROM words WHERE id = ?1',
      variables: [Variable<int>(id)],
      readsFrom: {this.words},
    ).asyncMap(this.words.mapFromRow);
  }

  Selectable<Word> wordsByText(String word) {
    return customSelect(
      'SELECT * FROM words WHERE word = ?1',
      variables: [Variable<String>(word)],
      readsFrom: {this.words},
    ).asyncMap(this.words.mapFromRow);
  }

  Selectable<Word> wordsByForm(String form) {
    return customSelect(
      'SELECT w.* FROM word_forms AS f INNER JOIN words AS w ON w.id = f.word_id WHERE f.form = ?1',
      variables: [Variable<String>(form)],
      readsFrom: {this.wordForms, this.words},
    ).asyncMap(this.words.mapFromRow);
  }

  Selectable<Word> randomWord(int maxRank, int regions) {
    return customSelect(
      'SELECT * FROM words WHERE rank <= ?1 AND (region & ?2) != 0 ORDER BY random() LIMIT 1',
      variables: [Variable<int>(maxRank), Variable<int>(regions)],
      readsFrom: {this.words},
    ).asyncMap(this.words.mapFromRow);
  }

  Selectable<Word> randomPromptableWord(int maxRank, int regions) {
    return customSelect(
      'SELECT * FROM words WHERE rank <= ?1 AND (region & ?2) != 0 AND promptable = 1 ORDER BY random() LIMIT 1',
      variables: [Variable<int>(maxRank), Variable<int>(regions)],
      readsFrom: {this.words},
    ).asyncMap(this.words.mapFromRow);
  }

  Selectable<Sense> sensesForWord(int wordId) {
    return customSelect(
      'SELECT * FROM senses WHERE word_id = ?1 ORDER BY ord',
      variables: [Variable<int>(wordId)],
      readsFrom: {this.senses},
    ).asyncMap(this.senses.mapFromRow);
  }

  Selectable<AnswersForWordResult> answersForWord(int wordId) {
    return customSelect(
      'SELECT a.answer, s.region FROM answers AS a INNER JOIN senses AS s ON s.id = a.sense_id WHERE a.word_id = ?1',
      variables: [Variable<int>(wordId)],
      readsFrom: {this.answers, this.senses},
    ).map(
      (QueryRow row) => AnswersForWordResult(
        answer: row.read<String>('answer'),
        region: row.read<int>('region'),
      ),
    );
  }

  Selectable<String> answersForSense(int senseId) {
    return customSelect(
      'SELECT answer FROM answers WHERE sense_id = ?1',
      variables: [Variable<int>(senseId)],
      readsFrom: {this.answers},
    ).map((QueryRow row) => row.read<String>('answer'));
  }

  Selectable<WordsForAnswersResult> wordsForAnswers(List<String> answers) {
    var $arrayStartIndex = 1;
    final expandedanswers = $expandVar($arrayStartIndex, answers.length);
    $arrayStartIndex += answers.length;
    return customSelect(
      'SELECT DISTINCT w.word, w.id AS word_id, s.region FROM answers AS a INNER JOIN senses AS s ON s.id = a.sense_id INNER JOIN words AS w ON w.id = a.word_id WHERE a.answer IN ($expandedanswers)',
      variables: [for (var $ in answers) Variable<String>($)],
      readsFrom: {this.words, this.senses, this.answers},
    ).map(
      (QueryRow row) => WordsForAnswersResult(
        word: row.read<String>('word'),
        wordId: row.read<int>('word_id'),
        region: row.read<int>('region'),
      ),
    );
  }

  Selectable<Phrase> phraseById(int id) {
    return customSelect(
      'SELECT * FROM phrases WHERE id = ?1',
      variables: [Variable<int>(id)],
      readsFrom: {this.phrases},
    ).asyncMap(this.phrases.mapFromRow);
  }

  Selectable<Phrase> randomPhrase(int maxRank) {
    return customSelect(
      'SELECT * FROM phrases WHERE rank <= ?1 ORDER BY random() LIMIT 1',
      variables: [Variable<int>(maxRank)],
      readsFrom: {this.phrases},
    ).asyncMap(this.phrases.mapFromRow);
  }

  Selectable<String> translationsForPhrase(int phraseId) {
    return customSelect(
      'SELECT english FROM phrase_translations WHERE phrase_id = ?1',
      variables: [Variable<int>(phraseId)],
      readsFrom: {this.phraseTranslations},
    ).map((QueryRow row) => row.read<String>('english'));
  }

  Selectable<String> phrasesForEnglish(List<String> english) {
    var $arrayStartIndex = 1;
    final expandedenglish = $expandVar($arrayStartIndex, english.length);
    $arrayStartIndex += english.length;
    return customSelect(
      'SELECT p.spanish FROM phrase_translations AS t INNER JOIN phrases AS p ON p.id = t.phrase_id WHERE t.english IN ($expandedenglish)',
      variables: [for (var $ in english) Variable<String>($)],
      readsFrom: {this.phrases, this.phraseTranslations},
    ).map((QueryRow row) => row.read<String>('spanish'));
  }

  Selectable<Phrase> phrasesByText(String spanish) {
    return customSelect(
      'SELECT * FROM phrases WHERE spanish = ?1',
      variables: [Variable<String>(spanish)],
      readsFrom: {this.phrases},
    ).asyncMap(this.phrases.mapFromRow);
  }

  Selectable<Verb> verbById(int id) {
    return customSelect(
      'SELECT * FROM verbs WHERE id = ?1',
      variables: [Variable<int>(id)],
      readsFrom: {this.verbs},
    ).asyncMap(this.verbs.mapFromRow);
  }

  Selectable<Verb> verbByInfinitive(String infinitive) {
    return customSelect(
      'SELECT * FROM verbs WHERE infinitive = ?1 LIMIT 1',
      variables: [Variable<String>(infinitive)],
      readsFrom: {this.verbs},
    ).asyncMap(this.verbs.mapFromRow);
  }

  Selectable<Verb> randomVerb(int maxRank) {
    return customSelect(
      'SELECT * FROM verbs WHERE rank <= ?1 ORDER BY random() LIMIT 1',
      variables: [Variable<int>(maxRank)],
      readsFrom: {this.verbs},
    ).asyncMap(this.verbs.mapFromRow);
  }

  Selectable<Verb> searchVerbs(String prefix) {
    return customSelect(
      'SELECT * FROM verbs WHERE infinitive LIKE ?1 ORDER BY rank LIMIT 30',
      variables: [Variable<String>(prefix)],
      readsFrom: {this.verbs},
    ).asyncMap(this.verbs.mapFromRow);
  }

  Selectable<Conjugation> conjugationsForVerb(int verbId) {
    return customSelect(
      'SELECT * FROM conjugations WHERE verb_id = ?1 ORDER BY tense, person, alt',
      variables: [Variable<int>(verbId)],
      readsFrom: {this.conjugations},
    ).asyncMap(this.conjugations.mapFromRow);
  }

  Selectable<String> conjugationCell(int verbId, String tense, int person) {
    return customSelect(
      'SELECT form FROM conjugations WHERE verb_id = ?1 AND tense = ?2 AND person = ?3 ORDER BY alt',
      variables: [
        Variable<int>(verbId),
        Variable<String>(tense),
        Variable<int>(person),
      ],
      readsFrom: {this.conjugations},
    ).map((QueryRow row) => row.read<String>('form'));
  }

  Selectable<FormsLookupResult> formsLookup(String form) {
    return customSelect(
      'SELECT c.verb_id, c.tense, c.person, v.infinitive FROM conjugations AS c INNER JOIN verbs AS v ON v.id = c.verb_id WHERE c.form = ?1 ORDER BY v.rank',
      variables: [Variable<String>(form)],
      readsFrom: {this.conjugations, this.verbs},
    ).map(
      (QueryRow row) => FormsLookupResult(
        verbId: row.read<int>('verb_id'),
        tense: row.read<String>('tense'),
        person: row.read<int>('person'),
        infinitive: row.read<String>('infinitive'),
      ),
    );
  }

  Selectable<Verb> participleLookup(String form) {
    return customSelect(
      'SELECT * FROM verbs WHERE participle = ?1 OR gerund = ?1 ORDER BY rank',
      variables: [Variable<String>(form)],
      readsFrom: {this.verbs},
    ).asyncMap(this.verbs.mapFromRow);
  }

  Selectable<TheoryTopic> topicsForLevel(String level) {
    return customSelect(
      'SELECT * FROM theory_topics WHERE level = ?1 ORDER BY ord',
      variables: [Variable<String>(level)],
      readsFrom: {this.theoryTopics},
    ).asyncMap(this.theoryTopics.mapFromRow);
  }

  Selectable<TheoryTopic> topicById(String id) {
    return customSelect(
      'SELECT * FROM theory_topics WHERE id = ?1',
      variables: [Variable<String>(id)],
      readsFrom: {this.theoryTopics},
    ).asyncMap(this.theoryTopics.mapFromRow);
  }

  Selectable<TheoryCard> cardsForTopic(String topicId) {
    return customSelect(
      'SELECT * FROM theory_cards WHERE topic_id = ?1 ORDER BY ord',
      variables: [Variable<String>(topicId)],
      readsFrom: {this.theoryCards},
    ).asyncMap(this.theoryCards.mapFromRow);
  }

  Selectable<TopicCountsResult> topicCounts() {
    return customSelect(
      'SELECT level, COUNT(*) AS topics FROM theory_topics GROUP BY level',
      variables: [],
      readsFrom: {this.theoryTopics},
    ).map(
      (QueryRow row) => TopicCountsResult(
        level: row.read<String>('level'),
        topics: row.read<int>('topics'),
      ),
    );
  }

  Selectable<StarterBookListResult> starterBookList() {
    return customSelect(
      'SELECT id, ord, title, author, year, level, description, source, length(body) AS chars FROM starter_books ORDER BY ord',
      variables: [],
      readsFrom: {this.starterBooks},
    ).map(
      (QueryRow row) => StarterBookListResult(
        id: row.read<int>('id'),
        ord: row.read<int>('ord'),
        title: row.read<String>('title'),
        author: row.read<String>('author'),
        year: row.read<String>('year'),
        level: row.read<String>('level'),
        description: row.read<String>('description'),
        source: row.read<String>('source'),
        chars: row.read<int>('chars'),
      ),
    );
  }

  Selectable<StarterBook> starterBookById(int id) {
    return customSelect(
      'SELECT * FROM starter_books WHERE id = ?1',
      variables: [Variable<int>(id)],
      readsFrom: {this.starterBooks},
    ).asyncMap(this.starterBooks.mapFromRow);
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    words,
    wordForms,
    senses,
    answers,
    phrases,
    phraseTranslations,
    verbs,
    conjugations,
    theoryTopics,
    theoryCards,
    starterBooks,
    meta,
    wordsWord,
    wordsRank,
    sensesWord,
    answersAnswer,
    answersSense,
    wordFormsForm,
    phrasesRank,
    phraseTranslationsPhrase,
    phraseTranslationsEnglish,
    verbsInfinitive,
    verbsRank,
    conjugationsForm,
    theoryCardsTopic,
  ];
}

typedef $WordsCreateCompanionBuilder = WordsCompanion Function({
  Value<int> id,
  required String word,
  required int rank,
  required String pos,
  Value<String?> gender,
  required int region,
  required int promptable,
});
typedef $WordsUpdateCompanionBuilder = WordsCompanion Function({
  Value<int> id,
  Value<String> word,
  Value<int> rank,
  Value<String> pos,
  Value<String?> gender,
  Value<int> region,
  Value<int> promptable,
});

class $WordsFilterComposer extends Composer<_$ContentDb, Words> {
  $WordsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get promptable => $composableBuilder(
    column: $table.promptable,
    builder: (column) => ColumnFilters(column),
  );
}

class $WordsOrderingComposer extends Composer<_$ContentDb, Words> {
  $WordsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get promptable => $composableBuilder(
    column: $table.promptable,
    builder: (column) => ColumnOrderings(column),
  );
}

class $WordsAnnotationComposer extends Composer<_$ContentDb, Words> {
  $WordsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<String> get pos =>
      $composableBuilder(column: $table.pos, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<int> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<int> get promptable => $composableBuilder(
    column: $table.promptable,
    builder: (column) => column,
  );
}

class $WordsTableManager
    extends
        RootTableManager<
          _$ContentDb,
          Words,
          Word,
          $WordsFilterComposer,
          $WordsOrderingComposer,
          $WordsAnnotationComposer,
          $WordsCreateCompanionBuilder,
          $WordsUpdateCompanionBuilder,
          (Word, BaseReferences<_$ContentDb, Words, Word>),
          Word,
          PrefetchHooks Function()
        > {
  $WordsTableManager(_$ContentDb db, Words table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $WordsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $WordsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $WordsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<String> pos = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<int> region = const Value.absent(),
                Value<int> promptable = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                word: word,
                rank: rank,
                pos: pos,
                gender: gender,
                region: region,
                promptable: promptable,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String word,
                required int rank,
                required String pos,
                Value<String?> gender = const Value.absent(),
                required int region,
                required int promptable,
              }) => WordsCompanion.insert(
                id: id,
                word: word,
                rank: rank,
                pos: pos,
                gender: gender,
                region: region,
                promptable: promptable,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Words, Word>(table),
                  BaseReferences<_$ContentDb, Words, Word>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $WordsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      Words,
      Word,
      $WordsFilterComposer,
      $WordsOrderingComposer,
      $WordsAnnotationComposer,
      $WordsCreateCompanionBuilder,
      $WordsUpdateCompanionBuilder,
      (Word, BaseReferences<_$ContentDb, Words, Word>),
      Word,
      PrefetchHooks Function()
    >;
typedef $WordFormsCreateCompanionBuilder = WordFormsCompanion Function({
  required String form,
  required int wordId,
  Value<int> rowid,
});
typedef $WordFormsUpdateCompanionBuilder = WordFormsCompanion Function({
  Value<String> form,
  Value<int> wordId,
  Value<int> rowid,
});

class $WordFormsFilterComposer extends Composer<_$ContentDb, WordForms> {
  $WordFormsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );
}

class $WordFormsOrderingComposer extends Composer<_$ContentDb, WordForms> {
  $WordFormsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $WordFormsAnnotationComposer extends Composer<_$ContentDb, WordForms> {
  $WordFormsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);
}

class $WordFormsTableManager
    extends
        RootTableManager<
          _$ContentDb,
          WordForms,
          WordForm,
          $WordFormsFilterComposer,
          $WordFormsOrderingComposer,
          $WordFormsAnnotationComposer,
          $WordFormsCreateCompanionBuilder,
          $WordFormsUpdateCompanionBuilder,
          (WordForm, BaseReferences<_$ContentDb, WordForms, WordForm>),
          WordForm,
          PrefetchHooks Function()
        > {
  $WordFormsTableManager(_$ContentDb db, WordForms table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $WordFormsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $WordFormsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $WordFormsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> form = const Value.absent(),
            Value<int> wordId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => WordFormsCompanion(form: form, wordId: wordId, rowid: rowid),
          createCompanionCallback:
              ({
                required String form,
                required int wordId,
                Value<int> rowid = const Value.absent(),
              }) => WordFormsCompanion.insert(
                form: form,
                wordId: wordId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<WordForms, WordForm>(table),
                  BaseReferences<_$ContentDb, WordForms, WordForm>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $WordFormsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      WordForms,
      WordForm,
      $WordFormsFilterComposer,
      $WordFormsOrderingComposer,
      $WordFormsAnnotationComposer,
      $WordFormsCreateCompanionBuilder,
      $WordFormsUpdateCompanionBuilder,
      (WordForm, BaseReferences<_$ContentDb, WordForms, WordForm>),
      WordForm,
      PrefetchHooks Function()
    >;
typedef $SensesCreateCompanionBuilder = SensesCompanion Function({
  Value<int> id,
  required int wordId,
  required int ord,
  required String pos,
  required String gloss,
  required String labels,
  required int region,
  required int rare,
  Value<String?> prompt,
});
typedef $SensesUpdateCompanionBuilder = SensesCompanion Function({
  Value<int> id,
  Value<int> wordId,
  Value<int> ord,
  Value<String> pos,
  Value<String> gloss,
  Value<String> labels,
  Value<int> region,
  Value<int> rare,
  Value<String?> prompt,
});

class $SensesFilterComposer extends Composer<_$ContentDb, Senses> {
  $SensesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gloss => $composableBuilder(
    column: $table.gloss,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labels => $composableBuilder(
    column: $table.labels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rare => $composableBuilder(
    column: $table.rare,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );
}

class $SensesOrderingComposer extends Composer<_$ContentDb, Senses> {
  $SensesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gloss => $composableBuilder(
    column: $table.gloss,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labels => $composableBuilder(
    column: $table.labels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rare => $composableBuilder(
    column: $table.rare,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SensesAnnotationComposer extends Composer<_$ContentDb, Senses> {
  $SensesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<String> get pos =>
      $composableBuilder(column: $table.pos, builder: (column) => column);

  GeneratedColumn<String> get gloss =>
      $composableBuilder(column: $table.gloss, builder: (column) => column);

  GeneratedColumn<String> get labels =>
      $composableBuilder(column: $table.labels, builder: (column) => column);

  GeneratedColumn<int> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<int> get rare =>
      $composableBuilder(column: $table.rare, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);
}

class $SensesTableManager
    extends
        RootTableManager<
          _$ContentDb,
          Senses,
          Sense,
          $SensesFilterComposer,
          $SensesOrderingComposer,
          $SensesAnnotationComposer,
          $SensesCreateCompanionBuilder,
          $SensesUpdateCompanionBuilder,
          (Sense, BaseReferences<_$ContentDb, Senses, Sense>),
          Sense,
          PrefetchHooks Function()
        > {
  $SensesTableManager(_$ContentDb db, Senses table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SensesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SensesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SensesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> wordId = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<String> pos = const Value.absent(),
                Value<String> gloss = const Value.absent(),
                Value<String> labels = const Value.absent(),
                Value<int> region = const Value.absent(),
                Value<int> rare = const Value.absent(),
                Value<String?> prompt = const Value.absent(),
              }) => SensesCompanion(
                id: id,
                wordId: wordId,
                ord: ord,
                pos: pos,
                gloss: gloss,
                labels: labels,
                region: region,
                rare: rare,
                prompt: prompt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int wordId,
                required int ord,
                required String pos,
                required String gloss,
                required String labels,
                required int region,
                required int rare,
                Value<String?> prompt = const Value.absent(),
              }) => SensesCompanion.insert(
                id: id,
                wordId: wordId,
                ord: ord,
                pos: pos,
                gloss: gloss,
                labels: labels,
                region: region,
                rare: rare,
                prompt: prompt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Senses, Sense>(table),
                  BaseReferences<_$ContentDb, Senses, Sense>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SensesProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      Senses,
      Sense,
      $SensesFilterComposer,
      $SensesOrderingComposer,
      $SensesAnnotationComposer,
      $SensesCreateCompanionBuilder,
      $SensesUpdateCompanionBuilder,
      (Sense, BaseReferences<_$ContentDb, Senses, Sense>),
      Sense,
      PrefetchHooks Function()
    >;
typedef $AnswersCreateCompanionBuilder = AnswersCompanion Function({
  required String answer,
  required int senseId,
  required int wordId,
  Value<int> rowid,
});
typedef $AnswersUpdateCompanionBuilder = AnswersCompanion Function({
  Value<String> answer,
  Value<int> senseId,
  Value<int> wordId,
  Value<int> rowid,
});

class $AnswersFilterComposer extends Composer<_$ContentDb, Answers> {
  $AnswersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get senseId => $composableBuilder(
    column: $table.senseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );
}

class $AnswersOrderingComposer extends Composer<_$ContentDb, Answers> {
  $AnswersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get senseId => $composableBuilder(
    column: $table.senseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AnswersAnnotationComposer extends Composer<_$ContentDb, Answers> {
  $AnswersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<int> get senseId =>
      $composableBuilder(column: $table.senseId, builder: (column) => column);

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);
}

class $AnswersTableManager
    extends
        RootTableManager<
          _$ContentDb,
          Answers,
          Answer,
          $AnswersFilterComposer,
          $AnswersOrderingComposer,
          $AnswersAnnotationComposer,
          $AnswersCreateCompanionBuilder,
          $AnswersUpdateCompanionBuilder,
          (Answer, BaseReferences<_$ContentDb, Answers, Answer>),
          Answer,
          PrefetchHooks Function()
        > {
  $AnswersTableManager(_$ContentDb db, Answers table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AnswersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AnswersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AnswersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> answer = const Value.absent(),
                Value<int> senseId = const Value.absent(),
                Value<int> wordId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnswersCompanion(
                answer: answer,
                senseId: senseId,
                wordId: wordId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String answer,
                required int senseId,
                required int wordId,
                Value<int> rowid = const Value.absent(),
              }) => AnswersCompanion.insert(
                answer: answer,
                senseId: senseId,
                wordId: wordId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Answers, Answer>(table),
                  BaseReferences<_$ContentDb, Answers, Answer>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AnswersProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      Answers,
      Answer,
      $AnswersFilterComposer,
      $AnswersOrderingComposer,
      $AnswersAnnotationComposer,
      $AnswersCreateCompanionBuilder,
      $AnswersUpdateCompanionBuilder,
      (Answer, BaseReferences<_$ContentDb, Answers, Answer>),
      Answer,
      PrefetchHooks Function()
    >;
typedef $PhrasesCreateCompanionBuilder = PhrasesCompanion Function({
  Value<int> id,
  required String spanish,
  required int rank,
});
typedef $PhrasesUpdateCompanionBuilder = PhrasesCompanion Function({
  Value<int> id,
  Value<String> spanish,
  Value<int> rank,
});

class $PhrasesFilterComposer extends Composer<_$ContentDb, Phrases> {
  $PhrasesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spanish => $composableBuilder(
    column: $table.spanish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );
}

class $PhrasesOrderingComposer extends Composer<_$ContentDb, Phrases> {
  $PhrasesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spanish => $composableBuilder(
    column: $table.spanish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PhrasesAnnotationComposer extends Composer<_$ContentDb, Phrases> {
  $PhrasesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get spanish =>
      $composableBuilder(column: $table.spanish, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);
}

class $PhrasesTableManager
    extends
        RootTableManager<
          _$ContentDb,
          Phrases,
          Phrase,
          $PhrasesFilterComposer,
          $PhrasesOrderingComposer,
          $PhrasesAnnotationComposer,
          $PhrasesCreateCompanionBuilder,
          $PhrasesUpdateCompanionBuilder,
          (Phrase, BaseReferences<_$ContentDb, Phrases, Phrase>),
          Phrase,
          PrefetchHooks Function()
        > {
  $PhrasesTableManager(_$ContentDb db, Phrases table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PhrasesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PhrasesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PhrasesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> spanish = const Value.absent(),
            Value<int> rank = const Value.absent(),
          }) => PhrasesCompanion(id: id, spanish: spanish, rank: rank),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String spanish,
            required int rank,
          }) => PhrasesCompanion.insert(id: id, spanish: spanish, rank: rank),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Phrases, Phrase>(table),
                  BaseReferences<_$ContentDb, Phrases, Phrase>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PhrasesProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      Phrases,
      Phrase,
      $PhrasesFilterComposer,
      $PhrasesOrderingComposer,
      $PhrasesAnnotationComposer,
      $PhrasesCreateCompanionBuilder,
      $PhrasesUpdateCompanionBuilder,
      (Phrase, BaseReferences<_$ContentDb, Phrases, Phrase>),
      Phrase,
      PrefetchHooks Function()
    >;
typedef $PhraseTranslationsCreateCompanionBuilder =
    PhraseTranslationsCompanion Function({
      required int phraseId,
      required String english,
      Value<int> rowid,
    });
typedef $PhraseTranslationsUpdateCompanionBuilder =
    PhraseTranslationsCompanion Function({
      Value<int> phraseId,
      Value<String> english,
      Value<int> rowid,
    });

class $PhraseTranslationsFilterComposer
    extends Composer<_$ContentDb, PhraseTranslations> {
  $PhraseTranslationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );
}

class $PhraseTranslationsOrderingComposer
    extends Composer<_$ContentDb, PhraseTranslations> {
  $PhraseTranslationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PhraseTranslationsAnnotationComposer
    extends Composer<_$ContentDb, PhraseTranslations> {
  $PhraseTranslationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get phraseId =>
      $composableBuilder(column: $table.phraseId, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);
}

class $PhraseTranslationsTableManager
    extends
        RootTableManager<
          _$ContentDb,
          PhraseTranslations,
          PhraseTranslation,
          $PhraseTranslationsFilterComposer,
          $PhraseTranslationsOrderingComposer,
          $PhraseTranslationsAnnotationComposer,
          $PhraseTranslationsCreateCompanionBuilder,
          $PhraseTranslationsUpdateCompanionBuilder,
          (
            PhraseTranslation,
            BaseReferences<_$ContentDb, PhraseTranslations, PhraseTranslation>,
          ),
          PhraseTranslation,
          PrefetchHooks Function()
        > {
  $PhraseTranslationsTableManager(_$ContentDb db, PhraseTranslations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PhraseTranslationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PhraseTranslationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PhraseTranslationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> phraseId = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhraseTranslationsCompanion(
                phraseId: phraseId,
                english: english,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int phraseId,
                required String english,
                Value<int> rowid = const Value.absent(),
              }) => PhraseTranslationsCompanion.insert(
                phraseId: phraseId,
                english: english,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PhraseTranslations, PhraseTranslation>(table),
                  BaseReferences<
                    _$ContentDb,
                    PhraseTranslations,
                    PhraseTranslation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PhraseTranslationsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      PhraseTranslations,
      PhraseTranslation,
      $PhraseTranslationsFilterComposer,
      $PhraseTranslationsOrderingComposer,
      $PhraseTranslationsAnnotationComposer,
      $PhraseTranslationsCreateCompanionBuilder,
      $PhraseTranslationsUpdateCompanionBuilder,
      (
        PhraseTranslation,
        BaseReferences<_$ContentDb, PhraseTranslations, PhraseTranslation>,
      ),
      PhraseTranslation,
      PrefetchHooks Function()
    >;
typedef $VerbsCreateCompanionBuilder = VerbsCompanion Function({
  Value<int> id,
  required String infinitive,
  Value<int?> wordId,
  required String english,
  required int rank,
  required String gerund,
  required String participle,
  required String source,
});
typedef $VerbsUpdateCompanionBuilder = VerbsCompanion Function({
  Value<int> id,
  Value<String> infinitive,
  Value<int?> wordId,
  Value<String> english,
  Value<int> rank,
  Value<String> gerund,
  Value<String> participle,
  Value<String> source,
});

class $VerbsFilterComposer extends Composer<_$ContentDb, Verbs> {
  $VerbsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get infinitive => $composableBuilder(
    column: $table.infinitive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gerund => $composableBuilder(
    column: $table.gerund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get participle => $composableBuilder(
    column: $table.participle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $VerbsOrderingComposer extends Composer<_$ContentDb, Verbs> {
  $VerbsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get infinitive => $composableBuilder(
    column: $table.infinitive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gerund => $composableBuilder(
    column: $table.gerund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get participle => $composableBuilder(
    column: $table.participle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $VerbsAnnotationComposer extends Composer<_$ContentDb, Verbs> {
  $VerbsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get infinitive => $composableBuilder(
    column: $table.infinitive,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<String> get gerund =>
      $composableBuilder(column: $table.gerund, builder: (column) => column);

  GeneratedColumn<String> get participle => $composableBuilder(
    column: $table.participle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $VerbsTableManager
    extends
        RootTableManager<
          _$ContentDb,
          Verbs,
          Verb,
          $VerbsFilterComposer,
          $VerbsOrderingComposer,
          $VerbsAnnotationComposer,
          $VerbsCreateCompanionBuilder,
          $VerbsUpdateCompanionBuilder,
          (Verb, BaseReferences<_$ContentDb, Verbs, Verb>),
          Verb,
          PrefetchHooks Function()
        > {
  $VerbsTableManager(_$ContentDb db, Verbs table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $VerbsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $VerbsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $VerbsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> infinitive = const Value.absent(),
                Value<int?> wordId = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<String> gerund = const Value.absent(),
                Value<String> participle = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => VerbsCompanion(
                id: id,
                infinitive: infinitive,
                wordId: wordId,
                english: english,
                rank: rank,
                gerund: gerund,
                participle: participle,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String infinitive,
                Value<int?> wordId = const Value.absent(),
                required String english,
                required int rank,
                required String gerund,
                required String participle,
                required String source,
              }) => VerbsCompanion.insert(
                id: id,
                infinitive: infinitive,
                wordId: wordId,
                english: english,
                rank: rank,
                gerund: gerund,
                participle: participle,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Verbs, Verb>(table),
                  BaseReferences<_$ContentDb, Verbs, Verb>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $VerbsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      Verbs,
      Verb,
      $VerbsFilterComposer,
      $VerbsOrderingComposer,
      $VerbsAnnotationComposer,
      $VerbsCreateCompanionBuilder,
      $VerbsUpdateCompanionBuilder,
      (Verb, BaseReferences<_$ContentDb, Verbs, Verb>),
      Verb,
      PrefetchHooks Function()
    >;
typedef $ConjugationsCreateCompanionBuilder = ConjugationsCompanion Function({
  required int verbId,
  required String tense,
  required int person,
  required int alt,
  required String form,
});
typedef $ConjugationsUpdateCompanionBuilder = ConjugationsCompanion Function({
  Value<int> verbId,
  Value<String> tense,
  Value<int> person,
  Value<int> alt,
  Value<String> form,
});

class $ConjugationsFilterComposer extends Composer<_$ContentDb, Conjugations> {
  $ConjugationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get verbId => $composableBuilder(
    column: $table.verbId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tense => $composableBuilder(
    column: $table.tense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alt => $composableBuilder(
    column: $table.alt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnFilters(column),
  );
}

class $ConjugationsOrderingComposer
    extends Composer<_$ContentDb, Conjugations> {
  $ConjugationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get verbId => $composableBuilder(
    column: $table.verbId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tense => $composableBuilder(
    column: $table.tense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alt => $composableBuilder(
    column: $table.alt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ConjugationsAnnotationComposer
    extends Composer<_$ContentDb, Conjugations> {
  $ConjugationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get verbId =>
      $composableBuilder(column: $table.verbId, builder: (column) => column);

  GeneratedColumn<String> get tense =>
      $composableBuilder(column: $table.tense, builder: (column) => column);

  GeneratedColumn<int> get person =>
      $composableBuilder(column: $table.person, builder: (column) => column);

  GeneratedColumn<int> get alt =>
      $composableBuilder(column: $table.alt, builder: (column) => column);

  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);
}

class $ConjugationsTableManager
    extends
        RootTableManager<
          _$ContentDb,
          Conjugations,
          Conjugation,
          $ConjugationsFilterComposer,
          $ConjugationsOrderingComposer,
          $ConjugationsAnnotationComposer,
          $ConjugationsCreateCompanionBuilder,
          $ConjugationsUpdateCompanionBuilder,
          (Conjugation, BaseReferences<_$ContentDb, Conjugations, Conjugation>),
          Conjugation,
          PrefetchHooks Function()
        > {
  $ConjugationsTableManager(_$ContentDb db, Conjugations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ConjugationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ConjugationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ConjugationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> verbId = const Value.absent(),
                Value<String> tense = const Value.absent(),
                Value<int> person = const Value.absent(),
                Value<int> alt = const Value.absent(),
                Value<String> form = const Value.absent(),
              }) => ConjugationsCompanion(
                verbId: verbId,
                tense: tense,
                person: person,
                alt: alt,
                form: form,
              ),
          createCompanionCallback:
              ({
                required int verbId,
                required String tense,
                required int person,
                required int alt,
                required String form,
              }) => ConjugationsCompanion.insert(
                verbId: verbId,
                tense: tense,
                person: person,
                alt: alt,
                form: form,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Conjugations, Conjugation>(table),
                  BaseReferences<_$ContentDb, Conjugations, Conjugation>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ConjugationsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      Conjugations,
      Conjugation,
      $ConjugationsFilterComposer,
      $ConjugationsOrderingComposer,
      $ConjugationsAnnotationComposer,
      $ConjugationsCreateCompanionBuilder,
      $ConjugationsUpdateCompanionBuilder,
      (Conjugation, BaseReferences<_$ContentDb, Conjugations, Conjugation>),
      Conjugation,
      PrefetchHooks Function()
    >;
typedef $TheoryTopicsCreateCompanionBuilder = TheoryTopicsCompanion Function({
  required String id,
  required String level,
  required int ord,
  required String title,
  required String summary,
  Value<int> rowid,
});
typedef $TheoryTopicsUpdateCompanionBuilder = TheoryTopicsCompanion Function({
  Value<String> id,
  Value<String> level,
  Value<int> ord,
  Value<String> title,
  Value<String> summary,
  Value<int> rowid,
});

class $TheoryTopicsFilterComposer extends Composer<_$ContentDb, TheoryTopics> {
  $TheoryTopicsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );
}

class $TheoryTopicsOrderingComposer
    extends Composer<_$ContentDb, TheoryTopics> {
  $TheoryTopicsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TheoryTopicsAnnotationComposer
    extends Composer<_$ContentDb, TheoryTopics> {
  $TheoryTopicsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);
}

class $TheoryTopicsTableManager
    extends
        RootTableManager<
          _$ContentDb,
          TheoryTopics,
          TheoryTopic,
          $TheoryTopicsFilterComposer,
          $TheoryTopicsOrderingComposer,
          $TheoryTopicsAnnotationComposer,
          $TheoryTopicsCreateCompanionBuilder,
          $TheoryTopicsUpdateCompanionBuilder,
          (TheoryTopic, BaseReferences<_$ContentDb, TheoryTopics, TheoryTopic>),
          TheoryTopic,
          PrefetchHooks Function()
        > {
  $TheoryTopicsTableManager(_$ContentDb db, TheoryTopics table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TheoryTopicsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TheoryTopicsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TheoryTopicsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TheoryTopicsCompanion(
                id: id,
                level: level,
                ord: ord,
                title: title,
                summary: summary,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String level,
                required int ord,
                required String title,
                required String summary,
                Value<int> rowid = const Value.absent(),
              }) => TheoryTopicsCompanion.insert(
                id: id,
                level: level,
                ord: ord,
                title: title,
                summary: summary,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TheoryTopics, TheoryTopic>(table),
                  BaseReferences<_$ContentDb, TheoryTopics, TheoryTopic>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TheoryTopicsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      TheoryTopics,
      TheoryTopic,
      $TheoryTopicsFilterComposer,
      $TheoryTopicsOrderingComposer,
      $TheoryTopicsAnnotationComposer,
      $TheoryTopicsCreateCompanionBuilder,
      $TheoryTopicsUpdateCompanionBuilder,
      (TheoryTopic, BaseReferences<_$ContentDb, TheoryTopics, TheoryTopic>),
      TheoryTopic,
      PrefetchHooks Function()
    >;
typedef $TheoryCardsCreateCompanionBuilder = TheoryCardsCompanion Function({
  Value<int> id,
  required String topicId,
  required int ord,
  required String title,
  required String body,
  Value<String?> tableJson,
  required String examplesJson,
});
typedef $TheoryCardsUpdateCompanionBuilder = TheoryCardsCompanion Function({
  Value<int> id,
  Value<String> topicId,
  Value<int> ord,
  Value<String> title,
  Value<String> body,
  Value<String?> tableJson,
  Value<String> examplesJson,
});

class $TheoryCardsFilterComposer extends Composer<_$ContentDb, TheoryCards> {
  $TheoryCardsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tableJson => $composableBuilder(
    column: $table.tableJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $TheoryCardsOrderingComposer extends Composer<_$ContentDb, TheoryCards> {
  $TheoryCardsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tableJson => $composableBuilder(
    column: $table.tableJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TheoryCardsAnnotationComposer
    extends Composer<_$ContentDb, TheoryCards> {
  $TheoryCardsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get tableJson =>
      $composableBuilder(column: $table.tableJson, builder: (column) => column);

  GeneratedColumn<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => column,
  );
}

class $TheoryCardsTableManager
    extends
        RootTableManager<
          _$ContentDb,
          TheoryCards,
          TheoryCard,
          $TheoryCardsFilterComposer,
          $TheoryCardsOrderingComposer,
          $TheoryCardsAnnotationComposer,
          $TheoryCardsCreateCompanionBuilder,
          $TheoryCardsUpdateCompanionBuilder,
          (TheoryCard, BaseReferences<_$ContentDb, TheoryCards, TheoryCard>),
          TheoryCard,
          PrefetchHooks Function()
        > {
  $TheoryCardsTableManager(_$ContentDb db, TheoryCards table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TheoryCardsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TheoryCardsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TheoryCardsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> topicId = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> tableJson = const Value.absent(),
                Value<String> examplesJson = const Value.absent(),
              }) => TheoryCardsCompanion(
                id: id,
                topicId: topicId,
                ord: ord,
                title: title,
                body: body,
                tableJson: tableJson,
                examplesJson: examplesJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String topicId,
                required int ord,
                required String title,
                required String body,
                Value<String?> tableJson = const Value.absent(),
                required String examplesJson,
              }) => TheoryCardsCompanion.insert(
                id: id,
                topicId: topicId,
                ord: ord,
                title: title,
                body: body,
                tableJson: tableJson,
                examplesJson: examplesJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TheoryCards, TheoryCard>(table),
                  BaseReferences<_$ContentDb, TheoryCards, TheoryCard>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TheoryCardsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      TheoryCards,
      TheoryCard,
      $TheoryCardsFilterComposer,
      $TheoryCardsOrderingComposer,
      $TheoryCardsAnnotationComposer,
      $TheoryCardsCreateCompanionBuilder,
      $TheoryCardsUpdateCompanionBuilder,
      (TheoryCard, BaseReferences<_$ContentDb, TheoryCards, TheoryCard>),
      TheoryCard,
      PrefetchHooks Function()
    >;
typedef $StarterBooksCreateCompanionBuilder = StarterBooksCompanion Function({
  Value<int> id,
  required int ord,
  required String title,
  required String author,
  required String year,
  required String level,
  required String description,
  required String source,
  required String body,
});
typedef $StarterBooksUpdateCompanionBuilder = StarterBooksCompanion Function({
  Value<int> id,
  Value<int> ord,
  Value<String> title,
  Value<String> author,
  Value<String> year,
  Value<String> level,
  Value<String> description,
  Value<String> source,
  Value<String> body,
});

class $StarterBooksFilterComposer extends Composer<_$ContentDb, StarterBooks> {
  $StarterBooksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );
}

class $StarterBooksOrderingComposer
    extends Composer<_$ContentDb, StarterBooks> {
  $StarterBooksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );
}

class $StarterBooksAnnotationComposer
    extends Composer<_$ContentDb, StarterBooks> {
  $StarterBooksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);
}

class $StarterBooksTableManager
    extends
        RootTableManager<
          _$ContentDb,
          StarterBooks,
          StarterBook,
          $StarterBooksFilterComposer,
          $StarterBooksOrderingComposer,
          $StarterBooksAnnotationComposer,
          $StarterBooksCreateCompanionBuilder,
          $StarterBooksUpdateCompanionBuilder,
          (StarterBook, BaseReferences<_$ContentDb, StarterBooks, StarterBook>),
          StarterBook,
          PrefetchHooks Function()
        > {
  $StarterBooksTableManager(_$ContentDb db, StarterBooks table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $StarterBooksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $StarterBooksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $StarterBooksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> year = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> body = const Value.absent(),
              }) => StarterBooksCompanion(
                id: id,
                ord: ord,
                title: title,
                author: author,
                year: year,
                level: level,
                description: description,
                source: source,
                body: body,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ord,
                required String title,
                required String author,
                required String year,
                required String level,
                required String description,
                required String source,
                required String body,
              }) => StarterBooksCompanion.insert(
                id: id,
                ord: ord,
                title: title,
                author: author,
                year: year,
                level: level,
                description: description,
                source: source,
                body: body,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<StarterBooks, StarterBook>(table),
                  BaseReferences<_$ContentDb, StarterBooks, StarterBook>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $StarterBooksProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      StarterBooks,
      StarterBook,
      $StarterBooksFilterComposer,
      $StarterBooksOrderingComposer,
      $StarterBooksAnnotationComposer,
      $StarterBooksCreateCompanionBuilder,
      $StarterBooksUpdateCompanionBuilder,
      (StarterBook, BaseReferences<_$ContentDb, StarterBooks, StarterBook>),
      StarterBook,
      PrefetchHooks Function()
    >;
typedef $MetaCreateCompanionBuilder = MetaCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $MetaUpdateCompanionBuilder = MetaCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $MetaFilterComposer extends Composer<_$ContentDb, Meta> {
  $MetaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $MetaOrderingComposer extends Composer<_$ContentDb, Meta> {
  $MetaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MetaAnnotationComposer extends Composer<_$ContentDb, Meta> {
  $MetaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $MetaTableManager
    extends
        RootTableManager<
          _$ContentDb,
          Meta,
          MetaData,
          $MetaFilterComposer,
          $MetaOrderingComposer,
          $MetaAnnotationComposer,
          $MetaCreateCompanionBuilder,
          $MetaUpdateCompanionBuilder,
          (MetaData, BaseReferences<_$ContentDb, Meta, MetaData>),
          MetaData,
          PrefetchHooks Function()
        > {
  $MetaTableManager(_$ContentDb db, Meta table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MetaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MetaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MetaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MetaCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String name,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => MetaCompanion.insert(name: name, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Meta, MetaData>(table),
                  BaseReferences<_$ContentDb, Meta, MetaData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $MetaProcessedTableManager =
    ProcessedTableManager<
      _$ContentDb,
      Meta,
      MetaData,
      $MetaFilterComposer,
      $MetaOrderingComposer,
      $MetaAnnotationComposer,
      $MetaCreateCompanionBuilder,
      $MetaUpdateCompanionBuilder,
      (MetaData, BaseReferences<_$ContentDb, Meta, MetaData>),
      MetaData,
      PrefetchHooks Function()
    >;

class $ContentDbManager {
  final _$ContentDb _db;
  $ContentDbManager(this._db);
  $WordsTableManager get words => $WordsTableManager(_db, _db.words);
  $WordFormsTableManager get wordForms =>
      $WordFormsTableManager(_db, _db.wordForms);
  $SensesTableManager get senses => $SensesTableManager(_db, _db.senses);
  $AnswersTableManager get answers => $AnswersTableManager(_db, _db.answers);
  $PhrasesTableManager get phrases => $PhrasesTableManager(_db, _db.phrases);
  $PhraseTranslationsTableManager get phraseTranslations =>
      $PhraseTranslationsTableManager(_db, _db.phraseTranslations);
  $VerbsTableManager get verbs => $VerbsTableManager(_db, _db.verbs);
  $ConjugationsTableManager get conjugations =>
      $ConjugationsTableManager(_db, _db.conjugations);
  $TheoryTopicsTableManager get theoryTopics =>
      $TheoryTopicsTableManager(_db, _db.theoryTopics);
  $TheoryCardsTableManager get theoryCards =>
      $TheoryCardsTableManager(_db, _db.theoryCards);
  $StarterBooksTableManager get starterBooks =>
      $StarterBooksTableManager(_db, _db.starterBooks);
  $MetaTableManager get meta => $MetaTableManager(_db, _db.meta);
}

class AnswersForWordResult {
  final String answer;
  final int region;
  AnswersForWordResult({required this.answer, required this.region});
}

class WordsForAnswersResult {
  final String word;
  final int wordId;
  final int region;
  WordsForAnswersResult({
    required this.word,
    required this.wordId,
    required this.region,
  });
}

class FormsLookupResult {
  final int verbId;
  final String tense;
  final int person;
  final String infinitive;
  FormsLookupResult({
    required this.verbId,
    required this.tense,
    required this.person,
    required this.infinitive,
  });
}

class TopicCountsResult {
  final String level;
  final int topics;
  TopicCountsResult({required this.level, required this.topics});
}

class StarterBookListResult {
  final int id;
  final int ord;
  final String title;
  final String author;
  final String year;
  final String level;
  final String description;
  final String source;
  final int chars;
  StarterBookListResult({
    required this.id,
    required this.ord,
    required this.title,
    required this.author,
    required this.year,
    required this.level,
    required this.description,
    required this.source,
    required this.chars,
  });
}
