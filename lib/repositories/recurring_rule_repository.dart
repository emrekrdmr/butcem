import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `recurring_rules` koleksiyonu için CRUD işlemleri.
class RecurringRuleRepository {
  RecurringRuleRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Stream<List<RecurringRuleModel>> watchRecurringRules(String householdId) {
    return _firestoreService
        .collection(FirestoreCollections.recurringRules)
        .where('householdId', isEqualTo: householdId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => RecurringRuleModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => a.nextRunAt.compareTo(b.nextRunAt));
      return List<RecurringRuleModel>.unmodifiable(list);
    });
  }

  Future<void> createRule({
    required String householdId,
    required String accountId,
    required String categoryId,
    required CategoryType type,
    required String title,
    required int amountMinor,
    required RecurrenceFrequency frequency,
    required DateTime nextRunAt,
    required String createdBy,
  }) async {
    if (amountMinor <= 0) {
      throw const ValidationException("Tutar 0'dan büyük olmalıdır.");
    }

    final now = DateTime.now();
    final ref =
        _firestoreService.collection(FirestoreCollections.recurringRules).doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final rule = RecurringRuleModel(
      id: ref.id,
      householdId: householdId,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      title: title.trim(),
      amountMinor: amountMinor,
      frequency: frequency,
      nextRunAt: nextRunAt,
      isActive: true,
      createdBy: createdBy,
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(ref, rule.toMap())
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: householdId,
          actorId: createdBy,
          action: AuditAction.create,
          entityType: FirestoreCollections.recurringRules,
          entityId: ref.id,
          summary: 'Tekrarlayan kural eklendi: ${rule.title}',
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }

  Future<void> updateRule({
    required RecurringRuleModel rule,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final ref = _firestoreService.doc(
      FirestoreCollections.recurringRules,
      rule.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..set(ref, rule.copyWith(title: rule.title.trim()).toMap())
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: rule.householdId,
          actorId: actorId,
          action: AuditAction.update,
          entityType: FirestoreCollections.recurringRules,
          entityId: rule.id,
          summary: 'Tekrarlayan kural güncellendi: ${rule.title.trim()}',
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }

  Future<void> deleteRule({
    required RecurringRuleModel rule,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final ref = _firestoreService.doc(
      FirestoreCollections.recurringRules,
      rule.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..delete(ref)
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: rule.householdId,
          actorId: actorId,
          action: AuditAction.delete,
          entityType: FirestoreCollections.recurringRules,
          entityId: rule.id,
          summary: 'Tekrarlayan kural silindi: ${rule.title}',
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }
}
