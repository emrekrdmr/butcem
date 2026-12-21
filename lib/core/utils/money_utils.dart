import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// Kuruş (`int amountMinor`) ile para birimi formatlama ve güvenli ayrıştırma
/// yardımcıları.
///
/// Kayan nokta (`double`) yuvarlama hatalarını önlemek amacıyla tüm
/// hesaplamalar tamsayı aritmetiği ile yapılır.
abstract final class MoneyUtils {
  static final NumberFormat _trIntegerFormat = NumberFormat('#,##0', 'tr_TR');

  /// Kuruş cinsinden [amountMinor] değerini okunabilir para metnine çevirir.
  ///
  /// Örnek: `12550` -> `"125,50 ₺"`, `-500` -> `"-5,00 ₺"`.
  static String formatMinor(
    int amountMinor, {
    String currencyCode = AppConstants.defaultCurrency,
    bool showPlusSign = false,
  }) {
    final isNegative = amountMinor < 0;
    final absMinor = amountMinor.abs();
    final major = absMinor ~/ 100;
    final minor = absMinor % 100;

    final formattedMajor = _trIntegerFormat.format(major);
    final formattedMinor = minor.toString().padLeft(2, '0');
    final symbol = currencySymbol(currencyCode);

    final sign = isNegative
        ? '-'
        : (showPlusSign && amountMinor > 0 ? '+' : '');

    return '$sign$formattedMajor,$formattedMinor $symbol';
  }

  /// Kullanıcıdan alınan tutar metnini (ör. `"125,50"`, `"1.250,75"`, `"125.50"`)
  /// kuruş cinsinden pozitif tamsayıya (`int`) dönüştürür.
  ///
  /// Geçersiz, sıfır, negatif, 2 ondalık basamaktan fazla veya
  /// [AppConstants.maxAmountMinor] sınırını aşan girdilerde `null` döndürür.
  static int? parseToPositiveMinor(String rawInput) {
    final cleaned = rawInput
        .trim()
        .replaceAll('₺', '')
        .replaceAll('TRY', '')
        .replaceAll(' ', '');

    if (cleaned.isEmpty || cleaned.startsWith('-')) {
      return null;
    }

    final normalized = _normalizeDecimalString(cleaned);
    if (normalized == null) {
      return null;
    }

    final parts = normalized.split('.');
    final majorStr = parts[0];
    final minorStr = parts.length == 2 ? parts[1] : '';

    if (majorStr.isEmpty || !RegExp(r'^\d+$').hasMatch(majorStr)) {
      return null;
    }
    if (minorStr.isNotEmpty &&
        (minorStr.length > 2 || !RegExp(r'^\d+$').hasMatch(minorStr))) {
      return null;
    }

    final major = int.tryParse(majorStr);
    if (major == null) {
      return null;
    }

    final paddedMinor = minorStr.padRight(2, '0');
    final minor = int.tryParse(paddedMinor);
    if (minor == null) {
      return null;
    }

    if (major > AppConstants.maxAmountMinor ~/ 100) {
      return null;
    }

    final totalMinor = (major * 100) + minor;
    if (totalMinor <= 0 || totalMinor > AppConstants.maxAmountMinor) {
      return null;
    }

    return totalMinor;
  }

  static String? _normalizeDecimalString(String input) {
    if (!RegExp(r'^[0-9.,]+$').hasMatch(input)) {
      return null;
    }

    final lastComma = input.lastIndexOf(',');
    final lastDot = input.lastIndexOf('.');

    // Hem virgül hem nokta varsa, en sondaki ondalık ayırıcı kabul edilir.
    if (lastComma != -1 && lastDot != -1) {
      final decimalIndex = lastComma > lastDot ? lastComma : lastDot;
      final thousandSep = lastComma > lastDot ? '.' : ',';
      final integerPart = input.substring(0, decimalIndex).replaceAll(thousandSep, '');
      final decimalPart = input.substring(decimalIndex + 1);

      if (integerPart.contains(',') || integerPart.contains('.')) {
        return null;
      }
      return '$integerPart.$decimalPart';
    }

    // Yalnızca virgül varsa
    if (lastComma != -1) {
      if (','.allMatches(input).length > 1) {
        return null;
      }
      return input.replaceAll(',', '.');
    }

    // Yalnızca nokta varsa
    if (lastDot != -1) {
      // Türkçe binlik ayırıcı formatı (ör. "1.000" veya "1.000.000")
      if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(input)) {
        return input.replaceAll('.', '');
      }
      if ('.'.allMatches(input).length > 1) {
        return null;
      }
      return input;
    }

    return input;
  }

  static String currencySymbol(String currencyCode) {
    return switch (currencyCode.toUpperCase()) {
      'TRY' => '₺',
      'USD' => r'$',
      'EUR' => '€',
      'GBP' => '£',
      _ => currencyCode.toUpperCase(),
    };
  }
}
