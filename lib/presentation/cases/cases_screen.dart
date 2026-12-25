import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/case_card.dart';
import '../widgets/content_view.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/headings.dart';
import '../widgets/page_body.dart';

class CasesScreen extends StatelessWidget {
  const CasesScreen({super.key});

  @override
  Widget build(BuildContext context) => GradientScaffold(
    child: JourneyView(
      builder: (context, content, journey) => PageBody(
        children: [
          ScreenHeading(AppLocalizations.of(context).casesTitle),
          for (final location in journey.locations) ...[
            const SizedBox(height: 20),
            LocationCases(
              location: location,
              content: content,
              journey: journey,
            ),
          ],
        ],
      ),
    ),
  );
}
