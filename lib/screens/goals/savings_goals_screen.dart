import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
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

class SavingsGoalsScreen extends ConsumerWidget {
  const SavingsGoalsScreen({super.key});

  Future<void> _showGoalDialog(
    BuildContext context,
    WidgetRef ref, {
    SavingsGoalModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final targetCtrl = TextEditingController(
      text: existing != null
          ? '${existing.targetAmountMinor ~/ 100},${(existing.targetAmountMinor % 100).toString().padLeft(2, '0')}'
          : '',
    );

    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null ? 'Yeni Birikim Hedefi' : 'Hedefi Düzenle',
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextFormField(
                      controller: titleCtrl,
                      validator: (v) => Validators.requiredText(
                        v,
                        minLength: 2,
                        fieldName: 'Hedef Adı',
                      ),
                      decoration: const InputDecoration(labelText: 'Hedef Adı'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: targetCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: Validators.positiveAmount,
                      decoration: const InputDecoration(
                        labelText: 'Hedef Tutar (₺)',
                        hintText: 'Örn. 25000,00',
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
                          final targetMinor =
                              MoneyUtils.parseToPositiveMinor(targetCtrl.text);
                          final householdId =
                              ref.read(activeHouseholdIdProvider);
                          final user = ref.read(authStateProvider).value;
                          if (targetMinor == null ||
                              householdId == null ||
                              user == null) {
                            return;
                          }

                          setDialogState(() => isSaving = true);
                          try {
                            final repo =
                                ref.read(savingsGoalRepositoryProvider);
                            if (existing == null) {
                              await repo.createGoal(
                                householdId: householdId,
                                title: titleCtrl.text,
                                targetAmountMinor: targetMinor,
                                createdBy: user.uid,
                              );
                            } else {
                              await repo.updateGoal(
                                goal: existing.copyWith(
                                  title: titleCtrl.text,
                                  targetAmountMinor: targetMinor,
                                ),
                                actorId: user.uid,
                              );
                            }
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

  Future<void> _showContributionDialog(
    BuildContext context,
    WidgetRef ref,
    SavingsGoalModel goal,
  ) async {
    final accounts = FinanceUiHelpers.dedupeById(
      ref.read(accountsProvider).value ?? const <AccountModel>[],
      (a) => a.id,
    );
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Katkı ekleyebilmek için önce bir hesap oluşturun.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var selectedAccountId = accounts.first.id;
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('${goal.title} — Katkı Ekle'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      value: selectedAccountId,
                      decoration:
                          const InputDecoration(labelText: 'Kaynak Hesap'),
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
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: Validators.positiveAmount,
                      decoration:
                          const InputDecoration(labelText: 'Katkı Tutarı (₺)'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Not (İsteğe bağlı)',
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
                          final amountMinor =
                              MoneyUtils.parseToPositiveMinor(amountCtrl.text);
                          final user = ref.read(authStateProvider).value;
                          if (amountMinor == null || user == null) return;

                          setDialogState(() => isSaving = true);
                          try {
                            await ref
                                .read(savingsGoalRepositoryProvider)
                                .addContribution(
                                  goal: goal,
                                  accountId: selectedAccountId,
                                  amountMinor: amountMinor,
                                  note: noteCtrl.text,
                                  contributedBy: user.uid,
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
                  child: const Text('Katkı Ekle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showContributionsHistory(BuildContext context, SavingsGoalModel goal) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return Consumer(
          builder: (ctx, ref, _) {
            final async = ref.watch(goalContributionsProvider(goal.id));
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${goal.title} — Katkı Geçmişi',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: async.when(
                      loading: () => const LoadingView(),
                      error: (e, _) => ErrorView(message: e.toString()),
                      data: (items) {
                        if (items.isEmpty) {
                          return const EmptyStateView(
                            title: 'Henüz Katkı Yok',
                            description: 'Bu hedefe henüz katkı eklenmemiş.',
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, index) {
                            final c = items[index];
                            return ListTile(
                              title: Text(MoneyUtils.formatMinor(c.amountMinor)),
                              subtitle: Text(
                                '${FinanceUiHelpers.formatDateTime(c.contributedAt)}${c.note != null ? ' • ${c.note}' : ''}',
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
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(savingsGoalsProvider);
    final canManage = ref.watch(canManageStructureProvider);
    final canWrite = ref.watch(canWriteTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Birikim Hedefleri')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => _showGoalDialog(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Hedef Ekle'),
            )
          : null,
      body: goalsAsync.when(
        loading: () =>
            const LoadingView(message: 'Birikim hedefleri yükleniyor...'),
        error: (error, _) => ErrorView(
          message: 'Birikim hedefleri yüklenemedi: $error',
          onRetry: () => ref.invalidate(savingsGoalsProvider),
        ),
        data: (goals) {
          if (goals.isEmpty) {
            return EmptyStateView(
              icon: Icons.savings_outlined,
              title: 'Henüz Birikim Hedefi Yok',
              description: canManage
                  ? 'Acil durum fonu veya tatil gibi hedefler oluşturup düzenli katkı ekleyebilirsiniz.'
                  : 'Çalışma alanı sahibi henüz birikim hedefi oluşturmamış.',
              actionLabel: canManage ? 'İlk Hedefi Ekle' : null,
              onAction:
                  canManage ? () => _showGoalDialog(context, ref) : null,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: goals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final goal = goals[index];
              final ratio = PlanningCalculator.usageRatio(
                spentMinor: goal.currentAmountMinor,
                limitMinor: goal.targetAmountMinor,
              );
              final pct = PlanningCalculator.usagePercent(
                spentMinor: goal.currentAmountMinor,
                limitMinor: goal.targetAmountMinor,
              );
              final statusLabel = switch (goal.status) {
                SavingsGoalStatus.completed => 'Tamamlandı',
                SavingsGoalStatus.cancelled => 'İptal',
                SavingsGoalStatus.active => 'Aktif',
              };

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
                              goal.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Chip(label: Text('$statusLabel • %$pct')),
                          if (canManage)
                            PopupMenuButton<String>(
                              onSelected: (val) async {
                                if (val == 'edit') {
                                  await _showGoalDialog(
                                    context,
                                    ref,
                                    existing: goal,
                                  );
                                } else if (val == 'delete') {
                                  final confirmed =
                                      await showDeleteConfirmDialog(
                                    context,
                                    title: 'Hedefi Sil',
                                    message:
                                        '"${goal.title}" birikim hedefini ve bağlı katkı geçmişini silmek istediğinize emin misiniz?',
                                  );
                                  if (!confirmed || !context.mounted) return;
                                  final user =
                                      ref.read(authStateProvider).value;
                                  if (user == null) return;
                                  await ref
                                      .read(savingsGoalRepositoryProvider)
                                      .deleteGoal(
                                        goal: goal,
                                        actorId: user.uid,
                                      );
                                }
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
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.14),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${MoneyUtils.formatMinor(goal.currentAmountMinor)} / ${MoneyUtils.formatMinor(goal.targetAmountMinor)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: <Widget>[
                          if (canWrite &&
                              goal.status == SavingsGoalStatus.active)
                            FilledButton.tonalIcon(
                              onPressed: () =>
                                  _showContributionDialog(context, ref, goal),
                              icon: const Icon(Icons.add_circle_outline),
                              label: const Text('Katkı Ekle'),
                            ),
                          TextButton.icon(
                            onPressed: () =>
                                _showContributionsHistory(context, goal),
                            icon: const Icon(Icons.history_rounded),
                            label: const Text('Katkı Geçmişi'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
