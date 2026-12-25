import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/data/content_parser.dart';
import 'package:humanlens/domain/scoring.dart';
import 'package:humanlens/l10n/app_localizations.dart';
import 'package:humanlens/presentation/app.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/presentation/play_case.dart';
import '../test/presentation/pump_app.dart';

/// Plays a case on a device with the real assets and database.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a completed case is kept when the app starts again', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final l10n = lookupAppLocalizations(const Locale('en'));
    final manifest = await rootBundle.loadString('assets/manifest.json');
    final cafe = parseCases(
      await rootBundle.loadString('assets/content/cases.json'),
      assetKeys: parseAssetManifest(manifest).keys.toSet(),
    ).first;

    // The real database answers later than the test's own frames.
    Future<void> waitFor(String text) async {
      for (var i = 0; i < 50 && find.text(text).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(find.text(text), findsOne);
    }

    Future<void> startApp() async {
      // Closes the database of an earlier start first, as quitting would.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        ProviderScope(key: UniqueKey(), child: const HumanLensApp()),
      );
      await tester.pumpAndSettle();
      await waitFor(l10n.navCases);
      await tapText(tester, l10n.navCases);
    }

    await startApp();
    await tapText(tester, cafe.title.en);
    await playCase(tester, cafe, l10n);
    expect(find.text(cafe.reveal.en), findsOne);
    expect(find.text(l10n.saveFailedTitle), findsNothing);
    // Offered once the result is stored.
    await waitFor(l10n.nextCase);
    await tapText(tester, l10n.finishButton);

    await startApp();
    expect(find.text(l10n.homeBestScore(100, maximumPoints)), findsOne);
  });
}
