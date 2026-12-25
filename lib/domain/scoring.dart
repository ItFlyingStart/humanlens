import 'dart:math';

import 'game_case.dart';

/// Rubric version implemented by [scoreCase]. Cases must declare it.
const supportedRubricVersion = 1;

const observationPoints = 40;
const uncertaintyPoints = 25;
const contextPoints = 20;
const responsePoints = 15;

/// One skill per scored dimension.
enum Skill {
  observation(observationPoints),
  uncertainty(uncertaintyPoints),
  context(contextPoints),
  response(responsePoints);

  const Skill(this.maximum);

  final int maximum;
}

/// The most points a case can earn.
const maximumPoints =
    observationPoints + uncertaintyPoints + contextPoints + responsePoints;

class CaseScore {
  const CaseScore({
    required this.observation,
    required this.uncertainty,
    required this.context,
    required this.response,
  });

  final int observation;
  final int uncertainty;
  final int context;
  final int response;

  int get total => observation + uncertainty + context + response;

  /// Share of the points for [skill], from 0 to 1.
  double shareOf(Skill skill) =>
      switch (skill) {
        Skill.observation => observation,
        Skill.uncertainty => uncertainty,
        Skill.context => context,
        Skill.response => response,
      } /
      skill.maximum;
}

CaseScore scoreCase(
  GameCase gameCase, {
  required Set<String> observationIds,
  required Set<String> interpretationIds,
  required String contextId,
  required String responseId,
}) {
  return CaseScore(
    observation: _points(
      _observationShare(gameCase.observations, observationIds),
      observationPoints,
    ),
    uncertainty: _points(
      _uncertaintyShare(gameCase.interpretations, interpretationIds),
      uncertaintyPoints,
    ),
    context: _points(
      _credit(gameCase.contextQuestions, contextId),
      contextPoints,
    ),
    response: _points(_credit(gameCase.responses, responseId), responsePoints),
  );
}

/// Observed picks minus other picks, as a share of all observed clues.
double _observationShare(List<ObservationOption> options, Set<String> picked) {
  var available = 0;
  var balance = 0;
  for (final option in options) {
    final isObserved = option.kind == ObservationKind.observed;
    if (isObserved) available++;
    if (picked.contains(option.id)) balance += isObserved ? 1 : -1;
  }
  return max(0, balance) / available;
}

/// Two open-minded picks earn everything; each overclaim costs half.
double _uncertaintyShare(
  List<InterpretationOption> options,
  Set<String> picked,
) {
  var open = 0;
  var overclaims = 0;
  for (final option in options.where((o) => picked.contains(o.id))) {
    if (option.kind == InterpretationKind.overclaim) {
      overclaims++;
    } else {
      open++;
    }
  }
  return max(0, min(1, open / 2) - 0.5 * overclaims);
}

double _credit(List<CreditOption> options, String id) =>
    options.singleWhere((option) => option.id == id).credit;

/// Rounds half up; shares are never negative.
int _points(double share, int maximum) => (share * maximum).round();
