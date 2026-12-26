import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/planning_calculator.dart';
import '../models/firestore_converters.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `savings_goals` ve `goal_contributions` koleksiyonları için CRUD ve
/// atomik katkı ekleme işlemleri.
class SavingsGoalRepository {
  SavingsGoalRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Stream<List<SavingsGoalModel>> watchGoals(String householdId) {
    return _firestoreService
        .collection(FirestoreCollections.savingsGoals)
        .where('householdId', isEqualTo: householdId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => SavingsGoalModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return List<SavingsGoalModel>.unmodifiable(list);
    });
  }

  Stream<List<GoalContributionModel>> watchContributions(
    String householdId,
    String goalId,
  ) {
    return _firestoreService
        .collection(FirestoreCollections.goalContributions)
        .where('householdId', isEqualTo: householdId)
        .where('goalId', isEqualTo: goalId)
        .orderBy('contributedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => GoalContributionModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  Future<void> createGoal({
    required String householdId,
    required String title,
    required int targetAmountMinor,
    DateTime? targetDate,
    required String createdBy,
  }) async {
    if (targetAmountMinor <= 0) {
      throw const ValidationException("Hedef tutarı 0'dan büyük olmalıdır.");
    }

    final now = DateTime.now();
    final ref =
        _firestoreService.collection(FirestoreCollections.savingsGoals).doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final goal = SavingsGoalModel(
      id: ref.id,
      householdId: householdId,
      title: title.trim(),
      targetAmountMinor: targetAmountMinor,
      currentAmountMinor: 0,
      targetDate: targetDate,
      status: SavingsGoalStatus.active,
      createdBy: createdBy,
      createdAt: now,
      updatedAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(ref, goal.toMap())
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: householdId,
          actorId: createdBy,
          action: AuditAction.create,
          entityType: FirestoreCollections.savingsGoals,
          entityId: ref.id,
          summary: 'Birikim hedefi oluşturuldu: ${goal.title}',
          metadata: <String, dynamic>{'targetAmountMinor': targetAmountMinor},
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }

  Future<void> updateGoal({
    required SavingsGoalModel goal,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final ref = _firestoreService.doc(
      FirestoreCollections.savingsGoals,
      goal.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final updated = goal.copyWith(
      title: goal.title.trim(),
      updatedAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(ref, updated.toMap())
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: goal.householdId,
          actorId: actorId,
          action: AuditAction.update,
          entityType: FirestoreCollections.savingsGoals,
          entityId: goal.id,
          summary: 'Birikim hedefi güncellendi: ${updated.title}',
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }

  Future<void> deleteGoal({
    required SavingsGoalModel goal,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final ref = _firestoreService.doc(
      FirestoreCollections.savingsGoals,
      goal.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final contributionsSnap = await _firestoreService
        .collection(FirestoreCollections.goalContributions)
        .where('householdId', isEqualTo: goal.householdId)
        .where('goalId', isEqualTo: goal.id)
        .get();

    final batch = _firestoreService.batch()
      ..delete(ref)
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: goal.householdId,
          actorId: actorId,
          action: AuditAction.delete,
          entityType: FirestoreCollections.savingsGoals,
          entityId: goal.id,
          summary: 'Birikim hedefi silindi: ${goal.title}',
          createdAt: now,
        ).toMap(),
      );

    for (final doc in contributionsSnap.docs) {
      batch.delete(doc.reference);
    }

    await _firestoreService.commitBatch(batch);
  }

  /// `runTransaction` ile `goal_contributions` kaydı ekler, `savings_goals`
  /// birikimini artırır, seçilen hesabın bakiyesini düşer, hedefe ulaşıldıysa
  /// `status: completed` yapar ve `audit_logs` kaydı yazar.
  Future<void> addContribution({
    required SavingsGoalModel goal,
    required String accountId,
    required int amountMinor,
    String? note,
    required String contributedBy,
  }) async {
    if (amountMinor <= 0) {
      throw const ValidationException("Katkı tutarı 0'dan büyük olmalıdır.");
    }

    final now = DateTime.now();
    final goalRef = _firestoreService.doc(
      FirestoreCollections.savingsGoals,
      goal.id,
    );
    final accountRef = _firestoreService.doc(
      FirestoreCollections.accounts,
      accountId,
    );
    final contributionRef = _firestoreService
        .collection(FirestoreCollections.goalContributions)
        .doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    await _firestoreService.runTransaction((transaction) async {
      final goalSnap = await transaction.get(goalRef);
      if (!goalSnap.exists || goalSnap.data() == null) {
        throw const NotFoundException('Birikim hedefi bulunamadı.');
      }

      final accountSnap = await transaction.get(accountRef);
      if (!accountSnap.exists || accountSnap.data() == null) {
        throw const NotFoundException('Seçilen hesap bulunamadı.');
      }

      final latestGoal = SavingsGoalModel.fromMap(goalSnap.data()!, goal.id);
      final newAmount = latestGoal.currentAmountMinor + amountMinor;
      final completed = PlanningCalculator.isGoalCompleted(
        currentAmountMinor: newAmount,
        targetAmountMinor: latestGoal.targetAmountMinor,
      );

      final currentBalance =
          FirestoreConverters.parseInt(accountSnap.data()!['balanceMinor']);

      transaction.update(accountRef, <String, dynamic>{
        'balanceMinor': currentBalance - amountMinor,
        'updatedAt': FirestoreConverters.toTimestamp(now),
      });

      transaction.update(goalRef, <String, dynamic>{
        'currentAmountMinor': newAmount,
        'status': completed
            ? SavingsGoalStatus.completed.value
            : latestGoal.status.value,
        'updatedAt': FirestoreConverters.toTimestamp(now),
      });

      final contribution = GoalContributionModel(
        id: contributionRef.id,
        householdId: latestGoal.householdId,
        goalId: latestGoal.id,
        accountId: accountId,
        amountMinor: amountMinor,
        contributedBy: contributedBy,
        note: note?.trim().isEmpty ?? true ? null : note!.trim(),
        contributedAt: now,
      );
      transaction.set(contributionRef, contribution.toMap());

      transaction.set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: latestGoal.householdId,
          actorId: contributedBy,
          action: AuditAction.create,
          entityType: FirestoreCollections.goalContributions,
          entityId: contributionRef.id,
          summary: 'Hedefe katkı eklendi: ${latestGoal.title}',
          metadata: <String, dynamic>{
            'amountMinor': amountMinor,
            'completed': completed,
          },
          createdAt: now,
        ).toMap(),
      );
    });
  }
}
