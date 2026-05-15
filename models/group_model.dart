class GroupModel {
  final String groupId;
  final String name;
  final String? photoUrl;
  final List<String> members;
  final String lastMessage;
  final DateTime lastMessageTime;

  GroupModel({
    required this.groupId,
    required this.name,
    this.photoUrl,
    required this.members,
    this.lastMessage = '',
    required this.lastMessageTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'groupId': groupId,
      'name': name,
      'photoUrl': photoUrl,
      'members': members,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime.millisecondsSinceEpoch,
    };
  }

  factory GroupModel.fromMap(Map<String, dynamic> map) {
    return GroupModel(
      groupId: map['groupId'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'],
      members: List<String>.from(map['members'] ?? []),
      lastMessage: map['lastMessage'] ?? '',
      lastMessageTime: DateTime.fromMillisecondsSinceEpoch(map['lastMessageTime'] ?? 0),
    );
  }
}
