import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/storage/persistence_sanitizer.dart';

void main() {
  test('passwords OTPs and payment secrets are never persisted', () {
    final result = PersistenceSanitizer.userRecord({
      'id': 6,
      'name': 'User',
      'password': 'secret',
      'confirmPassword': 'secret',
      'otp': '123456',
      'cardNumber': '4111111111111111',
      'cvv': '123',
    });

    expect(result, {'id': 6, 'name': 'User'});
  });
}
