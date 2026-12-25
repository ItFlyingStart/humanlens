import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/achievements.dart';
import 'package:humanlens/domain/journey.dart';
import 'package:humanlens/domain/scoring.dart';

import '../fixtures.dart';

void main() {
  Set<Achievement> earned(
    List<String> completed, [
    Set<Skill> perfect = const {},
  ]) => earnedAchievements(
    journey: Journey(
      cases: bundledCases(),
      bestScores: {for (final id in completed) id: 0},
    ),
    perfectSkills: perfect,
  );

  test('nothing is earned before the first case', () {
    expect(earned([]), isEmpty);
  });

  test('a location medal needs every case there', () {
    expect(earned(['case_001']), {Achievement.firstCase});
    expect(earned(['case_001', 'case_005']), {
      Achievement.firstCase,
      Achievement.cafe,
    });
  });

  test('each skill has its own medal', () {
    expect(earned([], {Skill.observation}), {Achievement.observation});
    expect(earned([], {Skill.uncertainty}), {Achievement.uncertainty});
    expect(earned([], {Skill.context}), {Achievement.context});
    expect(earned([], {Skill.response}), {Achievement.response});
  });

  test('everything is earned in the end', () {
    final all = [for (final gameCase in bundledCases()) gameCase.id];
    expect(earned(all, Skill.values.toSet()), Achievement.values.toSet());
  });

  test('no location medal without cases there', () {
    final nothing = earnedAchievements(
      journey: const Journey(cases: [], bestScores: {}),
      perfectSkills: const {},
    );
    expect(nothing, isEmpty);
  });
}
