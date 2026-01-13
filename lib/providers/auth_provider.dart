import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isAdmin = false;

  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;

  // demo: admin cố định
  Future<bool> login(String email, String password) async {
    _isLoggedIn = true;
    _isAdmin = email.trim().toLowerCase() == 'admin@gmail.com';
    notifyListeners();
    return true;
  }

  // demo: đăng ký xong là user thường
  Future<bool> register(String email, String password) async {
    _isLoggedIn = true;
    _isAdmin = false;
    notifyListeners();
    return true;
  }

  void logout() {
    _isLoggedIn = false;
    _isAdmin = false;
    notifyListeners();
  }
}
