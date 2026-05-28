import 'package:flutter/material.dart';
import '../models/friend_model.dart';
import '../services/friend_service.dart';

class FriendsProvider extends ChangeNotifier {
  final FriendService _service = FriendService();
  String? _error;

  String? get error => _error;

  Stream<List<FriendModel>> getFriends(String userId) =>
      _service.getFriends(userId);

  Future<bool> addFriend(String userId, String friendEmail) async {
    _error = null;
    try {
      await _service.addFriend(userId, friendEmail);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> removeFriend(String friendDocId) async {
    await _service.removeFriend(friendDocId);
    notifyListeners();
  }
}