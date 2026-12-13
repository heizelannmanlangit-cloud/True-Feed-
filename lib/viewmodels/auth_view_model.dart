// Checks the login form and shows errors.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _service = AuthService();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      _errorMessage = 'Enter your email and password.';
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.login(email, password);
    } on FirebaseAuthException catch (e) {
      _errorMessage = friendlyAuthError(e);
    } catch (e) {
      _errorMessage = 'Something went wrong. Try again.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    if (name.trim().isEmpty) {
      _errorMessage = 'Enter your name.';
      notifyListeners();
      return;
    }
    if (!email.contains('@')) {
      _errorMessage = 'Enter a valid email.';
      notifyListeners();
      return;
    }
    if (password.length < 6) {
      _errorMessage = 'Password must be at least 6 characters.';
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.register(name, email, password);
    } on FirebaseAuthException catch (e) {
      _errorMessage = friendlyAuthError(e);
    } catch (e) {
      _errorMessage = 'Something went wrong. Try again.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _service.logout();
  }
}
