import 'game_case.dart';
import 'journey.dart';
import 'scoring.dart';

/// Medals the player can collect. Once earned, a medal is never lost.
enum Achievement {
  firstCase,
  cafe,
  office,
  park,
  observation,
  uncertainty,
  context,
  response,
  allCases,
}

/// The medals earned by [journey] and by [perfectSkills], the skills that got
/// all their points in at least one case.
Set<Achievement> earnedAchievements({
  required Journey journey,
  required Set<Skill> perfectSkills,
}) {
  bool isFinished(CaseLocation location) {
    final cases = journey.casesIn(location);
    return cases.isNotEmpty && cases.every(journey.isCompleted);
  }

  return {
    for (final achievement in Achievement.values)
      if (switch (achievement) {
        Achievement.firstCase => journey.completedCount > 0,
        Achievement.cafe => isFinished(CaseLocation.cafe),
        Achievement.office => isFinished(CaseLocation.office),
        Achievement.park => isFinished(CaseLocation.park),
        Achievement.observation => perfectSkills.contains(Skill.observation),
        Achievement.uncertainty => perfectSkills.contains(Skill.uncertainty),
        Achievement.context => perfectSkills.contains(Skill.context),
        Achievement.response => perfectSkills.contains(Skill.response),
        Achievement.allCases =>
          journey.cases.isNotEmpty && journey.cases.every(journey.isCompleted),
      })
        achievement,
  };
}
