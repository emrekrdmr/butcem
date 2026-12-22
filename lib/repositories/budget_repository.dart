import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/planning_calculator.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `budgets` koleksiyonu için dönem ve kategori bazlı CRUD işlemleri.
class BudgetRepository {
  BudgetRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Stream<List<BudgetModel>> watchBudgets(
    String householdId,
    String periodMonth,
  ) {
    return _firestoreService
        .collection(FirestoreCollections.budgets)
        .where('householdId', isEqualTo: householdId)
        .where('periodMonth', isEqualTo: periodMonth)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BudgetModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  /// Deterministik `{householdId}_{yyyy-MM}_{categoryId}` doküman ID'si ile
  /// bütçe oluşturur; varsa mevcut harcanan tutarı koruyarak limiti günceller.
  Future<void> saveBudget({
    required String householdId,
    required String categoryId,
    required String periodMonth,
    required int limitMinor,
    int alertThresholdPercent = AppConstants.defaultBudgetAlertThresholdPercent,
    required String actorId,
  }) async {
    if (limitMinor <= 0) {
      throw const ValidationException("Bütçe limiti 0'dan büyük olmalıdır.");
    }

    final docId = PlanningCalculator.buildBudgetDocId(
      householdId: householdId,
      periodMonth: periodMonth,
      categoryId: categoryId,
    );
    final budgetRef = _firestoreService.doc(
      FirestoreCollections.budgets,
      docId,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();
    final now = DateTime.now();

    await _firestoreService.runTransaction((transaction) async {
      final existingSnap = await transaction.get(budgetRef);
      if (existingSnap.exists && existingSnap.data() != null) {
        final existing = BudgetModel.fromMap(existingSnap.data()!, docId);
        final updated = existing.copyWith(
          limitMinor: limitMinor,
          alertThresholdPercent: alertThresholdPercent,
          updatedAt: now,
        );
        transaction.set(budgetRef, updated.toMap());
        transaction.set(
          auditRef,
          AuditLogModel(
            id: auditRef.id,
            householdId: householdId,
            actorId: actorId,
            action: AuditAction.update,
            entityType: FirestoreCollections.budgets,
            entityId: docId,
            summary: 'Bütçe limiti güncellendi ($periodMonth).',
            metadata: <String, dynamic>{'limitMinor': limitMinor},
            createdAt: now,
          ).toMap(),
        );
      } else {
        // Mevcut dönemdeki onaylı giderleri başlangıç spentMinor olarak topla
        final expensesSnap = await _firestoreService
            .collection(FirestoreCollections.transactions)
            .where('householdId', isEqualTo: householdId)
            .where('categoryId', isEqualTo: categoryId)
            .get();

        var initialSpent = 0;
        for (final doc in expensesSnap.docs) {
          final tx = TransactionModel.fromMap(doc.data(), doc.id);
          if (tx.type == TransactionType.expense &&
              tx.approvalStatus == ApprovalStatus.approved &&
              PlanningCalculator.periodMonthFromDate(tx.transactionDate) ==
                  periodMonth) {
            initialSpent += tx.amountMinor;
          }
        }

        final created = BudgetModel(
          id: docId,
          householdId: householdId,
          categoryId: categoryId,
          periodMonth: periodMonth,
          limitMinor: limitMinor,
          spentMinor: initialSpent,
          alertThresholdPercent: alertThresholdPercent,
          createdBy: actorId,
          createdAt: now,
          updatedAt: now,
        );
        transaction.set(budgetRef, created.toMap());
        transaction.set(
          auditRef,
          AuditLogModel(
            id: auditRef.id,
            householdId: householdId,
            actorId: actorId,
            action: AuditAction.create,
            entityType: FirestoreCollections.budgets,
            entityId: docId,
            summary: 'Yeni bütçe limiti tanımlandı ($periodMonth).',
            metadata: <String, dynamic>{'limitMinor': limitMinor},
            createdAt: now,
          ).toMap(),
        );
      }
    });
  }

  Future<void> deleteBudget({
    required BudgetModel budget,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final budgetRef = _firestoreService.doc(
      FirestoreCollections.budgets,
      budget.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..delete(budgetRef)
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: budget.householdId,
          actorId: actorId,
          action: AuditAction.delete,
          entityType: FirestoreCollections.budgets,
          entityId: budget.id,
          summary: 'Bütçe limiti silindi (${budget.periodMonth}).',
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }
}
