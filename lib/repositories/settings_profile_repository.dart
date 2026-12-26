import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/app_constants.dart';
import '../models/firestore_converters.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `users/{uid}` profil güncellemesi ve `app_settings/{uid}` tercih yönetimi.
class SettingsProfileRepository {
  SettingsProfileRepository({
    required FirestoreService firestoreService,
    FirebaseAuth? firebaseAuth,
  })  : _firestoreService = firestoreService,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirestoreService _firestoreService;
  final FirebaseAuth _firebaseAuth;

  Stream<AppSettingsModel?> watchSettings(String userId) {
    return _firestoreService
        .doc(FirestoreCollections.appSettings, userId)
        .snapshots()
        .map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return AppSettingsModel.fromMap(data, snapshot.id);
    });
  }

  Future<void> updateDisplayName({
    required String userId,
    required String displayName,
  }) async {
    final trimmed = displayName.trim();
    await _firestoreService
        .doc(FirestoreCollections.users, userId)
        .update(<String, dynamic>{
      'displayName': trimmed,
      'updatedAt': FirestoreConverters.toTimestamp(DateTime.now()),
    });
    await _firebaseAuth.currentUser?.updateDisplayName(trimmed);
  }

  Future<void> saveSettings(AppSettingsModel settings) async {
    await _firestoreService
        .doc(FirestoreCollections.appSettings, settings.userId)
        .set(settings.copyWith(updatedAt: DateTime.now()).toMap());
  }
}
