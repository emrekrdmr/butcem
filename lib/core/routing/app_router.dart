import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../screens/accounts/accounts_screen.dart';
import '../../screens/admin/admin_audit_screen.dart';
import '../../screens/approvals/expense_approvals_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/bills/recurring_bills_screen.dart';
import '../../screens/budgets/budgets_screen.dart';
import '../../screens/categories/categories_screen.dart';
import '../../screens/goals/savings_goals_screen.dart';
import '../../screens/household/household_management_screen.dart';
import '../../screens/main_shell_screen.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/reports/reports_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/transactions/transaction_detail_screen.dart';
import '../../screens/transactions/transaction_form_screen.dart';
import '../../widgets/error_view.dart';

/// Uygulama rota yolları (`docs/02-functional-requirements.md`).
abstract final class AppRoutes {
  static const String setupStatus = '/setup-status';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
  static const String transactionForm = '/transactions/form';
  static const String transactionDetail = '/transactions/:id';
  static const String accounts = '/accounts';
  static const String categories = '/categories';
  static const String budgets = '/budgets';
  static const String recurringBills = '/recurring-bills';
  static const String savingsGoals = '/goals';
  static const String approvals = '/approvals';
  static const String reports = '/reports';
  static const String notifications = '/notifications';
  static const String households = '/households';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String auditLogs = '/audit-logs';

  static String transactionDetailPath(String id) => '/transactions/$id';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// `authStateProvider` değişikliklerini dinleyerek otomatik yönlendirme ve rol
/// koruması yapan `GoRouter` provider'ı.
final appRouterProvider =
    Provider.family<GoRouter, ({bool isConfigured, String? initError})>(
        (ref, config) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  if (config.isConfigured) {
    ref.listen(authStateProvider, (_, __) {
      refreshNotifier.refresh();
    });
    ref.listen(canWriteTransactionsProvider, (_, __) {
      refreshNotifier.refresh();
    });
    ref.listen(canManageStructureProvider, (_, __) {
      refreshNotifier.refresh();
    });
    ref.listen(canAccessAdminAuditProvider, (_, __) {
      refreshNotifier.refresh();
    });
    ref.listen(isViewerProvider, (_, __) {
      refreshNotifier.refresh();
    });
    ref.listen(isGlobalAdminProvider, (_, __) {
      refreshNotifier.refresh();
    });
  }

  return GoRouter(
    initialLocation:
        config.isConfigured ? AppRoutes.login : AppRoutes.setupStatus,
    refreshListenable: refreshNotifier,
    redirect: (BuildContext context, GoRouterState state) {
      final location = state.matchedLocation;

      if (!config.isConfigured) {
        return location == AppRoutes.setupStatus ? null : AppRoutes.setupStatus;
      }

      final authAsync = ref.read(authStateProvider);
      if (authAsync.isLoading) {
        return null;
      }

      final isSignedIn = authAsync.value != null;
      final isAuthRoute = location == AppRoutes.login ||
          location == AppRoutes.register ||
          location == AppRoutes.forgotPassword;

      if (!isSignedIn) {
        return isAuthRoute ? null : AppRoutes.login;
      }

      if (isAuthRoute || location == AppRoutes.setupStatus) {
        return AppRoutes.dashboard;
      }

      // Global admin finansal ve çalışma alanı içi rotalara giremez (yalnızca sistem/yönetişim)
      final isGlobalAdmin = ref.read(isGlobalAdminProvider);
      if (isGlobalAdmin &&
          (location == AppRoutes.transactionForm ||
              location.startsWith('/transactions/') ||
              location == AppRoutes.accounts ||
              location == AppRoutes.categories ||
              location == AppRoutes.budgets ||
              location == AppRoutes.recurringBills ||
              location == AppRoutes.savingsGoals ||
              location == AppRoutes.approvals ||
              location == AppRoutes.reports ||
              location == AppRoutes.households)) {
        return '${AppRoutes.dashboard}?denied=1';
      }

      // Rol koruyucusu: viewer için yasaklı rotalar yetki uyarısıyla Dashboard'a yönlendirilir
      final isViewer = ref.read(isViewerProvider);
      if (isViewer &&
          (location == AppRoutes.transactionForm ||
              location == AppRoutes.approvals ||
              location == AppRoutes.households ||
              location == AppRoutes.auditLogs ||
              location == AppRoutes.recurringBills)) {
        return '${AppRoutes.dashboard}?denied=1';
      }

      // member rolü işlem formuna girebilir ancak denetim kayıtlarına giremez
      if (location == AppRoutes.transactionForm &&
          !ref.read(canWriteTransactionsProvider)) {
        return '${AppRoutes.dashboard}?denied=1';
      }

      // Denetim kayıtları yalnızca owner veya global admin tarafından açılabilir
      if (location == AppRoutes.auditLogs &&
          !ref.read(canAccessAdminAuditProvider)) {
        return '${AppRoutes.dashboard}?denied=1';
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.setupStatus,
        builder: (BuildContext context, GoRouterState state) {
          return _FirebaseErrorScreen(initError: config.initError);
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (BuildContext context, GoRouterState state) {
          return const RegisterScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (BuildContext context, GoRouterState state) {
          return const ForgotPasswordScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (BuildContext context, GoRouterState state) {
          final denied = state.uri.queryParameters['denied'] == '1';
          return MainShellScreen(permissionDenied: denied);
        },
      ),
      GoRoute(
        path: AppRoutes.transactionForm,
        builder: (BuildContext context, GoRouterState state) {
          final existing = state.extra is TransactionModel
              ? state.extra as TransactionModel
              : null;
          return TransactionFormScreen(existingTransaction: existing);
        },
      ),
      GoRoute(
        path: AppRoutes.transactionDetail,
        builder: (BuildContext context, GoRouterState state) {
          final id = state.pathParameters['id'] ?? '';
          final initial = state.extra is TransactionModel
              ? state.extra as TransactionModel
              : null;
          return TransactionDetailScreen(
            transactionId: id,
            initialTransaction: initial,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.accounts,
        builder: (BuildContext context, GoRouterState state) {
          return const AccountsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.categories,
        builder: (BuildContext context, GoRouterState state) {
          return const CategoriesScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.budgets,
        builder: (BuildContext context, GoRouterState state) {
          return const BudgetsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.recurringBills,
        builder: (BuildContext context, GoRouterState state) {
          return const RecurringBillsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.savingsGoals,
        builder: (BuildContext context, GoRouterState state) {
          return const SavingsGoalsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.approvals,
        builder: (BuildContext context, GoRouterState state) {
          return const ExpenseApprovalsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.reports,
        builder: (BuildContext context, GoRouterState state) {
          return const ReportsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (BuildContext context, GoRouterState state) {
          return const NotificationsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.households,
        builder: (BuildContext context, GoRouterState state) {
          return const HouseholdManagementScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (BuildContext context, GoRouterState state) {
          return const ProfileScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (BuildContext context, GoRouterState state) {
          return const SettingsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.auditLogs,
        builder: (BuildContext context, GoRouterState state) {
          return const AdminAuditScreen();
        },
      ),
    ],
  );
});

class _FirebaseErrorScreen extends StatelessWidget {
  const _FirebaseErrorScreen({this.initError});

  final String? initError;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bütçem — Başlatma Hatası')),
      body: ErrorView(
        message: initError != null
            ? 'Firebase başlatılamadı: $initError'
            : 'Firebase yapılandırması bulunamadı. Lütfen google-services.json kurulumunu kontrol edin.',
      ),
    );
  }
}
