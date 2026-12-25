import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/progress.dart';
import '../domain/scoring.dart';
import 'database.dart';

class ProgressRepository {
  ProgressRepository(this._db);

  final AppDatabase _db;

  /// Stores an attempt and updates mastery and reviews, all or nothing.
  /// Storing the same attempt again has no effect.
  Future<void> record(CompletedAttempt attempt) => _db.transaction(() async {
    final earlier =
        await (_db.select(_db.attempts)..where(
              (a) => a.id.equals(attempt.id) | a.caseId.equals(attempt.caseId),
            ))
            .get();
    if (earlier.any((row) => row.id == attempt.id)) return;

    final isFirstAttempt = earlier.isEmpty;
    await _insert(attempt, isFirstAttempt: isFirstAttempt);
    if (isFirstAttempt) await _updateMastery(attempt.completedAt);
    await _updateReviews(attempt);
  });

  /// The highest total for every case that has been completed.
  Stream<Map<String, int>> watchBestScores() =>
      _bestScores().watch().map(Map.fromEntries);

  Future<Map<String, int>> readBestScores() async =>
      Map.fromEntries(await _bestScores().get());

  /// Skills that got all their points in at least one attempt.
  Stream<Set<Skill>> watchPerfectSkills() => _perfectSkills().watchSingle();

  Future<Set<Skill>> readPerfectSkills() => _perfectSkills().getSingle();

  Selectable<MapEntry<String, int>> _bestScores() {
    final best = _db.attempts.total.max();
    final query = _db.selectOnly(_db.attempts)
      ..addColumns([_db.attempts.caseId, best])
      ..groupBy([_db.attempts.caseId]);
    return query.map(
      (row) => MapEntry(row.read(_db.attempts.caseId)!, row.read(best)!),
    );
  }

  Selectable<Set<Skill>> _perfectSkills() {
    final columns = {
      Skill.observation: _db.attempts.observation,
      Skill.uncertainty: _db.attempts.uncertainty,
      Skill.context: _db.attempts.context,
      Skill.response: _db.attempts.response,
    }.map((skill, column) => MapEntry(skill, column.max()));
    final query = _db.selectOnly(_db.attempts)..addColumns(columns.values);
    return query.map(
      (row) => {
        for (final MapEntry(key: skill, value: best) in columns.entries)
          if ((row.read(best) ?? 0) >= skill.maximum) skill,
      },
    );
  }

  /// Mastery and next review of every skill practised so far.
  Stream<List<SkillStatus>> watchSkills() {
    final query = _db.select(_db.skillProgress).join([
      leftOuterJoin(
        _db.reviews,
        _db.reviews.skillId.equalsExp(_db.skillProgress.skillId),
      ),
    ]);
    return query.watch().map((rows) {
      final byId = {
        for (final row in rows) row.readTable(_db.skillProgress).skillId: row,
      };
      return [
        for (final skill in Skill.values)
          if (byId[skill.name] case final row?)
            SkillStatus(
              skill: skill,
              mastery: row.readTable(_db.skillProgress).mastery,
              reviewDueAt: row.readTableOrNull(_db.reviews)?.dueAt,
            ),
      ];
    });
  }

  Future<void> _insert(
    CompletedAttempt attempt, {
    required bool isFirstAttempt,
  }) => _db
      .into(_db.attempts)
      .insert(
        AttemptsCompanion.insert(
          id: attempt.id,
          caseId: attempt.caseId,
          contentVersion: attempt.contentVersion,
          rubricVersion: attempt.rubricVersion,
          completedAt: attempt.completedAt,
          total: attempt.score.total,
          observation: attempt.score.observation,
          uncertainty: attempt.score.uncertainty,
          context: attempt.score.context,
          response: attempt.score.response,
          selections: jsonEncode({
            'observations': attempt.observationIds.toList(),
            'interpretations': attempt.interpretationIds.toList(),
            'context': attempt.contextId,
            'response': attempt.responseId,
          }),
          isFirstAttempt: isFirstAttempt,
        ),
      );

  Future<void> _updateMastery(DateTime now) async {
    // Insertion order, so a changed device clock cannot reorder attempts.
    final rows =
        await (_db.select(_db.attempts)
              ..where((a) => a.isFirstAttempt)
              ..orderBy([(a) => OrderingTerm.asc(a.rowId)]))
            .get();
    final scores = [
      for (final row in rows)
        CaseScore(
          observation: row.observation,
          uncertainty: row.uncertainty,
          context: row.context,
          response: row.response,
        ),
    ];
    for (final skill in Skill.values) {
      await _db
          .into(_db.skillProgress)
          .insertOnConflictUpdate(
            SkillProgressCompanion.insert(
              skillId: skill.name,
              evidenceCount: scores.length,
              mastery: masteryOf([for (final s in scores) s.shareOf(skill)]),
              updatedAt: now,
            ),
          );
    }
  }

  Future<void> _updateReviews(CompletedAttempt attempt) async {
    final rows = {
      for (final row in await _db.select(_db.reviews).get()) row.skillId: row,
    };
    for (final skill in Skill.values) {
      final row = rows[skill.name];
      final next = nextReview(
        current: row == null
            ? null
            : ReviewSchedule(dueAt: row.dueAt, intervalDays: row.intervalDays),
        share: attempt.score.shareOf(skill),
        now: attempt.completedAt,
      );
      if (next != null) {
        await _db
            .into(_db.reviews)
            .insertOnConflictUpdate(
              ReviewsCompanion.insert(
                skillId: skill.name,
                dueAt: next.dueAt,
                intervalDays: next.intervalDays,
              ),
            );
      } else if (row != null) {
        await _db.delete(_db.reviews).delete(row);
      }
    }
  }
}
