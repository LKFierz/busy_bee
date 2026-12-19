import 'dart:async';
import 'dart:io';

import 'package:busy_bee/core/tenses.dart';
import 'package:busy_bee/data/content/content_db.dart';
import 'package:busy_bee/data/services.dart';
import 'package:busy_bee/data/user/user_db.dart';
import 'package:busy_bee/features/learning/conj_list_tab.dart';
import 'package:busy_bee/features/learning/import_vocab.dart';
import 'package:busy_bee/features/learning/learning_repository.dart';
import 'package:busy_bee/features/learning/practice_screen.dart';
import 'package:busy_bee/features/learning/vocab_csv.dart';
import 'package:busy_bee/features/learning/vocab_list_tab.dart';
import 'package:busy_bee/features/settings/settings.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Default settings without the start-up services.
class _Settings extends SettingsNotifier {
  @override
  AppSettings build() => AppSettings.fromMap(const {});
}

/// My learning → Vocabulary and Conjugation as an overview: search, and
/// Edit or Remove from the ⋮ menu or from a card's details.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late ContentDb content;
  late UserDb user;
  late LearningRepository repo;

  setUp(() {
    content = ContentDb(NativeDatabase(File('tools/.cache/content.db')));
    user = UserDb(NativeDatabase.memory());
    repo = LearningRepository(user);
  });

  Future<void> show(WidgetTester tester, Widget tab) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentDbProvider.overrideWithValue(content),
          userDbProvider.overrideWithValue(user),
          settingsProvider.overrideWith(_Settings.new),
        ],
        child: MaterialApp(home: tab),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Unmounts the app and closes the databases inside the test, so drift's
  /// stream timers finish before the test ends.
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await user.close();
      await content.close();
    });
  }

  testWidgets('vocabulary: search, edit from the menu, remove from the details with Undo', (tester) async {
    await tester.runAsync(() async {
      final casa = (await content.wordsByText('casa').get()).first;
      await repo.addWord(casa.id, 'casa', 'house; home');
      await repo.addCustom('el gato', 'the cat');
    });
    await show(tester, const VocabListTab());

    expect(find.text('2 cards'), findsOneWidget);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'HOME');
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 cards'), findsOneWidget);
    expect(find.text('el gato'), findsNothing);
    await tester.enterText(find.byType(TextField), 'gáto');
    await tester.pumpAndSettle();
    expect(find.text('el gato'), findsOneWidget);
    await tester.tap(find.byTooltip('Close search'));
    await tester.pumpAndSettle();

    // ⋮ → Edit on the dictionary word: new answers make it the user's own card.
    final casaRow = find.ancestor(of: find.text('casa'), matching: find.byType(ListTile));
    await tester.tap(find.descendant(of: casaRow, matching: find.byTooltip('Edit or remove')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit card'), findsOneWidget);
    expect(find.textContaining('every meaning it lists counts'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'English'), 'house; dwelling');
    await tester.pumpAndSettle();
    expect(find.textContaining('This becomes your own card'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Card saved'), findsOneWidget);
    expect(find.text('house; dwelling'), findsOneWidget);
    final saved = (await tester.runAsync(() => repo.watchVocab().first))!.firstWhere((c) => c.spanish == 'casa');
    expect((saved.kind, saved.english), ('custom', 'house; dwelling'));

    // Tap the row → details → Remove, then Undo.
    await tester.tap(find.text('el gato'));
    await tester.pumpAndSettle();
    expect(find.text('My card'), findsOneWidget);
    expect(find.text('Not practised yet · next: new'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Remove'));
    await tester.pumpAndSettle();
    expect(find.text('1 card'), findsOneWidget);
    expect(find.text('Removed “el gato”'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('2 cards'), findsOneWidget);

    // Editing to the Spanish of another card is refused in the dialog.
    await tester.tap(find.text('el gato'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Spanish'), 'casa');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('You already have a card for “casa”.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await finish(tester);
  });

  testWidgets('conjugation: details show the tense, edit moves the card, remove from the menu', (tester) async {
    await tester.runAsync(() async {
      final tener = await content.verbByInfinitive('tener').getSingle();
      await repo.addConjugation(tener.id, 'tener', Tense.preterite);
      await repo.addConjugation(tener.id, 'tener', Tense.present);
    });
    await show(tester, const ConjListTab());
    expect(find.text('2 cards'), findsOneWidget);

    // Details of the preterite card list every form.
    await tester.tap(find.text('${Tense.preterite.english} · ${Tense.preterite.spanish}'));
    await tester.pumpAndSettle();
    expect(find.text('tuve'), findsOneWidget);
    expect(find.text('tuvieron'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit card'), findsOneWidget);
    expect(find.text('The card keeps its progress.'), findsOneWidget);

    // Present is taken by the other card.
    await tester.tap(find.byType(DropdownMenu<Tense>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Tense.present.english).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('You already have tener in this tense.'), findsOneWidget);

    await tester.tap(find.byType(DropdownMenu<Tense>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Tense.imperfect.english).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Card saved'), findsOneWidget);
    final tenses = (await tester.runAsync(() => repo.watchConj().first))!.map((c) => c.tense).toSet();
    expect(tenses, {Tense.present.id, Tense.imperfect.id});

    // ⋮ → Remove.
    await tester.tap(find.byTooltip('Edit or remove').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('1 card'), findsOneWidget);

    await finish(tester);
  });

  testWidgets('vocabulary +: add a card or import a CSV file, with a preview to swap the columns', (tester) async {
    await show(tester, const VocabListTab());
    await tester.tap(find.byTooltip('Add cards'));
    await tester.pumpAndSettle();
    expect(find.text('Import a CSV file'), findsOneWidget);
    await tester.tap(find.text('Add a card'));
    await tester.pumpAndSettle();
    expect(find.text('Add vocabulary'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // The preview after picking a file (the system file picker is not part of the test).
    final csv = VocabCsv.parse('Spanish,English\nThe cliff,El acantilado\nRocky,Rocoso\n,Sin inglés\n');
    VocabCsv? chosen;
    final context = tester.element(find.byType(VocabListTab));
    unawaited(
      showDialog<VocabCsv>(
        context: context,
        builder: (_) => ImportVocabDialog(fileName: 'decks.csv', csv: csv),
      ).then((c) => chosen = c),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 cards from “decks.csv”'), findsOneWidget);
    expect(find.text('1 row without Spanish or English is left out.'), findsOneWidget);
    expect(find.text('The cliff'), findsOneWidget);
    await tester.tap(find.text('Swap Spanish and English'));
    await tester.pumpAndSettle();
    expect(find.text('1 row without Spanish or English is left out.'), findsOneWidget);
    await tester.tap(find.text('Import 2 cards'));
    await tester.pumpAndSettle();
    expect(chosen!.cards.first, (spanish: 'El acantilado', english: 'The cliff'));

    final result = (await tester.runAsync(() => repo.importVocab(chosen!.cards)))!;
    expect(importMessage(result), 'Added 2 cards');
    expect(importMessage((added: 2, existing: 1)), 'Added 2 cards · 1 was already in My learning');
    expect(importMessage((added: 0, existing: 4)), 'All 4 cards are already in My learning');
    await tester.pumpAndSettle();
    expect(find.text('2 cards'), findsOneWidget);

    await finish(tester);
  });

  testWidgets('practice: a missed card comes back until it is right, and stays left for today', (tester) async {
    await tester.runAsync(() async {
      await repo.addCustom('casa', 'house');
      await repo.addCustom('perro', 'dog');
    });
    Future<void> answer({required bool right, required String next}) async {
      await tester.tap(find.text('Show answer'));
      await tester.pumpAndSettle();
      if (right) {
        await tester.tap(find.text('I was right'));
        await tester.pumpAndSettle();
      } else {
        expect(find.text('Comes back before you finish'), findsOneWidget);
      }
      await tester.tap(find.widgetWithText(FilledButton, next));
      await tester.pumpAndSettle();
    }

    await show(tester, const VocabListTab());
    expect(find.text('Practise · 2 left'), findsOneWidget);
    expect(find.text('2 new · 0 done'), findsOneWidget);

    await show(tester, const PracticeScreen(type: CardType.vocab));
    expect(find.text('2 left'), findsOneWidget);
    await answer(right: false, next: 'Next');
    expect(find.text('2 left'), findsOneWidget);
    await answer(right: true, next: 'Next');
    expect(find.text('1 left'), findsOneWidget);

    // Leaving practice keeps the missed card for today.
    await show(tester, const VocabListTab());
    expect(find.text('Practise · 1 left'), findsOneWidget);
    expect(find.text('1 to retry · 1 done'), findsOneWidget);
    Finder row(String spanish) => find.ancestor(of: find.text(spanish), matching: find.byType(ListTile));
    expect(find.descendant(of: row('casa'), matching: find.text('today')), findsOneWidget);
    expect(find.descendant(of: row('perro'), matching: find.text('tomorrow')), findsOneWidget);

    await show(tester, const PracticeScreen(type: CardType.vocab));
    expect(find.text('1 left'), findsOneWidget);
    // Missed again: the last card comes straight back, so the button says Next.
    await answer(right: false, next: 'Next');
    expect(find.text('1 left'), findsOneWidget);
    await answer(right: true, next: 'Finish');
    expect(find.text('Done for today!'), findsOneWidget);
    expect(find.text('0 of 1 right the first time. Missed cards come back tomorrow.'), findsOneWidget);

    await show(tester, const VocabListTab());
    expect(find.text('Done for today: 2 practised'), findsOneWidget);

    await finish(tester);
  });
}
