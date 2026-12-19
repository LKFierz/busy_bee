import 'package:busy_bee/features/settings/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('daily amounts: defaults, and new cards per day fit in the cards per day', () {
    final defaults = AppSettings.fromMap(const {});
    expect((defaults.dailyVocab, defaults.dailyNewVocab, defaults.dailyConj, defaults.dailyNewConj), (20, 10, 15, 5));

    final s = AppSettings.fromMap(const {'daily_vocab': '10', 'daily_new_vocab': '15', 'daily_new_conj': '0'});
    expect((s.dailyVocab, s.dailyNewVocab, s.dailyNewConj), (10, 10, 0));
    expect(AppSettings.fromMap(s.toMap()).dailyNewVocab, 10);
    // Fewer cards per day take the new cards down with them.
    expect(s.copyWith(dailyVocab: 5).checked().dailyNewVocab, 5);
  });

  test('at least one region stays on', () {
    final s = AppSettings.fromMap(const {'region_spain': 'false', 'region_latam': 'false'});
    expect((s.spain, s.latam), (true, false));
    expect(s.copyWith(spain: false).checked().spain, isTrue);
  });
}
