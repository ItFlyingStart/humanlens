import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/scoring.dart';

import '../fixtures.dart';

void main() {
  final cafe = cafeCase();

  CaseScore score({
    Set<String> observations = const {'o1', 'o3'},
    Set<String> interpretations = const {'i1', 'i3'},
    String context = 'q2',
    String response = 'r3',
  }) => scoreCase(
    cafe,
    observationIds: observations,
    interpretationIds: interpretations,
    contextId: context,
    responseId: response,
  );

  test('worked example from the plan scores 73', () {
    final result = score(
      observations: {'o1', 'o3', 'o2'},
      interpretations: {'i1', 'i5'},
      response: 'r2',
    );
    expect(result.observation, 20);
    expect(result.uncertainty, 25);
    expect(result.context, 20);
    expect(result.response, 8);
    expect(result.total, 73);
  });

  test('best answers score 100', () => expect(score().total, 100));

  test('ticking every observation earns nothing', () {
    expect(score(observations: {'o1', 'o2', 'o3', 'o4'}).observation, 0);
  });

  test('observation never drops below zero', () {
    expect(score(observations: {'o2', 'o4'}).observation, 0);
  });

  test('any two open-minded picks are equally good', () {
    for (final picks in [
      {'i1', 'i3'},
      {'i3', 'i4'},
      {'i4', 'i5'},
      {'i1', 'i3', 'i4', 'i5'},
    ]) {
      expect(score(interpretations: picks).uncertainty, 25, reason: '$picks');
    }
  });

  test('one open-minded pick earns half, rounded up', () {
    expect(score(interpretations: {'i5'}).uncertainty, 13);
  });

  test('an overclaim costs half and never goes below zero', () {
    expect(score(interpretations: {'i1', 'i3', 'i2'}).uncertainty, 13);
    expect(score(interpretations: {'i1', 'i2'}).uncertainty, 0);
    expect(score(interpretations: {'i2'}).uncertainty, 0);
  });
}
