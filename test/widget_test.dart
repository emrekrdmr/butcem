import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:butcem/main.dart';

void main() {
  testWidgets('Firebase yapılandırması yokken dürüst kurulum ekranı açılır',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ButcemApp(isFirebaseConfigured: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Firebase yapılandırması bekleniyor'), findsOneWidget);
  });
}
