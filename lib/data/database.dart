import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// One row per submitted case. Rows are never changed or deleted.
class Attempts extends Table {
  TextColumn get id => text()();
  TextColumn get caseId => text()();
  IntColumn get contentVersion => integer()();
  IntColumn get rubricVersion => integer()();
  DateTimeColumn get completedAt => dateTime()();
  IntColumn get total => integer()();
  IntColumn get observation => integer()();
  IntColumn get uncertainty => integer()();
  IntColumn get context => integer()();
  IntColumn get response => integer()();

  /// Chosen option IDs, as JSON.
  TextColumn get selections => text()();
  BoolColumn get isFirstAttempt => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SkillProgress extends Table {
  TextColumn get skillId => text()();

  /// Number of first attempts seen so far.
  IntColumn get evidenceCount => integer()();
  RealColumn get mastery => real()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {skillId};
}

/// Skills waiting for review. A skill without a row needs none.
class Reviews extends Table {
  TextColumn get skillId => text()();
  DateTimeColumn get dueAt => dateTime()();
  IntColumn get intervalDays => integer()();

  @override
  Set<Column<Object>> get primaryKey => {skillId};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Attempts, SkillProgress, Reviews, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'humanlens'));

  @override
  int get schemaVersion => 1;
}
