import '../../models/models.dart';
import 'planning_calculator.dart';

class CategoryExpenseSlice {
  const CategoryExpenseSlice({
    required this.categoryId,
    required this.categoryName,
    required this.amountMinor,
    required this.percentage,
    required this.colorHex,
  });

  final String categoryId;
  final String categoryName;
  final int amountMinor;
  final double percentage;
  final String colorHex;
}

class MonthlyCashFlowPoint {
  const MonthlyCashFlowPoint({
    required this.periodMonth,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  final String periodMonth;
  final int incomeMinor;
  final int expenseMinor;

  int get netMinor => incomeMinor - expenseMinor;
}

class PeriodReportSummary {
  const PeriodReportSummary({
    required this.periodMonth,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.categorySlices,
    required this.last6Months,
  });

  final String periodMonth;
  final int incomeMinor;
  final int expenseMinor;
  final List<CategoryExpenseSlice> categorySlices;
  final List<MonthlyCashFlowPoint> last6Months;

  int get netMinor => incomeMinor - expenseMinor;
}

/// Raporlar ve istatistikler ekranı için saf Dart hesaplamaları.
abstract final class ReportingCalculator {
  static PeriodReportSummary buildPeriodReport({
    required String periodMonth,
    required List<TransactionModel> transactions,
    required List<CategoryModel> categories,
  }) {
    final categoryMap = <String, CategoryModel>{
      for (final c in categories) c.id: c,
    };

    var periodIncome = 0;
    var periodExpense = 0;
    final byCategory = <String, int>{};

    for (final tx in transactions) {
      if (tx.approvalStatus != ApprovalStatus.approved) continue;
      final txMonth = PlanningCalculator.periodMonthFromDate(tx.transactionDate);
      if (txMonth != periodMonth) continue;

      if (tx.type == TransactionType.income) {
        periodIncome += tx.amountMinor;
      } else if (tx.type == TransactionType.expense) {
        periodExpense += tx.amountMinor;
        final catId = tx.categoryId ?? 'other';
        byCategory[catId] = (byCategory[catId] ?? 0) + tx.amountMinor;
      }
    }

    final slices = byCategory.entries.map((entry) {
      final cat = categoryMap[entry.key];
      final pct = periodExpense > 0 ? (entry.value * 100.0) / periodExpense : 0.0;
      return CategoryExpenseSlice(
        categoryId: entry.key,
        categoryName: cat?.name ?? 'Diğer',
        amountMinor: entry.value,
        percentage: pct,
        colorHex: cat?.colorHex ?? '#546E7A',
      );
    }).toList()
      ..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));

    // Seçilen dönemi bitiş alarak son 6 ay nakit akışı
    final parts = periodMonth.split('-');
    final refYear = int.tryParse(parts[0]) ?? DateTime.now().year;
    final refMonth = parts.length > 1
        ? (int.tryParse(parts[1]) ?? DateTime.now().month)
        : DateTime.now().month;

    final last6Months = <MonthlyCashFlowPoint>[];
    for (var offset = 5; offset >= 0; offset--) {
      final dt = DateTime(refYear, refMonth - offset);
      final pm = PlanningCalculator.periodMonthFromDate(dt);
      var inc = 0;
      var exp = 0;
      for (final tx in transactions) {
        if (tx.approvalStatus != ApprovalStatus.approved) continue;
        if (PlanningCalculator.periodMonthFromDate(tx.transactionDate) != pm) {
          continue;
        }
        if (tx.type == TransactionType.income) inc += tx.amountMinor;
        if (tx.type == TransactionType.expense) exp += tx.amountMinor;
      }
      last6Months.add(
        MonthlyCashFlowPoint(
          periodMonth: pm,
          incomeMinor: inc,
          expenseMinor: exp,
        ),
      );
    }

    return PeriodReportSummary(
      periodMonth: periodMonth,
      incomeMinor: periodIncome,
      expenseMinor: periodExpense,
      categorySlices: List<CategoryExpenseSlice>.unmodifiable(slices),
      last6Months: List<MonthlyCashFlowPoint>.unmodifiable(last6Months),
    );
  }
}
