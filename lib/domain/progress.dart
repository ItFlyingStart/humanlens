import 'scoring.dart';

/// Mastery looks at this many recent first attempts.
const masteryWindow = 5;

/// A skill scoring below this share of its points is scheduled for review.
/// An initial guess, to be tuned in playtests.
const reviewThreshold = 0.7;

/// Days until each successive review of a skill.
const reviewIntervals = [1, 3, 7];

/// Average share of points over the latest [masteryWindow] first attempts.
/// [shares] is ordered oldest first and must not be empty.
double masteryOf(List<double> shares) {
  final recent = shares.length > masteryWindow
      ? shares.sublist(shares.length - masteryWindow)
      : shares;
  return recent.reduce((a, b) => a + b) / recent.length;
}

/// When a skill should be practised again.
class ReviewSchedule {
  const ReviewSchedule({required this.dueAt, required this.intervalDays});

  /// Due from the start of the local calendar day [intervalDays] after [from],
  /// so that evening play does not push the next review to the evening.
  factory ReviewSchedule.after(DateTime from, int intervalDays) {
    final day = from.toLocal();
    return ReviewSchedule(
      dueAt: DateTime(day.year, day.month, day.day + intervalDays),
      intervalDays: intervalDays,
    );
  }

  final DateTime dueAt;
  final int intervalDays;
}

/// The review schedule of a skill after scoring [share] of its points.
///
/// A low share always restarts at the first interval. A good share moves a due
/// review to the next interval, or ends it after the last one. Practising
/// before the review is due leaves it unchanged. Null means no review.
ReviewSchedule? nextReview({
  required ReviewSchedule? current,
  required double share,
  required DateTime now,
}) {
  if (share < reviewThreshold) {
    return ReviewSchedule.after(now, reviewIntervals.first);
  }
  if (current == null || now.isBefore(current.dueAt)) return current;
  final next = reviewIntervals.where((days) => days > current.intervalDays);
  return next.isEmpty ? null : ReviewSchedule.after(now, next.first);
}

/// How well a skill is going, and when to practise it again.
class SkillStatus {
  const SkillStatus({
    required this.skill,
    required this.mastery,
    required this.reviewDueAt,
  });

  final Skill skill;

  /// From 0 to 1.
  final double mastery;

  /// Null when no review is needed.
  final DateTime? reviewDueAt;
}

/// A submitted attempt, ready to be stored.
class CompletedAttempt {
  const CompletedAttempt({
    required this.id,
    required this.caseId,
    required this.contentVersion,
    required this.rubricVersion,
    required this.completedAt,
    required this.score,
    required this.observationIds,
    required this.interpretationIds,
    required this.contextId,
    required this.responseId,
  });

  final String id;
  final String caseId;
  final int contentVersion;
  final int rubricVersion;
  final DateTime completedAt;
  final CaseScore score;
  final Set<String> observationIds;
  final Set<String> interpretationIds;
  final String contextId;
  final String responseId;
}
