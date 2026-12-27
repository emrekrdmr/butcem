import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/balance_calculator.dart';
import '../core/utils/planning_calculator.dart';
import '../models/firestore_converters.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `transactions` koleksiyonu için gerçek zamanlı sorgu ve `runTransaction`
/// tabanlı atomik bakiye yönetimi.
class TransactionRepository {
  TransactionRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  /// `firestore.indexes.json` içindeki `transactions` bileşik indeksleriyle
  /// birebir uyumlu gerçek zamanlı akış.
  Stream<List<TransactionModel>> watchTransactions(
    String householdId, {
    TransactionType? type,
    String? categoryId,
    String? accountId,
    int limit = 200,
  }) {
    Query<Map<String, dynamic>> query = _firestoreService
        .collection(FirestoreCollections.transactions)
        .where('householdId', isEqualTo: householdId);

    if (type != null) {
      query = query.where('type', isEqualTo: type.value);
    } else if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    } else if (accountId != null && accountId.isNotEmpty) {
      query = query.where('accountId', isEqualTo: accountId);
    }

    return query
        .orderBy('transactionDate', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  Future<void> createTransaction({
    required String householdId,
    required String accountId,
    String? toAccountId,
    String? categoryId,
    required TransactionType type,
    required int amountMinor,
    required String title,
    String? note,
    required DateTime transactionDate,
    required String createdBy,
    String currency = AppConstants.defaultCurrency,
  }) async {
    _validateTransactionInput(
      type: type,
      accountId: accountId,
      toAccountId: toAccountId,
      categoryId: categoryId,
      amountMinor: amountMinor,
    );

    final now = DateTime.now();
    final txRef =
        _firestoreService.collection(FirestoreCollections.transactions).doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final tx = TransactionModel(
      id: txRef.id,
      householdId: householdId,
      accountId: accountId,
      toAccountId: type == TransactionType.transfer ? toAccountId : null,
      categoryId: type == TransactionType.transfer ? null : categoryId,
      type: type,
      amountMinor: amountMinor,
      currency: currency,
      title: title.trim(),
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      transactionDate: transactionDate,
      approvalStatus: ApprovalStatus.approved,
      createdBy: createdBy,
      createdAt: now,
      updatedAt: now,
    );

    final deltas = BalanceCalculator.deltasForTransaction(tx);
    final budgetDeltas = _budgetDeltasForTx(tx);

    try {
      await _firestoreService.runTransaction((transaction) async {
        await _applyBalanceAndBudgetDeltas(
          transaction: transaction,
          accountDeltas: deltas,
          budgetDeltas: budgetDeltas,
          now: now,
        );

        transaction.set(txRef, tx.toMap());
        transaction.set(
          auditRef,
          AuditLogModel(
            id: auditRef.id,
            householdId: householdId,
            actorId: createdBy,
            action: AuditAction.create,
            entityType: FirestoreCollections.transactions,
            entityId: tx.id,
            summary: 'Yeni işlem (${tx.type.value}): ${tx.title}',
            metadata: <String, dynamic>{'amountMinor': tx.amountMinor},
            createdAt: now,
          ).toMap(),
        );
      });
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('TX ERROR [${e.code}] ${e.message}');
      }
      rethrow;
    } on AppException catch (e) {
      if (kDebugMode) {
        debugPrint('TX ERROR [${e.code}] ${e.message}');
      }
      rethrow;
    }
  }

  /// `member` rolü için düzenleme modunda yeni gider tutarının onay eşiğini
  /// aşıp aşmadığını doğrular.
  static void validateMemberUpdateThreshold({
    required TransactionType type,
    required int amountMinor,
    required HouseholdRole? actorRole,
    required int? approvalThresholdMinor,
  }) {
    if (actorRole == HouseholdRole.member &&
        type == TransactionType.expense &&
        approvalThresholdMinor != null &&
        approvalThresholdMinor > 0 &&
        amountMinor > approvalThresholdMinor) {
      throw const ValidationException(
        'Güncellenen tutar çalışma alanı onay eşiğini aştığı için işlem düzenlenemez. Mevcut işlemi silip yeni onay talebi oluşturabilirsiniz.',
      );
    }
  }

  Future<void> updateTransaction({
    required TransactionModel oldTx,
    required String accountId,
    String? toAccountId,
    String? categoryId,
    required TransactionType type,
    required int amountMinor,
    required String title,
    String? note,
    required DateTime transactionDate,
    required String actorId,
    HouseholdRole? actorRole,
    int? approvalThresholdMinor,
  }) async {
    if (oldTx.approvalStatus != ApprovalStatus.approved) {
      throw const ValidationException(
        'Onay bekleyen, reddedilen veya iptal edilen işlemler doğrudan düzenlenemez.',
      );
    }
    validateMemberUpdateThreshold(
      type: type,
      amountMinor: amountMinor,
      actorRole: actorRole,
      approvalThresholdMinor: approvalThresholdMinor,
    );
    _validateTransactionInput(
      type: type,
      accountId: accountId,
      toAccountId: toAccountId,
      categoryId: categoryId,
      amountMinor: amountMinor,
    );

    final now = DateTime.now();
    final newTx = oldTx.copyWith(
      accountId: accountId,
      toAccountId: type == TransactionType.transfer ? toAccountId : null,
      categoryId: type == TransactionType.transfer ? null : categoryId,
      type: type,
      amountMinor: amountMinor,
      title: title.trim(),
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      transactionDate: transactionDate,
      updatedAt: now,
    );

    final deltas = BalanceCalculator.deltasForUpdate(
      oldTx: oldTx,
      newTx: newTx,
    );
    final budgetDeltas = _budgetDeltasForUpdate(oldTx: oldTx, newTx: newTx);

    final txRef = _firestoreService.doc(
      FirestoreCollections.transactions,
      oldTx.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    await _firestoreService.runTransaction((transaction) async {
      await _applyBalanceAndBudgetDeltas(
        transaction: transaction,
        accountDeltas: deltas,
        budgetDeltas: budgetDeltas,
        now: now,
      );

      transaction.update(txRef, <String, dynamic>{
        'accountId': newTx.accountId,
        'toAccountId': newTx.toAccountId,
        'categoryId': newTx.categoryId,
        'type': newTx.type.value,
        'amountMinor': newTx.amountMinor,
        'title': newTx.title,
        'note': newTx.note,
        'transactionDate': FirestoreConverters.toTimestamp(newTx.transactionDate),
        'updatedAt': FirestoreConverters.toTimestamp(now),
      });

      transaction.set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: oldTx.householdId,
          actorId: actorId,
          action: AuditAction.update,
          entityType: FirestoreCollections.transactions,
          entityId: oldTx.id,
          summary: 'İşlem güncellendi: ${newTx.title}',
          metadata: <String, dynamic>{
            'oldAmountMinor': oldTx.amountMinor,
            'newAmountMinor': newTx.amountMinor,
          },
          createdAt: now,
        ).toMap(),
      );
    });
  }

  Future<void> deleteTransaction({
    required TransactionModel tx,
    required String actorId,
  }) async {
    if (tx.approvalStatus != ApprovalStatus.approved) {
      throw const ValidationException(
        'Onay bekleyen, reddedilen veya iptal edilen işlemler doğrudan silinemez.',
      );
    }
    final now = DateTime.now();
    final deltas = BalanceCalculator.reverseDeltasForTransaction(tx);
    final budgetDeltas = _budgetDeltasForTx(tx, multiplier: -1);
    final txRef = _firestoreService.doc(
      FirestoreCollections.transactions,
      tx.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    await _firestoreService.runTransaction((transaction) async {
      await _applyBalanceAndBudgetDeltas(
        transaction: transaction,
        accountDeltas: deltas,
        budgetDeltas: budgetDeltas,
        now: now,
      );

      transaction.delete(txRef);
      transaction.set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: tx.householdId,
          actorId: actorId,
          action: AuditAction.delete,
          entityType: FirestoreCollections.transactions,
          entityId: tx.id,
          summary: 'İşlem silindi: ${tx.title}',
          metadata: <String, dynamic>{'amountMinor': tx.amountMinor},
          createdAt: now,
        ).toMap(),
      );
    });
  }

  Future<void> _applyBalanceAndBudgetDeltas({
    required Transaction transaction,
    required Map<String, int> accountDeltas,
    required Map<String, int> budgetDeltas,
    required DateTime now,
  }) async {
    final accountSnapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
    for (final accountId in accountDeltas.keys) {
      final ref = _firestoreService.doc(
        FirestoreCollections.accounts,
        accountId,
      );
      final snap = await transaction.get(ref);
      if (!snap.exists || snap.data() == null) {
        throw const NotFoundException('İlgili hesap bulunamadı.');
      }
      accountSnapshots[accountId] = snap;
    }

    final budgetSnapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
    for (final budgetId in budgetDeltas.keys) {
      final ref = _firestoreService.doc(
        FirestoreCollections.budgets,
        budgetId,
      );
      final snap = await transaction.get(ref);
      if (snap.exists && snap.data() != null) {
        budgetSnapshots[budgetId] = snap;
      }
    }

    for (final entry in accountDeltas.entries) {
      final snap = accountSnapshots[entry.key]!;
      final currentBalance =
          FirestoreConverters.parseInt(snap.data()!['balanceMinor']);
      final newBalance = currentBalance + entry.value;

      transaction.update(snap.reference, <String, dynamic>{
        'balanceMinor': newBalance,
        'updatedAt': FirestoreConverters.toTimestamp(now),
      });
    }

    for (final entry in budgetDeltas.entries) {
      final snap = budgetSnapshots[entry.key];
      if (snap == null) continue;
      final currentSpent =
          FirestoreConverters.parseInt(snap.data()!['spentMinor']);
      final rawNewSpent = currentSpent + entry.value;
      final newSpent = rawNewSpent < 0 ? 0 : rawNewSpent;

      transaction.update(snap.reference, <String, dynamic>{
        'spentMinor': newSpent,
        'updatedAt': FirestoreConverters.toTimestamp(now),
      });
    }
  }

  Map<String, int> _budgetDeltasForTx(
    TransactionModel tx, {
    int multiplier = 1,
  }) {
    if (tx.type != TransactionType.expense ||
        tx.approvalStatus != ApprovalStatus.approved ||
        tx.categoryId == null ||
        tx.categoryId!.isEmpty) {
      return const <String, int>{};
    }
    final periodMonth =
        PlanningCalculator.periodMonthFromDate(tx.transactionDate);
    final budgetId = PlanningCalculator.buildBudgetDocId(
      householdId: tx.householdId,
      periodMonth: periodMonth,
      categoryId: tx.categoryId!,
    );
    return <String, int>{budgetId: tx.amountMinor * multiplier};
  }

  Map<String, int> _budgetDeltasForUpdate({
    required TransactionModel oldTx,
    required TransactionModel newTx,
  }) {
    final combined = Map<String, int>.from(
      _budgetDeltasForTx(oldTx, multiplier: -1),
    );
    final next = _budgetDeltasForTx(newTx);
    for (final entry in next.entries) {
      combined[entry.key] = (combined[entry.key] ?? 0) + entry.value;
    }
    combined.removeWhere((_, value) => value == 0);
    return combined;
  }

  void _validateTransactionInput({
    required TransactionType type,
    required String accountId,
    required String? toAccountId,
    required String? categoryId,
    required int amountMinor,
  }) {
    if (amountMinor <= 0) {
      throw const ValidationException("Tutar 0'dan büyük olmalıdır.");
    }
    if (accountId.trim().isEmpty) {
      throw const ValidationException('Lütfen bir hesap seçin.');
    }
    if (type == TransactionType.transfer) {
      if (toAccountId == null || toAccountId.trim().isEmpty) {
        throw const ValidationException('Lütfen hedef hesabı seçin.');
      }
      if (toAccountId == accountId) {
        throw const ValidationException('Kaynak ve hedef hesap aynı olamaz.');
      }
    } else if (categoryId == null || categoryId.trim().isEmpty) {
      throw const ValidationException('Lütfen bir kategori seçin.');
    }
  }
}
