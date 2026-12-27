import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class ExpenseApprovalsScreen extends ConsumerWidget {
  const ExpenseApprovalsScreen({super.key});

  Future<void> _showCreateRequestDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final accounts = FinanceUiHelpers.dedupeById(
      ref.read(accountsProvider).value ?? const <AccountModel>[],
      (a) => a.id,
    );
    final categories = FinanceUiHelpers.dedupeById(
      (ref.read(categoriesProvider).value ?? const <CategoryModel>[])
          .where((c) => c.type == CategoryType.expense),
      (c) => c.id,
    );

    if (accounts.isEmpty || categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Talep oluşturabilmek için en az bir hesap ve gider kategorisi bulunmalıdır.',
          ),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var accountId = accounts.first.id;
    var categoryId = categories.first.id;
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Harcama Onay Talebi'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextFormField(
                        controller: titleCtrl,
                        validator: (v) => Validators.requiredText(
                          v,
                          minLength: 2,
                          fieldName: 'Başlık',
                        ),
                        decoration: const InputDecoration(labelText: 'Başlık'),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: Validators.positiveAmount,
                        decoration:
                            const InputDecoration(labelText: 'Tutar (₺)'),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: accountId,
                        decoration: const InputDecoration(labelText: 'Hesap'),
                        items: accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(a.name),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => accountId = val);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: categoryId,
                        decoration:
                            const InputDecoration(labelText: 'Kategori'),
                        items: categories
                            .map(
                              (c) => DropdownMenuItem<String>(
                                value: c.id,
                                child: Text(c.name),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => categoryId = val);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: noteCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Açıklama (İsteğe bağlı)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Vazgeç'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amountMinor =
                              MoneyUtils.parseToPositiveMinor(amountCtrl.text);
                          final householdId =
                              ref.read(activeHouseholdIdProvider);
                          final user = ref.read(authStateProvider).value;
                          if (amountMinor == null ||
                              householdId == null ||
                              user == null) {
                            return;
                          }

                          setDialogState(() => isSaving = true);
                          try {
                            await ref
                                .read(expenseApprovalRepositoryProvider)
                                .createApprovalRequest(
                                  householdId: householdId,
                                  accountId: accountId,
                                  categoryId: categoryId,
                                  amountMinor: amountMinor,
                                  title: titleCtrl.text,
                                  note: noteCtrl.text,
                                  transactionDate: DateTime.now(),
                                  requestedBy: user.uid,
                                );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } catch (e) {
                            if (ctx.mounted) {
                              setDialogState(() => isSaving = false);
                            }
                            if (context.mounted) {
                              final msg =
                                  e is AppException ? e.message : e.toString();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            }
                          }
                        },
                  child: const Text('Talep Gönder'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    ExpenseApprovalModel approval, {
    required bool approve,
  }) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final noteCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(approve ? 'Harcamayı Onayla' : 'Harcamayı Reddet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              approve
                  ? 'Onaylandığında hesap bakiyesinden ${MoneyUtils.formatMinor(approval.amountMinor)} düşülecektir.'
                  : 'Bu harcama talebi reddedilecektir.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Karar Notu (İsteğe bağlı)',
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(approve ? 'Onayla' : 'Reddet'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(expenseApprovalRepositoryProvider).decideApproval(
            approval: approval,
            approve: approve,
            reviewerId: user.uid,
            reviewNote: noteCtrl.text,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              approve
                  ? 'Harcama onaylandı ve bakiye güncellendi.'
                  : 'Harcama reddedildi.',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        final msg = e is AppException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  Future<void> _cancelRequest(
    BuildContext context,
    WidgetRef ref,
    ExpenseApprovalModel approval,
  ) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final confirmed = await showDeleteConfirmDialog(
      context,
      title: 'Onay Talebini İptal Et',
      message:
          '${MoneyUtils.formatMinor(approval.amountMinor)} tutarındaki bekleyen talebi iptal etmek istediğinize emin misiniz?',
      confirmLabel: 'İptal Et',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(expenseApprovalRepositoryProvider).cancelApproval(
            approval: approval,
            actorId: user.uid,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Onay talebi iptal edildi.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        final msg = e is AppException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approvalsAsync = ref.watch(expenseApprovalsProvider);
    final currentUser = ref.watch(authStateProvider).value;
    final memberUsers =
        ref.watch(activeHouseholdMembersUsersProvider).value ??
        const <String, UserModel>{};
    final canWrite = ref.watch(canWriteTransactionsProvider);
    final canDecide = ref.watch(canManageStructureProvider);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Harcama Onayları'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: <Tab>[
              Tab(text: 'Bekleyen'),
              Tab(text: 'Onaylanan'),
              Tab(text: 'Reddedilen'),
              Tab(text: 'İptal'),
            ],
          ),
        ),
        floatingActionButton: canWrite
            ? FloatingActionButton.extended(
                onPressed: () => _showCreateRequestDialog(context, ref),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Talep Oluştur'),
              )
            : null,
        body: approvalsAsync.when(
          loading: () =>
              const LoadingView(message: 'Onay talepleri yükleniyor...'),
          error: (error, _) => ErrorView(
            message: 'Onay talepleri yüklenemedi: $error',
            onRetry: () => ref.invalidate(expenseApprovalsProvider),
          ),
          data: (approvals) {
            // member rolü yalnızca kendi gönderdiği onay taleplerini görür
            final visibleApprovals = canDecide
                ? approvals
                : approvals
                    .where((a) => a.requestedBy == currentUser?.uid)
                    .toList(growable: false);

            return TabBarView(
              children: <Widget>[
                _ApprovalListTab(
                  items: visibleApprovals
                      .where((a) => a.status == ApprovalStatus.pending)
                      .toList(growable: false),
                  emptyTitle: 'Bekleyen Onay Talebi Yok',
                  canDecide: canDecide,
                  currentUserId: currentUser?.uid,
                  memberUsers: memberUsers,
                  onApprove: (a) => _decide(context, ref, a, approve: true),
                  onReject: (a) => _decide(context, ref, a, approve: false),
                  onCancel: (a) => _cancelRequest(context, ref, a),
                ),
                _ApprovalListTab(
                  items: visibleApprovals
                      .where((a) => a.status == ApprovalStatus.approved)
                      .toList(growable: false),
                  emptyTitle: 'Onaylanan Talep Yok',
                  canDecide: false,
                  currentUserId: currentUser?.uid,
                  memberUsers: memberUsers,
                ),
                _ApprovalListTab(
                  items: visibleApprovals
                      .where((a) => a.status == ApprovalStatus.rejected)
                      .toList(growable: false),
                  emptyTitle: 'Reddedilen Talep Yok',
                  canDecide: false,
                  currentUserId: currentUser?.uid,
                  memberUsers: memberUsers,
                ),
                _ApprovalListTab(
                  items: visibleApprovals
                      .where((a) => a.status == ApprovalStatus.cancelled)
                      .toList(growable: false),
                  emptyTitle: 'İptal Edilen Talep Yok',
                  canDecide: false,
                  currentUserId: currentUser?.uid,
                  memberUsers: memberUsers,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ApprovalListTab extends StatelessWidget {
  const _ApprovalListTab({
    required this.items,
    required this.emptyTitle,
    required this.canDecide,
    required this.currentUserId,
    required this.memberUsers,
    this.onApprove,
    this.onReject,
    this.onCancel,
  });

  final List<ExpenseApprovalModel> items;
  final String emptyTitle;
  final bool canDecide;
  final String? currentUserId;
  final Map<String, UserModel> memberUsers;
  final ValueChanged<ExpenseApprovalModel>? onApprove;
  final ValueChanged<ExpenseApprovalModel>? onReject;
  final ValueChanged<ExpenseApprovalModel>? onCancel;

  String _requesterLabel(String requestedBy) {
    final user = memberUsers[requestedBy];
    final baseLabel = user != null && user.displayName.trim().isNotEmpty
        ? user.displayName.trim()
        : (user != null && user.email.trim().isNotEmpty
              ? user.email.trim()
              : (requestedBy.length > 8
                    ? '${requestedBy.substring(0, 8)}...'
                    : requestedBy));
    final isMe = currentUserId != null && currentUserId == requestedBy;
    return isMe ? '$baseLabel (Siz)' : baseLabel;
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyStateView(
        icon: Icons.fact_check_outlined,
        title: emptyTitle,
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        final statusColor = switch (item.status) {
          ApprovalStatus.approved =>
            isDark ? AppColors.incomeDark : AppColors.incomeLight,
          ApprovalStatus.rejected => Theme.of(context).colorScheme.error,
          ApprovalStatus.cancelled =>
            Theme.of(context).colorScheme.onSurfaceVariant,
          ApprovalStatus.pending =>
            isDark ? AppColors.warningDark : AppColors.warningLight,
        };
        final canCancelOwn = item.status == ApprovalStatus.pending &&
            currentUserId != null &&
            item.requestedBy == currentUserId &&
            onCancel != null;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      MoneyUtils.formatMinor(item.amountMinor),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                    ),
                    Text(
                      FinanceUiHelpers.formatDateTime(item.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Talep Eden: ${_requesterLabel(item.requestedBy)}'),
                if (item.reviewNote != null &&
                    item.reviewNote!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text('Not: ${item.reviewNote}'),
                ],
                if (canDecide &&
                    item.status == ApprovalStatus.pending) ...<Widget>[
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => onApprove?.call(item),
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Onayla'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => onReject?.call(item),
                          icon: const Icon(Icons.close_rounded),
                          label: const Text('Reddet'),
                        ),
                      ),
                    ],
                  ),
                ] else if (canCancelOwn) ...<Widget>[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => onCancel?.call(item),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('İptal Et'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
