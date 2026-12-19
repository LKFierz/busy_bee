import 'dart:math';

/// Spaced repetition: each right answer moves the next review further out
/// (1, 3, 7, 16, 35 days, then about ×2.2 each time); a wrong answer resets
/// the card and it is due again the same day, until it is answered right.
class Srs {
  static const intervals = [1, 3, 7, 16, 35];
  static const growth = 2.2;

  /// Days until the next review after [step] right answers in a row (step >= 1).
  static int intervalForStep(int step) {
    if (step <= 0) return 1;
    if (step <= intervals.length) return intervals[step - 1];
    return (intervals.last * pow(growth, step - intervals.length)).round();
  }

  static ({int step, int dueDay}) schedule({required int step, required bool correct, required int today}) {
    if (!correct) return (step: 0, dueDay: today);
    final next = step + 1;
    return (step: next, dueDay: today + intervalForStep(next));
  }
}

/// Local calendar day as a number (days since 1970-01-01).
int dayNumber([DateTime? time]) {
  final t = time ?? DateTime.now();
  return DateTime.utc(t.year, t.month, t.day).difference(DateTime.utc(1970)).inDays;
}

DateTime dateOfDay(int day) {
  final d = DateTime.utc(1970).add(Duration(days: day));
  return DateTime(d.year, d.month, d.day);
}
