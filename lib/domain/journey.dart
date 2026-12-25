import 'dart:math';

import 'game_case.dart';

/// Ranks in ascending order, with the XP each one needs.
///
/// Initial values for six cases of at most 100 XP; tune when cases are added.
enum Rank {
  observer(0),
  clueFinder(100),
  contextDetective(200),
  conversationExplorer(350),
  masterObserver(500);

  const Rank(this.xp);

  final int xp;
}

/// What the player has completed, and what that opens up.
class Journey {
  const Journey({required this.cases, required this.bestScores});

  final List<GameCase> cases;

  /// Best total per completed case ID.
  final Map<String, int> bestScores;

  bool isCompleted(GameCase gameCase) => bestScores.containsKey(gameCase.id);

  /// Locations that have cases, in the order they open.
  List<CaseLocation> get locations => [
    for (final location in CaseLocation.values)
      if (casesIn(location).isNotEmpty) location,
  ];

  List<GameCase> casesIn(CaseLocation location) =>
      cases.where((gameCase) => gameCase.location == location).toList();

  int completedIn(CaseLocation location) =>
      casesIn(location).where(isCompleted).length;

  int get completedCount => cases.where(isCompleted).length;

  /// Where a case must be completed to open [location]; null if always open.
  CaseLocation? requirementFor(CaseLocation location) {
    final index = locations.indexOf(location);
    return index > 0 ? locations[index - 1] : null;
  }

  /// One completed case in the previous location opens the next. A location
  /// with a completed case stays open, even if the content changes.
  bool isUnlocked(CaseLocation location) {
    final requirement = requirementFor(location);
    return requirement == null ||
        completedIn(requirement) > 0 ||
        completedIn(location) > 0;
  }

  /// The first open case not completed yet, or null when all are completed.
  GameCase? get nextNewCase =>
      cases.where((c) => isUnlocked(c.location) && !isCompleted(c)).firstOrNull;

  /// The case to offer: a new one, or else the one with the most to gain.
  GameCase? get suggestedCase {
    if (nextNewCase case final next?) return next;
    if (cases.isEmpty) return null;
    return cases.reduce(
      (a, b) => bestScores[b.id]! < bestScores[a.id]! ? b : a,
    );
  }

  /// The sum of the best result of every case, so replaying never costs XP.
  int get xp => cases.fold(0, (sum, c) => sum + (bestScores[c.id] ?? 0));

  Rank get rank => Rank.values.lastWhere((rank) => xp >= rank.xp);

  Rank? get nextRank => Rank.values.where((rank) => rank.xp > xp).firstOrNull;

  /// Progress from the current rank to the next, from 0 to 1.
  double get rankProgress {
    final next = nextRank;
    if (next == null) return 1;
    return max(0, xp - rank.xp) / (next.xp - rank.xp);
  }
}
