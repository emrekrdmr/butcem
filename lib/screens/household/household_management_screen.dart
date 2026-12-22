import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class HouseholdManagementScreen extends ConsumerWidget {
  const HouseholdManagementScreen({super.key});

  Future<void> _showCreateHouseholdDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    var type = HouseholdType.shared;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Yeni Bütçe Çalışma Alanı'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextFormField(
                      controller: nameCtrl,
                      validator: (v) => Validators.requiredText(
                        v,
                        minLength: 2,
                        fieldName: 'Alan Adı',
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Alan Adı (Örn. Aile Bütçesi)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<HouseholdType>(
                      value: type,
                      decoration: const InputDecoration(labelText: 'Tür'),
                      items: const <DropdownMenuItem<HouseholdType>>[
                        DropdownMenuItem<HouseholdType>(
                          value: HouseholdType.shared,
                          child: Text('Ortak / Aile Bütçesi'),
                        ),
                        DropdownMenuItem<HouseholdType>(
                          value: HouseholdType.personal,
                          child: Text('Bireysel Bütçe'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => type = val);
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Vazgeç'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final user = ref.read(authStateProvider).value;
                    if (user == null) return;
                    try {
                      await ref
                          .read(householdRepositoryProvider)
                          .createHousehold(
                            name: nameCtrl.text,
                            type: type,
                            ownerId: user.uid,
                          );
                      ref.invalidate(userHouseholdsProvider);
                      if (ctx.mounted) Navigator.of(ctx).pop();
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
                  child: const Text('Oluştur'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showAddMemberDialog(
    BuildContext context,
    WidgetRef ref,
    String householdId,
  ) async {
    final formKey = GlobalKey<FormState>();
    final inputCtrl = TextEditingController();
    var role = HouseholdRole.member;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Üye Ekle'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextFormField(
                      controller: inputCtrl,
                      validator: (v) => Validators.requiredText(
                        v,
                        minLength: 3,
                        fieldName: 'E-posta veya Kullanıcı ID',
                      ),
                      decoration: const InputDecoration(
                        labelText: 'E-posta veya Kullanıcı ID',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<HouseholdRole>(
                      value: role,
                      decoration: const InputDecoration(labelText: 'Rol'),
                      items: HouseholdRole.values
                          .map(
                            (r) => DropdownMenuItem<HouseholdRole>(
                              value: r,
                              child: Text(FinanceUiHelpers.roleLabel(r)),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => role = val);
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Vazgeç'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final user = ref.read(authStateProvider).value;
                    if (user == null) return;
                    try {
                      await ref
                          .read(householdRepositoryProvider)
                          .addMemberByEmailOrUid(
                            householdId: householdId,
                            emailOrUid: inputCtrl.text,
                            role: role,
                            invitedBy: user.uid,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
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
                  child: const Text('Ekle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final householdsAsync = ref.watch(userHouseholdsProvider);
    final membersAsync = ref.watch(activeHouseholdMembersProvider);
    final activeHouseholdId = ref.watch(activeHouseholdIdProvider);
    final currentUser = ref.watch(authStateProvider).value;
    final canManage = ref.watch(canManageStructureProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bütçe Alanı & Üyeler'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Yeni Çalışma Alanı',
            onPressed: () => _showCreateHouseholdDialog(context, ref),
            icon: const Icon(Icons.add_business_outlined),
          ),
        ],
      ),
      floatingActionButton: (canManage && activeHouseholdId != null)
          ? FloatingActionButton.extended(
              onPressed: () =>
                  _showAddMemberDialog(context, ref, activeHouseholdId),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Üye Ekle'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: <Widget>[
          Text(
            'Çalışma Alanlarım',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          householdsAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(message: e.toString()),
            data: (households) {
              if (households.isEmpty) {
                return const EmptyStateView(
                  title: 'Çalışma Alanı Yok',
                  description: 'Sağ üstten yeni bir çalışma alanı oluşturabilirsiniz.',
                );
              }
              return Column(
                children: households.map((h) {
                  final isSelected = h.id == activeHouseholdId;
                  return Card(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    child: ListTile(
                      leading: Icon(
                        h.type == HouseholdType.shared
                            ? Icons.groups_outlined
                            : Icons.person_outline,
                      ),
                      title: Text(h.name),
                      subtitle: Text(
                        h.type == HouseholdType.shared
                            ? 'Ortak / Aile Bütçesi'
                            : 'Bireysel Bütçe',
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle_rounded)
                          : TextButton(
                              onPressed: currentUser == null
                                  ? null
                                  : () => ref
                                      .read(householdRepositoryProvider)
                                      .setActiveHousehold(
                                        userId: currentUser.uid,
                                        householdId: h.id,
                                      ),
                              child: const Text('Seç'),
                            ),
                    ),
                  );
                }).toList(growable: false),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            'Aktif Alan Üyeleri',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          membersAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(message: e.toString()),
            data: (members) {
              if (members.isEmpty) {
                return const EmptyStateView(title: 'Üye Bulunamadı');
              }
              return Column(
                children: members.map((m) {
                  final isSelf = m.userId == currentUser?.uid;
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(isSelf ? '${m.userId} (Siz)' : m.userId),
                      subtitle: Text(FinanceUiHelpers.roleLabel(m.role)),
                      trailing: canManage
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                DropdownButton<HouseholdRole>(
                                  value: m.role,
                                  underline: const SizedBox.shrink(),
                                  items: HouseholdRole.values
                                      .map(
                                        (r) => DropdownMenuItem<HouseholdRole>(
                                          value: r,
                                          child: Text(r.value),
                                        ),
                                      )
                                      .toList(growable: false),
                                  onChanged: (newRole) async {
                                    if (newRole == null ||
                                        newRole == m.role ||
                                        currentUser == null) {
                                      return;
                                    }
                                    await ref
                                        .read(householdRepositoryProvider)
                                        .updateMemberRole(
                                          member: m,
                                          newRole: newRole,
                                          actorId: currentUser.uid,
                                        );
                                  },
                                ),
                                if (!isSelf)
                                  IconButton(
                                    tooltip: 'Üyeyi Çıkar',
                                    onPressed: currentUser == null
                                        ? null
                                        : () => ref
                                            .read(householdRepositoryProvider)
                                            .removeMember(
                                              member: m,
                                              actorId: currentUser.uid,
                                            ),
                                    icon: const Icon(
                                      Icons.person_remove_outlined,
                                    ),
                                  ),
                              ],
                            )
                          : null,
                    ),
                  );
                }).toList(growable: false),
              );
            },
          ),
        ],
      ),
    );
  }
}
