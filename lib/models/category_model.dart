import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';

enum CategoryType {
  income('income'),
  expense('expense');

  const CategoryType(this.value);
  final String value;

  static CategoryType fromString(String? value) {
    return switch (value) {
      'income' => CategoryType.income,
      _ => CategoryType.expense,
    };
  }
}

/// `categories` koleksiyonu veri modeli.
class CategoryModel extends Equatable {
  const CategoryModel({
    required this.id,
    required this.householdId,
    required this.name,
    this.type = CategoryType.expense,
    this.iconName = 'category',
    this.colorHex = '#1B5E20',
    this.isDefault = false,
    this.isArchived = false,
    required this.createdAt,
  });

  final String id;
  final String householdId;
  final String name;
  final CategoryType type;
  final String iconName;
  final String colorHex;
  final bool isDefault;
  final bool isArchived;
  final DateTime createdAt;

  factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoryModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      name: FirestoreConverters.parseString(map['name']),
      type: CategoryType.fromString(
        FirestoreConverters.parseNullableString(map['type']),
      ),
      iconName: FirestoreConverters.parseString(
        map['iconName'],
        fallback: 'category',
      ),
      colorHex: FirestoreConverters.parseString(
        map['colorHex'],
        fallback: '#1B5E20',
      ),
      isDefault: FirestoreConverters.parseBool(map['isDefault']),
      isArchived: FirestoreConverters.parseBool(map['isArchived']),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'name': name,
      'type': type.value,
      'iconName': iconName,
      'colorHex': colorHex,
      'isDefault': isDefault,
      'isArchived': isArchived,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
    };
  }

  CategoryModel copyWith({
    String? id,
    String? householdId,
    String? name,
    CategoryType? type,
    String? iconName,
    String? colorHex,
    bool? isDefault,
    bool? isArchived,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      name: name ?? this.name,
      type: type ?? this.type,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        name,
        type,
        iconName,
        colorHex,
        isDefault,
        isArchived,
        createdAt,
      ];
}
