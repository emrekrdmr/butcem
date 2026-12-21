import 'package:equatable/equatable.dart';

import 'firestore_converters.dart';

/// `roles` koleksiyonu veri modeli.
class RoleModel extends Equatable {
  const RoleModel({
    required this.id,
    required this.name,
    required this.description,
    this.permissions = const <String>[],
    this.priority = 10,
  });

  final String id;
  final String name;
  final String description;
  final List<String> permissions;
  final int priority;

  factory RoleModel.fromMap(Map<String, dynamic> map, String id) {
    return RoleModel(
      id: FirestoreConverters.parseString(map['id'], fallback: id),
      name: FirestoreConverters.parseString(map['name']),
      description: FirestoreConverters.parseString(map['description']),
      permissions: FirestoreConverters.parseStringList(map['permissions']),
      priority: FirestoreConverters.parseInt(map['priority'], fallback: 10),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'permissions': permissions,
      'priority': priority,
    };
  }

  RoleModel copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? permissions,
    int? priority,
  }) {
    return RoleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      permissions: permissions ?? this.permissions,
      priority: priority ?? this.priority,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        description,
        permissions,
        priority,
      ];
}
