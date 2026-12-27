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
import '../../providers/planning_providers.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class RecurringBillsScreen extends ConsumerWidget {
  const RecurringBillsScreen({super.key});

  Future<void> _showBillDialog(BuildContext context, WidgetRef ref) async {
    final categories = FinanceUiHelpers.dedupeById(
      (ref.read(categoriesProvider).value ?? const <CategoryModel>[])
          .where((c) => c.type == CategoryType.expense),
      (c) => c.id,
    );

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Önce en az bir gider kategorisi eklemelisiniz.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    var categoryId = categories.first.id;
    var dueDate = DateTime.now().add(const Duration(days: 7));
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Yeni Fatura'),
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
                          fieldName: 'Fatura Adı',
                        ),
                        decoration:
                            const InputDecoration(labelText: 'Fatura Adı'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: Validators.positiveAmount,
                        decoration:
                            const InputDecoration(labelText: 'Tutar (₺)'),
                      ),
                      const SizedBox(height: 12),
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
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: dueDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setDialogState(() => dueDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          'Son Ödeme: ${FinanceUiHelpers.formatDate(dueDate)}',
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
                            await ref.read(billRepositoryProvider).createBill(
                                  householdId: householdId,
                                  categoryId: categoryId,
                                  title: titleCtrl.text,
                                  amountMinor: amountMinor,
                                  dueDate: dueDate,
                                  createdBy: user.uid,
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
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showPayBillDialog(
    BuildContext context,
    WidgetRef ref,
    BillModel bill,
  ) async {
    final accounts = FinanceUiHelpers.dedupeById(
      ref.read(accountsProvider).value ?? const <AccountModel>[],
      (a) => a.id,
    );
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ödeme yapabilmek için önce bir hesap ekleyin.'),
        ),
      );
      return;
    }

    var selectedAccountId = accounts.first.id;
    var isSaving = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Faturayı Öde'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${bill.title} (${MoneyUtils.formatMinor(bill.amountMinor)})',
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedAccountId,
                    decoration: const InputDecoration(labelText: 'Ödenecek Hesap'),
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
                        setDialogState(() => selectedAccountId = val);
                      }
                    },
                  ),
                ],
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
                          final user = ref.read(authStateProvider).value;
                          if (user == null) return;
                          setDialogState(() => isSaving = true);
                          try {
                            await ref
                                .read(billRepositoryProvider)
                                .markBillAsPaid(
                                  bill: bill,
                                  accountId: selectedAccountId,
                                  actorId: user.uid,
                                  actorRole: ref.read(activeMembershipRoleProvider),
                                  approvalThresholdMinor: ref
                                      .read(activeHouseholdProvider)
                                      ?.approvalThresholdMinor,
                                );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Fatura ödendi ve gider işlemi oluşturuldu.',
                                  ),
                                ),
                              );
                            }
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
                  child: const Text('Ödendi İşaretle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showRuleDialog(BuildContext context, WidgetRef ref) async {
    final accounts = FinanceUiHelpers.dedupeById(
      ref.read(accountsProvider).value ?? const <AccountModel>[],
      (a) => a.id,
    );
    final categories = FinanceUiHelpers.dedupeById(
      ref.read(categoriesProvider).value ?? const <CategoryModel>[],
      (c) => c.id,
    );
    if (accounts.isEmpty || categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Önce en az bir hesap ve kategori oluşturmalısınız.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    var type = CategoryType.expense;
    var frequency = RecurrenceFrequency.monthly;
    var accountId = accounts.first.id;
    var categoryId = categories.first.id;
    var nextRunAt = DateTime.now();
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final filteredCats = categories
                .where((c) => c.type == type)
                .toList(growable: false);
            if (filteredCats.isNotEmpty &&
                !filteredCats.any((c) => c.id == categoryId)) {
              categoryId = filteredCats.first.id;
            }

            return AlertDialog(
              title: const Text('Yeni Tekrarlayan Kural'),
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
                          fieldName: 'Kural Adı',
                        ),
                        decoration:
                            const InputDecoration(labelText: 'Kural Adı'),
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
                      DropdownButtonFormField<CategoryType>(
                        value: type,
                        decoration: const InputDecoration(labelText: 'Tür'),
                        items: const <DropdownMenuItem<CategoryType>>[
                          DropdownMenuItem<CategoryType>(
                            value: CategoryType.expense,
                            child: Text('Gider'),
                          ),
                          DropdownMenuItem<CategoryType>(
                            value: CategoryType.income,
                            child: Text('Gelir'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setDialogState(() => type = val);
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<RecurrenceFrequency>(
                        value: frequency,
                        decoration: const InputDecoration(labelText: 'Sıklık'),
                        items: const <DropdownMenuItem<RecurrenceFrequency>>[
                          DropdownMenuItem<RecurrenceFrequency>(
                            value: RecurrenceFrequency.daily,
                            child: Text('Günlük'),
                          ),
                          DropdownMenuItem<RecurrenceFrequency>(
                            value: RecurrenceFrequency.weekly,
                            child: Text('Haftalık'),
                          ),
                          DropdownMenuItem<RecurrenceFrequency>(
                            value: RecurrenceFrequency.monthly,
                            child: Text('Aylık'),
                          ),
                          DropdownMenuItem<RecurrenceFrequency>(
                            value: RecurrenceFrequency.yearly,
                            child: Text('Yıllık'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => frequency = val);
                          }
                        },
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
                      if (filteredCats.isNotEmpty)
                        DropdownButtonFormField<String>(
                          value: categoryId,
                          decoration:
                              const InputDecoration(labelText: 'Kategori'),
                          items: filteredCats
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
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: nextRunAt,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setDialogState(() => nextRunAt = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          'Başlangıç / Sonraki: ${FinanceUiHelpers.formatDate(nextRunAt)}',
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
                          if (!(formKey.currentState?.validate() ?? false) ||
                              filteredCats.isEmpty) {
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
                                .read(recurringRuleRepositoryProvider)
                                .createRule(
                                  householdId: householdId,
                                  accountId: accountId,
                                  categoryId: categoryId,
                                  type: type,
                                  title: titleCtrl.text,
                                  amountMinor: amountMinor,
                                  frequency: frequency,
                                  nextRunAt: nextRunAt,
                                  createdBy: user.uid,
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
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(billsProvider);
    final rulesAsync = ref.watch(recurringRulesProvider);
    final canManage = ref.watch(canManageStructureProvider);
    final canWrite = ref.watch(canWriteTransactionsProvider);
    final syncState = ref.watch(planningSyncControllerProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Faturalar & Kurallar'),
          actions: <Widget>[
            if (canManage)
              IconButton(
                tooltip: 'Şimdi Senkronize Et',
                onPressed: syncState.isLoading
                    ? null
                    : () async {
                        final result = await ref
                            .read(planningSyncControllerProvider.notifier)
                            .syncNow();
                        if (context.mounted && result != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Senkronizasyon: ${result.generatedTransactions} işlem, ${result.overdueBillsMarked} geciken fatura, ${result.budgetAlertsCreated} uyarı.',
                              ),
                            ),
                          );
                        }
                      },
                icon: syncState.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded),
              ),
          ],
          bottom: const TabBar(
            tabs: <Tab>[
              Tab(text: 'Faturalar'),
              Tab(text: 'Tekrarlayan Kurallar'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            // Sekme 1: Faturalar
            Scaffold(
              floatingActionButton: canManage
                  ? FloatingActionButton.extended(
                      onPressed: () => _showBillDialog(context, ref),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Fatura Ekle'),
                    )
                  : null,
              body: billsAsync.when(
                loading: () =>
                    const LoadingView(message: 'Faturalar yükleniyor...'),
                error: (error, _) => ErrorView(
                  message: 'Faturalar yüklenemedi: $error',
                  onRetry: () => ref.invalidate(billsProvider),
                ),
                data: (bills) {
                  if (bills.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.receipt_outlined,
                      title: 'Fatura Kaydı Yok',
                      description: canManage
                          ? 'Elektrik, su, internet gibi faturalarınızı ekleyip vade takibi yapabilirsiniz.'
                          : 'Çalışma alanı sahibi henüz fatura eklememiş.',
                      actionLabel: canManage ? 'Fatura Ekle' : null,
                      onAction: canManage
                          ? () => _showBillDialog(context, ref)
                          : null,
                    );
                  }

                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: bills.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final bill = bills[index];
                      final statusColor = switch (bill.status) {
                        BillStatus.paid =>
                          isDark ? AppColors.incomeDark : AppColors.incomeLight,
                        BillStatus.overdue =>
                          Theme.of(context).colorScheme.error,
                        BillStatus.unpaid => isDark
                            ? AppColors.warningDark
                            : AppColors.warningLight,
                      };
                      final statusText = switch (bill.status) {
                        BillStatus.paid => 'Ödendi',
                        BillStatus.overdue => 'Gecikmiş',
                        BillStatus.unpaid => 'Bekliyor',
                      };

                      return Card(
                        child: ListTile(
                          title: Text(bill.title),
                          subtitle: Text(
                            'Son Ödeme: ${FinanceUiHelpers.formatDate(bill.dueDate)} • $statusText',
                            style: TextStyle(color: statusColor),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                MoneyUtils.formatMinor(bill.amountMinor),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (canWrite && bill.status != BillStatus.paid)
                                IconButton(
                                  tooltip: 'Ödendi İşaretle',
                                  onPressed: () =>
                                      _showPayBillDialog(context, ref, bill),
                                  icon: const Icon(
                                    Icons.check_circle_outline_rounded,
                                  ),
                                ),
                              if (canManage)
                                IconButton(
                                  tooltip: 'Sil',
                                  onPressed: () async {
                                    final confirmed =
                                        await showDeleteConfirmDialog(
                                      context,
                                      title: 'Faturayı Sil',
                                      message:
                                          '"${bill.title}" faturasını silmek istediğinize emin misiniz?',
                                    );
                                    if (!confirmed || !context.mounted) return;
                                    final user =
                                        ref.read(authStateProvider).value;
                                    if (user == null) return;
                                    await ref
                                        .read(billRepositoryProvider)
                                        .deleteBill(
                                          bill: bill,
                                          actorId: user.uid,
                                        );
                                  },
                                  icon: const Icon(Icons.delete_outline_rounded),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Sekme 2: Tekrarlayan Kurallar
            Scaffold(
              floatingActionButton: canManage
                  ? FloatingActionButton.extended(
                      onPressed: () => _showRuleDialog(context, ref),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Kural Ekle'),
                    )
                  : null,
              body: rulesAsync.when(
                loading: () =>
                    const LoadingView(message: 'Kurallar yükleniyor...'),
                error: (error, _) => ErrorView(
                  message: 'Tekrarlayan kurallar yüklenemedi: $error',
                  onRetry: () => ref.invalidate(recurringRulesProvider),
                ),
                data: (rules) {
                  if (rules.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.repeat_rounded,
                      title: 'Tekrarlayan Kural Yok',
                      description: canManage
                          ? 'Kira, maaş veya düzenli abonelikler için tekrarlayan kural ekleyebilirsiniz.'
                          : 'Çalışma alanı sahibi henüz tekrarlayan kural eklememiş.',
                      actionLabel: canManage ? 'Kural Ekle' : null,
                      onAction: canManage
                          ? () => _showRuleDialog(context, ref)
                          : null,
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: rules.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final rule = rules[index];
                      final freqText = switch (rule.frequency) {
                        RecurrenceFrequency.daily => 'Günlük',
                        RecurrenceFrequency.weekly => 'Haftalık',
                        RecurrenceFrequency.monthly => 'Aylık',
                        RecurrenceFrequency.yearly => 'Yıllık',
                      };

                      return Card(
                        child: ListTile(
                          title: Text(rule.title),
                          subtitle: Text(
                            '$freqText • Sonraki: ${FinanceUiHelpers.formatDate(rule.nextRunAt)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                MoneyUtils.formatMinor(rule.amountMinor),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (canManage) ...<Widget>[
                                Switch(
                                  value: rule.isActive,
                                  onChanged: (val) async {
                                    final user =
                                        ref.read(authStateProvider).value;
                                    if (user == null) return;
                                    await ref
                                        .read(recurringRuleRepositoryProvider)
                                        .updateRule(
                                          rule: rule.copyWith(isActive: val),
                                          actorId: user.uid,
                                        );
                                  },
                                ),
                                IconButton(
                                  tooltip: 'Sil',
                                  onPressed: () async {
                                    final confirmed =
                                        await showDeleteConfirmDialog(
                                      context,
                                      title: 'Kuralı Sil',
                                      message:
                                          '"${rule.title}" tekrarlayan kuralını silmek istediğinize emin misiniz?',
                                    );
                                    if (!confirmed || !context.mounted) return;
                                    final user =
                                        ref.read(authStateProvider).value;
                                    if (user == null) return;
                                    await ref
                                        .read(recurringRuleRepositoryProvider)
                                        .deleteRule(
                                          rule: rule,
                                          actorId: user.uid,
                                        );
                                  },
                                  icon: const Icon(Icons.delete_outline_rounded),
                                ),
                              ],
                            ],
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
      ),
    );
  }
}
