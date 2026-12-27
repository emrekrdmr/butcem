import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/planning_calculator.dart';
import '../models/models.dart';
import '../repositories/bill_repository.dart';
import '../repositories/budget_repository.dart';
import '../repositories/recurring_rule_repository.dart';
import '../repositories/savings_goal_repository.dart';
import '../services/planning_sync_service.dart';
import 'auth_providers.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final recurringRuleRepositoryProvider = Provider<RecurringRuleRepository>((ref) {
  return RecurringRuleRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final billRepositoryProvider = Provider<BillRepository>((ref) {
  return BillRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final savingsGoalRepositoryProvider = Provider<SavingsGoalRepository>((ref) {
  return SavingsGoalRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final planningSyncServiceProvider = Provider<PlanningSyncService>((ref) {
  return PlanningSyncService(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

class SelectedBudgetPeriodNotifier extends Notifier<String> {
  @override
  String build() => PlanningCalculator.periodMonthFromDate(DateTime.now());

  void setPeriod(String periodMonth) {
    state = periodMonth;
  }

  void previousMonth() {
    final parts = state.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final prev = DateTime(year, month - 1);
    state = PlanningCalculator.periodMonthFromDate(prev);
  }

  void nextMonth() {
    final parts = state.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final next = DateTime(year, month + 1);
    state = PlanningCalculator.periodMonthFromDate(next);
  }
}

final selectedBudgetPeriodProvider =
    NotifierProvider<SelectedBudgetPeriodNotifier, String>(
  SelectedBudgetPeriodNotifier.new,
);

final budgetsProvider = StreamProvider<List<BudgetModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  final periodMonth = ref.watch(selectedBudgetPeriodProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<BudgetModel>>.value(const <BudgetModel>[]);
  }
  return ref
      .watch(budgetRepositoryProvider)
      .watchBudgets(householdId, periodMonth);
});

final recurringRulesProvider =
    StreamProvider<List<RecurringRuleModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<RecurringRuleModel>>.value(const <RecurringRuleModel>[]);
  }
  return ref
      .watch(recurringRuleRepositoryProvider)
      .watchRecurringRules(householdId);
});

final billsProvider = StreamProvider<List<BillModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<BillModel>>.value(const <BillModel>[]);
  }
  return ref.watch(billRepositoryProvider).watchBills(householdId);
});

final savingsGoalsProvider = StreamProvider<List<SavingsGoalModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<SavingsGoalModel>>.value(const <SavingsGoalModel>[]);
  }
  return ref.watch(savingsGoalRepositoryProvider).watchGoals(householdId);
});

final goalContributionsProvider =
    StreamProvider.family<List<GoalContributionModel>, String>((ref, goalId) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<GoalContributionModel>>.value(
      const <GoalContributionModel>[],
    );
  }
  return ref
      .watch(savingsGoalRepositoryProvider)
      .watchContributions(householdId, goalId);
});

class PlanningSyncController extends AsyncNotifier<PlanningSyncResult?> {
  @override
  Future<PlanningSyncResult?> build() async => null;

  Future<PlanningSyncResult?> syncNow() async {
    final householdId = ref.read(activeHouseholdIdProvider);
    final user = ref.read(authStateProvider).value;
    final profile = ref.read(currentUserProfileProvider).value;
    final role = ref.read(activeMembershipRoleProvider);
    final isGlobalAdmin = profile?.globalRole == GlobalUserRole.admin;
    final isHouseholdOwner = !isGlobalAdmin && role == HouseholdRole.owner;
    if (householdId == null || user == null || !isHouseholdOwner) {
      return null;
    }

    state = const AsyncLoading<PlanningSyncResult?>();
    state = await AsyncValue.guard(() {
      return ref.read(planningSyncServiceProvider).syncAll(
            householdId: householdId,
            actorId: user.uid,
          );
    });
    return state.value;
  }
}

final planningSyncControllerProvider =
    AsyncNotifierProvider<PlanningSyncController, PlanningSyncResult?>(
  PlanningSyncController.new,
);
