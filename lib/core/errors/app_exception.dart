import 'package:equatable/equatable.dart';

/// Uygulama genelinde kullanılan temel hata sınıfı.
///
/// Arayüz katmanı ham Firebase/sistem istisnaları yerine bu sınıfın
/// kullanıcı dostu Türkçe [message] değerini gösterir.
sealed class AppException extends Equatable implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => <Object?>[message, code];

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

final class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

final class PermissionException extends AppException {
  const PermissionException(super.message, {super.code});
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}

final class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});
}

final class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code});
}

final class TransactionException extends AppException {
  const TransactionException(super.message, {super.code});
}

final class ConfigurationException extends AppException {
  const ConfigurationException(super.message, {super.code});
}

final class UnknownAppException extends AppException {
  const UnknownAppException(super.message, {super.code});
}

/// Firebase Auth ve Cloud Firestore hata kodlarını Türkçe [AppException]
/// nesnelerine dönüştüren yardımcı sınıf.
abstract final class FirebaseErrorMapper {
  static AppException fromCode(String? code) {
    final normalized = (code ?? '').trim().toLowerCase();

    return switch (normalized) {
      'invalid-email' => const AuthException(
          'Geçersiz e-posta adresi formatı.',
          code: 'invalid-email',
        ),
      'user-disabled' => const AuthException(
          'Bu kullanıcı hesabı devre dışı bırakılmış.',
          code: 'user-disabled',
        ),
      'user-not-found' => const AuthException(
          'Bu e-posta adresiyle kayıtlı kullanıcı bulunamadı.',
          code: 'user-not-found',
        ),
      'wrong-password' || 'invalid-credential' => const AuthException(
          'E-posta adresi veya şifre hatalı.',
          code: 'invalid-credential',
        ),
      'email-already-in-use' => const AuthException(
          'Bu e-posta adresi zaten başka bir hesapta kullanılıyor.',
          code: 'email-already-in-use',
        ),
      'weak-password' => const AuthException(
          'Şifreniz en az 6 karakter olmalı ve daha güçlü seçilmelidir.',
          code: 'weak-password',
        ),
      'too-many-requests' => const AuthException(
          'Çok fazla başarısız deneme yapıldı. Lütfen biraz bekleyin.',
          code: 'too-many-requests',
        ),
      'permission-denied' => const PermissionException(
          'Bu işlem için yetkiniz bulunmuyor.',
          code: 'permission-denied',
        ),
      'unauthenticated' => const AuthException(
          'Oturumunuz sona ermiş. Lütfen tekrar giriş yapın.',
          code: 'unauthenticated',
        ),
      'not-found' => const NotFoundException(
          'İstenen kayıt bulunamadı veya silinmiş.',
          code: 'not-found',
        ),
      'aborted' || 'failed-precondition' => const TransactionException(
          'İşlem eşzamanlılık veya kural nedeniyle tamamlanamadı. Tekrar deneyin.',
          code: 'aborted',
        ),
      'unavailable' || 'network-request-failed' => const NetworkException(
          'Ağ bağlantısı kurulamadı. İnternet bağlantınızı kontrol edin.',
          code: 'unavailable',
        ),
      _ => UnknownAppException(
          'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
          code: normalized.isEmpty ? 'unknown' : normalized,
        ),
    };
  }
}
