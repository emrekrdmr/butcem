import 'package:butcem/core/constants/app_constants.dart';
import 'package:butcem/core/utils/money_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MoneyUtils.formatMinor', () {
    test('pozitif kuruş değerini TRY olarak formatlar', () {
      expect(MoneyUtils.formatMinor(12550), '125,50 ₺');
      expect(MoneyUtils.formatMinor(100000), '1.000,00 ₺');
      expect(MoneyUtils.formatMinor(5), '0,05 ₺');
      expect(MoneyUtils.formatMinor(0), '0,00 ₺');
    });

    test('negatif ve artı işaretli formatlamayı doğru yapar', () {
      expect(MoneyUtils.formatMinor(-500), '-5,00 ₺');
      expect(
        MoneyUtils.formatMinor(25075, showPlusSign: true),
        '+250,75 ₺',
      );
      expect(MoneyUtils.formatMinor(0, showPlusSign: true), '0,00 ₺');
    });

    test('farklı para birimi sembollerini destekler', () {
      expect(MoneyUtils.formatMinor(1000, currencyCode: 'USD'), '10,00 \$');
      expect(MoneyUtils.formatMinor(1000, currencyCode: 'EUR'), '10,00 €');
    });
  });

  group('MoneyUtils.parseToPositiveMinor', () {
    test('Türkçe virgüllü ve noktalı tutarları kuruşa çevirir', () {
      expect(MoneyUtils.parseToPositiveMinor('125,50'), 12550);
      expect(MoneyUtils.parseToPositiveMinor('125.50'), 12550);
      expect(MoneyUtils.parseToPositiveMinor('1.250,75'), 125075);
      expect(MoneyUtils.parseToPositiveMinor('1.000'), 100000);
      expect(MoneyUtils.parseToPositiveMinor('1.000.000'), 100000000);
      expect(MoneyUtils.parseToPositiveMinor('1,250.75'), 125075);
      expect(MoneyUtils.parseToPositiveMinor('100'), 10000);
      expect(MoneyUtils.parseToPositiveMinor('100,5'), 10050);
      expect(MoneyUtils.parseToPositiveMinor('0,99'), 99);
      expect(MoneyUtils.parseToPositiveMinor(' 45,00 ₺ '), 4500);
    });

    test('double yuvarlama hatası olmadan hassas dönüşüm yapar', () {
      // double ile 19.99 * 100 bazı dillerde/işlemlerde 1998.9999999999998 olabilir
      expect(MoneyUtils.parseToPositiveMinor('19,99'), 1999);
      expect(MoneyUtils.parseToPositiveMinor('999999999,99'), AppConstants.maxAmountMinor);
    });

    test('sıfır, negatif ve geçersiz girdilerde null döndürür', () {
      expect(MoneyUtils.parseToPositiveMinor('0'), isNull);
      expect(MoneyUtils.parseToPositiveMinor('0,00'), isNull);
      expect(MoneyUtils.parseToPositiveMinor('-50'), isNull);
      expect(MoneyUtils.parseToPositiveMinor(''), isNull);
      expect(MoneyUtils.parseToPositiveMinor('abc'), isNull);
      expect(MoneyUtils.parseToPositiveMinor('12,345'), isNull);
      expect(MoneyUtils.parseToPositiveMinor('1,2,3'), isNull);
    });

    test('maksimum tutar sınırını aşan girdilerde null döndürür', () {
      expect(MoneyUtils.parseToPositiveMinor('1000000000,00'), isNull);
      expect(
        MoneyUtils.parseToPositiveMinor('99999999999999999999999'),
        isNull,
      );
    });
  });
}
