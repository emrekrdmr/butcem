import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/planning_calculator.dart';
import '../models/firestore_converters.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `bills` koleksiyonu için CRUD ve atomik "Ödendi İşaretle" işlemleri.
class BillRepository {
  BillRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Stream<List<BillModel>> watchBills(String householdId) {
    return _firestoreService
        .collection(FirestoreCollections.bills)
        .where('householdId', isEqualTo: householdId)
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BillModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  Future<void> createBill({
    required String householdId,
    required String categoryId,
    required String title,
    required int amountMinor,
    required DateTime dueDate,
    required String createdBy,
  }) async {
    if (amountMinor <= 0) {
      throw const ValidationException("Fatura tutarı 0'dan büyük olmalıdır.");
    }

    final now = DateTime.now();
    final ref = _firestoreService.collection(FirestoreCollections.bills).doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final initialStatus =
        dueDate.isBefore(DateTime(now.year, now.month, now.day))
            ? BillStatus.overdue
            : BillStatus.unpaid;

    final bill = BillModel(
      id: ref.id,
      householdId: householdId,
      categoryId: categoryId,
      title: title.trim(),
      amountMinor: amountMinor,
      dueDate: dueDate,
      status: initialStatus,
      createdBy: createdBy,
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(ref, bill.toMap())
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: householdId,
          actorId: createdBy,
          action: AuditAction.create,
          entityType: FirestoreCollections.bills,
          entityId: ref.id,
          summary: 'Fatura eklendi: ${bill.title}',
          metadata: <String, dynamic>{'amountMinor': amountMinor},
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }

  /// `member` rolü için fatura tutarının çalışma alanı onay eşiğini aşıp
  /// aşmadığını doğrular.
  static void validateBillPaymentPermission({
    required int amountMinor,
    required HouseholdRole? actorRole,
    required int? approvalThresholdMinor,
  }) {
    if (actorRole == HouseholdRole.member &&
        approvalThresholdMinor != null &&
        approvalThresholdMinor > 0 &&
        amountMinor > approvalThresholdMinor) {
      throw const ValidationException(
        'Fatura tutarı çalışma alanı onay eşiğini aştığı için yalnızca Alan Sahibi (owner) tarafından ödenebilir.',
      );
    }
  }

  /// Faturayı tek `runTransaction` içinde ödendi olarak işaretler, gerçek
  /// gider işlemi oluşturur, hesap bakiyesini düşer ve eşleşen bütçeyi
  /// günceller.
  Future<void> markBillAsPaid({
    required BillModel bill,
    required String accountId,
    required String actorId,
    HouseholdRole? actorRole,
    int? approvalThresholdMinor,
    String currency = AppConstants.defaultCurrency,
  }) async {
    if (bill.status == BillStatus.paid) {
      throw const ValidationException('Bu fatura zaten ödenmiş.');
    }
    validateBillPaymentPermission(
      amountMinor: bill.amountMinor,
      actorRole: actorRole,
      approvalThresholdMinor: approvalThresholdMinor,
    );

    final now = DateTime.now();
    final billRef = _firestoreService.doc(
      FirestoreCollections.bills,
      bill.id,
    );
    final accountRef = _firestoreService.doc(
      FirestoreCollections.accounts,
      accountId,
    );
    final txRef =
        _firestoreService.collection(FirestoreCollections.transactions).doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final periodMonth = PlanningCalculator.periodMonthFromDate(now);
    final budgetId = PlanningCalculator.buildBudgetDocId(
      householdId: bill.householdId,
      periodMonth: periodMonth,
      categoryId: bill.categoryId,
    );
    final budgetRef = _firestoreService.doc(
      FirestoreCollections.budgets,
      budgetId,
    );

    await _firestoreService.runTransaction((transaction) async {
      final billSnap = await transaction.get(billRef);
      if (!billSnap.exists || billSnap.data() == null) {
        throw const NotFoundException('Fatura bulunamadı.');
      }
      final latestBill = BillModel.fromMap(billSnap.data()!, bill.id);
      if (latestBill.status == BillStatus.paid) {
        throw const ValidationException('Bu fatura zaten ödenmiş.');
      }

      final accountSnap = await transaction.get(accountRef);
      if (!accountSnap.exists || accountSnap.data() == null) {
        throw const NotFoundException('Seçilen hesap bulunamadı.');
      }

      final budgetSnap = await transaction.get(budgetRef);

      final currentBalance =
          FirestoreConverters.parseInt(accountSnap.data()!['balanceMinor']);
      transaction.update(accountRef, <String, dynamic>{
        'balanceMinor': currentBalance - bill.amountMinor,
        'updatedAt': FirestoreConverters.toTimestamp(now),
      });

      if (budgetSnap.exists && budgetSnap.data() != null) {
        final currentSpent =
            FirestoreConverters.parseInt(budgetSnap.data()!['spentMinor']);
        transaction.update(budgetRef, <String, dynamic>{
          'spentMinor': currentSpent + bill.amountMinor,
          'updatedAt': FirestoreConverters.toTimestamp(now),
        });
      }

      final txModel = TransactionModel(
        id: txRef.id,
        householdId: bill.householdId,
        accountId: accountId,
        categoryId: bill.categoryId,
        type: TransactionType.expense,
        amountMinor: bill.amountMinor,
        currency: currency,
        title: 'Fatura: ${bill.title}',
        transactionDate: now,
        approvalStatus: ApprovalStatus.approved,
        createdBy: actorId,
        createdAt: now,
        updatedAt: now,
      );
      transaction.set(txRef, txModel.toMap());

      transaction.update(billRef, <String, dynamic>{
        'status': BillStatus.paid.value,
        'paidAt': FirestoreConverters.toTimestamp(now),
        'linkedTransactionId': txRef.id,
        'accountId': accountId,
      });

      transaction.set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: bill.householdId,
          actorId: actorId,
          action: AuditAction.update,
          entityType: FirestoreCollections.bills,
          entityId: bill.id,
          summary: 'Fatura ödendi olarak işaretlendi: ${bill.title}',
          metadata: <String, dynamic>{
            'amountMinor': bill.amountMinor,
            'linkedTransactionId': txRef.id,
          },
          createdAt: now,
        ).toMap(),
      );
    });
  }

  Future<void> deleteBill({
    required BillModel bill,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final ref = _firestoreService.doc(FirestoreCollections.bills, bill.id);
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..delete(ref)
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: bill.householdId,
          actorId: actorId,
          action: AuditAction.delete,
          entityType: FirestoreCollections.bills,
          entityId: bill.id,
          summary: 'Fatura silindi: ${bill.title}',
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }
}
