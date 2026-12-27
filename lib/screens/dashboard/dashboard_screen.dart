import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final activeHouseholdId = ref.watch(activeHouseholdIdProvider);
    final activeHousehold = ref.watch(activeHouseholdProvider);
    final households =
        ref.watch(userHouseholdsProvider).value ?? const <HouseholdModel>[];
    final currentUser = ref.watch(authStateProvider).value;
    final activeRole = ref.watch(activeMembershipRoleProvider);
    final hideBalances = ref.watch(hideBalancesProvider);
    final canWriteTx = ref.watch(canWriteTransactionsProvider);
    final isViewer = ref.watch(isViewerProvider);
    final isArchived = ref.watch(isArchivedHouseholdProvider);

    final categoriesMap = <String, CategoryModel>{
      for (final c in categoriesAsync.value ?? const <CategoryModel>[]) c.id: c,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bütçem — Özet'),
        actions: <Widget>[
          IconButton(
            tooltip: hideBalances ? 'Bakiyeleri Göster' : 'Bakiyeleri Gizle',
            onPressed: () => ref
                .read(hideBalancesOverrideProvider.notifier)
                .toggle(hideBalances),
            icon: Icon(
              hideBalances
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
        ],
      ),
      floatingActionButton: canWriteTx
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.transactionForm),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Yeni İşlem'),
            )
          : null,
      body: summaryAsync.when(
        loading: () => const LoadingView(message: 'Finans özeti yükleniyor...'),
        error: (error, _) => ErrorView(
          message: 'Özet verileri yüklenemedi: $error',
          onRetry: () {
            ref.invalidate(accountsProvider);
            ref.invalidate(transactionsProvider);
          },
        ),
        data: (summary) {
          final accounts = accountsAsync.value ?? const <AccountModel>[];
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final incomeColor =
              isDark ? AppColors.incomeDark : AppColors.incomeLight;
          final expenseColor =
              isDark ? AppColors.expenseDark : AppColors.expenseLight;

          String maskOrFormat(int minor, {bool showPlus = false}) {
            if (hideBalances) return '•••••• ₺';
            return MoneyUtils.formatMinor(minor, showPlusSign: showPlus);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
            children: <Widget>[
              if (isArchived) ...<Widget>[
                Card(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const ListTile(
                    leading: Icon(Icons.archive_outlined),
                    title: Text('Çalışma Alanı Arşivlendi'),
                    subtitle: Text(
                      'Bu alan salt okunur durumdadır; yeni işlem, fatura veya hedef eklenemez.',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              // Gradient Hero Bakiye Kartı
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? <Color>[
                            const Color(0xFF144D30),
                            const Color(0xFF0C2E1D),
                          ]
                        : <Color>[
                            AppColors.primarySeed,
                            AppColors.primaryDeep,
                          ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primarySeed.withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Toplam Net Bakiye',
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              FinanceUiHelpers.roleLabel(activeRole),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      maskOrFormat(summary.totalBalanceMinor),
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.workspaces_outline,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Alan: ${activeHousehold?.name ?? activeHouseholdId ?? '-'}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (households.length > 1 && currentUser != null)
                          PopupMenuButton<String>(
                            tooltip: 'Çalışma Alanı Değiştir',
                            onSelected: (selectedId) {
                              if (selectedId != activeHouseholdId) {
                                ref
                                    .read(householdRepositoryProvider)
                                    .setActiveHousehold(
                                      userId: currentUser.uid,
                                      householdId: selectedId,
                                    );
                              }
                            },
                            itemBuilder: (_) => households
                                .map(
                                  (h) => CheckedPopupMenuItem<String>(
                                    value: h.id,
                                    checked: h.id == activeHouseholdId,
                                    child: Text(h.name),
                                  ),
                                )
                                .toList(growable: false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    'Alan Değiştir',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 2),
                                  Icon(
                                    Icons.expand_more_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Bu ay Gelir / Gider / Net Akış
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MetricCard(
                      label: 'Bu Ay Gelir',
                      value: maskOrFormat(
                        summary.monthlyIncomeMinor,
                        showPlus: true,
                      ),
                      color: incomeColor,
                      icon: Icons.arrow_downward_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: 'Bu Ay Gider',
                      value: maskOrFormat(-summary.monthlyExpenseMinor),
                      color: expenseColor,
                      icon: Icons.arrow_upward_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _MetricCard(
                label: 'Bu Ay Net Nakit Akışı',
                value: maskOrFormat(summary.monthlyNetMinor, showPlus: true),
                color: summary.monthlyNetMinor >= 0 ? incomeColor : expenseColor,
                icon: Icons.balance_rounded,
              ),
              const SizedBox(height: 20),

              // Hızlı Aksiyonlar (viewer için gizlenir)
              if (!isViewer) ...<Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ActionChip(
                      avatar: const Icon(Icons.account_balance_wallet_outlined),
                      label: Text('Hesaplar (${accounts.length})'),
                      onPressed: () => context.push(AppRoutes.accounts),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.category_outlined),
                      label: const Text('Kategoriler'),
                      onPressed: () => context.push(AppRoutes.categories),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              // Hesaplar Özet Şeridi
              if (accounts.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: EmptyStateView(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Henüz Hesap Eklenmemiş',
                      description:
                          'İşlem kaydedebilmek için önce bir nakit veya banka hesabı oluşturun.',
                      actionLabel:
                          ref.watch(canManageStructureProvider)
                              ? 'Hesaplara Git'
                              : null,
                      onAction: ref.watch(canManageStructureProvider)
                          ? () => context.push(AppRoutes.accounts)
                          : null,
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: accounts.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final account = accounts[index];
                      return SizedBox(
                        width: 175,
                        child: Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => context.push(AppRoutes.accounts),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    account.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  Text(
                                    maskOrFormat(account.balanceMinor),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontFeatures: const <FontFeature>[
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 20),
              Text(
                'Son İşlemler',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),

              if (summary.recentTransactions.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: EmptyStateView(
                      icon: Icons.receipt_long_outlined,
                      title: 'Henüz İşlem Yok',
                      description:
                          'Gerçek gelir veya gider işleminizi eklediğinizde burada görünecektir.',
                      actionLabel: canWriteTx ? 'İlk İşlemini Ekle' : null,
                      onAction: canWriteTx
                          ? () => context.push(AppRoutes.transactionForm)
                          : null,
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: summary.recentTransactions.map((tx) {
                      final category = tx.categoryId != null
                          ? categoriesMap[tx.categoryId!]
                          : null;
                      final txColor =
                          FinanceUiHelpers.transactionColor(context, tx.type);
                      final prefix = tx.type == TransactionType.income
                          ? '+'
                          : (tx.type == TransactionType.expense ? '-' : '');
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: txColor.withValues(alpha: 0.12),
                          child: Icon(
                            tx.type == TransactionType.income
                                ? Icons.arrow_downward_rounded
                                : (tx.type == TransactionType.expense
                                    ? Icons.arrow_upward_rounded
                                    : Icons.swap_horiz_rounded),
                            color: txColor,
                          ),
                        ),
                        title: Text(
                          tx.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${category?.name ?? FinanceUiHelpers.transactionTypeLabel(tx.type)} • ${FinanceUiHelpers.formatDate(tx.transactionDate)}',
                        ),
                        trailing: Text(
                          hideBalances
                              ? '•••• ₺'
                              : '$prefix${MoneyUtils.formatMinor(tx.amountMinor)}',
                          style: TextStyle(
                            color: txColor,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        onTap: () => context.push(
                          AppRoutes.transactionDetailPath(tx.id),
                          extra: tx,
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
