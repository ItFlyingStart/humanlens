import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/progress_repository.dart';
import '../domain/achievements.dart';
import '../domain/journey.dart';
import '../domain/progress.dart';
import '../domain/scoring.dart';
import 'content_providers.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(ref.watch(databaseProvider)),
);

/// Best total per case ID, updated whenever an attempt is stored.
final bestScoresProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(progressRepositoryProvider).watchBestScores(),
);

final skillStatusProvider = StreamProvider<List<SkillStatus>>(
  (ref) => ref.watch(progressRepositoryProvider).watchSkills(),
);

/// Completed cases and what they unlock. Unreadable progress counts as none,
/// so the first location always stays playable.
final journeyProvider = Provider<AsyncValue<Journey>>((ref) {
  final bestScores = ref.watch(bestScoresProvider);
  if (!bestScores.hasValue && !bestScores.hasError) {
    return const AsyncLoading();
  }
  return ref
      .watch(contentProvider)
      .whenData(
        (content) => Journey(
          cases: content.cases,
          bestScores: bestScores.value ?? const {},
        ),
      );
});

final _perfectSkillsProvider = StreamProvider<Set<Skill>>(
  (ref) => ref.watch(progressRepositoryProvider).watchPerfectSkills(),
);

/// Medals earned so far.
final achievementsProvider = Provider<Set<Achievement>>((ref) {
  final journey = ref.watch(journeyProvider).value;
  if (journey == null) return const {};
  return earnedAchievements(
    journey: journey,
    perfectSkills: ref.watch(_perfectSkillsProvider).value ?? const {},
  );
});

/// Stores attempts; its state is the outcome of the latest one, with the
/// medals it earned.
///
/// Outlives the case screen, so leaving right after submitting is safe.
final attemptSaverProvider =
    NotifierProvider<AttemptSaver, AsyncValue<Set<Achievement>>>(
      AttemptSaver.new,
    );

class AttemptSaver extends Notifier<AsyncValue<Set<Achievement>>> {
  CompletedAttempt? _latest;

  @override
  AsyncValue<Set<Achievement>> build() => const AsyncData({});

  Future<void> save(CompletedAttempt attempt) async {
    _latest = attempt;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(progressRepositoryProvider);
      final content = await ref.read(contentProvider.future);
      final before = await _earned(repository, content);
      await repository.record(attempt);
      return (await _earned(repository, content)).difference(before);
    });
    if (ref.mounted) state = result;
  }

  Future<Set<Achievement>> _earned(
    ProgressRepository repository,
    GameContent content,
  ) async => earnedAchievements(
    journey: Journey(
      cases: content.cases,
      bestScores: await repository.readBestScores(),
    ),
    perfectSkills: await repository.readPerfectSkills(),
  );

  Future<void> retry() async {
    final attempt = _latest;
    if (attempt != null) await save(attempt);
  }
}
