import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class AdminAuditScreen extends ConsumerWidget {
  const AdminAuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider).value;
    final isGlobalAdmin = profile?.globalRole == GlobalUserRole.admin;
    final canReadAudit = ref.watch(canManageStructureProvider);
    final auditAsync = ref.watch(auditLogsProvider);
    final rolesAsync = ref.watch(rolesListProvider);
    final actionFilter = ref.watch(auditActionFilterProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Denetim & Roller'),
          bottom: const TabBar(
            tabs: <Tab>[
              Tab(text: 'Denetim Kayıtları'),
              Tab(text: 'Rol Tanımları'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            // Sekme 1: Audit Logs
            if (!canReadAudit)
              const EmptyStateView(
                icon: Icons.lock_outline_rounded,
                title: 'Yetkisiz Erişim',
                description:
                    'Denetim kayıtlarını yalnızca alan sahibi (owner) veya sistem yöneticisi (admin) görüntüleyebilir.',
              )
            else
              Column(
                children: <Widget>[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    child: Row(
                      children: <Widget>[
                        FilterChip(
                          label: const Text('Tümü'),
                          selected: actionFilter == null,
                          onSelected: (_) => ref
                              .read(auditActionFilterProvider.notifier)
                              .setFilter(null),
                        ),
                        const SizedBox(width: 8),
                        for (final action in AuditAction.values) ...<Widget>[
                          FilterChip(
                            label: Text(action.value),
                            selected: actionFilter == action.value,
                            onSelected: (_) => ref
                                .read(auditActionFilterProvider.notifier)
                                .setFilter(
                                  actionFilter == action.value
                                      ? null
                                      : action.value,
                                ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: auditAsync.when(
                      loading: () => const LoadingView(),
                      error: (e, _) => ErrorView(message: e.toString()),
                      data: (logs) {
                        if (logs.isEmpty) {
                          return const EmptyStateView(
                            icon: Icons.history_toggle_off_rounded,
                            title: 'Denetim Kaydı Bulunamadı',
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: logs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, index) {
                            final log = logs[index];
                            return Card(
                              child: ListTile(
                                title: Text(log.summary),
                                subtitle: Text(
                                  '${log.action.value} • ${log.entityType} • ${FinanceUiHelpers.formatDateTime(log.createdAt)}',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),

            // Sekme 2: Roles
            Scaffold(
              floatingActionButton: isGlobalAdmin
                  ? FloatingActionButton.extended(
                      onPressed: () async {
                        try {
                          await ref
                              .read(roleAdminRepositoryProvider)
                              .seedDefaultRoles();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Varsayılan 4 rol güncellendi.'),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            final msg =
                                e is AppException ? e.message : e.toString();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(msg)),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.admin_panel_settings_outlined),
                      label: const Text('Rolleri Yükle'),
                    )
                  : null,
              body: rolesAsync.when(
                loading: () => const LoadingView(),
                error: (e, _) => ErrorView(message: e.toString()),
                data: (roles) {
                  if (roles.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.badge_outlined,
                      title: 'Rol Tanımı Yok',
                      description: isGlobalAdmin
                          ? 'Varsayılan 4 rolü (admin, owner, member, viewer) yükleyebilirsiniz.'
                          : 'Sistem yöneticisi henüz rol tanımlarını yayınlamamış.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: roles.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final role = roles[index];
                      return Card(
                        child: ListTile(
                          title: Text('${role.name} (${role.id})'),
                          subtitle: Text(
                            '${role.description}\nİzinler: ${role.permissions.join(', ')}',
                          ),
                          isThreeLine: true,
                          trailing: Chip(label: Text('P:${role.priority}')),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
