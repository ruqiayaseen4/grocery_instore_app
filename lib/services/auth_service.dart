import 'package:flutter/foundation.dart';

// ── Firedart: import each sub-library explicitly to avoid type conflicts ──────
import 'package:firedart/auth/firebase_auth.dart';       // FirebaseAuth
import 'package:firedart/auth/user_gateway.dart';        // User  ← correct location
import 'package:firedart/firestore/firestore.dart';      // Firestore

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Firestore _firestore = Firestore.instance;

  // firedart has NO currentUser getter — use isSignedIn instead
  bool get isSignedIn => _auth.isSignedIn;

  Future<User?> getCurrentUser() async {
    try {
      if (!_auth.isSignedIn) return null;
      return await _auth.getUser();
    } catch (e) {
      debugPrint('❌ getUser failed: $e');
      return null;
    }
  }

  String? get currentUserId {
    try {
      return _auth.isSignedIn ? _auth.userId : null;
    } catch (_) {
      return null;
    }
  }

  Future<User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final User user = await _auth.signIn(email, password);
      debugPrint('✅ Sign In successful: ${user.email}');
      return user;
    } catch (e) {
      debugPrint('❌ Sign in failed: $e');
      rethrow;
    }
  }

  Future<User?> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final User user = await _auth.signUp(email, password);
      await _firestore.collection('users').document(user.id).set({
        'name': name,
        'email': email,
        'role': role,
        'createdAt': DateTime.now().toIso8601String(),
        'uid': user.id,
      });
      debugPrint('✅ Sign Up successful: ${user.email}');
      return user;
    } catch (e) {
      debugPrint('❌ Sign up failed: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      _auth.signOut(); // synchronous in firedart
      debugPrint('✅ Sign Out successful');
    } catch (e) {
      debugPrint('❌ Sign out failed: $e');
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.resetPassword(email);
      debugPrint('✅ Password reset email sent to $email');
    } catch (e) {
      debugPrint('❌ Password reset failed: $e');
      rethrow;
    }
  }

  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').document(uid).get();
      return doc['role'] as String?;
    } catch (e) {
      debugPrint('❌ Error fetching role: $e');
      return null;
    }
  }
}