import '../domain/community_repository.dart';
import '../domain/event_chat.dart';

class GetEventMessagesUseCase {
  const GetEventMessagesUseCase({required this.repository});
  final CommunityRepository repository;
  Future<EventChatPageData> execute(int eventId, int afterId) =>
      repository.getEventMessages(eventId, afterId);
}
