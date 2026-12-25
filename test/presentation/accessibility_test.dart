import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/game_case.dart';
import 'package:humanlens/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures.dart';
import 'pump_app.dart';

void main() {
  final cafe = cafeCase();
  final en = lookupAppLocalizations(const Locale('en'));

  /// Checks what must hold on every screen.
  Future<void> checkScreen(WidgetTester tester, String heading) async {
    expect(tester.takeException(), isNull, reason: heading);
    expect(
      find.semantics.byPredicate(
        (node) => node.flagsCollection.isHeader && node.label == heading,
      ),
      findsOne,
      reason: '"$heading" is a heading',
    );
    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    )) {
      expect(
        paragraph.didExceedMaxLines,
        isFalse,
        reason: 'cut off on $heading: ${paragraph.text.toPlainText()}',
      );
    }
    for (final guideline in [
      androidTapTargetGuideline,
      labeledTapTargetGuideline,
      textContrastGuideline,
    ]) {
      await expectLater(tester, meetsGuideline(guideline), reason: heading);
    }
  }

  for (final language in ['en', 'nl']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('every screen is accessible in $language at ${scale}x', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final l10n = lookupAppLocalizations(Locale(language));
        String tr(LocalizedText text) => text.forLanguage(language);
        Future<void> tap(String text) => tapText(tester, text);

        await pumpApp(tester, locale: Locale(language), textScale: scale);
        await checkScreen(tester, l10n.homeNextCase);
        await tap(l10n.navCity);
        await checkScreen(tester, l10n.cityTitle);
        await tap(l10n.navCases);
        await checkScreen(tester, l10n.casesTitle);
        await tap(l10n.navProgress);
        await checkScreen(tester, l10n.progressTitle);
        await tap(l10n.navHome);
        await tester.tap(find.byTooltip(l10n.settingsTitle));
        await tester.pumpAndSettle();
        await checkScreen(tester, l10n.settingsTitle);
        await tester.tap(find.byTooltip(l10n.back));
        await tester.pumpAndSettle();

        await tap(l10n.homeStartCase);
        await checkScreen(tester, tr(cafe.title));
        await tap(l10n.briefingWatch);
        await checkScreen(tester, l10n.sceneTitle);
        for (var i = 1; i < cafe.beats.length; i++) {
          await tap(l10n.sceneNext);
        }
        await tap(l10n.sceneDone);
        await tap(tr(cafe.observations.first.text));
        await checkScreen(tester, l10n.observeTitle);
        await tap(l10n.continueButton);
        await tap(tr(cafe.interpretations.first.text));
        await tap(tr(cafe.contextQuestions.first.text));
        await checkScreen(tester, l10n.interpretTitle);
        await tap(l10n.continueButton);
        await tap(tr(cafe.responses.first.text));
        await checkScreen(tester, l10n.respondTitle);
        await tester.tap(find.byTooltip(l10n.back));
        await tester.pumpAndSettle();
        await tap(l10n.continueButton);
        await tap(l10n.submitButton);
        await checkScreen(tester, l10n.debriefTitle);
        await tap(l10n.finishButton);
        await tap(l10n.navProgress);
        await checkScreen(tester, l10n.progressTitle);
        semantics.dispose();
      });
    }
  }

  testWidgets('each step of a case is announced like a new screen', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, reducedMotion: true);
    // Only a new node is announced, so each step needs its own.
    final seen = <int>{};
    void expectAnnounced(String title) {
      final node = find.semantics
          .byPredicate(
            (node) => node.flagsCollection.namesRoute && node.label == title,
          )
          .evaluate()
          .single;
      expect(node.flagsCollection.scopesRoute, isTrue);
      expect(seen.add(node.id), isTrue, reason: title);
    }

    await tapText(tester, en.homeStartCase);
    expectAnnounced(cafe.title.en);
    await tapText(tester, en.briefingWatch);
    expectAnnounced(en.sceneTitle);
    for (var i = 1; i < cafe.beats.length; i++) {
      await tapText(tester, en.sceneNext);
    }
    await tapText(tester, en.sceneDone);
    expectAnnounced(en.observeTitle);
    await tapText(tester, cafe.observations.first.text.en);
    await tapText(tester, en.continueButton);
    expectAnnounced(en.interpretTitle);
    semantics.dispose();
  });

  testWidgets('each caption is announced', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, reducedMotion: true);
    await tapText(tester, en.homeStartCase);
    await tapText(tester, en.briefingWatch);
    for (final beat in cafe.beats) {
      expect(
        tester.getSemantics(find.text(beat.text.en)),
        isSemantics(label: beat.text.en, isLiveRegion: true),
      );
      if (beat != cafe.beats.last) await tapText(tester, en.sceneNext);
    }
    semantics.dispose();
  });

  testWidgets('map locations are read in the order they open', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await tapText(tester, en.navCity);
    expect(
      tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label),
      containsAllInOrder(
        [
          en.cityHint,
          en.locationCafe,
          en.locationLocked(en.locationOffice),
          en.locationLocked(en.locationPark),
          cafe.title.en,
        ].map(contains),
      ),
    );
    semantics.dispose();
  });

  testWidgets('a late tap does not skip a moment that just appeared', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapText(tester, en.homeStartCase);
    await tapText(tester, en.briefingWatch);
    for (var i = 2; i < cafe.beats.length; i++) {
      await tapText(tester, en.sceneNext);
    }
    final last = find.text(cafe.beats.last.text.en);
    while (last.evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Aimed at "Next moment", which has just become "I have seen enough".
    await tester.tap(find.text(en.sceneDone));
    await tester.pump(const Duration(seconds: 1));
    expect(last, findsOne);
    await tapText(tester, en.sceneDone);
    expect(find.text(en.observeTitle), findsOne);
  });

  testWidgets('reduced motion switches screens without animation', (
    tester,
  ) async {
    await pumpApp(tester);
    Future<int> openSettingsMilliseconds() async {
      await tester.tap(find.byTooltip(en.settingsTitle));
      await tester.pump();
      final transition = ModalRoute.of(
        tester.element(find.text(en.settingsMotion, skipOffstage: false)),
      )!.transitionDuration;
      await tester.pumpAndSettle();
      return transition.inMilliseconds;
    }

    expect(await openSettingsMilliseconds(), greaterThan(0));
    await tapText(tester, en.settingsReduceMotion);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(await openSettingsMilliseconds(), 0);
  });
}
