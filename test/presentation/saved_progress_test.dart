import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures.dart';
import 'play_case.dart';
import 'pump_app.dart';

void main() {
  final cafe = cafeCase();
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> play(WidgetTester tester, {bool bestAnswers = true}) =>
      playCase(tester, cafe, en, responseId: bestAnswers ? 'r3' : 'r1');

  testWidgets('results are kept after a restart, best score first', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    await pumpApp(tester, database: database);

    await tapText(tester, en.homeStartCase);
    await play(tester);
    expect(find.text(en.saveFailedTitle), findsNothing);
    expect(await database.select(database.attempts).get(), hasLength(1));

    // Playing again stores a separate attempt with a lower score.
    await tapText(tester, en.playAgain);
    await play(tester, bestAnswers: false);
    final rows = await database.select(database.attempts).get();
    expect(rows.map((row) => row.total), [100, 85]);
    await tapText(tester, en.finishButton);
    // The café case is done, so home moves on to the next one.
    expect(find.text('The Quiet Meeting'), findsOne);

    await pumpApp(tester, database: database);
    expect(find.text('The Quiet Meeting'), findsOne);
    await tapText(tester, en.navCases);
    expect(find.text(en.homeBestScore(100, 100)), findsOne);
  });

  testWidgets('leaving a case early stores nothing', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    await pumpApp(tester, database: database);
    await tapText(tester, en.homeStartCase);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en.homeStartCase), findsOne);
    expect(await database.select(database.attempts).get(), isEmpty);
  });

  testWidgets('a failed save is reported and can be retried', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    await pumpApp(tester, database: database);
    await database.customStatement('ALTER TABLE reviews RENAME TO hidden');

    await tapText(tester, en.homeStartCase);
    await play(tester);
    expect(find.text(en.saveFailedTitle), findsOne);
    expect(find.text(cafe.reveal.en), findsOne);

    await database.customStatement('ALTER TABLE hidden RENAME TO reviews');
    await tapText(tester, en.saveRetry);
    expect(find.text(en.saveFailedTitle), findsNothing);
    expect(await database.select(database.attempts).get(), hasLength(1));
  });
}
