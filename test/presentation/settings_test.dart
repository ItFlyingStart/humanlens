import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures.dart';
import 'pump_app.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final nl = lookupAppLocalizations(const Locale('nl'));

  Future<void> openSettings(WidgetTester tester, AppLocalizations l10n) async {
    await tester.tap(find.byTooltip(l10n.settingsTitle));
    await tester.pumpAndSettle();
  }

  double textScale(WidgetTester tester) =>
      MediaQuery.textScalerOf(tester.element(find.byType(SafeArea).first))
          .scale(1);

  testWidgets('language changes at once and is kept after a restart', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    await pumpApp(tester, database: database);
    await openSettings(tester, en);
    await tapText(tester, 'Nederlands');
    expect(find.text(nl.settingsTitle), findsOne);

    await pumpApp(tester, database: database);
    expect(find.text(nl.homeNextCase), findsOne);
    expect(find.text('Het cafémysterie'), findsOne);
  });

  testWidgets('text size grows, but never shrinks the device setting', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester, en);
    expect(textScale(tester), 1);
    await tapText(tester, en.settingsTextExtraLarge);
    expect(textScale(tester), 1.6);

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    expect(textScale(tester), 2);
  });

  testWidgets('reduced motion stops scenes from playing by themselves', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester, en);
    await tapText(tester, en.settingsReduceMotion);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapText(tester, en.homeStartCase);
    await tapText(tester, en.briefingWatch);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text(cafeCase().beats.first.text.en), findsOne);
  });

  for (final language in ['en', 'nl']) {
    testWidgets('settings fit at 2x text in $language', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      await pumpApp(tester, locale: Locale(language), textScale: 2);
      await openSettings(tester, l10n);
      expect(find.text(l10n.settingsReduceMotion), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
