class FriendDto {
  final int id;
  final int requesterId;
  final int receiverId;
  final String status;
  // ISO-8601 date; a pending request expires 48 hours after it
  final String? createdAt;

  const new({
    required this.id,
    required this.requesterId,
    required this.receiverId,
    required this.status,
    this.createdAt,
  });

  factory FriendDto.fromJson(Map<String, dynamic> json) {
    return FriendDto(
      id: json['id'],
      requesterId: json['requesterId'],
      receiverId: json['receiverId'],
      status: json['status'],
      createdAt: json['createdAt'],
    );
  }

  bool get isAccepted => status == 'ACCEPTED';

  // The friend is whoever of the two is not the parent
  int friendOf(int userId) => requesterId == userId ? receiverId : requesterId;
}
