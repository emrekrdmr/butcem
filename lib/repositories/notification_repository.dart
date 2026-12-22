import '../core/constants/app_constants.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// `notifications` koleksiyonu için okuma, okundu işaretleme ve silme.
class NotificationRepository {
  NotificationRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  final FirestoreService _firestoreService;

  Stream<List<NotificationModel>> watchNotifications(String userId) {
    return _firestoreService
        .collection(FirestoreCollections.notifications)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return List<NotificationModel>.unmodifiable(list);
    });
  }

  Future<void> markAsRead(String notificationId) async {
    await _firestoreService
        .doc(FirestoreCollections.notifications, notificationId)
        .update(<String, dynamic>{'isRead': true});
  }

  Future<void> markAllAsRead(List<NotificationModel> notifications) async {
    final unread = notifications.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return;

    final batch = _firestoreService.batch();
    for (final item in unread) {
      batch.update(
        _firestoreService.doc(FirestoreCollections.notifications, item.id),
        <String, dynamic>{'isRead': true},
      );
    }
    await _firestoreService.commitBatch(batch);
  }

  Future<void> deleteNotification(String notificationId) async {
    await _firestoreService
        .doc(FirestoreCollections.notifications, notificationId)
        .delete();
  }
}
