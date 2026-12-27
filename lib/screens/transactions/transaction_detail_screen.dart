import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class TransactionDetailScreen extends ConsumerStatefulWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
    this.initialTransaction,
  });

  final String transactionId;
  final TransactionModel? initialTransaction;

  @override
  ConsumerState<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState
    extends ConsumerState<TransactionDetailScreen> {
  bool _isDeleting = false;

  Future<void> _confirmAndDelete(TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İşlemi Sil'),
        content: Text(
          '"${tx.title}" işlemini silmek istediğinize emin misiniz? Hesap bakiyesi otomatik olarak geri alınacaktır.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    setState(() => _isDeleting = true);
    try {
      await ref.read(transactionRepositoryProvider).deleteTransaction(
            tx: tx,
            actorId: user.uid,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İşlem silindi ve bakiye güncellendi.')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      final message = e is AppException ? e.message : e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <AccountModel>[];
    final categories =
        ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final currentUid = ref.watch(authStateProvider).value?.uid;
    final profile = ref.watch(currentUserProfileProvider).value;
    final role = ref.watch(activeMembershipRoleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('İşlem Detayı')),
      body: txAsync.when(
        loading: () => const LoadingView(message: 'İşlem detayı yükleniyor...'),
        error: (error, _) => ErrorView(
          message: 'İşlem okunamadı: $error',
          onRetry: () => ref.invalidate(transactionsProvider),
        ),
        data: (transactions) {
          TransactionModel? tx = widget.initialTransaction;
          for (final item in transactions) {
            if (item.id == widget.transactionId) {
              tx = item;
              break;
            }
          }

          if (tx == null) {
            return const EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'İşlem Bulunamadı',
              description: 'Bu işlem silinmiş veya erişim kapsamı dışında.',
            );
          }

          final currentTx = tx;
          final isOwnerOrAdmin = profile?.globalRole == GlobalUserRole.admin ||
              role == HouseholdRole.owner;
          final isOwnMember = role == HouseholdRole.member &&
              currentTx.createdBy == currentUid;
          final canModify = (isOwnerOrAdmin || isOwnMember) &&
              currentTx.approvalStatus == ApprovalStatus.approved;

          final accountName = accounts
                  .where((a) => a.id == currentTx.accountId)
                  .map((a) => a.name)
                  .firstOrNull ??
              currentTx.accountId;

          final toAccountName = currentTx.toAccountId != null
              ? (accounts
                      .where((a) => a.id == currentTx.toAccountId)
                      .map((a) => a.name)
                      .firstOrNull ??
                  currentTx.toAccountId)
              : null;

          final categoryName = currentTx.categoryId != null
              ? (categories
                      .where((c) => c.id == currentTx.categoryId)
                      .map((c) => c.name)
                      .firstOrNull ??
                  currentTx.categoryId)
              : null;

          final txColor =
              FinanceUiHelpers.transactionColor(context, currentTx.type);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: txColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          FinanceUiHelpers.transactionTypeLabel(currentTx.type),
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: txColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        currentTx.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        MoneyUtils.formatMinor(currentTx.amountMinor),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: txColor,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.account_balance_wallet_outlined),
                      title: Text(
                        currentTx.type == TransactionType.transfer
                            ? 'Kaynak Hesap'
                            : 'Hesap',
                      ),
                      subtitle: Text(accountName),
                    ),
                    if (toAccountName != null) ...<Widget>[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.subdirectory_arrow_right),
                        title: const Text('Hedef Hesap'),
                        subtitle: Text(toAccountName),
                      ),
                    ],
                    if (categoryName != null) ...<Widget>[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.category_outlined),
                        title: const Text('Kategori'),
                        subtitle: Text(categoryName),
                      ),
                    ],
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: const Text('İşlem Tarihi'),
                      subtitle: Text(
                        FinanceUiHelpers.formatDateTime(
                          currentTx.transactionDate,
                        ),
                      ),
                    ),
                    if (currentTx.note != null &&
                        currentTx.note!.isNotEmpty) ...<Widget>[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.notes_rounded),
                        title: const Text('Not'),
                        subtitle: Text(currentTx.note!),
                      ),
                    ],
                  ],
                ),
              ),
              if (canModify) ...<Widget>[
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _isDeleting
                            ? null
                            : () => context.push(
                                  AppRoutes.transactionForm,
                                  extra: currentTx,
                                ),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Düzenle'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isDeleting
                            ? null
                            : () => _confirmAndDelete(currentTx),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Sil'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
