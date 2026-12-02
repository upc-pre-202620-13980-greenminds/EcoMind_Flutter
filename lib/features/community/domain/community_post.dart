class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.content,
    required this.likes,
    this.authorId,
    this.authorName,
    this.imageUrl,
    this.createdAt,
  });

  final int id;
  final String content;
  final int likes;
  final int? authorId;
  final String? authorName;
  final String? imageUrl;
  final DateTime? createdAt;
}
