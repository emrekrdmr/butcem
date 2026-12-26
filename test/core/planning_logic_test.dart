import 'package:butcem/core/utils/planning_calculator.dart';
import 'package:butcem/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlanningCalculator bütçe ve eşik hesaplamaları', () {
    test('kullanım yüzdesi ve %80/%100 eşik seviyelerini doğru hesaplar', () {
      expect(
        PlanningCalculator.usagePercent(spentMinor: 5000, limitMinor: 10000),
        50,
      );
      expect(
        PlanningCalculator.alertLevel(spentMinor: 7999, limitMinor: 10000),
        BudgetAlertLevel.normal,
      );
      expect(
        PlanningCalculator.alertLevel(spentMinor: 8000, limitMinor: 10000),
        BudgetAlertLevel.warning80,
      );
      expect(
        PlanningCalculator.alertLevel(spentMinor: 10000, limitMinor: 10000),
        BudgetAlertLevel.exceeded100,
      );
      expect(
        PlanningCalculator.alertLevel(spentMinor: 12000, limitMinor: 10000),
        BudgetAlertLevel.exceeded100,
      );
    });

    test('deterministik bütçe doküman ID ve dönem formatı üretir', () {
      expect(
        PlanningCalculator.periodMonthFromDate(DateTime(2026, 3, 5)),
        '2026-03',
      );
      expect(
        PlanningCalculator.buildBudgetDocId(
          householdId: 'h1',
          periodMonth: '2026-03',
          categoryId: 'cat1',
        ),
        'h1_2026-03_cat1',
      );
    });
  });

  group('PlanningCalculator tekrarlayan kural ve hedef hesaplamaları', () {
    test('günlük, haftalık, aylık (ay sonu korumalı) ve yıllık tarih ilerletir',
        () {
      expect(
        PlanningCalculator.computeNextRunAt(
          DateTime(2026, 1, 10),
          RecurrenceFrequency.daily,
        ),
        DateTime(2026, 1, 11),
      );
      expect(
        PlanningCalculator.computeNextRunAt(
          DateTime(2026, 1, 10),
          RecurrenceFrequency.weekly,
        ),
        DateTime(2026, 1, 17),
      );
      // 31 Ocak -> 28 Şubat (2026 artık yıl değil)
      expect(
        PlanningCalculator.computeNextRunAt(
          DateTime(2026, 1, 31),
          RecurrenceFrequency.monthly,
        ),
        DateTime(2026, 2, 28),
      );
      expect(
        PlanningCalculator.computeNextRunAt(
          DateTime(2026, 5, 15),
          RecurrenceFrequency.yearly,
        ),
        DateTime(2027, 5, 15),
      );
    });

    test('idempotencyKey gün ve kural bazında benzersizdir', () {
      final k1 = PlanningCalculator.buildRecurringIdempotencyKey(
        ruleId: 'r1',
        runDate: DateTime(2026, 12, 1),
      );
      final k2 = PlanningCalculator.buildRecurringIdempotencyKey(
        ruleId: 'r1',
        runDate: DateTime(2026, 12, 2),
      );
      expect(k1, 'r1_2026-12-01');
      expect(k2, 'r1_2026-12-02');
      expect(k1, isNot(k2));
      expect(
        PlanningCalculator.buildRecurringTransactionDocId(
          ruleId: 'r1',
          runDate: DateTime(2026, 12, 1),
        ),
        'r1_2026-12-01',
      );
    });

    test('buildBudgetAlertText %80, %100 ve %100+ uyarı metinlerini doğru üretir',
        () {
      expect(
        PlanningCalculator.buildBudgetAlertText(
          spentMinor: 7900,
          limitMinor: 10000,
          formattedOverAmount: '0,00 ₺',
        ),
        isNull,
      );
      expect(
        PlanningCalculator.buildBudgetAlertText(
          spentMinor: 8500,
          limitMinor: 10000,
          formattedOverAmount: '0,00 ₺',
        ),
        'Bütçe limitinin %85 seviyesine ulaşıldı.',
      );
      expect(
        PlanningCalculator.buildBudgetAlertText(
          spentMinor: 10000,
          limitMinor: 10000,
          formattedOverAmount: '0,00 ₺',
        ),
        'Bütçe limitine tam olarak ulaşıldı!',
      );
      expect(
        PlanningCalculator.buildBudgetAlertText(
          spentMinor: 12500,
          limitMinor: 10000,
          formattedOverAmount: '25,00 ₺',
        ),
        'Bütçe limiti %25 (25,00 ₺) aşıldı!',
      );
    });

    test('birikim hedefi tamamlama kontrolünü doğru yapar', () {
      expect(
        PlanningCalculator.isGoalCompleted(
          currentAmountMinor: 9999,
          targetAmountMinor: 10000,
        ),
        isFalse,
      );
      expect(
        PlanningCalculator.isGoalCompleted(
          currentAmountMinor: 10000,
          targetAmountMinor: 10000,
        ),
        isTrue,
      );
    });
  });
}
