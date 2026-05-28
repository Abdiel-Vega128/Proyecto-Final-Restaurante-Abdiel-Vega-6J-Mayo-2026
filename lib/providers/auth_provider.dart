import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.role == 'admin';

  Future<bool> signIn(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _service.signIn(email, password);
      _loading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _error = _parseError(e.toString());
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(
      {required String name,
      required String email,
      required String password}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _service.register(
          name: name, email: email, password: password);
      _loading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _error = _parseError(e.toString());
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _service.signOut();
    _user = null;
    notifyListeners();
  }

  Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    _loading = true;
    notifyListeners();
    try {
      await _service.changePassword(currentPassword, newPassword);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseError(e.toString());
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(UserModel updated) async {
    await _service.updateUser(updated);
    _user = updated;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    if (_user == null) return;
    _user = await _service.getUserById(_user!.id);
    notifyListeners();
  }

  String _parseError(String e) {
    if (e.contains('user-not-found')) return 'Usuario no encontrado';
    if (e.contains('wrong-password')) return 'Contraseña incorrecta';
    if (e.contains('email-already-in-use')) return 'El correo ya está en uso';
    if (e.contains('weak-password')) return 'Contraseña muy débil';
    if (e.contains('invalid-email')) return 'Correo inválido';
    return 'Error desconocido';
  }
}