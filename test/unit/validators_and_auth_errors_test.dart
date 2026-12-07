import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus/services/auth_service.dart';
import 'package:smart_campus/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validateEmail rejects empty and invalid formats and accepts valid', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('not-an-email'), isNotNull);
      expect(Validators.validateEmail('student@'), isNotNull);
      expect(Validators.validateEmail('mostafa@university.edu'), isNull);
    });

    test('validatePassword enforces minimum length when required', () {
      expect(Validators.validatePassword(''), isNotNull);
      expect(Validators.validatePassword('12345'), isNotNull);
      expect(Validators.validatePassword('123456'), isNull);
      expect(
        Validators.validatePassword('123', requireMinLength: false),
        isNull,
      );
    });

    test('validateConfirmPassword checks equality', () {
      expect(Validators.validateConfirmPassword('', 'secret1'), isNotNull);
      expect(
        Validators.validateConfirmPassword('secret2', 'secret1'),
        isNotNull,
      );
      expect(Validators.validateConfirmPassword('secret1', 'secret1'), isNull);
    });

    test('validateName enforces non-empty and >= 2 chars', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('A'), isNotNull);
      expect(Validators.validateName('Mostafa Karam'), isNull);
    });

    test('validateOptionalImageUrl allows blank and valid http/https URLs', () {
      expect(Validators.validateOptionalImageUrl(''), isNull);
      expect(Validators.validateOptionalImageUrl('   '), isNull);
      expect(Validators.validateOptionalImageUrl('ftp://bad.org/a.png'), isNotNull);
      expect(Validators.validateOptionalImageUrl('not a url'), isNotNull);
      expect(
        Validators.validateOptionalImageUrl('https://example.com/avatar.jpg'),
        isNull,
      );
    });
  });

  group('FirebaseAuthService error mapping', () {
    test('maps standard FirebaseAuth error codes to friendly messages', () {
      expect(
        FirebaseAuthService.mapFirebaseAuthError('wrong-password'),
        contains('Incorrect password'),
      );
      expect(
        FirebaseAuthService.mapFirebaseAuthError('invalid-email'),
        contains('invalid'),
      );
      expect(
        FirebaseAuthService.mapFirebaseAuthError('email-already-in-use'),
        contains('already registered'),
      );
      expect(
        FirebaseAuthService.mapFirebaseAuthError('weak-password'),
        contains('too weak'),
      );
      expect(
        FirebaseAuthService.mapFirebaseAuthError('network-request-failed'),
        contains('Network connection'),
      );
      expect(
        FirebaseAuthService.mapFirebaseAuthError('user-not-found'),
        contains('No account'),
      );
    });
  });
}
