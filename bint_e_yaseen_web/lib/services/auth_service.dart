import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import '../models/user_model.dart';
import '../core/constants/api_paths.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: '573529952777-phrj937jahfstqlmp5a5t7r0o44vs3h6.apps.googleusercontent.com',
    scopes: ['email', 'profile'],
  );

  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
          email: email, password: password);
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  Future<UserCredential> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      await cred.user?.updateDisplayName(name);
      await _firestore.collection(ApiPaths.users).doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'name': name,
        'email': email,
        'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return cred;
    } catch (e) {
      throw Exception('Sign up failed: $e');
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCred =
      await _auth.signInWithCredential(credential);
      final userDoc = await _firestore
          .collection(ApiPaths.users)
          .doc(userCred.user!.uid)
          .get();

      if (!userDoc.exists) {
        await _firestore
            .collection(ApiPaths.users)
            .doc(userCred.user!.uid)
            .set({
          'uid': userCred.user!.uid,
          'name': userCred.user!.displayName ?? 'Google User',
          'email': userCred.user!.email,
          'role': 'customer',
          'photoUrl': userCred.user!.photoURL,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLogin': FieldValue.serverTimestamp(),
        });
      } else {
        await _firestore
            .collection(ApiPaths.users)
            .doc(userCred.user!.uid)
            .update({'lastLogin': FieldValue.serverTimestamp()});
      }
      return userCred;
    } catch (e) {
      throw Exception('Google sign in failed: $e');
    }
  }

  Future<UserCredential?> signInWithFacebook() async {
    try {
      final LoginResult loginResult = await FacebookAuth.instance.login();
      if (loginResult.status == LoginStatus.cancelled) return null;
      if (loginResult.status == LoginStatus.failed) {
        throw Exception('Facebook login failed: ${loginResult.message}');
      }

      final OAuthCredential facebookAuthCredential =
      FacebookAuthProvider.credential(
        loginResult.accessToken!.tokenString,
      );

      final UserCredential userCred =
      await _auth.signInWithCredential(facebookAuthCredential);
      final userData = await FacebookAuth.instance.getUserData(
        fields: "id,name,email,picture.width(200)",
      );

      final userDoc = await _firestore
          .collection(ApiPaths.users)
          .doc(userCred.user!.uid)
          .get();

      if (!userDoc.exists) {
        await _firestore
            .collection(ApiPaths.users)
            .doc(userCred.user!.uid)
            .set({
          'uid': userCred.user!.uid,
          'name': userData['name'] ??
              userCred.user!.displayName ??
              'Facebook User',
          'email': userData['email'] ?? userCred.user!.email,
          'role': 'customer',
          'photoUrl': userData['picture']?['data']?['url'],
          'createdAt': FieldValue.serverTimestamp(),
          'lastLogin': FieldValue.serverTimestamp(),
        });
      } else {
        await _firestore
            .collection(ApiPaths.users)
            .doc(userCred.user!.uid)
            .update({'lastLogin': FieldValue.serverTimestamp()});
      }
      return userCred;
    } catch (e) {
      throw Exception('Facebook sign in failed: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await FacebookAuth.instance.logOut();
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception('Failed to send reset email: $e');
    }
  }

  Future<String?> getUserRole(String uid) async {
    try {
      final doc =
      await _firestore.collection(ApiPaths.users).doc(uid).get();
      return doc.data()?['role'] as String?;
    } catch (e) {
      return null;
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc =
      await _firestore.collection(ApiPaths.users).doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}