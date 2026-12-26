import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../models/models.dart';
import '../../providers/finance_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class TransactionListScreen extends ConsumerStatefulWidget {
  const TransactionListScreen({super.key});

  @override
  ConsumerState<TransactionListScreen> createState() =>
      _TransactionListScreenState();
}

class _TransactionListScreenState extends ConsumerState<TransactionListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(transactionFilterProvider);
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final rawAccounts =
        ref.watch(accountsProvider).value ?? const <AccountModel>[];
    final rawCategories =
        ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final accounts = FinanceUiHelpers.dedupeById(rawAccounts, (a) => a.id);
    final categories =
        FinanceUiHelpers.dedupeById(rawCategories, (c) => c.id);
    final canWriteTx = ref.watch(canWriteTransactionsProvider);

    final safeAccountFilter = FinanceUiHelpers.safeDropdownValue(
      filter.accountId,
      accounts.map((a) => a.id),
    );
    final safeCategoryFilter = FinanceUiHelpers.safeDropdownValue(
      filter.categoryId,
      categories.map((c) => c.id),
    );

    final accountsMap = <String, AccountModel>{
      for (final a in accounts) a.id: a,
    };
    final categoriesMap = <String, CategoryModel>{
      for (final c in categories) c.id: c,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('İşlemler'),
        actions: <Widget>[
          if (filter.hasActiveFilters)
            IconButton(
              tooltip: 'Filtreleri Temizle',
              onPressed: () {
                _searchController.clear();
                ref.read(transactionFilterProvider.notifier).clear();
              },
              icon: const Icon(Icons.filter_alt_off_outlined),
            ),
        ],
      ),
      floatingActionButton: canWriteTx
          ? FloatingActionButton(
              onPressed: () => context.push(AppRoutes.transactionForm),
              tooltip: 'Yeni İşlem',
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _searchController,
                  onChanged: (value) => ref
                      .read(transactionFilterProvider.notifier)
                      .setSearchQuery(value),
                  decoration: const InputDecoration(
                    hintText: 'İşlem başlığı veya not ara...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      FilterChip(
                        label: const Text('Tümü'),
                        selected: filter.type == null,
                        onSelected: (_) => ref
                            .read(transactionFilterProvider.notifier)
                            .setType(null),
                      ),
                      const SizedBox(width: 8),
                      for (final t in TransactionType.values) ...<Widget>[
                        FilterChip(
                          label: Text(FinanceUiHelpers.transactionTypeLabel(t)),
                          selected: filter.type == t,
                          onSelected: (_) => ref
                              .read(transactionFilterProvider.notifier)
                              .setType(filter.type == t ? null : t),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: safeAccountFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Hesap',
                          isDense: true,
                        ),
                        items: <DropdownMenuItem<String?>>[
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Tüm Hesaplar'),
                          ),
                          for (final a in accounts)
                            DropdownMenuItem<String?>(
                              value: a.id,
                              child: Text(
                                a.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) => ref
                            .read(transactionFilterProvider.notifier)
                            .setAccountId(value),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: safeCategoryFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          isDense: true,
                        ),
                        items: <DropdownMenuItem<String?>>[
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Tüm Kategoriler'),
                          ),
                          for (final c in categories)
                            DropdownMenuItem<String?>(
                              value: c.id,
                              child: Text(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) => ref
                            .read(transactionFilterProvider.notifier)
                            .setCategoryId(value),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: transactionsAsync.when(
              loading: () => const LoadingView(message: 'İşlemler yükleniyor...'),
              error: (error, _) => ErrorView(
                message: 'İşlemler yüklenemedi: $error',
                onRetry: () => ref.invalidate(transactionsProvider),
              ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: filter.hasActiveFilters
                        ? 'Kriterlere Uygun İşlem Bulunamadı'
                        : 'Henüz İşlem Kaydı Yok',
                    description: filter.hasActiveFilters
                        ? 'Arama veya filtre seçimlerini temizleyip tekrar deneyin.'
                        : 'İlk gelir, gider veya transfer işleminizi ekleyebilirsiniz.',
                    actionLabel: filter.hasActiveFilters
                        ? 'Filtreleri Temizle'
                        : (canWriteTx ? 'Yeni İşlem Ekle' : null),
                    onAction: filter.hasActiveFilters
                        ? () {
                            _searchController.clear();
                            ref.read(transactionFilterProvider.notifier).clear();
                          }
                        : (canWriteTx
                            ? () => context.push(AppRoutes.transactionForm)
                            : null),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: transactions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final tx = transactions[index];
                    final accountName =
                        accountsMap[tx.accountId]?.name ?? 'Hesap';
                    final categoryName = tx.categoryId != null
                        ? (categoriesMap[tx.categoryId!]?.name ?? 'Kategori')
                        : FinanceUiHelpers.transactionTypeLabel(tx.type);
                    final txColor =
                        FinanceUiHelpers.transactionColor(context, tx.type);
                    final prefix = tx.type == TransactionType.income
                        ? '+'
                        : (tx.type == TransactionType.expense ? '-' : '');

                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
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
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '$categoryName • $accountName • ${FinanceUiHelpers.formatDate(tx.transactionDate)}',
                        ),
                        trailing: Text(
                          '$prefix${MoneyUtils.formatMinor(tx.amountMinor)}',
                          style: TextStyle(
                            color: txColor,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        onTap: () => context.push(
                          AppRoutes.transactionDetailPath(tx.id),
                          extra: tx,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
