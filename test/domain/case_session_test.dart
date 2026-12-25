import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/case_session.dart';

import '../fixtures.dart';

void main() {
  final idle = CaseSession(gameCase: cafeCase(), attemptId: 'a1');
  final selecting = idle.begin().watchScene().finishScene();
  final interpreting = selecting.toggleObservation('o1').confirmClues();
  final responding = interpreting
      .toggleInterpretation('i1')
      .chooseContext('q2')
      .confirmInterpretation();

  test('runs through every phase in order', () {
    expect(idle.phase, CasePhase.idle);
    expect(idle.begin().phase, CasePhase.briefing);
    expect(idle.begin().watchScene().phase, CasePhase.observing);
    expect(selecting.phase, CasePhase.selectingClues);
    expect(interpreting.phase, CasePhase.interpreting);
    expect(responding.phase, CasePhase.responding);
    final submitted = responding.chooseResponse('r3').submit();
    expect(submitted.phase, CasePhase.feedback);
    expect(submitted.finish().phase, CasePhase.complete);
  });

  test('a second submission changes nothing', () {
    final submitted = responding.chooseResponse('r3').submit();
    expect(submitted.submit(), same(submitted));
    expect(submitted.finish().submit().score, same(submitted.score));
    expect(submitted.attemptId, 'a1');
  });

  test('choices are locked after submission', () {
    final submitted = responding.chooseResponse('r3').submit();
    expect(submitted.chooseResponse('r1'), same(submitted));
    expect(submitted.toggleObservation('o2'), same(submitted));
    expect(submitted.replay(), same(submitted));
    expect(submitted.back(), isNull);
  });

  test('each phase needs a choice before continuing', () {
    expect(selecting.confirmClues(), same(selecting));
    expect(interpreting.confirmInterpretation(), same(interpreting));
    final onlyExplanation = interpreting.toggleInterpretation('i1');
    expect(onlyExplanation.confirmInterpretation(), same(onlyExplanation));
    expect(responding.submit(), same(responding));
  });

  test('replay keeps choices and returns to where it was opened', () {
    for (final session in [
      selecting.toggleObservation('o3'),
      interpreting.toggleInterpretation('i4'),
      responding.chooseResponse('r2'),
    ]) {
      final replaying = session.replay();
      expect(replaying.phase, CasePhase.observing);
      expect(replaying.isReplaying, isTrue);
      for (final returned in [replaying.finishScene(), replaying.back()!]) {
        expect(returned.phase, session.phase);
        expect(returned.isReplaying, isFalse);
        expect(returned.observationIds, session.observationIds);
        expect(returned.interpretationIds, session.interpretationIds);
        expect(returned.contextId, session.contextId);
        expect(returned.responseId, session.responseId);
      }
    }
  });

  test('back keeps choices and leaves from the first steps', () {
    expect(responding.back()!.phase, CasePhase.interpreting);
    expect(responding.back()!.contextId, 'q2');
    expect(interpreting.back()!.phase, CasePhase.selectingClues);
    expect(selecting.back(), isNull);
    expect(idle.begin().back(), isNull);
  });

  test('toggling twice removes a choice; unknown options are ignored', () {
    final once = selecting.toggleObservation('o1');
    expect(once.observationIds, {'o1'});
    expect(once.toggleObservation('o1').observationIds, isEmpty);
    expect(selecting.toggleObservation('i1'), same(selecting));
  });
}
