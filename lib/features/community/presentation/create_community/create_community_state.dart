import '../../domain/community.dart';
import '../../domain/community_icon.dart';

class CreateCommunityState {
  const CreateCommunityState({
    this.name = '',
    this.description = '',
    this.topic = '',
    this.limit = '',
    this.icon,
    this.uploadedIconUrl,
    this.canCreate = false,
    this.isCheckingPermission = true,
    this.isSubmitting = false,
    this.permissionError,
    this.error,
    this.createdCommunity,
  });

  final String name;
  final String description;
  final String topic;
  final String limit;
  final CommunityIcon? icon;
  final String? uploadedIconUrl;
  final bool canCreate;
  final bool isCheckingPermission;
  final bool isSubmitting;
  final Object? permissionError;
  final Object? error;
  final Community? createdCommunity;

  CreateCommunityState copyWith({
    String? name,
    String? description,
    String? topic,
    String? limit,
    CommunityIcon? icon,
    String? uploadedIconUrl,
    bool clearIcon = false,
    bool? canCreate,
    bool? isCheckingPermission,
    bool? isSubmitting,
    Object? permissionError,
    Object? error,
    Community? createdCommunity,
  }) => CreateCommunityState(
    name: name ?? this.name,
    description: description ?? this.description,
    topic: topic ?? this.topic,
    limit: limit ?? this.limit,
    icon: clearIcon ? null : icon ?? this.icon,
    uploadedIconUrl: clearIcon ? null : uploadedIconUrl ?? this.uploadedIconUrl,
    canCreate: canCreate ?? this.canCreate,
    isCheckingPermission: isCheckingPermission ?? this.isCheckingPermission,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    permissionError: permissionError,
    error: error,
    createdCommunity: createdCommunity ?? this.createdCommunity,
  );
}
