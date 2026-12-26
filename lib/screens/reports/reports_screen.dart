import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../providers/finance_providers.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodMonth = ref.watch(selectedReportPeriodProvider);
    final reportAsync = ref.watch(periodReportProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final incomeColor = isDark ? AppColors.incomeDark : AppColors.incomeLight;
    final expenseColor =
        isDark ? AppColors.expenseDark : AppColors.expenseLight;

    return Scaffold(
      appBar: AppBar(title: const Text('Raporlar & İstatistikler')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    IconButton(
                      tooltip: 'Önceki Ay',
                      onPressed: () => ref
                          .read(selectedReportPeriodProvider.notifier)
                          .previousMonth(),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Text(
                      'Dönem: $periodMonth',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    IconButton(
                      tooltip: 'Sonraki Ay',
                      onPressed: () => ref
                          .read(selectedReportPeriodProvider.notifier)
                          .nextMonth(),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: reportAsync.when(
              loading: () =>
                  const LoadingView(message: 'Raporlar hesaplanıyor...'),
              error: (error, _) => ErrorView(
                message: 'Rapor oluşturulamadı: $error',
                onRetry: () => ref.invalidate(transactionsProvider),
              ),
              data: (report) {
                final hasAnyInPeriod =
                    report.incomeMinor > 0 || report.expenseMinor > 0;
                final hasAny6Months = report.last6Months
                    .any((p) => p.incomeMinor > 0 || p.expenseMinor > 0);

                if (!hasAnyInPeriod && !hasAny6Months) {
                  return const EmptyStateView(
                    icon: Icons.bar_chart_rounded,
                    title: 'Raporlanacak Veri Yok',
                    description:
                        'Gerçek gelir veya gider işlemleri eklendikçe kategori dağılımı ve nakit akışı grafikleri burada görüntülenecektir.',
                  );
                }

                final maxBar = report.incomeMinor > report.expenseMinor
                    ? report.incomeMinor
                    : report.expenseMinor;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: <Widget>[
                    // Gelir vs Gider Karşılaştırması
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Gelir / Gider Karşılaştırması ($periodMonth)',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            _ComparativeBar(
                              label: 'Gelir',
                              amountMinor: report.incomeMinor,
                              maxMinor: maxBar,
                              color: incomeColor,
                            ),
                            const SizedBox(height: 10),
                            _ComparativeBar(
                              label: 'Gider',
                              amountMinor: report.expenseMinor,
                              maxMinor: maxBar,
                              color: expenseColor,
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                const Text('Net Nakit Akışı'),
                                Text(
                                  MoneyUtils.formatMinor(
                                    report.netMinor,
                                    showPlusSign: true,
                                  ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: report.netMinor >= 0
                                        ? incomeColor
                                        : expenseColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Kategori Bazlı Gider Dağılımı
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Kategori Bazlı Gider Dağılımı',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            if (report.categorySlices.isEmpty)
                              const Text('Bu dönemde gider kaydı bulunmuyor.')
                            else
                              for (final slice in report.categorySlices) ...<Widget>[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        slice.categoryName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '${MoneyUtils.formatMinor(slice.amountMinor)} (%${slice.percentage.toStringAsFixed(1)})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                LinearProgressIndicator(
                                  value: (slice.percentage / 100.0)
                                      .clamp(0.0, 1.0),
                                  color: FinanceUiHelpers.parseColorHex(
                                    slice.colorHex,
                                  ),
                                  backgroundColor:
                                      FinanceUiHelpers.parseColorHex(
                                    slice.colorHex,
                                  ).withValues(alpha: 0.14),
                                  minHeight: 9,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                const SizedBox(height: 10),
                              ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Son 6 Ay Nakit Akışı Özeti
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Son 6 Ay Nakit Akışı',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            for (final point in report.last6Months)
                              ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text(point.periodMonth),
                                subtitle: Text(
                                  'Gelir: ${MoneyUtils.formatMinor(point.incomeMinor)} • Gider: ${MoneyUtils.formatMinor(point.expenseMinor)}',
                                ),
                                trailing: Text(
                                  MoneyUtils.formatMinor(
                                    point.netMinor,
                                    showPlusSign: true,
                                  ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: point.netMinor >= 0
                                        ? incomeColor
                                        : expenseColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparativeBar extends StatelessWidget {
  const _ComparativeBar({
    required this.label,
    required this.amountMinor,
    required this.maxMinor,
    required this.color,
  });

  final String label;
  final int amountMinor;
  final int maxMinor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = maxMinor > 0 ? (amountMinor / maxMinor).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(label),
            Text(
              MoneyUtils.formatMinor(amountMinor),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: ratio,
          color: color,
          backgroundColor: color.withValues(alpha: 0.14),
          minHeight: 12,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }
}
