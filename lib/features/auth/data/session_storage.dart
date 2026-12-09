import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which user is signed in. Only the user id is stored,
/// never the password.
class SessionStorage {
  SessionStorage(this._prefs);

  static const _key = 'current_user_id';

  final SharedPreferences _prefs;

  int? read() => _prefs.getInt(_key);

  Future<void> save(int userId) => _prefs.setInt(_key, userId);

  Future<void> clear() => _prefs.remove(_key);
}