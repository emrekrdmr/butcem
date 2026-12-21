import 'package:butcem/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Firebase yapılandırması yokken dürüst hata ekranı açılır',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ButcemApp(
          isFirebaseConfigured: false,
          firebaseInitError: 'Test başlatma hatası',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bir Sorun Oluştu'), findsOneWidget);
    expect(find.text('Firebase başlatılamadı: Test başlatma hatası'), findsOneWidget);
  });
}
