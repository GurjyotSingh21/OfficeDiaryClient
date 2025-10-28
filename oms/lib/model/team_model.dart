import 'package:equatable/equatable.dart';

enum MemberRole {
  admin,
  ceo,
  generalManager,
  productManager,
  hr,
  teamLeader,
  developer,
  uiuxDesigner,
  intern,
}

enum MemberStatus { active, blocked }

class TeamMember extends Equatable {
  final String id;
  final String name;
  final String email;
  final MemberRole role;
  final MemberStatus status;

  const TeamMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
  });

  TeamMember copyWith({
    String? id,
    String? name,
    String? email,
    MemberRole? role,
    MemberStatus? status,
  }) {
    return TeamMember(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
    );
  }

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: _roleFromString(json['role']),
      status: _statusFromString(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'status': status.name,
    };
  }

  static MemberRole _roleFromString(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return MemberRole.admin;
      case 'generalManager':
        return MemberRole.generalManager;
      case 'productManager':
        return MemberRole.productManager;
      case 'hr':
        return MemberRole.hr;
      case 'developer':
        return MemberRole.developer;
      case 'uiuxDesigner':
        return MemberRole.uiuxDesigner;
      default:
        return MemberRole.intern;
    }
  }

  static MemberStatus _statusFromString(String? status) {
    return status?.toLowerCase() == 'blocked'
        ? MemberStatus.blocked
        : MemberStatus.active;
  }

  @override
  List<Object?> get props => [id, name, email, role, status];
}

class TeamModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String createdBy;
  final String leader;
  final bool isActive;
  final DateTime createdAt;
  final List<TeamMember> members;

  const TeamModel({
    required this.id,
    required this.name,
    required this.description,
    required this.createdBy,
    required this.leader,
    required this.isActive,
    required this.createdAt,
    required this.members,
  });

  factory TeamModel.empty() {
    return TeamModel(
      id: '',
      name: '',
      description: '',
      createdBy: '',
      leader: '',
      isActive: false,
      createdAt: DateTime.now(),
      members: const [],
    );
  }

  TeamModel copyWith({
    String? id,
    String? name,
    String? description,
    String? createdBy,
    String? leader,
    bool? isActive,
    DateTime? createdAt,
    List<TeamMember>? members,
  }) {
    return TeamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdBy: createdBy ?? this.createdBy,
      leader: leader ?? this.leader,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      members: members ?? this.members,
    );
  }

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    return TeamModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      createdBy: json['createdBy'] ?? '',
      leader: json['leader'] ?? '',
      isActive: json['isActive'] == true,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      members: (json['members'] as List<dynamic>? ?? [])
          .map((m) => TeamMember.fromJson(m))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdBy': createdBy,
      'leader': leader,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'members': members.map((m) => m.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    createdBy,
    leader,
    isActive,
    createdAt,
    members,
  ];
}
