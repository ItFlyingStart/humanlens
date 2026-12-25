import 'game_case.dart';
import 'progress.dart';
import 'scoring.dart';

enum CasePhase {
  idle,
  briefing,
  observing,
  selectingClues,
  interpreting,
  responding,
  feedback,
  complete,
}

/// One attempt at a case.
///
/// Immutable: every action returns the next session. An action that does not
/// apply to the current phase returns the same instance, so late or repeated
/// taps have no effect.
class CaseSession {
  /// Creates an idle attempt. [attemptId] identifies it when it is stored.
  const CaseSession({required this.gameCase, required this.attemptId})
    : phase = CasePhase.idle,
      observationIds = const {},
      interpretationIds = const {},
      contextId = null,
      responseId = null,
      score = null,
      _replayFrom = null;

  const CaseSession._({
    required this.gameCase,
    required this.attemptId,
    required this.phase,
    required this.observationIds,
    required this.interpretationIds,
    required this.contextId,
    required this.responseId,
    required this.score,
    required this._replayFrom,
  });

  final GameCase gameCase;
  final String attemptId;
  final CasePhase phase;
  final Set<String> observationIds;
  final Set<String> interpretationIds;
  final String? contextId;
  final String? responseId;

  /// Set once, on submission.
  final CaseScore? score;

  /// The phase to return to after a replay; null when watching the first time.
  final CasePhase? _replayFrom;

  bool get isReplaying => _replayFrom != null;

  bool get isSubmitted => score != null;

  bool get hasSelections =>
      observationIds.isNotEmpty ||
      interpretationIds.isNotEmpty ||
      contextId != null ||
      responseId != null;

  /// Whether the player has made the choices the current phase needs.
  bool get canContinue => switch (phase) {
    CasePhase.selectingClues => observationIds.isNotEmpty,
    CasePhase.interpreting => interpretationIds.isNotEmpty && contextId != null,
    CasePhase.responding => responseId != null,
    _ => true,
  };

  CaseSession begin() =>
      phase == CasePhase.idle ? _with(phase: CasePhase.briefing) : this;

  CaseSession watchScene() =>
      phase == CasePhase.briefing ? _with(phase: CasePhase.observing) : this;

  /// Ends the scene, returning to where a replay was opened from.
  CaseSession finishScene() => phase == CasePhase.observing
      ? _with(phase: _replayFrom ?? CasePhase.selectingClues)
      : this;

  /// Shows the scene again without losing any choices.
  CaseSession replay() => switch (phase) {
    CasePhase.selectingClues ||
    CasePhase.interpreting ||
    CasePhase.responding => _with(
      phase: CasePhase.observing,
      replayFrom: phase,
    ),
    _ => this,
  };

  CaseSession toggleObservation(String id) =>
      phase == CasePhase.selectingClues && _has(gameCase.observations, id)
      ? _with(observationIds: _toggled(observationIds, id))
      : this;

  CaseSession toggleInterpretation(String id) =>
      phase == CasePhase.interpreting && _has(gameCase.interpretations, id)
      ? _with(interpretationIds: _toggled(interpretationIds, id))
      : this;

  CaseSession chooseContext(String id) =>
      phase == CasePhase.interpreting && _has(gameCase.contextQuestions, id)
      ? _with(contextId: id)
      : this;

  CaseSession chooseResponse(String id) =>
      phase == CasePhase.responding && _has(gameCase.responses, id)
      ? _with(responseId: id)
      : this;

  CaseSession confirmClues() => phase == CasePhase.selectingClues && canContinue
      ? _with(phase: CasePhase.interpreting)
      : this;

  CaseSession confirmInterpretation() =>
      phase == CasePhase.interpreting && canContinue
      ? _with(phase: CasePhase.responding)
      : this;

  /// Scores the attempt. Only the first call has an effect.
  CaseSession submit() {
    if (phase != CasePhase.responding || !canContinue) return this;
    return _with(
      phase: CasePhase.feedback,
      score: scoreCase(
        gameCase,
        observationIds: observationIds,
        interpretationIds: interpretationIds,
        contextId: contextId!,
        responseId: responseId!,
      ),
    );
  }

  CaseSession finish() =>
      phase == CasePhase.feedback ? _with(phase: CasePhase.complete) : this;

  /// The attempt to store. Only call this after submission.
  CompletedAttempt completedAt(DateTime time) => CompletedAttempt(
    id: attemptId,
    caseId: gameCase.id,
    contentVersion: gameCase.version,
    rubricVersion: gameCase.rubricVersion,
    completedAt: time,
    score: score!,
    observationIds: observationIds,
    interpretationIds: interpretationIds,
    contextId: contextId!,
    responseId: responseId!,
  );

  /// One step back, or null when going back means leaving the case.
  CaseSession? back() => switch (phase) {
    CasePhase.observing when isReplaying => finishScene(),
    CasePhase.interpreting => _with(phase: CasePhase.selectingClues),
    CasePhase.responding => _with(phase: CasePhase.interpreting),
    _ => null,
  };

  // replayFrom is dropped unless passed: it only matters while observing.
  CaseSession _with({
    CasePhase? phase,
    Set<String>? observationIds,
    Set<String>? interpretationIds,
    String? contextId,
    String? responseId,
    CaseScore? score,
    CasePhase? replayFrom,
  }) => CaseSession._(
    gameCase: gameCase,
    attemptId: attemptId,
    phase: phase ?? this.phase,
    observationIds: observationIds ?? this.observationIds,
    interpretationIds: interpretationIds ?? this.interpretationIds,
    contextId: contextId ?? this.contextId,
    responseId: responseId ?? this.responseId,
    score: score ?? this.score,
    replayFrom: replayFrom,
  );

  static bool _has(List<CaseOption> options, String id) =>
      options.any((option) => option.id == id);

  static Set<String> _toggled(Set<String> ids, String id) => Set.unmodifiable(
    ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id},
  );
}
