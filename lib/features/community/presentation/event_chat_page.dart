import 'dart:async';
import 'dart:math';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/event_chat.dart';
import '../domain/event_participation.dart';
import '../infrastructure/community_repository.dart';
import 'community_widgets.dart';

class EventChatPage extends StatefulWidget {
  const EventChatPage({
    super.key,
    required this.item,
    required this.repository,
  });

  final EventParticipation item;
  final CommunityRepository repository;

  @override
  State<EventChatPage> createState() => _EventChatPageState();
}

class _EventChatPageState extends State<EventChatPage>
    with WidgetsBindingObserver {
  final _text = TextEditingController();
  final _messages = <int, EventChatMessage>{};
  Timer? _poll;
  Timer? _expiry;
  bool _loading = false;
  bool _sending = false;
  bool _closed = false;
  bool _visible = true;
  int _cursor = 0;
  int? _author;
  Object? _error;
  String? _pendingText;
  String? _pendingId;
  late DateTime _expiresAt = widget.item.chatExpiresAt;

  bool get _active => DateTime.now().toUtc().isBefore(_expiresAt);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_visible) _load();
    });
    _expiry = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_active) _close();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visible = state == AppLifecycleState.resumed;
    if (_visible) _load();
  }

  void _close() {
    if (!mounted || _closed) return;
    _poll?.cancel();
    _expiry?.cancel();
    setState(() {
      _closed = true;
      _messages.clear();
    });
  }

  void _failure(Object error) {
    if (!mounted || _closed) return;
    if (error is ApiException &&
        (error.statusCode == 401 ||
            error.statusCode == 403 ||
            error.statusCode == 404)) {
      _close();
    } else {
      setState(() => _error = error);
    }
  }

  Future<void> _load() async {
    if (_loading || _closed || !mounted || !_visible) return;
    if (!_active) {
      _close();
      return;
    }
    _loading = true;
    try {
      while (mounted && !_closed && _visible) {
        final page = await widget.repository.getEventMessages(
          widget.item.event.id,
          _cursor,
        );
        if (!mounted || _closed) return;
        if (!DateTime.now().toUtc().isBefore(page.expiresAt)) {
          _close();
          return;
        }
        final previous = _cursor;
        setState(() {
          _error = null;
          _author = page.authorId;
          _expiresAt = page.expiresAt;
          for (final message in page.messages) {
            _messages[message.id] = message;
            _cursor = max(_cursor, message.id);
          }
        });
        if (page.messages.length < 50 || _cursor == previous) break;
      }
    } catch (error) {
      _failure(error);
    } finally {
      _loading = false;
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

  Future<void> _send() async {
    final text = _text.text.trim();
    if (_sending || _closed || text.isEmpty || text.length > 2000) return;
    if (!_active) {
      _close();
      return;
    }
    if (_pendingText != text) {
      _pendingText = text;
      _pendingId = _uuid();
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final message = await widget.repository.sendEventMessage(
        widget.item.event.id,
        text,
        _pendingId!,
      );
      if (!mounted || _closed) return;
      setState(() {
        _messages[message.id] = message;
        if (_text.text.trim() == text) _text.clear();
        _pendingId = null;
        _pendingText = null;
      });
      _load();
    } catch (error) {
      _failure(error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _expiry?.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final messages = _messages.values.toList()
      ..sort((a, b) => b.id.compareTo(a.id));
    return Scaffold(
      appBar: AppBar(title: Text(widget.item.event.name)),
      body: SafeArea(
        child: Column(
          children: [
            if (_closed)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.eventChatUnavailable),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(communityError(_error)),
              ),
            Expanded(
              child: ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  return Align(
                    alignment: message.isMine
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 300),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: message.isMine
                            ? const Color(0xFFE4F6D7)
                            : Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${message.senderName}${message.senderId == _author ? ' · Admin' : ''}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: communityDarkGreen,
                            ),
                          ),
                          Text(
                            message.text,
                            style: TextStyle(
                              color: message.isMine ? Colors.black : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (!_closed)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _text,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 2000,
                        decoration: InputDecoration(
                          hintText: l10n.eventMessage,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.eventSend,
                      onPressed: _sending ? null : _send,
                      icon: _sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
