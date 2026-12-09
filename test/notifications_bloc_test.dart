import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/notifications/domain/entities/app_notification.dart';
import 'package:thiqa/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:thiqa/features/notifications/domain/usecases/check_notifications.dart';
import 'package:thiqa/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:thiqa/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:thiqa/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:thiqa/features/notifications/presentation/bloc/notifications_state.dart';

class _NotificationsRepository implements NotificationsRepository {
  _NotificationsRepository(this.updates);

  final List<AppNotification> updates;
  final List<String> markedRead = [];

  @override
  Future<List<AppNotification>> getUpdates() async => updates;

  @override
  Future<void> markAsRead(String notificationId) async {
    markedRead.add(notificationId);
  }
}

void main() {
  test('loads notifications and marks a saved item read', () async {
    const notification = AppNotification(
      id: 'notice-1',
      title: 'تم اعتماد بلاغك',
      body: 'تمت المراجعة',
    );
    final repository = _NotificationsRepository([notification]);
    final bloc = NotificationsBloc(
      checkNotifications: CheckNotifications(repository),
      markNotificationRead: MarkNotificationRead(repository),
    );
    addTearDown(bloc.close);
    addTearDown(bloc.close);

    final loaded = bloc.stream.firstWhere(
      (state) => state.status == NotificationsStatus.success,
    );
    bloc.add(const NotificationsRequested(watchedCount: 0));
    final loadedState = await loaded;
    expect(loadedState.notifications, [notification]);

    final marked = bloc.stream.firstWhere(
      (state) => state.notifications.single.isRead,
    );
    bloc.add(const NotificationMarkedRead('notice-1'));
    final markedState = await marked;

    expect(repository.markedRead, ['notice-1']);
    expect(markedState.notifications.single.isRead, isTrue);
  });

  test('does not write read state for a legacy derived update', () async {
    final repository = _NotificationsRepository([
      const AppNotification(
        id: 'legacy-report-1',
        title: 'تحديث قديم',
        body: 'تم تحديث البلاغ',
        isLegacy: true,
      ),
    ]);
    final bloc = NotificationsBloc(
      checkNotifications: CheckNotifications(repository),
      markNotificationRead: MarkNotificationRead(repository),
    );

    final loaded = bloc.stream.firstWhere(
      (state) => state.status == NotificationsStatus.success,
    );
    bloc.add(const NotificationsRequested(watchedCount: 0));
    await loaded;

    bloc.add(const NotificationMarkedRead('legacy-report-1'));
    await bloc.close();

    expect(repository.markedRead, isEmpty);
    expect(bloc.state.notifications.single.isRead, isFalse);
  });
}
