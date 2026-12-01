class QuestMember {
  const QuestMember({
    required this.id,
    required this.userId,
    required this.status,
    required this.role,
  });
  factory QuestMember.fromJson(Map<String, dynamic> json) => QuestMember(
    id: json['id'] as int,
    userId: json['userId'] as int,
    status: json['status'] as String,
    role: json['role'] as String,
  );
  final int id;
  final int userId;
  final String status;
  final String role;
  bool get isVisible => status == 'ACCEPTED' || status == 'PENDING';
}

class QuestParty {
  QuestParty.fromJson(Map<String, dynamic> json)
    : sessionId = json['session']?['id'] as int?,
      questId = json['session']?['questId'] as int?,
      status = json['session']?['status'] as String?,
      members = (json['members'] as List)
          .map((e) => QuestMember.fromJson(e))
          .toList(),
      currentMember = json['currentMember'] == null
          ? null
          : QuestMember.fromJson(json['currentMember']),
      permissions = Map<String, dynamic>.from(json['permissions']),
      unavailableUserIds = (json['unavailableUserIds'] as List? ?? [])
          .cast<int>()
          .toSet();
  final int? sessionId;
  final int? questId;
  final String? status;
  final List<QuestMember> members;
  final QuestMember? currentMember;
  final Map<String, dynamic> permissions;
  final Set<int> unavailableUserIds;
  bool get isEnrolled => currentMember?.status == 'ACCEPTED';
  bool get isOwner => isEnrolled && currentMember?.role == 'OWNER';
  bool allows(String permission) => permissions[permission] == true;
}

class QuestInvitation {
  QuestInvitation.fromJson(Map<String, dynamic> json)
    : memberId = json['memberId'] as int,
      questId = json['questId'] as int,
      title = json['questTitle'] as String,
      organizerId = json['organizerUserId'] as int;
  final int memberId;
  final int questId;
  final String title;
  final int organizerId;
}

class QuestPerson {
  const QuestPerson(this.id, {this.name, this.avatar});
  final int id;
  final String? name;
  final String? avatar;
}
