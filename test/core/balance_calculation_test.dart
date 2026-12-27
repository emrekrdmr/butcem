import 'package:butcem/core/utils/balance_calculator.dart';
import 'package:butcem/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 22, 10, 0);

  TransactionModel makeTx({
    required String id,
    required TransactionType type,
    required int amountMinor,
    String accountId = 'acc_1',
    String? toAccountId,
    DateTime? date,
    ApprovalStatus approvalStatus = ApprovalStatus.approved,
  }) {
    return TransactionModel(
      id: id,
      householdId: 'h_1',
      accountId: accountId,
      toAccountId: toAccountId,
      categoryId: type == TransactionType.transfer ? null : 'cat_1',
      type: type,
      amountMinor: amountMinor,
      title: 'Test $id',
      transactionDate: date ?? now,
      approvalStatus: approvalStatus,
      createdBy: 'u_1',
      createdAt: now,
      updatedAt: now,
    );
  }

  group('BalanceCalculator delta hesaplamaları', () {
    test('gelir, gider ve transfer deltalarını doğru hesaplar', () {
      final income = makeTx(
        id: 't1',
        type: TransactionType.income,
        amountMinor: 50000,
      );
      expect(
        BalanceCalculator.deltasForTransaction(income),
        <String, int>{'acc_1': 50000},
      );

      final expense = makeTx(
        id: 't2',
        type: TransactionType.expense,
        amountMinor: 12550,
      );
      expect(
        BalanceCalculator.deltasForTransaction(expense),
        <String, int>{'acc_1': -12550},
      );

      final transfer = makeTx(
        id: 't3',
        type: TransactionType.transfer,
        amountMinor: 30000,
        accountId: 'acc_1',
        toAccountId: 'acc_2',
      );
      expect(
        BalanceCalculator.deltasForTransaction(transfer),
        <String, int>{'acc_1': -30000, 'acc_2': 30000},
      );
    });

    test('silme işleminde önceki bakiye etkisini tersine çevirir', () {
      final expense = makeTx(
        id: 't1',
        type: TransactionType.expense,
        amountMinor: 20000,
      );
      expect(
        BalanceCalculator.reverseDeltasForTransaction(expense),
        <String, int>{'acc_1': 20000},
      );
    });

    test('güncellemede eski etkiyi geri alıp yeni etkiyi uygular', () {
      final oldTx = makeTx(
        id: 't1',
        type: TransactionType.expense,
        amountMinor: 10000,
        accountId: 'acc_1',
      );
      final newTx = makeTx(
        id: 't1',
        type: TransactionType.expense,
        amountMinor: 15000,
        accountId: 'acc_2',
      );

      expect(
        BalanceCalculator.deltasForUpdate(oldTx: oldTx, newTx: newTx),
        <String, int>{'acc_1': 10000, 'acc_2': -15000},
      );
    });
  });

  group('DashboardSummary.compute', () {
    test('arşivli hesapları hariç tutar ve aylık gelir/gider/net özeti hesaplar',
        () {
      final accounts = <AccountModel>[
        AccountModel(
          id: 'acc_1',
          householdId: 'h_1',
          name: 'Nakit',
          balanceMinor: 100000,
          createdBy: 'u_1',
          createdAt: now,
          updatedAt: now,
        ),
        AccountModel(
          id: 'acc_2',
          householdId: 'h_1',
          name: 'Eski Kart',
          balanceMinor: 999999,
          isArchived: true,
          createdBy: 'u_1',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final txs = <TransactionModel>[
        makeTx(id: 't1', type: TransactionType.income, amountMinor: 250000),
        makeTx(id: 't2', type: TransactionType.expense, amountMinor: 75000),
        // Önceki ay işlemi aylık özete dahil edilmemeli
        makeTx(
          id: 't3',
          type: TransactionType.expense,
          amountMinor: 50000,
          date: DateTime(2026, 11, 15),
        ),
        // Transfer gelir/gider toplamına dahil edilmemeli
        makeTx(
          id: 't4',
          type: TransactionType.transfer,
          amountMinor: 40000,
          toAccountId: 'acc_2',
        ),
      ];

      final summary = DashboardSummary.compute(
        accounts: accounts,
        transactions: txs,
        referenceMonth: now,
      );

      expect(summary.totalBalanceMinor, 100000);
      expect(summary.monthlyIncomeMinor, 250000);
      expect(summary.monthlyExpenseMinor, 75000);
      expect(summary.monthlyNetMinor, 175000);
      expect(summary.recentTransactions.length, 4);
    });

    test('recentTransactions yalnızca approved işlemleri içerir', () {
      final txs = <TransactionModel>[
        makeTx(
          id: 't_ok',
          type: TransactionType.expense,
          amountMinor: 10000,
        ).copyWith(approvalStatus: ApprovalStatus.approved),
        makeTx(
          id: 't_pending',
          type: TransactionType.expense,
          amountMinor: 60000,
        ).copyWith(approvalStatus: ApprovalStatus.pending),
        makeTx(
          id: 't_cancelled',
          type: TransactionType.expense,
          amountMinor: 70000,
        ).copyWith(approvalStatus: ApprovalStatus.cancelled),
        makeTx(
          id: 't_rejected',
          type: TransactionType.expense,
          amountMinor: 80000,
        ).copyWith(approvalStatus: ApprovalStatus.rejected),
      ];

      final summary = DashboardSummary.compute(
        accounts: const <AccountModel>[],
        transactions: txs,
        referenceMonth: now,
      );

      expect(summary.recentTransactions.map((t) => t.id).toList(), <String>[
        't_ok',
      ]);
    });
  });
}
