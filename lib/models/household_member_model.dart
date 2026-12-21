import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';

enum HouseholdRole {
  owner('owner'),
  member('member'),
  viewer('viewer');

  const HouseholdRole(this.value);
  final String value;

  static HouseholdRole fromString(String? value) {
    return switch (value) {
      'owner' => HouseholdRole.owner,
      'member' => HouseholdRole.member,
      _ => HouseholdRole.viewer,
    };
  }
}

enum MembershipStatus {
  active('active'),
  invited('invited'),
  removed('removed');

  const MembershipStatus(this.value);
  final String value;

  static MembershipStatus fromString(String? value) {
    return switch (value) {
      'active' => MembershipStatus.active,
      'invited' => MembershipStatus.invited,
      _ => MembershipStatus.removed,
    };
  }
}

/// `household_members` koleksiyonu veri modeli (`{householdId}_{userId}`).
class HouseholdMemberModel extends Equatable {
  const HouseholdMemberModel({
    required this.id,
    required this.householdId,
    required this.userId,
    this.role = HouseholdRole.viewer,
    this.status = MembershipStatus.active,
    this.invitedBy,
    required this.joinedAt,
  });

  final String id;
  final String householdId;
  final String userId;
  final HouseholdRole role;
  final MembershipStatus status;
  final String? invitedBy;
  final DateTime joinedAt;

  static String buildDocId(String householdId, String userId) =>
      '${householdId}_$userId';

  factory HouseholdMemberModel.fromMap(Map<String, dynamic> map, String id) {
    return HouseholdMemberModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      householdId: FirestoreConverters.parseString(map['householdId']),
      userId: FirestoreConverters.parseString(map['userId']),
      role: HouseholdRole.fromString(
        FirestoreConverters.parseNullableString(map['role']),
      ),
      status: MembershipStatus.fromString(
        FirestoreConverters.parseNullableString(map['status']),
      ),
      invitedBy: FirestoreConverters.parseNullableString(map['invitedBy']),
      joinedAt: FirestoreConverters.parseDateTime(map['joinedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'householdId': householdId,
      'userId': userId,
      'role': role.value,
      'status': status.value,
      'invitedBy': invitedBy,
      'joinedAt': FirestoreConverters.toTimestamp(joinedAt),
    };
  }

  HouseholdMemberModel copyWith({
    String? id,
    String? householdId,
    String? userId,
    HouseholdRole? role,
    MembershipStatus? status,
    String? invitedBy,
    DateTime? joinedAt,
  }) {
    return HouseholdMemberModel(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      status: status ?? this.status,
      invitedBy: invitedBy ?? this.invitedBy,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        householdId,
        userId,
        role,
        status,
        invitedBy,
        joinedAt,
      ];
}
