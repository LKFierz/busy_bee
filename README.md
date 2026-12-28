# Busy Bee

An offline Spanish practice app for Android, written in Flutter: vocabulary and
conjugation drills with spaced repetition, grammar cards, a book reader and notes.
The iOS project is in place but has not been built yet.

## Deploy to a phone (USB-C)

With USB debugging enabled on the phone:

```sh
source ~/development/env.sh        # puts flutter, adb and JDK 17 on PATH
adb devices                        # phone must be listed as "device"
flutter build apk --release --split-per-abi
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

> **Your data is only kept with `adb install -r`.** `flutter install`, and
> `flutter run` when the signing keys differ, uninstall the old app first and
> delete its data. If `adb` reports a signature mismatch, do not uninstall: build
> with the [original key](#release-signing).

## Architecture

The app uses Riverpod for state, go_router for navigation and drift (SQLite) for
storage. At start-up, `lib/main.dart` opens two databases:

- **Content database**: read-only dictionary (words and expressions), phrases, verbs, grammar cards and
  starter books. `tools/build_db.py` builds it, it ships as
  `assets/db/content.db.gz`, and the app unpacks it once per content version.
- **User database**: cards and their progress, review log, books, notes and
  settings. A backup is a zip of this database plus the imported books.

```
lib/
  main.dart, app.dart, router.dart, theme.dart   start-up, navigation, theme
  core/        answer checking, text normalisation, spaced repetition, tenses, CSV
  data/        content/ and user/ databases, start-up services
  features/    explore, theory, learning, drill, books, notes, settings
  platform/    file paths and file dialogs (the only platform-specific code)
  widgets/     shared widgets
assets/        content database and logo
tools/         content database builder, grammar cards (data/theory.json),
               extra expressions (data/expressions.tsv), icon renderer
test/          unit and widget tests; the data tests need tools/.cache/content.db
```

## Commands

Requires Flutter 3.50+ (Dart 3.14), JDK 17 and the Android SDK (API 36). The app
runs on Android 7.0 and newer.

```sh
flutter pub get
flutter run                        # debug build on a connected device
flutter test
flutter analyze

# After changing user_db.dart or a .drift file
dart run build_runner build && dart format lib/data

# Rebuild the content database (needs only Python 3.10+)
python3 tools/build_db.py            # first run downloads ~150 MB
python3 tools/build_db.py --offline  # reuse the downloads in tools/.cache/
```

When changing `content_schema.drift`, also raise `schemaVersion` in
`content_db.dart` and `SCHEMA_VERSION` in `build_db.py`.

### Release signing

Updates only install over an app signed with the same key. Without
`android/key.properties`, release builds use this computer's debug key. To use your
own, create a key and back it up (never commit it):

```sh
keytool -genkey -v -keystore ~/busy-bee-upload.jks -keyalg RSA -keysize 2048 \
        -validity 10000 -alias upload
```

Then point `android/key.properties` to it:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/home/you/busy-bee-upload.jks
```

## Data sources and licenses

| Data | Source | License |
| --- | --- | --- |
| Words, expressions, meanings, extra conjugations | English Wiktionary via [kaikki.org](https://kaikki.org/dictionary/Spanish/) | CC BY-SA 4.0 (and GFDL) |
| Word frequencies | [hermitdave/FrequencyWords](https://github.com/hermitdave/FrequencyWords) (OpenSubtitles 2018) | CC BY-SA 4.0 |
| Sentences | [Tatoeba](https://tatoeba.org) | CC BY 2.0 FR |
| Extra expressions | hand-written, `tools/data/expressions.tsv` | – |
| Conjugations | Fred Jehle's verb database via [ghidinelli](https://github.com/ghidinelli/fred-jehle-spanish-verbs) | CC BY-NC-SA 3.0 |
| Grammar cards | Condensed and reworded from [spanishgrammar.co.uk](https://spanishgrammar.co.uk) cheat sheets | free to print and share, with credit |
| Starter books | [Project Gutenberg](https://www.gutenberg.org) #13507, #53552, #29506, #17340, #320, headers and school apparatus removed | public domain |

The conjugation data is non-commercial, so the app must not be sold or used
commercially. Changed versions of the database must keep the share-alike licenses.
