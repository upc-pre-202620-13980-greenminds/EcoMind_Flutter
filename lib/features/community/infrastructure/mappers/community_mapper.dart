import '../../domain/community.dart';

Community communityFromJson(Map<String, dynamic> json) => Community(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  locality: json['locality'] as String? ?? '',
  iconUrl: json['icon_url'] as String?,
  type: json['type'] as String? ?? 'LOCAL',
  topic: json['topic'] as String?,
  memberLimit: (json['member_limit'] as num?)?.toInt(),
  createdBy: (json['created_by'] as num?)?.toInt(),
);
