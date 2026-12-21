import 'package:equatable/equatable.dart';

import 'category_model.dart';
import 'firestore_converters.dart';

enum RecurrenceFrequency {
  daily('daily'),
  weekly('weekly'),
  monthly('monthly'),
  yearly('yearly');

  const RecurrenceFrequency(this.value);
  final String value;

  static RecurrenceFrequency fromString(String? value) {
    return switch (value) {
      'daily' => RecurrenceFrequency.daily,
      'weekly' => RecurrenceFrequency.weekly,
      'yearly' => RecurrenceFrequency.yearly,
      _ => RecurrenceFrequency.monthly,
    };
  }
}

/// `recurring_rules` koleksiyonu veri modeli.
class RecurringRuleModel extends Equatable {
  const RecurringRuleModel({
    required this.id,
    required this.householdId,
    required this.accountId,
    required this.categoryId,
    this.type = CategoryType.expense,
    required this.title,
    required this.amountMinor,
    this.frequency = RecurrenceFrequency.monthly,
    required this.nextRunAt,
    this.lastRunAt,
    this.isActive = true,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String householdId;
  final String accountId;
  final String categoryId;
  final CategoryType type;
  final String title;
  final int amountMinor;
  final RecurrenceFrequency frequency;
  final DateTime nextRunAt;
  final DateTime? lastRunAt;
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;

  factory RecurringRuleModel.fromMap(Map<String, dynamic> map, String id) {
    return RecurringRuleModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      accountId: FirestoreConverters.parseString(map['accountId']),
      categoryId: FirestoreConverters.parseString(map['categoryId']),
      type: CategoryType.fromString(
        FirestoreConverters.parseNullableString(map['type']),
      ),
      title: FirestoreConverters.parseString(map['title']),
      amountMinor: FirestoreConverters.parseInt(map['amountMinor']),
      frequency: RecurrenceFrequency.fromString(
        FirestoreConverters.parseNullableString(map['frequency']),
      ),
      nextRunAt: FirestoreConverters.parseDateTime(map['nextRunAt']),
      lastRunAt: FirestoreConverters.parseNullableDateTime(map['lastRunAt']),
      isActive: FirestoreConverters.parseBool(map['isActive'], fallback: true),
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
      'type': type.value,
      'title': title,
      'amountMinor': amountMinor,
      'frequency': frequency.value,
      'nextRunAt': FirestoreConverters.toTimestamp(nextRunAt),
      'lastRunAt': FirestoreConverters.toNullableTimestamp(lastRunAt),
      'isActive': isActive,
      'createdBy': createdBy,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
    };
  }

  RecurringRuleModel copyWith({
    String? id,
    String? householdId,
    String? accountId,
    String? categoryId,
    CategoryType? type,
    String? title,
    int? amountMinor,
    RecurrenceFrequency? frequency,
    DateTime? nextRunAt,
    DateTime? lastRunAt,
    bool? isActive,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return RecurringRuleModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      title: title ?? this.title,
      amountMinor: amountMinor ?? this.amountMinor,
      frequency: frequency ?? this.frequency,
      nextRunAt: nextRunAt ?? this.nextRunAt,
      lastRunAt: lastRunAt ?? this.lastRunAt,
      isActive: isActive ?? this.isActive,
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
        type,
        title,
        amountMinor,
        frequency,
        nextRunAt,
        lastRunAt,
        isActive,
        createdBy,
        createdAt,
      ];
}
