import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../core/utils/planning_calculator.dart';
import '../../core/utils/validators.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../providers/planning_providers.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  Future<void> _showBudgetDialog(
    BuildContext context,
    WidgetRef ref, {
    BudgetModel? existing,
  }) async {
    final categories = FinanceUiHelpers.dedupeById(
      (ref.read(categoriesProvider).value ?? const <CategoryModel>[])
          .where((c) => c.type == CategoryType.expense),
      (c) => c.id,
    );

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bütçe tanımlayabilmek için önce en az bir gider kategorisi oluşturun.',
          ),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    var selectedCategoryId = FinanceUiHelpers.safeDropdownValue(
          existing?.categoryId,
          categories.map((c) => c.id),
        ) ??
        categories.first.id;
    final limitCtrl = TextEditingController(
      text: existing != null
          ? '${existing.limitMinor ~/ 100},${(existing.limitMinor % 100).toString().padLeft(2, '0')}'
          : '',
    );
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'Yeni Bütçe Limiti' : 'Bütçeyi Düzenle'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem<String>(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: existing != null
                          ? null
                          : (val) {
                              if (val != null) {
                                setDialogState(() => selectedCategoryId = val);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: limitCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: Validators.positiveAmount,
                      decoration: const InputDecoration(
                        labelText: 'Aylık Limit (₺)',
                        hintText: 'Örn. 5000,00',
                      ),
                    ),
                  ],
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
                          final limitMinor =
                              MoneyUtils.parseToPositiveMinor(limitCtrl.text);
                          final householdId =
                              ref.read(activeHouseholdIdProvider);
                          final user = ref.read(authStateProvider).value;
                          final periodMonth =
                              ref.read(selectedBudgetPeriodProvider);
                          if (limitMinor == null ||
                              householdId == null ||
                              user == null) {
                            return;
                          }

                          setDialogState(() => isSaving = true);
                          try {
                            await ref.read(budgetRepositoryProvider).saveBudget(
                                  householdId: householdId,
                                  categoryId: selectedCategoryId,
                                  periodMonth: periodMonth,
                                  limitMinor: limitMinor,
                                  actorId: user.uid,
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
    final periodMonth = ref.watch(selectedBudgetPeriodProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final categories =
        ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final canManage = ref.watch(canManageStructureProvider);

    final categoriesMap = <String, CategoryModel>{
      for (final c in categories) c.id: c,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Bütçeler & Limitler')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => _showBudgetDialog(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Bütçe Ekle'),
            )
          : null,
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
                          .read(selectedBudgetPeriodProvider.notifier)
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
                          .read(selectedBudgetPeriodProvider.notifier)
                          .nextMonth(),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: budgetsAsync.when(
              loading: () => const LoadingView(message: 'Bütçeler yükleniyor...'),
              error: (error, _) => ErrorView(
                message: 'Bütçeler yüklenemedi: $error',
                onRetry: () => ref.invalidate(budgetsProvider),
              ),
              data: (budgets) {
                if (budgets.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.pie_chart_outline_rounded,
                    title: '$periodMonth Dönemi İçin Bütçe Yok',
                    description: canManage
                        ? 'Kategori bazlı harcama limiti belirleyerek harcamalarınızı kontrol altına alabilirsiniz.'
                        : 'Çalışma alanı sahibi bu dönem için bütçe tanımlamamış.',
                    actionLabel: canManage ? 'Bütçe Tanımla' : null,
                    onAction: canManage
                        ? () => _showBudgetDialog(context, ref)
                        : null,
                  );
                }

                var totalLimit = 0;
                var totalSpent = 0;
                for (final b in budgets) {
                  totalLimit += b.limitMinor;
                  totalSpent += b.spentMinor;
                }

                final isDark = Theme.of(context).brightness == Brightness.dark;
                final warningColor =
                    isDark ? AppColors.warningDark : AppColors.warningLight;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  children: <Widget>[
                    Card(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Text('Toplam Harcanan'),
                                Text(
                                  MoneyUtils.formatMinor(totalSpent),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const <FontFeature>[
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                const Text('Toplam Limit'),
                                Text(
                                  MoneyUtils.formatMinor(totalLimit),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const <FontFeature>[
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final budget in budgets) ...<Widget>[
                      _BudgetItemCard(
                        budget: budget,
                        categoryName:
                            categoriesMap[budget.categoryId]?.name ?? 'Kategori',
                        warningColor: warningColor,
                        canManage: canManage,
                        onEdit: () => _showBudgetDialog(
                          context,
                          ref,
                          existing: budget,
                        ),
                        onDelete: () async {
                          final confirmed = await showDeleteConfirmDialog(
                            context,
                            title: 'Bütçe Limitini Sil',
                            message:
                                'Bu dönemdeki kategori bütçe limitini silmek istediğinize emin misiniz?',
                          );
                          if (!confirmed || !context.mounted) return;
                          final user = ref.read(authStateProvider).value;
                          if (user == null) return;
                          await ref.read(budgetRepositoryProvider).deleteBudget(
                                budget: budget,
                                actorId: user.uid,
                              );
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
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

class _BudgetItemCard extends StatelessWidget {
  const _BudgetItemCard({
    required this.budget,
    required this.categoryName,
    required this.warningColor,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  final BudgetModel budget;
  final String categoryName;
  final Color warningColor;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ratio = PlanningCalculator.usageRatio(
      spentMinor: budget.spentMinor,
      limitMinor: budget.limitMinor,
    );
    final percent = PlanningCalculator.usagePercent(
      spentMinor: budget.spentMinor,
      limitMinor: budget.limitMinor,
    );
    final alert = PlanningCalculator.alertLevel(
      spentMinor: budget.spentMinor,
      limitMinor: budget.limitMinor,
      warningThresholdPercent: budget.alertThresholdPercent,
    );

    final colorScheme = Theme.of(context).colorScheme;
    final progressColor = switch (alert) {
      BudgetAlertLevel.exceeded100 => colorScheme.error,
      BudgetAlertLevel.warning80 => warningColor,
      BudgetAlertLevel.normal => colorScheme.primary,
    };

    final warningText = PlanningCalculator.buildBudgetAlertText(
      spentMinor: budget.spentMinor,
      limitMinor: budget.limitMinor,
      formattedOverAmount: MoneyUtils.formatMinor(
        (budget.spentMinor - budget.limitMinor).abs(),
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    categoryName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '%$percent',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: progressColor,
                  ),
                ),
                if (canManage)
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      if (val == 'edit') onEdit();
                      if (val == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Text('Düzenle'),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Sil'),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              color: progressColor,
              backgroundColor: progressColor.withValues(alpha: 0.14),
              minHeight: 10,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Harcanan: ${MoneyUtils.formatMinor(budget.spentMinor)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'Limit: ${MoneyUtils.formatMinor(budget.limitMinor)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            if (warningText != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                warningText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: progressColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
