import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';

enum BillStatus {
  unpaid('unpaid'),
  paid('paid'),
  overdue('overdue');

  const BillStatus(this.value);
  final String value;

  static BillStatus fromString(String? value) {
    return switch (value) {
      'paid' => BillStatus.paid,
      'overdue' => BillStatus.overdue,
      _ => BillStatus.unpaid,
    };
  }
}

/// `bills` koleksiyonu veri modeli.
class BillModel extends Equatable {
  const BillModel({
    required this.id,
    required this.householdId,
    this.accountId,
    required this.categoryId,
    required this.title,
    required this.amountMinor,
    required this.dueDate,
    this.status = BillStatus.unpaid,
    this.paidAt,
    this.linkedTransactionId,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String householdId;
  final String? accountId;
  final String categoryId;
  final String title;
  final int amountMinor;
  final DateTime dueDate;
  final BillStatus status;
  final DateTime? paidAt;
  final String? linkedTransactionId;
  final String createdBy;
  final DateTime createdAt;

  factory BillModel.fromMap(Map<String, dynamic> map, String id) {
    return BillModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      accountId: FirestoreConverters.parseNullableString(map['accountId']),
      categoryId: FirestoreConverters.parseString(map['categoryId']),
      title: FirestoreConverters.parseString(map['title']),
      amountMinor: FirestoreConverters.parseInt(map['amountMinor']),
      dueDate: FirestoreConverters.parseDateTime(map['dueDate']),
      status: BillStatus.fromString(
        FirestoreConverters.parseNullableString(map['status']),
      ),
      paidAt: FirestoreConverters.parseNullableDateTime(map['paidAt']),
      linkedTransactionId:
          FirestoreConverters.parseNullableString(map['linkedTransactionId']),
      createdBy: FirestoreConverters.parseString(map['createdBy']),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'accountId': accountId,
      'categoryId': categoryId,
      'title': title,
      'amountMinor': amountMinor,
      'dueDate': FirestoreConverters.toTimestamp(dueDate),
      'status': status.value,
      'paidAt': FirestoreConverters.toNullableTimestamp(paidAt),
      'linkedTransactionId': linkedTransactionId,
      'createdBy': createdBy,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
    };
  }

  BillModel copyWith({
    String? id,
    String? householdId,
    String? accountId,
    String? categoryId,
    String? title,
    int? amountMinor,
    DateTime? dueDate,
    BillStatus? status,
    DateTime? paidAt,
    String? linkedTransactionId,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return BillModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      amountMinor: amountMinor ?? this.amountMinor,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      paidAt: paidAt ?? this.paidAt,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        accountId,
        categoryId,
        title,
        amountMinor,
        dueDate,
        status,
        paidAt,
        linkedTransactionId,
        createdBy,
        createdAt,
      ];
}
