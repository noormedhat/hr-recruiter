import '../../../core/database/app_database.dart';
import '../../../core/security/password_hasher.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Contract used by the UI layer. Another backend can implement it later
/// without touching the screens.
abstract class AuthRepository {
  Future<User> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<User> login({required String email, required String password});

  Future<User?> findById(int id);
}

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._db, this._hasher);

  final AppDatabase _db;
  final PasswordHasher _hasher;

  @override
  Future<User> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    final existing = await _findByEmail(normalizedEmail);
    if (existing != null) {
      throw const AuthException('This email is already registered.');
    }

    final passwordHash = await _hasher.hashAsync(password);
    final id = await _db.into(_db.users).insert(
          UsersCompanion.insert(
            fullName: fullName.trim(),
            email: normalizedEmail,
            passwordHash: passwordHash,
          ),
        );

    return (_db.select(_db.users)..where((u) => u.id.equals(id))).getSingle();
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final user = await _findByEmail(email.trim().toLowerCase());

    // Same message for unknown email and wrong password on purpose.
    const failure = AuthException('Invalid email or password.');
    if (user == null) throw failure;

    final ok = await _hasher.verifyAsync(password, user.passwordHash);
    if (!ok) throw failure;

    return user;
  }

  @override
  Future<User?> findById(int id) {
    return (_db.select(_db.users)..where((u) => u.id.equals(id)))
        .getSingleOrNull();
  }

  Future<User?> _findByEmail(String email) {
    return (_db.select(_db.users)..where((u) => u.email.equals(email)))
        .getSingleOrNull();
  }
}