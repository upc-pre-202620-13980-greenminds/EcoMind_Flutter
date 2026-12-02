import 'dart:async';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/application/get_visible_notifications_use_case.dart';
import 'package:ecomind_parents/features/users/application/mark_all_notifications_read_use_case.dart';
import 'package:ecomind_parents/features/users/application/mark_notification_read_use_case.dart';
import 'package:ecomind_parents/features/users/application/mark_notifications_shown_use_case.dart';
import 'package:ecomind_parents/features/users/application/request_notification_permission_use_case.dart';
import 'package:ecomind_parents/features/users/application/show_new_notifications_use_case.dart';
import 'package:ecomind_parents/features/users/domain/app_notification.dart';
import 'package:ecomind_parents/features/users/domain/notification_category.dart';
import 'package:ecomind_parents/features/users/presentation/notifications/notifications_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'silent refresh updates the badge once and keeps it on network failure',
    () async {
      final source = _ListNotifications();
      final viewModel = NotificationsViewModel(
        getVisibleNotifications: source,
        markNotificationRead: _MarkRead(),
        markAllNotificationsRead: _MarkAll(),
        sessions: _Sessions(),
        showNewNotifications: _ShowAlerts(),
        markNotificationsShown: _MarkShown(),
        requestNotificationPermission: _Permission(),
      );
      final initial = viewModel.loadNotifications('en');
      await Future<void>.delayed(Duration.zero);
      source.calls.single.complete([]);
      await initial;

      final refresh = viewModel.refresh();
      await viewModel.refresh();
      await Future<void>.delayed(Duration.zero);
      expect(source.calls, hasLength(2));
      expect(viewModel.state.isLoading, isFalse);

      final unread = AppNotification(
        id: 1,
        category: NotificationCategory.communityEvents,
        title: 'A new event',
        message: 'Community river walk',
        isRead: false,
        createdAt: DateTime.utc(2026, 12, 2),
      );
      source.calls.last.complete([unread]);
      await refresh;
      expect(viewModel.state.unreadCount, 1);

      final failure = viewModel.refresh();
      await Future<void>.delayed(Duration.zero);
      source.calls.last.completeError(StateError('Connection dropped'));
      await failure;
      expect(viewModel.state.unreadCount, 1);
      expect(viewModel.state.errorMessage, isNull);

      final stale = viewModel.refresh();
      await Future<void>.delayed(Duration.zero);
      viewModel.stop();
      source.calls.last.complete([]);
      await stale;
      expect(viewModel.state.notifications, isEmpty);
      await viewModel.refresh();
      expect(source.calls, hasLength(4));
    },
  );
}

class _ListNotifications implements GetVisibleNotificationsUseCase {
  final calls = <Completer<List<AppNotification>>>[];

  @override
  Future<List<AppNotification>> execute(String languageTag) {
    final call = Completer<List<AppNotification>>();
    calls.add(call);
    return call.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MarkRead implements MarkNotificationReadUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MarkAll implements MarkAllNotificationsReadUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sessions implements SessionRepository {
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'session',
    expiresAt: DateTime.utc(2100),
    accountId: 7,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ShowAlerts implements ShowNewNotificationsUseCase {
  @override
  Future<void> execute(
    List<AppNotification> notifications,
    String languageTag, {
    Session? expectedSession,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MarkShown implements MarkNotificationsShownUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Permission implements RequestNotificationPermissionUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
