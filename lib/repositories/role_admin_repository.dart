import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

class AdminHouseholdSummary {
  const AdminHouseholdSummary({
    required this.household,
    required this.memberCount,
  });

  final HouseholdModel household;
  final int memberCount;
}

/// `roles`, `households` özeti ve `audit_logs` koleksiyonları için yönetim deposu.
class RoleAdminRepository {
  RoleAdminRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Stream<List<RoleModel>> watchRoles() {
    return _firestoreService
        .collection(FirestoreCollections.roles)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => RoleModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.priority.compareTo(a.priority));
      return List<RoleModel>.unmodifiable(list);
    });
  }

  Stream<List<AuditLogModel>> watchAuditLogs({
    required String householdId,
    required bool isGlobalAdmin,
    String? actionFilter,
  }) {
    var query = _firestoreService
        .collection(FirestoreCollections.auditLogs)
        .where('householdId', isEqualTo: householdId);

    if (isGlobalAdmin && householdId == '__all__') {
      return _firestoreService
          .collection(FirestoreCollections.auditLogs)
          .where(
            'entityType',
            whereIn: <String>[
              FirestoreCollections.roles,
              FirestoreCollections.users,
              FirestoreCollections.households,
              FirestoreCollections.householdMembers,
            ],
          )
          .orderBy('createdAt', descending: true)
          .limit(100)
          .snapshots()
          .map((s) => _filterLogs(s.docs, actionFilter));
    }

    return query
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((s) => _filterLogs(s.docs, actionFilter));
  }

  List<AuditLogModel> _filterLogs(
    List<dynamic> docs,
    String? actionFilter,
  ) {
    final list = docs
        .map((d) => AuditLogModel.fromMap(d.data() as Map<String, dynamic>, d.id as String))
        .where((log) =>
            actionFilter == null ||
            actionFilter.isEmpty ||
            log.action.value == actionFilter)
        .toList(growable: false);
    return list;
  }

  /// Sistem yöneticisi (`admin`) tarafından varsayılan 4 rol tanımını
  /// (`admin`, `owner`, `member`, `viewer`) `roles` koleksiyonuna yazar.
  /// Not: `roles.permissions` yalnızca UI/arayüz politikasını yönetir;
  /// backend yetkisi sabit `firestore.rules` kurallarıyla zorlanır.
  Future<void> seedDefaultRoles() async {
    const defaults = <RoleModel>[
      RoleModel(
        id: AppRoles.admin,
        name: 'Sistem Yöneticisi',
        description:
            'Sistem rollerini, kullanıcı global rollerini ve denetim kayıtlarını yönetir; özel finansal kayıtlara erişemez.',
        permissions: <String>[
          'roles.manage',
          'audit.read_all',
          'household.manage',
          'users.manage',
        ],
        priority: 100,
      ),
      RoleModel(
        id: AppRoles.owner,
        name: 'Alan Sahibi',
        description:
            'Çalışma alanı üyelerini, bütçeleri, hesapları ve harcama onaylarını yönetir.',
        permissions: <String>[
          'household.manage',
          'structure.manage',
          'members.manage',
          'approvals.decide',
          'transactions.create',
          'bills.pay',
          'goals.contribute',
          'finance.full',
        ],
        priority: 80,
      ),
      RoleModel(
        id: AppRoles.member,
        name: 'Aktif Üye',
        description:
            'İşlem ekleyebilir, kendi işlemini düzenleyebilir, fatura ödeyip hedefe katkı yapabilir.',
        permissions: <String>[
          'transactions.create',
          'transactions.update_own',
          'bills.pay',
          'goals.contribute',
          'finance.read',
        ],
        priority: 50,
      ),
      RoleModel(
        id: AppRoles.viewer,
        name: 'İzleyici',
        description: 'Tüm verileri salt okunur görüntüler; yazma yetkisi yoktur.',
        permissions: <String>['finance.read'],
        priority: 10,
      ),
    ];

    final batch = _firestoreService.batch();
    for (final role in defaults) {
      batch.set(
        _firestoreService.doc(FirestoreCollections.roles, role.id),
        role.toMap(),
      );
    }
    await _firestoreService.commitBatch(batch);
  }

  /// Sistem yöneticisi (`admin`) tarafından bir rolün adını, açıklamasını ve
  /// izin listesini günceller ve `audit_logs` kaydı yazar.
  Future<void> updateRole(
    RoleModel role, {
    required String actorId,
    String? householdId,
  }) async {
    final now = DateTime.now();
    final roleRef = _firestoreService.doc(FirestoreCollections.roles, role.id);
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..set(roleRef, role.toMap())
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: householdId ?? 'system',
          actorId: actorId,
          action: AuditAction.roleChange,
          entityType: FirestoreCollections.roles,
          entityId: role.id,
          summary: 'Sistem rol tanımı güncellendi: ${role.name} (${role.id})',
          createdAt: now,
        ).toMap(),
      );
    await _firestoreService.commitBatch(batch);
  }

  /// Sistem yöneticisi (`admin`) tarafından e-posta adresine göre kullanıcının
  /// `users.globalRole` alanını (`admin` <-> `user`) günceller.
  Future<void> updateUserGlobalRoleByEmail({
    required String email,
    required GlobalUserRole newRole,
    required String actorUid,
    String? householdId,
  }) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      throw const ValidationException('Lütfen geçerli bir e-posta adresi girin.');
    }

    final normalizedEmail = trimmed.toLowerCase();
    var query = await _firestoreService
        .collection(FirestoreCollections.users)
        .where('email', isEqualTo: normalizedEmail)
        .limit(1)
        .get();
    if (query.docs.isEmpty && trimmed != normalizedEmail) {
      query = await _firestoreService
          .collection(FirestoreCollections.users)
          .where('email', isEqualTo: trimmed)
          .limit(1)
          .get();
    }
    if (query.docs.isEmpty) {
      throw const NotFoundException(
        'Bu e-posta adresiyle kayıtlı bir kullanıcı bulunamadı.',
      );
    }

    final targetDoc = query.docs.first;
    if (targetDoc.id == actorUid && newRole != GlobalUserRole.admin) {
      throw const ValidationException(
        'Kendi sistem yöneticisi (admin) yetkinizi kaldıramazsınız.',
      );
    }

    final now = DateTime.now();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..update(
        _firestoreService.doc(FirestoreCollections.users, targetDoc.id),
        <String, dynamic>{'globalRole': newRole.value},
      )
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: householdId ?? 'system',
          actorId: actorUid,
          action: AuditAction.roleChange,
          entityType: FirestoreCollections.users,
          entityId: targetDoc.id,
          summary:
              'Global rol güncellendi (${targetDoc.id}: ${newRole.value})',
          metadata: <String, dynamic>{'globalRole': newRole.value},
          createdAt: now,
        ).toMap(),
      );
    await _firestoreService.commitBatch(batch);
  }

  /// Sistem yöneticisi (`admin`) için tüm çalışma alanlarının özetini ve
  /// üye sayılarını getirir (özel finansal `transactions` sorgusu yapılmaz).
  Future<List<AdminHouseholdSummary>> fetchAllHouseholdsSummary() async {
    final householdsSnap = await _firestoreService
        .collection(FirestoreCollections.households)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();

    final summaries = <AdminHouseholdSummary>[];
    for (final doc in householdsSnap.docs) {
      final household = HouseholdModel.fromMap(doc.data(), doc.id);
      final membersCountSnap = await _firestoreService
          .collection(FirestoreCollections.householdMembers)
          .where('householdId', isEqualTo: household.id)
          .count()
          .get();

      summaries.add(
        AdminHouseholdSummary(
          household: household,
          memberCount: membersCountSnap.count ?? 0,
        ),
      );
    }
    return List<AdminHouseholdSummary>.unmodifiable(summaries);
  }
}
