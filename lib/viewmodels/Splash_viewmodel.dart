import 'package:flutter/material.dart';
import 'package:firedart/firedart.dart';

class SplashViewModel extends ChangeNotifier {

  Future<bool> checkAuthState() async {
    try {
      print("checkAuthState called");

      // ✅ FIX #1: Use isSignedIn first — firedart's getUser() returns a cached
      // user even when the session has expired, causing false "logged in" results.
      // isSignedIn checks whether a valid token actually exists in the store.
      final bool signedIn = FirebaseAuth.instance.isSignedIn;

      if (!signedIn) {
        print("❌ No active session (not logged in)");
        return false;
      }

      // Double-check by fetching the user — if this throws, token is invalid
      final currentUser = await FirebaseAuth.instance.getUser();
      if (currentUser != null) {
        print("✅ User is logged in → ID: ${currentUser.id}");
        return true;
      } else {
        print("❌ No user found (not logged in)");
        return false;
      }

    } catch (e) {
      // getUser() throws when no token exists — treat as "not logged in"
      print("❌ No active session (not logged in): $e");
      return false;
    }
  }
}