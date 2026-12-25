# Human Lens

Observe. Understand. Connect.

An offline Android learning adventure about observing social behaviour, considering context and responding with empathy. In early development.

## Setup

Requires Flutter 3.50.4 or newer and the Android SDK (platform 36).

```
flutter pub get
flutter run
```

## Checks

```
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter build apk --debug
```

With a device or emulator connected, this plays a case with the real assets and database:

```
flutter test integration_test
```

GitHub Actions runs the first four checks on every pull request and on every push to `main`. It also verifies that generated code is up to date, and attaches the debug APK to the run.

The debug APK is written to `build/app/outputs/flutter-apk/app-debug.apk`. Release builds are signed with the debug key for now, so they cannot be published yet.

## Languages

Interface text lives in `lib/l10n/app_en.arb` and `lib/l10n/app_nl.arb`. `flutter pub get` or a build regenerates the Dart files next to them. The app follows the device language and falls back to English.

## Cases

Cases live in `assets/content/cases.json`, in the format described in section 4 of the implementation plan. One completed case in a location opens the next location. Scene images are listed in `assets/manifest.json`. `flutter test` rejects content with missing translations, unknown assets or an incomplete rubric, and says where the problem is.

## Saved progress

Finished cases are stored in a local SQLite database, defined in `lib/data/database.dart`. Android cloud backup is off, so progress stays on the device. After changing a table, raise `schemaVersion`, add a migration, then run:

```
dart run build_runner build
dart run drift_dev schema dump lib/data/database.dart drift_schemas/
```

## Documentation

The design and the [implementation plan](plan/HumanLens/06-implementation-plan.md) are in `plan/HumanLens`.
