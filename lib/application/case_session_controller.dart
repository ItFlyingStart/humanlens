import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/case_session.dart';
import 'content_providers.dart';
import 'progress_providers.dart';

/// The attempt in progress for a case ID. Discarded when the case is closed.
///
/// Only read this once [contentProvider] has loaded and contains the case.
final caseSessionProvider = NotifierProvider.autoDispose
    .family<CaseSessionController, CaseSession, String>(
      CaseSessionController.new,
    );

class CaseSessionController extends Notifier<CaseSession> {
  CaseSessionController(this.caseId);

  final String caseId;

  @override
  CaseSession build() {
    final content = ref.watch(contentProvider).requireValue;
    return CaseSession(
      gameCase: content.caseById(caseId)!,
      attemptId: _newAttemptId(),
    ).begin();
  }

  /// Applies a [CaseSession] action, such as `(session) => session.submit()`.
  ///
  /// The action that submits the attempt also stores it.
  void update(CaseSession Function(CaseSession session) action) {
    final wasSubmitted = state.isSubmitted;
    state = action(state);
    if (!wasSubmitted && state.isSubmitted) {
      final attempt = state.completedAt(DateTime.now());
      unawaited(ref.read(attemptSaverProvider.notifier).save(attempt));
    }
  }

  /// Starts a fresh attempt at the same case.
  void restart() => ref.invalidateSelf();

  static String _newAttemptId() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }
}
