import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/empty_state_view.dart';

/// `member` rolü için gider tutarının çalışma alanı onay eşiğini aşıp
/// aşmadığını belirler.
bool requiresApprovalForExpense({
  required HouseholdRole? role,
  required int? approvalThresholdMinor,
  required TransactionType type,
  required int amountMinor,
  required bool isEditing,
}) {
  if (isEditing || type != TransactionType.expense) return false;
  if (role != HouseholdRole.member) return false;
  if (approvalThresholdMinor == null || approvalThresholdMinor <= 0) {
    return false;
  }
  return amountMinor > approvalThresholdMinor;
}

/// `member` rolünün düzenleme modunda gider tutarını onay eşiği üzerine
/// çıkarmasını engeller.
bool exceedsMemberEditThreshold({
  required HouseholdRole? role,
  required int? approvalThresholdMinor,
  required TransactionType type,
  required int amountMinor,
  required bool isEditing,
}) {
  if (!isEditing || type != TransactionType.expense) return false;
  if (role != HouseholdRole.member) return false;
  if (approvalThresholdMinor == null || approvalThresholdMinor <= 0) {
    return false;
  }
  return amountMinor > approvalThresholdMinor;
}

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({
    super.key,
    this.existingTransaction,
  });

  final TransactionModel? existingTransaction;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late TransactionType _type;
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;
  late DateTime _transactionDate;
  bool _isSaving = false;

  bool get _isEditing => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    _type = existing?.type ?? TransactionType.expense;
    _accountId = existing?.accountId;
    _toAccountId = existing?.toAccountId;
    _categoryId = existing?.categoryId;
    _transactionDate = existing?.transactionDate ?? DateTime.now();

    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? '${existing.amountMinor ~/ 100},${(existing.amountMinor % 100).toString().padLeft(2, '0')}'
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _transactionDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _transactionDate.hour,
          _transactionDate.minute,
        );
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final householdId = ref.read(activeHouseholdIdProvider);
    final user = ref.read(authStateProvider).value;
    if (householdId == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aktif çalışma alanı bulunamadı.')),
      );
      return;
    }

    final amountMinor = MoneyUtils.parseToPositiveMinor(_amountController.text);
    if (amountMinor == null) return;

    setState(() => _isSaving = true);
    try {
      final activeHousehold = ref.read(activeHouseholdProvider);
      final role = ref.read(activeMembershipRoleProvider);
      if (exceedsMemberEditThreshold(
        role: role,
        approvalThresholdMinor: activeHousehold?.approvalThresholdMinor,
        type: _type,
        amountMinor: amountMinor,
        isEditing: _isEditing,
      )) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Güncellenen tutar çalışma alanı onay eşiğini aştığı için işlem düzenlenemez. Mevcut işlemi silip yeni onay talebi oluşturabilirsiniz.',
              ),
            ),
          );
        }
        return;
      }

      final needsApproval = requiresApprovalForExpense(
        role: role,
        approvalThresholdMinor: activeHousehold?.approvalThresholdMinor,
        type: _type,
        amountMinor: amountMinor,
        isEditing: _isEditing,
      );

      if (needsApproval) {
        await ref
            .read(expenseApprovalRepositoryProvider)
            .createApprovalRequest(
              householdId: householdId,
              accountId: _accountId!,
              categoryId: _categoryId!,
              amountMinor: amountMinor,
              title: _titleController.text,
              note: _noteController.text,
              transactionDate: _transactionDate,
              requestedBy: user.uid,
            );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tutar onay eşiğini (${MoneyUtils.formatMinor(activeHousehold!.approvalThresholdMinor!)}) aştığı için Harcama Onay Talebi olarak gönderildi.',
            ),
          ),
        );
        context.pop();
        return;
      }

      final repo = ref.read(transactionRepositoryProvider);
      if (_isEditing) {
        await repo.updateTransaction(
          oldTx: widget.existingTransaction!,
          accountId: _accountId!,
          toAccountId: _type == TransactionType.transfer ? _toAccountId : null,
          categoryId: _type == TransactionType.transfer ? null : _categoryId,
          type: _type,
          amountMinor: amountMinor,
          title: _titleController.text,
          note: _noteController.text,
          transactionDate: _transactionDate,
          actorId: user.uid,
          actorRole: role,
          approvalThresholdMinor: activeHousehold?.approvalThresholdMinor,
        );
      } else {
        await repo.createTransaction(
          householdId: householdId,
          accountId: _accountId!,
          toAccountId: _type == TransactionType.transfer ? _toAccountId : null,
          categoryId: _type == TransactionType.transfer ? null : _categoryId,
          type: _type,
          amountMinor: amountMinor,
          title: _titleController.text,
          note: _noteController.text,
          transactionDate: _transactionDate,
          createdBy: user.uid,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'İşlem güncellendi.' : 'İşlem kaydedildi.',
          ),
        ),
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
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawAccounts =
        ref.watch(accountsProvider).value ?? const <AccountModel>[];
    final rawCategories =
        ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final accounts = FinanceUiHelpers.dedupeById(rawAccounts, (a) => a.id);
    final categories =
        FinanceUiHelpers.dedupeById(rawCategories, (c) => c.id);
    final canWrite = ref.watch(canWriteTransactionsProvider);

    if (!canWrite) {
      return Scaffold(
        appBar: AppBar(title: const Text('Yetkisiz Erişim')),
        body: const EmptyStateView(
          icon: Icons.lock_outline_rounded,
          title: 'İşlem Yetkiniz Yok',
          description:
              'İzleyici (viewer) rolü işlem ekleyemez veya düzenleyemez.',
        ),
      );
    }

    if (accounts.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'İşlemi Düzenle' : 'Yeni İşlem'),
        ),
        body: const EmptyStateView(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Önce Hesap Oluşturmalısınız',
          description:
              'İşlem kaydedebilmek için çalışma alanında en az bir aktif hesap bulunmalıdır.',
        ),
      );
    }

    final filteredCategories = categories.where((c) {
      if (_type == TransactionType.income) return c.type == CategoryType.income;
      if (_type == TransactionType.expense) {
        return c.type == CategoryType.expense;
      }
      return false;
    }).toList(growable: false);

    final effectiveAccountId = FinanceUiHelpers.safeDropdownValue(
          _accountId,
          accounts.map((a) => a.id),
        ) ??
        accounts.first.id;
    _accountId = effectiveAccountId;

    final safeToAccountId = FinanceUiHelpers.safeDropdownValue(
      _toAccountId,
      accounts.map((a) => a.id),
    );

    final effectiveCategoryId = FinanceUiHelpers.safeDropdownValue(
          _categoryId,
          filteredCategories.map((c) => c.id),
        ) ??
        (filteredCategories.isNotEmpty ? filteredCategories.first.id : null);
    if (_type != TransactionType.transfer) {
      _categoryId = effectiveCategoryId;
    }

    final activeHousehold = ref.watch(activeHouseholdProvider);
    final role = ref.watch(activeMembershipRoleProvider);
    final thresholdMinor = activeHousehold?.approvalThresholdMinor;
    final showThresholdNotice = !_isEditing &&
        role == HouseholdRole.member &&
        _type == TransactionType.expense &&
        thresholdMinor != null &&
        thresholdMinor > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'İşlemi Düzenle' : 'Yeni İşlem'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (showThresholdNotice) ...<Widget>[
                      Card(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'Bilgi: ${MoneyUtils.formatMinor(thresholdMinor)} üzerindeki giderler onay talebi olarak gönderilir.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    SegmentedButton<TransactionType>(
                      segments: const <ButtonSegment<TransactionType>>[
                        ButtonSegment<TransactionType>(
                          value: TransactionType.expense,
                          label: Text('Gider'),
                          icon: Icon(Icons.arrow_upward_rounded),
                        ),
                        ButtonSegment<TransactionType>(
                          value: TransactionType.income,
                          label: Text('Gelir'),
                          icon: Icon(Icons.arrow_downward_rounded),
                        ),
                        ButtonSegment<TransactionType>(
                          value: TransactionType.transfer,
                          label: Text('Transfer'),
                          icon: Icon(Icons.swap_horiz_rounded),
                        ),
                      ],
                      selected: <TransactionType>{_type},
                      onSelectionChanged: _isSaving
                          ? null
                          : (selection) {
                              setState(() {
                                _type = selection.first;
                                _categoryId = null;
                              });
                            },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      enabled: !_isSaving,
                      validator: (v) => Validators.requiredText(
                        v,
                        minLength: 2,
                        fieldName: 'Başlık',
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Başlık',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      enabled: !_isSaving,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: Validators.positiveAmount,
                      decoration: const InputDecoration(
                        labelText: 'Tutar (₺)',
                        hintText: 'Örn. 125,50',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: effectiveAccountId,
                      decoration: InputDecoration(
                        labelText: _type == TransactionType.transfer
                            ? 'Kaynak Hesap'
                            : 'Hesap',
                        prefixIcon: const Icon(
                          Icons.account_balance_wallet_outlined,
                        ),
                      ),
                      items: accounts
                          .map(
                            (a) => DropdownMenuItem<String>(
                              value: a.id,
                              child: Text(
                                '${a.name} (${MoneyUtils.formatMinor(a.balanceMinor)})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: _isSaving
                          ? null
                          : (val) => setState(() => _accountId = val),
                    ),
                    if (_type == TransactionType.transfer) ...<Widget>[
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String?>(
                        value: safeToAccountId,
                        validator: (val) => Validators.transferTargetAccount(
                          sourceAccountId: effectiveAccountId,
                          targetAccountId: val,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Hedef Hesap',
                          prefixIcon: Icon(Icons.subdirectory_arrow_right),
                        ),
                        items: accounts
                            .map(
                              (a) => DropdownMenuItem<String?>(
                                value: a.id,
                                child: Text(
                                  '${a.name} (${MoneyUtils.formatMinor(a.balanceMinor)})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: _isSaving
                            ? null
                            : (val) => setState(() => _toAccountId = val),
                      ),
                    ] else ...<Widget>[
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String?>(
                        value: effectiveCategoryId,
                        validator: (val) => (val == null || val.isEmpty)
                            ? 'Lütfen bir kategori seçin.'
                            : null,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: filteredCategories
                            .map(
                              (c) => DropdownMenuItem<String?>(
                                value: c.id,
                                child: Text(c.name),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: _isSaving
                            ? null
                            : (val) => setState(() => _categoryId = val),
                      ),
                      if (filteredCategories.isEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          'Bu işlem türü için henüz kategori yok. Kategoriler ekranından ekleyebilirsiniz.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        'Tarih: ${FinanceUiHelpers.formatDate(_transactionDate)}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noteController,
                      enabled: !_isSaving,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Not (İsteğe bağlı)',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isSaving ? null : _submit,
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isEditing ? 'Değişiklikleri Kaydet' : 'Kaydet'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
