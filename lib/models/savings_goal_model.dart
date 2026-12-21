import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';

enum SavingsGoalStatus {
  active('active'),
  completed('completed'),
  cancelled('cancelled');

  const SavingsGoalStatus(this.value);
  final String value;

  static SavingsGoalStatus fromString(String? value) {
    return switch (value) {
      'completed' => SavingsGoalStatus.completed,
      'cancelled' => SavingsGoalStatus.cancelled,
      _ => SavingsGoalStatus.active,
    };
  }
}

/// `savings_goals` koleksiyonu veri modeli.
class SavingsGoalModel extends Equatable {
  const SavingsGoalModel({
    required this.id,
    required this.householdId,
    required this.title,
    required this.targetAmountMinor,
    this.currentAmountMinor = 0,
    this.targetDate,
    this.status = SavingsGoalStatus.active,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String householdId;
  final String title;
  final int targetAmountMinor;
  final int currentAmountMinor;
  final DateTime? targetDate;
  final SavingsGoalStatus status;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory SavingsGoalModel.fromMap(Map<String, dynamic> map, String id) {
    return SavingsGoalModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      title: FirestoreConverters.parseString(map['title']),
      targetAmountMinor: FirestoreConverters.parseInt(map['targetAmountMinor']),
      currentAmountMinor:
          FirestoreConverters.parseInt(map['currentAmountMinor']),
      targetDate: FirestoreConverters.parseNullableDateTime(map['targetDate']),
      status: SavingsGoalStatus.fromString(
        FirestoreConverters.parseNullableString(map['status']),
      ),
      createdBy: FirestoreConverters.parseString(map['createdBy']),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
      updatedAt: FirestoreConverters.parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'title': title,
      'targetAmountMinor': targetAmountMinor,
      'currentAmountMinor': currentAmountMinor,
      'targetDate': FirestoreConverters.toNullableTimestamp(targetDate),
      'status': status.value,
      'createdBy': createdBy,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
      'updatedAt': FirestoreConverters.toTimestamp(updatedAt),
    };
  }

  SavingsGoalModel copyWith({
    String? id,
    String? householdId,
    String? title,
    int? targetAmountMinor,
    int? currentAmountMinor,
    DateTime? targetDate,
    SavingsGoalStatus? status,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavingsGoalModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      title: title ?? this.title,
      targetAmountMinor: targetAmountMinor ?? this.targetAmountMinor,
      currentAmountMinor: currentAmountMinor ?? this.currentAmountMinor,
      targetDate: targetDate ?? this.targetDate,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        title,
        targetAmountMinor,
        currentAmountMinor,
        targetDate,
        status,
        createdBy,
        createdAt,
        updatedAt,
      ];
}
