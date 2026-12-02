class EventChatMessage {
  const EventChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.isMine,
    required this.senderId,
  });

  final int id;
  final String senderName;
  final String text;
  final bool isMine;
  final int senderId;
}

class EventChatPageData {
  const EventChatPageData({
    required this.authorId,
    required this.expiresAt,
    required this.messages,
  });

  final int authorId;
  final DateTime expiresAt;
  final List<EventChatMessage> messages;
}
