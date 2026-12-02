enum PostReactionType {
  like,
  love,
  funny,
  surprise,
  sad,
  angry;

  String get value => name;
  String get imagePath => 'assets/images/$name.png';

  static PostReactionType fromValue(String value) =>
      values.firstWhere((type) => type.value == value.toLowerCase());
}

class PostReactions {
  PostReactions({required Map<PostReactionType, int> counts, this.ownReaction})
    : counts = Map.unmodifiable(counts);

  final Map<PostReactionType, int> counts;
  final PostReactionType? ownReaction;

  int get total => counts.values.fold(0, (total, count) => total + count);
}
