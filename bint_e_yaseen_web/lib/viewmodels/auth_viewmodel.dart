import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthViewModel() {
    // Listen to auth state changes
    _authService.authStateChanges().listen((user) async {
      if (user != null) {
        await _loadUserData(user.uid);
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserData(String uid) async {
    final userData = await _authService.getUserData(uid);
    if (userData != null) {
      _currentUser = userData;
      notifyListeners();
    }
  }

  // Sign In
  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _clearError();
    try {
      final cred = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (cred.user != null) {
        final role = await _authService.getUserRole(cred.user!.uid) ?? 'customer';
        _currentUser = UserModel(
          uid: cred.user!.uid,
          name: cred.user!.displayName ?? 'User',
          email: cred.user!.email!,
          role: role,
        );
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Sign Up
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final cred = await _authService.signUpWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
      );

      if (cred.user != null) {
        _currentUser = UserModel(
          uid: cred.user!.uid,
          name: name,
          email: email,
          role: 'customer',
        );
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Forgot Password
  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Google Sign In
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _clearError();
    try {
      final cred = await _authService.signInWithGoogle();
      if (cred?.user != null) {
        final role = await _authService.getUserRole(cred!.user!.uid) ?? 'customer';
        _currentUser = UserModel(
          uid: cred.user!.uid,
          name: cred.user!.displayName ?? 'Google User',
          email: cred.user!.email!,
          role: role,
        );
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Facebook Sign In
  Future<bool> signInWithFacebook() async {
    _setLoading(true);
    _clearError();
    try {
      final cred = await _authService.signInWithFacebook();
      if (cred?.user != null) {
        final role = await _authService.getUserRole(cred!.user!.uid) ?? 'customer';
        _currentUser = UserModel(
          uid: cred.user!.uid,
          name: cred.user!.displayName ?? 'Facebook User',
          email: cred.user!.email!,
          role: role,
        );
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }
}