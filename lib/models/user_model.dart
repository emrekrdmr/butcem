import 'package:equatable/equatable.dart';

import '../core/constants/app_constants.dart';
import 'firestore_converters.dart';

enum GlobalUserRole {
  user('user'),
  admin('admin');

  const GlobalUserRole(this.value);
  final String value;

  static GlobalUserRole fromString(String? value) {
    return switch (value) {
      'admin' => GlobalUserRole.admin,
      _ => GlobalUserRole.user,
    };
  }
}

/// `users` koleksiyonu veri modeli.
class UserModel extends Equatable {
  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.defaultCurrency = AppConstants.defaultCurrency,
    this.activeHouseholdId,
    this.globalRole = GlobalUserRole.user,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String defaultCurrency;
  final String? activeHouseholdId;
  final GlobalUserRole globalRole;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: FirestoreConverters.parseString(map['uid'], fallback: id),
      email: FirestoreConverters.parseString(map['email']),
      displayName: FirestoreConverters.parseString(map['displayName']),
      photoUrl: FirestoreConverters.parseNullableString(map['photoUrl']),
      defaultCurrency: FirestoreConverters.parseString(
        map['defaultCurrency'],
        fallback: AppConstants.defaultCurrency,
      ),
      activeHouseholdId:
          FirestoreConverters.parseNullableString(map['activeHouseholdId']),
      globalRole: GlobalUserRole.fromString(
        FirestoreConverters.parseNullableString(map['globalRole']),
      ),
      createdAt: FirestoreConverters.parseDateTime(map['createdAt']),
      updatedAt: FirestoreConverters.parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'defaultCurrency': defaultCurrency,
      'activeHouseholdId': activeHouseholdId,
      'globalRole': globalRole.value,
      'createdAt': FirestoreConverters.toTimestamp(createdAt),
      'updatedAt': FirestoreConverters.toTimestamp(updatedAt),
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? defaultCurrency,
    String? activeHouseholdId,
    bool clearActiveHouseholdId = false,
    GlobalUserRole? globalRole,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      activeHouseholdId: clearActiveHouseholdId
          ? null
          : (activeHouseholdId ?? this.activeHouseholdId),
      globalRole: globalRole ?? this.globalRole,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        uid,
        email,
        displayName,
        photoUrl,
        defaultCurrency,
        activeHouseholdId,
        globalRole,
        createdAt,
        updatedAt,
      ];
}
