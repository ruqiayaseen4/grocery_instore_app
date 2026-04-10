import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Firedart User — import from user_gateway directly (NOT firedart.dart barrel)
import 'package:firedart/auth/user_gateway.dart' show User;

import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _currentUser;

  static const _rememberedEmailKey = 'remembered_email';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get currentUser => _currentUser;

  // ── firedart has NO currentUser getter → use isSignedIn from AuthService ──
  bool get isLoggedIn => _authService.isSignedIn;

  // ─── SIGN IN ───────────────────────────────────────────────────────────────
  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final User? user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user == null) {
        _errorMessage = 'Sign in failed. Please check your credentials.';
        _setLoading(false);
        return false;
      }

      final String? role = await _authService.getUserRole(user.id);

      _currentUser = UserModel(
        uid: user.id,
        name: user.displayName ?? email.split('@').first,
        email: user.email ?? email,
        role: role ?? 'staff',
        createdAt: DateTime.now(),
      );

      debugPrint('✅ ViewModel: Signed in — uid: ${user.id}, role: ${_currentUser?.role}');
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      debugPrint('❌ ViewModel signIn error: $e');
      _setLoading(false);
      return false;
    }
  }

  // ─── SIGN UP ───────────────────────────────────────────────────────────────
  Future<bool> signUp(String name, String email, String password, String role) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final User? user = await _authService.signUpWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      if (user == null) {
        _errorMessage = 'Sign up failed. Please try again.';
        _setLoading(false);
        return false;
      }

      _currentUser = UserModel(
        uid: user.id,
        name: name,
        email: user.email ?? email,
        role: role,
        createdAt: DateTime.now(),
      );

      debugPrint('✅ ViewModel: Sign up successful — uid: ${user.id}');
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      debugPrint('❌ ViewModel signUp error: $e');
      _setLoading(false);
      return false;
    }
  }

  // ─── FORGOT PASSWORD ───────────────────────────────────────────────────────
  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.sendPasswordResetEmail(email);
      debugPrint('✅ ViewModel: Password reset email sent');
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      debugPrint('❌ ViewModel forgotPassword error: $e');
      _setLoading(false);
      return false;
    }
  }

  // ─── SIGN OUT ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _currentUser = null;
      debugPrint('✅ ViewModel: Sign out successful');
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      debugPrint('❌ ViewModel signOut error: $e');
    } finally {
      _setLoading(false);
    }
  }

  // ─── REMEMBER ME ──────────────────────────────────────────────────────────
  Future<void> saveRememberedEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_rememberedEmailKey, email);
  }

  Future<String?> getRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_rememberedEmailKey);
  }

  Future<void> clearRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_rememberedEmailKey);
  }

  // ─── HELPERS ──────────────────────────────────────────────────────────────
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _parseError(String error) {
    if (error.contains('INVALID_PASSWORD') || error.contains('wrong-password')) {
      return 'Incorrect password. Please try again.';
    }
    if (error.contains('EMAIL_NOT_FOUND') || error.contains('user-not-found')) {
      return 'No account found with this email.';
    }
    if (error.contains('EMAIL_EXISTS') || error.contains('email-already-in-use')) {
      return 'An account already exists with this email.';
    }
    if (error.contains('INVALID_EMAIL') || error.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }
    if (error.contains('WEAK_PASSWORD') || error.contains('weak-password')) {
      return 'Password is too weak. Use at least 6 characters.';
    }
    if (error.contains('TOO_MANY_ATTEMPTS') || error.contains('too-many-requests')) {
      return 'Too many attempts. Please try again later.';
    }
    if (error.contains('USER_DISABLED')) {
      return 'This account has been disabled. Contact your administrator.';
    }
    if (error.contains('SocketException') || error.contains('network')) {
      return 'Network error. Please check your connection.';
    }
    return 'Something went wrong. Please try again.';
  }
}