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
import 'package:flutter/services.dart';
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

  testWidgets('conjugation: details show every enabled tense, edit changes the verb, remove from the menu', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final v in ['tener', 'hacer']) {
        final verb = await content.verbByInfinitive(v).getSingle();
        await repo.addVerb(verb.id, v);
      }
    });
    await show(tester, const ConjListTab());
    expect(find.text('2 verbs'), findsOneWidget);

    await tester.tap(find.text('tener'));
    await tester.pumpAndSettle();
    expect(find.text('tengo'), findsOneWidget);
    expect(find.text('tuvieron'), findsOneWidget);
    // Commands are off by default.
    expect(find.textContaining(Tense.imperative.english), findsNothing);
    final edit = find.widgetWithText(FilledButton, 'Edit');
    await tester.ensureVisible(edit);
    await tester.pumpAndSettle();
    await tester.tap(edit);
    await tester.pumpAndSettle();
    expect(find.text('Edit card'), findsOneWidget);
    expect(find.text('The card keeps its progress.'), findsOneWidget);

    Future<void> pick(String verb) async {
      await tester.enterText(find.widgetWithText(TextField, 'Verb (infinitive)'), verb);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, verb).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    await pick('hacer');
    expect(find.text('You already have hacer.'), findsOneWidget);
    await pick('poner');
    expect(find.text('Card saved'), findsOneWidget);
    final verbs = (await tester.runAsync(() => repo.watchConj().first))!.map((c) => c.infinitive);
    expect(verbs, ['hacer', 'poner']);

    // ⋮ → Remove.
    await tester.tap(find.byTooltip('Edit or remove').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('1 verb'), findsOneWidget);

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

  testWidgets('add vocabulary: Spanish or English alone is looked up in the dictionary', (tester) async {
    await show(tester, const VocabListTab());
    final spanish = find.widgetWithText(TextField, 'Spanish');
    final english = find.widgetWithText(TextField, 'English');

    Future<void> open() async {
      await tester.tap(find.byTooltip('Add cards'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add a card'));
      await tester.pumpAndSettle();
    }

    Future<void> type(Finder field, String text) async {
      await tester.enterText(field, text);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
    }

    // English alone: the likeliest word is chosen, another can be tapped.
    await open();
    await type(english, 'car');
    expect(find.textContaining('Dictionary: coche — '), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'auto'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dictionary: auto — '), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Added to My learning'), findsOneWidget);

    // Unknown English needs the Spanish; with both it is the user's own card.
    await open();
    await type(english, 'xyzzy');
    expect(find.text('Not in the dictionary'), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Not in the dictionary: type the Spanish.'), findsOneWidget);
    await type(spanish, 'equis');
    expect(find.text('Not in the dictionary: type the Spanish.'), findsNothing);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // Spanish alone, added before the delayed lookup ran.
    await open();
    await tester.enterText(spanish, 'casas');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // Spanish typed after English takes over; clearing it brings English back.
    await open();
    await type(english, 'house');
    expect(find.byType(ChoiceChip), findsWidgets);
    await type(spanish, 'gato');
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.textContaining('Dictionary: gato — '), findsOneWidget);
    await type(spanish, '');
    expect(find.textContaining('Dictionary: casa — '), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Already in My learning'), findsOneWidget);

    final cards = (await tester.runAsync(() => repo.watchVocab().first))!;
    expect([for (final c in cards) (c.spanish, c.kind)], [('auto', 'word'), ('casa', 'word'), ('equis', 'custom')]);
    await finish(tester);
  });

  testWidgets('add vocabulary from a book: a word not in the dictionary can be searched on Google', (tester) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final opened = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') opened.add((call.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    final button = find.text('Search translation on Google');

    await show(tester, const AddVocabDialog(spanish: 'xyzzy ñu', source: 'A book'));
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(Uri.parse(opened.single).host, 'www.google.com');
    expect(Uri.parse(opened.single).queryParameters['q'], 'xyzzy ñu translate Spanish to English');

    // A word that is found needs no search.
    await tester.enterText(find.widgetWithText(TextField, 'Spanish'), 'casas');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(button, findsNothing);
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
    // Practice is in random order, so either card may be the missed one.
    final cards = (await tester.runAsync(() => user.select(user.vocabCards).get()))!;
    final missed = cards.singleWhere((c) => c.lapses == 1).spanish;
    final right = cards.singleWhere((c) => c.lapses == 0).spanish;
    expect(find.descendant(of: row(missed), matching: find.text('today')), findsOneWidget);
    expect(find.descendant(of: row(right), matching: find.text('tomorrow')), findsOneWidget);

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
