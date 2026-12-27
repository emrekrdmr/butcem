import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Kimlik doğrulama ve ilk kullanıcı/çalışma alanı kurulum repository'si.
class AuthRepository {
  AuthRepository({
    required AuthService authService,
    required FirestoreService firestoreService,
  })  : _authService = authService,
        _firestoreService = firestoreService;

  final AuthService _authService;
  final FirestoreService _firestoreService;

  Stream<User?> authStateChanges() => _authService.authStateChanges();

  User? get currentUser => _authService.currentUser;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Yeni kullanıcı oluşturur ve `WriteBatch` ile atomik olarak ilk profil,
  /// uygulama ayarları, kişisel `household`, `household_members` (`owner`) ve
  /// `audit_logs` dokümanlarını yazar.
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
    String defaultCurrency = AppConstants.defaultCurrency,
  }) async {
    final credential = await _authService.createUserWithEmailAndPassword(
      email: email,
      password: password,
      displayName: displayName,
    );

    final user = credential.user;
    if (user == null) {
      throw const AuthException('Kullanıcı hesabı oluşturulamadı.');
    }

    await _commitInitialSetupBatch(
      uid: user.uid,
      email: email.trim().toLowerCase(),
      displayName: displayName.trim(),
      defaultCurrency: defaultCurrency,
    );
  }

  /// Firebase Auth oturumu açık olmasına rağmen Firestore profil/çalışma alanı
  /// kurulumu eksik kalmış kullanıcılar için kurulumu tamamlar.
  Future<void> ensureUserSetupCompleted() async {
    final user = _authService.currentUser;
    if (user == null) {
      throw const AuthException('Aktif oturum bulunamadı.');
    }

    final existingUser = await _firestoreService
        .doc(FirestoreCollections.users, user.uid)
        .get();
    if (existingUser.exists) return;

    final fallbackName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (user.email?.split('@').first ?? 'Kullanıcı');

    await _commitInitialSetupBatch(
      uid: user.uid,
      email: (user.email ?? '').trim().toLowerCase(),
      displayName: fallbackName,
      defaultCurrency: AppConstants.defaultCurrency,
    );
  }

  Future<void> _commitInitialSetupBatch({
    required String uid,
    required String email,
    required String displayName,
    required String defaultCurrency,
  }) async {
    final now = DateTime.now();

    final householdRef =
        _firestoreService.collection(FirestoreCollections.households).doc();
    final memberDocId =
        HouseholdMemberModel.buildDocId(householdRef.id, uid);
    final memberRef = _firestoreService.doc(
      FirestoreCollections.householdMembers,
      memberDocId,
    );
    final userRef = _firestoreService.doc(
      FirestoreCollections.users,
      uid,
    );
    final settingsRef = _firestoreService.doc(
      FirestoreCollections.appSettings,
      uid,
    );
    final auditRef =
        _firestoreService.collection(FirestoreCollections.auditLogs).doc();

    final userModel = UserModel(
      uid: uid,
      email: email,
      displayName: displayName,
      defaultCurrency: defaultCurrency,
      activeHouseholdId: householdRef.id,
      globalRole: GlobalUserRole.user,
      createdAt: now,
      updatedAt: now,
    );

    final settingsModel = AppSettingsModel(
      userId: uid,
      themeMode: AppThemePreference.light,
      language: AppConstants.defaultLanguage,
      enableInAppAlerts: true,
      hideBalancesOnHome: false,
      updatedAt: now,
    );

    final householdModel = HouseholdModel(
      id: householdRef.id,
      name: 'Kişisel Bütçem',
      type: HouseholdType.personal,
      currency: defaultCurrency,
      ownerId: uid,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );

    final memberModel = HouseholdMemberModel(
      id: memberDocId,
      householdId: householdRef.id,
      userId: uid,
      role: HouseholdRole.owner,
      status: MembershipStatus.active,
      joinedAt: now,
    );

    final auditLogModel = AuditLogModel(
      id: auditRef.id,
      householdId: householdRef.id,
      actorId: uid,
      action: AuditAction.create,
      entityType: FirestoreCollections.households,
      entityId: householdRef.id,
      summary: 'Yeni kullanıcı kaydı ve kişisel bütçe alanı oluşturuldu.',
      createdAt: now,
    );

    final batch = _firestoreService.batch()
      ..set(userRef, userModel.toMap())
      ..set(settingsRef, settingsModel.toMap())
      ..set(householdRef, householdModel.toMap())
      ..set(memberRef, memberModel.toMap())
      ..set(auditRef, auditLogModel.toMap());

    await _firestoreService.commitBatch(batch);
  }

  Future<void> sendPasswordResetEmail({required String email}) {
    return _authService.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() => _authService.signOut();

  Stream<UserModel?> watchUserProfile(String uid) {
    return _firestoreService
        .doc(FirestoreCollections.users, uid)
        .snapshots()
        .map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return UserModel.fromMap(data, snapshot.id);
    });
  }

  Stream<List<HouseholdMemberModel>> watchUserMemberships(String uid) {
    return _firestoreService
        .collection(FirestoreCollections.householdMembers)
        .where('userId', isEqualTo: uid)
        .where('status', isEqualTo: MembershipStatus.active.value)
        .snapshots()
        .map((query) {
      return query.docs
          .map((doc) => HouseholdMemberModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }
}
