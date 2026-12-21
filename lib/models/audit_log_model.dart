import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';

enum AuditAction {
  create('CREATE'),
  update('UPDATE'),
  delete('DELETE'),
  approve('APPROVE'),
  reject('REJECT'),
  roleChange('ROLE_CHANGE');

  const AuditAction(this.value);
  final String value;

  static AuditAction fromString(String? value) {
    return switch (value) {
      'CREATE' => AuditAction.create,
      'UPDATE' => AuditAction.update,
      'DELETE' => AuditAction.delete,
      'APPROVE' => AuditAction.approve,
      'REJECT' => AuditAction.reject,
      'ROLE_CHANGE' => AuditAction.roleChange,
      _ => AuditAction.create,
    };
  }
}

/// `audit_logs` koleksiyonu veri modeli (append-only).
class AuditLogModel extends Equatable {
  const AuditLogModel({
    required this.id,
    required this.householdId,
    required this.actorId,
    this.action = AuditAction.create,
    required this.entityType,
    required this.entityId,
    required this.summary,
    this.metadata,
    required this.createdAt,
  });

  final String id;
  final String householdId;
  final String actorId;
  final AuditAction action;
  final String entityType;
  final String entityId;
  final String summary;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  factory AuditLogModel.fromMap(Map<String, dynamic> map, String id) {
    final rawMeta = map['metadata'];
    return AuditLogModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      actorId: FirestoreConverters.parseString(map['actorId']),
      action: AuditAction.fromString(
        FirestoreConverters.parseNullableString(map['action']),
      ),
      entityType: FirestoreConverters.parseString(map['entityType']),
      entityId: FirestoreConverters.parseString(map['entityId']),
      summary: FirestoreConverters.parseString(map['summary']),
      metadata: rawMeta is Map<String, dynamic>
          ? Map<String, dynamic>.from(rawMeta)
          : null,
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'actorId': actorId,
      'action': action.value,
      'entityType': entityType,
      'entityId': entityId,
      'summary': summary,
      'metadata': metadata,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
    };
  }

  AuditLogModel copyWith({
    String? id,
    String? householdId,
    String? actorId,
    AuditAction? action,
    String? entityType,
    String? entityId,
    String? summary,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
  }) {
    return AuditLogModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      actorId: actorId ?? this.actorId,
      action: action ?? this.action,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      summary: summary ?? this.summary,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        actorId,
        action,
        entityType,
        entityId,
        summary,
        metadata,
        createdAt,
      ];
}
