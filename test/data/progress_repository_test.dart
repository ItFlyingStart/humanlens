import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/data/database.dart';
import 'package:humanlens/data/progress_repository.dart';
import 'package:humanlens/domain/progress.dart';
import 'package:humanlens/domain/scoring.dart';

const _perfect = CaseScore(
  observation: 40,
  uncertainty: 25,
  context: 20,
  response: 15,
);

/// The worked example from the plan: 73 points.
const _example = CaseScore(
  observation: 20,
  uncertainty: 25,
  context: 20,
  response: 8,
);

final _day = DateTime(2027, 1, 4, 12);

CompletedAttempt _attempt(
  String id, {
  String caseId = 'case_001',
  CaseScore score = _example,
  DateTime? at,
}) => CompletedAttempt(
  id: id,
  caseId: caseId,
  contentVersion: 2,
  rubricVersion: 1,
  completedAt: at ?? _day,
  score: score,
  observationIds: const {'o1', 'o3'},
  interpretationIds: const {'i1'},
  contextId: 'q2',
  responseId: 'r2',
);

void main() {
  late AppDatabase db;
  late ProgressRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = ProgressRepository(db);
  });
  tearDown(() => db.close());

  Future<Map<String, SkillProgressData>> progress() async => {
    for (final row in await db.select(db.skillProgress).get()) row.skillId: row,
  };
  Future<Map<String, Review>> reviews() async => {
    for (final row in await db.select(db.reviews).get()) row.skillId: row,
  };

  test('stores the attempt with its score and choices', () async {
    await repository.record(_attempt('a1'));
    final row = await db.select(db.attempts).getSingle();
    expect(row.id, 'a1');
    expect(row.caseId, 'case_001');
    expect((row.contentVersion, row.rubricVersion), (2, 1));
    expect(row.completedAt, _day);
    expect(row.total, 73);
    expect(
      (row.observation, row.uncertainty, row.context, row.response),
      (20, 25, 20, 8),
    );
    expect(jsonDecode(row.selections), {
      'observations': ['o1', 'o3'],
      'interpretations': ['i1'],
      'context': 'q2',
      'response': 'r2',
    });
    expect(row.isFirstAttempt, isTrue);
  });

  test('updates mastery and schedules weak skills', () async {
    await repository.record(_attempt('a1'));
    final skills = await progress();
    expect(skills.keys, unorderedEquals(Skill.values.map((s) => s.name)));
    expect(skills['observation']!.mastery, 0.5);
    expect(skills['uncertainty']!.mastery, 1);
    expect(skills['response']!.evidenceCount, 1);

    final due = await reviews();
    expect(due.keys, unorderedEquals(['observation', 'response']));
    expect(due['observation']!.dueAt, DateTime(2027, 1, 5));
  });

  test('storing the same attempt twice changes nothing', () async {
    await repository.record(_attempt('a1'));
    await repository.record(_attempt('a1', score: _perfect));
    expect((await db.select(db.attempts).getSingle()).total, 73);
    expect((await progress())['observation']!.evidenceCount, 1);
  });

  test('simultaneous saves of one attempt store it once', () async {
    final attempt = _attempt('a1');
    await Future.wait([repository.record(attempt), repository.record(attempt)]);
    expect(await db.select(db.attempts).get(), hasLength(1));
  });

  test('only first attempts count towards mastery', () async {
    await repository.record(_attempt('a1'));
    await repository.record(_attempt('a2', score: _perfect));
    final rows = await db.select(db.attempts).get();
    expect(rows.map((r) => r.isFirstAttempt), [true, false]);
    expect((await progress())['observation']!.mastery, 0.5);

    await repository.record(
      _attempt('a3', caseId: 'case_002', score: _perfect),
    );
    final observation = (await progress())['observation']!;
    expect(observation.mastery, 0.75);
    expect(observation.evidenceCount, 2);
  });

  test(
    'mastery uses the order of play, even if the clock moves back',
    () async {
      for (var i = 0; i < 6; i++) {
        await repository.record(
          _attempt(
            'a$i',
            caseId: 'case_$i',
            score: i == 0 ? _example : _perfect,
            at: _day.subtract(Duration(days: i)),
          ),
        );
      }
      final observation = (await progress())['observation']!;
      expect(observation.mastery, 1);
      expect(observation.evidenceCount, 6);
    },
  );

  test('a completed review moves on and finally disappears', () async {
    await repository.record(_attempt('a0'));
    for (final (index, days) in const [3, 7].indexed) {
      final dueAt = (await reviews())['observation']!.dueAt;
      await repository.record(_attempt('b$index', score: _perfect, at: dueAt));
      expect((await reviews())['observation']!.intervalDays, days);
    }
    final dueAt = (await reviews())['observation']!.dueAt;
    await repository.record(_attempt('c', score: _perfect, at: dueAt));
    expect(await reviews(), isEmpty);
  });

  test('a failure part-way stores nothing', () async {
    await db.customStatement('DROP TABLE reviews');
    await expectLater(repository.record(_attempt('a1')), throwsA(anything));
    expect(await db.select(db.attempts).get(), isEmpty);
    expect(await db.select(db.skillProgress).get(), isEmpty);
  });

  test('best scores keep the highest total per case', () async {
    expect(await repository.watchBestScores().first, isEmpty);
    await repository.record(_attempt('a1', score: _perfect));
    await repository.record(_attempt('a2'));
    await repository.record(_attempt('a3', caseId: 'case_002'));
    expect(await repository.watchBestScores().first, {
      'case_001': 100,
      'case_002': 73,
    });
  });

  test('progress survives closing and reopening the database', () async {
    final folder = Directory.systemTemp.createTempSync('humanlens_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/progress.sqlite');

    final before = AppDatabase(NativeDatabase(file));
    await ProgressRepository(before).record(_attempt('a1'));
    await before.close();

    final after = AppDatabase(NativeDatabase(file));
    addTearDown(after.close);
    expect(await ProgressRepository(after).watchBestScores().first, {
      'case_001': 73,
    });
    expect(await after.select(after.skillProgress).get(), hasLength(4));
    expect(await after.select(after.reviews).get(), hasLength(2));
  });

  test(
    'a skill counts as perfect once any attempt got all its points',
    () async {
      expect(await repository.readPerfectSkills(), isEmpty);
      await repository.record(_attempt('a'));
      expect(await repository.readPerfectSkills(), {
        Skill.uncertainty,
        Skill.context,
      });
      await repository.record(_attempt('b', score: _perfect));
      // A weaker attempt later takes nothing away.
      await repository.record(_attempt('c'));
      expect(await repository.readPerfectSkills(), Skill.values.toSet());
    },
  );
}
