import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/game_case.dart';
import 'package:humanlens/l10n/app_localizations.dart';

import 'pump_app.dart';

/// Plays [gameCase] from its briefing to the debrief with the best answers,
/// or with another response.
Future<void> playCase(
  WidgetTester tester,
  GameCase gameCase,
  AppLocalizations l10n, {
  String? responseId,
}) async {
  Future<void> pick(CaseOption option) =>
      tapText(tester, option.text.forLanguage(l10n.localeName));

  await tapText(tester, l10n.briefingWatch);
  for (var i = 1; i < gameCase.beats.length; i++) {
    await tapText(tester, l10n.sceneNext);
  }
  await tapText(tester, l10n.sceneDone);
  for (final option in gameCase.observations.where((o) => o.isRecommended)) {
    await pick(option);
  }
  await tapText(tester, l10n.continueButton);
  for (final option
      in gameCase.interpretations.where((o) => o.isRecommended).take(2)) {
    await pick(option);
  }
  await pick(gameCase.contextQuestions.firstWhere((o) => o.isRecommended));
  await tapText(tester, l10n.continueButton);
  await pick(
    gameCase.responses.firstWhere(
      (o) => responseId == null ? o.isRecommended : o.id == responseId,
    ),
  );
  // Two taps before the next frame must store one attempt.
  await tester.tap(find.text(l10n.submitButton));
  await tester.tap(find.text(l10n.submitButton));
  await tester.pumpAndSettle();
}
