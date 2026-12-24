import 'package:flutter_test/flutter_test.dart';
import 'package:wearwise/core/notifications/notification_service.dart';

void main() {
  test('notificationIdFor builds deterministic non-colliding IDs', () {
    final d = DateTime(2027, 1, 13);
    expect(NotificationService.notificationIdFor(d, 1), 202701131);
    expect(NotificationService.notificationIdFor(d, 2), 202701132);
    expect(NotificationService.notificationIdFor(DateTime(2027, 1, 14), 1), 202701141);
  });

  test('computeWindowDates clamps to notification period range', () {
    final dates = NotificationService.computeWindowDates(
      today: DateTime(2027, 1, 8),
      winStartKey: '2027-01-10',
      winEndKey: '2027-01-14',
      daysAhead: 14,
    );
    expect(dates.length, 5);
    expect(dates.first, DateTime(2027, 1, 10));
    expect(dates.last, DateTime(2027, 1, 14));
  });

  test('computeWindowDates returns empty when today is past window end', () {
    final dates = NotificationService.computeWindowDates(
      today: DateTime(2027, 4, 1),
      winStartKey: '2027-01-10',
      winEndKey: '2027-03-22',
    );
    expect(dates, isEmpty);
  });

  test('computeBackupReminderTime uses lastBackupAt + 14 days when present', () {
    final when = NotificationService.computeBackupReminderTime(
      now: DateTime(2027, 1, 15, 9, 0),
      firstUsedAt: DateTime(2027, 1, 1, 8, 0),
      lastBackupAt: DateTime(2027, 1, 10, 18, 30),
    );
    expect(when, DateTime(2027, 1, 24, 10, 0));
  });

  test('computeBackupReminderTime falls back to firstUsedAt + 14 days', () {
    final when = NotificationService.computeBackupReminderTime(
      now: DateTime(2027, 1, 2, 12, 0),
      firstUsedAt: DateTime(2027, 1, 1, 15, 0),
      lastBackupAt: null,
    );
    expect(when, DateTime(2027, 1, 15, 10, 0));
  });

  test('computeBackupReminderTime schedules tomorrow at 10:00 if overdue', () {
    final when = NotificationService.computeBackupReminderTime(
      now: DateTime(2027, 2, 1, 11, 0),
      firstUsedAt: DateTime(2027, 1, 1, 9, 0),
      lastBackupAt: null,
    );
    expect(when, DateTime(2027, 2, 2, 10, 0));
  });
}
