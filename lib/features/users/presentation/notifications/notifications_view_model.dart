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
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/notifications/notification_tab.dart';
import 'package:ecomind_parents/features/users/presentation/notifications/notifications_state.dart';
import 'package:flutter/material.dart';

// Shared by the inbox and the bell of the top bar, which shows the unread count
class NotificationsViewModel extends ChangeNotifier {
  final GetVisibleNotificationsUseCase getVisibleNotifications;
  final MarkNotificationReadUseCase markNotificationRead;
  final MarkAllNotificationsReadUseCase markAllNotificationsRead;
  final ShowNewNotificationsUseCase showNewNotifications;
  final MarkNotificationsShownUseCase markNotificationsShown;
  final RequestNotificationPermissionUseCase requestNotificationPermission;
  final SessionRepository sessions;

  new({
    required this.getVisibleNotifications,
    required this.markNotificationRead,
    required this.markAllNotificationsRead,
    required this.showNewNotifications,
    required this.markNotificationsShown,
    required this.requestNotificationPermission,
    required this.sessions,
  });

  // True while the inbox is on screen: then nothing is shown as an alert
  bool _isInboxOpen = false;

  NotificationsState _state = NotificationsState();
  NotificationsState get state => _state;

  // Language of the application, sent so the backend writes the texts in it
  String _languageTag = 'en';
  Session? _loadedSession;
  bool _active = false;
  bool _fetching = false;
  int _scope = 0;
  int _request = 0;
  int _pendingWrites = 0;
  Future<void> _alertUpdates = Future<void>.value();

  // Tab the main screen opens after a tap; it is read only once
  NotificationTab? _requestedTab;

  NotificationTab? takeRequestedTab() {
    final tab = _requestedTab;
    _requestedTab = null;
    return tab;
  }

  // A tap marks the notification as read and, if it has one, asks for its tab
  Future<void> open(AppNotification notification) async {
    _requestedTab = tabFor(notification.type);
    if (_requestedTab != null) {
      notifyListeners();
    }
    await markAsRead(notification);
  }

  Future<void> loadNotifications(String languageTag) async {
    _scope++;
    _pendingWrites = 0;
    _active = true;
    _loadedSession = null;
    _languageTag = languageTag;
    // A new initial state, so the inbox of a previous parent is never shown
    _state = NotificationsState().copyWith(isLoading: true);
    notifyListeners();
    await _fetch();
  }

  // Used by "Try again" and after the preferences change
  Future<void> reload() async {
    if (!_active || _pendingWrites > 0) return;
    _state = _state.copyWith(isLoading: true);
    notifyListeners();
    await _fetch();
  }

  Future<void> refresh() async {
    if (!_active || _fetching || _pendingWrites > 0) return;
    await _fetch(silent: true);
  }

  void stop() {
    _active = false;
    _isInboxOpen = false;
    _loadedSession = null;
    _requestedTab = null;
    _scope++;
    _request++;
    _fetching = false;
    _pendingWrites = 0;
    _state = const NotificationsState();
  }

  void openInbox() {
    _isInboxOpen = true;
    final session = _loadedSession;
    if (session != null) _queueAlerts(_state.notifications, session);
    unawaited(_requestPermission());
  }

  void closeInbox() {
    _isInboxOpen = false;
  }

  Future<void> _fetch({bool silent = false}) async {
    final request = ++_request;
    final languageTag = _languageTag;
    _fetching = true;
    try {
      final session = await sessions.getSession();
      if (request != _request) return;
      final notifications = await getVisibleNotifications.execute(languageTag);
      final current = await sessions.getSession();
      if (request != _request ||
          session == null ||
          current?.accessToken != session.accessToken ||
          current?.accountId != session.accountId) {
        return;
      }
      _loadedSession = session;
      _state = _state.copyWith(notifications: notifications, isLoading: false);
      _queueAlerts(notifications, session);
    } on UsersException catch (e) {
      if (silent || request != _request) return;
      _state = _state.copyWith(isLoading: false, errorMessage: e.error);
    } catch (e) {
      if (silent || request != _request) return;
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: UsersError.unknown,
      );
    } finally {
      if (request == _request) _fetching = false;
    }
    notifyListeners();
  }

  // As in the student app: new notifications become alerts of the phone,
  // except the ones the parent is already seeing in the inbox. An alert that
  // fails never changes the bell or the inbox.
  void _queueAlerts(List<AppNotification> notifications, Session session) {
    final scope = _scope;
    final languageTag = _languageTag;
    final seenInInbox = _isInboxOpen;
    _alertUpdates = _alertUpdates.then((_) async {
      if (scope != _scope) return;
      await _updateAlerts(
        notifications,
        session,
        languageTag,
        seenInInbox || _isInboxOpen,
      );
    });
  }

  Future<void> _updateAlerts(
    List<AppNotification> notifications,
    Session session,
    String languageTag,
    bool seenInInbox,
  ) async {
    try {
      if (seenInInbox) {
        await markNotificationsShown.execute(
          notifications,
          expectedSession: session,
        );
      } else {
        await showNewNotifications.execute(
          notifications,
          languageTag,
          expectedSession: session,
        );
      }
    } catch (e) {
      // The alerts are optional
    }
  }

  Future<void> _requestPermission() async {
    try {
      await requestNotificationPermission.execute();
    } catch (e) {
      // Without the permission the application works the same, without alerts
    }
  }

  Future<void> markAsRead(AppNotification notification) async {
    if (!_active || notification.isRead || _state.isMarkingAll) {
      return;
    }
    final scope = _scope;
    _request++;
    _fetching = false;
    _pendingWrites++;

    // The row changes at once; if the backend fails it goes back
    _state = _state.copyWith(
      isLoading: false,
      notifications: [
        for (final n in _state.notifications)
          n.id == notification.id ? n.markedAsRead() : n,
      ],
    );
    notifyListeners();

    try {
      await markNotificationRead.execute(notification.id, _languageTag);
    } catch (e) {
      if (scope != _scope) return;
      _state = _state.copyWith(
        notifications: [
          for (final item in _state.notifications)
            item.id == notification.id ? notification : item,
        ],
        actionError: e is UsersException ? e.error : UsersError.unknown,
      );
      notifyListeners();
    } finally {
      if (scope == _scope) _pendingWrites--;
    }
  }

  Future<void> markAllAsRead() async {
    if (!_active || _pendingWrites > 0 || _state.unreadCount == 0) {
      return;
    }
    final scope = _scope;
    _request++;
    _fetching = false;
    _pendingWrites++;

    _state = _state.copyWith(isMarkingAll: true, isLoading: false);
    notifyListeners();

    try {
      await markAllNotificationsRead.execute();
      if (scope != _scope) return;
      _state = _state.copyWith(
        notifications: [for (final n in _state.notifications) n.markedAsRead()],
        isMarkingAll: false,
      );
    } catch (e) {
      if (scope != _scope) return;
      _state = _state.copyWith(
        isMarkingAll: false,
        actionError: e is UsersException ? e.error : UsersError.unknown,
      );
    } finally {
      if (scope == _scope) _pendingWrites--;
    }
    notifyListeners();
  }
}
