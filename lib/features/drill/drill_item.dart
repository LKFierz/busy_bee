import '../../core/answer_checker.dart';
import '../../core/tenses.dart';

/// What "Add to My learning" would add for a drill item.
sealed class LearnTarget {
  const LearnTarget();
}

class WordTarget extends LearnTarget {
  const WordTarget(this.wordId, this.spanish, this.english);
  final int wordId;
  final String spanish;
  final String english;
}

class PhraseTarget extends LearnTarget {
  const PhraseTarget(this.phraseId, this.spanish, this.english);
  final int phraseId;
  final String spanish;
  final String english;
}

class ConjTarget extends LearnTarget {
  const ConjTarget(this.verbId, this.infinitive, this.tense);
  final int verbId;
  final String infinitive;
  final Tense tense;
}

/// A dictionary meaning shown after answering a word.
class Meaning {
  const Meaning({
    required this.pos,
    required this.gloss,
    required this.labels,
    required this.inRegion,
    required this.rare,
  });
  final String pos;
  final String gloss;
  final String labels;

  /// False when the meaning belongs to a region that is switched off.
  final bool inRegion;
  final bool rare;
}

/// One question: a prompt, the accepted answers and what to show afterwards.
class DrillItem {
  const DrillItem({
    required this.prompt,
    required this.kindLabel,
    required this.instruction,
    required this.answerLanguage,
    required this.accepted,
    required this.solution,
    this.promptDetail,
    this.otherRegion = const [],
    this.otherRegionLabel,
    this.dropLeading,
    this.inputPrefix,
    this.meanings = const [],
    this.tenseRow = const [],
    this.target,
    this.context,
  });

  /// The big text: a word, phrase, English meaning or infinitive.
  final String prompt;

  /// Small line above the prompt, e.g. "Spanish → English · noun".
  final String kindLabel;

  /// Line under the prompt, e.g. the person for conjugations.
  final String? promptDetail;

  /// Hint inside the answer field.
  final String instruction;
  final AnswerLanguage answerLanguage;
  final List<String> accepted;
  final List<String> otherRegion;
  final String? otherRegionLabel;
  final Set<String>? dropLeading;

  /// Fixed text before the input (e.g. "no" for negative commands).
  final String? inputPrefix;

  /// The answer shown after the question ("speak; talk").
  final String solution;
  final List<Meaning> meanings;

  /// For conjugations: every person of the tense, shown after answering.
  final List<(String, String)> tenseRow;
  final LearnTarget? target;

  /// Sentence the card came from (book selections).
  final String? context;
}
