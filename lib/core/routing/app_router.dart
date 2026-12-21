import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_providers.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/home_shell_placeholder_screen.dart';
import '../../widgets/error_view.dart';

/// Uygulama rota yolları (`docs/02-functional-requirements.md`).
abstract final class AppRoutes {
  static const String setupStatus = '/setup-status';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
  static const String transactions = '/transactions';
  static const String transactionForm = '/transactions/form';
  static const String transactionDetail = '/transactions/:id';
  static const String accounts = '/accounts';
  static const String categories = '/categories';
  static const String budgets = '/budgets';
  static const String recurringBills = '/recurring-bills';
  static const String savingsGoals = '/savings-goals';
  static const String approvals = '/approvals';
  static const String reports = '/reports';
  static const String notifications = '/notifications';
  static const String households = '/households';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String auditLogs = '/audit-logs';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// `authStateProvider` değişikliklerini dinleyerek otomatik yönlendirme yapan
/// `GoRouter` provider'ı.
final appRouterProvider =
    Provider.family<GoRouter, ({bool isConfigured, String? initError})>(
        (ref, config) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  if (config.isConfigured) {
    ref.listen(authStateProvider, (_, __) {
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
          return const HomeShellPlaceholderScreen();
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
