# Busy Bee: plan for an offline Spanish practice app (Flutter)

## Setup
- Install the Flutter SDK, which isn't on this machine yet. Build and test on Android, with Material 3. The app works fully offline.
- Ready for iOS later: only packages that support both platforms, no Android-only paths (files go through path_provider), and any platform-specific code kept in one small folder.
- Packages: Riverpod for state, go_router for navigation, drift for the SQLite database, file_picker for imports, epubx for EPUB, and pdfrx for PDF.
- The theme mixes bee green (#7CB342) and honey orange (#FFA726). The bee logo is an SVG, also used as the launcher icon.

## Offline data (a script in tools/ builds it once into a SQLite file shipped with the app)
- Words: Spanish Wiktionary data (from kaikki.org), cut down to the ~25k most common words using an OpenSubtitles frequency list. Each word keeps all its English meanings, plus its region tags (Spain or Latin America).
- Phrases: short Spanish–English sentence pairs from Tatoeba, each with several accepted translations.
- Conjugations: the Fred Jehle verb database (~600 verbs, all tenses), with Wiktionary tables for the rest.
- Theory: short grammar cards condensed from your cheat sheet (11 topic sheets plus a 7-section summary), grouped by CEFR level, A1 to B2.
- Starter books: about five free Spanish classics from Project Gutenberg, from easy to harder (e.g. Quiroga's Cuentos de la selva, Bécquer's Leyendas, Alarcón's El sombrero de tres picos, Galdós' Marianela, Lazarillo de Tormes).

## Answer checking
- Ignore case, punctuation and leading articles. Accept any stored translation.
- An answer 1–2 letters away from a correct one counts as a typo: you get another try. A missing accent is accepted, with a hint.
- After a wrong answer, the app asks: "Add to My learning?"

## Screens
- Bottom navigation: Explore · Theory · My learning.
- Explore has three tabs. Vocabulary: a random word or phrase, Spanish→English or English→Spanish. Conjugation: a random verb, tense and person. Books: the starter classics, to add to My learning.
- Theory: pick a level (A1–B2), then a topic, then read short cards with examples.
- My learning: Vocabulary, Conjugation, Books, and Notes (free text in tabs you can add, rename and delete).

## Settings
- Separate daily amounts for vocabulary and conjugation.
- Two checkboxes, "Spain" and "Latin America", with at least one always on. Spain on: vosotros forms are drilled. Latin America on: Latin American words count as answers. Words from a region that's switched off aren't asked.
- Tenses to drill, each on or off. On by default: present, preterite, imperfect, future, conditional and present subjunctive.

## Daily practice (spaced repetition)
- A right answer moves the next review further out (1, 3, 7, 16, 35 days…). A wrong answer resets it.
- Each day's list holds items due for review first, then new items, up to the daily amount.

## Books
- Import EPUB, TXT or PDF from phone storage, and remove a book with a swipe. The app remembers your page in each book.
- PDFs show their original pages, with their real page numbers (pdfrx). EPUB and TXT show as reflowed text with the app's own pages.
- In every format: long-press, then drag the selection handles to the exact passage, then tap "Add as vocab". If the passage is a verb form, "Add conjugation" also appears (the verb is found through an index of all conjugated forms).

## README
- A README.md in the project folder describes the app: what each screen does, how daily practice and answer checking work, the Settings, and where the data comes from (with its licenses).
- Development: how to install Flutter and run the app; how to rebuild the database with the tools/ script.
- Installing on any Android phone, two ways:
  - Without a computer cable: build a release APK (`flutter build apk --release`), copy it to the phone, allow installs from that source, and open it.
  - Over USB: turn on Developer options and USB debugging, then run `flutter install` or `adb install`.
- How to make your own signing key, so updates install over the old version without losing progress. Which Android versions are supported, and how to fix common install errors.
- Adding and removing books on the phone, and how to back up your progress.

## Build order
1. Project setup, theme, logo, navigation. 2. Data script, database and starter books. 3. Explore drills with answer checking.
4. Spaced repetition, My learning, Settings. 5. Theory cards. 6. Book reader (PDF, EPUB, TXT), import, selection to card. 7. Notes, then an APK test on your phone.
8. README with the app description and Android install guide, checked against the real build steps.
