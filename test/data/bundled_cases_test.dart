import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/game_case.dart';
import 'package:humanlens/domain/scoring.dart';

import '../fixtures.dart';

void main() {
  test('there are six cases, two in each location', () {
    final cases = bundledCases();
    expect(cases, hasLength(6));
    for (final location in CaseLocation.values) {
      expect(cases.where((c) => c.location == location), hasLength(2));
    }
  });

  for (final gameCase in bundledCases()) {
    group(gameCase.id, () {
      Set<String> recommended(List<CaseOption> options) => {
        for (final option in options)
          if (option.isRecommended) option.id,
      };

      test('good answers earn 100 points', () {
        final score = scoreCase(
          gameCase,
          observationIds: recommended(gameCase.observations),
          interpretationIds: recommended(gameCase.interpretations),
          contextId: recommended(gameCase.contextQuestions).first,
          responseId: recommended(gameCase.responses).first,
        );
        expect(score.total, 100);
      });

      test('offers real alternatives', () {
        expect(
          gameCase.observations.map((o) => o.kind).toSet(),
          ObservationKind.values.toSet(),
        );
        expect(
          gameCase.interpretations.map((o) => o.kind).toSet(),
          InterpretationKind.values.toSet(),
        );
        for (final options in [gameCase.contextQuestions, gameCase.responses]) {
          expect(options.map((o) => o.credit).toSet(), containsAll([0, 1]));
        }
      });
    });
  }
}
