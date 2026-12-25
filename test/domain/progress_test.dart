import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/domain/progress.dart';

void main() {
  test('mastery averages the last five first attempts', () {
    expect(masteryOf([0.5]), 0.5);
    expect(masteryOf([0, 1]), 0.5);
    expect(masteryOf([0, 0, 1, 1, 1, 1, 1]), 1);
  });

  group('review dates', () {
    final monday = DateTime(2027, 1, 4, 20, 30);
    ReviewSchedule? after(
      ReviewSchedule? current,
      double share,
      DateTime now,
    ) => nextReview(current: current, share: share, now: now);

    test('a good result needs no review; 70% is good enough', () {
      expect(after(null, 1, monday), isNull);
      expect(after(null, 28 / 40, monday), isNull);
    });

    test('a low result is due from the next morning', () {
      final review = after(null, 0.69, monday)!;
      expect(review.intervalDays, 1);
      expect(review.dueAt, DateTime(2027, 1, 5));
    });

    test('good reviews move from 1 to 3 to 7 days, then end', () {
      final first = after(null, 0, monday)!;
      final second = after(first, 1, first.dueAt)!;
      expect(second.intervalDays, 3);
      expect(second.dueAt, DateTime(2027, 1, 8));
      final third = after(second, 1, second.dueAt)!;
      expect(third.intervalDays, 7);
      expect(third.dueAt, DateTime(2027, 1, 15));
      expect(after(third, 1, third.dueAt), isNull);
    });

    test('a low result restarts at one day', () {
      final current = ReviewSchedule.after(monday, 7);
      expect(after(current, 0.5, monday)!.intervalDays, 1);
      expect(after(current, 0.5, current.dueAt)!.intervalDays, 1);
    });

    test('practising early does not move the review', () {
      final current = ReviewSchedule.after(monday, 3);
      expect(after(current, 1, monday), same(current));
    });

    test('crosses month ends', () {
      final review = ReviewSchedule.after(DateTime(2027, 1, 31, 23, 59), 1);
      expect(review.dueAt, DateTime(2027, 2));
    });
  });
}
