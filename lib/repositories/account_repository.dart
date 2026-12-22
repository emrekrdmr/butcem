import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `accounts` koleksiyonu için gerçek zamanlı okuma ve CRUD işlemleri.
class AccountRepository {
  AccountRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Stream<List<AccountModel>> watchAccounts(
    String householdId, {
    bool includeArchived = false,
  }) {
    var query = _firestoreService
        .collection(FirestoreCollections.accounts)
        .where('householdId', isEqualTo: householdId);

    if (!includeArchived) {
      query = query.where('isArchived', isEqualTo: false);
    }

    return query.orderBy('name').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => AccountModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  Future<void> createAccount({
    required String householdId,
    required String name,
    required AccountType type,
    required int initialBalanceMinor,
    required String createdBy,
    String currency = AppConstants.defaultCurrency,
  }) async {
    final now = DateTime.now();
    final accountRef =
        _firestoreService.collection(FirestoreCollections.accounts).doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final account = AccountModel(
      id: accountRef.id,
      householdId: householdId,
      name: name.trim(),
      type: type,
      currency: currency,
      balanceMinor: initialBalanceMinor,
      initialBalanceMinor: initialBalanceMinor,
      isArchived: false,
      createdBy: createdBy,
      createdAt: now,
      updatedAt: now,
    );

    final auditLog = AuditLogModel(
      id: auditRef.id,
      householdId: householdId,
      actorId: createdBy,
      action: AuditAction.create,
      entityType: FirestoreCollections.accounts,
      entityId: accountRef.id,
      summary: 'Yeni hesap oluşturuldu: ${account.name}',
      metadata: <String, dynamic>{'initialBalanceMinor': initialBalanceMinor},
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(accountRef, account.toMap())
      ..set(auditRef, auditLog.toMap());

    await _firestoreService.commitBatch(batch);
  }

  Future<void> updateAccount({
    required AccountModel account,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final updated = account.copyWith(
      name: account.name.trim(),
      updatedAt: now,
    );
    final accountRef = _firestoreService.doc(
      FirestoreCollections.accounts,
      account.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final auditLog = AuditLogModel(
      id: auditRef.id,
      householdId: account.householdId,
      actorId: actorId,
      action: AuditAction.update,
      entityType: FirestoreCollections.accounts,
      entityId: account.id,
      summary: 'Hesap güncellendi: ${updated.name}',
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..update(accountRef, <String, dynamic>{
        'name': updated.name,
        'type': updated.type.value,
        'isArchived': updated.isArchived,
        'updatedAt': updated.toMap()['updatedAt'],
      })
      ..set(auditRef, auditLog.toMap());

    await _firestoreService.commitBatch(batch);
  }

  /// Hesaba bağlı işlem varsa silmek yerine hata fırlatarak arşivlemeyi önerir;
  /// bağlı işlem yoksa hesabı siler.
  Future<void> deleteAccount({
    required AccountModel account,
    required String actorId,
  }) async {
    final linkedAsSource = await _firestoreService
        .collection(FirestoreCollections.transactions)
        .where('householdId', isEqualTo: account.householdId)
        .where('accountId', isEqualTo: account.id)
        .limit(1)
        .get();

    final linkedAsTarget = await _firestoreService
        .collection(FirestoreCollections.transactions)
        .where('householdId', isEqualTo: account.householdId)
        .where('toAccountId', isEqualTo: account.id)
        .limit(1)
        .get();

    if (linkedAsSource.docs.isNotEmpty || linkedAsTarget.docs.isNotEmpty) {
      throw const ValidationException(
        'Bu hesaba bağlı işlemler bulunduğu için silinemez. Bunun yerine hesabı arşivleyebilirsiniz.',
      );
    }

    final now = DateTime.now();
    final accountRef = _firestoreService.doc(
      FirestoreCollections.accounts,
      account.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final auditLog = AuditLogModel(
      id: auditRef.id,
      householdId: account.householdId,
      actorId: actorId,
      action: AuditAction.delete,
      entityType: FirestoreCollections.accounts,
      entityId: account.id,
      summary: 'Hesap silindi: ${account.name}',
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..delete(accountRef)
      ..set(auditRef, auditLog.toMap());

    await _firestoreService.commitBatch(batch);
  }
}
