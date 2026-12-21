import 'package:firebase_auth/firebase_auth.dart';

import '../core/errors/app_exception.dart';

/// Firebase Authentication SDK sarmalayıcı servisi.
class AuthService {
  AuthService({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw FirebaseErrorMapper.fromCode(e.code);
    } catch (_) {
      throw const AuthException(
        'Giriş yapılırken beklenmeyen bir hata oluştu.',
      );
    }
  }

  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(displayName.trim());
      return credential;
    } on FirebaseAuthException catch (e) {
      throw FirebaseErrorMapper.fromCode(e.code);
    } catch (_) {
      throw const AuthException(
        'Kayıt olunurken beklenmeyen bir hata oluştu.',
      );
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw FirebaseErrorMapper.fromCode(e.code);
    } catch (_) {
      throw const AuthException(
        'Şifre sıfırlama bağlantısı gönderilemedi.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw FirebaseErrorMapper.fromCode(e.code);
    } catch (_) {
      throw const AuthException(
        'Çıkış yapılırken beklenmeyen bir hata oluştu.',
      );
    }
  }
}
