import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/progress_repository.dart';
import '../domain/journey.dart';
import '../domain/progress.dart';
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

/// Stores attempts; its state is the outcome of the latest one.
///
/// Outlives the case screen, so leaving right after submitting is safe.
final attemptSaverProvider = NotifierProvider<AttemptSaver, AsyncValue<void>>(
  AttemptSaver.new,
);

class AttemptSaver extends Notifier<AsyncValue<void>> {
  CompletedAttempt? _latest;

  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save(CompletedAttempt attempt) async {
    _latest = attempt;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(progressRepositoryProvider).record(attempt),
    );
    if (ref.mounted) state = result;
  }

  Future<void> retry() async {
    final attempt = _latest;
    if (attempt != null) await save(attempt);
  }
}
