import 'package:firedart/firedart.dart';  // Exports Token and TokenStore
import 'package:hive/hive.dart';

/// Custom persistent TokenStore for Firedart using Hive.
/// Keeps the user logged in across app restarts on desktop.
class HiveTokenStore extends TokenStore {
  static const String _boxName = 'firedart_auth_tokens';
  static const String _tokenKey = 'auth_token';

  final Box _box;

  HiveTokenStore._(this._box);

  /// Factory constructor – opens the Hive box
  static Future<HiveTokenStore> create() async {
    final box = await Hive.openBox(_boxName);
    return HiveTokenStore._(box);
  }

  @override
  Token? read() {
    final map = _box.get(_tokenKey) as Map<dynamic, dynamic>?;
    if (map == null || map.isEmpty) {
      return null;
    }

    try {
      return Token.fromMap(Map<String, dynamic>.from(map));
    } catch (e) {
      // Remove or comment out print in production code
      // print('Failed to parse stored token: $e');
      return null;
    }
  }

  @override
  void write(Token? token) {
    if (token == null) {
      _box.delete(_tokenKey);
    } else {
      _box.put(_tokenKey, token.toMap());
    }
  }

  @override
  void delete() {
    _box.delete(_tokenKey);
  }

  @override
  void clear() {
    _box.clear();
  }
}