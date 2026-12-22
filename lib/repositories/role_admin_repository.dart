import '../core/constants/app_constants.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `roles` ve `audit_logs` koleksiyonları için okuma ve admin rol seed işlemleri.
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
  Future<void> seedDefaultRoles() async {
    const defaults = <RoleModel>[
      RoleModel(
        id: AppRoles.admin,
        name: 'Sistem Yöneticisi',
        description: 'Tüm alanları, rolleri ve denetim kayıtlarını yönetir.',
        permissions: <String>[
          'roles.manage',
          'audit.read_all',
          'household.manage',
          'finance.full',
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
          'members.manage',
          'approvals.decide',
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
}
