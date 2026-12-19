import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tenses.dart';
import '../../data/services.dart';

/// Region bitmask shared with the content database: 1 = Spain, 2 = Latin America.
const regionSpain = 1;
const regionLatam = 2;

enum VocabKind { words, phrases, both }

enum Direction { esToEn, enToEs, mixed }

/// Explore's "how common" filter: highest word rank to draw from.
enum Commonness {
  top1k(1000, 'Top 1,000'),
  top5k(5000, 'Top 5,000'),
  all(1 << 30, 'All words');

  const Commonness(this.maxRank, this.label);
  final int maxRank;
  final String label;
}

class AppSettings {
  const AppSettings({
    this.dailyVocab = 20,
    this.dailyNewVocab = 10,
    this.dailyConj = 15,
    this.dailyNewConj = 5,
    this.spain = true,
    this.latam = true,
    this.tenses = const {},
    this.readerFontSize = 18,
    this.vocabKind = VocabKind.both,
    this.direction = Direction.mixed,
    this.vocabCommonness = Commonness.top5k,
    this.conjCommonness = Commonness.top1k,
  });

  /// Cards practised per day; at most [dailyNewVocab] of them are new
  /// (fresh) cards, and cards due for review make up the rest.
  final int dailyVocab;
  final int dailyNewVocab;

  /// The same for conjugation.
  final int dailyConj;
  final int dailyNewConj;
  final bool spain;
  final bool latam;
  final Set<Tense> tenses;
  final double readerFontSize;
  final VocabKind vocabKind;
  final Direction direction;
  final Commonness vocabCommonness;
  final Commonness conjCommonness;

  int get regions => (spain ? regionSpain : 0) | (latam ? regionLatam : 0);

  /// Region that is switched off, if any (for "that's Latin American" hints).
  String? get offRegionLabel => !spain ? 'Spain' : (!latam ? 'Latin America' : null);

  /// Persons drilled: vosotros only when Spain is on.
  List<Person> personsFor(Tense tense) => tense.persons.where((p) => p != Person.vosotros || spain).toList();

  AppSettings copyWith({
    int? dailyVocab,
    int? dailyNewVocab,
    int? dailyConj,
    int? dailyNewConj,
    bool? spain,
    bool? latam,
    Set<Tense>? tenses,
    double? readerFontSize,
    VocabKind? vocabKind,
    Direction? direction,
    Commonness? vocabCommonness,
    Commonness? conjCommonness,
  }) {
    return AppSettings(
      dailyVocab: dailyVocab ?? this.dailyVocab,
      dailyNewVocab: dailyNewVocab ?? this.dailyNewVocab,
      dailyConj: dailyConj ?? this.dailyConj,
      dailyNewConj: dailyNewConj ?? this.dailyNewConj,
      spain: spain ?? this.spain,
      latam: latam ?? this.latam,
      tenses: tenses ?? this.tenses,
      readerFontSize: readerFontSize ?? this.readerFontSize,
      vocabKind: vocabKind ?? this.vocabKind,
      direction: direction ?? this.direction,
      vocabCommonness: vocabCommonness ?? this.vocabCommonness,
      conjCommonness: conjCommonness ?? this.conjCommonness,
    );
  }

  Map<String, String> toMap() => {
    'daily_vocab': '$dailyVocab',
    'daily_new_vocab': '$dailyNewVocab',
    'daily_conj': '$dailyConj',
    'daily_new_conj': '$dailyNewConj',
    'region_spain': '$spain',
    'region_latam': '$latam',
    'tenses': tenses.map((t) => t.id).join(','),
    'reader_font_size': '$readerFontSize',
    'explore_vocab_kind': vocabKind.name,
    'explore_direction': direction.name,
    'explore_vocab_commonness': vocabCommonness.name,
    'explore_conj_commonness': conjCommonness.name,
  };

  static AppSettings fromMap(Map<String, String> m) {
    T pick<T extends Enum>(List<T> values, String? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;
    final tenseIds = m['tenses'];
    return AppSettings(
      dailyVocab: int.tryParse(m['daily_vocab'] ?? '') ?? 20,
      dailyNewVocab: int.tryParse(m['daily_new_vocab'] ?? '') ?? 10,
      dailyConj: int.tryParse(m['daily_conj'] ?? '') ?? 15,
      dailyNewConj: int.tryParse(m['daily_new_conj'] ?? '') ?? 5,
      spain: m['region_spain'] != 'false',
      latam: m['region_latam'] != 'false',
      tenses: tenseIds == null ? Tense.defaults : tenseIds.split(',').map(Tense.byId).whereType<Tense>().toSet(),
      readerFontSize: double.tryParse(m['reader_font_size'] ?? '') ?? 18,
      vocabKind: pick(VocabKind.values, m['explore_vocab_kind'], VocabKind.both),
      direction: pick(Direction.values, m['explore_direction'], Direction.mixed),
      vocabCommonness: pick(Commonness.values, m['explore_vocab_commonness'], Commonness.top5k),
      conjCommonness: pick(Commonness.values, m['explore_conj_commonness'], Commonness.top1k),
    ).checked();
  }

  /// At least one region stays on, and the new cards per day fit in the
  /// cards per day.
  AppSettings checked() => copyWith(
    spain: spain || !latam,
    dailyNewVocab: dailyNewVocab.clamp(0, dailyVocab),
    dailyNewConj: dailyNewConj.clamp(0, dailyConj),
  );
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => AppSettings.fromMap(ref.watch(servicesProvider).settings);

  Future<void> update(AppSettings Function(AppSettings s) change) async {
    final next = change(state).checked();
    state = next;
    await ref.read(userDbProvider).putSettings(next.toMap());
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
