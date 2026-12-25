import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/case_session_controller.dart';
import '../../application/content_providers.dart';
import '../../application/progress_providers.dart';
import '../../domain/case_session.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_art.dart';
import '../theme/app_colors.dart';
import '../widgets/artwork.dart';
import '../widgets/content_view.dart';
import '../widgets/glass_panel.dart';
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
  Widget build(BuildContext context) => ContentView(
    builder: (context, content) => content.caseById(caseId) == null
        ? GradientScaffold(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(AppLocalizations.of(context).contentError),
            ),
          )
        : _CaseRunner(caseId: caseId, content: content),
  );
}

class _CaseRunner extends ConsumerStatefulWidget {
  const _CaseRunner({required this.caseId, required this.content});

  final String caseId;
  final GameContent content;

  @override
  ConsumerState<_CaseRunner> createState() => _CaseRunnerState();
}

class _CaseRunnerState extends ConsumerState<_CaseRunner> {
  /// The moment being shown, whose picture fills the background.
  int _beat = 0;

  String get caseId => widget.caseId;
  GameContent get content => widget.content;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(caseSessionProvider(caseId));
    final controller = ref.read(caseSessionProvider(caseId).notifier);
    final gameCase = session.gameCase;
    String pictureOf(int beat) => content.pathOf(gameCase.beats[beat].asset);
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
      child: GradientScaffold(
        background: switch (session.phase) {
          CasePhase.idle || CasePhase.briefing => _ScenePicture(pictureOf(0)),
          CasePhase.observing => _ScenePicture(pictureOf(_beat)),
          CasePhase.selectingClues ||
          CasePhase.interpreting ||
          CasePhase.responding => _DimmedPicture(
            AppArt.place(gameCase.location),
          ),
          CasePhase.feedback ||
          CasePhase.complete => const _DimmedPicture(AppArt.debrief),
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 4),
              child: Row(
                children: [
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.glass,
                      foregroundColor: AppColors.textPrimary,
                    ),
                    onPressed: () => Navigator.maybePop(context),
                    tooltip: AppLocalizations.of(context).back,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: GlassPanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: CaseLabel(
                        number: content.numberOf(gameCase),
                        location: gameCase.location,
                      ),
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
                    update: controller.update,
                  ),
                  CasePhase.observing => ScenePlayer(
                    beats: gameCase.beats,
                    pictures: [
                      for (var i = 0; i < gameCase.beats.length; i++)
                        pictureOf(i),
                    ],
                    onMoment: (index) => setState(() => _beat = index),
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

/// A story picture at the top of the screen, dissolving into the background.
class _ScenePicture extends StatelessWidget {
  const _ScenePicture(this.path);

  final String path;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        // Tall screens crop the sides a little, to leave no gap below.
        height: max(
          constraints.maxWidth / sceneAspectRatio,
          constraints.maxHeight * 0.66,
        ),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0, 0.82, 1],
          ).createShader(bounds),
          child: ArtworkTransition(path),
        ),
      ),
    ),
  );
}

/// A picture that only sets the mood, dark enough for text on top.
class _DimmedPicture extends StatelessWidget {
  const _DimmedPicture(this.path);

  final String path;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Artwork(path),
      const ColoredBox(color: AppColors.glass),
    ],
  );
}
