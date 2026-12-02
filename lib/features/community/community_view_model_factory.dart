import 'application/can_create_community_events_use_case.dart';
import 'application/can_create_topic_community_use_case.dart';
import 'application/cancel_event_group_use_case.dart';
import 'application/create_community_event_use_case.dart';
import 'application/create_community_goal_use_case.dart';
import 'application/create_topic_community_use_case.dart';
import 'application/delete_community_event_use_case.dart';
import 'application/get_community_achievements_use_case.dart';
import 'application/get_community_creator_name_use_case.dart';
import 'application/get_community_directory_use_case.dart';
import 'application/get_community_goal_panel_use_case.dart';
import 'application/get_community_posts_use_case.dart';
import 'application/get_current_locality_use_case.dart';
import 'application/get_event_messages_use_case.dart';
import 'application/get_event_participation_use_case.dart';
import 'application/get_post_reactions_use_case.dart';
import 'application/get_saved_community_locality_use_case.dart';
import 'application/get_topic_community_directory_use_case.dart';
import 'application/join_community_goal_use_case.dart';
import 'application/join_community_use_case.dart';
import 'application/leave_community_use_case.dart';
import 'application/leave_event_use_case.dart';
import 'application/open_community_app_settings_use_case.dart';
import 'application/open_community_location_settings_use_case.dart';
import 'application/register_for_event_use_case.dart';
import 'application/remove_post_reaction_use_case.dart';
import 'application/save_community_locality_use_case.dart';
import 'application/send_event_message_use_case.dart';
import 'application/set_post_reaction_use_case.dart';
import 'application/upload_community_icon_use_case.dart';
import 'application/upload_event_image_use_case.dart';
import 'domain/community.dart';
import 'domain/community_repository.dart';
import 'domain/community_location_repository.dart';
import 'domain/community_locality_repository.dart';
import 'domain/event_participation.dart';
import 'presentation/community_home_view_model.dart';
import 'presentation/community_content_view_model.dart';
import 'presentation/community_events_view_model.dart';
import 'presentation/event_actions_view_model.dart';
import 'presentation/event_chat_view_model.dart';
import 'presentation/post_reactions_view_model.dart';
import 'presentation/community_goal_view_model.dart';
import 'presentation/create_event/create_event_view_model.dart';
import 'presentation/create_community/create_community_view_model.dart';

class CommunityViewModelFactory {
  const CommunityViewModelFactory({
    required this.repository,
    this.locationRepository,
    this.localityRepository,
  });
  final CommunityRepository repository;
  final CommunityLocationRepository? locationRepository;
  final CommunityLocalityRepository? localityRepository;

  CommunityHomeViewModel home() => CommunityHomeViewModel(
    getDirectory: GetCommunityDirectoryUseCase(repository: repository),
    getTopics: GetTopicCommunityDirectoryUseCase(repository: repository),
    getCreatorName: GetCommunityCreatorNameUseCase(repository: repository),
    canCreate: CanCreateTopicCommunityUseCase(repository: repository),
    joinCommunity: JoinCommunityUseCase(repository: repository),
    leaveCommunity: LeaveCommunityUseCase(repository: repository),
    getCurrentLocality: locationRepository == null
        ? null
        : GetCurrentLocalityUseCase(repository: locationRepository!),
    getSavedLocality: localityRepository == null
        ? null
        : GetSavedCommunityLocalityUseCase(repository: localityRepository!),
    saveLocality: localityRepository == null
        ? null
        : SaveCommunityLocalityUseCase(repository: localityRepository!),
    openAppSettings: locationRepository == null
        ? null
        : OpenCommunityAppSettingsUseCase(repository: locationRepository!),
    openLocationSettings: locationRepository == null
        ? null
        : OpenCommunityLocationSettingsUseCase(repository: locationRepository!),
  );
  CommunityContentViewModel content(int id) => CommunityContentViewModel(
    communityId: id,
    getAchievements: GetCommunityAchievementsUseCase(repository: repository),
    getPosts: GetCommunityPostsUseCase(repository: repository),
  );
  CommunityEventsViewModel events({int? communityId, bool mine = false}) =>
      CommunityEventsViewModel(
        communityId: communityId,
        mine: mine,
        getParticipation: GetEventParticipationUseCase(repository: repository),
        canCreate: CanCreateCommunityEventsUseCase(repository: repository),
      );
  EventActionsViewModel eventActions() => EventActionsViewModel(
    register: RegisterForEventUseCase(repository: repository),
    leaveEvent: LeaveEventUseCase(repository: repository),
    cancelGroup: CancelEventGroupUseCase(repository: repository),
    deleteEvent: DeleteCommunityEventUseCase(repository: repository),
  );
  EventChatViewModel chat(EventParticipation item) => EventChatViewModel(
    item: item,
    getMessages: GetEventMessagesUseCase(repository: repository),
    sendMessage: SendEventMessageUseCase(repository: repository),
  );
  PostReactionsViewModel reactions(int postId) => PostReactionsViewModel(
    postId: postId,
    getReactions: GetPostReactionsUseCase(repository: repository),
    setReaction: SetPostReactionUseCase(repository: repository),
    removeReaction: RemovePostReactionUseCase(repository: repository),
  );
  CreateEventViewModel createEvent(int communityId) => CreateEventViewModel(
    communityId: communityId,
    checkCreationPermission: CanCreateCommunityEventsUseCase(
      repository: repository,
    ),
    createEvent: CreateCommunityEventUseCase(repository: repository),
    uploadImage: UploadEventImageUseCase(repository: repository),
  );
  CreateCommunityViewModel createCommunity() => CreateCommunityViewModel(
    checkPermission: CanCreateTopicCommunityUseCase(repository: repository),
    createCommunity: CreateTopicCommunityUseCase(repository: repository),
    uploadIcon: UploadCommunityIconUseCase(repository: repository),
  );
  CommunityGoalViewModel goal(Community community) => CommunityGoalViewModel(
    communityId: community.id,
    isTopicCommunity: community.isTopic,
    getPanel: GetCommunityGoalPanelUseCase(repository: repository),
    createGoal: CreateCommunityGoalUseCase(repository: repository),
    joinGoal: JoinCommunityGoalUseCase(repository: repository),
  );
}
