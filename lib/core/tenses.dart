/// Tenses that can be drilled. Simple tenses are stored in the content
/// database; compound tenses are built from haber + past participle.
enum Tense {
  present('present', 'Present', 'Presente', true),
  preterite('preterite', 'Preterite', 'Pretérito indefinido', true),
  imperfect('imperfect', 'Imperfect', 'Pretérito imperfecto', true),
  future('future', 'Future', 'Futuro', true),
  conditional('conditional', 'Conditional', 'Condicional', true),
  presentPerfect('present_perfect', 'Present perfect', 'Pretérito perfecto', false, haber: 'present'),
  pluperfect('pluperfect', 'Pluperfect', 'Pluscuamperfecto', false, haber: 'imperfect'),
  futurePerfect('future_perfect', 'Future perfect', 'Futuro perfecto', false, haber: 'future'),
  conditionalPerfect('conditional_perfect', 'Conditional perfect', 'Condicional perfecto', false, haber: 'conditional'),
  presentSubjunctive('present_subjunctive', 'Present subjunctive', 'Presente de subjuntivo', true),
  imperfectSubjunctive('imperfect_subjunctive', 'Imperfect subjunctive', 'Imperfecto de subjuntivo', false),
  perfectSubjunctive(
    'perfect_subjunctive',
    'Perfect subjunctive',
    'Pretérito perfecto de subjuntivo',
    false,
    haber: 'present_subjunctive',
  ),
  pluperfectSubjunctive(
    'pluperfect_subjunctive',
    'Pluperfect subjunctive',
    'Pluscuamperfecto de subjuntivo',
    false,
    haber: 'imperfect_subjunctive',
  ),
  imperative('imperative', 'Affirmative command', 'Imperativo afirmativo', false),
  imperativeNegative('imperative_negative', 'Negative command', 'Imperativo negativo', false);

  const Tense(this.id, this.english, this.spanish, this.defaultOn, {this.haber});

  /// Stored in the database and settings.
  final String id;
  final String english;
  final String spanish;
  final bool defaultOn;

  /// For compound tenses: the tense of haber that goes before the participle.
  final String? haber;

  bool get isCompound => haber != null;
  bool get isImperative => this == imperative || this == imperativeNegative;

  /// Persons that exist in this tense (commands have no "yo").
  List<Person> get persons => isImperative ? Person.values.skip(1).toList() : Person.values;

  static Tense? byId(String id) {
    for (final t in values) {
      if (t.id == id) return t;
    }
    return null;
  }

  static Set<Tense> get defaults => values.where((t) => t.defaultOn).toSet();
}

enum Person {
  yo(0, 'yo', 'usted'),
  tu(1, 'tú', 'tú'),
  el(2, 'él / ella / usted', 'usted'),
  nosotros(3, 'nosotros', 'nosotros'),
  vosotros(4, 'vosotros', 'vosotros'),
  ellos(5, 'ellos / ellas / ustedes', 'ustedes');

  const Person(this.index_, this.label, this.commandLabel);

  /// Column value in the conjugations table (0..5).
  final int index_;
  final String label;

  /// Label in commands, where the third persons mean usted / ustedes.
  final String commandLabel;

  String labelFor(Tense tense) => tense.isImperative ? commandLabel : label;

  static Person byIndex(int i) => values[i];
}
