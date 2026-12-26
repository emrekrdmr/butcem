import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../theme/app_theme.dart';

/// Finans ekranları arasında paylaşılan Türkçe etiket, tarih ve renk yardımcıları.
abstract final class FinanceUiHelpers {
  static final DateFormat _trDate = DateFormat('dd.MM.yyyy');
  static final DateFormat _trDateTime = DateFormat('dd.MM.yyyy HH:mm');

  static String formatDate(DateTime date) => _trDate.format(date);

  static String formatDateTime(DateTime date) => _trDateTime.format(date);

  static String transactionTypeLabel(TransactionType type) {
    return switch (type) {
      TransactionType.income => 'Gelir',
      TransactionType.expense => 'Gider',
      TransactionType.transfer => 'Transfer',
    };
  }

  static String accountTypeLabel(AccountType type) {
    return switch (type) {
      AccountType.cash => 'Nakit',
      AccountType.bank => 'Banka',
      AccountType.creditCard => 'Kredi Kartı',
      AccountType.investment => 'Yatırım / Birikim',
      AccountType.other => 'Diğer',
    };
  }

  static IconData accountTypeIcon(AccountType type) {
    return switch (type) {
      AccountType.cash => Icons.payments_outlined,
      AccountType.bank => Icons.account_balance_outlined,
      AccountType.creditCard => Icons.credit_card_outlined,
      AccountType.investment => Icons.savings_outlined,
      AccountType.other => Icons.account_balance_wallet_outlined,
    };
  }

  static String roleLabel(HouseholdRole? role) {
    return switch (role) {
      HouseholdRole.owner => 'Alan Sahibi (owner)',
      HouseholdRole.member => 'Üye (member)',
      HouseholdRole.viewer => 'İzleyici (viewer)',
      null => 'Rol yok',
    };
  }

  static Color transactionColor(BuildContext context, TransactionType type) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (type) {
      TransactionType.income =>
        isDark ? AppColors.incomeDark : AppColors.incomeLight,
      TransactionType.expense =>
        isDark ? AppColors.expenseDark : AppColors.expenseLight,
      TransactionType.transfer =>
        isDark ? AppColors.transferDark : AppColors.transferLight,
    };
  }

  static Color parseColorHex(String hex, {Color fallback = AppColors.primarySeed}) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }

  /// Liste içindeki öğeleri ID bazında tekilleştirir (DropdownButton çökmesini önler).
  static List<T> dedupeById<T>(
    Iterable<T> items,
    String Function(T) idOf,
  ) {
    final seen = <String>{};
    final result = <T>[];
    for (final item in items) {
      if (seen.add(idOf(item))) {
        result.add(item);
      }
    }
    return result;
  }

  /// Seçili dropdown değerini yalnızca geçerli ID listesinde varsa döndürür;
  /// aksi halde güvenli olarak `null` döndürür.
  static String? safeDropdownValue(
    String? value,
    Iterable<String> validIds,
  ) {
    if (value == null) return null;
    for (final id in validIds) {
      if (id == value) return value;
    }
    return null;
  }
}
