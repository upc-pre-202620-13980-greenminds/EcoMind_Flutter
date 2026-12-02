import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'event_chat_view_model.dart';
import 'community_widgets.dart';

class EventChatPage extends StatefulWidget {
  const EventChatPage({super.key, required this.viewModel});

  final EventChatViewModel viewModel;

  @override
  State<EventChatPage> createState() => _EventChatPageState();
}

class _EventChatPageState extends State<EventChatPage>
    with WidgetsBindingObserver {
  final _text = TextEditingController();
  EventChatViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _vm.start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _vm.setVisible(state == AppLifecycleState.resumed);
  Future<void> _send() async {
    final text = _text.text;
    if (await _vm.send(text) && mounted && _text.text == text) _text.clear();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vm.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _vm, builder: _buildPage);

  Widget _buildPage(BuildContext context, Widget? child) {
    final l10n = AppLocalizations.of(context);
    final messages = _vm.messages;
    return Scaffold(
      appBar: AppBar(title: Text(_vm.item.event.name)),
      body: SafeArea(
        child: Column(
          children: [
            if (_vm.closed)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.eventChatUnavailable),
              ),
            if (_vm.error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(communityError(_vm.error)),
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
                            '${message.senderName}${message.senderId == _vm.author ? ' · Admin' : ''}',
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
            if (!_vm.closed)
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
                      onPressed: _vm.sending ? null : _send,
                      icon: _vm.sending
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
