import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  Future<void> _showAccountDialog(
    BuildContext context,
    WidgetRef ref, {
    AccountModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final balanceCtrl = TextEditingController(
      text: existing == null ? '0' : '',
    );
    var selectedType = existing?.type ?? AccountType.cash;
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'Yeni Hesap' : 'Hesabı Düzenle'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextFormField(
                        controller: nameCtrl,
                        validator: (v) => Validators.requiredText(
                          v,
                          minLength: 2,
                          fieldName: 'Hesap Adı',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Hesap Adı',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<AccountType>(
                        value: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Hesap Türü',
                        ),
                        items: AccountType.values
                            .map(
                              (t) => DropdownMenuItem<AccountType>(
                                value: t,
                                child: Text(
                                  FinanceUiHelpers.accountTypeLabel(t),
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedType = val);
                          }
                        },
                      ),
                      if (existing == null) ...<Widget>[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: balanceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Açılış Bakiyesi (₺)',
                            hintText: 'Örn. 0 veya 1500,00',
                          ),
                        ),
                      ],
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

                          final householdId = ref.read(activeHouseholdIdProvider);
                          final user = ref.read(authStateProvider).value;
                          if (householdId == null || user == null) return;

                          setDialogState(() => isSaving = true);
                          try {
                            final repo = ref.read(accountRepositoryProvider);
                            if (existing == null) {
                              final rawBalance = balanceCtrl.text.trim();
                              final initialMinor = (rawBalance.isEmpty ||
                                      rawBalance == '0' ||
                                      rawBalance == '0,00')
                                  ? 0
                                  : (MoneyUtils.parseToPositiveMinor(
                                          rawBalance) ??
                                      -1);
                              if (initialMinor < 0) {
                                if (ctx.mounted) {
                                  setDialogState(() => isSaving = false);
                                }
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Geçerli bir açılış bakiyesi girin.',
                                      ),
                                    ),
                                  );
                                }
                                return;
                              }
                              await repo.createAccount(
                                householdId: householdId,
                                name: nameCtrl.text,
                                type: selectedType,
                                initialBalanceMinor: initialMinor,
                                createdBy: user.uid,
                              );
                            } else {
                              await repo.updateAccount(
                                account: existing.copyWith(
                                  name: nameCtrl.text,
                                  type: selectedType,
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

  Future<void> _archiveOrDelete(
    BuildContext context,
    WidgetRef ref,
    AccountModel account, {
    required bool archiveOnly,
  }) async {
    final confirmed = await showDeleteConfirmDialog(
      context,
      title: archiveOnly ? 'Hesabı Arşivle' : 'Hesabı Sil',
      message: archiveOnly
          ? '"${account.name}" hesabını arşivlemek istediğinize emin misiniz?'
          : '"${account.name}" hesabını kalıcı olarak silmek istediğinize emin misiniz?',
      confirmLabel: archiveOnly ? 'Arşivle' : 'Sil',
    );
    if (!confirmed || !context.mounted) return;

    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    try {
      final repo = ref.read(accountRepositoryProvider);
      if (archiveOnly) {
        await repo.updateAccount(
          account: account.copyWith(isArchived: true),
          actorId: user.uid,
        );
      } else {
        await repo.deleteAccount(account: account, actorId: user.uid);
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
    final accountsAsync = ref.watch(accountsProvider);
    final canManage = ref.watch(canManageStructureProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hesaplar / Cüzdanlar')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => _showAccountDialog(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Hesap Ekle'),
            )
          : null,
      body: accountsAsync.when(
        loading: () => const LoadingView(message: 'Hesaplar yükleniyor...'),
        error: (error, _) => ErrorView(
          message: 'Hesaplar yüklenemedi: $error',
          onRetry: () => ref.invalidate(accountsProvider),
        ),
        data: (accounts) {
          if (accounts.isEmpty) {
            return EmptyStateView(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Henüz Hesap Tanımlanmamış',
              description: canManage
                  ? 'Nakit, banka veya kredi kartı hesabı ekleyerek başlayın.'
                  : 'Çalışma alanı sahibi henüz bir hesap eklememiş.',
              actionLabel: canManage ? 'İlk Hesabı Ekle' : null,
              onAction:
                  canManage ? () => _showAccountDialog(context, ref) : null,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: accounts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final account = accounts[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      FinanceUiHelpers.accountTypeIcon(account.type),
                    ),
                  ),
                  title: Text(account.name),
                  subtitle: Text(
                    FinanceUiHelpers.accountTypeLabel(account.type),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        MoneyUtils.formatMinor(
                          account.balanceMinor,
                          currencyCode: account.currency,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFeatures: <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      if (canManage)
                        PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'edit') {
                              _showAccountDialog(
                                context,
                                ref,
                                existing: account,
                              );
                            } else if (action == 'archive') {
                              _archiveOrDelete(
                                context,
                                ref,
                                account,
                                archiveOnly: true,
                              );
                            } else if (action == 'delete') {
                              _archiveOrDelete(
                                context,
                                ref,
                                account,
                                archiveOnly: false,
                              );
                            }
                          },
                          itemBuilder: (_) => const <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Text('Düzenle'),
                            ),
                            PopupMenuItem<String>(
                              value: 'archive',
                              child: Text('Arşivle'),
                            ),
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: Text('Sil'),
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
