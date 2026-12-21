import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';

/// `goal_contributions` koleksiyonu veri modeli.
class GoalContributionModel extends Equatable {
  const GoalContributionModel({
    required this.id,
    required this.householdId,
    required this.goalId,
    required this.accountId,
    required this.amountMinor,
    required this.contributedBy,
    this.note,
    required this.contributedAt,
  });

  final String id;
  final String householdId;
  final String goalId;
  final String accountId;
  final int amountMinor;
  final String contributedBy;
  final String? note;
  final DateTime contributedAt;

  factory GoalContributionModel.fromMap(Map<String, dynamic> map, String id) {
    return GoalContributionModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      goalId: FirestoreConverters.parseString(map['goalId']),
      accountId: FirestoreConverters.parseString(map['accountId']),
      amountMinor: FirestoreConverters.parseInt(map['amountMinor']),
      contributedBy: FirestoreConverters.parseString(map['contributedBy']),
      note: FirestoreConverters.parseNullableString(map['note']),
      contributedAt: FirestoreConverters.parseDateTime(map['contributedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'goalId': goalId,
      'accountId': accountId,
      'amountMinor': amountMinor,
      'contributedBy': contributedBy,
      'note': note,
      'contributedAt': FirestoreConverters.toTimestamp(contributedAt),
    };
  }

  GoalContributionModel copyWith({
    String? id,
    String? householdId,
    String? goalId,
    String? accountId,
    int? amountMinor,
    String? contributedBy,
    String? note,
    DateTime? contributedAt,
  }) {
    return GoalContributionModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      goalId: goalId ?? this.goalId,
      accountId: accountId ?? this.accountId,
      amountMinor: amountMinor ?? this.amountMinor,
      contributedBy: contributedBy ?? this.contributedBy,
      note: note ?? this.note,
      contributedAt: contributedAt ?? this.contributedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        goalId,
        accountId,
        amountMinor,
        contributedBy,
        note,
        contributedAt,
      ];
}
