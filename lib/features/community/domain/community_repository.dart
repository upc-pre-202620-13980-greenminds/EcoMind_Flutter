import 'community.dart';
import 'community_achievement.dart';
import 'community_post.dart';
import 'post_reactions.dart';
import 'event_chat.dart';
import 'community_directory_repository.dart';
import 'community_event_repository.dart';
import 'community_goal_repository.dart';

abstract class CommunityRepository
    implements
        CommunityDirectoryRepository,
        CommunityEventRepository,
        CommunityGoalRepository {
  Future<CommunityDirectory> getDirectory(String locality);
  Future<List<Community>> getMyCommunities();
  Future<String?> getCommunityCreatorName(int accountId);
  Future<void> join(int communityId);
  Future<void> leave(int communityId);
  Future<List<CommunityEvent>> getEvents(int communityId);
  Future<CommunityGoal?> getGoal(int communityId);
  Future<List<CommunityAchievement>> getAchievements(int communityId);
  Future<List<CommunityPost>> getPosts(int communityId);
  Future<PostReactions> getPostReactions(int postId);
  Future<void> setPostReaction(int postId, PostReactionType type);
  Future<void> removePostReaction(int postId);
  Future<EventChatPageData> getEventMessages(int eventId, int afterId);
  Future<EventChatMessage> sendEventMessage(
    int eventId,
    String text,
    String clientId,
  );
}
