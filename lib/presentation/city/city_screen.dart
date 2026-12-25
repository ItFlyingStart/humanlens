import 'package:material_ui/material_ui.dart';

import '../../application/content_providers.dart';
import '../../domain/game_case.dart';
import '../../domain/journey.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/case_card.dart';
import '../widgets/content_view.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/headings.dart';
import '../widgets/page_body.dart';
import 'city_map.dart';

class CityScreen extends StatelessWidget {
  const CityScreen({super.key});

  @override
  Widget build(BuildContext context) => GradientScaffold(
    child: JourneyView(
      builder: (context, content, journey) =>
          _City(content: content, journey: journey),
    ),
  );
}

class _City extends StatefulWidget {
  const _City({required this.content, required this.journey});

  final GameContent content;
  final Journey journey;

  @override
  State<_City> createState() => _CityState();
}

class _CityState extends State<_City> {
  /// Null until the player taps a location.
  CaseLocation? _tapped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final journey = widget.journey;
    final selected = _tapped ?? journey.suggestedCase?.location;
    return PageBody(
      children: [
        ScreenHeading(l10n.cityTitle),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          child: Text(
            l10n.cityHint,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
        ),
        CityMap(
          journey: journey,
          selected: selected,
          onSelect: (location) => setState(() => _tapped = location),
        ),
        const SizedBox(height: 20),
        if (selected != null)
          LocationCases(
            location: selected,
            content: widget.content,
            journey: journey,
          ),
      ],
    );
  }
}
