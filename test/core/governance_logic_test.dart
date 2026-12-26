import 'package:butcem/core/utils/reporting_calculator.dart';
import 'package:butcem/models/models.dart';
import 'package:butcem/screens/transactions/transaction_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 22, 12, 0);

  group('ReportingCalculator', () {
    test('kategori yüzdelerini, dönem toplamlarını ve 6 aylık akışı hesaplar',
        () {
      final categories = <CategoryModel>[
        CategoryModel(
          id: 'c_food',
          householdId: 'h1',
          name: 'Market',
          type: CategoryType.expense,
          colorHex: '#EF6C00',
          createdAt: now,
        ),
        CategoryModel(
          id: 'c_bill',
          householdId: 'h1',
          name: 'Fatura',
          type: CategoryType.expense,
          colorHex: '#C62828',
          createdAt: now,
        ),
      ];

      final txs = <TransactionModel>[
        TransactionModel(
          id: 't1',
          householdId: 'h1',
          accountId: 'a1',
          categoryId: 'c_salary',
          type: TransactionType.income,
          amountMinor: 500000,
          title: 'Maaş',
          transactionDate: DateTime(2026, 12, 1),
          approvalStatus: ApprovalStatus.approved,
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
        ),
        TransactionModel(
          id: 't2',
          householdId: 'h1',
          accountId: 'a1',
          categoryId: 'c_food',
          type: TransactionType.expense,
          amountMinor: 75000,
          title: 'Market',
          transactionDate: DateTime(2026, 12, 5),
          approvalStatus: ApprovalStatus.approved,
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
        ),
        TransactionModel(
          id: 't3',
          householdId: 'h1',
          accountId: 'a1',
          categoryId: 'c_bill',
          type: TransactionType.expense,
          amountMinor: 25000,
          title: 'İnternet',
          transactionDate: DateTime(2026, 12, 10),
          approvalStatus: ApprovalStatus.approved,
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
        ),
        // Onay bekleyen gider rapora dahil edilmemeli
        TransactionModel(
          id: 't4',
          householdId: 'h1',
          accountId: 'a1',
          categoryId: 'c_bill',
          type: TransactionType.expense,
          amountMinor: 999999,
          title: 'Bekleyen',
          transactionDate: DateTime(2026, 12, 11),
          approvalStatus: ApprovalStatus.pending,
          createdBy: 'u2',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final report = ReportingCalculator.buildPeriodReport(
        periodMonth: '2026-12',
        transactions: txs,
        categories: categories,
      );

      expect(report.incomeMinor, 500000);
      expect(report.expenseMinor, 100000);
      expect(report.netMinor, 400000);
      expect(report.categorySlices.length, 2);
      expect(report.categorySlices.first.categoryName, 'Market');
      expect(report.categorySlices.first.percentage, closeTo(75.0, 0.01));
      expect(report.categorySlices.last.percentage, closeTo(25.0, 0.01));
      expect(report.last6Months.length, 6);
      expect(report.last6Months.last.periodMonth, '2026-12');
    });
  });

  group('Onay durumu ve Rol enum doğrulamaları', () {
    test('ApprovalStatus güvenli dönüşüm ve varsayılanları sağlar', () {
      expect(ApprovalStatus.fromString('pending'), ApprovalStatus.pending);
      expect(ApprovalStatus.fromString('rejected'), ApprovalStatus.rejected);
      expect(ApprovalStatus.fromString('approved'), ApprovalStatus.approved);
      expect(ApprovalStatus.fromString('invalid'), ApprovalStatus.approved);
    });

    test('HouseholdRole ve GlobalUserRole tüm rolleri kapsar', () {
      expect(HouseholdRole.fromString('owner'), HouseholdRole.owner);
      expect(HouseholdRole.fromString('member'), HouseholdRole.member);
      expect(HouseholdRole.fromString('viewer'), HouseholdRole.viewer);
      expect(GlobalUserRole.fromString('admin'), GlobalUserRole.admin);
      expect(GlobalUserRole.fromString('user'), GlobalUserRole.user);
    });

    test('requiresApprovalForExpense yalnızca member ve eşik aşımında true döner',
        () {
      expect(
        requiresApprovalForExpense(
          role: HouseholdRole.member,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 600000,
          isEditing: false,
        ),
        isTrue,
      );
      expect(
        requiresApprovalForExpense(
          role: HouseholdRole.member,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 500000,
          isEditing: false,
        ),
        isFalse,
      );
      expect(
        requiresApprovalForExpense(
          role: HouseholdRole.owner,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 600000,
          isEditing: false,
        ),
        isFalse,
      );
    });

    test('exceedsMemberEditThreshold düzenleme modunda yalnızca member giderini engeller',
        () {
      expect(
        exceedsMemberEditThreshold(
          role: HouseholdRole.member,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 600000,
          isEditing: true,
        ),
        isTrue,
      );
      expect(
        exceedsMemberEditThreshold(
          role: HouseholdRole.member,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 500000,
          isEditing: true,
        ),
        isFalse,
      );
      expect(
        exceedsMemberEditThreshold(
          role: HouseholdRole.owner,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 600000,
          isEditing: true,
        ),
        isFalse,
      );
      expect(
        exceedsMemberEditThreshold(
          role: HouseholdRole.member,
          approvalThresholdMinor: 500000,
          type: TransactionType.income,
          amountMinor: 600000,
          isEditing: true,
        ),
        isFalse,
      );
    });
  });
}
