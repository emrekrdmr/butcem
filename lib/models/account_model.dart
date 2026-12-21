import 'package:equatable/equatable.dart';

import '../core/constants/app_constants.dart';
import 'firestore_converters.dart';

enum AccountType {
  cash('cash'),
  bank('bank'),
  creditCard('credit_card'),
  investment('investment'),
  other('other');

  const AccountType(this.value);
  final String value;

  static AccountType fromString(String? value) {
    return switch (value) {
      'cash' => AccountType.cash,
      'bank' => AccountType.bank,
      'credit_card' => AccountType.creditCard,
      'investment' => AccountType.investment,
      _ => AccountType.other,
    };
  }
}

/// `accounts` koleksiyonu veri modeli.
class AccountModel extends Equatable {
  const AccountModel({
    required this.id,
    required this.householdId,
    required this.name,
    this.type = AccountType.cash,
    this.currency = AppConstants.defaultCurrency,
    this.balanceMinor = 0,
    this.initialBalanceMinor = 0,
    this.isArchived = false,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String householdId;
  final String name;
  final AccountType type;
  final String currency;
  final int balanceMinor;
  final int initialBalanceMinor;
  final bool isArchived;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AccountModel.fromMap(Map<String, dynamic> map, String id) {
    return AccountModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      name: FirestoreConverters.parseString(map['name']),
      type: AccountType.fromString(
        FirestoreConverters.parseNullableString(map['type']),
      ),
      currency: FirestoreConverters.parseString(
        map['currency'],
        fallback: AppConstants.defaultCurrency,
      ),
      balanceMinor: FirestoreConverters.parseInt(map['balanceMinor']),
      initialBalanceMinor:
          FirestoreConverters.parseInt(map['initialBalanceMinor']),
      isArchived: FirestoreConverters.parseBool(map['isArchived']),
      createdBy: FirestoreConverters.parseString(map['createdBy']),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
      updatedAt: FirestoreConverters.parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'name': name,
      'type': type.value,
      'currency': currency,
      'balanceMinor': balanceMinor,
      'initialBalanceMinor': initialBalanceMinor,
      'isArchived': isArchived,
      'createdBy': createdBy,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
      'updatedAt': FirestoreConverters.toTimestamp(updatedAt),
    };
  }

  AccountModel copyWith({
    String? id,
    String? householdId,
    String? name,
    AccountType? type,
    String? currency,
    int? balanceMinor,
    int? initialBalanceMinor,
    bool? isArchived,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      name: name ?? this.name,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      initialBalanceMinor: initialBalanceMinor ?? this.initialBalanceMinor,
      isArchived: isArchived ?? this.isArchived,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        name,
        type,
        currency,
        balanceMinor,
        initialBalanceMinor,
        isArchived,
        createdBy,
        createdAt,
        updatedAt,
      ];
}
