import '../../models/models.dart';

/// Gelir, gider ve transfer işlemlerinin hesap bakiyelerine (`balanceMinor`)
/// etkisini `int` aritmetiğiyle hesaplayan saf Dart yardımcısı.
abstract final class BalanceCalculator {
  /// Tek bir işlemin her `accountId` üzerinde oluşturacağı net bakiye değişimini
  /// (`deltaMinor`) döndürür.
  static Map<String, int> deltasForTransaction(TransactionModel tx) {
    if (tx.approvalStatus != ApprovalStatus.approved) {
      return const <String, int>{};
    }

    final deltas = <String, int>{};
    switch (tx.type) {
      case TransactionType.income:
        deltas[tx.accountId] = (deltas[tx.accountId] ?? 0) + tx.amountMinor;
      case TransactionType.expense:
        deltas[tx.accountId] = (deltas[tx.accountId] ?? 0) - tx.amountMinor;
      case TransactionType.transfer:
        deltas[tx.accountId] = (deltas[tx.accountId] ?? 0) - tx.amountMinor;
        final targetId = tx.toAccountId;
        if (targetId != null && targetId.isNotEmpty) {
          deltas[targetId] = (deltas[targetId] ?? 0) + tx.amountMinor;
        }
    }
    return deltas;
  }

  /// Bir işlemin silinmesi veya güncellenmesi sırasında önceki etkinin
  /// geri alınması için ters işaretli delta haritası üretir.
  static Map<String, int> reverseDeltasForTransaction(TransactionModel tx) {
    final forward = deltasForTransaction(tx);
    return forward.map((key, value) => MapEntry(key, -value));
  }

  /// İşlem güncellemesinde eski işlemin etkisini geri alıp yeni işlemin
  /// etkisini uygulayan birleşik delta haritasını döndürür.
  static Map<String, int> deltasForUpdate({
    required TransactionModel oldTx,
    required TransactionModel newTx,
  }) {
    final combined = Map<String, int>.from(reverseDeltasForTransaction(oldTx));
    final next = deltasForTransaction(newTx);
    for (final entry in next.entries) {
      combined[entry.key] = (combined[entry.key] ?? 0) + entry.value;
    }
    combined.removeWhere((_, value) => value == 0);
    return combined;
  }
}

/// Özet ekranı için gerçek verilerden hesaplanan aylık finans özeti.
class DashboardSummary {
  const DashboardSummary({
    required this.totalBalanceMinor,
    required this.monthlyIncomeMinor,
    required this.monthlyExpenseMinor,
    required this.recentTransactions,
  });

  final int totalBalanceMinor;
  final int monthlyIncomeMinor;
  final int monthlyExpenseMinor;
  final List<TransactionModel> recentTransactions;

  int get monthlyNetMinor => monthlyIncomeMinor - monthlyExpenseMinor;

  factory DashboardSummary.compute({
    required List<AccountModel> accounts,
    required List<TransactionModel> transactions,
    required DateTime referenceMonth,
  }) {
    var totalBalance = 0;
    for (final account in accounts) {
      if (!account.isArchived) {
        totalBalance += account.balanceMinor;
      }
    }

    var monthlyIncome = 0;
    var monthlyExpense = 0;

    for (final tx in transactions) {
      if (tx.approvalStatus != ApprovalStatus.approved) continue;
      if (tx.transactionDate.year == referenceMonth.year &&
          tx.transactionDate.month == referenceMonth.month) {
        if (tx.type == TransactionType.income) {
          monthlyIncome += tx.amountMinor;
        } else if (tx.type == TransactionType.expense) {
          monthlyExpense += tx.amountMinor;
        }
      }
    }

    return DashboardSummary(
      totalBalanceMinor: totalBalance,
      monthlyIncomeMinor: monthlyIncome,
      monthlyExpenseMinor: monthlyExpense,
      recentTransactions: transactions
          .where((tx) => tx.approvalStatus == ApprovalStatus.approved)
          .take(5)
          .toList(growable: false),
    );
  }
}
