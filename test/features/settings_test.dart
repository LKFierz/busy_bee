import 'package:busy_bee/data/services.dart';
import 'package:busy_bee/data/user/user_db.dart';
import 'package:busy_bee/features/settings/settings.dart';
import 'package:busy_bee/features/settings/settings_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Settings from [stored] (default settings if empty) without the start-up services.
class _Settings extends SettingsNotifier {
  _Settings([this.stored = const {}]);
  final Map<String, String> stored;

  @override
  AppSettings build() => AppSettings.fromMap(stored);
}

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

  /// Shows the settings screen with [stored] settings, runs [body] with
  /// helpers to tap a tile's button and read its amount, then closes it.
  Future<void> onSettingsScreen(
    WidgetTester tester,
    Map<String, String> stored,
    Future<void> Function(Future<void> Function(String tile, IconData icon) tap, String Function(String tile) amount)
    body,
  ) async {
    final db = UserDb(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [userDbProvider.overrideWithValue(db), settingsProvider.overrideWith(() => _Settings(stored))],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    Future<void> tap(String tile, IconData icon) async {
      final row = find.widgetWithText(ListTile, tile);
      await tester.tap(find.descendant(of: row, matching: find.byIcon(icon)));
      await tester.pump();
    }

    String amount(String tile) => tester
        .widget<Text>(find.descendant(of: find.widgetWithText(ListTile, tile), matching: find.byType(Text)).last)
        .data!;

    await body(tap, amount);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }

  testWidgets('conjugation amounts go up and down by one, vocabulary by five', (tester) async {
    await onSettingsScreen(tester, const {}, (tap, amount) async {
      await tap('Conjugations per day', Icons.add_circle_outline);
      expect(amount('Conjugations per day'), '16');
      await tap('New conjugations per day', Icons.remove_circle_outline);
      expect(amount('New conjugations per day'), '4');
      await tap('Vocabulary per day', Icons.add_circle_outline);
      expect(amount('Vocabulary per day'), '25');
    });
  });

  testWidgets('daily amounts have no upper limit; new cards stop at the daily amount', (tester) async {
    const stored = {'daily_vocab': '100', 'daily_new_vocab': '100', 'daily_conj': '100', 'daily_new_conj': '100'};
    await onSettingsScreen(tester, stored, (tap, amount) async {
      await tap('Vocabulary per day', Icons.add_circle_outline);
      expect(amount('Vocabulary per day'), '105');
      await tap('Conjugations per day', Icons.add_circle_outline);
      expect(amount('Conjugations per day'), '101');

      await tap('New vocabulary per day', Icons.add_circle_outline);
      await tap('New vocabulary per day', Icons.add_circle_outline);
      expect(amount('New vocabulary per day'), '105');
      await tap('New conjugations per day', Icons.add_circle_outline);
      await tap('New conjugations per day', Icons.add_circle_outline);
      expect(amount('New conjugations per day'), '101');
    });
  });
}
