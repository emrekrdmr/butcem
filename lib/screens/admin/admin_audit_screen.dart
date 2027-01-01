import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/money_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../providers/governance_providers.dart';
import '../../repositories/role_admin_repository.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

final _adminResolvedUsersProvider =
    FutureProvider.autoDispose.family<Map<String, UserModel>, String>((
  ref,
  joinedIds,
) async {
  if (joinedIds.isEmpty || Firebase.apps.isEmpty) {
    return const <String, UserModel>{};
  }
  final ids = joinedIds.split(',').where((e) => e.isNotEmpty).toList();
  try {
    return await ref.read(householdRepositoryProvider).fetchUsersByIds(ids);
  } catch (_) {
    return const <String, UserModel>{};
  }
});

class AdminAuditScreen extends ConsumerWidget {
  const AdminAuditScreen({super.key});

  Future<void> _showEditRoleDialog(
    BuildContext context,
    WidgetRef ref,
    RoleModel role,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: role.name);
    final descCtrl = TextEditingController(text: role.description);
    final priorityCtrl = TextEditingController(text: '${role.priority}');
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Rolü Düzenle (${role.id})'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextFormField(
                        controller: nameCtrl,
                        validator: (v) => Validators.requiredText(
                          v,
                          minLength: 2,
                          fieldName: 'Rol Adı',
                        ),
                        decoration: const InputDecoration(labelText: 'Rol Adı'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 3,
                        validator: (v) => Validators.requiredText(
                          v,
                          minLength: 4,
                          fieldName: 'Açıklama',
                        ),
                        decoration: const InputDecoration(labelText: 'Açıklama'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: priorityCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final parsed = int.tryParse((v ?? '').trim());
                          if (parsed == null || parsed < 0) {
                            return 'Geçerli bir öncelik sayısı girin.';
                          }
                          return null;
                        },
                        decoration: const InputDecoration(
                          labelText: 'Öncelik (Priority)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Rol Politika Özeti (Salt Okunur)',
                        ),
                        child: Text(
                          role.permissions.isEmpty
                              ? '-'
                              : role.permissions.join(', '),
                          style: Theme.of(ctx).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Vazgeç'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final user = ref.read(authStateProvider).value;
                          if (user == null) return;
                          setDialogState(() => isSaving = true);
                          try {
                            final priority = int.tryParse(
                                  priorityCtrl.text.trim(),
                                ) ??
                                role.priority;
                            await ref
                                .read(roleAdminRepositoryProvider)
                                .updateRole(
                                  role.copyWith(
                                    name: nameCtrl.text.trim(),
                                    description: descCtrl.text.trim(),
                                    priority: priority,
                                  ),
                                  actorId: user.uid,
                                  householdId:
                                      ref.read(activeHouseholdIdProvider),
                                );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } catch (e) {
                            if (ctx.mounted) {
                              setDialogState(() => isSaving = false);
                            }
                            if (context.mounted) {
                              final msg =
                                  e is AppException ? e.message : e.toString();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            }
                          }
                        },
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showGlobalRoleDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final formKey = GlobalKey<FormState>();
    final emailCtrl = TextEditingController();
    var selectedRole = GlobalUserRole.admin;
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Global Sistem Rolü Yönet'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                      decoration: const InputDecoration(
                        labelText: 'Kullanıcı E-postası',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<GlobalUserRole>(
                      value: selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Global Rol',
                      ),
                      items: const <DropdownMenuItem<GlobalUserRole>>[
                        DropdownMenuItem<GlobalUserRole>(
                          value: GlobalUserRole.admin,
                          child: Text('Sistem Yöneticisi (admin)'),
                        ),
                        DropdownMenuItem<GlobalUserRole>(
                          value: GlobalUserRole.user,
                          child: Text('Standart Kullanıcı (user)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedRole = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Vazgeç'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final user = ref.read(authStateProvider).value;
                          if (user == null) return;
                          setDialogState(() => isSaving = true);
                          try {
                            await ref
                                .read(roleAdminRepositoryProvider)
                                .updateUserGlobalRoleByEmail(
                                  email: emailCtrl.text,
                                  newRole: selectedRole,
                                  actorUid: user.uid,
                                  householdId:
                                      ref.read(activeHouseholdIdProvider),
                                );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Kullanıcı global rolü güncellendi.'),
                                ),
                              );
                            }
                          } catch (e) {
                            if (ctx.mounted) {
                              setDialogState(() => isSaving = false);
                            }
                            if (context.mounted) {
                              final msg =
                                  e is AppException ? e.message : e.toString();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            }
                          }
                        },
                  child: const Text('Güncelle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static final RegExp _longIdRegex = RegExp(
    r'(?<![A-Za-z0-9_@.-])[A-Za-z0-9_-]{20,}(?![A-Za-z0-9_@.-])',
  );

  static String _userEmailLabel(UserModel user) {
    if (user.email.trim().isNotEmpty) return user.email.trim();
    if (user.displayName.trim().isNotEmpty) return user.displayName.trim();
    return 'Kullanıcı';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider).value;
    final isGlobalAdmin = profile?.globalRole == GlobalUserRole.admin;
    final canReadAudit = ref.watch(canAccessAdminAuditProvider);
    final auditAsync = ref.watch(auditLogsProvider);
    final actionFilter = ref.watch(auditActionFilterProvider);

    if (!canReadAudit) {
      return Scaffold(
        appBar: AppBar(title: const Text('Denetim Kayıtları')),
        body: const EmptyStateView(
          icon: Icons.lock_outline_rounded,
          title: 'Yetkisiz Erişim',
          description:
              'Denetim kayıtlarını yalnızca alan sahibi (owner) veya sistem yöneticisi (admin) görüntüleyebilir.',
        ),
      );
    }

    final rolesAsync = isGlobalAdmin ? ref.watch(rolesListProvider) : null;
    final householdsAsync =
        isGlobalAdmin ? ref.watch(allHouseholdsSummaryProvider) : null;
    final userHouseholds = isGlobalAdmin
        ? const <HouseholdModel>[]
        : (ref.watch(userHouseholdsProvider).value ?? const <HouseholdModel>[]);
    final memberUsersMap =
        ref.watch(activeHouseholdMembersUsersProvider).value ??
        const <String, UserModel>{};

    final householdNames = <String, String>{
      for (final h in userHouseholds)
        if (h.name.trim().isNotEmpty) h.id: h.name.trim(),
      if (householdsAsync?.value != null)
        for (final item in householdsAsync!.value!)
          if (item.household.name.trim().isNotEmpty)
            item.household.id: item.household.name.trim(),
    };

    final usersById = <String, UserModel>{
      if (profile != null) profile.uid: profile,
      ...memberUsersMap,
    };

    final idsToResolve = <String>{
      if (auditAsync.value != null)
        for (final log in auditAsync.value!) ...<String>[
          if (log.actorId.trim().isNotEmpty &&
              !usersById.containsKey(log.actorId))
            log.actorId.trim(),
          if (log.entityId.trim().isNotEmpty &&
              !usersById.containsKey(log.entityId.trim()) &&
              !householdNames.containsKey(log.entityId.trim()))
            log.entityId.trim(),
          for (final m in _longIdRegex.allMatches(log.summary))
            if (!usersById.containsKey(m.group(0)!) &&
                !householdNames.containsKey(m.group(0)!))
              m.group(0)!,
        ],
      if (householdsAsync?.value != null)
        for (final item in householdsAsync!.value!)
          if (item.household.ownerId.trim().isNotEmpty &&
              !usersById.containsKey(item.household.ownerId))
            item.household.ownerId.trim(),
    }.toList()
      ..sort();

    final resolvedUsers =
        ref.watch(_adminResolvedUsersProvider(idsToResolve.join(','))).value ??
        const <String, UserModel>{};
    usersById.addAll(resolvedUsers);

    final userEmails = <String, String>{
      for (final entry in usersById.entries)
        entry.key: _userEmailLabel(entry.value),
    };

    final auditLogsTab = _AuditLogsTab(
      auditAsync: auditAsync,
      actionFilter: actionFilter,
      userEmails: userEmails,
      householdNames: householdNames,
      onFilterSelected: (val) =>
          ref.read(auditActionFilterProvider.notifier).setFilter(val),
    );

    if (!isGlobalAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Denetim Kayıtları')),
        body: auditLogsTab,
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sistem & Rol Yönetimi'),
          bottom: const TabBar(
            labelPadding: EdgeInsets.symmetric(horizontal: 10),
            tabs: <Tab>[
              Tab(text: 'Kayıtlar'),
              Tab(text: 'Rol Kataloğu'),
              Tab(text: 'Alanlar'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            auditLogsTab,
            _RolesTab(
              rolesAsync: rolesAsync!,
              onEditRole: (role) => _showEditRoleDialog(context, ref, role),
              onManageGlobalAdmin: () => _showGlobalRoleDialog(context, ref),
              onSeedRoles: () async {
                try {
                  await ref.read(roleAdminRepositoryProvider).seedDefaultRoles();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Varsayılan 4 rol güncellendi.'),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    final msg = e is AppException ? e.message : e.toString();
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(msg)));
                  }
                }
              },
            ),
            _HouseholdsSummaryTab(
              householdsAsync: householdsAsync!,
              usersById: usersById,
              onRefresh: () => ref.invalidate(allHouseholdsSummaryProvider),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuditLogsTab extends StatelessWidget {
  const _AuditLogsTab({
    required this.auditAsync,
    required this.actionFilter,
    required this.userEmails,
    required this.householdNames,
    required this.onFilterSelected,
  });

  final AsyncValue<List<AuditLogModel>> auditAsync;
  final String? actionFilter;
  final Map<String, String> userEmails;
  final Map<String, String> householdNames;
  final ValueChanged<String?> onFilterSelected;

  static final RegExp _longIdRegex = RegExp(
    r'(?<![A-Za-z0-9_@.-])[A-Za-z0-9_-]{20,}(?![A-Za-z0-9_@.-])',
  );

  String _formatAuditText(AuditLogModel log) {
    var text = log.summary;
    if (log.householdId.isNotEmpty) {
      text = text.replaceAll(
        log.householdId,
        householdNames[log.householdId] ?? 'Çalışma Alanı',
      );
    }
    if (log.actorId.isNotEmpty) {
      text = text.replaceAll(
        log.actorId,
        userEmails[log.actorId] ?? 'Kullanıcı',
      );
    }
    if (log.entityId.isNotEmpty) {
      final tid = log.entityId;
      final fallback = (log.entityType == 'household')
          ? 'Çalışma Alanı'
          : 'Kullanıcı';
      final replacement = householdNames[tid] ?? userEmails[tid] ?? fallback;
      text = text.replaceAll(tid, replacement);
    }
    return text.replaceAllMapped(_longIdRegex, (match) {
      final token = match.group(0)!;
      if (householdNames.containsKey(token)) return householdNames[token]!;
      if (userEmails.containsKey(token)) return userEmails[token]!;
      return log.entityType == 'household' ? 'Çalışma Alanı' : 'Kullanıcı';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: <Widget>[
              FilterChip(
                label: const Text('Tümü'),
                selected: actionFilter == null,
                onSelected: (_) => onFilterSelected(null),
              ),
              const SizedBox(width: 8),
              for (final action in AuditAction.values) ...<Widget>[
                FilterChip(
                  label: Text(action.value),
                  selected: actionFilter == action.value,
                  onSelected: (_) => onFilterSelected(
                    actionFilter == action.value ? null : action.value,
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
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final log = logs[index];
                  final householdLabel =
                      householdNames[log.householdId] ?? 'Çalışma Alanı';
                  final actorLabel = userEmails[log.actorId] ?? 'Sistem';
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _formatAuditText(log),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Yapan: $actorLabel',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Alan: $householdLabel • İşlem: ${log.action.value} • ${FinanceUiHelpers.formatDateTime(log.createdAt)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RolesTab extends StatelessWidget {
  const _RolesTab({
    required this.rolesAsync,
    required this.onEditRole,
    required this.onManageGlobalAdmin,
    required this.onSeedRoles,
  });

  final AsyncValue<List<RoleModel>> rolesAsync;
  final ValueChanged<RoleModel> onEditRole;
  final VoidCallback onManageGlobalAdmin;
  final VoidCallback onSeedRoles;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onSeedRoles,
        icon: const Icon(Icons.admin_panel_settings_outlined),
        label: const Text('Varsayılanları Yükle'),
      ),
      body: rolesAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (roles) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: <Widget>[
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.info_outline_rounded),
                  ),
                  title: const Text('Rol Tanımları & Metadata Kataloğu'),
                  subtitle: const Text(
                    'Uygulamada sabit 4 rol (admin, owner, member, viewer) bulunur. Bu katalog uygulama içi arayüz politikasını ve rol açıklamalarını yönetir; backend sınırları firestore.rules tarafından korunur.',
                  ),
                  isThreeLine: true,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.manage_accounts_outlined),
                  ),
                  title: const Text('Global Sistem Yöneticisi (admin) Yönetimi'),
                  subtitle: const Text(
                    'E-posta ile kayıtlı kullanıcının globalRole yetkisini (admin / user) güncelleyin.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onManageGlobalAdmin,
                ),
              ),
              const SizedBox(height: 12),
              if (roles.isEmpty)
                const EmptyStateView(
                  icon: Icons.badge_outlined,
                  title: 'Rol Tanımı Yok',
                  description:
                      'Varsayılan 4 rolü (admin, owner, member, viewer) yükleyebilirsiniz.',
                )
              else
                for (final role in roles) ...<Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  '${role.name} (${role.id})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Chip(label: Text('P:${role.priority}')),
                              IconButton(
                                tooltip: 'Rolü Düzenle',
                                onPressed: () => onEditRole(role),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            role.description,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'İzinler: ${role.permissions.join(', ')}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              const Padding(padding: EdgeInsets.only(bottom: 88)),
            ],
          );
        },
      ),
    );
  }
}

class _HouseholdsSummaryTab extends StatelessWidget {
  const _HouseholdsSummaryTab({
    required this.householdsAsync,
    required this.usersById,
    required this.onRefresh,
  });

  final AsyncValue<List<AdminHouseholdSummary>> householdsAsync;
  final Map<String, UserModel> usersById;
  final VoidCallback onRefresh;

  String _ownerLabel(UserModel? user) {
    if (user == null) return 'Kullanıcı';
    final name = user.displayName.trim();
    final email = user.email.trim();
    if (name.isNotEmpty && email.isNotEmpty && name != email) {
      return '$name ($email)';
    }
    if (email.isNotEmpty) return email;
    if (name.isNotEmpty) return name;
    return 'Kullanıcı';
  }

  @override
  Widget build(BuildContext context) {
    return householdsAsync.when(
      loading: () => const LoadingView(message: 'Çalışma alanları yükleniyor...'),
      error: (e, _) => ErrorView(
        message: 'Çalışma alanları yüklenemedi: $e',
        onRetry: onRefresh,
      ),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyStateView(
            icon: Icons.workspaces_outline,
            title: 'Çalışma Alanı Bulunamadı',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => onRefresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, index) {
              final item = items[index];
              final h = item.household;
              final ownerLabel = _ownerLabel(usersById[h.ownerId]);
              final typeLabel =
                  h.type == HouseholdType.shared ? 'Ortak' : 'Bireysel';
              final colorScheme = Theme.of(context).colorScheme;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          CircleAvatar(
                            child: Icon(
                              h.type == HouseholdType.shared
                                  ? Icons.groups_outlined
                                  : Icons.person_outline,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              h.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(h.isArchived ? 'Arşivli' : 'Aktif'),
                            backgroundColor: h.isArchived
                                ? colorScheme.surfaceContainerHighest
                                : colorScheme.primaryContainer,
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sahibi: $ownerLabel',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$typeLabel • Üye: ${item.memberCount} • Para Birimi: ${h.currency}'
                        '${h.approvalThresholdMinor != null ? ' • Eşik: ${MoneyUtils.formatMinor(h.approvalThresholdMinor!)}' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
