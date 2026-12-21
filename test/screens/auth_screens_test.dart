import 'package:butcem/core/errors/app_exception.dart';
import 'package:butcem/providers/auth_providers.dart';
import 'package:butcem/screens/auth/login_screen.dart';
import 'package:butcem/screens/auth/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingAuthController extends AuthController {
  @override
  Future<void> build() async {}

  @override
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = AsyncError<void>(
      const AuthException('E-posta adresi veya şifre hatalı.'),
      StackTrace.current,
    );
    return false;
  }

  @override
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = AsyncError<void>(
      const AuthException('Bu e-posta adresi zaten başka bir hesapta kullanılıyor.'),
      StackTrace.current,
    );
    return false;
  }
}

void main() {
  group('LoginScreen widget testleri', () {
    testWidgets('boş form gönderildiğinde Türkçe validasyon mesajları görünür',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Giriş Yap'));
      await tester.pumpAndSettle();

      expect(
        find.text('Lütfen geçerli bir e-posta adresi girin.'),
        findsOneWidget,
      );
      expect(find.text('Şifre en az 6 karakter olmalıdır.'), findsOneWidget);
    });

    testWidgets('hatalı kimlik bilgisinde SnackBar hata mesajı gösterilir',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FailingAuthController.new),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'E-posta'),
        'emre@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Şifre'),
        '123456',
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Giriş Yap'));
      await tester.pumpAndSettle();

      expect(find.text('E-posta adresi veya şifre hatalı.'), findsOneWidget);
    });
  });

  group('RegisterScreen widget testleri', () {
    testWidgets('boş alanlarda validasyon mesajları gösterilir',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: RegisterScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Hesap Oluştur'));
      await tester.pumpAndSettle();

      expect(find.text('Ad Soyad en az 2 karakter olmalıdır.'), findsOneWidget);
      expect(
        find.text('Lütfen geçerli bir e-posta adresi girin.'),
        findsOneWidget,
      );
      expect(find.text('Şifre en az 6 karakter olmalıdır.'), findsOneWidget);
    });

    testWidgets('kayıt hatasında SnackBar hata mesajı gösterilir',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FailingAuthController.new),
          ],
          child: const MaterialApp(home: RegisterScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ad Soyad'),
        'Emre Karademir',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'E-posta'),
        'emre@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Şifre'),
        '123456',
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Hesap Oluştur'));
      await tester.pumpAndSettle();

      expect(
        find.text('Bu e-posta adresi zaten başka bir hesapta kullanılıyor.'),
        findsOneWidget,
      );
    });
  });
}
