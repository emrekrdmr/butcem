import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `categories` koleksiyonu için gerçek zamanlı okuma, CRUD ve varsayılan
/// kategori yükleme işlemleri.
class CategoryRepository {
  CategoryRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Stream<List<CategoryModel>> watchCategories(
    String householdId, {
    bool includeArchived = false,
  }) {
    return _firestoreService
        .collection(FirestoreCollections.categories)
        .where('householdId', isEqualTo: householdId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .where((cat) => includeArchived || !cat.isArchived)
          .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return List<CategoryModel>.unmodifiable(list);
    });
  }

  Future<void> createCategory({
    required String householdId,
    required String name,
    required CategoryType type,
    required String iconName,
    required String colorHex,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final catRef =
        _firestoreService.collection(FirestoreCollections.categories).doc();
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final category = CategoryModel(
      id: catRef.id,
      householdId: householdId,
      name: name.trim(),
      type: type,
      iconName: iconName,
      colorHex: colorHex,
      isDefault: false,
      isArchived: false,
      createdAt: now,
    );

    final auditLog = AuditLogModel(
      id: auditRef.id,
      householdId: householdId,
      actorId: actorId,
      action: AuditAction.create,
      entityType: FirestoreCollections.categories,
      entityId: catRef.id,
      summary: 'Yeni kategori oluşturuldu: ${category.name}',
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(catRef, category.toMap())
      ..set(auditRef, auditLog.toMap());

    await _firestoreService.commitBatch(batch);
  }

  Future<void> updateCategory({
    required CategoryModel category,
    required String actorId,
  }) async {
    final now = DateTime.now();
    final catRef = _firestoreService.doc(
      FirestoreCollections.categories,
      category.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final auditLog = AuditLogModel(
      id: auditRef.id,
      householdId: category.householdId,
      actorId: actorId,
      action: AuditAction.update,
      entityType: FirestoreCollections.categories,
      entityId: category.id,
      summary: 'Kategori güncellendi: ${category.name.trim()}',
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..update(catRef, <String, dynamic>{
        'name': category.name.trim(),
        'type': category.type.value,
        'iconName': category.iconName,
        'colorHex': category.colorHex,
        'isArchived': category.isArchived,
      })
      ..set(auditRef, auditLog.toMap());

    await _firestoreService.commitBatch(batch);
  }

  Future<void> deleteCategory({
    required CategoryModel category,
    required String actorId,
  }) async {
    final linkedTx = await _firestoreService
        .collection(FirestoreCollections.transactions)
        .where('householdId', isEqualTo: category.householdId)
        .where('categoryId', isEqualTo: category.id)
        .limit(1)
        .get();

    final linkedBudgets = await _firestoreService
        .collection(FirestoreCollections.budgets)
        .where('householdId', isEqualTo: category.householdId)
        .where('categoryId', isEqualTo: category.id)
        .limit(1)
        .get();

    if (linkedTx.docs.isNotEmpty || linkedBudgets.docs.isNotEmpty) {
      throw const ValidationException(
        'Bu kategoriye bağlı işlem veya bütçe kayıtları bulunduğu için silinemez. Bunun yerine kategoriyi arşivleyebilirsiniz.',
      );
    }

    final now = DateTime.now();
    final catRef = _firestoreService.doc(
      FirestoreCollections.categories,
      category.id,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final auditLog = AuditLogModel(
      id: auditRef.id,
      householdId: category.householdId,
      actorId: actorId,
      action: AuditAction.delete,
      entityType: FirestoreCollections.categories,
      entityId: category.id,
      summary: 'Kategori silindi: ${category.name}',
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..delete(catRef)
      ..set(auditRef, auditLog.toMap());

    await _firestoreService.commitBatch(batch);
  }

  /// Çalışma alanı için hiç kategori yoksa varsayılan Türkçe gelir/gider
  /// kategorilerini ekler (sahte işlem eklemez).
  Future<bool> seedDefaultCategoriesIfEmpty({
    required String householdId,
    required String actorId,
  }) async {
    final existing = await _firestoreService
        .collection(FirestoreCollections.categories)
        .where('householdId', isEqualTo: householdId)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      return false;
    }

    final now = DateTime.now();
    final defaults = <_DefaultCategorySeed>[
      const _DefaultCategorySeed('Maaş', CategoryType.income, 'payments', '#2E7D32'),
      const _DefaultCategorySeed('Ek Gelir', CategoryType.income, 'trending_up', '#00695C'),
      const _DefaultCategorySeed('Market', CategoryType.expense, 'shopping_cart', '#EF6C00'),
      const _DefaultCategorySeed('Fatura', CategoryType.expense, 'receipt_long', '#C62828'),
      const _DefaultCategorySeed('Ulaşım', CategoryType.expense, 'directions_bus', '#1565C0'),
      const _DefaultCategorySeed('Kira', CategoryType.expense, 'home', '#6A1B9A'),
      const _DefaultCategorySeed('Sağlık', CategoryType.expense, 'medical_services', '#D81B60'),
      const _DefaultCategorySeed('Yemek', CategoryType.expense, 'restaurant', '#F57C00'),
      const _DefaultCategorySeed('Eğlence', CategoryType.expense, 'movie', '#5E35B1'),
      const _DefaultCategorySeed('Diğer', CategoryType.expense, 'category', '#546E7A'),
    ];

    final batch = _firestoreService.batch();
    for (final item in defaults) {
      final ref =
          _firestoreService.collection(FirestoreCollections.categories).doc();
      final model = CategoryModel(
        id: ref.id,
        householdId: householdId,
        name: item.name,
        type: item.type,
        iconName: item.iconName,
        colorHex: item.colorHex,
        isDefault: true,
        isArchived: false,
        createdAt: now,
      );
      batch.set(ref, model.toMap());
    }

    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();
    batch.set(
      auditRef,
      AuditLogModel(
        id: auditRef.id,
        householdId: householdId,
        actorId: actorId,
        action: AuditAction.create,
        entityType: FirestoreCollections.categories,
        entityId: householdId,
        summary: 'Varsayılan Türkçe kategoriler yüklendi (${defaults.length} adet).',
        createdAt: now,
      ).toMap(),
    );

    await _firestoreService.commitBatch(batch);
    return true;
  }
}

class _DefaultCategorySeed {
  const _DefaultCategorySeed(this.name, this.type, this.iconName, this.colorHex);

  final String name;
  final CategoryType type;
  final String iconName;
  final String colorHex;
}
