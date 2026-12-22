import '../core/constants/app_constants.dart';
import '../core/utils/planning_calculator.dart';
import '../models/firestore_converters.dart';
import '../models/models.dart';
import 'firestore_service.dart';

class PlanningSyncResult {
  const PlanningSyncResult({
    this.generatedTransactions = 0,
    this.overdueBillsMarked = 0,
    this.budgetAlertsCreated = 0,
  });

  final int generatedTransactions;
  final int overdueBillsMarked;
  final int budgetAlertsCreated;
}

/// Firebase Spark planı (Cloud Functions olmadan) için uygulama açılışında /
/// çalışma alanı yüklendiğinde çalışan idempotent senkronizasyon servisi.
class PlanningSyncService {
  PlanningSyncService({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Future<PlanningSyncResult> syncAll({
    required String householdId,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final generated = await _syncRecurringRules(
      householdId: householdId,
      actorId: actorId,
      now: now,
    );
    final overdue = await _syncOverdueBills(
      householdId: householdId,
      actorId: actorId,
      now: now,
    );
    final alerts = await _syncBudgetAlerts(
      householdId: householdId,
      actorId: actorId,
      now: now,
    );

    return PlanningSyncResult(
      generatedTransactions: generated,
      overdueBillsMarked: overdue,
      budgetAlertsCreated: alerts,
    );
  }

  Future<int> _syncRecurringRules({
    required String householdId,
    required String actorId,
    required DateTime now,
  }) async {
    final rulesSnap = await _firestoreService
        .collection(FirestoreCollections.recurringRules)
        .where('householdId', isEqualTo: householdId)
        .where('isActive', isEqualTo: true)
        .where('nextRunAt', isLessThanOrEqualTo: FirestoreConverters.toTimestamp(now))
        .get();

    var createdCount = 0;

    for (final doc in rulesSnap.docs) {
      final rule = RecurringRuleModel.fromMap(doc.data(), doc.id);
      var cursorDate = rule.nextRunAt;
      var safetyIterations = 0;

      // Uzun süre açılmamışsa en fazla 12 dönem catch-up yap (kota koruması)
      while (!cursorDate.isAfter(now) && safetyIterations < 12) {
        safetyIterations++;
        final runDate = cursorDate;
        final nextRun = PlanningCalculator.computeNextRunAt(
          runDate,
          rule.frequency,
        );
        final idempotencyKey = PlanningCalculator.buildRecurringIdempotencyKey(
          ruleId: rule.id,
          runDate: runDate,
        );
        final txDocId = PlanningCalculator.buildRecurringTransactionDocId(
          ruleId: rule.id,
          runDate: runDate,
        );

        final ruleRef = _firestoreService.doc(
          FirestoreCollections.recurringRules,
          rule.id,
        );
        final txRef = _firestoreService.doc(
          FirestoreCollections.transactions,
          txDocId,
        );
        final accountRef = _firestoreService.doc(
          FirestoreCollections.accounts,
          rule.accountId,
        );
        final periodMonth = PlanningCalculator.periodMonthFromDate(runDate);
        final budgetId = PlanningCalculator.buildBudgetDocId(
          householdId: householdId,
          periodMonth: periodMonth,
          categoryId: rule.categoryId,
        );
        final budgetRef = _firestoreService.doc(
          FirestoreCollections.budgets,
          budgetId,
        );
        final auditRef =
            _firestoreService.collection(FirestoreCollections.auditLogs).doc();

        final applied = await _firestoreService.runTransaction((transaction) async {
          final latestRuleSnap = await transaction.get(ruleRef);
          if (!latestRuleSnap.exists || latestRuleSnap.data() == null) {
            return false;
          }
          final latestRule = RecurringRuleModel.fromMap(
            latestRuleSnap.data()!,
            rule.id,
          );
          if (!latestRule.isActive || latestRule.nextRunAt.isAfter(now)) {
            return false;
          }

          final existingTxSnap = await transaction.get(txRef);
          if (existingTxSnap.exists) {
            // İşlem zaten üretilmiş; sadece kuralı ileri taşı
            transaction.update(ruleRef, <String, dynamic>{
              'lastRunAt': FirestoreConverters.toTimestamp(runDate),
              'nextRunAt': FirestoreConverters.toTimestamp(nextRun),
            });
            return false;
          }

          final accountSnap = await transaction.get(accountRef);
          if (!accountSnap.exists || accountSnap.data() == null) {
            return false;
          }
          final budgetSnap = await transaction.get(budgetRef);

          final txType = rule.type == CategoryType.income
              ? TransactionType.income
              : TransactionType.expense;
          final currentBalance =
              FirestoreConverters.parseInt(accountSnap.data()!['balanceMinor']);
          final newBalance = txType == TransactionType.income
              ? currentBalance + rule.amountMinor
              : currentBalance - rule.amountMinor;

          transaction.update(accountRef, <String, dynamic>{
            'balanceMinor': newBalance,
            'updatedAt': FirestoreConverters.toTimestamp(now),
          });

          if (txType == TransactionType.expense &&
              budgetSnap.exists &&
              budgetSnap.data() != null) {
            final currentSpent =
                FirestoreConverters.parseInt(budgetSnap.data()!['spentMinor']);
            transaction.update(budgetRef, <String, dynamic>{
              'spentMinor': currentSpent + rule.amountMinor,
              'updatedAt': FirestoreConverters.toTimestamp(now),
            });
          }

          final txModel = TransactionModel(
            id: txDocId,
            householdId: householdId,
            accountId: rule.accountId,
            categoryId: rule.categoryId,
            type: txType,
            amountMinor: rule.amountMinor,
            title: rule.title,
            note: 'Tekrarlayan kural tarafından oluşturuldu',
            transactionDate: runDate,
            approvalStatus: ApprovalStatus.approved,
            recurringRuleId: rule.id,
            idempotencyKey: idempotencyKey,
            createdBy: actorId,
            createdAt: now,
            updatedAt: now,
          );
          transaction.set(txRef, txModel.toMap());

          transaction.update(ruleRef, <String, dynamic>{
            'lastRunAt': FirestoreConverters.toTimestamp(runDate),
            'nextRunAt': FirestoreConverters.toTimestamp(nextRun),
          });

          transaction.set(
            auditRef,
            AuditLogModel(
              id: auditRef.id,
              householdId: householdId,
              actorId: actorId,
              action: AuditAction.create,
              entityType: FirestoreCollections.transactions,
              entityId: txDocId,
              summary: 'Tekrarlayan işlem üretildi: ${rule.title}',
              metadata: <String, dynamic>{'idempotencyKey': idempotencyKey},
              createdAt: now,
            ).toMap(),
          );
          return true;
        });

        if (applied) createdCount++;
        cursorDate = nextRun;
      }
    }

    return createdCount;
  }

  Future<int> _syncOverdueBills({
    required String householdId,
    required String actorId,
    required DateTime now,
  }) async {
    final todayStart = DateTime(now.year, now.month, now.day);
    final billsSnap = await _firestoreService
        .collection(FirestoreCollections.bills)
        .where('householdId', isEqualTo: householdId)
        .where('status', isEqualTo: BillStatus.unpaid.value)
        .where('dueDate', isLessThan: FirestoreConverters.toTimestamp(todayStart))
        .get();

    if (billsSnap.docs.isEmpty) return 0;

    var markedCount = 0;
    for (final doc in billsSnap.docs) {
      final bill = BillModel.fromMap(doc.data(), doc.id);
      final notifId = 'bill_overdue_${bill.id}';
      final notifRef = _firestoreService.doc(
        FirestoreCollections.notifications,
        notifId,
      );
      final existingNotif = await notifRef.get();

      final batch = _firestoreService.batch()
        ..update(doc.reference, <String, dynamic>{
          'status': BillStatus.overdue.value,
        });

      if (!existingNotif.exists) {
        batch.set(
          notifRef,
          NotificationModel(
            id: notifId,
            userId: actorId,
            householdId: householdId,
            type: NotificationType.billDue,
            title: 'Geciken Fatura',
            body: '${bill.title} faturasının son ödeme tarihi geçti.',
            isRead: false,
            relatedEntityId: bill.id,
            createdAt: now,
          ).toMap(),
        );
      }

      await _firestoreService.commitBatch(batch);
      markedCount++;
    }

    return markedCount;
  }

  Future<int> _syncBudgetAlerts({
    required String householdId,
    required String actorId,
    required DateTime now,
  }) async {
    final periodMonth = PlanningCalculator.periodMonthFromDate(now);
    final budgetsSnap = await _firestoreService
        .collection(FirestoreCollections.budgets)
        .where('householdId', isEqualTo: householdId)
        .where('periodMonth', isEqualTo: periodMonth)
        .get();

    var createdAlerts = 0;
    for (final doc in budgetsSnap.docs) {
      final budget = BudgetModel.fromMap(doc.data(), doc.id);
      final level = PlanningCalculator.alertLevel(
        spentMinor: budget.spentMinor,
        limitMinor: budget.limitMinor,
        warningThresholdPercent: budget.alertThresholdPercent,
      );
      if (level == BudgetAlertLevel.normal) continue;

      final suffix = level == BudgetAlertLevel.exceeded100 ? '100' : '80';
      final notifId = 'budget_${budget.id}_$suffix';
      final notifRef = _firestoreService.doc(
        FirestoreCollections.notifications,
        notifId,
      );
      final existing = await notifRef.get();
      if (existing.exists) continue;

      final title = level == BudgetAlertLevel.exceeded100
          ? 'Bütçe Limiti Aşıldı'
          : 'Bütçe Eşiği Uyarısı';
      final body = level == BudgetAlertLevel.exceeded100
          ? '$periodMonth dönemi bütçe limitiniz %100 seviyesine ulaştı veya aşıldı.'
          : '$periodMonth dönemi bütçe limitinizin %${budget.alertThresholdPercent} sınırına ulaştınız.';

      final batch = _firestoreService.batch()
        ..set(
          notifRef,
          NotificationModel(
            id: notifId,
            userId: actorId,
            householdId: householdId,
            type: NotificationType.budgetAlert,
            title: title,
            body: body,
            isRead: false,
            relatedEntityId: budget.id,
            createdAt: now,
          ).toMap(),
        );
      await _firestoreService.commitBatch(batch);
      createdAlerts++;
    }

    return createdAlerts;
  }
}
