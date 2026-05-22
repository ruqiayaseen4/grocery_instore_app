import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class ProfileViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? get currentUser {
    // You can connect this with AuthViewModel if needed
    return null; // Placeholder - update later if required
  }
}