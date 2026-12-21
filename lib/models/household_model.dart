import 'package:equatable/equatable.dart';

import '../core/constants/app_constants.dart';
import 'firestore_converters.dart';

enum HouseholdType {
  personal('personal'),
  shared('shared');

  const HouseholdType(this.value);
  final String value;

  static HouseholdType fromString(String? value) {
    return switch (value) {
      'shared' => HouseholdType.shared,
      _ => HouseholdType.personal,
    };
  }
}

/// `households` koleksiyonu veri modeli.
class HouseholdModel extends Equatable {
  const HouseholdModel({
    required this.id,
    required this.name,
    this.type = HouseholdType.personal,
    this.currency = AppConstants.defaultCurrency,
    required this.ownerId,
    this.approvalThresholdMinor,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final HouseholdType type;
  final String currency;
  final String ownerId;
  final int? approvalThresholdMinor;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory HouseholdModel.fromMap(Map<String, dynamic> map, String id) {
    return HouseholdModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      name: FirestoreConverters.parseString(map['name']),
      type: HouseholdType.fromString(
        FirestoreConverters.parseNullableString(map['type']),
      ),
      currency: FirestoreConverters.parseString(
        map['currency'],
        fallback: AppConstants.defaultCurrency,
      ),
      ownerId: FirestoreConverters.parseString(map['ownerId']),
      approvalThresholdMinor:
          FirestoreConverters.parseNullableInt(map['approvalThresholdMinor']),
      isArchived: FirestoreConverters.parseBool(map['isArchived']),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
      updatedAt: FirestoreConverters.parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'type': type.value,
      'currency': currency,
      'ownerId': ownerId,
      'approvalThresholdMinor': approvalThresholdMinor,
      'isArchived': isArchived,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
      'updatedAt': FirestoreConverters.toTimestamp(updatedAt),
    };
  }

  HouseholdModel copyWith({
    String? id,
    String? name,
    HouseholdType? type,
    String? currency,
    String? ownerId,
    int? approvalThresholdMinor,
    bool clearApprovalThreshold = false,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HouseholdModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      ownerId: ownerId ?? this.ownerId,
      approvalThresholdMinor: clearApprovalThreshold
          ? null
          : (approvalThresholdMinor ?? this.approvalThresholdMinor),
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        type,
        currency,
        ownerId,
        approvalThresholdMinor,
        isArchived,
        createdAt,
        updatedAt,
      ];
}
