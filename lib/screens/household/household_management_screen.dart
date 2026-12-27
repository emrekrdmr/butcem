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
import '../../widgets/confirm_delete_dialog.dart';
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
    var isSaving = false;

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
                                .read(householdRepositoryProvider)
                                .createHousehold(
                                  name: nameCtrl.text,
                                  type: type,
                                  ownerId: user.uid,
                                );
                            ref.invalidate(userHouseholdsProvider);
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
    var isSaving = false;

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
                      items: const <HouseholdRole>[
                        HouseholdRole.member,
                        HouseholdRole.viewer,
                      ]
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
                                .read(householdRepositoryProvider)
                                .addMemberByEmailOrUid(
                                  householdId: householdId,
                                  emailOrUid: inputCtrl.text,
                                  role: role,
                                  invitedBy: user.uid,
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
                  child: const Text('Ekle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showThresholdDialog(
    BuildContext context,
    WidgetRef ref,
    HouseholdModel household,
  ) async {
    final ctrl = TextEditingController(
      text: household.approvalThresholdMinor != null
          ? '${household.approvalThresholdMinor! ~/ 100},${(household.approvalThresholdMinor! % 100).toString().padLeft(2, '0')}'
          : '',
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Harcama Onay Eşiği'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text(
              'Üyelerin (member) bu tutarın üzerindeki giderleri doğrudan işlemek yerine onay talebi olarak gönderir. Boş bırakırsanız eşik kapatılır.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Eşik Tutarı (₺)',
                hintText: 'Örn. 5000,00',
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () async {
              final user = ref.read(authStateProvider).value;
              if (user == null) return;
              final raw = ctrl.text.trim();
              final threshold =
                  raw.isEmpty ? null : MoneyUtils.parseToPositiveMinor(raw);
              if (raw.isNotEmpty && threshold == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Lütfen 0'dan büyük geçerli bir tutar girin."),
                  ),
                );
                return;
              }
              try {
                await ref
                    .read(householdRepositoryProvider)
                    .updateApprovalThreshold(
                      household: household,
                      thresholdMinor: threshold,
                      actorId: user.uid,
                    );
                ref.invalidate(userHouseholdsProvider);
                if (ctx.mounted) Navigator.of(ctx).pop();
              } catch (e) {
                if (context.mounted) {
                  final msg = e is AppException ? e.message : e.toString();
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(msg)));
                }
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmArchiveHousehold(
    BuildContext context,
    WidgetRef ref,
    HouseholdModel household,
    String actorId,
  ) async {
    final confirmed = await showDeleteConfirmDialog(
      context,
      title: 'Çalışma Alanını Arşivle',
      message:
          '"${household.name}" çalışma alanı arşivlendiğinde salt okunur hale gelir; yeni işlem, fatura, hedef veya üye eklenemez.',
      confirmLabel: 'Arşivle',
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(householdRepositoryProvider).archiveHousehold(
            householdId: household.id,
            actorId: actorId,
          );
      ref.invalidate(userHouseholdsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Çalışma alanı arşivlendi.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        final msg = e is AppException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  Future<void> _confirmLeaveHousehold(
    BuildContext context,
    WidgetRef ref,
    HouseholdMemberModel member,
    String userId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Çalışma Alanından Ayrıl'),
        content: const Text(
          'Bu ortak bütçe çalışma alanından ayrılmak istediğinize emin misiniz?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ayrıl'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(householdRepositoryProvider).leaveHousehold(
            member: member,
            userId: userId,
          );
      ref.invalidate(userHouseholdsProvider);
    } catch (e) {
      if (context.mounted) {
        final msg = e is AppException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final householdsAsync = ref.watch(userHouseholdsProvider);
    final membersAsync = ref.watch(activeHouseholdMembersProvider);
    final memberUsers =
        ref.watch(activeHouseholdMembersUsersProvider).value ??
            const <String, UserModel>{};
    final activeHouseholdId = ref.watch(activeHouseholdIdProvider);
    final activeHousehold = ref.watch(activeHouseholdProvider);
    final currentUser = ref.watch(authStateProvider).value;
    final canManage = ref.watch(canManageStructureProvider);
    final isOwnerRole = ref.watch(activeMembershipRoleProvider) == HouseholdRole.owner;
    final isArchived = activeHousehold?.isArchived ?? false;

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
          if (isArchived) ...<Widget>[
            Card(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.archive_outlined),
                title: Text('Arşivlenmiş Çalışma Alanı'),
                subtitle: Text(
                  'Bu çalışma alanı salt okunurdur; yeni işlem, fatura, hedef veya üye eklenemez.',
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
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
                        '${h.type == HouseholdType.shared ? 'Ortak / Aile Bütçesi' : 'Bireysel Bütçe'}'
                        '${h.isArchived ? ' • Arşivli' : ''}'
                        '${h.approvalThresholdMinor != null ? ' • Onay Eşiği: ${MoneyUtils.formatMinor(h.approvalThresholdMinor!)}' : ''}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (isSelected && canManage && !h.isArchived)
                            IconButton(
                              tooltip: 'Onay Eşiğini Düzenle',
                              onPressed: () =>
                                  _showThresholdDialog(context, ref, h),
                              icon: const Icon(Icons.tune_rounded),
                            ),
                          if (isSelected &&
                              isOwnerRole &&
                              !h.isArchived &&
                              currentUser != null)
                            IconButton(
                              tooltip: 'Çalışma Alanını Arşivle',
                              onPressed: () => _confirmArchiveHousehold(
                                context,
                                ref,
                                h,
                                currentUser.uid,
                              ),
                              icon: const Icon(Icons.archive_outlined),
                            ),
                          isSelected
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
                        ],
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
                  final memberUser = memberUsers[m.userId];
                  final shortUid = m.userId.length > 8
                      ? '${m.userId.substring(0, 8)}...'
                      : m.userId;
                  final displayName =
                      (memberUser?.displayName.trim().isNotEmpty ?? false)
                          ? memberUser!.displayName.trim()
                          : ((memberUser?.email.trim().isNotEmpty ?? false)
                              ? memberUser!.email.trim()
                              : shortUid);
                  final email = memberUser?.email.trim() ?? '';
                  final roleLabel = FinanceUiHelpers.roleLabel(m.role);
                  final subtitleText =
                      email.isNotEmpty && email != displayName
                          ? '$roleLabel • $email'
                          : roleLabel;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const CircleAvatar(
                                child: Icon(Icons.person_outline),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      isSelf
                                          ? '$displayName (Siz)'
                                          : displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitleText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (canManage && m.role == HouseholdRole.owner)
                                const Chip(label: Text('Alan Sahibi'))
                              else if (!canManage &&
                                  isSelf &&
                                  m.role != HouseholdRole.owner &&
                                  currentUser != null)
                                TextButton.icon(
                                  onPressed: () => _confirmLeaveHousehold(
                                    context,
                                    ref,
                                    m,
                                    currentUser.uid,
                                  ),
                                  icon: const Icon(Icons.exit_to_app_rounded),
                                  label: const Text('Ayrıl'),
                                ),
                            ],
                          ),
                          if (canManage &&
                              m.role != HouseholdRole.owner) ...<Widget>[
                            const SizedBox(height: 8),
                            const Divider(height: 1),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                DropdownButton<HouseholdRole>(
                                  isDense: true,
                                  value: (m.role == HouseholdRole.member ||
                                          m.role == HouseholdRole.viewer)
                                      ? m.role
                                      : null,
                                  underline: const SizedBox.shrink(),
                                  items: const <HouseholdRole>[
                                    HouseholdRole.member,
                                    HouseholdRole.viewer,
                                  ]
                                      .map(
                                        (r) => DropdownMenuItem<HouseholdRole>(
                                          value: r,
                                          child: Text(
                                            FinanceUiHelpers.roleLabel(r),
                                          ),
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
                                        : () async {
                                            final confirmed =
                                                await showDeleteConfirmDialog(
                                              context,
                                              title: 'Üyeyi Çıkar',
                                              message:
                                                  '$displayName kullanıcısını çalışma alanından çıkarmak istediğinize emin misiniz?',
                                              confirmLabel: 'Çıkar',
                                            );
                                            if (!confirmed ||
                                                !context.mounted) {
                                              return;
                                            }
                                            await ref
                                                .read(
                                                    householdRepositoryProvider)
                                                .removeMember(
                                                  member: m,
                                                  actorId: currentUser.uid,
                                                );
                                          },
                                    icon: const Icon(
                                      Icons.person_remove_outlined,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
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
