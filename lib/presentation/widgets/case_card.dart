import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/content_providers.dart';
import '../../domain/game_case.dart';
import '../../domain/journey.dart';
import '../../domain/scoring.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'artwork.dart';
import 'headings.dart';
import 'localized.dart';

/// Opens a case, and shows whether it is locked, new or completed.
class CaseCard extends StatelessWidget {
  const CaseCard({
    super.key,
    required this.gameCase,
    required this.content,
    required this.journey,
  });

  final GameCase gameCase;
  final GameContent content;
  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final isOpen = journey.isUnlocked(gameCase.location);
    final (icon, status) = switch (journey.bestScores[gameCase.id]) {
      final best? => (
        Icons.check_circle,
        l10n.homeBestScore(best, maximumPoints),
      ),
      null when isOpen => (Icons.play_circle_outline, l10n.caseNew),
      null => (Icons.lock_outline, l10n.caseLocked),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          enabled: isOpen,
          child: Material(
            color: AppColors.glass,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(cornerRadius),
              side: isOpen
                  ? const BorderSide(color: AppColors.outline)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isOpen ? () => context.push('/case/${gameCase.id}') : null,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    _Thumbnail(
                      path: content.pathOf(gameCase.coverAsset),
                      isOpen: isOpen,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CaseLabel(
                            number: content.numberOf(gameCase),
                            location: gameCase.location,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr(gameCase.title),
                            style: text.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            status,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      icon,
                      color: isOpen ? AppColors.accent : AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.path, required this.isOpen});

  final String path;
  final bool isOpen;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(cornerRadius - 6),
    child: SizedBox(
      width: 72,
      height: 84,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          color: isOpen ? null : const Color(0xB3070F22),
        ),
        child: Artwork(path),
      ),
    ),
  );
}

/// A location's name, how far the player is, and all its cases.
class LocationCases extends StatelessWidget {
  const LocationCases({
    super.key,
    required this.location,
    required this.content,
    required this.journey,
  });

  final CaseLocation location;
  final GameContent content;
  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cases = journey.casesIn(location);
    final requirement = journey.requirementFor(location);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(locationName(l10n, location)),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: Text(
            journey.isUnlocked(location) || requirement == null
                ? l10n.locationCompleted(
                    journey.completedIn(location),
                    cases.length,
                  )
                : l10n.unlockHint(locationName(l10n, requirement)),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
        ),
        for (final gameCase in cases)
          CaseCard(gameCase: gameCase, content: content, journey: journey),
      ],
    );
  }
}
