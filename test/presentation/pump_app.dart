import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/application/content_providers.dart';
import 'package:humanlens/application/progress_providers.dart';
import 'package:humanlens/data/database.dart';
import 'package:humanlens/presentation/app.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures.dart';

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(
    NativeDatabase.memory(),
    // Otherwise closing leaves a timer behind, which widget tests reject.
    closeStreamsSynchronously: true,
  ),
);

/// Starts the app with the real content on a small phone.
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool reducedMotion = false,
  GameContent? content,
  AppDatabase? database,
}) async {
  tester.view
    ..physicalSize = const Size(320, 568)
    ..devicePixelRatio = 1;
  final platform = tester.platformDispatcher
    ..localesTestValue = [locale]
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: reducedMotion,
    );
  addTearDown(tester.view.reset);
  addTearDown(platform.clearAllTestValues);

  await tester.pumpWidget(
    ProviderScope(
      // A fresh app, also when a test starts it a second time.
      key: UniqueKey(),
      overrides: [
        databaseProvider.overrideWith((ref) {
          if (database != null) return database;
          final temporary = memoryDatabase();
          ref.onDispose(temporary.close);
          return temporary;
        }),
        contentProvider.overrideWith(
          (ref) =>
              content ??
              GameContent(cases: bundledCases(), assetPaths: bundledAssets()),
        ),
      ],
      child: const HumanLensApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls to [text] if needed and taps it.
Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
