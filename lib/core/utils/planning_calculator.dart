import '../../models/models.dart';

enum BudgetAlertLevel {
  normal,
  warning80,
  exceeded100,
}

/// Bütçe eşiği, tekrarlayan kural tarihi ve birikim hedefi hesaplamaları.
abstract final class PlanningCalculator {
  /// Tarihten `yyyy-MM` formatında bütçe dönem anahtarı üretir.
  static String periodMonthFromDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month';
  }

  /// Deterministik bütçe doküman ID'si (`{householdId}_{yyyy-MM}_{categoryId}`).
  static String buildBudgetDocId({
    required String householdId,
    required String periodMonth,
    required String categoryId,
  }) {
    return '${householdId}_${periodMonth}_$categoryId';
  }

  /// Bütçe kullanım oranını yüzde olarak döndürür (0–100+ arası).
  static double usageRatio({
    required int spentMinor,
    required int limitMinor,
  }) {
    if (limitMinor <= 0) return 0;
    return spentMinor / limitMinor;
  }

  static int usagePercent({
    required int spentMinor,
    required int limitMinor,
  }) {
    if (limitMinor <= 0) return 0;
    return ((spentMinor * 100) / limitMinor).round();
  }

  static BudgetAlertLevel alertLevel({
    required int spentMinor,
    required int limitMinor,
    int warningThresholdPercent = 80,
  }) {
    if (limitMinor <= 0) return BudgetAlertLevel.normal;
    if (spentMinor >= limitMinor) return BudgetAlertLevel.exceeded100;
    final pct = (spentMinor * 100) / limitMinor;
    if (pct >= warningThresholdPercent) return BudgetAlertLevel.warning80;
    return BudgetAlertLevel.normal;
  }

  /// Harcama oranına göre dinamik bütçe uyarı metni üretir.
  static String? buildBudgetAlertText({
    required int spentMinor,
    required int limitMinor,
    required String formattedOverAmount,
  }) {
    if (limitMinor <= 0) return null;
    final ratio = usageRatio(spentMinor: spentMinor, limitMinor: limitMinor);
    if (ratio < 0.80) return null;
    if (spentMinor == limitMinor) {
      return 'Bütçe limitine tam olarak ulaşıldı!';
    }
    if (spentMinor > limitMinor) {
      final overPercent = ((ratio - 1.0) * 100).round();
      return 'Bütçe limiti %$overPercent ($formattedOverAmount) aşıldı!';
    }
    return 'Bütçe limitinin %${(ratio * 100).round()} seviyesine ulaşıldı.';
  }

  /// Tekrarlayan kural için bir sonraki çalışma tarihini hesaplar.
  static DateTime computeNextRunAt(
    DateTime current,
    RecurrenceFrequency frequency,
  ) {
    return switch (frequency) {
      RecurrenceFrequency.daily => current.add(const Duration(days: 1)),
      RecurrenceFrequency.weekly => current.add(const Duration(days: 7)),
      RecurrenceFrequency.monthly => _addMonthsClamped(current, 1),
      RecurrenceFrequency.yearly => _addMonthsClamped(current, 12),
    };
  }

  static DateTime _addMonthsClamped(DateTime date, int monthsToAdd) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + monthsToAdd;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay =
        date.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : date.day;
    return DateTime(
      targetYear,
      targetMonth,
      clampedDay,
      date.hour,
      date.minute,
      date.second,
    );
  }

  /// Tekrarlayan kural için gün bazlı benzersiz idempotency anahtarı üretir.
  static String buildRecurringIdempotencyKey({
    required String ruleId,
    required DateTime runDate,
  }) {
    final month = runDate.month.toString().padLeft(2, '0');
    final day = runDate.day.toString().padLeft(2, '0');
    return '${ruleId}_${runDate.year}-$month-$day';
  }

  /// Deterministik tekrarlayan işlem doküman ID'si (`{ruleId}_{yyyy-MM-dd}`).
  static String buildRecurringTransactionDocId({
    required String ruleId,
    required DateTime runDate,
  }) {
    return buildRecurringIdempotencyKey(ruleId: ruleId, runDate: runDate);
  }

  /// Birikim hedefi tamamlandı mı?
  static bool isGoalCompleted({
    required int currentAmountMinor,
    required int targetAmountMinor,
  }) {
    return targetAmountMinor > 0 && currentAmountMinor >= targetAmountMinor;
  }
}
