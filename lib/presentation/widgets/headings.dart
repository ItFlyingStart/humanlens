import 'package:material_ui/material_ui.dart';

import '../../domain/game_case.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

class ScreenHeading extends StatelessWidget {
  const ScreenHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    // Its own node, so it is not read together with the text that follows.
    container: true,
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    // Its own node, so it is not read together with the text that follows.
    container: true,
    header: true,
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold),
    ),
  );
}

String locationName(AppLocalizations l10n, CaseLocation location) =>
    switch (location) {
      CaseLocation.cafe => l10n.locationCafe,
      CaseLocation.office => l10n.locationOffice,
      CaseLocation.park => l10n.locationPark,
    };

/// "Case 1 • Café"
class CaseLabel extends StatelessWidget {
  const CaseLabel({super.key, required this.number, required this.location});

  final int number;
  final CaseLocation location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Text(
      l10n.caseLabel(number, locationName(l10n, location)),
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold),
    );
  }
}
