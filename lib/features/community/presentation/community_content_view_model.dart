import 'package:flutter/foundation.dart';

import '../application/get_community_achievements_use_case.dart';
import '../application/get_community_posts_use_case.dart';
import '../domain/community_achievement.dart';
import '../domain/community_post.dart';

enum CommunitySection { awards, events, news }

class CommunityContentViewModel extends ChangeNotifier {
  CommunityContentViewModel({
    required this.communityId,
    required this.getAchievements,
    required this.getPosts,
  });
  final int communityId;
  final GetCommunityAchievementsUseCase getAchievements;
  final GetCommunityPostsUseCase getPosts;
  CommunitySection section = CommunitySection.events;
  Future<List<CommunityAchievement>>? awards;
  Future<List<CommunityPost>>? news;
  final reactionCounts = <int, int>{};
  bool _disposed = false;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void selectSection(CommunitySection value) {
    section = value;
    if (value == CommunitySection.awards) {
      awards ??= getAchievements.execute(communityId);
    }
    if (value == CommunitySection.news) news ??= getPosts.execute(communityId);
    _notify();
  }

  void updateReactions(int postId, int total) {
    reactionCounts[postId] = total;
    _notify();
  }

  void onEventCreated() {
    section = CommunitySection.events;
    news = null;
    _notify();
  }

  Future<void> refresh() async {
    if (_disposed || section == CommunitySection.events) return;
    final Future<Object?> request;
    if (section == CommunitySection.awards) {
      awards = getAchievements.execute(communityId);
      request = awards!;
    } else {
      reactionCounts.clear();
      news = getPosts.execute(communityId);
      request = news!;
    }
    _notify();
    try {
      await request;
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
