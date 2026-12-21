import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';

enum NotificationType {
  budgetAlert('budget_alert'),
  billDue('bill_due'),
  approvalUpdate('approval_update'),
  system('system');

  const NotificationType(this.value);
  final String value;

  static NotificationType fromString(String? value) {
    return switch (value) {
      'budget_alert' => NotificationType.budgetAlert,
      'bill_due' => NotificationType.billDue,
      'approval_update' => NotificationType.approvalUpdate,
      _ => NotificationType.system,
    };
  }
}

/// `notifications` koleksiyonu veri modeli.
class NotificationModel extends Equatable {
  const NotificationModel({
    required this.id,
    required this.userId,
    this.householdId,
    this.type = NotificationType.system,
    required this.title,
    required this.body,
    this.isRead = false,
    this.relatedEntityId,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String? householdId;
  final NotificationType type;
  final String title;
  final String body;
  final bool isRead;
  final String? relatedEntityId;
  final DateTime createdAt;

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificationModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      userId: FirestoreConverters.parseString(map['userId']),
      householdId: FirestoreConverters.parseNullableString(map['householdId']),
      type: NotificationType.fromString(
        FirestoreConverters.parseNullableString(map['type']),
      ),
      title: FirestoreConverters.parseString(map['title']),
      body: FirestoreConverters.parseString(map['body']),
      isRead: FirestoreConverters.parseBool(map['isRead']),
      relatedEntityId:
          FirestoreConverters.parseNullableString(map['relatedEntityId']),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'householdId': householdId,
      'type': type.value,
      'title': title,
      'body': body,
      'isRead': isRead,
      'relatedEntityId': relatedEntityId,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? householdId,
    NotificationType? type,
    String? title,
    String? body,
    bool? isRead,
    String? relatedEntityId,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      householdId: householdId ?? this.householdId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      relatedEntityId: relatedEntityId ?? this.relatedEntityId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        userId,
        householdId,
        type,
        title,
        body,
        isRead,
        relatedEntityId,
        createdAt,
      ];
}
