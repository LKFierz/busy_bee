# Busy Bee

An offline Spanish practice app for Android, written in Flutter (the code is
iOS-ready but has not been built for iPhone yet). Everything it needs ships with
the app: a dictionary of about 25,000 common words, 20,000 example sentences,
conjugation tables for about 4,000 verbs, grammar cards from A1 to B2 and five
classic books. No account and no internet connection are needed.

## What's in the app

The bottom bar has three sections. The gear at the top right opens Settings.

**Explore** is for trying things out without commitment.

- *Vocabulary*: a random word or sentence, Spanish → English or English → Spanish.
  Chips at the top choose words, phrases or both, the direction, and how common
  the words are (top 1,000, top 5,000 or all).
- *Conjugation*: a random verb, tense and person, such as *hacer · preterite ·
  nosotros*. After you answer, the full table for that tense is shown.
- *Books*: five public-domain classics, from easier to harder (Quiroga, Bécquer,
  Alarcón, Galdós, *Lazarillo de Tormes*). Add one to My learning to read it.

When you get an answer wrong, Busy Bee asks **“Add to My learning?”** so the word
or verb comes back in your daily practice.

**Theory**: grammar cards grouped by level. Pick A1, A2, B1 or B2, then a topic,
then swipe through its cards: short explanations, tables and example sentences.
The cards are condensed from the free Spanish Grammar cheat sheets (see
[Data sources](#data-sources-and-licenses)).

**My learning** has four tabs.

- *Vocabulary* and *Conjugation*: your cards. The box at the top shows what is
  left for today (cards to retry, reviews and new cards); tap **Practise** to go
  through it. Below it is every card in
  alphabetical order (accents and case don't matter, *ñ* comes after *n*), with
  the number of cards and a search (it ignores accents). Conjugation has
  one card per verb; practice asks it in a random tense and person.
  - Tap a card to see its details: the answers, the sentence it came from, how
    often you practised it and when it is due. Verb cards show every form in
    the tenses that are switched on.
  - **Edit** and **Remove** are in the details and in each card's **⋮** menu.
    Swiping a card to the left also removes it. Removing offers Undo.
  - Editing keeps the card's progress. For a word card you can change the
    Spanish, the English answers (separated by `;`) and the sentence. Dictionary
    words accept every meaning the dictionary lists; once you change their
    Spanish or English they become your own card, and only your answers count.
    For a verb card you can change the verb.
  - The **+** button on Vocabulary opens a menu. **Add a card** adds one by
    hand: dictionary words need only the Spanish, anything else also needs the
    English. **Import a CSV file** adds a whole list, such as a flashcard app's
    export, with one card per row (comma-, semicolon- or tab-separated). A
    first row such as `English,Spanish` says which column is which; without
    one, Busy Bee guesses. A preview shows the first cards, with **Swap Spanish
    and English** in case the guess is wrong. Rows with the same Spanish become
    one card with all their answers. Cards you already have are left out, so
    you can import the same file again later.
- *Books*: your books with reading progress. See [Books](#books).
- *Notes*: free-text tabs for your own notes. Use **+** to add a tab and **⋮** to
  rename or delete one. Notes save themselves.

### How answers are checked

- Case, punctuation and a leading article (*the, a, el, la…*) or subject pronoun
  (*yo, tú…* in conjugation) don't matter.
- Any of the stored translations counts. Words come with all their English
  meanings from Wiktionary; sentences often have several translations.
- On your own cards, alternatives written with `/` count on their own
  (*sombría / lóbrega* accepts *lóbrega*), and notes in parentheses can be left
  out (*the temple (head)* accepts *the temple*).
- One or two letters off (one for short words) counts as a **typo**: you get
  another try.
- A **missing accent** is accepted, with a hint showing the correct spelling.
- A word from a region you switched off (for example *ordenador* when only
  Latin America is on) gets a hint and another try.
- If you know you were right, tap **I was right** to count the answer.

### Daily practice (spaced repetition)

Each card has a step. A right answer moves it up one step: it comes back after
1, 3, 7, 16 and 35 days, and after that each interval is 2.2 times longer. A
wrong answer resets the card and it comes back the same day: the card shows
**today** until you answer it right, and then **tomorrow**.

A card is **new** until you answer it right for the first time (a new card you
get wrong stays new). Each day's list holds up to the daily amount you set, and
at most the new-card amount of them are new cards; cards due for review make up
the rest. If there aren't enough reviews, the day is shorter rather than filled
with extra new cards. Reviews come first (oldest first), then new cards: the ones
you missed before, then the rest in the order you added them. Cards you had
before new cards were counted separately all start as new.

A card is done for the day once you answer it right. A card you get wrong goes
to the end of the practice and comes back until you get it right; if you stop
before that, it is still left for today and comes first next time (if you
leave it until another day, it comes first among that day's reviews). The
**Practise** button shows how many cards are left, so the number only goes down
with a right answer.

### Settings

- **Daily amounts**: separate amounts for vocabulary (5 or more, in steps of 5) and
  conjugation (1 or more, in steps of 1), with no upper limit, and how many of them may be new cards (0
  up to the daily amount; 0 pauses new cards). The defaults are 20 vocabulary cards with 10 new, and 15 conjugation
  cards with 5 new.
- **Regions**: Spain and Latin America, at least one stays on.
  Spain on: *vosotros* forms are practised. Latin America on: Latin American
  words count as answers. Words used only in a switched-off region are not asked.
  With Spain off, phrases that use *vosotros* are left out too; the ones you
  saved stay in your list and are practised again once Spain is on.
- **Tenses**: switch tenses on or off for conjugation, in Explore and for your
  saved verbs. Present, preterite,
  imperfect, future, conditional and present subjunctive are on by default; the
  compound tenses, imperfect subjunctive and commands can be added.
- **Text size in books** (also the A−/A+ buttons in the reader).
- **Backup**: Export and Import, see [Backup](#backup).

## Books

**Adding books.** In My learning → Books, tap **Import** and choose an EPUB, TXT
or PDF file from your phone. Busy Bee keeps its own copy, so you can delete the
original afterwards. EPUB files bring their title and author; for other files
the file name becomes the title (tap the pencil to change it). Starter classics
are added from Explore → Books.

**Reading.** EPUB and TXT books are reflowed into pages that fit your screen and
text size. Swipe or use the arrows to turn pages. PDFs show their original pages
with page numbers; scroll, pinch to zoom, or drag the page marker on the right.
Busy Bee remembers where you stopped in every book.

**Words to cards.** Long-press a word, drag the handles to select more, then:

- **Add as vocab** opens a dialog with the selection. Dictionary words are found
  even when inflected (*casas* → *casa*, *llegó* → *llegar*); leave English empty
  to use the dictionary meaning, or type your own. The sentence it came from is
  saved with the card.
- **Add conjugation** appears when the selection is a verb form (*tuvieron*,
  *había visto*, *dámelo*). It opens with the verb filled in and saves
  the verb, not just that form.

**Removing books.** Swipe a book to the left and confirm. Only Busy Bee's copy and
your reading position are removed; the original file stays on your phone.

## Backup

Settings → **Export progress** saves one `.zip` file with your cards and their
progress, notes, settings, reading positions and imported books. Choose where to
save it, for example *Downloads* or a cloud drive.

Settings → **Import progress** restores such a file. It **replaces** everything
currently in the app (you are asked first), then the app restarts.

Uninstalling Busy Bee deletes its data, so export before uninstalling or before
switching phones.

## Installing on an Android phone

Busy Bee runs on **Android 7.0 (API 24) and newer**. It targets Android 16
(API 36).

There are two ways: copy an APK file to the phone, or install over USB. Both
need an APK built as described in [Development](#development).

### Option A: copy the APK to the phone

1. Build the release APKs (one per processor type, about 40 MB each):

   ```sh
   flutter build apk --release --split-per-abi
   ```

   They are written to `build/app/outputs/flutter-apk/`. Almost all current
   phones need `app-arm64-v8a-release.apk`. Very old 32-bit phones need
   `app-armeabi-v7a-release.apk`. If unsure, build a single APK for all phones
   with `flutter build apk --release` (about 100 MB, `app-release.apk`).
2. Copy the APK to the phone: USB file transfer, a cloud drive, or e-mail.
3. On the phone, open the file (for example in the *Files* app) and tap
   **Install**. The first time, Android asks you to allow installing apps from
   that source (Settings → Apps → Special app access → *Install unknown apps*).

### Option B: install over USB

1. On the phone, enable *Developer options* (Settings → About phone → tap
   *Build number* seven times), then turn on *USB debugging* in Developer options.
2. Connect the phone and accept the “Allow USB debugging?” prompt. `adb devices`
   should list it as `device`.
3. Build and install:

   ```sh
   flutter build apk --release --split-per-abi
   adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```

   `adb install -r` replaces an installed Busy Bee and **keeps your data**.
   `flutter install` also works, but it uninstalls the old version first, which
   deletes your cards and books. During development, `flutter run --release`
   builds, installs and starts the app in one go. It keeps your data too, unless
   the update cannot be installed over the old version, most often because the
   two were signed with different keys (see
   [Making a signing key](#making-a-signing-key)). Then `flutter run` prints
   “Uninstalling old version...” and reinstalls, which deletes your data without
   asking. `adb install -r` stops with an error instead and leaves the old
   version and its data in place. When your data matters, use `adb install -r`,
   and export a backup first.

### Making a signing key

Android only installs an update over an existing app if both are signed with the
same key. Without a key, release builds are signed with the debug key of the
computer that built them. That is fine for a first try, but updates built on
another computer, or after the debug key changes, will not install over it.
Make your own key once and keep it safe:

```sh
keytool -genkey -v -keystore ~/busy-bee-upload.jks -keyalg RSA -keysize 2048 \
        -validity 10000 -alias upload
```

`keytool` comes with the JDK. It asks for a password and a few details (the
name is enough). Then create `android/key.properties`:

```properties
storePassword=the password you chose
keyPassword=the password you chose
keyAlias=upload
storeFile=/home/you/busy-bee-upload.jks
```

`android/key.properties` and `*.jks` files are ignored by git. Never commit them.
Back up the `.jks` file and its password: without them you cannot ship updates
that install over your current app. Check that an APK is signed with your key:

```sh
$ANDROID_HOME/build-tools/36.0.0/apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

If you switch from the debug key to your own key, uninstall the old app once
(export a backup first).

### Common install errors

| Message | What it means and what to do |
| --- | --- |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE: … signatures do not match` (on the phone: *App not installed as package conflicts with an existing package*) | The installed Busy Bee was signed with another key, for example a debug build. Export a backup, uninstall Busy Bee, install the new APK, import the backup. |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | The installed version is newer. Raise `version:` in `pubspec.yaml` (the number after `+` must grow), or uninstall first. |
| `INSTALL_FAILED_NO_MATCHING_ABIS` / *App not installed* on an old phone | The APK is for another processor type. Use `app-armeabi-v7a-release.apk` or the universal `app-release.apk`. |
| `INSTALL_FAILED_OLDER_SDK` / *There was a problem parsing the package* | The phone runs Android older than 7.0. |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | Free some space: the app needs about 40 MB for the APK and another 32 MB when it unpacks its dictionary on first launch. |
| *Blocked by Play Protect* | Tap *More details → Install anyway*. Play Protect warns about apps that don't come from the Play Store. |
| `adb: no devices/emulators found` or `unauthorized` | Check the cable (some cables only charge), enable USB debugging, and accept the prompt on the phone. `adb kill-server && adb devices` can help. |

## Development

### Setup

You need:

- **Flutter** (stable channel, 3.50 or newer) with Dart 3.14.
  Install it from <https://docs.flutter.dev/get-started/install/linux/android>.
- **JDK 17** and the **Android SDK** (command-line tools, platform-tools,
  `platforms;android-36`, `build-tools;36.0.0`). Android Studio installs these.
  Without Android Studio, use `sdkmanager` from the command-line tools.
- **Python 3.10+** (only to rebuild the content database or the icons).

One way to set this up without Android Studio, all inside `~/development` and
`~/Android/Sdk`:

```sh
# Flutter
git clone https://github.com/flutter/flutter.git -b stable ~/development/flutter
# JDK 17: unpack e.g. Eclipse Temurin 17 to ~/development/jdk-17
# Android command-line tools: unpack to ~/Android/Sdk/cmdline-tools/latest

cat > ~/development/env.sh <<'EOF'
export JAVA_HOME="$HOME/development/jdk-17"
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$HOME/development/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
EOF
source ~/development/env.sh

sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"
flutter config --android-sdk ~/Android/Sdk --jdk-dir ~/development/jdk-17
flutter doctor --android-licenses
flutter doctor
```

Run `source ~/development/env.sh` in each new terminal, or add the line to your
shell profile.

### Everyday commands

```sh
flutter pub get                  # Dart packages
flutter run                      # debug build on a connected phone or emulator
flutter test                     # unit and widget tests
flutter analyze                  # lints
dart run build_runner build      # regenerate drift code (*.g.dart)
```

The first Android build downloads Gradle, Maven libraries and prebuilt native
libraries (pdfium for PDFs, SQLite), so it needs internet access and takes a few
minutes. Later builds take seconds.

Run `build_runner` after changing a database table (`lib/data/user/user_db.dart`)
or a query or the schema (`lib/data/content/*.drift`). The generated `*.g.dart`
files are committed, so a fresh checkout builds without it.

To use an emulator: `sdkmanager "emulator" "system-images;android-36;google_apis;x86_64"`,
then `avdmanager create avd -n busy_bee_test -k "system-images;android-36;google_apis;x86_64" -d pixel_7`
and `emulator -avd busy_bee_test`.

### Project layout

```
lib/
  main.dart, app.dart, router.dart, theme.dart   start-up, navigation, theme
  core/        answer checking, text normalisation, spaced repetition, tenses
  data/        content database (read-only, shipped) and user database (drift)
  features/    explore, theory, learning (cards, practice), books, notes, settings
  platform/    file paths and file dialogs (the only platform-specific code)
assets/
  db/          content.db.gz and its version stamp (built by tools/build_db.py)
  logo/        bee.svg (app logo) and bee_foreground.svg (adaptive icon)
tools/
  build_db.py  builds the content database
  make_icons.py  renders the launcher icons from the SVG logo
  data/theory.json  the grammar cards
test/          tests; the data tests read tools/.cache/content.db
```

### Rebuilding the content database

The words, phrases, verbs, grammar cards and starter books live in
`assets/db/content.db.gz`, built by one script that needs only the Python
standard library:

```sh
python3 tools/build_db.py            # first run downloads ~150 MB of sources
python3 tools/build_db.py --offline  # reuse tools/.cache/ without downloading
```

The sources are cached in `tools/.cache/` (ignored by git). A full build takes
about half a minute once the downloads are there. It writes
`tools/.cache/content.db` (32 MB, read by the tests) and the compressed
`assets/db/content.db.gz` (11 MB) with `assets/db/content.version`. The app
unpacks a new version automatically on its next start and deletes the old one.
The build is reproducible: the same sources give the same file and version, so
a rebuild without changes leaves git clean.
Options: `--words 25000` and `--phrases 20000` set the sizes.

To change the grammar cards, edit `tools/data/theory.json` and rebuild. Body text
may use `**bold**`; a card can have a `table` (`header` plus `rows`) and
`examples` (`[spanish, english]` pairs).

The schema is in `lib/data/content/content_schema.drift`. If you change it,
also change `schemaVersion` in `lib/data/content/content_db.dart`, the
`user_version` in the script, and run `build_runner`.

### Launcher icons

```sh
python3 -m venv .venv-tools && .venv-tools/bin/pip install cairosvg
.venv-tools/bin/python tools/make_icons.py
```

This renders `assets/logo/*.svg` into the Android mipmaps (normal and adaptive
icons) and the iOS AppIcon set.

### iOS

The packages used support iOS, and the iOS project and icons are in place, but
the app has not been built for iOS yet. That needs a Mac with Xcode:
`flutter build ios`.

## Data sources and licenses

| Data | Source | License |
| --- | --- | --- |
| Words, meanings, region labels, extra conjugations | English Wiktionary, extracted by [kaikki.org](https://kaikki.org/dictionary/Spanish/) (wiktextract) | CC BY-SA 4.0 (and GFDL) |
| Word frequencies (which 25,000 words) | OpenSubtitles 2018 list from [hermitdave/FrequencyWords](https://github.com/hermitdave/FrequencyWords) | CC BY-SA 4.0 |
| Example sentences and translations | [Tatoeba](https://tatoeba.org) | CC BY 2.0 FR |
| Verb conjugations | Fred Jehle's Spanish verb database, compiled by [ghidinelli](https://github.com/ghidinelli/fred-jehle-spanish-verbs) | CC BY-NC-SA 3.0 (non-commercial) |
| Grammar cards | Condensed and reworded from the free *Spanish Grammar* cheat sheets by [spanishgrammar.co.uk](https://spanishgrammar.co.uk) (“free to print and share”) | credit to the original |
| Starter books | [Project Gutenberg](https://www.gutenberg.org) texts #13507, #53552, #29506, #17340, #320, with the Gutenberg headers and the English school apparatus removed | public domain |

Because the conjugation data is licensed non-commercially, Busy Bee as built
here must not be sold or used commercially. Changed versions of the database
must keep the same share-alike licenses.

Libraries: Flutter, Riverpod, go_router, drift and SQLite, file_picker, pdfrx
(PDFium), flutter_svg, archive and xml. Their licenses are listed in the app
under Settings → About.
