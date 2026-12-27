import 'package:equatable/equatable.dart';

import '../core/constants/app_constants.dart';
import 'firestore_converters.dart';

enum TransactionType {
  income('income'),
  expense('expense'),
  transfer('transfer');

  const TransactionType(this.value);
  final String value;

  static TransactionType fromString(String? value) {
    return switch (value) {
      'income' => TransactionType.income,
      'transfer' => TransactionType.transfer,
      _ => TransactionType.expense,
    };
  }
}

enum ApprovalStatus {
  approved('approved'),
  pending('pending'),
  rejected('rejected'),
  cancelled('cancelled');

  const ApprovalStatus(this.value);
  final String value;

  static ApprovalStatus fromString(String? value) {
    return switch (value) {
      'pending' => ApprovalStatus.pending,
      'rejected' => ApprovalStatus.rejected,
      'cancelled' => ApprovalStatus.cancelled,
      _ => ApprovalStatus.approved,
    };
  }
}

/// `transactions` koleksiyonu veri modeli.
class TransactionModel extends Equatable {
  const TransactionModel({
    required this.id,
    required this.householdId,
    required this.accountId,
    this.toAccountId,
    this.categoryId,
    this.type = TransactionType.expense,
    required this.amountMinor,
    this.currency = AppConstants.defaultCurrency,
    required this.title,
    this.note,
    required this.transactionDate,
    this.approvalStatus = ApprovalStatus.approved,
    this.recurringRuleId,
    this.idempotencyKey,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String householdId;
  final String accountId;
  final String? toAccountId;
  final String? categoryId;
  final TransactionType type;
  final int amountMinor;
  final String currency;
  final String title;
  final String? note;
  final DateTime transactionDate;
  final ApprovalStatus approvalStatus;
  final String? recurringRuleId;
  final String? idempotencyKey;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      accountId: FirestoreConverters.parseString(map['accountId']),
      toAccountId: FirestoreConverters.parseNullableString(map['toAccountId']),
      categoryId: FirestoreConverters.parseNullableString(map['categoryId']),
      type: TransactionType.fromString(
        FirestoreConverters.parseNullableString(map['type']),
      ),
      amountMinor: FirestoreConverters.parseInt(map['amountMinor']),
      currency: FirestoreConverters.parseString(
        map['currency'],
        fallback: AppConstants.defaultCurrency,
      ),
      title: FirestoreConverters.parseString(map['title']),
      note: FirestoreConverters.parseNullableString(map['note']),
      transactionDate:
          FirestoreConverters.parseDateTime(map['transactionDate']),
      approvalStatus: ApprovalStatus.fromString(
        FirestoreConverters.parseNullableString(map['approvalStatus']),
      ),
      recurringRuleId:
          FirestoreConverters.parseNullableString(map['recurringRuleId']),
      idempotencyKey:
          FirestoreConverters.parseNullableString(map['idempotencyKey']),
      createdBy: FirestoreConverters.parseString(map['createdBy']),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
      updatedAt: FirestoreConverters.parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'accountId': accountId,
      'toAccountId': toAccountId,
      'categoryId': categoryId,
      'type': type.value,
      'amountMinor': amountMinor,
      'currency': currency,
      'title': title,
      'note': note,
      'transactionDate': FirestoreConverters.toTimestamp(transactionDate),
      'approvalStatus': approvalStatus.value,
      'recurringRuleId': recurringRuleId,
      'idempotencyKey': idempotencyKey,
      'createdBy': createdBy,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
      'updatedAt': FirestoreConverters.toTimestamp(updatedAt),
    };
  }

  TransactionModel copyWith({
    String? id,
    String? householdId,
    String? accountId,
    String? toAccountId,
    String? categoryId,
    TransactionType? type,
    int? amountMinor,
    String? currency,
    String? title,
    String? note,
    DateTime? transactionDate,
    ApprovalStatus? approvalStatus,
    String? recurringRuleId,
    String? idempotencyKey,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      title: title ?? this.title,
      note: note ?? this.note,
      transactionDate: transactionDate ?? this.transactionDate,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      recurringRuleId: recurringRuleId ?? this.recurringRuleId,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        accountId,
        toAccountId,
        categoryId,
        type,
        amountMinor,
        currency,
        title,
        note,
        transactionDate,
        approvalStatus,
        recurringRuleId,
        idempotencyKey,
        createdBy,
        createdAt,
        updatedAt,
      ];
}
