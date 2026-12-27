import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../providers/governance_providers.dart';
import '../../providers/planning_providers.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import 'admin/admin_audit_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'transactions/transaction_list_screen.dart';

/// Material 3 `NavigationBar` / `NavigationRail` içeren ana uygulama kabuğu.
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({
    super.key,
    this.permissionDenied = false,
  });

  final bool permissionDenied;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  int _selectedIndex = 0;
  String? _syncedHouseholdId;
  bool _seededRoles = false;

  @override
  void initState() {
    super.initState();
    if (widget.permissionDenied) {
      _showDeniedSnackBar();
    }
  }

  @override
  void didUpdateWidget(covariant MainShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.permissionDenied && !oldWidget.permissionDenied) {
      _showDeniedSnackBar();
    }
  }

  void _showDeniedSnackBar() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu ekrana erişim yetkiniz bulunmuyor.'),
        ),
      );
    });
  }

  void _seedRolesIfAdminAndEmpty(bool isGlobalAdmin) {
    if (!isGlobalAdmin || _seededRoles) return;
    final rolesAsync = ref.watch(rolesListProvider);
    if (rolesAsync.hasValue && (rolesAsync.value?.isEmpty ?? false)) {
      _seededRoles = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        try {
          await ref.read(roleAdminRepositoryProvider).seedDefaultRoles();
        } catch (_) {
          // Sessiz geç; AdminAuditScreen üzerinden manuel tekrar denenebilir
        }
      });
    }
  }

  void _triggerLazySyncIfNeeded(String? householdId) {
    if (householdId == null ||
        householdId.isEmpty ||
        _syncedHouseholdId == householdId) {
      return;
    }
    _syncedHouseholdId = householdId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(planningSyncControllerProvider.notifier).syncNow();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final membershipsAsync = ref.watch(userMembershipsProvider);
    final activeHouseholdId = ref.watch(activeHouseholdIdProvider);
    final isGlobalAdmin = ref.watch(isGlobalAdminProvider);
    if (!isGlobalAdmin) {
      _triggerLazySyncIfNeeded(activeHouseholdId);
    }
    _seedRolesIfAdminAndEmpty(isGlobalAdmin);

    if (profileAsync.isLoading || membershipsAsync.isLoading) {
      return const Scaffold(
        body: LoadingView(message: 'Çalışma alanı yükleniyor...'),
      );
    }

    if (profileAsync.hasError) {
      return Scaffold(
        body: ErrorView(
          message: 'Profil okunamadı: ${profileAsync.error}',
          onRetry: () => ref.invalidate(currentUserProfileProvider),
        ),
      );
    }

    if (membershipsAsync.hasError) {
      return Scaffold(
        body: ErrorView(
          message: 'Üyelik bilgileri okunamadı: ${membershipsAsync.error}',
          onRetry: () => ref.invalidate(userMembershipsProvider),
        ),
      );
    }

    if (profileAsync.value == null) {
      return _MissingSetupRecoveryScaffold(
        onComplete: () =>
            ref.read(authControllerProvider.notifier).completeMissingSetup(),
        onSignOut: () => ref.read(authControllerProvider.notifier).signOut(),
      );
    }

    final pages = isGlobalAdmin
        ? const <Widget>[
            AdminAuditScreen(),
            _MoreTab(),
          ]
        : const <Widget>[
            DashboardScreen(),
            TransactionListScreen(),
            _PlanHubTab(),
            _MoreTab(),
          ];

    final destinations = isGlobalAdmin
        ? const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: Icon(Icons.admin_panel_settings_rounded),
              label: 'Sistem',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_rounded),
              selectedIcon: Icon(Icons.menu_open_rounded),
              label: 'Daha Fazla',
            ),
          ]
        : const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Özet',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'İşlemler',
            ),
            NavigationDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings_rounded),
              label: 'Plan',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_rounded),
              selectedIcon: Icon(Icons.menu_open_rounded),
              label: 'Daha Fazla',
            ),
          ];

    final railDestinations = isGlobalAdmin
        ? const <NavigationRailDestination>[
            NavigationRailDestination(
              icon: Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: Icon(Icons.admin_panel_settings_rounded),
              label: Text('Sistem & Rol'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.menu_rounded),
              selectedIcon: Icon(Icons.menu_open_rounded),
              label: Text('Daha Fazla'),
            ),
          ]
        : const <NavigationRailDestination>[
            NavigationRailDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: Text('Özet'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: Text('İşlemler'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings_rounded),
              label: Text('Plan'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.menu_rounded),
              selectedIcon: Icon(Icons.menu_open_rounded),
              label: Text('Daha Fazla'),
            ),
          ];

    final safeIndex = _selectedIndex >= pages.length ? 0 : _selectedIndex;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final isTablet = constraints.maxWidth >= 600;
        return Scaffold(
          bottomNavigationBar: isTablet
              ? null
              : NavigationBar(
                  selectedIndex: safeIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  destinations: destinations,
                ),
          body: SafeArea(
            child: Row(
              children: <Widget>[
                if (isTablet)
                  NavigationRail(
                    selectedIndex: safeIndex,
                    onDestinationSelected: (index) {
                      setState(() => _selectedIndex = index);
                    },
                    labelType: NavigationRailLabelType.all,
                    destinations: railDestinations,
                  ),
                Expanded(child: pages[safeIndex]),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MissingSetupRecoveryScaffold extends ConsumerWidget {
  const _MissingSetupRecoveryScaffold({
    required this.onComplete,
    required this.onSignOut,
  });

  final VoidCallback onComplete;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: const Text('Bütçem — Kurulum Kurtarma')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.warning_amber_rounded, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Firestore kullanıcı profili ve çalışma alanı bulunamadı. Kurulumu tamamlamak için aşağıdaki butona dokunun.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: isLoading ? null : onComplete,
                  child: const Text('Kurulumu Tamamla'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: isLoading ? null : onSignOut,
                  child: const Text('Çıkış Yap'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanHubTab extends ConsumerWidget {
  const _PlanHubTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isViewer = ref.watch(isViewerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Planlama')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.pie_chart_outline_rounded),
              ),
              title: const Text('Bütçeler & Limitler'),
              subtitle: const Text(
                'Aylık kategori limitleri ve %80 / %100 eşik takibi',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.budgets),
            ),
          ),
          if (!isViewer) ...<Widget>[
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.receipt_long_outlined),
                ),
                title: const Text('Faturalar & Tekrarlayan Kurallar'),
                subtitle: const Text(
                  'Yaklaşan faturalar, ödeme işaretleme ve düzenli kurallar',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.recurringBills),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.savings_outlined),
              ),
              title: const Text('Birikim Hedefleri'),
              subtitle: const Text(
                'Hedef tutarlar, ilerleme takibi ve katkı geçmişi',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.savingsGoals),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreTab extends ConsumerWidget {
  const _MoreTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authStateProvider).value;
    final profile = ref.watch(currentUserProfileProvider).value;
    final activeHouseholdId = ref.watch(activeHouseholdIdProvider);
    final activeHousehold = ref.watch(activeHouseholdProvider);
    final households = ref.watch(userHouseholdsProvider).value ?? const [];
    final activeRole = ref.watch(activeMembershipRoleProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final canAccessAudit = ref.watch(canAccessAdminAuditProvider);
    final isViewer = ref.watch(isViewerProvider);
    final isGlobalAdmin = ref.watch(isGlobalAdminProvider);
    final isSigningOut = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Daha Fazla')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_outline,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              title: Text(
                profile?.displayName ?? 'Kullanıcı',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${authUser?.email ?? '-'}\n${FinanceUiHelpers.roleLabel(activeRole)}\nAlan: ${activeHousehold?.name ?? activeHouseholdId ?? '-'}',
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.profile),
            ),
          ),
          if (!isGlobalAdmin && households.length > 1 && authUser != null) ...<Widget>[
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: DropdownButtonFormField<String>(
                  value: FinanceUiHelpers.safeDropdownValue(
                    activeHouseholdId,
                    households.map((h) => h.id),
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Aktif Bütçe Çalışma Alanı',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.workspaces_outline),
                  ),
                  items: households
                      .map(
                        (h) => DropdownMenuItem<String>(
                          value: h.id,
                          child: Text(h.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (val) {
                    if (val != null && val != activeHouseholdId) {
                      ref.read(householdRepositoryProvider).setActiveHousehold(
                            userId: authUser.uid,
                            householdId: val,
                          );
                    }
                  },
                ),
              ),
            ),
          ],
          if (!isGlobalAdmin && !isViewer) ...<Widget>[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Text(
                'FİNANS',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
              ),
            ),
            Card(
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.account_balance_wallet_outlined),
                    title: const Text('Hesaplar / Cüzdanlar'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.accounts),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: const Text('Kategoriler'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.categories),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              'PLANLAMA & ONAY',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
            ),
          ),
          Card(
            child: Column(
              children: <Widget>[
                if (!isGlobalAdmin && !isViewer) ...<Widget>[
                  ListTile(
                    leading: const Icon(Icons.fact_check_outlined),
                    title: const Text('Harcama Onayları'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.approvals),
                  ),
                  const Divider(height: 1),
                ],
                if (!isGlobalAdmin) ...<Widget>[
                  ListTile(
                    leading: const Icon(Icons.bar_chart_rounded),
                    title: const Text('Raporlar & İstatistikler'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.reports),
                  ),
                  const Divider(height: 1),
                ],
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Bildirimler'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (unreadCount > 0)
                        Badge(label: Text('$unreadCount')),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  onTap: () => context.push(AppRoutes.notifications),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              'YÖNETİM & HESAP',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
            ),
          ),
          Card(
            child: Column(
              children: <Widget>[
                if (!isGlobalAdmin && !isViewer) ...<Widget>[
                  ListTile(
                    leading: const Icon(Icons.groups_outlined),
                    title: const Text('Bütçe Alanı & Üyeler'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.households),
                  ),
                  const Divider(height: 1),
                ],
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Ayarlar'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.settings),
                ),
                if (canAccessAudit) ...<Widget>[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.admin_panel_settings_outlined),
                    title: Text(
                      isGlobalAdmin
                          ? 'Sistem & Rol Yönetimi'
                          : 'Denetim Kayıtları',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.auditLogs),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: isSigningOut
                ? null
                : () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
  }
}
