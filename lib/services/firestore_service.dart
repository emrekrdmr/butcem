import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// Cloud Firestore SDK sarmalayıcı servisi.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> collection(String path) {
    return _firestore.collection(path);
  }

  DocumentReference<Map<String, dynamic>> doc(
    String collectionPath,
    String docId,
  ) {
    return _firestore.collection(collectionPath).doc(docId);
  }

  WriteBatch batch() => _firestore.batch();

  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler,
  ) async {
    try {
      return await _firestore.runTransaction(transactionHandler);
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('TX ERROR [${e.code}] ${e.message}');
      }
      throw FirebaseErrorMapper.fromCode(e.code);
    }
  }

  Future<void> commitBatch(WriteBatch writeBatch) async {
    try {
      await writeBatch.commit();
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('TX ERROR [${e.code}] ${e.message}');
      }
      throw FirebaseErrorMapper.fromCode(e.code);
    }
  }
}
