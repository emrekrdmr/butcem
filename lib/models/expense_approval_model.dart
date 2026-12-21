import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';
import 'transaction_model.dart';

/// `expense_approvals` koleksiyonu veri modeli.
class ExpenseApprovalModel extends Equatable {
  const ExpenseApprovalModel({
    required this.id,
    required this.householdId,
    required this.transactionId,
    required this.requestedBy,
    required this.amountMinor,
    this.status = ApprovalStatus.pending,
    this.reviewedBy,
    this.reviewNote,
    required this.createdAt,
    this.reviewedAt,
  });

  final String id;
  final String householdId;
  final String transactionId;
  final String requestedBy;
  final int amountMinor;
  final ApprovalStatus status;
  final String? reviewedBy;
  final String? reviewNote;
  final DateTime createdAt;
  final DateTime? reviewedAt;

  factory ExpenseApprovalModel.fromMap(Map<String, dynamic> map, String id) {
    return ExpenseApprovalModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      transactionId: FirestoreConverters.parseString(map['transactionId']),
      requestedBy: FirestoreConverters.parseString(map['requestedBy']),
      amountMinor: FirestoreConverters.parseInt(map['amountMinor']),
      status: ApprovalStatus.fromString(
        FirestoreConverters.parseNullableString(map['status']),
      ),
      reviewedBy: FirestoreConverters.parseNullableString(map['reviewedBy']),
      reviewNote: FirestoreConverters.parseNullableString(map['reviewNote']),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
      reviewedAt: FirestoreConverters.parseNullableDateTime(map['reviewedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'transactionId': transactionId,
      'requestedBy': requestedBy,
      'amountMinor': amountMinor,
      'status': status.value,
      'reviewedBy': reviewedBy,
      'reviewNote': reviewNote,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
      'reviewedAt': FirestoreConverters.toNullableTimestamp(reviewedAt),
    };
  }

  ExpenseApprovalModel copyWith({
    String? id,
    String? householdId,
    String? transactionId,
    String? requestedBy,
    int? amountMinor,
    ApprovalStatus? status,
    String? reviewedBy,
    String? reviewNote,
    DateTime? createdAt,
    DateTime? reviewedAt,
  }) {
    return ExpenseApprovalModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      transactionId: transactionId ?? this.transactionId,
      requestedBy: requestedBy ?? this.requestedBy,
      amountMinor: amountMinor ?? this.amountMinor,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewNote: reviewNote ?? this.reviewNote,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        transactionId,
        requestedBy,
        amountMinor,
        status,
        reviewedBy,
        reviewNote,
        createdAt,
        reviewedAt,
      ];
}
