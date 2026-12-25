import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/game_case.dart';
import 'package:humanlens/domain/journey.dart';

import '../fixtures.dart';

void main() {
  final cases = bundledCases();
  Journey journey([Map<String, int> best = const {}]) =>
      Journey(cases: cases, bestScores: best);

  test('starts with only the café open', () {
    final start = journey();
    expect(start.locations, CaseLocation.values);
    expect(start.locations.where(start.isUnlocked), [CaseLocation.cafe]);
    expect(start.suggestedCase!.id, 'case_001');
    expect((start.xp, start.rank), (0, Rank.observer));
  });

  test('one completed case opens the next location, whatever the score', () {
    final afterCafe = journey({'case_001': 0});
    expect(afterCafe.isUnlocked(CaseLocation.office), isTrue);
    expect(afterCafe.isUnlocked(CaseLocation.park), isFalse);
    final afterOffice = journey({'case_001': 0, 'case_004': 0});
    expect(afterOffice.isUnlocked(CaseLocation.park), isTrue);
  });

  test('a location with a completed case stays open', () {
    expect(journey({'case_003': 50}).isUnlocked(CaseLocation.park), isTrue);
  });

  test('suggestions lead through every case in order', () {
    final best = <String, int>{};
    final order = <String>[];
    while (journey(best).nextNewCase != null) {
      final id = journey(best).nextNewCase!.id;
      order.add(id);
      best[id] = 100;
    }
    expect(order, cases.map((c) => c.id));
  });

  test('suggests the lowest result once everything is completed', () {
    final best = {for (final c in cases) c.id: 90, 'case_004': 40};
    expect(journey(best).nextNewCase, isNull);
    expect(journey(best).suggestedCase!.id, 'case_004');
  });

  test('XP adds up best results and sets the rank', () {
    Journey withXp(int first, int second) =>
        journey({'case_001': first, 'case_002': second});
    expect(withXp(60, 39).rank, Rank.observer);
    expect(withXp(60, 40).rank, Rank.clueFinder);
    expect(withXp(100, 50).rankProgress, 0.5);
    final top = journey({for (final c in cases) c.id: 100});
    expect((top.xp, top.rank, top.nextRank), (600, Rank.masterObserver, null));
    expect(top.rankProgress, 1);
  });

  test('without cases there is nothing to suggest', () {
    const empty = Journey(cases: [], bestScores: {});
    expect(empty.suggestedCase, isNull);
    expect(empty.locations, isEmpty);
  });
}
