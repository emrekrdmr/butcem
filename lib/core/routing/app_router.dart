import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

/// Adım 2 iskelet yönlendiricisi.
///
/// TODO(Adım 3+): Gerçek ekranlar ve Firebase Auth durum dinleyicisi
/// eklendiğinde bu router auth/rol koruyucuları ile güncellenecektir.
GoRouter createAppRouter({required bool isFirebaseConfigured}) {
  return GoRouter(
    initialLocation: AppRoutes.setupStatus,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.setupStatus,
        builder: (BuildContext context, GoRouterState state) {
          return _SetupPlaceholderPage(
            isFirebaseConfigured: isFirebaseConfigured,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const _RouteStubPage(
            title: 'Giriş Ekranı',
            description: 'Kimlik doğrulama ekranı sonraki modülde eklenecektir.',
          );
        },
      ),
    ],
  );
}

class _SetupPlaceholderPage extends StatelessWidget {
  const _SetupPlaceholderPage({required this.isFirebaseConfigured});

  final bool isFirebaseConfigured;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Bütçem — Kurulum Durumu')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isFirebaseConfigured
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                      size: 48,
                      color: isFirebaseConfigured
                          ? colorScheme.primary
                          : colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isFirebaseConfigured
                          ? 'Firebase bağlantısı hazır'
                          : 'Firebase yapılandırması bekleniyor',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isFirebaseConfigured
                          ? 'Çekirdek mimari ve yönlendirme iskeleti aktif.'
                          : 'Gerçek Firebase yapılandırması (flutterfire configure / google-services.json) henüz eklenmedi. Sahte oturum veya mock veri kullanılmıyor.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteStubPage extends StatelessWidget {
  const _RouteStubPage({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(description, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
