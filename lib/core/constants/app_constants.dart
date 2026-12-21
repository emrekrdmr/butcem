/// Uygulama genelinde kullanılan sabitler, Firestore koleksiyon adları ve roller.
abstract final class AppConstants {
  static const String appName = 'Bütçem';
  static const String defaultCurrency = 'TRY';
  static const String defaultLanguage = 'tr';

  /// Varsayılan ortak harcama onay eşiği (kuruş cinsinden: 5.000,00 TL).
  static const int defaultApprovalThresholdMinor = 500000;

  /// Bütçe uyarı eşiği yüzdesi (%80).
  static const int defaultBudgetAlertThresholdPercent = 80;

  /// Maksimum güvenli para tutarı (999.999.999,99 TL = 99999999999 kuruş).
  static const int maxAmountMinor = 99999999999;
}

/// Sistem ve çalışma alanı kullanıcı rolleri (`docs/06-authentication-authorization.md`).
abstract final class AppRoles {
  static const String admin = 'admin';
  static const String owner = 'owner';
  static const String member = 'member';
  static const String viewer = 'viewer';

  static const List<String> all = <String>[
    admin,
    owner,
    member,
    viewer,
  ];

  static const List<String> householdRoles = <String>[
    owner,
    member,
    viewer,
  ];
}

/// Cloud Firestore 16 koleksiyon adı sabiti (`docs/04-database-design.md`).
abstract final class FirestoreCollections {
  static const String users = 'users';
  static const String roles = 'roles';
  static const String households = 'households';
  static const String householdMembers = 'household_members';
  static const String accounts = 'accounts';
  static const String categories = 'categories';
  static const String transactions = 'transactions';
  static const String budgets = 'budgets';
  static const String recurringRules = 'recurring_rules';
  static const String bills = 'bills';
  static const String savingsGoals = 'savings_goals';
  static const String goalContributions = 'goal_contributions';
  static const String expenseApprovals = 'expense_approvals';
  static const String notifications = 'notifications';
  static const String auditLogs = 'audit_logs';
  static const String appSettings = 'app_settings';

  static const List<String> all = <String>[
    users,
    roles,
    households,
    householdMembers,
    accounts,
    categories,
    transactions,
    budgets,
    recurringRules,
    bills,
    savingsGoals,
    goalContributions,
    expenseApprovals,
    notifications,
    auditLogs,
    appSettings,
  ];
}
