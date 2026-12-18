import 'normalize.dart';

enum AnswerLanguage { english, spanish }

enum Verdict {
  /// Exactly right (ignoring case, punctuation and leading articles).
  correct,

  /// Right apart from accents: accepted, with a hint.
  accent,

  /// One or two letters away from a right answer: another try.
  typo,

  /// A right answer from a region that is switched off: another try.
  otherRegion,

  wrong,
}

class CheckResult {
  const CheckResult(this.verdict, {this.closest});

  final Verdict verdict;

  /// The accepted answer that matched, or the closest one.
  final String? closest;

  bool get accepted => verdict == Verdict.correct || verdict == Verdict.accent;
  bool get canRetry => verdict == Verdict.typo || verdict == Verdict.otherRegion;
}

/// Checks typed answers against the accepted ones.
class AnswerChecker {
  const AnswerChecker._();

  /// Leading words ignored in Spanish answers for conjugation drills.
  static final conjugationLeading = {...subjectPronouns, 'el'};

  static CheckResult check({
    required String input,
    required Iterable<String> accepted,
    required AnswerLanguage language,
    Iterable<String> otherRegion = const [],
    Set<String>? dropLeading,
  }) {
    String norm(String s) => language == AnswerLanguage.english
        ? normalizeEnglish(s)
        : (dropLeading == null ? normalizeSpanish(s) : normalizeSpanish(s, dropLeading: dropLeading));

    final given = norm(input);
    if (given.isEmpty) return const CheckResult(Verdict.wrong);
    final plainGiven = stripAccents(given);
    final options = [for (final a in accepted) (raw: a, norm: norm(a))];

    for (final o in options) {
      if (o.norm == given) return CheckResult(Verdict.correct, closest: o.raw);
    }
    for (final o in options) {
      if (stripAccents(o.norm) == plainGiven) return CheckResult(Verdict.accent, closest: o.raw);
    }
    for (final other in otherRegion) {
      if (stripAccents(norm(other)) == plainGiven) return CheckResult(Verdict.otherRegion, closest: other);
    }

    String? best;
    var bestDistance = 1 << 30;
    var bestAllowed = 0;
    for (final o in options) {
      final plain = stripAccents(o.norm);
      final d = editDistance(plainGiven, plain);
      if (d < bestDistance) {
        bestDistance = d;
        best = o.raw;
        bestAllowed = typoAllowance(plain);
      }
    }
    if (best != null && bestDistance <= bestAllowed) return CheckResult(Verdict.typo, closest: best);
    return CheckResult(Verdict.wrong, closest: best);
  }

  /// Short answers allow one wrong letter, longer ones two.
  static int typoAllowance(String answer) => answer.length <= 4 ? 1 : 2;
}
