import 'package:material_ui/material_ui.dart';

import '../../domain/case_session.dart';
import '../../domain/game_case.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/choice_tile.dart';
import '../widgets/headings.dart';
import '../widgets/localized.dart';
import '../widgets/scene_image.dart';
import 'case_step.dart';

/// Applies an action to the current session.
typedef SessionUpdate = void Function(CaseSession Function(CaseSession) action);

class BriefingStep extends StatelessWidget {
  const BriefingStep({
    super.key,
    required this.session,
    required this.assetPath,
    required this.update,
  });

  final CaseSession session;
  final String assetPath;
  final SessionUpdate update;

  @override
  Widget build(BuildContext context) => CaseStep(
    title: context.tr(session.gameCase.title),
    action: FilledButton(
      onPressed: () => update((s) => s.watchScene()),
      child: Text(AppLocalizations.of(context).briefingWatch),
    ),
    children: [
      const SizedBox(height: 16),
      SceneImage(assetPath),
      const SizedBox(height: 16),
      Text(
        context.tr(session.gameCase.briefing),
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ],
  );
}

class ObservationStep extends StatelessWidget {
  const ObservationStep({
    super.key,
    required this.session,
    required this.update,
  });

  final CaseSession session;
  final SessionUpdate update;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CaseStep(
      title: l10n.observeTitle,
      action: _ContinueButton(
        session: session,
        label: l10n.continueButton,
        onPressed: () => update((s) => s.confirmClues()),
      ),
      children: [
        _Hint(l10n.observeHint),
        _Choices(
          options: session.gameCase.observations,
          selected: session.observationIds,
          onTap: (id) => update((s) => s.toggleObservation(id)),
        ),
        _ReplayButton(update),
      ],
    );
  }
}

class InterpretationStep extends StatelessWidget {
  const InterpretationStep({
    super.key,
    required this.session,
    required this.update,
  });

  final CaseSession session;
  final SessionUpdate update;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CaseStep(
      title: l10n.interpretTitle,
      action: _ContinueButton(
        session: session,
        label: l10n.continueButton,
        onPressed: () => update((s) => s.confirmInterpretation()),
      ),
      children: [
        const SizedBox(height: 16),
        SectionHeading(l10n.interpretQuestion),
        _Hint(l10n.interpretHint),
        _Choices(
          options: session.gameCase.interpretations,
          selected: session.interpretationIds,
          onTap: (id) => update((s) => s.toggleInterpretation(id)),
        ),
        const SizedBox(height: 16),
        SectionHeading(l10n.contextQuestion),
        _Hint(l10n.chooseOneHint),
        _Choices(
          options: session.gameCase.contextQuestions,
          selected: {?session.contextId},
          singleChoice: true,
          onTap: (id) => update((s) => s.chooseContext(id)),
        ),
        _ReplayButton(update),
      ],
    );
  }
}

class ResponseStep extends StatelessWidget {
  const ResponseStep({super.key, required this.session, required this.update});

  final CaseSession session;
  final SessionUpdate update;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CaseStep(
      title: l10n.respondTitle,
      action: _ContinueButton(
        session: session,
        label: l10n.submitButton,
        onPressed: () => update((s) => s.submit()),
      ),
      children: [
        _Hint(l10n.respondHint),
        _Choices(
          options: session.gameCase.responses,
          selected: {?session.responseId},
          singleChoice: true,
          onTap: (id) => update((s) => s.chooseResponse(id)),
        ),
        _ReplayButton(update),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 12),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: AppColors.textMuted),
    ),
  );
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.options,
    required this.selected,
    required this.onTap,
    this.singleChoice = false,
  });

  final List<CaseOption> options;
  final Set<String> selected;
  final bool singleChoice;
  final void Function(String id) onTap;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final option in options)
        ChoiceTile(
          text: context.tr(option.text),
          selected: selected.contains(option.id),
          singleChoice: singleChoice,
          onTap: () => onTap(option.id),
        ),
    ],
  );
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({
    required this.session,
    required this.label,
    required this.onPressed,
  });

  final CaseSession session;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: session.canContinue ? onPressed : null,
    child: Text(label),
  );
}

class _ReplayButton extends StatelessWidget {
  const _ReplayButton(this.update);

  final SessionUpdate update;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: OutlinedButton.icon(
      onPressed: () => update((s) => s.replay()),
      icon: const Icon(Icons.replay),
      label: Text(AppLocalizations.of(context).sceneReplay),
    ),
  );
}
