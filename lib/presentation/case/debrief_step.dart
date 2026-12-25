import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/progress_providers.dart';
import '../../domain/case_session.dart';
import '../../domain/game_case.dart';
import '../../domain/scoring.dart';
import '../../l10n/app_localizations.dart';
import '../medals/medals.dart';
import '../theme/app_colors.dart';
import '../widgets/headings.dart';
import '../widgets/localized.dart';
import 'case_step.dart';

/// Explains what happened and gives feedback first; points come last.
class DebriefStep extends StatelessWidget {
  const DebriefStep({
    super.key,
    required this.session,
    required this.onPlayAgain,
    required this.onFinish,
    this.onNextCase,
  });

  final CaseSession session;
  final VoidCallback onPlayAgain;
  final VoidCallback onFinish;

  /// Opens the next new case; null when there is none.
  final VoidCallback? onNextCase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gameCase = session.gameCase;
    final body = Theme.of(context).textTheme.bodyLarge;

    return CaseStep(
      title: l10n.debriefTitle,
      action: FilledButton(
        onPressed: onNextCase ?? onFinish,
        child: Text(onNextCase == null ? l10n.finishButton : l10n.nextCase),
      ),
      children: [
        const SizedBox(height: 16),
        const _SaveProblem(),
        const _NewMedals(),
        _Section(l10n.debriefReveal, [
          Text(context.tr(gameCase.reveal), style: body),
        ]),
        _Section(l10n.debriefLearning, [
          Text(context.tr(gameCase.learningPoint), style: body),
        ]),
        _FeedbackSection(
          title: l10n.debriefObservations,
          options: gameCase.observations,
          chosen: session.observationIds,
        ),
        _FeedbackSection(
          title: l10n.debriefInterpretations,
          options: gameCase.interpretations,
          chosen: session.interpretationIds,
        ),
        _FeedbackSection(
          title: l10n.debriefContext,
          options: gameCase.contextQuestions,
          chosen: {?session.contextId},
        ),
        _FeedbackSection(
          title: l10n.debriefResponse,
          options: gameCase.responses,
          chosen: {?session.responseId},
        ),
        _PointsSection(session.score!),
        OutlinedButton(onPressed: onPlayAgain, child: Text(l10n.playAgain)),
        if (onNextCase != null) ...[
          const SizedBox(height: 10),
          OutlinedButton(onPressed: onFinish, child: Text(l10n.finishButton)),
        ],
      ],
    );
  }
}

/// Only visible when the result could not be stored.
class _SaveProblem extends ConsumerWidget {
  const _SaveProblem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(attemptSaverProvider).hasError) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return _Section(l10n.saveFailedTitle, [
      Text(l10n.saveFailedBody),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: ref.read(attemptSaverProvider.notifier).retry,
        child: Text(l10n.saveRetry),
      ),
    ]);
  }
}

class _NewMedals extends ConsumerWidget {
  const _NewMedals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medals = ref.watch(attemptSaverProvider).value ?? const {};
    return medals.isEmpty ? const SizedBox.shrink() : NewMedals(medals);
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    // Lets screen readers read the heading and each item in order.
    semanticContainer: false,
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(title),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    ),
  );
}

/// Feedback on the chosen options, then on good options that were not chosen.
class _FeedbackSection extends StatelessWidget {
  const _FeedbackSection({
    required this.title,
    required this.options,
    required this.chosen,
  });

  final String title;
  final List<CaseOption> options;
  final Set<String> chosen;

  @override
  Widget build(BuildContext context) {
    final missed = options
        .where((o) => o.isRecommended && !chosen.contains(o.id))
        .toList();
    return _Section(title, [
      for (final option in options)
        if (chosen.contains(option.id)) _Feedback(option),
      if (missed.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(
            AppLocalizations.of(context).debriefAlso,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
        ),
        for (final option in missed) _Feedback(option),
      ],
    ]);
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback(this.option);

  final CaseOption option;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr(option.text),
              style: text.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(context.tr(option.feedback), style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _PointsSection extends StatelessWidget {
  const _PointsSection(this.score);

  final CaseScore score;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Section(l10n.debriefPoints, [
      _row(
        context,
        l10n.skillObservation,
        score.observation,
        observationPoints,
      ),
      _row(
        context,
        l10n.skillUncertainty,
        score.uncertainty,
        uncertaintyPoints,
      ),
      _row(context, l10n.skillContext, score.context, contextPoints),
      _row(context, l10n.skillResponse, score.response, responsePoints),
      const Divider(color: AppColors.outline),
      _row(context, l10n.pointsTotal, score.total, maximumPoints, bold: true),
    ]);
  }

  Widget _row(
    BuildContext context,
    String label,
    int points,
    int maximum, {
    bool bold = false,
  }) {
    final style = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(fontWeight: bold ? FontWeight.bold : null);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        // Large text moves the points below the label.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(label, style: style),
            Text(
              AppLocalizations.of(context).pointsOf(points, maximum),
              style: style,
            ),
          ],
        ),
      ),
    );
  }
}
