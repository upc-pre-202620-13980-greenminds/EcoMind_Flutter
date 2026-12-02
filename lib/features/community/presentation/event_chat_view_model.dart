import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:ecomind_parents/core/api_exception.dart';

import '../application/get_event_messages_use_case.dart';
import '../application/send_event_message_use_case.dart';
import '../domain/event_chat.dart';
import '../domain/event_participation.dart';

class EventChatViewModel extends ChangeNotifier {
  EventChatViewModel({
    required this.item,
    required this.getMessages,
    required this.sendMessage,
  }) : _expiresAt = item.chatExpiresAt;
  final EventParticipation item;
  final GetEventMessagesUseCase getMessages;
  final SendEventMessageUseCase sendMessage;
  final _messages = <int, EventChatMessage>{};
  List<EventChatMessage> get messages =>
      _messages.values.toList()..sort((a, b) => b.id.compareTo(a.id));
  Timer? _poll;
  Timer? _expiry;
  bool loading = false;
  bool sending = false;
  bool closed = false;
  bool _visible = true;
  bool _disposed = false;
  int _version = 0;
  int _cursor = 0;
  int? author;
  Object? error;
  String? _pendingText;
  String? _pendingId;
  DateTime _expiresAt;
  bool get _active => DateTime.now().toUtc().isBefore(_expiresAt);
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void start() {
    if (_disposed || _poll != null || closed) return;
    load();
    if (closed) return;
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_visible) load();
    });
    _expiry = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_active) close();
    });
  }

  void setVisible(bool value) {
    _visible = value;
    if (value) load();
  }

  void close() {
    if (_disposed || closed) return;
    _version++;
    _poll?.cancel();
    _expiry?.cancel();
    closed = true;
    _messages.clear();
    _notify();
  }

  void _failure(Object failure) {
    if (_disposed || closed) return;
    if (failure is ApiException &&
        (failure.statusCode == 401 ||
            failure.statusCode == 403 ||
            failure.statusCode == 404 ||
            failure.code == 'EVENT_CHAT_EXPIRED' ||
            failure.code == 'EVENT_CHAT_FORBIDDEN')) {
      close();
    } else {
      error = failure;
      _notify();
    }
  }

  Future<void> load() async {
    if (loading || closed || _disposed || !_visible) return;
    if (!_active) {
      close();
      return;
    }
    final version = _version;
    loading = true;
    try {
      while (!_disposed && !closed && _visible && version == _version) {
        final page = await getMessages.execute(item.event.id, _cursor);
        if (_disposed || closed || version != _version) return;
        if (!DateTime.now().toUtc().isBefore(page.expiresAt)) {
          close();
          return;
        }
        final previous = _cursor;
        error = null;
        author = page.authorId;
        _expiresAt = page.expiresAt;
        for (final message in page.messages) {
          _messages[message.id] = message;
          _cursor = max(_cursor, message.id);
        }
        _notify();
        if (page.messages.length < 50 || _cursor == previous) break;
      }
    } catch (failure) {
      if (version == _version) _failure(failure);
    } finally {
      loading = false;
    }
  }

  String _uuid() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Future<bool> send(String value) async {
    final text = value.trim();
    if (sending || closed || _disposed || text.isEmpty || text.length > 2000) {
      return false;
    }
    if (!_active) {
      close();
      return false;
    }
    final version = _version;
    if (_pendingText != text) {
      _pendingText = text;
      _pendingId = _uuid();
    }
    sending = true;
    error = null;
    _notify();
    try {
      final message = await sendMessage.execute(
        item.event.id,
        text,
        _pendingId!,
      );
      if (_disposed || closed || version != _version) return false;
      _messages[message.id] = message;
      _pendingId = null;
      _pendingText = null;
      _notify();
      load();
      return true;
    } catch (failure) {
      if (version == _version) _failure(failure);
      return false;
    } finally {
      sending = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _version++;
    _poll?.cancel();
    _expiry?.cancel();
    super.dispose();
  }
}
