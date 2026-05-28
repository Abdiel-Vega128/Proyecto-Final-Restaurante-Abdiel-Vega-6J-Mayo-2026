import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/friend_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class FriendService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<FriendModel>> getFriends(String userId) {
    return _db
        .collection(AppConstants.friendsCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => FriendModel.fromMap(d.data(), d.id)).toList());
  }

  Future<void> addFriend(String userId, String friendEmail) async {
    // Find user by email
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .where('email', isEqualTo: friendEmail)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) throw Exception('Usuario no encontrado');

    final friendDoc = snap.docs.first;
    final friend = UserModel.fromMap(friendDoc.data(), friendDoc.id);

    if (friend.id == userId) throw Exception('No puedes agregarte a ti mismo');

    // Check if already friends
    final existing = await _db
        .collection(AppConstants.friendsCollection)
        .where('userId', isEqualTo: userId)
        .where('friendId', isEqualTo: friend.id)
        .get();

    if (existing.docs.isNotEmpty) throw Exception('Ya es tu amigo');

    final friendModel = FriendModel(
      id: '',
      userId: userId,
      friendId: friend.id,
      friendName: friend.name,
      friendEmail: friend.email,
      friendPhone: friend.phone,
      friendPhotoUrl: friend.photoUrl,
      createdAt: DateTime.now(),
    );

    await _db
        .collection(AppConstants.friendsCollection)
        .add(friendModel.toMap());
  }

  Future<void> removeFriend(String friendDocId) async {
    await _db
        .collection(AppConstants.friendsCollection)
        .doc(friendDocId)
        .delete();
  }
}