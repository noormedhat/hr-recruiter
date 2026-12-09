import 'package:flutter_application_3/core/security/password_hasher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const hasher = PasswordHasher(iterations: 1000);

  test('accepts the correct password and rejects a wrong one', () {
    final stored = hasher.hash('correct horse');

    expect(hasher.verify('correct horse', stored), isTrue);
    expect(hasher.verify('wrong horse', stored), isFalse);
  });

  test('the same password gets a different hash each time', () {
    expect(hasher.hash('password123'), isNot(hasher.hash('password123')));
  });

  test('a malformed stored value is rejected instead of crashing', () {
    expect(hasher.verify('x', 'not-a-hash'), isFalse);
    expect(hasher.verify('x', r'pbkdf2$abc$def$ghi'), isFalse);
  });
}