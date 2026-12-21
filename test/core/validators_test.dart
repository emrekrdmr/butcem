import 'package:butcem/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('geçerli e-postalarda null döndürür', () {
      expect(Validators.email('emre@example.com'), isNull);
      expect(Validators.email(' emre.karademir+test@uni.edu.tr '), isNull);
    });

    test('geçersiz e-postalarda Türkçe hata mesajı döndürür', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('emre'), isNotNull);
      expect(Validators.email('emre@domain'), isNotNull);
      expect(Validators.email(null), isNotNull);
    });
  });

  group('Validators.password', () {
    test('en az 6 karakterde null döndürür', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('GucluSifre123!'), isNull);
    });

    test('6 karakterden kısaysa hata mesajı döndürür', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password(''), isNotNull);
      expect(Validators.password(null), isNotNull);
    });
  });

  group('Validators.positiveAmount', () {
    test('pozitif tutarlarda null döndürür', () {
      expect(Validators.positiveAmount('150,25'), isNull);
      expect(Validators.positiveAmount('1.000'), isNull);
    });

    test('sıfır, negatif veya bozuk tutarlarda hata döndürür', () {
      expect(Validators.positiveAmount('0'), isNotNull);
      expect(Validators.positiveAmount('-10'), isNotNull);
      expect(Validators.positiveAmount('abc'), isNotNull);
      expect(Validators.positiveAmount(''), isNotNull);
    });
  });

  group('Validators.requiredText', () {
    test('yeterli uzunluktaki metinlerde null döndürür', () {
      expect(Validators.requiredText('Market'), isNull);
      expect(Validators.requiredText('ab'), isNull);
    });

    test('boş veya kısa metinlerde hata döndürür', () {
      expect(Validators.requiredText(' '), isNotNull);
      expect(Validators.requiredText('a'), isNotNull);
      expect(Validators.requiredText(null), isNotNull);
    });
  });

  group('Validators.periodMonth ve transferTargetAccount', () {
    test('dönem formatını doğrular', () {
      expect(Validators.periodMonth('2026-12'), isNull);
      expect(Validators.periodMonth('2026-01'), isNull);
      expect(Validators.periodMonth('2026-13'), isNotNull);
      expect(Validators.periodMonth('2026/12'), isNotNull);
    });

    test('transfer hedef hesabının kaynak ile aynı olmamasını kontrol eder', () {
      expect(
        Validators.transferTargetAccount(
          sourceAccountId: 'acc_1',
          targetAccountId: 'acc_2',
        ),
        isNull,
      );
      expect(
        Validators.transferTargetAccount(
          sourceAccountId: 'acc_1',
          targetAccountId: 'acc_1',
        ),
        isNotNull,
      );
      expect(
        Validators.transferTargetAccount(
          sourceAccountId: 'acc_1',
          targetAccountId: '',
        ),
        isNotNull,
      );
    });
  });
}
