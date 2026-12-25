import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/case_session_controller.dart';
import '../../application/content_providers.dart';
import '../../application/progress_providers.dart';
import '../../domain/case_session.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/content_view.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/headings.dart';
import 'debrief_step.dart';
import 'question_steps.dart';
import 'scene_player.dart';

/// Plays one case from briefing to debrief.
class CaseScreen extends StatelessWidget {
  const CaseScreen({super.key, required this.caseId});

  final String caseId;

  @override
  Widget build(BuildContext context) => GradientScaffold(
    child: ContentView(
      builder: (context, content) => content.caseById(caseId) == null
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: Text(AppLocalizations.of(context).contentError),
            )
          : _CaseRunner(caseId: caseId, content: content),
    ),
  );
}

class _CaseRunner extends ConsumerWidget {
  const _CaseRunner({required this.caseId, required this.content});

  final String caseId;
  final GameContent content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(caseSessionProvider(caseId));
    final controller = ref.read(caseSessionProvider(caseId).notifier);
    final gameCase = session.gameCase;
    final assetPath = content.assetPathOf(gameCase);
    final nextCase = ref.watch(journeyProvider).value?.nextNewCase;

    return PopScope(
      canPop:
          session.isSubmitted ||
          (session.back() == null && !session.hasSelections),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (session.back() == null) {
          unawaited(_confirmLeaving(context));
        } else {
          controller.update((s) => s.back() ?? s);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.maybePop(context),
                  tooltip: AppLocalizations.of(context).back,
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: CaseLabel(
                    number: content.numberOf(gameCase),
                    location: gameCase.location,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            // Keyed so that every step starts scrolled to the top.
            child: KeyedSubtree(
              key: ValueKey(session.phase),
              child: switch (session.phase) {
                CasePhase.idle || CasePhase.briefing => BriefingStep(
                  session: session,
                  assetPath: assetPath,
                  update: controller.update,
                ),
                CasePhase.observing => ScenePlayer(
                  beats: gameCase.beats,
                  assetPath: assetPath,
                  isReplay: session.isReplaying,
                  onDone: () => controller.update((s) => s.finishScene()),
                ),
                CasePhase.selectingClues => ObservationStep(
                  session: session,
                  update: controller.update,
                ),
                CasePhase.interpreting => InterpretationStep(
                  session: session,
                  update: controller.update,
                ),
                CasePhase.responding => ResponseStep(
                  session: session,
                  update: controller.update,
                ),
                CasePhase.feedback || CasePhase.complete => DebriefStep(
                  session: session,
                  onPlayAgain: controller.restart,
                  onFinish: () {
                    controller.update((s) => s.finish());
                    Navigator.pop(context);
                  },
                  // Until the result is stored, this case is still the next.
                  onNextCase: nextCase == null || nextCase.id == caseId
                      ? null
                      : () => context.pushReplacement('/case/${nextCase.id}'),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLeaving(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.leaveTitle),
        content: Text(l10n.leaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.leaveConfirm),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.leaveStay),
          ),
        ],
      ),
    );
    if (leave ?? false) navigator.pop();
  }
}
