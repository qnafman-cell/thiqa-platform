import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/notifications/domain/entities/app_notification.dart';
import 'package:thiqa/features/notifications/domain/entities/notification_check_result.dart';
import 'package:thiqa/features/notifications/domain/entities/notifications_outcome.dart';
import 'package:thiqa/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:thiqa/features/notifications/domain/usecases/check_notifications.dart';

class _NotificationsRepository implements NotificationsRepository {
  const _NotificationsRepository(this.updates);

  final List<AppNotification> updates;

  @override
  Future<List<AppNotification>> getUpdates() async => updates;

  @override
  Future<void> markAsRead(String notificationId) async {}
}

void main() {
  test('reports real updates even when no entities are watched', () async {
    const repository = _NotificationsRepository([
      AppNotification(title: 'تحديث', body: 'تم اعتماد البلاغ'),
    ]);

    expect(
      await const CheckNotifications(repository)(0),
      isA<NotificationCheckResult>().having(
        (result) => result.outcome,
        'outcome',
        NotificationsOutcome.hasUpdates,
      ),
    );
  });

  test('reports an empty watched list when no updates exist', () async {
    const repository = _NotificationsRepository([]);

    expect(
      await const CheckNotifications(repository)(0),
      isA<NotificationCheckResult>().having(
        (result) => result.outcome,
        'outcome',
        NotificationsOutcome.noWatchedEntities,
      ),
    );
  });
}
