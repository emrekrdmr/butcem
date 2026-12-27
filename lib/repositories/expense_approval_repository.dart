import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/planning_calculator.dart';
import '../models/firestore_converters.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `expense_approvals` koleksiyonu için talep oluşturma ve atomik onay/ret.
class ExpenseApprovalRepository {
  ExpenseApprovalRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  /// Onay/ret kararı sonrasında talep sahibine (`approval.requestedBy`)
  /// gönderilecek bildirim modelini üretir.
  static NotificationModel buildDecisionNotification({
    required String id,
    required ExpenseApprovalModel approval,
    required String txTitle,
    required bool approve,
    required DateTime createdAt,
  }) {
    return NotificationModel(
      id: id,
      userId: approval.requestedBy,
      householdId: approval.householdId,
      type: NotificationType.approvalUpdate,
      title: approve ? 'Harcama Onaylandı' : 'Harcama Reddedildi',
      body: approve
          ? '"$txTitle" harcama talebiniz onaylandı.'
          : '"$txTitle" harcama talebiniz reddedildi.',
      isRead: false,
      relatedEntityId: approval.id,
      createdAt: createdAt,
    );
  }

  Stream<List<ExpenseApprovalModel>> watchApprovals(
    String householdId, {
    String? requestedBy,
  }) {
    var query = _firestoreService
        .collection(FirestoreCollections.expenseApprovals)
        .where('householdId', isEqualTo: householdId);
    if (requestedBy != null && requestedBy.isNotEmpty) {
      query = query.where('requestedBy', isEqualTo: requestedBy);
    }
    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ExpenseApprovalModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  /// Onay bekleyen (`pending`) bir gider işlemi ve buna bağlı onay talebi
  /// oluşturur (henüz bakiye düşülmez).
  Future<void> createApprovalRequest({
    required String householdId,
    required String accountId,
    required String categoryId,
    required int amountMinor,
    required String title,
    String? note,
    required DateTime transactionDate,
    required String requestedBy,
    String currency = AppConstants.defaultCurrency,
  }) async {
    if (amountMinor <= 0) {
      throw const ValidationException("Tutar 0'dan büyük olmalıdır.");
    }

    final now = DateTime.now();
    final txRef =
        _firestoreService.collection(FirestoreCollections.transactions).doc();
    final approvalRef = _firestoreService
        .collection(FirestoreCollections.expenseApprovals)
        .doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final tx = TransactionModel(
      id: txRef.id,
      householdId: householdId,
      accountId: accountId,
      categoryId: categoryId,
      type: TransactionType.expense,
      amountMinor: amountMinor,
      currency: currency,
      title: title.trim(),
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      transactionDate: transactionDate,
      approvalStatus: ApprovalStatus.pending,
      createdBy: requestedBy,
      createdAt: now,
      updatedAt: now,
    );

    final approval = ExpenseApprovalModel(
      id: approvalRef.id,
      householdId: householdId,
      transactionId: txRef.id,
      requestedBy: requestedBy,
      amountMinor: amountMinor,
      status: ApprovalStatus.pending,
      createdAt: now,
    );

    final auditLog = AuditLogModel(
      id: auditRef.id,
      householdId: householdId,
      actorId: requestedBy,
      action: AuditAction.create,
      entityType: FirestoreCollections.expenseApprovals,
      entityId: approvalRef.id,
      summary: 'Harcama onay talebi oluşturuldu: ${tx.title}',
      metadata: <String, dynamic>{'amountMinor': amountMinor},
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(txRef, tx.toMap())
      ..set(approvalRef, approval.toMap())
      ..set(auditRef, auditLog.toMap());

    await _firestoreService.commitBatch(batch);
  }

  /// Onay talebini `runTransaction` ile onaylar veya reddeder (`owner`/`admin`).
  Future<void> decideApproval({
    required ExpenseApprovalModel approval,
    required bool approve,
    required String reviewerId,
    String? reviewNote,
  }) async {
    if (approval.status != ApprovalStatus.pending) {
      throw const ValidationException('Bu talep zaten sonuçlandırılmış.');
    }

    final now = DateTime.now();
    final approvalRef = _firestoreService.doc(
      FirestoreCollections.expenseApprovals,
      approval.id,
    );
    final txRef = _firestoreService.doc(
      FirestoreCollections.transactions,
      approval.transactionId,
    );
    final notifRef =
        _firestoreService.collection(FirestoreCollections.notifications).doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    await _firestoreService.runTransaction((transaction) async {
      final approvalSnap = await transaction.get(approvalRef);
      if (!approvalSnap.exists || approvalSnap.data() == null) {
        throw const NotFoundException('Onay talebi bulunamadı.');
      }
      final latestApproval =
          ExpenseApprovalModel.fromMap(approvalSnap.data()!, approval.id);
      if (latestApproval.status != ApprovalStatus.pending) {
        throw const ValidationException('Bu talep zaten sonuçlandırılmış.');
      }

      final txSnap = await transaction.get(txRef);
      if (!txSnap.exists || txSnap.data() == null) {
        throw const NotFoundException('İlgili işlem kaydı bulunamadı.');
      }
      final tx = TransactionModel.fromMap(txSnap.data()!, txSnap.id);

      final accountRef = _firestoreService.doc(
        FirestoreCollections.accounts,
        tx.accountId,
      );
      final accountSnap = approve ? await transaction.get(accountRef) : null;

      final periodMonth =
          PlanningCalculator.periodMonthFromDate(tx.transactionDate);
      final budgetId = tx.categoryId != null
          ? PlanningCalculator.buildBudgetDocId(
              householdId: tx.householdId,
              periodMonth: periodMonth,
              categoryId: tx.categoryId!,
            )
          : null;
      final budgetRef = budgetId != null
          ? _firestoreService.doc(FirestoreCollections.budgets, budgetId)
          : null;
      final budgetSnap =
          (approve && budgetRef != null) ? await transaction.get(budgetRef) : null;

      final nextStatus =
          approve ? ApprovalStatus.approved : ApprovalStatus.rejected;

      transaction.update(approvalRef, <String, dynamic>{
        'status': nextStatus.value,
        'reviewedBy': reviewerId,
        'reviewNote': reviewNote?.trim().isEmpty ?? true
            ? null
            : reviewNote!.trim(),
        'reviewedAt': FirestoreConverters.toTimestamp(now),
      });

      transaction.update(txRef, <String, dynamic>{
        'approvalStatus': nextStatus.value,
        'updatedAt': FirestoreConverters.toTimestamp(now),
      });

      if (approve) {
        if (accountSnap == null ||
            !accountSnap.exists ||
            accountSnap.data() == null) {
          throw const NotFoundException('İlgili hesap bulunamadı.');
        }
        final currentBalance =
            FirestoreConverters.parseInt(accountSnap.data()!['balanceMinor']);
        transaction.update(accountRef, <String, dynamic>{
          'balanceMinor': currentBalance - tx.amountMinor,
          'updatedAt': FirestoreConverters.toTimestamp(now),
        });

        if (budgetSnap != null &&
            budgetSnap.exists &&
            budgetSnap.data() != null) {
          final currentSpent =
              FirestoreConverters.parseInt(budgetSnap.data()!['spentMinor']);
          transaction.update(budgetRef!, <String, dynamic>{
            'spentMinor': currentSpent + tx.amountMinor,
            'updatedAt': FirestoreConverters.toTimestamp(now),
          });
        }
      }

      transaction.set(
        notifRef,
        buildDecisionNotification(
          id: notifRef.id,
          approval: latestApproval,
          txTitle: tx.title,
          approve: approve,
          createdAt: now,
        ).toMap(),
      );

      transaction.set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: latestApproval.householdId,
          actorId: reviewerId,
          action: approve ? AuditAction.approve : AuditAction.reject,
          entityType: FirestoreCollections.expenseApprovals,
          entityId: latestApproval.id,
          summary: approve
              ? 'Harcama onaylandı: ${tx.title}'
              : 'Harcama reddedildi: ${tx.title}',
          metadata: <String, dynamic>{'amountMinor': tx.amountMinor},
          createdAt: now,
        ).toMap(),
      );
    });
  }

  /// Talebi oluşturan `member` kullanıcısının henüz sonuçlanmamış (`pending`)
  /// onay talebini iptal etmesini sağlar (bakiye ve bütçe etkilenmez).
  Future<void> cancelApproval({
    required ExpenseApprovalModel approval,
    required String actorId,
  }) async {
    if (approval.status != ApprovalStatus.pending) {
      throw const ValidationException('Yalnızca bekleyen talepler iptal edilebilir.');
    }
    if (approval.requestedBy != actorId) {
      throw const PermissionException(
        'Yalnızca kendi oluşturduğunuz onay talebini iptal edebilirsiniz.',
      );
    }

    final now = DateTime.now();
    final approvalRef = _firestoreService.doc(
      FirestoreCollections.expenseApprovals,
      approval.id,
    );
    final txRef = _firestoreService.doc(
      FirestoreCollections.transactions,
      approval.transactionId,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    await _firestoreService.runTransaction((transaction) async {
      final approvalSnap = await transaction.get(approvalRef);
      if (!approvalSnap.exists || approvalSnap.data() == null) {
        throw const NotFoundException('Onay talebi bulunamadı.');
      }
      final latest =
          ExpenseApprovalModel.fromMap(approvalSnap.data()!, approval.id);
      if (latest.status != ApprovalStatus.pending) {
        throw const ValidationException('Bu talep zaten sonuçlandırılmış.');
      }
      if (latest.requestedBy != actorId) {
        throw const PermissionException(
          'Yalnızca kendi oluşturduğunuz onay talebini iptal edebilirsiniz.',
        );
      }

      transaction.update(approvalRef, <String, dynamic>{
        'status': ApprovalStatus.cancelled.value,
        'reviewedBy': actorId,
        'reviewNote': 'Talep sahibi tarafından iptal edildi.',
        'reviewedAt': FirestoreConverters.toTimestamp(now),
      });

      transaction.update(txRef, <String, dynamic>{
        'approvalStatus': ApprovalStatus.cancelled.value,
        'updatedAt': FirestoreConverters.toTimestamp(now),
      });

      transaction.set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: latest.householdId,
          actorId: actorId,
          action: AuditAction.update,
          entityType: FirestoreCollections.expenseApprovals,
          entityId: latest.id,
          summary: 'Harcama onay talebi iptal edildi.',
          metadata: <String, dynamic>{
            'status': ApprovalStatus.cancelled.value,
            'amountMinor': latest.amountMinor,
          },
          createdAt: now,
        ).toMap(),
      );
    });
  }
}
