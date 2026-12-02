import '../domain/community_repository.dart';
import '../domain/event_chat.dart';

class SendEventMessageUseCase {
  const SendEventMessageUseCase({required this.repository});
  final CommunityRepository repository;
  Future<EventChatMessage> execute(int eventId, String text, String clientId) =>
      repository.sendEventMessage(eventId, text, clientId);
}
