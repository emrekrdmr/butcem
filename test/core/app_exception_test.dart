import 'package:butcem/core/errors/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirebaseErrorMapper.fromCode', () {
    test('bilinen Auth hata kodlarını AuthException olarak eşler', () {
      final invalidEmail = FirebaseErrorMapper.fromCode('invalid-email');
      expect(invalidEmail, isA<AuthException>());
      expect(invalidEmail.code, 'invalid-email');
      expect(invalidEmail.message, contains('e-posta'));

      final wrongPass = FirebaseErrorMapper.fromCode('wrong-password');
      expect(wrongPass, isA<AuthException>());
      expect(wrongPass.code, 'invalid-credential');

      final emailInUse = FirebaseErrorMapper.fromCode('email-already-in-use');
      expect(emailInUse, isA<AuthException>());
    });

    test('Firestore yetki, bulunamadı, ağ ve transaction kodlarını eşler', () {
      expect(
        FirebaseErrorMapper.fromCode('permission-denied'),
        isA<PermissionException>(),
      );
      expect(
        FirebaseErrorMapper.fromCode('not-found'),
        isA<NotFoundException>(),
      );
      expect(
        FirebaseErrorMapper.fromCode('unavailable'),
        isA<NetworkException>(),
      );
      expect(
        FirebaseErrorMapper.fromCode('aborted'),
        isA<TransactionException>(),
      );
    });

    test('bilinmeyen veya boş kodlarda UnknownAppException fallback döndürür', () {
      final unknown = FirebaseErrorMapper.fromCode('some-unknown-code');
      expect(unknown, isA<UnknownAppException>());
      expect(unknown.code, 'some-unknown-code');
      expect(unknown.message, isNotEmpty);

      final empty = FirebaseErrorMapper.fromCode(null);
      expect(empty, isA<UnknownAppException>());
      expect(empty.code, 'unknown');
    });
  });
}
