import 'community.dart';
import 'community_icon.dart';
import 'new_topic_community.dart';

abstract class CommunityDirectoryRepository {
  Future<bool> canCreateTopicCommunity();
  Future<CommunityDirectory> getTopicDirectory();
  Future<String> uploadCommunityIcon(CommunityIcon icon);
  Future<Community> createTopicCommunity(NewTopicCommunity community);
}
