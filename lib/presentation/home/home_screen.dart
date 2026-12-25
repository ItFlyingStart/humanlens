import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/content_providers.dart';
import '../../domain/game_case.dart';
import '../../domain/journey.dart';
import '../../domain/scoring.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_art.dart';
import '../theme/app_colors.dart';
import '../widgets/artwork.dart';
import '../widgets/content_view.dart';
import '../widgets/glass_panel.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/headings.dart';
import '../widgets/localized.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => GradientScaffold(
    background: const Stack(
      fit: StackFit.expand,
      children: [
        // Higher than it was painted, so the panel does not cover the face.
        FractionalTranslation(
          translation: Offset(0, -0.12),
          child: Artwork(AppArt.home),
        ),
        ArtworkFade(stops: [0, 0.2, 0.5, 0.86]),
      ],
    ),
    child: JourneyView(
      builder: (context, content, journey) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                // Leaves the picture free between the title and the panel.
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Header(),
                  const SizedBox(height: 24),
                  if (journey.suggestedCase case final gameCase?)
                    _Suggestion(
                      content: content,
                      journey: journey,
                      gameCase: gameCase,
                    )
                  else
                    GlassPanel(
                      child: Text(AppLocalizations.of(context).homeNoCases),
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

/// The case to play next, with the main buttons.
class _Suggestion extends StatelessWidget {
  const _Suggestion({
    required this.content,
    required this.journey,
    required this.gameCase,
  });

  final GameContent content;
  final Journey journey;
  final GameCase gameCase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.textMuted);
    // Only set once every case has been completed.
    final best = journey.bestScores[gameCase.id];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenHeading(
                best == null ? l10n.homeNextCase : l10n.homeAllDone,
              ),
              if (best != null) ...[
                const SizedBox(height: 4),
                Text(l10n.homeAllDoneHint, style: muted),
              ],
              const SizedBox(height: 10),
              CaseLabel(
                number: content.numberOf(gameCase),
                location: gameCase.location,
              ),
              const SizedBox(height: 2),
              Text(context.tr(gameCase.title), style: text.titleMedium),
              if (best != null) ...[
                const SizedBox(height: 4),
                Text(l10n.homeBestScore(best, maximumPoints), style: muted),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => context.push('/case/${gameCase.id}'),
          icon: const Icon(Icons.play_arrow),
          label: Text(best == null ? l10n.homeStartCase : l10n.playAgain),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => context.go('/city'),
          icon: const Icon(Icons.place, color: AppColors.accent),
          label: Text(l10n.homeExploreCity),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  /// A soft dark cloud that grows with the text, to keep it readable.
  static const _backing = BoxDecoration(
    boxShadow: [BoxShadow(color: Color(0xB8070F22), blurRadius: 28)],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final [first, ...rest] = l10n.appTitle.split(' ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: _backing,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: first,
                    children: [
                      TextSpan(
                        text: ' ${rest.join(' ')}',
                        style: const TextStyle(color: AppColors.accent),
                      ),
                    ],
                  ),
                  style: text.headlineLarge?.copyWith(
                    // Android's built-in serif typeface.
                    fontFamily: 'serif',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(l10n.tagline, style: text.bodyLarge),
              ],
            ),
          ),
        ),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: AppColors.glass,
            foregroundColor: AppColors.textPrimary,
          ),
          onPressed: () => context.push('/settings'),
          tooltip: l10n.settingsTitle,
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }
}
