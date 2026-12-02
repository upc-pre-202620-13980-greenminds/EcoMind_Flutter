import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/application/mark_notifications_shown_use_case.dart';
import 'package:ecomind_parents/features/users/application/show_new_notifications_use_case.dart';
import 'package:ecomind_parents/features/users/domain/app_notification.dart';
import 'package:ecomind_parents/features/users/domain/notification_category.dart';
import 'package:ecomind_parents/features/users/domain/push_notifier.dart';
import 'package:ecomind_parents/features/users/domain/shown_notification_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _PushNotifierFake notifier;
  late _ShownNotificationRepositoryFake shown;
  late ShowNewNotificationsUseCase useCase;

  setUp(() {
    notifier = _PushNotifierFake();
    shown = _ShownNotificationRepositoryFake();
    useCase = ShowNewNotificationsUseCase(
      pushNotifier: notifier,
      shownRepository: shown,
      sessionRepository: _SessionRepositoryFake(),
    );
  });

  group('ShowNewNotificationsUseCase', () {
    test('no further alerts after signing out during a batch', () async {
      final sessions = _SessionRepositoryFake();
      final active = await sessions.getSession();
      shown.lastShown[7] = 3;
      notifier.afterPost = () {
        sessions.loggedOut = true;
      };
      final alerts = ShowNewNotificationsUseCase(
        pushNotifier: notifier,
        shownRepository: shown,
        sessionRepository: sessions,
      );
      await alerts.execute(
        [_notification(4), _notification(5)],
        'en',
        expectedSession: active,
      );
      expect(notifier.shownIds, [4]);
      expect(shown.lastShown[7], 4);
      sessions.loggedOut = false;
      notifier.afterPost = null;
      await alerts.execute(
        [_notification(5), _notification(4)],
        'en',
        expectedSession: active,
      );
      expect(notifier.shownIds, [4, 5]);
    });
    test('the first time only remembers the newest one', () async {
      await useCase.execute([_notification(3), _notification(5)], 'en');

      expect(notifier.shownIds, isEmpty);
      expect(shown.lastShown[7], 5);
    });

    test('an empty inbox still allows the first new alert', () async {
      await useCase.execute([], 'en');
      expect(shown.lastShown[7], 0);

      await useCase.execute([_notification(1)], 'en');

      expect(notifier.shownIds, [1]);
    });

    test('shows only the unread ones newer than the last alert', () async {
      shown.lastShown[7] = 5;

      await useCase.execute([
        _notification(4),
        _notification(6),
        _notification(8, isRead: true),
        _notification(9),
      ], 'en');

      expect(notifier.shownIds, [6, 9]);
      expect(shown.lastShown[7], 9);
    });

    test('the inbox marks what the parent sees as shown', () async {
      shown.lastShown[7] = 5;
      final markShown = MarkNotificationsShownUseCase(
        shownRepository: shown,
        sessionRepository: _SessionRepositoryFake(),
      );

      await markShown.execute([_notification(6), _notification(7)]);
      await useCase.execute([_notification(6), _notification(7)], 'en');

      expect(notifier.shownIds, isEmpty);
      expect(shown.lastShown[7], 7);
    });
  });
}

AppNotification _notification(int id, {bool isRead = false}) {
  return AppNotification(
    id: id,
    category: NotificationCategory.values.first,
    title: 'Title $id',
    message: 'Message $id',
    isRead: isRead,
    createdAt: DateTime(2026, 12, 1),
  );
}

class _PushNotifierFake implements PushNotifier {
  final List<int> shownIds = [];
  void Function()? afterPost;

  @override
  Future<void> requestPermission() async {}

  @override
  Future<bool> show(
    AppNotification notification,
    String languageTag,
    Session session,
  ) async {
    shownIds.add(notification.id);
    afterPost?.call();
    return true;
  }
}

class _ShownNotificationRepositoryFake implements ShownNotificationRepository {
  final Map<int, int> lastShown = {};

  @override
  Future<int?> getLastShownId(int accountId) async => lastShown[accountId];

  @override
  Future<void> saveLastShownId(int accountId, int notificationId) async {
    lastShown[accountId] = notificationId;
  }
}

class _SessionRepositoryFake implements SessionRepository {
  bool loggedOut = false;
  @override
  Future<Session?> getSession() async {
    if (loggedOut) return null;
    return Session(
      accessToken: 'token',
      expiresAt: DateTime(2100),
      accountId: 7,
    );
  }

  @override
  Future<void> saveSession(Session session) async {}

  @override
  Future<void> clearSession() async {}
}
