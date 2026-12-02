import '../domain/community.dart';
import '../domain/community_directory_repository.dart';
import '../domain/new_topic_community.dart';

class CreateTopicCommunityUseCase {
  const CreateTopicCommunityUseCase({required this.repository});

  final CommunityDirectoryRepository repository;

  Future<Community> execute(NewTopicCommunity community) {
    if (community.name.trim().isEmpty ||
        community.topic.trim().isEmpty ||
        community.memberLimit < 1 ||
        community.memberLimit > 2147483647) {
      throw const FormatException(
        'Completa el nombre, el tópico y un límite de miembros válido mayor que cero.',
      );
    }
    final description = community.description?.trim();
    return repository.createTopicCommunity(
      NewTopicCommunity(
        name: community.name.trim(),
        topic: community.topic.trim(),
        memberLimit: community.memberLimit,
        description: description == null || description.isEmpty
            ? null
            : description,
        iconUrl: community.iconUrl,
      ),
    );
  }
}
