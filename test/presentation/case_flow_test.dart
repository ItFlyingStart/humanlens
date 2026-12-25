import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/game_case.dart';
import 'package:humanlens/l10n/app_localizations.dart';
import 'package:humanlens/presentation/widgets/artwork.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures.dart';
import 'pump_app.dart';

void main() {
  final cafe = cafeCase();
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> skipScene(WidgetTester tester, AppLocalizations l10n) async {
    for (var i = 1; i < cafe.beats.length; i++) {
      await tapText(tester, l10n.sceneNext);
    }
  }

  Future<void> openQuestions(WidgetTester tester) async {
    await tapText(tester, en.homeStartCase);
    await tapText(tester, en.briefingWatch);
    await skipScene(tester, en);
    await tapText(tester, en.sceneDone);
  }

  bool isEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled;

  for (final language in ['en', 'nl']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('plays start to finish in $language at ${scale}x text', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(Locale(language));
        String tr(LocalizedText text) => text.forLanguage(language);
        Future<void> pick(List<CaseOption> options, String id) =>
            tapText(tester, tr(options.singleWhere((o) => o.id == id).text));

        await pumpApp(tester, locale: Locale(language), textScale: scale);
        await tapText(tester, l10n.homeStartCase);
        expect(find.text(tr(cafe.briefing)), findsOne);
        await tapText(tester, l10n.briefingWatch);
        expect(find.text(tr(cafe.beats.first.text)), findsOne);
        await skipScene(tester, l10n);
        expect(find.text(tr(cafe.beats.last.text)), findsOne);
        await tapText(tester, l10n.sceneDone);

        // The worked example from the plan, worth 73 points.
        for (final id in ['o1', 'o3', 'o2']) {
          await pick(cafe.observations, id);
        }
        await tapText(tester, l10n.continueButton);
        await pick(cafe.interpretations, 'i1');
        await pick(cafe.interpretations, 'i5');
        await pick(cafe.contextQuestions, 'q2');
        await tapText(tester, l10n.continueButton);
        await pick(cafe.responses, 'r2');
        await tapText(tester, l10n.submitButton);

        expect(find.text(tr(cafe.reveal)), findsOne);
        expect(find.text(l10n.pointsOf(73, 100)), findsOne);
        // Feedback on a choice, and on a good option that was not chosen.
        expect(find.text(tr(cafe.responses[1].feedback)), findsOne);
        expect(find.text(tr(cafe.responses[2].feedback)), findsOne);
        // An unhelpful option that was not chosen stays out of the way.
        expect(find.text(tr(cafe.responses[0].feedback)), findsNothing);

        await tapText(tester, l10n.finishButton);
        expect(find.text(l10n.homeNextCase), findsOne);
      });
    }
  }

  testWidgets('scene plays by itself and can be paused', (tester) async {
    await pumpApp(tester);
    await tapText(tester, en.homeStartCase);
    await tapText(tester, en.briefingWatch);
    expect(find.text(cafe.beats[0].text.en), findsOne);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text(cafe.beats[1].text.en), findsOne);

    await tester.ensureVisible(find.byTooltip(en.scenePause));
    await tester.pump();
    await tester.tap(find.byTooltip(en.scenePause));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text(cafe.beats[1].text.en), findsOne);

    await tester.ensureVisible(find.byTooltip(en.scenePlay));
    await tester.pump();
    await tester.tap(find.byTooltip(en.scenePlay));
    for (var i = 0; i < cafe.beats.length; i++) {
      await tester.pump(const Duration(seconds: 8));
    }
    // Stops at the last moment until the player continues.
    expect(find.text(cafe.beats.last.text.en), findsOne);
    expect(find.text(en.sceneDone), findsOne);
  });

  testWidgets('scene waits for taps with reduced motion', (tester) async {
    await pumpApp(tester, reducedMotion: true);
    await tapText(tester, en.homeStartCase);
    await tapText(tester, en.briefingWatch);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text(cafe.beats.first.text.en), findsOne);
    expect(find.byTooltip(en.scenePause), findsNothing);
    await tapText(tester, en.sceneNext);
    expect(find.text(cafe.beats[1].text.en), findsOne);
  });

  testWidgets('replay keeps choices; continue needs one', (tester) async {
    await pumpApp(tester);
    await openQuestions(tester);
    expect(isEnabled(tester), isFalse);
    await tapText(tester, cafe.observations.first.text.en);
    expect(isEnabled(tester), isTrue);

    await tapText(tester, en.sceneReplay);
    await skipScene(tester, en);
    await tapText(tester, en.sceneReturn);
    expect(find.text(en.observeTitle), findsOne);
    expect(isEnabled(tester), isTrue);
  });

  testWidgets('back goes one step back, then asks before leaving', (
    tester,
  ) async {
    await pumpApp(tester);
    await openQuestions(tester);
    await tapText(tester, cafe.observations.first.text.en);
    await tapText(tester, en.continueButton);
    expect(find.text(en.interpretTitle), findsOne);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en.observeTitle), findsOne);

    await tester.tap(find.byTooltip(en.back));
    await tester.pumpAndSettle();
    await tapText(tester, en.leaveStay);
    expect(find.text(en.observeTitle), findsOne);

    await tester.tap(find.byTooltip(en.back));
    await tester.pumpAndSettle();
    await tapText(tester, en.leaveConfirm);
    expect(find.text(en.homeNextCase), findsOne);

    // Leaving discards the attempt.
    await openQuestions(tester);
    expect(isEnabled(tester), isFalse);
  });

  testWidgets('play again starts a fresh attempt', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await openQuestions(tester);
    await tapText(tester, cafe.observations.first.text.en);
    await tapText(tester, en.continueButton);
    await tapText(tester, cafe.interpretations.first.text.en);
    await tapText(tester, cafe.contextQuestions.first.text.en);
    await tapText(tester, en.continueButton);
    await tapText(tester, cafe.responses.first.text.en);

    // Two taps before the next frame must not submit twice or crash.
    await tester.tap(find.text(en.submitButton));
    await tester.tap(find.text(en.submitButton));
    await tester.pumpAndSettle();
    expect(find.text(en.debriefTitle), findsOne);

    // Headings are read separately from the text below them.
    expect(
      tester.getSemantics(find.text(en.debriefResponse)),
      isSemantics(label: en.debriefResponse, isHeader: true),
    );
    final readingOrder = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .toList();
    expect(
      readingOrder,
      containsAllInOrder([
        en.debriefReveal,
        cafe.reveal.en,
        en.debriefLearning,
        cafe.learningPoint.en,
        en.debriefObservations,
        startsWith(cafe.observations.first.text.en),
        en.debriefAlso,
      ]),
    );

    await tapText(tester, en.playAgain);
    expect(find.text(cafe.briefing.en), findsOne);
    await tapText(tester, en.briefingWatch);
    await skipScene(tester, en);
    await tapText(tester, en.sceneDone);
    expect(isEnabled(tester), isFalse);
    semantics.dispose();
  });

  testWidgets('answers are exposed to screen readers with their state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await openQuestions(tester);
    final answer = cafe.observations.first.text.en;
    expect(
      tester.getSemantics(find.text(answer)),
      isSemantics(label: answer, hasCheckedState: true, isChecked: false),
    );
    await tapText(tester, answer);
    expect(
      tester.getSemantics(find.text(answer)),
      isSemantics(label: answer, isChecked: true, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('each moment shows its own picture', (tester) async {
    await pumpApp(tester);
    await tapText(tester, en.homeStartCase);
    await tapText(tester, en.briefingWatch);
    for (final beat in cafe.beats) {
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Artwork && widget.path == bundledAssets()[beat.asset],
        ),
        findsOne,
      );
      if (beat != cafe.beats.last) await tapText(tester, en.sceneNext);
    }
  });

  testWidgets('looking closer pauses the scene and can zoom', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await tapText(tester, en.homeStartCase);
    await tapText(tester, en.briefingWatch);
    await tester.tap(find.byTooltip(en.sceneInspect));
    await tester.pumpAndSettle();
    expect(find.text(en.inspectHint), findsOne);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    final view = tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!;
    final size = tester.getSize(find.byType(InteractiveViewer));
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byTooltip(en.inspectZoomIn));
      await tester.pump();
    }
    expect(view.value.getMaxScaleOnAxis(), closeTo(4, 0.01));
    // Zoomed in on the middle.
    final middle = view.toScene(size.center(Offset.zero));
    expect((middle - size.center(Offset.zero)).distance, lessThan(1));
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byTooltip(en.inspectZoomOut));
      await tester.pump();
    }
    expect(view.value, Matrix4.identity());

    await tester.pump(const Duration(seconds: 30));
    await tester.tap(find.byTooltip(en.close));
    await tester.pumpAndSettle();
    expect(find.text(cafe.beats.first.text.en), findsOne);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text(cafe.beats[1].text.en), findsOne);
    semantics.dispose();
  });
}
