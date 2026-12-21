import 'money_utils.dart';

/// Form alanları için merkezi Türkçe doğrulama fonksiyonları
/// (`docs/05-ui-ux-guidelines.md`).
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _periodMonthRegex = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || !_emailRegex.hasMatch(trimmed)) {
      return 'Lütfen geçerli bir e-posta adresi girin.';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.length < 6) {
      return 'Şifre en az 6 karakter olmalıdır.';
    }
    return null;
  }

  static String? requiredText(
    String? value, {
    int minLength = 2,
    String fieldName = 'Bu alan',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || trimmed.length < minLength) {
      return '$fieldName en az $minLength karakter olmalıdır.';
    }
    return null;
  }

  static String? positiveAmount(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || MoneyUtils.parseToPositiveMinor(trimmed) == null) {
      return "Lütfen 0'dan büyük geçerli bir tutar girin.";
    }
    return null;
  }

  static String? periodMonth(String? value) {
    final trimmed = value?.trim() ?? '';
    if (!_periodMonthRegex.hasMatch(trimmed)) {
      return 'Dönem YYYY-AA formatında olmalıdır (ör. 2026-12).';
    }
    return null;
  }

  static String? transferTargetAccount({
    required String? sourceAccountId,
    required String? targetAccountId,
  }) {
    if (targetAccountId == null || targetAccountId.trim().isEmpty) {
      return 'Lütfen hedef hesabı seçin.';
    }
    if (sourceAccountId != null && sourceAccountId == targetAccountId) {
      return 'Kaynak ve hedef hesap aynı olamaz.';
    }
    return null;
  }
}
