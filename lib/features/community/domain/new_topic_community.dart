class NewTopicCommunity {
  const NewTopicCommunity({
    required this.name,
    required this.topic,
    required this.memberLimit,
    this.description,
    this.iconUrl,
  });

  final String name;
  final String topic;
  final int memberLimit;
  final String? description;
  final String? iconUrl;
}
