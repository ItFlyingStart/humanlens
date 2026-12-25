import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/application/content_providers.dart';
import 'package:humanlens/presentation/widgets/gradient_scaffold.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_app.dart';

void main() {
  for (final (locale, heading, title, closeLabel) in const [
    (Locale('en'), 'Your next case', 'The Café Mystery', 'Close'),
    (Locale('nl'), 'Je volgende zaak', 'Het cafémysterie', 'Sluiten'),
    // Unsupported languages fall back to English.
    (Locale('fr'), 'Your next case', 'The Café Mystery', 'Close'),
  ]) {
    testWidgets('home follows device language $locale', (tester) async {
      await pumpApp(tester, locale: locale);
      expect(find.text('Human Lens'), findsOneWidget);
      expect(find.text(heading), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      final context = tester.element(find.text(heading));
      expect(MaterialLocalizations.of(context).closeButtonTooltip, closeLabel);
    });
  }

  testWidgets('background fills the screen when content is short', (
    tester,
  ) async {
    await pumpApp(tester);
    tester.view.physicalSize = const Size(400, 1600);
    await tester.pumpAndSettle();
    final navigationBar = tester.getRect(find.byType(NavigationBar));
    expect(navigationBar.bottom, 1600);
    expect(
      tester.getRect(find.byType(GradientScaffold)),
      Rect.fromLTRB(0, 0, 400, navigationBar.top),
    );
    expect(
      tester.getSize(find.byType(SafeArea).first).height,
      navigationBar.top,
    );
  });

  testWidgets('home explains when there are no cases', (tester) async {
    await pumpApp(
      tester,
      content: const GameContent(cases: [], assetPaths: {}),
    );
    expect(find.text('The first case is still being prepared.'), findsOne);
    expect(find.text('Start case'), findsNothing);
  });
}
