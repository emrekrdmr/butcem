import '../core/constants/app_constants.dart';
import '../models/firestore_converters.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `users/{uid}` profil güncellemesi ve `app_settings/{uid}` tercih yönetimi.
class SettingsProfileRepository {
  SettingsProfileRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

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
    await _firestoreService
        .doc(FirestoreCollections.users, userId)
        .update(<String, dynamic>{
      'displayName': displayName.trim(),
      'updatedAt': FirestoreConverters.toTimestamp(DateTime.now()),
    });
  }

  Future<void> saveSettings(AppSettingsModel settings) async {
    await _firestoreService
        .doc(FirestoreCollections.appSettings, settings.userId)
        .set(settings.copyWith(updatedAt: DateTime.now()).toMap());
  }
}
