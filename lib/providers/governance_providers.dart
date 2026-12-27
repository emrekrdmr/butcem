import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/planning_calculator.dart';
import '../core/utils/reporting_calculator.dart';
import '../models/models.dart';
import '../repositories/expense_approval_repository.dart';
import '../repositories/household_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/role_admin_repository.dart';
import '../repositories/settings_profile_repository.dart';
import 'auth_providers.dart';
import 'finance_providers.dart';

final expenseApprovalRepositoryProvider =
    Provider<ExpenseApprovalRepository>((ref) {
  return ExpenseApprovalRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) {
  return HouseholdRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final roleAdminRepositoryProvider = Provider<RoleAdminRepository>((ref) {
  return RoleAdminRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final settingsProfileRepositoryProvider =
    Provider<SettingsProfileRepository>((ref) {
  return SettingsProfileRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

/// Aktif çalışma alanındaki harcama onay talepleri (`member` yalnızca kendi
/// taleplerini sorgular).
final expenseApprovalsProvider =
    StreamProvider<List<ExpenseApprovalModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  final canManage = ref.watch(canManageStructureProvider);
  final user = ref.watch(authStateProvider).value;
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<ExpenseApprovalModel>>.value(
      const <ExpenseApprovalModel>[],
    );
  }
  if (!canManage && user == null) {
    return Stream<List<ExpenseApprovalModel>>.value(
      const <ExpenseApprovalModel>[],
    );
  }
  return ref.watch(expenseApprovalRepositoryProvider).watchApprovals(
        householdId,
        requestedBy: canManage ? null : user!.uid,
      );
});

/// Oturum açmış kullanıcının bildirimleri.
final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream<List<NotificationModel>>.value(const <NotificationModel>[]);
  }
  return ref.watch(notificationRepositoryProvider).watchNotifications(user.uid);
});

/// Okunmamış bildirim sayısı (rozet için).
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list =
      ref.watch(notificationsProvider).value ?? const <NotificationModel>[];
  return list.where((n) => !n.isRead).length;
});

/// Kullanıcının üye olduğu çalışma alanları.
final userHouseholdsProvider = FutureProvider<List<HouseholdModel>>((ref) {
  final memberships =
      ref.watch(userMembershipsProvider).value ?? const <HouseholdMemberModel>[];
  final ids = memberships.map((m) => m.householdId).toList(growable: false);
  return ref.watch(householdRepositoryProvider).fetchHouseholdsByIds(ids);
});

/// Aktif çalışma alanının tam `HouseholdModel` nesnesi.
final activeHouseholdProvider = Provider<HouseholdModel?>((ref) {
  final activeId = ref.watch(activeHouseholdIdProvider);
  final households =
      ref.watch(userHouseholdsProvider).value ?? const <HouseholdModel>[];
  if (activeId == null) return null;
  for (final h in households) {
    if (h.id == activeId) return h;
  }
  return null;
});

/// Aktif çalışma alanının tüm üyeleri.
final activeHouseholdMembersProvider =
    StreamProvider<List<HouseholdMemberModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<HouseholdMemberModel>>.value(
      const <HouseholdMemberModel>[],
    );
  }
  return ref
      .watch(householdRepositoryProvider)
      .watchHouseholdMembers(householdId);
});

/// Aktif çalışma alanındaki üyelerin `users/{uid}` profil bilgileri (`displayName`, `email`).
final activeHouseholdMembersUsersProvider =
    FutureProvider<Map<String, UserModel>>((ref) {
  final members =
      ref.watch(activeHouseholdMembersProvider).value ??
          const <HouseholdMemberModel>[];
  final ids = members.map((m) => m.userId).toList(growable: false);
  return ref.watch(householdRepositoryProvider).fetchUsersByIds(ids);
});

/// Raporlar için seçilen dönem (`yyyy-MM`).
class SelectedReportPeriodNotifier extends Notifier<String> {
  @override
  String build() => PlanningCalculator.periodMonthFromDate(DateTime.now());

  void previousMonth() {
    final parts = state.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    state = PlanningCalculator.periodMonthFromDate(DateTime(year, month - 1));
  }

  void nextMonth() {
    final parts = state.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    state = PlanningCalculator.periodMonthFromDate(DateTime(year, month + 1));
  }
}

final selectedReportPeriodProvider =
    NotifierProvider<SelectedReportPeriodNotifier, String>(
  SelectedReportPeriodNotifier.new,
);

/// Gerçek `transactions` ve `categories` verisinden hesaplanan dönem raporu.
final periodReportProvider = Provider<AsyncValue<PeriodReportSummary>>((ref) {
  final txAsync = ref.watch(transactionsProvider);
  final catAsync = ref.watch(categoriesProvider);
  final periodMonth = ref.watch(selectedReportPeriodProvider);

  if (txAsync.isLoading || catAsync.isLoading) {
    return const AsyncLoading<PeriodReportSummary>();
  }
  if (txAsync.hasError) {
    return AsyncError<PeriodReportSummary>(
      txAsync.error!,
      txAsync.stackTrace ?? StackTrace.current,
    );
  }
  if (catAsync.hasError) {
    return AsyncError<PeriodReportSummary>(
      catAsync.error!,
      catAsync.stackTrace ?? StackTrace.current,
    );
  }

  return AsyncData<PeriodReportSummary>(
    ReportingCalculator.buildPeriodReport(
      periodMonth: periodMonth,
      transactions: txAsync.value ?? const <TransactionModel>[],
      categories: catAsync.value ?? const <CategoryModel>[],
    ),
  );
});

/// Kullanıcının `app_settings/{uid}` tercihleri.
final appSettingsProvider = StreamProvider<AppSettingsModel?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream<AppSettingsModel?>.value(null);
  }
  return ref.watch(settingsProfileRepositoryProvider).watchSettings(user.uid);
});

/// `app_settings.themeMode` değerini Flutter `ThemeMode` olarak döndürür.
final appThemeModeProvider = Provider<ThemeMode>((ref) {
  final pref = ref.watch(appSettingsProvider).value?.themeMode;
  return switch (pref) {
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

/// Sistem rolleri (`roles`).
final rolesListProvider = StreamProvider<List<RoleModel>>((ref) {
  return ref.watch(roleAdminRepositoryProvider).watchRoles();
});

class AuditActionFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setFilter(String? action) => state = action;
}

final auditActionFilterProvider =
    NotifierProvider<AuditActionFilterNotifier, String?>(
  AuditActionFilterNotifier.new,
);

/// Denetim kayıtları (`audit_logs`) — `admin` tüm alanları, `owner` kendi alanını görür.
final auditLogsProvider = StreamProvider<List<AuditLogModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  final profile = ref.watch(currentUserProfileProvider).value;
  final role = ref.watch(activeMembershipRoleProvider);
  final isGlobalAdmin = profile?.globalRole == GlobalUserRole.admin;
  final canRead = isGlobalAdmin || role == HouseholdRole.owner;

  if (!canRead) {
    return Stream<List<AuditLogModel>>.value(const <AuditLogModel>[]);
  }
  if (!isGlobalAdmin && (householdId == null || householdId.isEmpty)) {
    return Stream<List<AuditLogModel>>.value(const <AuditLogModel>[]);
  }

  final actionFilter = ref.watch(auditActionFilterProvider);
  return ref.watch(roleAdminRepositoryProvider).watchAuditLogs(
        householdId: isGlobalAdmin ? '__all__' : householdId!,
        isGlobalAdmin: isGlobalAdmin,
        actionFilter: actionFilter,
      );
});

/// Sistem yöneticisi (`admin`) için tüm çalışma alanlarının özet listesi.
final allHouseholdsSummaryProvider =
    FutureProvider<List<AdminHouseholdSummary>>((ref) {
  final isGlobalAdmin = ref.watch(isGlobalAdminProvider);
  if (!isGlobalAdmin) {
    return Future<List<AdminHouseholdSummary>>.value(
      const <AdminHouseholdSummary>[],
    );
  }
  return ref.watch(roleAdminRepositoryProvider).fetchAllHouseholdsSummary();
});
