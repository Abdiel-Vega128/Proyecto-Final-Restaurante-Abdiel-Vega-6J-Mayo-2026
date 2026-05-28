class FriendModel {
  final String id;
  final String userId;       // owner of the friend list
  final String friendId;
  final String friendName;
  final String friendEmail;
  final String friendPhone;
  final String friendPhotoUrl;
  final DateTime createdAt;

  FriendModel({
    required this.id,
    required this.userId,
    required this.friendId,
    required this.friendName,
    required this.friendEmail,
    this.friendPhone = '',
    this.friendPhotoUrl = '',
    required this.createdAt,
  });

  factory FriendModel.fromMap(Map<String, dynamic> map, String id) {
    return FriendModel(
      id: id,
      userId: map['userId'] ?? '',
      friendId: map['friendId'] ?? '',
      friendName: map['friendName'] ?? '',
      friendEmail: map['friendEmail'] ?? '',
      friendPhone: map['friendPhone'] ?? '',
      friendPhotoUrl: map['friendPhotoUrl'] ?? '',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'friendId': friendId,
      'friendName': friendName,
      'friendEmail': friendEmail,
      'friendPhone': friendPhone,
      'friendPhotoUrl': friendPhotoUrl,
      'createdAt': createdAt,
    };
  }
}