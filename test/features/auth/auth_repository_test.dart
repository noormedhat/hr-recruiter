import 'package:drift/native.dart';
import 'package:flutter_application_3/core/database/app_database.dart';
import 'package:flutter_application_3/core/security/password_hasher.dart';
import 'package:flutter_application_3/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LocalAuthRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LocalAuthRepository(db, const PasswordHasher(iterations: 1000));
  });

  tearDown(() async {
    await db.close();
  });

  test('register stores a hash and a lower-case email', () async {
    final user = await repo.register(
      fullName: 'Sara',
      email: 'Sara@Test.com',
      password: 'password123',
    );

    expect(user.email, 'sara@test.com');
    expect(user.passwordHash, isNot('password123'));
    expect(user.passwordHash, startsWith('pbkdf2'));
  });

  test('registering the same email twice fails', () async {
    await repo.register(
      fullName: 'Sara',
      email: 'sara@test.com',
      password: 'password123',
    );

    await expectLater(
      repo.register(
        fullName: 'Other',
        email: 'SARA@test.com',
        password: 'password456',
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test('login works with the right password only', () async {
    await repo.register(
      fullName: 'Sara',
      email: 'sara@test.com',
      password: 'password123',
    );

    final user =
        await repo.login(email: 'Sara@test.com', password: 'password123');
    expect(user.fullName, 'Sara');

    await expectLater(
      repo.login(email: 'sara@test.com', password: 'wrong-password'),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      repo.login(email: 'nobody@test.com', password: 'password123'),
      throwsA(isA<AuthException>()),
    );
  });
}