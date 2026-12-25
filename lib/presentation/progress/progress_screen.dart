import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/progress_providers.dart';
import '../../domain/achievements.dart';
import '../../domain/journey.dart';
import '../../domain/progress.dart';
import '../../domain/scoring.dart';
import '../../l10n/app_localizations.dart';
import '../medals/medals.dart';
import '../theme/app_art.dart';
import '../theme/app_colors.dart';
import '../widgets/artwork.dart';
import '../widgets/content_view.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/headings.dart';
import '../widgets/page_body.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.textMuted);
    return GradientScaffold(
      child: JourneyView(
        builder: (context, content, journey) => PageBody(
          children: [
            ScreenHeading(l10n.progressTitle),
            const SizedBox(height: 16),
            _RankCard(journey),
            const SizedBox(height: 24),
            SectionHeading(l10n.medalsTitle),
            const SizedBox(height: 4),
            const _MedalCount(),
            const SizedBox(height: 8),
            const Card(
              // Lets screen readers read the medals one by one.
              semanticContainer: false,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: MedalCollection(),
              ),
            ),
            const SizedBox(height: 24),
            SectionHeading(l10n.progressSkills),
            const SizedBox(height: 4),
            const _Skills(),
            const SizedBox(height: 14),
            Text(l10n.progressDisclaimer, style: muted),
          ],
        ),
      ),
    );
  }
}

String _rankName(AppLocalizations l10n, Rank rank) => switch (rank) {
  Rank.observer => l10n.rankObserver,
  Rank.clueFinder => l10n.rankClueFinder,
  Rank.contextDetective => l10n.rankContextDetective,
  Rank.conversationExplorer => l10n.rankConversationExplorer,
  Rank.masterObserver => l10n.rankMasterObserver,
};

String _skillName(AppLocalizations l10n, Skill skill) => switch (skill) {
  Skill.observation => l10n.skillObservation,
  Skill.uncertainty => l10n.skillUncertainty,
  Skill.context => l10n.skillContext,
  Skill.response => l10n.skillResponse,
};

class _RankCard extends StatelessWidget {
  const _RankCard(this.journey);

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final next = journey.nextRank;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Large text moves the rank below the portrait.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent,
                  ),
                  child: const ClipOval(child: Artwork(AppArt.avatar)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_rankName(l10n, journey.rank), style: text.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      l10n.progressXp(journey.xp),
                      style: text.titleMedium?.copyWith(
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            _Bar(journey.rankProgress),
            const SizedBox(height: 10),
            Text(
              next == null
                  ? l10n.progressTopRank
                  : l10n.progressNextRank(
                      next.xp - journey.xp,
                      _rankName(l10n, next),
                    ),
              style: text.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.progressCases(journey.completedCount, journey.cases.length),
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _MedalCount extends ConsumerWidget {
  const _MedalCount();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Text(
    AppLocalizations.of(context).medalsCount(
      ref.watch(achievementsProvider).length,
      Achievement.values.length,
    ),
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.textMuted),
  );
}

class _Skills extends ConsumerWidget {
  const _Skills();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skills = ref.watch(skillStatusProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          skills.isEmpty ? l10n.progressSkillsEmpty : l10n.progressSkillsHint,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        for (final status in skills) _SkillCard(status),
      ],
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard(this.status);

  final SkillStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dueAt = status.reviewDueAt;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Large text moves the percentage below the name.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(_skillName(l10n, status.skill), style: text.titleMedium),
                Text(
                  l10n.percent((status.mastery * 100).round()),
                  style: text.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _Bar(status.mastery),
            if (dueAt != null) ...[
              const SizedBox(height: 10),
              Text(
                dueAt.isAfter(DateTime.now())
                    ? l10n.reviewOn(dueAt)
                    : l10n.reviewDue,
                style: text.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Decorative: the text next to it gives the same value.
class _Bar extends StatelessWidget {
  const _Bar(this.value);

  final double value;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: value,
      minHeight: 8,
      borderRadius: BorderRadius.circular(4),
      color: AppColors.accent,
      backgroundColor: AppColors.outline.withValues(alpha: 0.35),
    ),
  );
}
