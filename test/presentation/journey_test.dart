import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures.dart';
import 'play_case.dart';
import 'pump_app.dart';

void main() {
  final cases = bundledCases();
  final en = lookupAppLocalizations(const Locale('en'));

  for (final language in ['en', 'nl']) {
    testWidgets('all cases can be played in a row in $language at 2x text', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(Locale(language));
      await pumpApp(tester, locale: Locale(language), textScale: 2);
      await tapText(tester, l10n.homeStartCase);
      for (final gameCase in cases) {
        expect(find.text(gameCase.briefing.forLanguage(language)), findsOne);
        await playCase(tester, gameCase, l10n);
        expect(find.text(l10n.pointsOf(100, 100)), findsOne);
        if (gameCase != cases.last) await tapText(tester, l10n.nextCase);
      }
      expect(find.text(l10n.nextCase), findsNothing);
      await tapText(tester, l10n.finishButton);
      expect(find.text(l10n.homeAllDone), findsOne);

      await tapText(tester, l10n.navCity);
      expect(find.text(l10n.locationCompleted(2, 2)), findsOne);
      await tapText(tester, l10n.navCases);
      expect(find.text(l10n.homeBestScore(100, 100)), findsNWidgets(6));
      await tapText(tester, l10n.navProgress);
      expect(find.text(l10n.rankMasterObserver), findsOne);
      expect(find.text(l10n.medalsCount(9, 9)), findsOne);
      expect(find.text(l10n.progressXp(600)), findsOne);
      expect(find.text(l10n.percent(100)), findsNWidgets(4));
    });
  }

  testWidgets('locked cases stay closed until a location opens', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapText(tester, en.navCases);
    expect(find.text(en.unlockHint(en.locationCafe)), findsOne);
    expect(find.text(en.unlockHint(en.locationOffice)), findsOne);
    await tapText(tester, 'The Quiet Meeting');
    expect(find.text(en.briefingWatch), findsNothing);

    await tapText(tester, 'The Busy Table');
    await playCase(tester, cases[4], en);
    await tapText(tester, en.finishButton);
    expect(find.text(en.unlockHint(en.locationCafe)), findsNothing);
    await tapText(tester, 'The Quiet Meeting');
    expect(find.text(en.briefingWatch), findsOne);
  });

  testWidgets('city map shows each location, also when locked', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await tapText(tester, en.homeExploreCity);
    expect(find.text('The Café Mystery'), findsOne);

    final office = find.bySemanticsLabel(en.locationLocked(en.locationOffice));
    await tester.tap(office);
    await tester.pumpAndSettle();
    expect(find.text('The Quiet Meeting'), findsOne);
    expect(find.text('The Café Mystery'), findsNothing);
    expect(find.text(en.unlockHint(en.locationCafe)), findsOne);
    expect(
      tester.getSemantics(office),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    // Back returns home instead of closing the app.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en.homeNextCase), findsOne);
    semantics.dispose();
  });

  testWidgets('progress shows weak skills with their review date', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapText(tester, en.navProgress);
    expect(find.text(en.progressSkillsEmpty), findsOne);
    expect(find.text(en.rankObserver), findsOne);

    await tapText(tester, en.navHome);
    await tapText(tester, en.homeStartCase);
    await playCase(tester, cases.first, en, responseId: 'r2');
    await tapText(tester, en.finishButton);
    await tapText(tester, en.navProgress);
    expect(find.text(en.progressXp(93)), findsOne);
    expect(find.text(en.percent(53)), findsOne);
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    expect(find.text(en.reviewOn(tomorrow)), findsOne);
  });

  testWidgets('new medals are shown once and then collected', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await tapText(tester, en.homeStartCase);
    // Not the best response, so that medal stays for later.
    await playCase(tester, cases.first, en, responseId: 'r2');
    final first = [
      en.medalFirstCase,
      en.medalObservation,
      en.medalUncertainty,
      en.medalContext,
    ].join(', ');
    expect(find.text(en.medalNew(4, first)), findsOne);

    await tapText(tester, en.playAgain);
    await playCase(tester, cases.first, en);
    expect(find.text(en.medalNew(1, en.medalResponse)), findsOne);
    expect(find.textContaining(en.medalFirstCase), findsNothing);

    await tapText(tester, en.finishButton);
    await tapText(tester, en.navProgress);
    expect(find.text(en.medalsCount(5, 9)), findsOne);
    expect(
      tester.getSemantics(find.bySemanticsLabel(en.medalPark)),
      isSemantics(value: en.medalNotEarned, isButton: true, hasTapAction: true),
    );
    await tapText(tester, en.medalPark);
    expect(find.textContaining(en.medalParkHow), findsOne);
    await tapText(tester, en.close);
    expect(find.textContaining(en.medalParkHow), findsNothing);
    semantics.dispose();
  });
}
