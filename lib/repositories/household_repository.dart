import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/firestore_converters.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `households` ve `household_members` yönetimi.
class HouseholdRepository {
  HouseholdRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Future<List<HouseholdModel>> fetchHouseholdsByIds(
    List<String> householdIds,
  ) async {
    if (householdIds.isEmpty) return const <HouseholdModel>[];

    final results = <HouseholdModel>[];
    for (final id in householdIds) {
      final snap =
          await _firestoreService.doc(FirestoreCollections.households, id).get();
      if (snap.exists && snap.data() != null) {
        results.add(HouseholdModel.fromMap(snap.data()!, snap.id));
      }
    }
    return results;
  }

  /// Verilen `userId` listesi için `users/{uid}` dokümanlarından profil
  /// bilgilerini (`displayName`, `email`) getirir.
  Future<Map<String, UserModel>> fetchUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return const <String, UserModel>{};
    final uniqueIds = userIds.where((id) => id.trim().isNotEmpty).toSet();
    final map = <String, UserModel>{};
    for (final uid in uniqueIds) {
      try {
        final snap =
            await _firestoreService.doc(FirestoreCollections.users, uid).get();
        if (snap.exists && snap.data() != null) {
          map[uid] = UserModel.fromMap(snap.data()!, snap.id);
        }
      } catch (_) {
        // Profil okunamazsa UI kısa UID fallback'i kullanır
      }
    }
    return Map<String, UserModel>.unmodifiable(map);
  }

  Stream<List<HouseholdMemberModel>> watchHouseholdMembers(
    String householdId,
  ) {
    return _firestoreService
        .collection(FirestoreCollections.householdMembers)
        .where('householdId', isEqualTo: householdId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => HouseholdMemberModel.fromMap(doc.data(), doc.id))
          .where((m) => m.status != MembershipStatus.removed)
          .toList(growable: false);
    });
  }

  Future<String> createHousehold({
    required String name,
    required HouseholdType type,
    required String ownerId,
    String currency = AppConstants.defaultCurrency,
  }) async {
    final now = DateTime.now();
    final householdRef =
        _firestoreService.collection(FirestoreCollections.households).doc();
    final memberDocId =
        HouseholdMemberModel.buildDocId(householdRef.id, ownerId);
    final memberRef = _firestoreService.doc(
      FirestoreCollections.householdMembers,
      memberDocId,
    );
    final userRef = _firestoreService.doc(FirestoreCollections.users, ownerId);
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final household = HouseholdModel(
      id: householdRef.id,
      name: name.trim(),
      type: type,
      currency: currency,
      ownerId: ownerId,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );

    final member = HouseholdMemberModel(
      id: memberDocId,
      householdId: householdRef.id,
      userId: ownerId,
      role: HouseholdRole.owner,
      status: MembershipStatus.active,
      joinedAt: now,
    );

    final audit = AuditLogModel(
      id: auditRef.id,
      householdId: householdRef.id,
      actorId: ownerId,
      action: AuditAction.create,
      entityType: FirestoreCollections.households,
      entityId: householdRef.id,
      summary: 'Yeni çalışma alanı oluşturuldu: ${household.name}',
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(householdRef, household.toMap())
      ..set(memberRef, member.toMap())
      ..update(userRef, <String, dynamic>{'activeHouseholdId': householdRef.id})
      ..set(auditRef, audit.toMap());

    await _firestoreService.commitBatch(batch);
    return householdRef.id;
  }

  Future<void> setActiveHousehold({
    required String userId,
    required String householdId,
  }) async {
    await _firestoreService
        .doc(FirestoreCollections.users, userId)
        .update(<String, dynamic>{'activeHouseholdId': householdId});
  }

  /// E-posta veya kullanıcı ID'si ile mevcut kullanıcıyı bulup çalışma alanına ekler.
  Future<void> addMemberByEmailOrUid({
    required String householdId,
    required String emailOrUid,
    required HouseholdRole role,
    required String invitedBy,
  }) async {
    final trimmed = emailOrUid.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Lütfen e-posta veya kullanıcı ID girin.');
    }

    String? targetUid;
    if (trimmed.contains('@')) {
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
          'Bu e-posta adresiyle kayıtlı bir kullanıcı bulunamadı. Kullanıcının önce uygulamaya kayıt olması gerekir.',
        );
      }
      targetUid = query.docs.first.id;
    } else {
      final snap = await _firestoreService
          .doc(FirestoreCollections.users, trimmed)
          .get();
      if (!snap.exists) {
        throw const NotFoundException(
          'Bu kullanıcı ID ile kayıtlı kullanıcı bulunamadı.',
        );
      }
      targetUid = snap.id;
    }

    final memberDocId = HouseholdMemberModel.buildDocId(householdId, targetUid);
    final memberRef = _firestoreService.doc(
      FirestoreCollections.householdMembers,
      memberDocId,
    );
    final existing = await memberRef.get();
    if (existing.exists &&
        existing.data()?['status'] == MembershipStatus.active.value) {
      throw const ValidationException(
        'Bu kullanıcı zaten bu çalışma alanının üyesi.',
      );
    }

    final now = DateTime.now();
    final member = HouseholdMemberModel(
      id: memberDocId,
      householdId: householdId,
      userId: targetUid,
      role: role,
      status: MembershipStatus.active,
      invitedBy: invitedBy,
      joinedAt: now,
    );

    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();
    final audit = AuditLogModel(
      id: auditRef.id,
      householdId: householdId,
      actorId: invitedBy,
      action: AuditAction.create,
      entityType: FirestoreCollections.householdMembers,
      entityId: memberDocId,
      summary: 'Çalışma alanına yeni üye eklendi ($targetUid - ${role.value})',
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(memberRef, member.toMap())
      ..set(auditRef, audit.toMap());

    await _firestoreService.commitBatch(batch);
  }

  Future<void> updateMemberRole({
    required HouseholdMemberModel member,
    required HouseholdRole newRole,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final memberRef = _firestoreService.doc(
      FirestoreCollections.householdMembers,
      member.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..update(memberRef, <String, dynamic>{'role': newRole.value})
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: member.householdId,
          actorId: actorId,
          action: AuditAction.roleChange,
          entityType: FirestoreCollections.householdMembers,
          entityId: member.id,
          summary:
              'Üye rolü güncellendi (${member.userId}: ${member.role.value} -> ${newRole.value})',
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }

  Future<void> removeMember({
    required HouseholdMemberModel member,
    required String actorId,
  }) async {
    if (member.role == HouseholdRole.owner && member.userId == actorId) {
      throw const ValidationException(
        'Çalışma alanı sahibi kendi üyeliğini doğrudan silemez.',
      );
    }

    final now = DateTime.now();
    final memberRef = _firestoreService.doc(
      FirestoreCollections.householdMembers,
      member.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..delete(memberRef)
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: member.householdId,
          actorId: actorId,
          action: AuditAction.delete,
          entityType: FirestoreCollections.householdMembers,
          entityId: member.id,
          summary: 'Üye çalışma alanından çıkarıldı: ${member.userId}',
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }

  /// Çoklu hane ayrılma sonrasında kullanıcının yeni `activeHouseholdId`
  /// değerini belirler: yalnızca ayrılınan hane aktif ise diğer aktif bir
  /// üyeliğe geçer (yoksa `null`); başka bir hanede çalışılıyorsa dokunmaz.
  static String? resolveActiveHouseholdAfterLeave({
    required String? currentActiveHouseholdId,
    required String leavingHouseholdId,
    required Iterable<String> remainingActiveHouseholdIds,
  }) {
    if (currentActiveHouseholdId != leavingHouseholdId) {
      return currentActiveHouseholdId;
    }
    for (final id in remainingActiveHouseholdIds) {
      if (id.isNotEmpty && id != leavingHouseholdId) {
        return id;
      }
    }
    return null;
  }

  /// `member` veya `viewer` rolündeki kullanıcının kendi isteğiyle ortak
  /// çalışma alanından ayrılmasını sağlar.
  Future<void> leaveHousehold({
    required HouseholdMemberModel member,
    required String userId,
  }) async {
    if (member.userId != userId) {
      throw const PermissionException('Yalnızca kendi üyeliğinizden ayrılabilirsiniz.');
    }
    if (member.role == HouseholdRole.owner) {
      throw const ValidationException(
        'Çalışma alanı sahibi alandan doğrudan ayrılamaz.',
      );
    }

    final now = DateTime.now();
    final memberRef = _firestoreService.doc(
      FirestoreCollections.householdMembers,
      member.id,
    );
    final userRef = _firestoreService.doc(FirestoreCollections.users, userId);
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final userSnap = await userRef.get();
    final currentActiveId = FirestoreConverters.parseNullableString(
      userSnap.data()?['activeHouseholdId'],
    );
    final membershipsSnap = await _firestoreService
        .collection(FirestoreCollections.householdMembers)
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: MembershipStatus.active.value)
        .get();
    final remainingIds = membershipsSnap.docs
        .map((d) => FirestoreConverters.parseString(d.data()['householdId']))
        .where((id) => id != member.householdId)
        .toList(growable: false);
    final nextActiveId = resolveActiveHouseholdAfterLeave(
      currentActiveHouseholdId: currentActiveId,
      leavingHouseholdId: member.householdId,
      remainingActiveHouseholdIds: remainingIds,
    );

    final batch = _firestoreService.batch()
      ..delete(memberRef);
    if (currentActiveId == member.householdId) {
      batch.update(userRef, <String, dynamic>{'activeHouseholdId': nextActiveId});
    }
    batch.set(
      auditRef,
      AuditLogModel(
        id: auditRef.id,
        householdId: member.householdId,
        actorId: userId,
        action: AuditAction.delete,
        entityType: FirestoreCollections.householdMembers,
        entityId: member.id,
        summary: 'Üye çalışma alanından kendi isteğiyle ayrıldı: $userId',
        createdAt: now,
      ).toMap(),
    );

    await _firestoreService.commitBatch(batch);
  }

  /// Çalışma alanını salt okunur olarak arşivler (`isArchived: true`) ve
  /// `audit_logs` kaydı oluşturur.
  Future<void> archiveHousehold({
    required String householdId,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final ref = _firestoreService.doc(
      FirestoreCollections.households,
      householdId,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..update(ref, <String, dynamic>{
        'isArchived': true,
        'updatedAt': FirestoreConverters.toTimestamp(now),
      })
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: householdId,
          actorId: actorId,
          action: AuditAction.update,
          entityType: FirestoreCollections.households,
          entityId: householdId,
          summary: 'Çalışma alanı arşivlendi.',
          metadata: const <String, dynamic>{'isArchived': true},
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }

  /// Çalışma alanı harcama onay eşiğini (`approvalThresholdMinor`) günceller.
  Future<void> updateApprovalThreshold({
    required HouseholdModel household,
    required int? thresholdMinor,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final ref = _firestoreService.doc(
      FirestoreCollections.households,
      household.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final batch = _firestoreService.batch()
      ..update(ref, <String, dynamic>{
        'approvalThresholdMinor': thresholdMinor,
        'updatedAt': household.copyWith(updatedAt: now).toMap()['updatedAt'],
      })
      ..set(
        auditRef,
        AuditLogModel(
          id: auditRef.id,
          householdId: household.id,
          actorId: actorId,
          action: AuditAction.update,
          entityType: FirestoreCollections.households,
          entityId: household.id,
          summary: thresholdMinor == null
              ? 'Harcama onay eşiği kaldırıldı.'
              : 'Harcama onay eşiği güncellendi.',
          metadata: <String, dynamic>{'approvalThresholdMinor': thresholdMinor},
          createdAt: now,
        ).toMap(),
      );

    await _firestoreService.commitBatch(batch);
  }
}
