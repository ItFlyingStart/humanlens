import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/content_providers.dart';
import '../../domain/game_case.dart';
import '../../domain/journey.dart';
import '../../domain/scoring.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/content_view.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/headings.dart';
import '../widgets/localized.dart';
import '../widgets/page_body.dart';
import '../widgets/scene_image.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientScaffold(
      child: JourneyView(
        builder: (context, content, journey) => PageBody(
          children: [
            const _Header(),
            const SizedBox(height: 16),
            if (journey.suggestedCase case final gameCase?)
              ..._suggestion(context, content, journey, gameCase)
            else
              Text(l10n.homeNoCases),
          ],
        ),
      ),
    );
  }

  List<Widget> _suggestion(
    BuildContext context,
    GameContent content,
    Journey journey,
    GameCase gameCase,
  ) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.textMuted);
    // Only set once every case has been completed.
    final best = journey.bestScores[gameCase.id];
    return [
      SceneImage(content.assetPathOf(gameCase)),
      const SizedBox(height: 24),
      ScreenHeading(best == null ? l10n.homeNextCase : l10n.homeAllDone),
      if (best != null) ...[
        const SizedBox(height: 4),
        Text(l10n.homeAllDoneHint, style: muted),
      ],
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CaseLabel(
                number: content.numberOf(gameCase),
                location: gameCase.location,
              ),
              const SizedBox(height: 4),
              Text(context.tr(gameCase.title), style: text.titleLarge),
              if (best != null) ...[
                const SizedBox(height: 8),
                Text(l10n.homeBestScore(best, maximumPoints), style: muted),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: () => context.push('/case/${gameCase.id}'),
        child: Text(best == null ? l10n.homeStartCase : l10n.playAgain),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        onPressed: () => context.go('/city'),
        child: Text(l10n.homeExploreCity),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appTitle,
                style: text.titleLarge?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.tagline,
                style: text.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => context.push('/settings'),
          tooltip: l10n.settingsTitle,
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }
}
