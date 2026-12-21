import 'package:equatable/equatable.dart';

import '../core/constants/app_constants.dart';
import 'firestore_converters.dart';

/// `budgets` koleksiyonu veri modeli.
class BudgetModel extends Equatable {
  const BudgetModel({
    required this.id,
    required this.householdId,
    required this.categoryId,
    required this.periodMonth,
    required this.limitMinor,
    this.spentMinor = 0,
    this.alertThresholdPercent =
        AppConstants.defaultBudgetAlertThresholdPercent,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String householdId;
  final String categoryId;
  final String periodMonth;
  final int limitMinor;
  final int spentMinor;
  final int alertThresholdPercent;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory BudgetModel.fromMap(Map<String, dynamic> map, String id) {
    return BudgetModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      categoryId: FirestoreConverters.parseString(map['categoryId']),
      periodMonth: FirestoreConverters.parseString(map['periodMonth']),
      limitMinor: FirestoreConverters.parseInt(map['limitMinor']),
      spentMinor: FirestoreConverters.parseInt(map['spentMinor']),
      alertThresholdPercent: FirestoreConverters.parseInt(
        map['alertThresholdPercent'],
        fallback: AppConstants.defaultBudgetAlertThresholdPercent,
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
      'categoryId': categoryId,
      'periodMonth': periodMonth,
      'limitMinor': limitMinor,
      'spentMinor': spentMinor,
      'alertThresholdPercent': alertThresholdPercent,
      'createdBy': createdBy,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
      'updatedAt': FirestoreConverters.toTimestamp(updatedAt),
    };
  }

  BudgetModel copyWith({
    String? id,
    String? householdId,
    String? categoryId,
    String? periodMonth,
    int? limitMinor,
    int? spentMinor,
    int? alertThresholdPercent,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      categoryId: categoryId ?? this.categoryId,
      periodMonth: periodMonth ?? this.periodMonth,
      limitMinor: limitMinor ?? this.limitMinor,
      spentMinor: spentMinor ?? this.spentMinor,
      alertThresholdPercent:
          alertThresholdPercent ?? this.alertThresholdPercent,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        categoryId,
        periodMonth,
        limitMinor,
        spentMinor,
        alertThresholdPercent,
        createdBy,
        createdAt,
        updatedAt,
      ];
}
